shader_type canvas_item;

uniform float progress = 0.0;
uniform float softness = 0.22;
uniform float irregularity = 0.16;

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
	vec2 centered = (UV - vec2(0.5)) * vec2(1.2, 1.0);
	float n = noise(centered * 7.0 + vec2(2.0, 5.0));
	float opening = mix(1.35, 0.08, clamp(progress, 0.0, 1.0));
	float wobble = irregularity * smoothstep(0.05, 0.45, progress);
	float edge = opening + (n - 0.5) * wobble;
	float dist = length(centered);
	float darkness = smoothstep(edge - softness, edge + softness * 0.2, dist);
	darkness *= smoothstep(0.0, 0.12, progress);
	COLOR = vec4(0.012, 0.014, 0.02, darkness);
}
