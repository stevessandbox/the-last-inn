shader_type canvas_item;

uniform float blur = 0.0;

void fragment() {
	vec4 tint = COLOR;
	float radius = clamp(blur, 0.0, 1.0) * 0.012;
	vec4 sample = texture(TEXTURE, UV);
	if (radius > 0.0001) {
		sample *= 0.28;
		sample += texture(TEXTURE, UV + vec2(radius, 0.0)) * 0.12;
		sample += texture(TEXTURE, UV + vec2(-radius, 0.0)) * 0.12;
		sample += texture(TEXTURE, UV + vec2(0.0, radius)) * 0.12;
		sample += texture(TEXTURE, UV + vec2(0.0, -radius)) * 0.12;
		sample += texture(TEXTURE, UV + vec2(radius, radius)) * 0.06;
		sample += texture(TEXTURE, UV + vec2(-radius, radius)) * 0.06;
		sample += texture(TEXTURE, UV + vec2(radius, -radius)) * 0.06;
		sample += texture(TEXTURE, UV + vec2(-radius, -radius)) * 0.06;
	}
	COLOR = sample * tint;
}
