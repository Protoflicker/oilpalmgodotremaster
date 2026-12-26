// Bagian permukaan dari rupa cukil, untuk shader spasial. Gagasannya dijelaskan di cukil_dasar.gdshaderinc.
#include "cukil_dasar.gdshaderinc"

const float CK_DEKAT = 7.0;    // sampai sini bekas pahat terlihat penuh
const float CK_JAUH = 26.0;    // mulai sini bidangnya rata
const float CK_KUAT = 0.62;    // sejauh mana tepi cahaya pecah menjadi sayatan; sisanya peralihan halus

// x: seterang apa piksel ini mulai tersayat (0..1), y: kelembutan tepi sayatan, z: kuatnya di jarak ini
varying vec3 v_cut;

// uv: meter melintang dan sepanjang arah pahat. per_px: meter yang ditempati satu piksel, melintang.
vec3 ck_prepare_px(vec2 uv, float per_px, float aspect, float width_scale, float scatter, float dist) {
	float kuat = CK_KUAT * (1.0 - smoothstep(CK_DEKAT, CK_JAUH, dist));
	if (kuat < 0.01) {
		return vec3(0.5, 0.5, 0.0);
	}
	float want = ck_haze_range.z * width_scale;
	float l = log2(1.0 / (max(per_px, 1e-5) * want));
	float n = floor(l);
	float t = smoothstep(0.35, 0.65, l - n);
	float a = ck_marks_s(uv, exp2(n), aspect, scatter);
	float b = ck_marks_s(uv, exp2(n + 1.0), aspect, scatter);
	return vec3(mix(a, b, t), 0.9 / want, kuat);
}

vec3 ck_prepare(vec2 uv, float aspect, float width_scale, float scatter, float dist) {
	return ck_prepare_px(uv, length(vec2(dFdx(uv.x), dFdy(uv.x))), aspect, width_scale, scatter, dist);
}

// Tepi satu papan warna: 0 di sisi gelap, 1 di sisi terang, dan sayatan hanya di pita selebar `lebar`.
// Di kedua ujung pita sayatannya memudar. Tanpa itu, dinding yang redup penuh garis terang yang jarang.
float ck_plate(vec3 c, float light, float batas, float lebar) {
	float x = (light - batas) / lebar + 0.5;
	float kuat = c.z * smoothstep(0.0, 0.4, x) * (1.0 - smoothstep(0.6, 1.0, x));
	return mix(smoothstep(0.0, 1.0, x), smoothstep(c.x - c.y * 2.0, c.x + c.y * 2.0, x), kuat);
}

// Berapa bagian cahaya yang tercetak: tiga papan, ditambah sedikit peralihan halus supaya tidak kaku.
float ck_tone(vec3 c, float e) {
	float papan = ck_plate(c, e, 0.09, 0.13) * 0.34 + ck_plate(c, e, 0.33, 0.22) * 0.34 + ck_plate(c, e, 0.78, 0.40) * 0.32;
	return mix(papan, 1.0 - exp(-1.9 * e), 0.35);
}

// Matahari dan bulan menerangi satu bidang sama rata, dan di cukil warna bidang seperti itu dicetak polos.
// Sayatannya tinggal di tepi bayangan. Lampu tetap menyayat penuh, sebab cahayanya melemah menurut jarak.
vec3 ck_rata(vec3 c, bool searah, float sampai) {
	return vec3(c.xy, searah ? c.z * mix(0.3, 1.0, 4.0 * sampai * (1.0 - sampai)) : c.z);
}

// Warna di tempat teduh: rata, sedikit lebih terang di bidang yang menghadap langit.
vec3 ck_sky_part(vec3 albedo, vec3 world_normal) {
	float up = world_normal.y * 0.5 + 0.5;
	return ck_lin(ck_ink.rgb) + albedo * ck_lin(ck_sky.rgb) * ck_sky.a * (0.42 + 0.58 * up);
}

// Kabut di titik ini: rgb warnanya, a banyaknya. dari_mata: arah dunia dari kamera ke titik itu.
// Dicampur manual di tiap shader karena kabut bawaan Godot di renderer ini ditambahkan sekali per lampu.
vec4 ck_distance(float dist, vec3 dari_mata, float tinggi) {
	float f = clamp((dist - ck_haze_range.x) / (ck_haze_range.y - ck_haze_range.x), 0.0, 1.0);
	f = 1.0 - pow(1.0 - f, 1.5);
	// kabut lembah mengendap di tempat rendah, tidak pernah tepat di depan mata
	float lembah = clamp((ck_valley.x - tinggi) / max(ck_valley.y, 0.01), 0.0, 1.0) * ck_valley.z * smoothstep(5.0, 34.0, dist);
	return vec4(ck_lin(ck_haze_color(dari_mata)), clamp(max(f, lembah + f * (1.0 - lembah)), 0.0, 1.0) * ck_haze.a);
}

// Air tenang: torehan mendatar yang bergeser. Hasilnya seberapa banyak langit terlihat, 0..1.
float ck_water(vec2 p, vec3 c, float grazing) {
	float t = TIME * ck_haze_range.w;
	float swell = ck_noise(vec2(p.x * 0.22 - t * 0.10, p.y * 0.9)) * 0.62
			+ ck_noise(vec2(p.x * 0.75 + t * 0.21, p.y * 2.9 + t * 0.12)) * 0.38;
	float x = (swell - 0.42) * 2.1 + grazing * 0.55;
	return 0.35 + 0.65 * mix(smoothstep(0.1, 0.9, x), smoothstep(c.x - c.y * 2.0, c.x + c.y * 2.0, x), c.z);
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
