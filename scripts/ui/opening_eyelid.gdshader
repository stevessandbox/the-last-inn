shader_type canvas_item;

uniform float openness = 0.0;
uniform float softness = 0.12;
uniform vec2 viewport_size = vec2(1280.0, 720.0);

// Breaks the 8-bit steps of a wide falloff. Amplitude is half a colour level,
// and it is applied only where the lid is partly transparent.
float grain(vec2 pixel) {
	return fract(52.9829189 * fract(dot(pixel, vec2(0.06711056, 0.00583715))));
}

void fragment() {
	float open = clamp(openness, 0.0, 1.0);
	float aspect = viewport_size.x / max(viewport_size.y, 1.0);
	vec2 p = UV - vec2(0.5);
	p.x *= aspect;
	// Wider than tall, so the opening reads as an eye rather than a circle.
	p.x /= 1.45;
	float dist = length(p);
	float radius = mix(-softness * 1.6, 1.45, open);
	float shade = smoothstep(radius - softness, radius + softness, dist);
	float band = smoothstep(0.0, 0.004, shade) * smoothstep(1.0, 0.996, shade);
	shade += (grain(FRAGCOORD.xy) - 0.5) * band * (1.0 / 255.0);
	COLOR = vec4(0.0, 0.0, 0.0, clamp(shade, 0.0, 1.0));
}
