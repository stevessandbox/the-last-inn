shader_type canvas_item;
render_mode blend_add;

// Neutral light only. Equal channels, so the art's hue is left alone.
// Alpha is zero outside the falloff, so the rest of the picture is untouched.
uniform vec2 origin = vec2(0.52, 0.48);
uniform vec2 stretch = vec2(1.78, 1.0);
uniform float radius = 0.42;
uniform float core = 0.12;
uniform float strength = 0.26;
uniform float speed = 0.55;

void fragment() {
	vec2 p = UV - origin;
	p.x *= stretch.x / max(stretch.y, 0.001);
	p.x *= 0.72;
	float t = TIME * speed;
	vec2 wander = vec2(sin(t * 0.83) * 0.02, cos(t * 1.17) * 0.012);
	float dist = length(p);
	float heart_dist = length(p - wander);
	float field = smoothstep(radius, radius * 0.18, dist);
	float heart = smoothstep(core * 2.2, core * 0.2, heart_dist);
	float slow = sin(t * 0.85);
	float lick = pow(clamp(sin(t * 2.4 + 1.1), 0.0, 1.0), 2.0);
	float flare = pow(clamp(sin(t * 0.41 + 0.6), 0.0, 1.0), 2.4);
	float wave = 0.28 + 0.24 * (slow * 0.5 + 0.5) + 0.32 * lick + 0.38 * flare;
	wave = clamp(wave, 0.0, 1.0);
	float mask = field * (0.55 + 0.45 * heart);
	COLOR = vec4(1.0, 1.0, 1.0, strength * mask * wave);
}
