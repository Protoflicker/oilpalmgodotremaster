shader_type canvas_item;
// Pergantian layar: tinta digilas miring menutupi kertas, lalu terangkat lagi.
// Tiap lajur sayatan datang sedikit lebih dulu atau lebih lambat daripada tetangganya.
uniform float tutup : hint_range(0.0, 1.0) = 0.0;
uniform vec4 warna : source_color = vec4(0.03, 0.03, 0.05, 1.0);
uniform float balik = 0.0;          // 0: menutup dari kiri, 1: membuka ke kanan
uniform vec2 layar = vec2(1920.0, 1080.0);

float acak(float n) { return fract(sin(n * 91.345) * 47453.545); }

void fragment() {
	vec2 p = UV * layar;
	float lebar = 34.0;
	// lajur miring sekitar 12 derajat
	float v = p.y + p.x * 0.21;
	float lajur = floor(v / lebar);
	float dalam = abs(fract(v / lebar) - 0.5) * 2.0;       // 0 di tengah lajur, 1 di tepinya
	float x = p.x / layar.x;
	float maju = tutup * 1.75 - acak(lajur) * 0.40 - dalam * dalam * 0.22;
	float a;
	if (balik < 0.5) {
		a = step(x, maju);
	} else {
		float lepas = (1.0 - tutup) * 1.75 - acak(lajur + 7.0) * 0.40 - (1.0 - dalam * dalam) * 0.22;
		a = step(lepas, x);
	}
	COLOR = vec4(warna.rgb, a);
}
