// Rupa seluruh game berasal dari berkas ini.
//
// Papan cukil mulai dari hitam pekat, lalu gambarnya disayat keluar. Jadi gelap adalah keadaan
// awal dan cahaya adalah bagian yang disayat. Berkas ini bekerja sama: permukaan tetap tinta
// sampai ada yang meneranginya, dan tepi cahayanya pecah menjadi bekas pahat yang mengikuti
// bentuk benda. Lebar sayatan di layar selalu sama pada jarak berapa pun, seperti di kertas
// cetak, dan tetap menempel di permukaan ketika kamera bergerak.
//
// Nilai global di bawah diatur sekali per level oleh Script/Cukil.gd, sehingga semua bahan di
// satu adegan selalu berasal dari cetakan yang sama.

global uniform vec4 ck_ink;        // rgb: warna kayu yang tidak disayat (angka sRGB)
global uniform vec4 ck_sky;        // rgb: warna cahaya dari langit, a: banyaknya
global uniform vec4 ck_haze;       // rgb: warna tempat benda jauh larut, a: batas terkuatnya
global uniform vec4 ck_haze_range; // x: mulai, y: habis (meter), z: lebar sayatan dalam piksel, w: laju waktu

// Warna palet adalah angka sRGB biasa. Renderer Compatibility menghitung cahaya di ruang itu juga,
// jadi angkanya langsung dipakai; Forward+ dan Mobile meminta angka linear.
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
vec3 ck_lin(vec3 c) {
	return c;
}
#else
vec3 ck_lin(vec3 c) {
	return mix(pow((c + vec3(0.055)) / 1.055, vec3(2.4)), c / 12.92, vec3(lessThan(c, vec3(0.04045))));
}
#endif

float ck_h1(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

float ck_h2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ck_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(ck_h2(i), ck_h2(i + vec2(1.0, 0.0)), f.x), mix(ck_h2(i + vec2(0.0, 1.0)), ck_h2(i + vec2(1.0, 1.0)), f.x), f.y);
}

// Satu set bekas pahat: bentuk lensa panjang, berselang-seling antarbaris, runcing di kedua ujung.
// scatter: 0 menyayat semua torehan pada terang yang sama; makin besar, makin banyak kayu yang
// tersisa di cahaya redup.
float ck_marks_s(vec2 p, float f, float aspect, float scatter) {
	float x = p.x * f;
	float row = floor(x);
	float y = p.y * f / aspect + ck_h1(row) * 9.0;
	float seg = floor(y);
	float s = fract(y);
	float k = ck_h2(vec2(row, seg));
	float taper = pow(max(sin(3.14159 * s), 0.0), 0.5);
	float d = abs(fract(x) - 0.5 + (k - 0.5) * 0.24) * 2.0;
	return clamp(d / (0.12 + 0.88 * taper) * 0.86 + (k - 0.5) * scatter, 0.0, 1.0);
}

float ck_marks(vec2 p, float f, float aspect) {
	return ck_marks_s(p, f, aspect, 0.3);
}
