# Builds every model Letta Corporation authored for Foldable Flight (MIT).
# Run from the project root: Blender -b --factory-startup -P assets/own/source/build_assets.py
# All coordinates below are written in Godot space (Y up, +Z front) and converted on the way in.
import bpy, bmesh, math, random, os
from mathutils import Vector, noise

OUT = "assets/own"


def B(x, y, z):  # Godot -> Blender
    return Vector((x, -z, y))


def srgb(h):
    h = h.lstrip("#")
    def lin(c):
        c /= 255.0
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return tuple(lin(int(h[i:i + 2], 16)) for i in (0, 2, 4)) + (1.0,)


MATS = {}


def mat(name, color=None, rough=0.85, metal=0.0, emit=None, vcol=False, double=False):
    if name in MATS:
        return MATS[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    if vcol:
        a = m.node_tree.nodes.new("ShaderNodeVertexColor")
        a.layer_name = "Col"
        m.node_tree.links.new(a.outputs["Color"], b.inputs["Base Color"])
    else:
        b.inputs["Base Color"].default_value = srgb(color)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if emit:
        b.inputs["Emission Color"].default_value = srgb(emit[0])
        b.inputs["Emission Strength"].default_value = emit[1]
    m.use_backface_culling = not double
    MATS[name] = m
    return m


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    MATS.clear()


def obj(name, verts, faces, material, smooth=False, colors=None, parent=None, origin=None):
    """verts in Godot space. colors: per face list of hex strings (optional)."""
    me = bpy.data.meshes.new(name)
    o = origin or (0, 0, 0)
    me.from_pydata([B(v[0] - o[0], v[1] - o[1], v[2] - o[2]) for v in verts], [], faces)
    me.materials.append(material)
    if colors:
        layer = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
        li = 0
        for p in me.polygons:
            c = colors[p.index]
            for k in range(p.loop_total):
                col = c[k] if isinstance(c, list) else c
                layer.data[li].color = srgb(col)
                li += 1
    for p in me.polygons:
        p.use_smooth = smooth
    me.update()
    ob = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(ob)
    ob.location = B(*o)
    if parent:
        ob.parent = parent
    return ob


def box(name, c, s, material, parent=None, rot_y=0.0, smooth=False):
    hx, hy, hz = s[0] / 2, s[1] / 2, s[2] / 2
    ca, sa = math.cos(rot_y), math.sin(rot_y)
    vs = []
    for y in (-hy, hy):
        for x, z in ((-hx, -hz), (hx, -hz), (hx, hz), (-hx, hz)):
            vs.append((c[0] + x * ca + z * sa, c[1] + y, c[2] - x * sa + z * ca))
    fs = [(0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)]
    return obj(name, vs, fs, material, smooth, parent=parent)


def ellipsoid(name, c, r, material, seg=16, rings=10, parent=None, smooth=True, y_from=-1.0, origin=None):
    vs, fs = [], []
    for i in range(rings + 1):
        t = y_from + (1.0 - y_from) * i / rings
        lat = math.asin(max(-1, min(1, t)))
        for j in range(seg):
            a = math.tau * j / seg
            vs.append((c[0] + r[0] * math.cos(lat) * math.sin(a), c[1] + r[1] * math.sin(lat),
                       c[2] + r[2] * math.cos(lat) * math.cos(a)))
    for i in range(rings):
        for j in range(seg):
            a, b = i * seg + j, i * seg + (j + 1) % seg
            fs.append((a, b, b + seg, a + seg))
    return obj(name, vs, fs, material, smooth, parent=parent, origin=origin)


def torus(name, c, R, r, material, axis="z", seg=20, sides=6, parent=None):
    vs, fs = [], []
    for i in range(seg):
        a = math.tau * i / seg
        for j in range(sides):
            b = math.tau * j / sides
            rr = R + r * math.cos(b)
            x, y, z = rr * math.cos(a), rr * math.sin(a), r * math.sin(b)
            if axis == "y":
                y, z = z, y
            vs.append((c[0] + x, c[1] + y, c[2] + z))
    for i in range(seg):
        for j in range(sides):
            a = i * sides + j
            b = i * sides + (j + 1) % sides
            cc = ((i + 1) % seg) * sides + (j + 1) % sides
            d = ((i + 1) % seg) * sides + j
            fs.append((a, d, cc, b) if axis == "z" else (a, b, cc, d))
    return obj(name, vs, fs, material, True, parent=parent)


def fix_normals():
    for o in bpy.data.objects:
        if o.type != "MESH":
            continue
        bm = bmesh.new()
        bm.from_mesh(o.data)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(o.data)
        bm.free()


def export(folder, name, normals=True):
    os.makedirs(f"{OUT}/{folder}", exist_ok=True)
    if normals:
        fix_normals()
    bpy.ops.export_scene.gltf(filepath=f"{OUT}/{folder}/{name}.glb", export_format="GLB", export_apply=True,
                              export_vertex_color="ACTIVE", export_all_vertex_colors=False, export_yup=True)


# ------------------------------------------------------------------ islands
def lerp_hex(a, b, t):
    a, b = a.lstrip("#"), b.lstrip("#")
    return "#" + "".join("%02x" % int(int(a[i:i + 2], 16) * (1 - t) + int(b[i:i + 2], 16) * t) for i in (0, 2, 4))


def inside(p, poly):
    x, z = p
    c = False
    for i in range(len(poly)):
        x1, z1 = poly[i]
        x2, z2 = poly[(i + 1) % len(poly)]
        if (z1 > z) != (z2 > z) and x < (x2 - x1) * (z - z1) / (z2 - z1) + x1:
            c = not c
    return c


def seg_dist(p, a, b):
    ax, az = a
    dx, dz = b[0] - ax, b[1] - az
    t = max(0, min(1, ((p[0] - ax) * dx + (p[1] - az) * dz) / (dx * dx + dz * dz + 1e-9)))
    return math.hypot(p[0] - ax - dx * t, p[1] - az - dz * t)


def resample(poly, step):
    out = []
    for i in range(len(poly)):
        a, b = poly[i], poly[(i + 1) % len(poly)]
        n = max(1, int(math.dist(a, b) / step))
        for k in range(n):
            t = k / n
            out.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t))
    return out


def island(folder, name, outline, depth, seed, paths=(), step=1.6):
    reset()
    rnd = random.Random(seed)
    m = mat("IslandPaint", vcol=True, rough=0.95)
    rim = resample(outline, step)
    rim = [(x + rnd.uniform(-.3, .3), z + rnd.uniform(-.3, .3)) for x, z in rim]
    cx = sum(p[0] for p in rim) / len(rim)
    cz = sum(p[1] for p in rim) / len(rim)

    # top: delaunay of rim plus a jittered inner grid
    from mathutils.geometry import delaunay_2d_cdt
    pts = [Vector(p) for p in rim]
    xs, zs = [p[0] for p in rim], [p[1] for p in rim]
    g = 0.9
    x = min(xs)
    while x < max(xs):
        z = min(zs)
        while z < max(zs):
            p = (x + rnd.uniform(-.25, .25), z + rnd.uniform(-.25, .25))
            if inside(p, rim) and min(seg_dist(p, rim[i], rim[(i + 1) % len(rim)]) for i in range(len(rim))) > 0.6:
                pts.append(Vector(p))
            z += g
        x += g
    edges = [(i, (i + 1) % len(rim)) for i in range(len(rim))]
    res = delaunay_2d_cdt(pts, edges, [], 1, 1e-5)
    V, F = res[0], res[2]
    verts = [(v.x, 0.0, v.y) for v in V]
    faces, cols = [], []

    def grass(px, pz):
        n = noise.noise(Vector((px * 0.16, pz * 0.16, seed)))
        n2 = noise.noise(Vector((px * 0.55, pz * 0.55, seed + 3)))
        c = lerp_hex("#77994a", "#b3b84e", max(0, min(1, 0.5 + n * 1.1 + n2 * 0.35)))
        pd = 99
        for path in paths:
            for i in range(len(path) - 1):
                pd = min(pd, seg_dist((px, pz), path[i], path[i + 1]))
        if pd < 1.25:
            t = max(0, min(1, (1.25 - pd) / 0.55))
            c = lerp_hex(c, "#efc383", t)
        return c

    for f in F:
        if len(f) < 3:
            continue
        a, b, c = (verts[i] for i in f[:3])
        # make the face point up (+Y in Godot)
        ny = (b[2] - a[2]) * (c[0] - a[0]) - (b[0] - a[0]) * (c[2] - a[2])
        ff = list(f[:3]) if ny > 0 else list(f[:3])[::-1]
        faces.append(tuple(ff))
        cols.append([grass(verts[i][0], verts[i][2]) for i in ff])
    obj("Top", verts, faces, m, True, cols)

    # skirt: grass lip then faceted rock rings shrinking to a tip
    n = len(rim)
    levels = [(0.0, 1.0, "#83a84a"), (-0.35, 1.025, "#67883c"), (-0.9, 0.99, "#c3a1a8"), (-depth * 0.28, 0.90, "#ad94a4"),
              (-depth * 0.55, 0.70, "#958299"), (-depth * 0.8, 0.45, "#83748f"), (-depth, 0.16, "#776a88")]
    sv = []
    for li, (y, s, _) in enumerate(levels):
        for i, (px, pz) in enumerate(rim):
            jx = rnd.uniform(-.45, .45) if li > 1 else 0
            jz = rnd.uniform(-.45, .45) if li > 1 else 0
            jy = rnd.uniform(-.7, .7) if li > 2 else (rnd.uniform(-.22, .05) if li > 0 else 0)
            out = 1.0 + (rnd.uniform(-.07, .07) if li > 1 else 0)
            sv.append((cx + (px - cx) * s * out + jx, y + jy, cz + (pz - cz) * s * out + jz))
    sf, sc = [], []
    for li in range(len(levels) - 1):
        for i in range(n):
            a, b = li * n + i, li * n + (i + 1) % n
            c, d = b + n, a + n
            for tri in ((a, b, c), (a, c, d)):
                sf.append(tri)
                base = levels[li + 1][2]
                sc.append(lerp_hex(base, "#e2c6c4" if li > 0 else "#a2b24e", rnd.uniform(0, .28)))
    tip = len(sv)
    sv.append((cx, -depth * 1.12, cz))
    for i in range(n):
        sf.append(((len(levels) - 1) * n + i, (len(levels) - 1) * n + (i + 1) % n, tip))
        sc.append("#776a88")
    obj("Cliff", sv, sf, m, False, sc)
    export(folder, name)


HERO = [(-2.6, -4.2), (1.5, -3.6), (5, -3.4), (8.0, -2.4), (8.7, 0.6), (8.3, 3.4), (7.0, 6.6), (6.6, 10.5), (2, 13.6),
        (-5, 15.2), (-12, 13.6), (-16.5, 9), (-18.5, 3), (-17.5, -4), (-13, -8.6), (-7.5, -8.8), (-4.2, -7)]
PATH = [(-12.5, 9.0), (-7.5, 10.2), (-3.0, 11.0), (-0.5, 9.0), (0.8, 6.5), (0.0, 3.0), (-1.2, 1.6)]
island("island", "island_hero", HERO, 13.0, 11, [PATH])

FAR = [(-24, 20), (-8, 24), (10, 23), (25, 17), (28, 2), (22, -16), (8, -24), (-10, -23), (-23, -14), (-28, 3)]
island("island", "island_far", FAR, 30.0, 23, [[(0, 24), (1, 12), (-2, 2), (0, -6)]], step=2.6)

ISLET = [(-4, 3), (1, 4.5), (4.5, 2), (4, -2.5), (0, -4), (-4, -2)]
island("island", "islet", ISLET, 6.0, 5, [], step=1.2)


# ------------------------------------------------------------------ coins
def coin(name, face_col, rim_col, emblem_col, heart):
    reset()
    face = mat(name + "_face", face_col, rough=0.28, metal=0.45, emit=(face_col, 0.18))
    edge = mat(name + "_rim", rim_col, rough=0.25, metal=0.55, emit=(rim_col, 0.12))
    emb = mat(name + "_emblem", emblem_col, rough=0.3, metal=0.3, emit=(emblem_col, 0.3))
    N = 16
    prof = [(0.30, 0.035, edge), (0.335, 0.072, edge), (0.385, 0.072, edge), (0.42, 0.038, edge)]
    for side in (1, -1):
        vs, fs = [(0, 0, 0.036 * side)], []
        for j in range(N):
            a = math.tau * j / N
            vs.append((0.30 * math.cos(a), 0.30 * math.sin(a), 0.036 * side))
        for j in range(N):
            fs.append((0, 1 + j, 1 + (j + 1) % N))
        obj(f"Face{side}", vs, fs, face)
    vs, fs = [], []
    ring = [(0.30, -0.036), (0.335, -0.072), (0.385, -0.072), (0.42, -0.036), (0.42, 0.036), (0.385, 0.072),
            (0.335, 0.072), (0.30, 0.036)]
    for r, z in ring:
        for j in range(N):
            a = math.tau * j / N
            vs.append((r * math.cos(a), r * math.sin(a), z))
    for i in range(len(ring) - 1):
        for j in range(N):
            a, b = i * N + j, i * N + (j + 1) % N
            fs.append((a, b, b + N, a + N))
    obj("Rim", vs, fs, edge)
    for side in (1, -1):
        z = 0.062 * side
        if heart:
            pts = []
            for k in range(14):
                t = math.tau * k / 14
                hx = 16 * math.sin(t) ** 3
                hy = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
                pts.append((hx * 0.0115 * side, hy * 0.0115 + 0.02))
            vs = [(0, 0, z)] + [(x, y, z) for x, y in pts]
            fs = [(0, 1 + i, 1 + (i + 1) % len(pts)) for i in range(len(pts))]
            obj(f"Heart{side}", vs, fs, emb)
        else:  # folded paper plane
            P = [(0.21, 0.15), (-0.21, 0.02), (-0.06, -0.035), (0.03, -0.19)]
            vs = [(x * side, y, z) for x, y in P]
            obj(f"PlaneA{side}", vs, [(0, 1, 2), (0, 2, 3)], emb)
    export("coin", name, normals=True)


coin("coin_copper", "#e08a52", "#b86536", "#ffd9b8", False)
coin("coin_silver", "#d5deee", "#98a9c8", "#ffffff", False)
coin("coin_gold", "#ffd23f", "#f0a21c", "#ff7b92", True)

# ------------------------------------------------------------------ Biscuit's aviator cap (origin = head centre)
reset()
navy = mat("CapNavy", "#2e3766", rough=0.8)
leather = mat("CapStrap", "#8a5a37", rough=0.6)
brass = mat("Brass", "#e8b04a", rough=0.3, metal=0.7)
lens = mat("Lens", "#a9e4ff", rough=0.08, metal=0.2, emit=("#8fd4ff", 0.35))
ellipsoid("Dome", (0, 0.20, -0.04), (0.70, 0.52, 0.72), navy, 24, 10, y_from=0.12)
torus("Band", (0, 0.285, -0.04), 0.695, 0.055, leather, axis="y", seg=32)
for s in (-1, 1):
    ellipsoid(f"Flap{s}", (0.66 * s, 0.02, -0.08), (0.12, 0.34, 0.26), navy, 12, 8)
    torus(f"Ring{s}", (0.25 * s, 0.50, 0.60), 0.19, 0.055, brass)
    ellipsoid(f"Glass{s}", (0.25 * s, 0.50, 0.59), (0.18, 0.18, 0.07), lens, 16, 8)
box("Bridge", (0, 0.50, 0.62), (0.12, 0.05, 0.05), brass)
export("wardrobe", "aviator_cap")

# ------------------------------------------------------------------ Mochi's bow (origin = knot) and skirt (origin = hips)
reset()
pink = mat("BowPink", "#ff6fa8", rough=0.6)
pink2 = mat("BowPinkDark", "#e8508f", rough=0.6)
for s in (-1, 1):
    ellipsoid(f"Loop{s}", (0.34 * s, 0.05, 0), (0.33, 0.23, 0.13), pink, 16, 10)
    ellipsoid(f"Tail{s}", (0.17 * s, -0.24, 0.02), (0.10, 0.24, 0.06), pink2, 12, 8)
ellipsoid("Knot", (0, 0.02, 0.05), (0.15, 0.15, 0.13), pink2, 16, 10)
export("wardrobe", "bow")

reset()
lav = mat("DressLavender", "#b394e8", rough=0.8, double=True)
white = mat("DressTrim", "#fbf7ff", rough=0.8, double=True)
N = 24


def band(name, r0, y0, r1, y1, material, wave):
    vs, fs = [], []
    for r, y, w in ((r0, y0, 0.0), (r1, y1, wave)):
        for j in range(N):
            a = math.tau * j / N
            k = 1.0 + w * math.cos(a * 8)
            vs.append((r * k * math.sin(a), y, r * k * 0.9 * math.cos(a)))
    for j in range(N):
        fs.append((j, (j + 1) % N, N + (j + 1) % N, N + j))
    obj(name, vs, fs, material, True)


band("Skirt", 0.50, 0.24, 0.92, -0.42, lav, 0.07)
band("Hem", 0.92, -0.42, 0.95, -0.52, white, 0.07)
torus("Waist", (0, 0.24, 0), 0.50, 0.05, white, axis="y", seg=28)
export("wardrobe", "skirt", normals=False)

# ------------------------------------------------------------------ paper table (origin on the ground)
reset()
wood = mat("Wood", "#c98a54", rough=0.75)
wood2 = mat("WoodDark", "#a96d3f", rough=0.75)
paper = mat("PaperSheet", "#fbf8f2", rough=0.9)
peg = mat("Peg", "#efc58f", rough=0.6)
box("Top", (0, 0.86, 0), (2.5, 0.14, 1.9), wood)
box("Sheet", (0, 0.945, 0), (1.9, 0.02, 1.4), paper)
for i, x in enumerate((-0.95, 0.95)):
    for j, z in enumerate((-0.7, 0.7)):
        box(f"Leg{i}{j}", (x, 0.40, z), (0.20, 0.80, 0.20), wood2)
        box(f"Peg{i}{j}", (x * 0.98, 0.975, z * 0.97), (0.14, 0.05, 0.14), peg)
    box(f"Brace{i}", (x, 0.34, 0), (0.12, 0.12, 1.4), wood2)
box("Stretcher", (0, 0.34, 0), (1.9, 0.12, 0.12), wood2)
export("props", "paper_table")

# ------------------------------------------------------------------ launch cradle: two forked posts along Z
reset()
wood = mat("Wood", "#c98a54", rough=0.75)
cush = mat("Cushion", "#ff9d8a", rough=0.7)
for i, z in enumerate((0.55, -0.65)):
    box(f"Post{i}", (0, 0.42, z), (0.20, 0.84, 0.20), wood)
    for s in (-1, 1):
        box(f"Arm{i}{s}", (0.24 * s, 0.92, z), (0.14, 0.34, 0.20), wood)
        ellipsoid(f"Tip{i}{s}", (0.24 * s, 1.11, z), (0.11, 0.09, 0.13), cush, 10, 6)
    box(f"Base{i}", (0, 0.80, z), (0.62, 0.12, 0.20), wood)
box("Rail", (0, 0.12, -0.05), (0.16, 0.14, 1.5), wood)
export("props", "launch_cradle")

# ------------------------------------------------------------------ fan mound
reset()
m = mat("Mound", "#83a84a", rough=0.95)
m2 = mat("MoundRock", "#b7a0ad", rough=0.95)
ellipsoid("Hill", (0, -0.05, 0), (2.1, 0.75, 1.5), m, 20, 6, y_from=0.0, smooth=True)
rnd = random.Random(4)
for k in range(9):
    a = math.tau * k / 9 + rnd.uniform(-.2, .2)
    ellipsoid(f"Stone{k}", (2.0 * math.cos(a), 0.1, 1.42 * math.sin(a)),
              (rnd.uniform(.18, .34), rnd.uniform(.14, .24), rnd.uniform(.18, .3)), m2, 7, 4, smooth=False)
export("props", "fan_mound")

# ------------------------------------------------------------------ cloud puff (vertex painted)
for ci, seed in enumerate((3, 9)):
    reset()
    m = mat("CloudPaint", vcol=True, rough=1.0, emit=("#ffe7ee", 0.0))
    rnd = random.Random(seed)
    bm = bmesh.new()
    balls = [((0, 0, 0), 2.4)]
    for k in range(7):
        x = rnd.uniform(-4.2, 4.2)
        balls.append(((x, rnd.uniform(-.3, .8) - abs(x) * .12, rnd.uniform(-1.6, 1.6)),
                      rnd.uniform(1.1, 2.0) * (1 - abs(x) / 11)))
    vs, fs, cols = [], [], []
    for (c, r) in balls:
        tmp = bmesh.new()
        bmesh.ops.create_icosphere(tmp, subdivisions=2, radius=r)
        tmp.verts.ensure_lookup_table()
        base = len(vs)
        for v in tmp.verts:
            y = max(v.co.z, -r * 0.45) + c[1]
            vs.append((v.co.x + c[0], y, v.co.y + c[2]))
        for f in tmp.faces:
            idx = [base + v.index for v in f.verts]
            fs.append(tuple(idx))
            col = []
            for i in idx:
                t = max(0, min(1, (vs[i][1] + 1.2) / 3.2))
                col.append(lerp_hex("#bba2e0", lerp_hex("#fac3c0", "#ffe0cc", max(0, t - .5) * 2), min(1, t * 1.6)))
            cols.append(col)
        tmp.free()
    bm.free()
    obj("Puff", vs, fs, m, True, cols)
    export("sky", f"cloud_{ci}")


# ------------------------------------------------------------------ birds (wings are separate nodes)
def bird(name, body_col, wing_col):
    reset()
    body = mat(name + "B", body_col)
    wing = mat(name + "W", wing_col, double=True)
    belly = mat("Belly", "#fff6ee")
    beak = mat("Beak", "#ffb347")
    eye = mat("BirdEye", "#2b2230", rough=0.2)
    ellipsoid("Body", (0, 0, 0), (0.26, 0.24, 0.40), body)
    ellipsoid("Tummy", (0, -0.07, 0.07), (0.21, 0.19, 0.30), belly)
    ellipsoid("Head", (0, 0.20, 0.27), (0.20, 0.19, 0.20), body)
    obj("Beak", [(-.07, .21, .44), (.07, .21, .44), (0, .13, .44), (0, .18, .62)], [(0, 1, 3), (1, 2, 3), (2, 0, 3), (0, 2, 1)], beak)
    for s in (-1, 1):
        ellipsoid(f"Eye{s}", (0.14 * s, 0.25, 0.39), (0.045, 0.05, 0.04), eye, 8, 6)
        pts = [(0.2 * s, 0.05, 0.16), (0.72 * s, 0.10, 0.02), (0.66 * s, 0.09, -0.14), (0.52 * s, 0.07, -0.20), (0.40 * s, 0.05, -0.16), (0.2 * s, 0.03, -0.14)]
        obj("WingR" if s > 0 else "WingL", pts, [(0, 1, 2, 3, 4, 5)], wing, origin=(0.2 * s, 0.05, 0.0))
    obj("Tail", [(-.14, .03, -.34), (.14, .03, -.34), (.24, .10, -.66), (0, .08, -.56), (-.24, .10, -.66)], [(0, 1, 2, 3, 4)], wing)
    export("birds", name, normals=True)


bird("bird_pink", "#ff9bb8", "#f27aa0")
bird("bird_blue", "#79b4ff", "#5b95ee")
bird("bird_yellow", "#ffd86b", "#f5bd3f")

# ------------------------------------------------------------------ heart, objective arrow, mushroom
reset()
m = mat("HeartPink", "#ff6b95", rough=0.35, emit=("#ff6b95", 0.35))
pts = []
for k in range(24):
    t = math.tau * k / 24
    pts.append((16 * math.sin(t) ** 3 * 0.03, (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)) * 0.03))
n = len(pts)
vs = [(x, y, 0.06) for x, y in pts] + [(x, y, -0.06) for x, y in pts] + [(0, 0.03, 0.17), (0, 0.03, -0.17)]
fs = []
for i in range(n):
    j = (i + 1) % n
    fs += [(i, j, j + n, i + n), (2 * n, i, j), (2 * n + 1, j + n, i + n)]
obj("Heart", vs, fs, m, True)
export("fx", "heart")

reset()
m = mat("ArrowCoral", "#ff7d63", rough=0.35, emit=("#ff7d63", 0.45))
P = [(0, -0.55), (0.55, 0.05), (0.24, 0.05), (0.24, 0.55), (-0.24, 0.55), (-0.24, 0.05), (-0.55, 0.05)]
n = len(P)
vs = [(x, y, 0.14) for x, y in P] + [(x, y, -0.14) for x, y in P]
fs = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))]
for i in range(n):
    fs.append((i, i + n, (i + 1) % n + n, (i + 1) % n))
obj("Arrow", vs, fs, m)
export("fx", "arrow")

reset()
stem = mat("Stem", "#fdf1df")
cap = mat("ShroomCap", "#ff7d86", rough=0.5)
dot = mat("ShroomDot", "#ffffff")
ellipsoid("Stem", (0, 0.22, 0), (0.13, 0.30, 0.13), stem, 10, 8)
ellipsoid("Cap", (0, 0.42, 0), (0.40, 0.30, 0.40), cap, 16, 6, y_from=0.0)
for k, (a, h) in enumerate(((0, .9), (1.3, .55), (2.6, .65), (4.1, .5), (5.3, .7))):
    r = math.sqrt(1 - h * h)
    ellipsoid(f"Dot{k}", (0.39 * r * math.sin(a), 0.42 + 0.29 * h, 0.39 * r * math.cos(a)), (0.07, 0.045, 0.07), dot, 8, 4)
export("props", "mushroom")
print("BUILD_OK")
