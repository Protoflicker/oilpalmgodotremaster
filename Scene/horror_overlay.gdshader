shader_type canvas_item;
render_mode unshaded;
// Rasa takut digambar pelan (lihat Script/HorrorOverlay.gd):
//   1. tepi layar meredup ke warna tinta, dengan sedikit bekas pahat di sisi terluarnya;
//   2. saat dikejar, warna tepi itu bergeser ke merah mengikuti detak jantung;
//   3. saat tertangkap, gambar menjadi cetakan tiga warna, lalu tertutup.
#include "res://Art/cukil_dasar.gdshaderinc"

uniform float intensity : hint_range(0.0, 1.0) = 0.0;   // seberapa dekat ancamannya
uniform float kejar : hint_range(0.0, 1.0) = 0.0;       // 1: sedang dikejar
uniform float detak : hint_range(0.0, 1.0) = 0.0;       // denyut jantung, 0..1
uniform float cap : hint_range(0.0, 1.0) = 0.0;         // 1: tinggal tiga warna
uniform float tutup : hint_range(0.0, 1.0) = 0.0;       // 1: seluruh layar sudah tertutup
uniform float abu_abu : hint_range(0.0, 1.0) = 0.0;     // kenangan: warnanya setengah luntur dan hangat
uniform vec4 merah = vec4(0.66, 0.24, 0.20, 1.0);
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;

float abu(vec2 uv) {
	return dot(texture(screen_tex, uv).rgb, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec2 px = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 uv = SCREEN_UV;
	vec2 d = (uv - 0.5) * vec2(px.x / px.y, 1.0);
	float r = length(d);

	// saat tertangkap gambarnya mendekat sedikit
	uv = 0.5 + (uv - 0.5) * (1.0 - 0.05 * cap);
	vec3 c = texture(screen_tex, uv).rgb;

	if (abu_abu > 0.0) {
		float g = dot(c, vec3(0.299, 0.587, 0.114));
		vec3 pudar = mix(vec3(g) * vec3(1.10, 0.98, 0.80), c, 0.45);
		c = mix(c, pudar * 0.92 + vec3(0.055, 0.045, 0.030), abu_abu);
	}

	if (cap > 0.0) {
		// cetakan tiga warna: tinta, merah bata, dan kertas untuk yang menyala
		vec2 q = FRAGCOORD.xy / px.y;
		float a = 0.0;
		for (int i = 0; i < 12; i++) {
			float w = float(i) * 2.39996;
			a += abu(uv + vec2(cos(w), sin(w)) * sqrt(float(i) + 0.5) * 1.7 / px.y * vec2(px.y / px.x, 1.0));
		}
		a = smoothstep(0.10, 0.50, a / 12.0);
		float torehan = ck_marks(vec2(q.y + 0.010 * sin(q.x * 9.0) + 0.05 * q.x, q.x), 60.0, 9.0);
		vec3 tiga = mix(ck_ink.rgb, merah.rgb, smoothstep(torehan * 0.5 + 0.20, torehan * 0.5 + 0.34, a));
		tiga = mix(tiga, vec3(0.98, 0.90, 0.72), smoothstep(0.68, 0.76, abu(uv)));
		c = mix(c, tiga, cap * 0.85);
	}

	// tepi layar
	float sudut = atan(d.y, d.x);
	float torehan = ck_marks(vec2(sudut * 26.0 / 6.2831853, log(max(r, 0.02)) * 1.6), 3.0, 1.1);
	float batas = mix(1.30, 0.98 - 0.03 * detak, intensity);
	float gelap = smoothstep(batas - 0.42, batas + 0.20, r) * smoothstep(0.02, 0.2, intensity) * 0.78;
	gelap *= 0.86 + 0.28 * torehan;
	vec3 warna = mix(ck_ink.rgb, merah.rgb * (0.50 + 0.22 * detak), kejar * 0.55);
	c = mix(c, warna, clamp(gelap, 0.0, 0.85));

	float x = smoothstep(0.0, 0.34, r - (1.0 - tutup) * 1.25 + 0.17) * step(0.001, tutup);
	c = mix(c, ck_ink.rgb * 0.75, max(smoothstep(torehan - 0.12, torehan + 0.12, x * 1.24 - 0.12), step(0.999, tutup)));

	COLOR = vec4(c, 1.0);
}
