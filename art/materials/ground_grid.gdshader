shader_type spatial;
render_mode cull_back;

// Placeholder terrain material: flat green with grid lines drawn in
// world space so they always align with the logical WorldGrid cells.
uniform vec4 base_color : source_color = vec4(0.36, 0.52, 0.3, 1.0);
uniform vec4 line_color : source_color = vec4(0.22, 0.32, 0.19, 1.0);
uniform float cell_size = 2.0;
uniform float line_width = 0.05;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 f = fract(world_pos.xz / cell_size);
	vec2 dist_to_line = min(f, 1.0 - f) * cell_size;
	float line = 1.0 - smoothstep(line_width * 0.5, line_width, min(dist_to_line.x, dist_to_line.y));
	ALBEDO = mix(base_color.rgb, line_color.rgb, line);
	ROUGHNESS = 1.0;
}
