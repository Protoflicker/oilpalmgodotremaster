class_name KartuPetunjuk
extends Control
## Satu petunjuk latihan pada satu waktu, di bawah nota timbang, dengan tombol yang sedang terpasang.

const LEBAR := 384.0

var teks: String = ""
var tombol: Array[String] = []
var nomor: int = 1
var jumlah: int = 7
var _masuk := 0.0
var _beres := 0.0                      # > 0: langkahnya baru selesai, centangnya tampil sebentar

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

func tampilkan(t: String, k: Array[String], n: int, dari: int) -> void:
	teks = t
	tombol = k
	nomor = n
	jumlah = dari
	_masuk = 0.0
	_beres = 0.0
	visible = true
	queue_redraw()

## Kalimat dan tombolnya saja, tanpa memunculkan kartunya lagi: bahasa atau tombolnya diganti di tengah langkah.
func tulis(t: String, k: Array[String]) -> void:
	if t != teks or k != tombol:
		teks = t
		tombol = k
		queue_redraw()

func centang() -> void:
	_beres = 0.001
	queue_redraw()

func _process(delta: float) -> void:
	if not visible:
		return
	if _masuk < 1.0:
		_masuk = minf(_masuk + delta * 5.0, 1.0)
		queue_redraw()
	if _beres > 0.0 and _beres < 1.0:
		_beres = minf(_beres + delta * 6.0, 1.0)
		queue_redraw()

func _draw() -> void:
	var tinta := Cetak.tinta()
	var terang := Cetak.terang()
	var u := 29
	var dalam := LEBAR - 48.0
	var ht := Cetak.TEKS.get_multiline_string_size(teks, HORIZONTAL_ALIGNMENT_LEFT, dalam, u).y
	var h := 62.0 + ht + (58.0 if not tombol.is_empty() else 0.0) + 16.0
	draw_set_transform(Vector2(-40.0 * (1.0 - smoothstep(0.0, 1.0, _masuk)), 0.0), 0.0)
	Cetak.papan(self, Rect2(0, 0, LEBAR, h), tinta, 61, 3.4, 0.5)
	Cetak.tulis(self, Cetak.TEBAL, Vector2(24, 40), Loc.t("train_step") % [nomor, jumlah], 24, Cetak.KUNING)
	draw_multiline_string(Cetak.TEKS, Vector2(24, 62 + u * 0.9), teks, HORIZONTAL_ALIGNMENT_LEFT, dalam, u, -1, terang)
	var x := 24.0
	for t in tombol:
		var w := maxf(Cetak.lebar_teks(Cetak.TEBAL, t, 26) + 24.0, 46.0)
		var r := Rect2(x, 62.0 + ht + 14.0, w, 44)
		Cetak.isi(self, Cetak.tepi(r, 7, 1.8), Cetak.kertas())
		Cetak.tulis(self, Cetak.TEBAL, Vector2(x, r.position.y + 32), t, 26, tinta, HORIZONTAL_ALIGNMENT_CENTER, w)
		x += w + 10.0
	if _beres > 0.0:
		var c := Vector2(LEBAR - 46.0, 36.0)
		Cetak.gores(self, c + Vector2(-14, -2), c + Vector2(-2, 14), 11.0, terang)
		if _beres > 0.4:
			Cetak.gores(self, c + Vector2(-6, 14), c + Vector2(24, -26) * minf(_beres * 1.2, 1.0), 11.0, terang)
