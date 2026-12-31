shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec4 screen_color : source_color = vec4(0.16, 0.91, 0.95, 1.0);
uniform vec4 background_color : source_color = vec4(0.02, 0.10, 0.11, 1.0);

uniform float scanline_count : hint_range(8.0, 100.0) = 42.0;
uniform float scanline_strength : hint_range(0.0, 1.0) = 0.10;

uniform float scan_speed : hint_range(0.0, 2.0) = 0.18;
uniform float sweep_width : hint_range(0.01, 0.2) = 0.05;
uniform float sweep_strength : hint_range(0.0, 1.0) = 0.12;

uniform float brightness : hint_range(0.0, 2.0) = 0.65;
uniform float edge_softness : hint_range(0.01, 0.2) = 0.08;

void fragment() {
	float scan = sin(UV.y * scanline_count * TAU) * 0.5 + 0.5;
	float scan_mask = 1.0 - scan * scanline_strength;

	float sweep_pos = fract(TIME * scan_speed);
	float sweep = 1.0 - smoothstep(0.0, sweep_width, abs(UV.y - sweep_pos));

	float left = smoothstep(0.0, edge_softness, UV.x);
	float right = 1.0 - smoothstep(1.0 - edge_softness, 1.0, UV.x);
	float bottom = smoothstep(0.0, edge_softness, UV.y);
	float top = 1.0 - smoothstep(1.0 - edge_softness, 1.0, UV.y);
	float edge_mask = left * right * bottom * top;

	vec2 centered_uv = UV * 2.0 - 1.0;
	float vignette = 1.0 - dot(centered_uv * 0.55, centered_uv * 0.55);
	vignette = clamp(vignette, 0.0, 1.0);

	vec3 base = mix(background_color.rgb, screen_color.rgb, 0.35);
	vec3 color = base * scan_mask;
	color += screen_color.rgb * sweep * sweep_strength;
	color *= vignette * edge_mask * brightness;

	ALBEDO = color;
}
