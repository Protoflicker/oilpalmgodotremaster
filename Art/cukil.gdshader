shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled, fog_disabled;
// Benda padat: kayu, logam, kulit, tanah, batu. Rupanya dijelaskan di cukil_dasar.gdshaderinc.
#include "cukil_core.gdshaderinc"

uniform vec4 tint = vec4(1.0);
uniform float glow : hint_range(0.0, 4.0) = 0.0;          // cahaya dari dirinya sendiri
uniform float mark_aspect : hint_range(1.0, 16.0) = 6.0;  // panjang sayatan dibagi lebarnya
uniform float mark_width : hint_range(0.3, 4.0) = 1.0;
uniform float scatter : hint_range(0.0, 1.0) = 0.35;
uniform float clean : hint_range(0.0, 1.0) = 0.0;         // 1: rata tanpa sayatan (cat, tulisan)
uniform float haze : hint_range(0.0, 1.0) = 1.0;
uniform float langit : hint_range(0.0, 1.0) = 1.0;        // cahaya langit yang sampai ke sini; di dalam rumah tinggal sebagian

void fragment() {
	v_cut = ck_prepare(UV, mark_aspect, mark_width, scatter);
	v_cut.x = mix(v_cut.x, 0.22, clean);
	vec3 a = ck_lin(COLOR.rgb * tint.rgb);
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float h = ck_layers(v_cut, length(VERTEX)) * haze;
	ALBEDO = a * (1.0 - h);
	vec3 redup = mix(ck_lin(ck_ink.rgb), ck_sky_part(v_cut, a, wn), langit);
	EMISSION = mix(redup + a * glow, ck_lin(ck_haze.rgb), h);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float power = max(LIGHT_COLOR.r, max(LIGHT_COLOR.g, LIGHT_COLOR.b)) / PI;
	vec3 hue = LIGHT_COLOR / max(power * PI, 1e-4);
	float e = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * power;
	// dua papan yang dicetak bertumpuk: nada tengah dan nada terang
	DIFFUSE_LIGHT += hue * (ck_tone(v_cut, e, 0.02, 0.34) * 0.42 + ck_tone(v_cut, e, 0.34, 1.05) * 0.58);
}
