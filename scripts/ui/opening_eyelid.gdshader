shader_type canvas_item;

uniform float openness = 0.0;
uniform float softness = 0.18;
uniform float irregularity = 0.14;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void fragment() {
	float open = clamp(openness, 0.0, 1.0);
	float n = noise(vec2(UV.x * 7.0, 1.6));
	float n2 = noise(vec2(UV.x * 7.0 + 3.0, 8.0));
	float center = mix(0.58, 0.50, open);
	float half_gap = mix(0.13, 0.56, open);
	float wobble = irregularity * mix(1.0, 0.35, open);
	float top_edge = center - half_gap + (n - 0.5) * wobble;
	float bottom_edge = center + half_gap + (n2 - 0.5) * wobble;
	float upper = 1.0 - smoothstep(top_edge - softness, top_edge + softness * 0.2, UV.y);
	float lower = smoothstep(bottom_edge - softness * 0.2, bottom_edge + softness, UV.y);
	float darkness = clamp(max(upper, lower), 0.0, 1.0);
	COLOR = vec4(0.0, 0.0, 0.0, darkness);
}
