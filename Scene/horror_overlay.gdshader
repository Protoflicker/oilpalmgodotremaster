shader_type canvas_item;
render_mode unshaded;
// Rasa takut digambar sebagai cetakan yang mulai rusak (lihat Script/HorrorOverlay.gd):
//   1. tinta merayap masuk dari tepi, sayatannya memancar dari tengah pandangan;
//   2. papan warna kedua, merah, meleset dari tempatnya mengikuti detak jantung;
//   3. saat tertangkap, gambar tinggal dua tinta, lalu tertutup hitam.
#include "res://Art/cukil_dasar.gdshaderinc"

uniform float intensity : hint_range(0.0, 1.0) = 0.0;   // seberapa dekat ancamannya
uniform float detak : hint_range(0.0, 1.0) = 0.0;       // denyut jantung, 0..1
uniform float cap : hint_range(0.0, 1.0) = 0.0;         // 1: tinggal dua tinta, merah dan hitam
uniform float tutup : hint_range(0.0, 1.0) = 0.0;       // 1: seluruh layar sudah tertutup tinta
uniform vec4 merah = vec4(0.80, 0.16, 0.10, 1.0);
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;

float abu(vec2 uv) {
	return dot(texture(screen_tex, uv).rgb, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec2 px = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 uv = SCREEN_UV;
	vec2 d = (uv - 0.5) * vec2(px.x / px.y, 1.0);
	float r = length(d);

	// saat tertangkap gambarnya tersentak mendekat
	uv = 0.5 + (uv - 0.5) * (1.0 - 0.07 * cap);
	vec3 c = texture(screen_tex, uv).rgb;

	// papan merah yang meleset: bagian terang tercetak lagi, bergeser dari tempatnya
	if (intensity > 0.01) {
		vec2 geser = normalize(d + 1e-4) * (0.004 + 0.014 * detak) * intensity;
		float a = abu(uv + geser);
		float b = abu(uv);
		float lapis = smoothstep(0.10, 0.34, a - b * 0.72);
		c = mix(c, merah.rgb * (0.35 + 0.65 * a), lapis * intensity * 0.85);
	}

	if (cap > 0.0) {
		// cetakan darurat dari tiga tinta: hitam, merah, dan kertas untuk yang menyala (mata, senter)
		vec2 q = FRAGCOORD.xy / px.y;
		float a = 0.0;
		for (int i = 0; i < 12; i++) {                       // haluskan dulu sayatan aslinya
			float w = float(i) * 2.39996;
			a += abu(uv + vec2(cos(w), sin(w)) * sqrt(float(i) + 0.5) * 1.7 / px.y * vec2(px.y / px.x, 1.0));
		}
		a = smoothstep(0.05, 0.42, a / 12.0);
		float torehan = ck_marks(vec2(q.y + 0.010 * sin(q.x * 9.0) + 0.05 * q.x, q.x), 84.0, 9.0);
		float terang = abu(uv);
		vec3 tiga = mix(ck_ink.rgb * 0.4, merah.rgb, smoothstep(torehan - 0.10, torehan + 0.10, a * 1.3 - 0.10));
		tiga = mix(tiga, vec3(1.0, 0.90, 0.68), smoothstep(0.66, 0.74, terang));
		c = mix(c, tiga, cap);
	}

	// tinta dari tepi: sayatan memanjang ke arah tengah, makin rapat makin ke luar
	float sudut = atan(d.y, d.x);
	float torehan = ck_marks(vec2(sudut * 38.0 / 6.2831853, log(max(r, 0.02)) * 1.6), 3.0, 1.1);
	float batas = mix(1.18, 0.78 - 0.05 * detak, intensity);
	float gelap = smoothstep(batas - 0.40, batas + 0.16, r) * step(0.01, intensity);
	gelap = max(gelap, smoothstep(0.0, 0.34, r - (1.0 - tutup) * 1.25 + 0.17) * step(0.001, tutup));
	float tinta = smoothstep(torehan - 0.05, torehan + 0.05, gelap * 1.12 - 0.06);
	c = mix(c, ck_ink.rgb * 0.55, max(tinta, step(0.999, tutup)));

	COLOR = vec4(c, 1.0);
}
