shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled, fog_disabled;
// Air terbuka: sungai dan genangan lepas. Hitam, dengan torehan mendatar di tempat langit terpantul.
#include "cukil_core.gdshaderinc"

uniform float bank : hint_range(0.0, 4.0) = 0.0;   // lebar (m) cahaya pecah di sepanjang kedua tepi
uniform float half_width = 8.0;
uniform float rain : hint_range(0.0, 1.0) = 0.0;
uniform bool pool = false;                         // bulatkan tepinya, untuk genangan

varying vec3 v_w;
varying vec2 v_l;

void vertex() {
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_l = VERTEX.xz;
}

void fragment() {
	vec2 p = v_w.xz;
	float n2 = ck_noise(p * 0.6 + 5.0);
	vec2 uv = vec2(p.y + (n2 - 0.5) * 0.25, p.x);
	v_cut = ck_prepare_px(uv, length(vec2(dFdx(p.y), dFdy(p.y))), 9.0, 1.0, 0.6);
	if (pool) {
		vec2 q = (UV - 0.5) * 2.0;
		float r = length(q) + (ck_noise(p * 1.3) - 0.5) * 0.5 + (v_cut.x - 0.5) * 0.12;
		if (r > 0.86) {
			discard;
		}
	}
	vec3 wv = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	float graze = pow(1.0 - clamp(wv.y, 0.0, 1.0), 3.0);
	float sky = ck_water(p, v_cut, graze);
	if (bank > 0.0) {
		float edge = clamp((abs(v_l.y) - (half_width - bank)) / bank, 0.0, 1.0);
		float lap = ck_noise(vec2(p.x * 0.8 - TIME * 0.2, TIME * 0.13));
		sky = max(sky, step(v_cut.x + 0.25, edge * (0.55 + 0.8 * lap)));
	}
	vec3 e = mix(ck_lin(ck_ink.rgb) * 0.8, ck_lin(mix(ck_ink.rgb, ck_haze.rgb, 0.9)), sky);
	float d = length(VERTEX);
	if (rain > 0.0 && d < 22.0) {
		e += ck_lin(ck_haze.rgb) * ck_rain(p) * rain * (1.0 - d / 22.0) * 1.8;
	}
	float h = ck_layers(v_cut, d);
	ALBEDO = ck_lin(mix(ck_haze.rgb, vec3(0.9), 0.35)) * (1.0 - h);
	EMISSION = mix(e, ck_lin(ck_haze.rgb), h);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float power = max(LIGHT_COLOR.r, max(LIGHT_COLOR.g, LIGHT_COLOR.b)) / PI;
	vec3 hue = LIGHT_COLOR / max(power * PI, 1e-4);
	float s = pow(clamp(dot(reflect(-LIGHT, NORMAL), VIEW), 0.0, 1.0), 26.0) * ATTENUATION * power * 1.6;
	DIFFUSE_LIGHT += hue * ck_tone(v_cut, s, 0.05, 0.9);
}
