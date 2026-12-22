shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

// Grass and flowers: alpha cut, a slow breeze, and they bend away from the fan.
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0);
uniform float sway = 0.05;
global uniform vec3 wind_origin;
global uniform float wind_strength;

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 base = MODEL_MATRIX[3].xyz;
	float height = max(world.y - base.y, 0.0);
	vec3 push = vec3(sin(TIME * 1.6 + base.x * 0.7 + base.z * 0.4), 0.0, cos(TIME * 1.3 + base.z * 0.6)) * sway;
	vec3 away = base - wind_origin;
	float ahead = clamp(-away.z / 9.0, 0.0, 1.0);
	float cone = (1.0 - smoothstep(2.0, 6.0, abs(away.x) + away.z * 0.3)) * step(away.z, 1.5);
	float gust = wind_strength * cone * (1.0 - ahead * 0.6);
	push += vec3(sin(TIME * 23.0 + base.x * 3.0) * 0.06, -0.25, -0.75) * gust;
	VERTEX += (vec4(push * height, 0.0) * MODEL_MATRIX).xyz / max(dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), 0.0001);
}

void fragment() {
	vec4 tex = texture(albedo_texture, UV) * tint;
	ALBEDO = tex.rgb;
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = 0.4;
	EMISSION = tex.rgb * 0.16;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
