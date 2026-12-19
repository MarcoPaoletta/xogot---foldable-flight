# Foldable Flight: ventilador central (jaula + aspas + hub), hecho desde cero.
# Uso: blender -b -P build_fan.py
# Genera fan.blend, fan.glb y los previews en la carpeta de este script.
# Eje: en Blender el viento sale hacia -Y (en Godot, +Z = Vector3.MODEL_FRONT).
# Las aspas giran sobre Y en Blender (Z local en Godot).

import bpy, bmesh, math, os
from mathutils import Vector

# ---------------- PARAMETROS (editar aca) ----------------
OUT_DIR = os.path.dirname(os.path.abspath(__file__))

COLOR_CAGE = "#A6EBC9"    # menta pastel
COLOR_BLADES = "#FFF0C8"  # crema
COLOR_HUB = "#FF8E8E"     # coral pastel

RADIUS = 0.48             # radio exterior del aro (diametro total ~1 m con el grosor)
RIM_THICKNESS = 0.026     # radio del tubo del aro
WIRE_THICKNESS = 0.010    # radio de los alambres
FRONT_WIRES = 16          # alambres radiales de la rejilla frontal
BACK_WIRES = 12           # alambres radiales de la rejilla trasera
WIRE_SIDES = 5            # lados de cada alambre (low poly)
WIRE_SEGMENTS = 5         # tramos por alambre
FRONT_DEPTH = 0.13        # cuanto sobresale el domo frontal
BACK_DEPTH = 0.11         # cuanto sobresale el domo trasero
FRONT_RINGS = [0.30]      # radios de anillos concentricos extra en el frente
FRONT_CENTER_R = 0.085    # anillo central frontal (deja ver el hub)

BLADE_COUNT = 5
BLADE_PITCH_DEG = 20.0
BLADE_THICKNESS = 0.014
BLADE_CENTER = 0.25       # distancia del centro del aspa al eje
BLADE_LEN = 0.19          # semieje radial
BLADE_WIDTH = 0.13        # semieje tangencial (en la punta)
BLADE_Y = 0.01            # posicion del plano de las aspas
BLADE_OUTLINE_PTS = 14    # puntos del contorno de cada aspa

HUB_RADIUS = 0.10
RENDER_SIZE = 1200
# ---------------------------------------------------------


def hex_lin(h):
    h = h.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(((x + 0.055) / 1.055) ** 2.4 if x > 0.04045 else x / 12.92 for x in c) + (1.0,)


def material(name, hexcol, rough=0.55):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes.get("Principled BSDF")
    b.inputs["Base Color"].default_value = hex_lin(hexcol)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = 0.0
    m.diffuse_color = hex_lin(hexcol)
    return m


def polar(r, ang, y):
    return Vector((r * math.cos(ang), y, r * math.sin(ang)))


def add_torus(bm, R, r, y, segs, sides):
    rings = []
    for i in range(segs):
        a = 2 * math.pi * i / segs
        e = Vector((math.cos(a), 0, math.sin(a)))
        ring = []
        for j in range(sides):
            b = 2 * math.pi * j / sides
            p = e * (R + r * math.cos(b)) + Vector((0, y + r * math.sin(b), 0))
            ring.append(bm.verts.new(p))
        rings.append(ring)
    for i in range(segs):
        r0, r1 = rings[i], rings[(i + 1) % segs]
        for j in range(sides):
            bm.faces.new((r0[j], r1[j], r1[(j + 1) % sides], r0[(j + 1) % sides]))


def add_tube(bm, pts, radius, sides, side_axis):
    rings = []
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        n = side_axis.normalized()
        b = t.cross(n).normalized()
        ring = [bm.verts.new(p + (n * math.cos(2 * math.pi * j / sides) + b * math.sin(2 * math.pi * j / sides)) * radius)
                for j in range(sides)]
        rings.append(ring)
    for i in range(len(rings) - 1):
        r0, r1 = rings[i], rings[i + 1]
        for j in range(sides):
            bm.faces.new((r0[j], r0[(j + 1) % sides], r1[(j + 1) % sides], r1[j]))


def add_revolve(bm, profile, segs):
    """profile: lista (r, y) de atras hacia adelante; r=0 en las puntas = polo."""
    rows = []
    for (r, y) in profile:
        if r == 0:
            rows.append([bm.verts.new((0, y, 0))])
        else:
            rows.append([bm.verts.new(polar(r, 2 * math.pi * i / segs, y)) for i in range(segs)])
    for a, b in zip(rows, rows[1:]):
        for i in range(segs):
            i2 = (i + 1) % segs
            if len(a) == 1:
                bm.faces.new((a[0], b[i2], b[i]))
            elif len(b) == 1:
                bm.faces.new((a[i], a[i2], b[0]))
            else:
                bm.faces.new((a[i], a[i2], b[i2], b[i]))


def dome_y(r, depth, sign):
    # perfil eliptico: domo redondeado que llega vertical al aro
    return sign * depth * math.sqrt(max(0.0, 1 - (r / RADIUS) ** 2))


def wire_radii(r_in):
    # mas densidad cerca del aro, donde el domo curva
    u0 = math.asin(r_in / RADIUS)
    return [RADIUS * math.sin(u0 + (math.pi / 2 - u0) * s / WIRE_SEGMENTS) for s in range(WIRE_SEGMENTS + 1)]


def make_obj(name, bm, mat, smooth_angle):
    me = bpy.data.meshes.new(name)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    me.materials.append(mat)
    bpy.context.view_layer.objects.active = ob
    for o in bpy.context.scene.objects:
        o.select_set(o == ob)
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(smooth_angle))
    return ob


def build_cage(mat):
    bm = bmesh.new()
    add_torus(bm, RADIUS, RIM_THICKNESS, 0.0, 32, 6)
    # rejilla frontal (sale hacia -Y)
    for k in range(FRONT_WIRES):
        a = 2 * math.pi * (k + 0.5) / FRONT_WIRES
        pts = [polar(r, a, dome_y(r, FRONT_DEPTH, -1))
               for r in wire_radii(FRONT_CENTER_R)]
        add_tube(bm, pts, WIRE_THICKNESS, WIRE_SIDES, Vector((-math.sin(a), 0, math.cos(a))))
    for rr in FRONT_RINGS:
        add_torus(bm, rr, WIRE_THICKNESS * 1.1, dome_y(rr, FRONT_DEPTH, -1), 24, WIRE_SIDES)
    add_torus(bm, FRONT_CENTER_R, WIRE_THICKNESS * 1.6, dome_y(FRONT_CENTER_R, FRONT_DEPTH, -1), 16, 6)
    # rejilla trasera (+Y)
    r_in = 0.10
    for k in range(BACK_WIRES):
        a = 2 * math.pi * k / BACK_WIRES
        pts = [polar(r, a, dome_y(r, BACK_DEPTH, 1))
               for r in wire_radii(r_in)]
        add_tube(bm, pts, WIRE_THICKNESS, WIRE_SIDES, Vector((-math.sin(a), 0, math.cos(a))))
    # carcasa del motor (atras de las aspas, sin cuello ni base)
    yb = dome_y(0.0, BACK_DEPTH, 1) + 0.02
    add_revolve(bm, [(0, yb), (0.10, yb), (0.125, yb - 0.025), (0.125, 0.07), (0.105, 0.05), (0, 0.05)], 16)
    return make_obj("Cage", bm, mat, 80)


def build_blades(mat):
    bm = bmesh.new()
    pitch = math.tan(math.radians(BLADE_PITCH_DEG))
    N = BLADE_OUTLINE_PTS
    half = BLADE_THICKNESS / 2
    for k in range(BLADE_COUNT):
        th = 2 * math.pi * k / BLADE_COUNT

        def place(a, b, ofs):
            y = BLADE_Y - pitch * b + 0.25 * (b / BLADE_WIDTH) ** 2 * 0.02 + ofs
            return Vector((a * math.cos(th) - b * math.sin(th), y, a * math.sin(th) + b * math.cos(th)))

        def outline(scale):
            pts = []
            for i in range(N):
                t = 2 * math.pi * i / N
                a = BLADE_CENTER + BLADE_LEN * math.cos(t) * scale
                b = BLADE_WIDTH * math.sin(t) * (0.72 + 0.28 * math.cos(t)) * scale
                b += 0.18 * (a - BLADE_CENTER)  # leve barrido
                pts.append((a, b))
            return pts

        layers = []
        for ofs in (-half, half):
            c = bm.verts.new(place(BLADE_CENTER, 0, ofs))
            inner = [bm.verts.new(place(a, b, ofs)) for a, b in outline(0.55)]
            outer = [bm.verts.new(place(a, b, ofs)) for a, b in outline(1.0)]
            layers.append((c, inner, outer))
        for li, (c, inner, outer) in enumerate(layers):
            flip = li == 1
            for i in range(N):
                i2 = (i + 1) % N
                f = [(c, inner[i], inner[i2]), (inner[i], outer[i], outer[i2], inner[i2])]
                for face in f:
                    bm.faces.new(tuple(reversed(face)) if flip else face)
        o0, o1 = layers[0][2], layers[1][2]
        for i in range(N):
            i2 = (i + 1) % N
            bm.faces.new((o0[i], o1[i], o1[i2], o0[i2]))
    return make_obj("Blades", bm, mat, 50)


def build_hub(mat):
    bm = bmesh.new()
    R = HUB_RADIUS
    add_revolve(bm, [(0, 0.045), (R * 0.95, 0.045), (R, 0.02), (R, -0.015), (R * 0.85, -0.05),
                     (R * 0.55, -0.072), (0, -0.08)], 16)
    return make_obj("Hub", bm, mat, 60)


def setup_render():
    sc = bpy.context.scene
    for eng in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):
        try:
            sc.render.engine = eng
            break
        except TypeError:
            continue
    sc.render.resolution_x = sc.render.resolution_y = RENDER_SIZE
    sc.render.image_settings.file_format = "JPEG"
    sc.render.image_settings.quality = 88
    sc.view_settings.view_transform = "Standard"
    w = bpy.data.worlds.new("Preview") if not sc.world else sc.world
    sc.world = w
    bg = w.node_tree.nodes.get("Background")
    bg.inputs["Color"].default_value = hex_lin("#D9D0F2")
    bg.inputs["Strength"].default_value = 0.9
    sun = bpy.data.objects.new("Key", bpy.data.lights.new("Key", "SUN"))
    sun.data.energy = 3.0
    sun.rotation_euler = (math.radians(55), math.radians(-20), math.radians(-35))
    sc.collection.objects.link(sun)
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = 1.35
    sc.collection.objects.link(cam)
    sc.camera = cam
    return cam, sun


def look(cam, pos):
    cam.location = Vector(pos)
    d = Vector((0, 0, 0)) - cam.location
    cam.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    m_cage = material("Fan_Cage", COLOR_CAGE)
    m_bl = material("Fan_Blades", COLOR_BLADES, 0.5)
    m_hub = material("Fan_Hub", COLOR_HUB, 0.45)
    cage = build_cage(m_cage)
    blades = build_blades(m_bl)
    hub = build_hub(m_hub)
    hub.parent = blades  # el hub gira con las aspas
    tris = {o.name: sum(len(p.vertices) - 2 for p in o.data.polygons) for o in (cage, blades, hub)}
    print("TRIS", tris, "TOTAL", sum(tris.values()))

    for o in bpy.context.scene.objects:
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT_DIR, "fan.glb"), export_format="GLB",
                              use_selection=True, export_yup=True, export_apply=True)

    cam, sun = setup_render()
    views = {
        "fan_front34": (-2.2, -3.0, 0.9),
        "fan_side": (3.5, 0.0, 0.0),
        "fan_front": (0.0, -3.5, 0.0),
    }
    for name, pos in views.items():
        look(cam, pos)
        bpy.context.scene.render.filepath = os.path.join(OUT_DIR, name + ".jpg")
        bpy.ops.render.render(write_still=True)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT_DIR, "fan.blend"))


main()
