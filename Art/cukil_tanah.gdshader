shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled, fog_disabled;
// Tanah kebun. Peta yang dilukis Script/Kebun.gd menentukan apa yang ada di mana:
//   merah  laterit terbuka: jalan, pasar pikul, piringan di pangkal setiap sawit
//   hijau  bekas roda
//   biru   air: parit dan genangan
//   alfa   sayatan searah utara-selatan, bukan timur-barat
// Tebing yang curam selalu tanah terbuka.
#include "cukil_core.gdshaderinc"

uniform sampler2D denah : filter_linear_mipmap, repeat_disable, hint_default_black;
uniform vec4 denah_area = vec4(-256.0, -128.0, 0.001953125, 0.005);  // sudut (m), 1/ukuran
uniform vec4 soil = vec4(0.52, 0.345, 0.250, 1.0);
uniform vec4 soil_dark = vec4(0.42, 0.275, 0.215, 1.0);
uniform vec4 weeds = vec4(0.33, 0.42, 0.24, 1.0);
uniform vec4 weeds_light = vec4(0.43, 0.51, 0.28, 1.0);
uniform vec4 litter = vec4(0.41, 0.33, 0.22, 1.0);
uniform float rain : hint_range(0.0, 1.0) = 0.0;

varying vec3 v_w;
varying float v_wet;

void vertex() {
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = v_w.xz;
	float d = length(VERTEX);
	vec4 m = texture(denah, (p - denah_area.xy) * denah_area.zw);
	float n1 = ck_noise(p * 0.052);
	float n2 = ck_noise(p * 0.19 + 11.0);
	float n3 = ck_noise(p * 0.95 + 3.0);
	float n4 = ck_noise(p * 3.1 + 7.0);

	// torehan panjang mendatar; di jalan utara-selatan arahnya ikut berbelok
	float ns = step(0.5, m.a);
	float wobble = (n2 - 0.5) * 0.6 + (n3 - 0.5) * 0.10;
	vec2 uv = mix(vec2(p.y + wobble, p.x), vec2(p.x + wobble, p.y), ns);
	float px = mix(length(vec2(dFdx(p.y), dFdy(p.y))), length(vec2(dFdx(p.x), dFdy(p.x))), ns);
	v_cut = ck_prepare_px(uv, px, 7.0, 1.3, 0.5, d);

	float rag = (n3 - 0.5) * 0.34 + (n4 - 0.5) * 0.16;    // tepinya dipotong tangan, bukan digaris
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	// tebing yang terlalu curam untuk ditumbuhi rumput
	float curam = smoothstep(0.79, 0.73, wn.y + (n2 - 0.5) * 0.16 + rag * 0.22);
	float bare = max(smoothstep(0.46, 0.54, m.r + rag), curam);
	float rut = smoothstep(0.42, 0.58, m.g + rag * 0.5);
	v_wet = step(0.5, m.b + rag * 0.35);

	// bidang luas berwarna rata
	float g = n1 * 0.62 + n2 * 0.38 + rag * 0.10;
	vec3 cover = mix(litter.rgb, weeds.rgb, smoothstep(0.36, 0.41, g));
	cover = mix(cover, weeds_light.rgb, smoothstep(0.60, 0.65, g) * 0.8);
	vec3 earth = mix(soil.rgb, soil_dark.rgb, max(smoothstep(0.58, 0.64, n2 + rag * 0.2) * 0.55, rut * 0.75));
	vec3 a = mix(cover, earth, bare);
	// beberapa torehan lepas di tepi jalan, seperti rumput yang digambar dengan satu goresan
	float tepi = 1.0 - smoothstep(0.05, 0.36, abs(m.r + rag - 0.5));
	a = mix(a, mix(weeds_light.rgb, soil.rgb, bare * 0.6), step(v_cut.x, 0.30 * tepi) * v_cut.z * 0.55);

	a = ck_lin(a);
	vec3 e = ck_sky_part(a, wn);
	if (v_wet > 0.5) {
		vec3 wv = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
		float graze = pow(1.0 - clamp(wv.y, 0.0, 1.0), 3.0);
		a = ck_lin(mix(ck_haze.rgb, vec3(0.9), 0.35));
		e = mix(ck_lin(ck_ink.rgb), ck_lin(ck_haze.rgb), ck_water(p, v_cut, graze) * 0.8);
	}
	if (rain > 0.0 && d < 22.0) {
		e += ck_lin(ck_haze.rgb) * ck_rain(p) * rain * (1.0 - d / 22.0) * 0.7;
	}
	vec4 h = ck_distance(d, v_w - CAMERA_POSITION_WORLD, v_w.y);
	ALBEDO = a * (1.0 - h.a);
	EMISSION = mix(e, h.rgb, h.a);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float power = max(LIGHT_COLOR.r, max(LIGHT_COLOR.g, LIGHT_COLOR.b)) / PI;
	vec3 hue = LIGHT_COLOR / max(power * PI, 1e-4);
	if (v_wet > 0.5) {
		// lampu atau bulan terpantul di air sebagai kolom torehan yang putus-putus
		float s = pow(clamp(dot(reflect(-LIGHT, NORMAL), VIEW), 0.0, 1.0), 26.0) * ATTENUATION * power * 1.4;
		DIFFUSE_LIGHT += hue * ck_plate(v_cut, s, 0.45, 0.7) * 0.8;
	} else {
		float e = clamp(dot(NORMAL, LIGHT) * 0.92 + 0.08, 0.0, 1.0) * ATTENUATION * power;
		DIFFUSE_LIGHT += hue * ck_tone(ck_rata(v_cut, LIGHT_IS_DIRECTIONAL, ATTENUATION), e);
	}
}
