shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled, fog_disabled;
// Tanah kebun. Peta yang dilukis Script/Kebun.gd menentukan apa yang ada di mana:
//   merah  laterit terbuka: jalan, pasar pikul, piringan di pangkal setiap sawit
//   hijau  bekas roda
//   biru   air: parit dan genangan
//   alfa   sayatan searah utara-selatan, bukan timur-barat
#include "cukil_core.gdshaderinc"

uniform sampler2D denah : filter_linear_mipmap, repeat_disable, hint_default_black;
uniform vec4 denah_area = vec4(-256.0, -128.0, 0.001953125, 0.005);  // sudut (m), 1/ukuran
uniform vec4 soil = vec4(0.60, 0.33, 0.20, 1.0);
uniform vec4 soil_dark = vec4(0.36, 0.20, 0.15, 1.0);
uniform vec4 weeds = vec4(0.25, 0.31, 0.15, 1.0);
uniform vec4 litter = vec4(0.34, 0.25, 0.15, 1.0);
uniform float rain : hint_range(0.0, 1.0) = 0.0;

varying vec3 v_w;
varying float v_wet;

void vertex() {
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = v_w.xz;
	vec4 m = texture(denah, (p - denah_area.xy) * denah_area.zw);
	float n1 = ck_noise(p * 0.09);
	float n2 = ck_noise(p * 0.37 + 11.0);
	float n3 = ck_noise(p * 1.7 + 3.0);

	// sayatan panjang mendatar; di jalan utara-selatan arahnya ikut berbelok
	float ns = step(0.5, m.a);
	float wobble = (n2 - 0.5) * 0.6 + (n3 - 0.5) * 0.10;
	vec2 uv = mix(vec2(p.y + wobble, p.x), vec2(p.x + wobble, p.y), ns);
	float px = mix(length(vec2(dFdx(p.y), dFdy(p.y))), length(vec2(dFdx(p.x), dFdy(p.x))), ns);
	v_cut = ck_prepare_px(uv, px, 6.0, 1.15, 0.75);
	float raw = v_cut.x;
	float rag = (raw - 0.5) * 0.42 + (n3 - 0.5) * 0.34;   // tepinya disayat, bukan digaris

	float bare = step(0.5 + rag, m.r);
	float rut = step(0.5 + rag * 0.6, m.g);
	v_wet = step(0.5 + rag * 0.35, m.b);

	vec3 cover = mix(litter.rgb, weeds.rgb, step(0.45 + rag, n1 * 0.55 + n2 * 0.45));
	vec3 earth = mix(soil.rgb, soil_dark.rgb, max(step(0.62 + rag, n2), rut));
	vec3 a = mix(cover, earth, bare);
	// gulma hampir tidak disayat, sehingga jalan dan piringan menjadi bagian terang cetakan
	v_cut.x += mix(0.18 + (1.0 - n1) * 0.55, (1.0 - n2) * 0.16 + rut * 0.18, bare);

	vec3 wv = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	float graze = pow(1.0 - clamp(wv.y, 0.0, 1.0), 3.0);
	a = ck_lin(a);
	vec3 e = ck_sky_part(v_cut, a, vec3(0.0, 0.25 + (n3 - 0.5) * 1.1, 0.0));
	if (v_wet > 0.5) {
		v_cut.x = raw;
		a = ck_lin(mix(ck_haze.rgb, vec3(0.9), 0.35));
		e = mix(ck_lin(ck_ink.rgb), ck_lin(mix(ck_ink.rgb, ck_haze.rgb, 0.85)), ck_water(p, v_cut, graze));
	}
	float d = length(VERTEX);
	if (rain > 0.0 && d < 22.0) {
		e += ck_lin(ck_haze.rgb) * ck_rain(p) * rain * (1.0 - d / 22.0) * 1.5;
	}
	float h = ck_layers(v_cut, d);
	ALBEDO = a * (1.0 - h);
	EMISSION = mix(e, ck_lin(ck_haze.rgb), h);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float power = max(LIGHT_COLOR.r, max(LIGHT_COLOR.g, LIGHT_COLOR.b)) / PI;
	vec3 hue = LIGHT_COLOR / max(power * PI, 1e-4);
	if (v_wet > 0.5) {
		// lampu atau bulan terpantul di air sebagai kolom torehan yang putus-putus
		float s = pow(clamp(dot(reflect(-LIGHT, NORMAL), VIEW), 0.0, 1.0), 26.0) * ATTENUATION * power * 1.6;
		DIFFUSE_LIGHT += hue * ck_tone(v_cut, s, 0.05, 0.9);
	} else {
		float e = clamp(dot(NORMAL, LIGHT) * 0.9 + 0.1, 0.0, 1.0) * ATTENUATION * power;
		// dua papan yang dicetak bertumpuk: nada tengah dan nada terang
		DIFFUSE_LIGHT += hue * (ck_tone(v_cut, e, 0.02, 0.34) * 0.42 + ck_tone(v_cut, e, 0.34, 1.05) * 0.58);
	}
}
