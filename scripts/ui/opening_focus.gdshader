shader_type canvas_item;

uniform float blur = 0.0;

void fragment() {
	// TextureRect already puts the modulated texture in COLOR. Multiplying by
	// another sample squares the picture and crushes it toward red. Keep only
	// the vertex alpha so plate fades still work.
	float fade = COLOR.a;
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
	COLOR = vec4(sample.rgb, sample.a * fade);
}
