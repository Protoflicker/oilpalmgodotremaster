shader_type sky;
// Langit cukil warna: peralihan warna yang halus dari cakrawala ke puncak, awan sebagai gumpalan rata
// yang sisi bawahnya lurus, bulan polos dengan satu lingkar cahaya, dan beberapa lapis punggung bukit.
// Semua pola menutup rapi saat berputar 360 derajat, jadi tidak ada sambungan di arah selatan.
#include "cukil_dasar.gdshaderinc"

uniform vec4 puncak = vec4(0.05, 0.09, 0.12, 1.0);    // tepat di atas kepala
uniform vec4 tengah = vec4(0.10, 0.18, 0.23, 1.0);    // pertengahan
uniform vec4 bulan = vec4(0.86, 0.92, 0.84, 1.0);     // piringan bulan atau matahari
uniform vec4 awan = vec4(0.15, 0.24, 0.29, 1.0);
uniform float besar_bulan : hint_range(0.0, 0.4) = 0.055;
uniform float lingkar : hint_range(0.0, 1.0) = 0.5;    // cahaya di sekeliling bulan
uniform float jumlah_awan : hint_range(0.0, 1.0) = 0.45;
uniform float bintang : hint_range(0.0, 1.0) = 0.5;
uniform vec4 siluet = vec4(0.10, 0.17, 0.21, 1.0);    // bukit terdekat; yang lebih jauh makin larut ke kabut

const float PUTARAN = 6.2831853;

// derau yang berulang setiap `putar` sel pada sumbu x
float derau(vec2 p, float putar) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float x0 = mod(i.x, putar);
	float x1 = mod(i.x + 1.0, putar);
	return mix(mix(ck_h2(vec2(x0, i.y)), ck_h2(vec2(x1, i.y)), f.x), mix(ck_h2(vec2(x0, i.y + 1.0)), ck_h2(vec2(x1, i.y + 1.0)), f.x), f.y);
}

// tinggi punggung bukit di arah ini (radian)
float bukit(float az1, float n, float benih) {
	return derau(vec2(az1 * n, benih), n) * 0.62 + derau(vec2(az1 * n * 3.0, benih + 4.0), n * 3.0) * 0.27
			+ derau(vec2(az1 * n * 9.0, benih + 8.0), n * 9.0) * 0.11;
}

// satu awan: lima lingkaran berjajar yang dipotong rata di bawah. p dan pusat dalam radian.
float gumpal(vec2 p, vec2 pusat, float lebar, float benih) {
	vec2 q = (p - pusat) / lebar;
	if (abs(q.x) > 1.35 || q.y < -0.04 || q.y > 0.9) {
		return 0.0;
	}
	float d = 9.0;
	for (int i = 0; i < 5; i++) {
		float u = (float(i) - 2.0) * 0.5;
		float r = mix(0.13, 0.44, 1.0 - u * u) * (0.70 + 0.55 * ck_h2(vec2(float(i) + 0.5, benih)));
		d = min(d, length(q - vec2(u * 0.84, r * 0.22)) - r);
	}
	return (1.0 - smoothstep(-0.006, 0.010, d)) * smoothstep(-0.012, 0.012, q.y);
}

// lapis awan: satu awan di tiap petak, dengan letak dan ukuran acak
float lapis_awan(vec2 p, float n, float dasar, float besar, float banyak, float benih) {
	float hasil = 0.0;
	float x = p.x * n;
	for (int k = -1; k <= 1; k++) {
		float id = mod(floor(x) + float(k), n);
		if (ck_h2(vec2(id, benih)) > banyak) {
			continue;
		}
		float cx = (floor(x) + float(k) + 0.25 + 0.5 * ck_h2(vec2(id, benih + 1.0))) / n;
		float cy = dasar * (0.72 + 0.6 * ck_h2(vec2(id, benih + 2.0)));
		vec2 q = vec2((p.x - cx) * PUTARAN * cos(p.y), p.y);
		hasil = max(hasil, gumpal(q, vec2(0.0, cy), besar * (0.65 + 0.7 * ck_h2(vec2(id, benih + 3.0))), id + benih));
	}
	return hasil;
}

void sky() {
	vec3 d = normalize(EYEDIR);
	float el = asin(clamp(d.y, -1.0, 1.0));
	float az1 = atan(d.x, -d.z) / PUTARAN + 0.5;       // 0..1 mengelilingi cakrawala
	vec3 kaki = ck_haze_color(d);

	float h = clamp(el / 1.25, 0.0, 1.0);
	vec3 c = mix(kaki, tengah.rgb, smoothstep(0.02, 0.36, h));
	c = mix(c, puncak.rgb, smoothstep(0.26, 0.86, h));

	// bulan: cahayanya dulu, piringannya sesudah awan jauh
	vec3 m = ck_moon_dir.xyz;
	float a = acos(clamp(dot(d, m), -1.0, 1.0));
	vec3 rt = normalize(cross(vec3(0.0, 1.0, 0.0), m));
	vec3 up = cross(m, rt);
	float redup = exp(-max(a - besar_bulan, 0.0) * 5.5);
	c = mix(c, mix(c, bulan.rgb, 0.42), redup * lingkar);
	c = mix(c, mix(c, bulan.rgb, 0.16), (1.0 - smoothstep(besar_bulan * 2.1, besar_bulan * 2.1 + 0.02, a)) * lingkar);

	// bintang: titik kecil, tidak ada yang dekat cakrawala
	vec2 sp = vec2(az1 * 150.0, el * 28.0);
	vec2 id = floor(sp);
	float s = step(1.0 - bintang * 0.11, ck_h2(id + 17.0));
	vec2 q = (fract(sp) - vec2(0.3 + 0.4 * ck_h2(id), 0.3 + 0.4 * ck_h2(id + 5.0))) * vec2(max(cos(el), 0.1) * 1.2, 1.0);
	c = mix(c, bulan.rgb, s * (1.0 - smoothstep(0.03, 0.055, length(q))) * smoothstep(0.22, 0.6, el) * (0.35 + 0.4 * ck_h2(id + 9.0)));

	float cakram = 1.0 - smoothstep(besar_bulan, besar_bulan + 0.003, a);
	float bopeng = smoothstep(0.55, 0.70, ck_noise(vec2(dot(d, rt), dot(d, up)) * 1.9 / max(besar_bulan, 0.01) + 3.7));
	c = mix(c, mix(bulan.rgb, tengah.rgb, bopeng * 0.14), cakram);

	// awan: bergeser pelan, sisi yang menghadap bulan sedikit lebih terang
	float ke_bulan = sign(sin((atan(m.x, -m.z) / PUTARAN + 0.5 - az1) * PUTARAN));
	for (int i = 0; i < 2; i++) {
		float k = float(i);
		vec2 p = vec2(fract(az1 + TIME * 0.0003 * (1.0 + k)), el);
		float n = 9.0 - 2.0 * k;
		float isi = lapis_awan(p, n, 0.20 + 0.20 * k, 0.17 + 0.10 * k, jumlah_awan, 3.0 + k * 7.0);
		if (isi > 0.0) {
			float dalam = lapis_awan(p + vec2(ke_bulan * 0.0022, 0.016), n, 0.20 + 0.20 * k, 0.17 + 0.10 * k, jumlah_awan, 3.0 + k * 7.0);
			vec3 w = mix(c, awan.rgb, 0.62 + 0.2 * exp(-a * 1.6));
			c = mix(c, mix(mix(w, bulan.rgb, 0.10 + 0.16 * exp(-a * 1.4)), w, dalam), isi);
		}
	}

	// tiga lapis punggung bukit, makin jauh makin larut
	float jauh3 = 0.026 + 0.075 * bukit(az1, 9.0, 1.0);
	float jauh2 = 0.012 + 0.058 * bukit(az1, 14.0, 21.0);
	float jauh1 = 0.004 + 0.030 * bukit(az1, 26.0, 41.0) + 0.0035 * derau(vec2(az1 * 420.0, 3.0), 420.0);
	c = mix(c, mix(kaki, siluet.rgb, 0.26), 1.0 - smoothstep(jauh3 - 0.001, jauh3 + 0.001, el));
	c = mix(c, mix(kaki, siluet.rgb, 0.50), 1.0 - smoothstep(jauh2 - 0.001, jauh2 + 0.001, el));
	c = mix(c, mix(kaki, siluet.rgb, 0.80), 1.0 - smoothstep(jauh1 - 0.001, jauh1 + 0.001, el));

	// di bawah cakrawala semuanya kabut
	c = mix(c, kaki, smoothstep(0.0, -0.035, el));
	COLOR = ck_lin(c);
}
