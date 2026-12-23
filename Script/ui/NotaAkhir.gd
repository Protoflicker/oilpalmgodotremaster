@tool
class_name NotaAkhir
extends Control
## Nota pembayaran setelah lolos: buah, sisa waktu, tujuan tambahan, jumlah yang diterima, uang
## yang terkumpul, hasil terbaik di level ini, dan stempel lunas.

var nomor: int = 2
var baris: Array = [["Buah matang", "126 kg x Rp2.000", "252.000"], ["Sisa waktu", "88 detik x Rp50", "4.400"]]
var jumlah: String = "256.400"
var uang: String = "Rp256.400"
var terbaik: String = ""
var rekor: bool = false
var _skala_cap := 1.0
var _cap := true

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func isi(n: int, b: Array, j: String, u: String, t: String = "", r: bool = false) -> void:
	nomor = n
	baris = b
	jumlah = j
	uang = u
	terbaik = t
	rekor = r
	_cap = false
	queue_redraw()
	var tw := create_tween()
	tw.tween_interval(0.55)
	tw.tween_callback(func() -> void:
		_cap = true
		Bunyi.ui("stempel", 0.0, 0.8))
	tw.tween_method(func(v: float) -> void:
		_skala_cap = v
		queue_redraw(), 2.3, 1.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

func _t(kunci: String) -> String:
	return kunci if Engine.is_editor_hint() else Loc.t(kunci)

func _garis(y: float) -> void:
	var n := 19
	Cetak.mulai(self)
	for i in n:
		var x := 40.0 + i * (size.x - 80.0) / n
		Cetak.gores(self, Vector2(x, y + (i % 3)), Vector2(x + (size.x - 80.0) / n * 0.8, y + (i % 2)), 2.8, Color(Cetak.tinta(), 0.6))
	Cetak.selesai()

func _draw() -> void:
	var tinta := Cetak.tinta()
	var pudar := Color(tinta, 0.64)
	var kertas := Cetak.kertas()
	Cetak.lembar(self, Rect2(Vector2.ZERO, size), kertas, 73, Vector2(9, 11))
	var kanan := size.x - 80.0
	Cetak.tulis(self, Cetak.TEBAL, Vector2(40, 78), _t("slip_title"), 40, tinta)
	Cetak.tulis(self, Cetak.TEKS, Vector2(40, 76), "No. 2" if Engine.is_editor_hint() else Loc.t("slip_no") % nomor, 30, Cetak.MERAH, HORIZONTAL_ALIGNMENT_RIGHT, kanan)
	_garis(104)
	var y := 158.0
	for b in baris:
		Cetak.tulis(self, Cetak.TEKS, Vector2(40, y), b[0], 32, tinta)
		Cetak.tulis(self, Cetak.TEKS, Vector2(40, y), b[2], 32, tinta, HORIZONTAL_ALIGNMENT_RIGHT, kanan)
		Cetak.tulis(self, Cetak.TEKS, Vector2(40, y + 33), b[1], 23, pudar)
		y += 88.0
	_garis(y - 22.0)
	y += 44.0
	Cetak.tulis(self, Cetak.TEKS, Vector2(40, y), _t("row_total"), 32, tinta)
	var w := Cetak.lebar_angka(jumlah, 58)
	Cetak.angka(self, Vector2(40 + kanan - w, y + 8), jumlah, 58, tinta)
	Cetak.tulis(self, Cetak.TEKS, Vector2(40 + kanan - w - 46, y + 8), "Rp", 34, tinta)
	Cetak.tulis(self, Cetak.TEKS, Vector2(40, size.y - 78), _t("row_money"), 26, pudar)
	Cetak.tulis(self, Cetak.TEKS, Vector2(40, size.y - 78), uang, 26, pudar, HORIZONTAL_ALIGNMENT_RIGHT, kanan)
	Cetak.tulis(self, Cetak.TEKS, Vector2(40, size.y - 40), _t("row_record" if rekor else "row_best"), 26, Cetak.MERAH if rekor else pudar)
	Cetak.tulis(self, Cetak.TEKS, Vector2(40, size.y - 40), terbaik, 26, Cetak.MERAH if rekor else pudar, HORIZONTAL_ALIGNMENT_RIGHT, kanan)
	if _cap:
		Cetak.stempel(self, Vector2(size.x * 0.32, y + 74), _t("stamp_paid"), 54, kertas, -0.17, 8, _skala_cap)
