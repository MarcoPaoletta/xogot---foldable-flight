shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

uniform vec4 tint : source_color = vec4(0.35, 0.75, 1.0, 1.0);
uniform float strength = 0.55;

void fragment() {
	float rim = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 1.5);
	float scan = 0.85 + 0.15 * sin((VERTEX.y + VERTEX.x) * 40.0 - TIME * 5.0);
	ALBEDO = tint.rgb;
	ALPHA = (0.45 + rim * 0.55) * strength * scan;
}
