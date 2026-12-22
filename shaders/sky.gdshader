shader_type sky;
render_mode use_debanding;

// Pastel afternoon sky measured from the concepts: blue above, lilac haze, peach clouds.
uniform vec3 top_color : source_color = vec3(0.47, 0.66, 0.98);
uniform vec3 mid_color : source_color = vec3(0.75, 0.73, 0.94);
uniform vec3 horizon_color : source_color = vec3(0.97, 0.80, 0.86);
uniform vec3 below_color : source_color = vec3(0.86, 0.80, 0.94);
uniform vec3 cloud_light : source_color = vec3(1.0, 0.91, 0.88);
uniform vec3 cloud_shade : source_color = vec3(0.90, 0.72, 0.82);
uniform vec3 sun_color : source_color = vec3(1.0, 0.93, 0.80);
uniform float cloud_amount = 0.55;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.55;
	for (int i = 0; i < 4; i++) {
		v += a * noise(p);
		p = p * 2.13 + vec2(3.1, 1.7);
		a *= 0.48;
	}
	return v;
}

void sky() {
	vec3 d = EYEDIR;
	float h = d.y;
	vec3 col = mix(horizon_color, mid_color, smoothstep(0.0, 0.16, h));
	col = mix(col, top_color, smoothstep(0.12, 0.55, h));
	col = mix(col, below_color, smoothstep(0.0, -0.25, h));
	float yaw = atan(d.x, -d.z);
	vec2 uv = vec2(yaw * 2.4, h * 7.0);
	float n = fbm(uv + vec2(TIME * 0.006, 0.0));
	float band = smoothstep(-0.12, 0.02, h) * (1.0 - smoothstep(0.22, 0.46, h));
	float puff = smoothstep(1.0 - cloud_amount, 1.0 - cloud_amount + 0.16, n) * band;
	float lit = smoothstep(0.45, 0.85, fbm(uv * 1.3 + vec2(TIME * 0.006, -0.35)));
	col = mix(col, mix(cloud_shade, cloud_light, lit), puff * 0.92);
	float s = max(dot(d, LIGHT0_DIRECTION), 0.0);
	col += sun_color * pow(s, 24.0) * 0.18;
	COLOR = col;
}
