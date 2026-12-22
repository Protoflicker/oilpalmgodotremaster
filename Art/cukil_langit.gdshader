shader_type sky;
// Langit sebagai cetakan cukil: pita warna datar yang tepinya disayat mendatar, bulan (atau
// matahari) dengan sinar sayatan, awan tipis, dan pada malam hari beberapa torehan bintang.
// Semua pola menutup rapi saat berputar 360 derajat, jadi tidak ada sambungan di arah selatan.
#include "cukil_dasar.gdshaderinc"

uniform vec4 puncak = vec4(0.05, 0.09, 0.12, 1.0);    // tepat di atas kepala
uniform vec4 tengah = vec4(0.10, 0.18, 0.23, 1.0);    // pertengahan
uniform vec4 kaki = vec4(0.20, 0.32, 0.37, 1.0);      // di cakrawala, sama dengan warna kabut
uniform vec4 bulan = vec4(0.86, 0.92, 0.84, 1.0);     // piringan bulan atau matahari
uniform vec4 awan = vec4(0.15, 0.24, 0.29, 1.0);
uniform vec3 arah_bulan = vec3(0.4, 0.5, -0.8);
uniform float besar_bulan : hint_range(0.0, 0.4) = 0.055;
uniform float sinar : hint_range(0.0, 1.0) = 0.6;      // sejauh mana sinar sayatannya
uniform float jumlah_awan : hint_range(0.0, 1.0) = 0.45;
uniform float bintang : hint_range(0.0, 1.0) = 0.5;
uniform vec4 siluet = vec4(0.10, 0.17, 0.21, 1.0);    // sawit jauh dan pabrik, satu tinta lebih gelap dari kabut
uniform float arah_pabrik = -1.5708;                   // pabrik sawit berdiri di barat, di ujung jalan
uniform float lampu_pabrik : hint_range(0.0, 1.0) = 1.0;
uniform float exposure = 1.0;                          // disisakan untuk kode lama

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

// sayatan mendatar yang melingkari langit; jumlah torehan per lingkaran selalu bulat
float sayat(float el, float putar, float f, float panjang) {
	float x = el * f;
	float baris = floor(x);
	float n = max(1.0, floor(PUTARAN * max(cos(baris / f), 0.05) * f / panjang + 0.5));
	float y = putar * n + ck_h1(baris) * 9.0;
	float ruas = mod(floor(y), n);
	float k = ck_h2(vec2(baris, ruas));
	float runcing = pow(max(sin(3.14159 * fract(y)), 0.0), 0.5);
	float d = abs(fract(x) - 0.5 + (k - 0.5) * 0.24) * 2.0;
	return clamp(d / (0.12 + 0.88 * runcing) * 0.86 + (k - 0.5) * 0.3, 0.0, 1.0);
}

void sky() {
	vec3 d = normalize(EYEDIR);
	float el = asin(clamp(d.y, -1.0, 1.0));
	float az = atan(d.x, -d.z);
	float az1 = az / PUTARAN + 0.5;                    // 0..1 mengelilingi cakrawala
	float garis = 120.0 * 6.0 / max(ck_haze_range.z, 1.0);
	float ombak = derau(vec2(az1 * 31.0, el * 7.0), 31.0) * 0.035;
	float cut = sayat(el + ombak, az1, garis, 13.0);

	// tiga pita datar
	float h = clamp(el / 1.15, 0.0, 1.0);
	float t1 = smoothstep(cut - 0.12, cut + 0.12, (h - 0.04) / 0.26);
	float t2 = smoothstep(cut - 0.12, cut + 0.12, (h - 0.34) / 0.42);
	vec3 c = mix(mix(kaki.rgb, tengah.rgb, t1), puncak.rgb, t2);

	// awan: panjang, rata di bawah, bergeser pelan
	float geser = TIME * 0.00055;
	float n = derau(vec2(fract(az1 + geser) * 16.0, el * 11.0), 16.0) * 0.6
			+ derau(vec2(fract(az1 + geser * 1.7) * 40.0, el * 23.0), 40.0) * 0.4;
	float pita = smoothstep(0.05, 0.22, el) * (1.0 - smoothstep(0.62, 1.1, el));
	float cl = (n - (1.0 - jumlah_awan * 0.72)) * 5.0 * pita;
	c = mix(c, awan.rgb, smoothstep(cut - 0.1, cut + 0.1, cl));

	// bulan
	vec3 m = normalize(arah_bulan);
	float a = acos(clamp(dot(d, m), -1.0, 1.0));
	vec3 rt = normalize(cross(vec3(0.0, 1.0, 0.0), m));
	vec3 up = cross(m, rt);
	float ang = atan(dot(d, up), dot(d, rt));
	float jari = ck_marks(vec2(ang * 12.0 / 3.14159, log(max(a, 0.01)) * 2.0), 4.0, 1.6);
	float jangkau = (1.0 - clamp((a - besar_bulan) / (0.02 + sinar * 0.75), 0.0, 1.0));
	float ray = smoothstep(jari - 0.08, jari + 0.08, jangkau * jangkau * 1.05 - 0.09) * step(besar_bulan * 1.25, a);
	c = mix(c, mix(c, bulan.rgb, 0.42), ray * step(0.001, sinar));
	float cakram = 1.0 - smoothstep(besar_bulan, besar_bulan + 0.0025, a);
	float bopeng = step(0.62, ck_noise(vec2(dot(d, rt), dot(d, up)) * 1.35 / max(besar_bulan, 0.01) * 1.6 + 3.7));
	c = mix(c, mix(bulan.rgb, mix(bulan.rgb, tengah.rgb, 0.35), bopeng * 0.7), cakram);

	// bintang: torehan kecil, tidak ada yang dekat cakrawala
	vec2 sp = vec2(az1 * 138.0, el * 26.0);
	vec2 id = floor(sp);
	float s = step(1.0 - bintang * 0.10, ck_h2(id + 17.0));
	vec2 q = fract(sp) - vec2(0.3 + 0.4 * ck_h2(id), 0.3 + 0.4 * ck_h2(id + 5.0));
	float star = s * step(abs(q.x) * 1.0 + abs(q.y) * 3.2, 0.075) * step(0.25, el) * (1.0 - smoothstep(0.0, 0.3, cl));
	c = mix(c, bulan.rgb, star * 0.8);

	// pabrik: ruang utama, gudang yang lebih rendah, dua cerobong, dan asap yang tidak pernah berhenti
	float x = az - arah_pabrik;
	x -= PUTARAN * floor(x / PUTARAN + 0.5);
	float ruang = step(abs(x - 0.010), 0.062) * step(el, 0.050 + 0.016 * (1.0 - abs(x - 0.010) / 0.062));
	ruang = max(ruang, step(abs(x + 0.085), 0.034) * step(el, 0.034));
	ruang = max(ruang, step(abs(x - 0.090), 0.016) * step(el, 0.062));
	float cerobong = step(abs(x - 0.040), 0.0062 - el * 0.010) * step(el, 0.190);
	cerobong = max(cerobong, step(abs(x - 0.064), 0.0056 - el * 0.010) * step(el, 0.158));
	float pabrik = max(ruang, cerobong);
	for (int i = 0; i < 2; i++) {
		vec2 dari = i == 0 ? vec2(0.040, 0.186) : vec2(0.064, 0.154);
		vec2 g = vec2(dari.x - x, el - dari.y);                       // angin membawanya ke selatan
		float jauh = max(g.x + g.y * 0.35, 0.0);
		float gulung = ck_noise(vec2(jauh * 26.0 - TIME * 0.22, el * 30.0 + float(i) * 7.0));
		float lebar = 0.007 + jauh * 0.17;
		float asap = 1.0 - abs(g.y - sqrt(jauh) * 0.135 - (gulung - 0.5) * lebar * 1.5) / lebar;
		asap *= step(0.0, jauh) * (1.0 - smoothstep(0.35, 0.85, jauh)) * step(-0.004, g.y);
		c = mix(c, mix(siluet.rgb, awan.rgb, 0.35), smoothstep(cut - 0.12, cut + 0.12, asap * 1.25) * (1.0 - pabrik));
	}
	// deretan sawit jauh di sepanjang cakrawala
	float sisir = abs(fract(az1 * 170.0) - 0.5) * 2.0;
	float tajuk = 0.012 + 0.012 * derau(vec2(az1 * 44.0, 2.0), 44.0)
			+ 0.012 * pow(1.0 - sisir, 0.6) * step(0.2, ck_noise(vec2(mod(floor(az1 * 170.0), 170.0) * 3.1, 5.0)));
	c = mix(c, siluet.rgb, pabrik);
	vec2 jendela = vec2(fract((x + 0.2) * 95.0), fract(el * 78.0));
	float nyala = step(0.35, jendela.x) * step(jendela.x, 0.70) * step(0.35, jendela.y) * step(jendela.y, 0.75) * ruang
			* step(0.45, ck_h2(vec2(floor((x + 0.2) * 95.0), floor(el * 78.0)))) * step(0.013, el);
	c = mix(c, vec3(1.0, 0.72, 0.36), nyala * lampu_pabrik);
	c = mix(c, siluet.rgb, step(el, tajuk));

	// di bawah cakrawala semuanya kabut
	c = mix(c, kaki.rgb, step(d.y, 0.0));
	COLOR = ck_lin(c);
}
