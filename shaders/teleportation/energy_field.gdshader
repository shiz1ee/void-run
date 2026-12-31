shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 energy_color : source_color = vec4(0.16, 0.91, 0.95, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.5;
uniform float brightness : hint_range(0.0, 5.0) = 1;
uniform float flow_speed = 0.7;
uniform float band_count = 1.0;

void fragment() {
	float height = UV.y * 2.0;
	
	float flow = sin(
		(height * band_count + TIME * flow_speed) * TAU
	) * 0.5 + 0.5;
	
	float bands = pow(flow, 6.0);
	
	float edge_fade =
		smoothstep(0.0, 0.12, height) *
		(1.0 - smoothstep(0.8, 1.0, height ));
	
	float vertical_lines = pow(
		sin(UV.x * TAU * 24.0) * 0.5 + 0.5,
		12.0
	);
	
	ALBEDO = energy_color.rgb * brightness;
	
	ALPHA = clamp(
		(0.035 + bands * 0.16 + vertical_lines * 0.08)
		* edge_fade * intensity,
		0.0,
		1.0
	);
}
