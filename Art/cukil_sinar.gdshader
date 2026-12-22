shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
// Sinar lampu: sayatan runcing yang memancar dari sumber cahaya, seperti cara pencukil menggambar
// lampu. Selalu menghadap kamera. Untuk senter, sinarnya baru melebar ketika diarahkan ke pemain,
// jadi dari jauh pun terlihat apakah si penghuni kebun sedang menyorot ke arah kita.
#include "cukil_dasar.gdshaderinc"

uniform vec4 warna = vec4(1.0, 0.72, 0.36, 1.0);
uniform float jumlah = 26.0;                         // banyaknya sinar
uniform float isi : hint_range(0.0, 1.0) = 1.0;      // terang lampu saat ini (berkedip, mati)
uniform bool terarah = false;                        // true: senter, menyorot ke -Z

varying float v_kuat;

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	v_kuat = isi;
	if (terarah) {
		vec3 arah = -normalize(MODEL_MATRIX[2].xyz);
		v_kuat *= smoothstep(0.30, 0.97, dot(normalize(CAMERA_POSITION_WORLD - o), arah));
	}
	// dari dekat sinarnya memendek supaya tidak menutupi benda (atau wajah) di belakangnya
	float s = mix(0.12, 1.0, v_kuat) * mix(0.26, 1.0, smoothstep(2.0, 13.0, distance(CAMERA_POSITION_WORLD, o)));
	vec3 p = (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * s;
	// sedikit maju ke arah kamera supaya tidak terpotong benda tempat lampunya menempel
	VERTEX = (inverse(MODEL_MATRIX) * vec4(o + p + normalize(CAMERA_POSITION_WORLD - o) * 0.12, 1.0)).xyz;
}

void fragment() {
	vec2 q = (UV - 0.5) * 2.0;
	float r = length(q);
	float a = atan(q.y, q.x) / 6.2831853 + 0.5;
	float x = a * jumlah;
	float id = mod(floor(x), jumlah);
	float k = ck_h1(id + 3.0);
	float goyang = 0.05 * sin(TIME * ck_haze_range.w * (5.0 + k * 4.0) + k * 40.0);
	float ujung = mix(0.42, 0.98, k * k) + goyang;        // panjang tiap sinar berbeda
	float pangkal = 0.15 + 0.06 * ck_h1(id + 11.0);
	float t = clamp((r - pangkal) / (ujung - pangkal), 0.0, 1.0);
	float lebar = (1.0 - t) * 0.44 * smoothstep(0.0, 0.12, t);
	bool sinar = r > pangkal && r < ujung && abs(fract(x) - 0.5) < lebar;
	bool inti = r < 0.085;
	if (v_kuat < 0.02 || !(sinar || inti)) {
		discard;
	}
	float d = length(VERTEX);
	float h = clamp((d - ck_haze_range.x) / (ck_haze_range.y * 1.5 - ck_haze_range.x), 0.0, 0.92);
	vec3 c = inti ? mix(warna.rgb, vec3(1.0), 0.55) : warna.rgb;
	ALBEDO = ck_lin(mix(c, ck_haze.rgb, h * (inti ? 0.35 : 0.75)));
}
