shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Satu garis hujan: torehan tipis yang miring. Yang terlalu dekat dibuang supaya tidak menjadi tirai abu-abu.
#include "cukil_dasar.gdshaderinc"

void vertex() {
	// berdiri tegak dan berputar pada sumbu tegak menghadap kamera
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 to = CAMERA_POSITION_WORLD - o;
	vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), to));
	vec3 w = o + side * VERTEX.x + (vec3(0.10, 1.0, 0.04)) * VERTEX.y;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
}

void fragment() {
	float d = length(VERTEX);
	float taper = sin(3.14159 * UV.y);
	if (abs(UV.x - 0.5) * 2.0 > taper || d < 2.4) {
		discard;
	}
	float f = clamp((d - 2.0) / 22.0, 0.0, 1.0);
	ALBEDO = ck_lin(mix(mix(ck_haze.rgb, vec3(0.92, 0.95, 0.92), 0.38), ck_haze.rgb, f));
}
