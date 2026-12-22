shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

// The soft floor of the void, far below the islands.
uniform vec3 light_color : source_color = vec3(0.99, 0.82, 0.78);
uniform vec3 shade_color : source_color = vec3(0.66, 0.60, 0.85);
uniform vec3 deep_color : source_color = vec3(0.47, 0.54, 0.85);
uniform vec3 far_color : source_color = vec3(0.86, 0.71, 0.84);
uniform float scale = 0.032;

varying vec3 world;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float billow(vec2 p) {
	float v = 0.0;
	float a = 0.6;
	for (int i = 0; i < 3; i++) {
		v += a * (1.0 - abs(noise(p) * 2.0 - 1.0));
		p = p * 2.07 + vec2(5.2, 1.3);
		a *= 0.45;
	}
	return v;
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world.xz * scale + vec2(TIME * 0.012, TIME * 0.006);
	float n = billow(p);
	float m = billow(p * 0.45 + vec2(9.0, 2.0));
	vec3 col = mix(deep_color, shade_color, smoothstep(0.35, 0.72, m));
	col = mix(col, light_color, smoothstep(0.62, 0.95, n * 0.7 + m * 0.4));
	float dist = length(world.xz - CAMERA_POSITION_WORLD.xz);
	col = mix(col, far_color, smoothstep(90.0, 420.0, dist));
	ALBEDO = col;
}
