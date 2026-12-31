shader_type spatial;
render_mode unshaded, cull_back;

uniform vec4 hologram_color : source_color = vec4(0.16, 0.91, 0.95, 1.0);

uniform float opacity : hint_range(0.0, 1.0) = 0.30;
uniform float brightness : hint_range(0.0, 5.0) = 2.0;

uniform float scanline_count : hint_range(8.0, 80.0) = 24.0;
uniform float scan_speed : hint_range(0.5, 8.0) = 0.3;

uniform float fresnel_power : hint_range(0.5, 8.0) = 7.0;

uniform float hover_amount : hint_range(0.0, 0.5) = 0.07;
uniform float hover_speed : hint_range(0.0, 5.0) = 3.0;

void vertex() {
	VERTEX.y += sin(TIME * hover_speed) * hover_amount;
}


void fragment() {
	float scanlines = sin(
		UV.y * scanline_count * TAU - TIME * scan_speed * TAU
	);
	
	scanlines = scanlines * 0.7 + 0.3;
	
	float fresnel = pow(
		1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0),
		fresnel_power
	);
	
	float intensity = 0.15 + scanlines + 0.08 + fresnel * 0.5;
	
	ALBEDO = hologram_color.rgb * intensity * brightness;
	
	ALPHA = clamp(
		opacity + fresnel * 0.25 + scanlines * 0.04,
		0.0,
		1.0
	);
}
