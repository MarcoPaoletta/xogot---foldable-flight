shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

// A rounded square frame on a pad that fills clockwise while you pay.
uniform float fill : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 track : source_color = vec4(0.30, 0.22, 0.45, 0.35);

float box(vec2 p, float half_size, float radius) {
	vec2 q = abs(p) - half_size + radius;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float outer = box(p, 0.98, 0.3);
	float inner = box(p, 0.78, 0.2);
	float ring = smoothstep(0.02, -0.01, outer) * smoothstep(-0.02, 0.01, inner);
	float turn = fract(atan(p.x, -p.y) / TAU);
	float filled = step(turn, fill - 0.0001) + step(0.999, fill);
	vec4 col = mix(track, tint, clamp(filled, 0.0, 1.0));
	ALBEDO = col.rgb;
	ALPHA = col.a * ring;
}
