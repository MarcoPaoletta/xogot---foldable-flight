shader_type spatial;
render_mode cull_disabled;

// Off white paper with a fibre grain and a soft rim so it pops against the clouds.
uniform vec4 paper_color : source_color = vec4(1.0);
uniform sampler2D grain : hint_default_white, repeat_enable, filter_linear_mipmap;
uniform float grain_strength = 0.14;
uniform float grain_scale = 2.0;
uniform vec4 rim_color : source_color = vec4(1.0, 0.95, 0.99, 1.0);
uniform float rim_strength = 0.22;
uniform float glow = 0.1;

void fragment() {
	float g = texture(grain, UV * grain_scale).r;
	vec3 base = COLOR.rgb * paper_color.rgb * (1.0 - grain_strength * (1.0 - g));
	float rim = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.5);
	ALBEDO = base;
	EMISSION = base * glow + rim_color.rgb * rim * rim_strength;
	ROUGHNESS = 0.92;
	SPECULAR = 0.15;
}
