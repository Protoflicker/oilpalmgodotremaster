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
	float d = length(VERTEX);
	v_cut = ck_prepare(UV, mark_aspect, mark_width, scatter, d);
	v_cut.z *= 1.0 - clean;
	vec3 a = ck_lin(COLOR.rgb * tint.rgb);
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 wp = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 h = ck_distance(d, wp - CAMERA_POSITION_WORLD, wp.y);
	h.a *= haze;
	ALBEDO = a * (1.0 - h.a);
	vec3 redup = mix(ck_lin(ck_ink.rgb), ck_sky_part(a, wn), langit);
	EMISSION = mix(redup + a * glow, h.rgb, h.a);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float power = max(LIGHT_COLOR.r, max(LIGHT_COLOR.g, LIGHT_COLOR.b)) / PI;
	vec3 hue = LIGHT_COLOR / max(power * PI, 1e-4);
	float e = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * power;
	DIFFUSE_LIGHT += hue * ck_tone(ck_rata(v_cut, LIGHT_IS_DIRECTIONAL, ATTENUATION), e);
}
