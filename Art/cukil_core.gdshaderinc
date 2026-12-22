// Bagian permukaan dari rupa cukil, untuk shader spasial. Gagasannya dijelaskan di cukil_dasar.gdshaderinc.
#include "cukil_dasar.gdshaderinc"

// x: seterang apa piksel ini mulai tersayat (0..1), y: kelembutan tepi sayatan
varying vec2 v_cut;

// uv: meter melintang dan sepanjang arah pahat. per_px: meter yang ditempati satu piksel, melintang.
vec2 ck_prepare_px(vec2 uv, float per_px, float aspect, float width_scale, float scatter) {
	float want = ck_haze_range.z * width_scale;
	float l = log2(1.0 / (max(per_px, 1e-5) * want));
	float n = floor(l);
	float t = smoothstep(0.35, 0.65, l - n);
	float a = ck_marks_s(uv, exp2(n), aspect, scatter);
	float b = ck_marks_s(uv, exp2(n + 1.0), aspect, scatter);
	return vec2(mix(a, b, t), 0.9 / want);
}

vec2 ck_prepare(vec2 uv, float aspect, float width_scale, float scatter) {
	return ck_prepare_px(uv, length(vec2(dFdx(uv.x), dFdy(uv.x))), aspect, width_scale, scatter);
}

// Seberapa banyak permukaan tersayat bila menerima cahaya sebanyak ini.
float ck_tone(vec2 cut, float light, float lo, float hi) {
	return smoothstep(cut.x - cut.y * 2.0, cut.x + cut.y * 2.0, (light - lo) / (hi - lo));
}

vec3 ck_sky_part(vec2 c, vec3 albedo, vec3 world_normal) {
	float up = world_normal.y * 0.5 + 0.5;
	float cut = ck_tone(c, up * ck_sky.a, 0.18, 0.95);
	return ck_lin(ck_ink.rgb) + albedo * ck_lin(ck_sky.rgb) * (0.22 + 0.78 * cut);
}

// Jarak dicetak berlapis, seperti papan terpisah untuk dekat, tengah, dan jauh. Hasilnya 0..1.
// Dicampur manual di tiap shader karena kabut bawaan Godot di renderer ini ditambahkan sekali per lampu.
float ck_layers(vec2 c, float dist) {
	float f = clamp((dist - ck_haze_range.x) / (ck_haze_range.y - ck_haze_range.x), 0.0, 1.0);
	f = 1.0 - (1.0 - f) * (1.0 - f);
	float steps = 6.0;
	float s = f * steps + (c.x - 0.5) * 0.55;
	float layered = (floor(s) + smoothstep(0.72, 1.0, fract(s))) / steps;
	return clamp(layered, 0.0, 1.0) * ck_haze.a;
}

// Air tenang: torehan mendatar yang bergeser. Hasilnya seberapa banyak langit terlihat, 0..1.
float ck_water(vec2 p, vec2 c, float grazing) {
	float t = TIME * ck_haze_range.w;
	float swell = ck_noise(vec2(p.x * 0.22 - t * 0.10, p.y * 0.9)) * 0.62
			+ ck_noise(vec2(p.x * 0.75 + t * 0.21, p.y * 2.9 + t * 0.12)) * 0.38;
	return smoothstep(c.x - c.y * 2.0, c.x + c.y * 2.0, (swell - 0.42) * 2.1 + grazing * 0.55);
}

// Cincin di tempat hujan jatuh. Hasilnya 1 tepat di cincin.
float ck_rain(vec2 p) {
	vec2 g = p * 1.6;
	vec2 id = floor(g);
	float k = ck_h2(id);
	float s = TIME * ck_haze_range.w * (1.0 + 0.8 * k) + k * 9.0;
	float turn = floor(s);
	float a = fract(s);
	vec2 c = fract(g) - 0.3 - 0.4 * vec2(ck_h2(id + turn), ck_h2(id + turn + 31.0));
	return step(abs(length(c) - a * 0.30), 0.013) * step(a, 0.5);
}
