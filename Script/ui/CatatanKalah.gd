class_name CatatanKalah
extends Control
## Isi layar kalah di bawah judulnya: apa yang terjadi, secarik kertas berisi saran, dan muatan yang
## sudah masuk ke truk dibanding kuotanya.

const LEBAR := 600.0
const N := 10

var cerita: String = ""
var saran: String = ""
var kg: int = 0
var kuota: int = 0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func isi(sebab: String, data: Dictionary) -> void:
	cerita = CeritaKalah.cerita(sebab, data)
	saran = CeritaKalah.saran(sebab, data)
	kg = int(data.get("kg", 0))
	kuota = int(data.get("kuota", 0))
	queue_redraw()

func _tinggi_teks(teks: String, u: int, lebar: float) -> float:
	return Cetak.TEKS.get_multiline_string_size(teks, HORIZONTAL_ALIGNMENT_LEFT, lebar, u).y

func _draw() -> void:
	var terang := Cetak.terang()
	var tinta := Cetak.tinta()
	var kertas := Cetak.kertas()
	draw_multiline_string(Cetak.TEKS, Vector2(0, 32), cerita, HORIZONTAL_ALIGNMENT_LEFT, LEBAR, 36, -1, terang)
	var y := _tinggi_teks(cerita, 36, LEBAR) + 28.0

	# saran di atas kertas, miring sedikit seperti diselipkan
	var dalam := LEBAR - 48.0
	var h := _tinggi_teks(saran, 30, dalam) + 72.0
	draw_set_transform(Vector2(0, y), -0.012)
	Cetak.lembar(self, Rect2(-6, 0, LEBAR + 6, h), kertas, 47)
	Cetak.tulis(self, Cetak.TEBAL, Vector2(18, 38), Loc.t("tip_title"), 26, Cetak.MERAH)
	draw_multiline_string(Cetak.TEKS, Vector2(18, 74), saran, HORIZONTAL_ALIGNMENT_LEFT, dalam, 30, -1, tinta)
	draw_set_transform(Vector2.ZERO)
	y += h + 44.0

	# muatan
	Cetak.tulis(self, Cetak.TEKS, Vector2(0, y), Loc.t("lose_loaded") % [kg, kuota], 32, terang)
	var penuh := clampf(float(kg) / maxf(kuota, 1.0), 0.0, 1.0) * N
	for i in N:
		var ada := penuh >= i + 0.5
		Cetak.tandan(self, Vector2(20 + i * 48.0, y + 40.0), 42.0, Cetak.PANAS if ada else Color(terang.lerp(tinta, 0.72), 1.0), tinta)
	custom_minimum_size.y = y + 66.0
