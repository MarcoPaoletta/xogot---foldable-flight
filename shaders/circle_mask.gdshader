shader_type canvas_item;

// Round portrait with a mint backdrop and a white rim.
uniform vec4 back_color : source_color = vec4(0.55, 0.90, 0.72, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0, 0.98, 0.94, 1.0);

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	vec4 tex = texture(TEXTURE, UV);
	// the viewport is opaque: some model textures carry alpha that must not punch holes
	vec3 col = tex.rgb;
	col = mix(col, rim_color.rgb, smoothstep(0.87, 0.89, d));
	COLOR = vec4(col, smoothstep(1.0, 0.985, d));
}
