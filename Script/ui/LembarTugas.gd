class_name LembarTugas
extends Control
## Lembar tugas. Sebelum mulai: pengarahan lengkap di atas kertas besar. Selama bermain (Tab):
## daftar yang sama, ringkas, dengan centang yang sudah didapat.

signal mulai()

const LEBAR_PENUH := 900.0
const LEBAR_DAFTAR := 600.0

var misi: Misi = null
var pengarahan: bool = false
var _tinggi := 700.0
var _waktu := 0.0
var _tombol: TombolCukil

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

func _ready() -> void:
	_tombol = TombolCukil.new()
	_tombol.di_kertas = true
	_tombol.berpapan = true
	_tombol.focus_mode = Control.FOCUS_ALL
	_tombol.size = Vector2(300, 72)
	_tombol.pressed.connect(func() -> void: mulai.emit())
	add_child(_tombol)

func buka(m: Misi, penuh: bool) -> void:
	misi = m
	pengarahan = penuh
	visible = true
	_tombol.visible = penuh
	_tombol.text = Loc.t("brief_start")
	_tombol.perbarui()
	_tinggi = _hitung_tinggi()
	queue_redraw()
	if penuh:
		_tombol.grab_focus()

func tutup() -> void:
	visible = false

func _process(delta: float) -> void:
	if not visible or pengarahan:
		return
	_waktu += delta
	if _waktu > 0.5:
		_waktu = 0.0
		_tinggi = _hitung_tinggi()
		queue_redraw()

# ===================== TATA LETAK =====================
var _gambar := false                   # false: hanya menghitung tinggi

func _hitung_tinggi() -> float:
	_gambar = false
	return _susun(Vector2.ZERO)

func _lebar() -> float:
	return LEBAR_PENUH if pengarahan else LEBAR_DAFTAR

func _draw() -> void:
	if misi == null:
		return
	var w := _lebar()
	var asal := Vector2(size.x - w - 44.0, 196.0)
	if pengarahan:
		draw_rect(Rect2(Vector2.ZERO, size), Color(Cetak.tinta(), 0.62))
		asal = Vector2((size.x - w) * 0.5, maxf((size.y - _tinggi) * 0.5, 24.0))
	Cetak.lembar(self, Rect2(asal, Vector2(w, _tinggi)), Cetak.kertas(), 53)
	_gambar = true
	_susun(asal)
	if pengarahan:
		_tombol.position = asal + Vector2(w - 352.0, _tinggi - 104.0)

func _tulis(p: Vector2, isi: String, u: int, lebar: float, warna: Color, huruf: Font = Cetak.TEKS) -> float:
	var h := huruf.get_multiline_string_size(isi, HORIZONTAL_ALIGNMENT_LEFT, lebar, u).y
	if _gambar:
		draw_multiline_string(huruf, p + Vector2(0, u * 0.98), isi, HORIZONTAL_ALIGNMENT_LEFT, lebar, u, -1, warna)
	return h

func _baris(p: Vector2, d: Array, u: int, lebar: float) -> float:
	var tinta := Cetak.tinta()
	var pudar := Color(tinta, 0.62)
	var status: int = d[2]
	var gagal := status == Misi.Status.GAGAL
	var h := _tulis(p + Vector2(46, 0), d[0], u, lebar - 46.0, pudar if gagal else tinta)
	if _gambar:
		_kotak(p + Vector2(15, u * 0.68), status)
		if gagal:
			var pj := minf(Cetak.lebar_teks(Cetak.TEKS, d[0], u), lebar - 46.0)
			Cetak.gores(self, p + Vector2(44, u * 0.70), p + Vector2(50 + pj, u * 0.62), 4.0, pudar)
	if d[1] != "":
		h += _tulis(p + Vector2(46, h - 2.0), d[1], int(u * 0.78), lebar - 46.0, pudar) - 2.0
	return h + u * 0.36

func _kotak(c: Vector2, status: int) -> void:
	var tinta := Cetak.tinta()
	Cetak.isi(self, Cetak.tepi(Rect2(c - Vector2(13, 13), Vector2(26, 26)), 4, 1.3), tinta)
	Cetak.isi(self, Cetak.tepi(Rect2(c - Vector2(9, 9), Vector2(18, 18)), 9, 1.1), Cetak.kertas())
	match status:
		Misi.Status.TERCAPAI:
			Cetak.gores(self, c + Vector2(-9, -2), c + Vector2(-1, 9), 7.0, tinta)
			Cetak.gores(self, c + Vector2(-4, 9), c + Vector2(15, -18), 7.0, tinta)
		Misi.Status.GAGAL:
			Cetak.gores(self, c + Vector2(-10, -10), c + Vector2(10, 10), 6.0, Cetak.MERAH)
			Cetak.gores(self, c + Vector2(10, -10), c + Vector2(-10, 10), 6.0, Cetak.MERAH)

## Menyusun seluruh isi dari atas ke bawah dan mengembalikan tinggi lembarnya.
func _susun(asal: Vector2) -> float:
	var tinta := Cetak.tinta()
	var tepi := 52.0 if pengarahan else 30.0
	var w := _lebar() - tepi * 2.0
	var p := asal + Vector2(tepi, 34.0 if pengarahan else 22.0)
	var u := 30 if pengarahan else 26
	var lv := misi.gmm.level_number
	if pengarahan:
		p.y += _tulis(p, Loc.t("lv_%d" % lv), 74, w, tinta, Cetak.TEBAL) + 2.0
		p.y += _tulis(p, Loc.t("lv_%d_note" % lv), 28, w, Color(tinta, 0.75)) + 22.0
	p.y += _tulis(p, Loc.t("sheet_main"), 25, w, Cetak.MERAH, Cetak.TEBAL) + 8.0
	for d in misi.utama():
		p.y += _baris(p, d, u, w)
	p.y += 14.0
	p.y += _tulis(p, Loc.t("sheet_extra") % Cetak.ribuan(GameState.HARGA_TUJUAN), 25, w, Cetak.MERAH, Cetak.TEBAL) + 8.0
	for d in misi.daftar():
		p.y += _baris(p, d, u, w)
	if pengarahan:
		p.y += 14.0
		p.y += _tulis(p, Loc.t("sheet_tonight"), 25, w, Cetak.MERAH, Cetak.TEBAL) + 6.0
		p.y += _tulis(p, misi.penghuni() + " " + misi.kabar_acara(), 28, w, tinta) + 14.0
		p.y += 92.0
		if _gambar:
			_tulis(Vector2(asal.x + tepi, asal.y + _tinggi - 82.0), Loc.t("sheet_hint") % Settings.nama_tombol("task_list"), 24, w - 330.0, Color(tinta, 0.7))
	return p.y - asal.y + 16.0
