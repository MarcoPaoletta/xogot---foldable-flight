shader_type spatial;

// The lilac cutting mat with its printed grid.
uniform vec4 base_color : source_color = vec4(0.73, 0.64, 0.88, 1.0);
uniform vec4 line_color : source_color = vec4(0.87, 0.82, 0.97, 1.0);
uniform vec2 size = vec2(2.6, 2.4);
uniform float cell = 0.2;

float box(vec2 p, vec2 half_size, float radius) {
	vec2 q = abs(p) - half_size + radius;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
}

void fragment() {
	vec2 p = (UV - 0.5) * size;
	vec2 g = abs(fract(p / cell + 0.5) - 0.5) * cell;
	float line = 1.0 - smoothstep(0.003, 0.007, min(g.x, g.y));
	float border = 1.0 - smoothstep(0.004, 0.009, abs(box(p, size * 0.5 - 0.09, 0.08)));
	float inside = step(box(p, size * 0.5 - 0.09, 0.08), 0.0);
	vec3 col = mix(base_color.rgb, line_color.rgb, max(line * inside * 0.75, border));
	ALBEDO = col;
	EMISSION = col * 0.12;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
