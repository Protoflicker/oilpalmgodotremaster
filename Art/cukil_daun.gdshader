shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled, fog_disabled;
// Daun, kain, dan apa saja yang bisa digerakkan angin. Rupanya dijelaskan di cukil_dasar.gdshaderinc.
#include "cukil_core.gdshaderinc"

uniform vec4 tint = vec4(1.0);
uniform float mark_aspect : hint_range(1.0, 16.0) = 9.0;
uniform float mark_width : hint_range(0.3, 4.0) = 0.9;
uniform float scatter : hint_range(0.0, 1.0) = 0.4;
uniform float wind : hint_range(0.0, 3.0) = 1.0;
uniform float through : hint_range(0.0, 1.0) = 0.45;      // cahaya yang menembus daun

void vertex() {
	// UV2.x: sejauh apa titik ini boleh bergerak, UV2.y: fasenya
	vec3 o = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float t = TIME * ck_haze_range.w + UV2.y * 6.2831 + dot(o.xz, vec2(0.21, 0.17));
	float gust = 0.55 + 0.45 * sin(t * 0.31 + o.x * 0.05);
	vec3 push = vec3(sin(t * 1.1), 0.35 * sin(t * 1.7 + 1.3), cos(t * 0.9)) * UV2.x * wind * gust;
	VERTEX += inverse(mat3(MODEL_MATRIX)) * push;
}

void fragment() {
	float d = length(VERTEX);
	v_cut = ck_prepare(UV, mark_aspect, mark_width, scatter, d);
	v_cut.z *= 0.7;
	vec3 a = ck_lin(COLOR.rgb * tint.rgb);
	vec3 wn = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 wp = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 h = ck_distance(d, wp - CAMERA_POSITION_WORLD, wp.y);
	ALBEDO = a * (1.0 - h.a);
	EMISSION = mix(ck_sky_part(a, wn), h.rgb, h.a);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float power = max(LIGHT_COLOR.r, max(LIGHT_COLOR.g, LIGHT_COLOR.b)) / PI;
	vec3 hue = LIGHT_COLOR / max(power * PI, 1e-4);
	float d = dot(NORMAL, LIGHT);
	float e = max(clamp(d, 0.0, 1.0), clamp(-d, 0.0, 1.0) * through) * ATTENUATION * power;
	DIFFUSE_LIGHT += hue * ck_tone(ck_rata(v_cut, LIGHT_IS_DIRECTIONAL, ATTENUATION), e);
}
