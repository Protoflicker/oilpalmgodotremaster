shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never, blend_mix;
// Sinar lampu: lingkar cahaya yang tenang dengan beberapa sayatan pendek di tepinya. Selalu
// menghadap kamera. Untuk senter, sinarnya baru melebar ketika diarahkan ke pemain, jadi dari jauh
// pun terlihat apakah seseorang sedang menyorot ke arah kita.
#include "cukil_dasar.gdshaderinc"

uniform vec4 warna = vec4(1.0, 0.76, 0.44, 1.0);
uniform float jumlah = 12.0;                         // banyaknya sayatan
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
	// dari dekat sinarnya mengecil supaya tidak menutupi benda (atau wajah) di belakangnya
	float s = mix(0.12, 1.0, v_kuat) * mix(0.24, 1.0, smoothstep(2.0, 13.0, distance(CAMERA_POSITION_WORLD, o)));
	vec3 p = (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * s;
	// sedikit maju ke arah kamera supaya tidak terpotong benda tempat lampunya menempel
	VERTEX = (inverse(MODEL_MATRIX) * vec4(o + p + normalize(CAMERA_POSITION_WORLD - o) * 0.12, 1.0)).xyz;
}

void fragment() {
	vec2 q = (UV - 0.5) * 2.0;
	float r = length(q);
	if (v_kuat < 0.02 || r > 1.0) {
		discard;
	}
	float x = (atan(q.y, q.x) / 6.2831853 + 0.5) * jumlah;
	float k = ck_h1(mod(floor(x), jumlah) + 3.0);
	float ujung = mix(0.46, 0.82, k) + 0.02 * sin(TIME * ck_haze_range.w * (2.0 + k * 2.0) + k * 40.0);
	float t = clamp((r - 0.27) / (ujung - 0.27), 0.0, 1.0);
	float sayat = step(0.27, r) * step(r, ujung) * (1.0 - smoothstep(0.02, 0.07, abs(fract(x) - 0.5) - (1.0 - t) * 0.10));
	float inti = 1.0 - smoothstep(0.085, 0.105, r);
	float lingkar = (1.0 - smoothstep(0.22, 0.25, r)) * 0.26 + pow(1.0 - r, 2.2) * 0.30;
	float d = length(VERTEX);
	float h = clamp((d - ck_haze_range.x) / (ck_haze_range.y * 1.7 - ck_haze_range.x), 0.0, 0.85);
	ALBEDO = ck_lin(mix(mix(warna.rgb, vec3(1.0, 0.97, 0.90), inti * 0.55), ck_haze.rgb, h * 0.45 * (1.0 - inti)));
	ALPHA = clamp(max(inti, lingkar + sayat * 0.22) * (1.0 - h * 0.55 * (1.0 - inti)), 0.0, 1.0);
}
