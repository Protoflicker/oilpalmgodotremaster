class_name LembarBaca
extends Control
## Selembar kertas di depan mata: surat, barang yang ditemukan, atau papan tulis di depan gardu.
## Permainan berhenti selama dibaca. Kalimat pemain sendiri ditulis di bawah kertasnya, di atas tinta.

signal ditutup

enum Gaya { KERTAS, BARANG, PAPAN }

const LEBAR := 900.0
const TEPI := 74.0

var gaya: Gaya = Gaya.KERTAS
var judul := ""
var sub := ""
var isi := ""
var kataku := ""
var kaki := ""

var _r := Rect2()
var _ukuran := 30
var _naik := 0.0
var _umur := 0.0
var _ajakan: Ajakan


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_ajakan = Ajakan.new()
	_ajakan.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_ajakan.offset_left = -400
	_ajakan.offset_right = 400
	_ajakan.offset_top = -92
	_ajakan.offset_bottom = -26
	add_child(_ajakan)


## teks: isi kertas, dan setelah baris "~" apa yang dipikirkan pemain.
func buka(g: Gaya, judul_: String, teks: String, sub_: String = "", kaki_: String = "") -> void:
	gaya = g
	judul = judul_
	sub = sub_
	kaki = kaki_
	var potong := teks.split("\n~\n")
	isi = potong[0].strip_edges()
	kataku = potong[1].strip_edges() if potong.size() > 1 else ""
	_naik = 0.0
	_umur = 0.0
	visible = true
	_ajakan.atur(Cerita.t("tutup_kertas") if g != Gaya.PAPAN else Cerita.t("tas_tutup"), Settings.nama_tombol("harvest"))
	_susun()
	Bunyi.ui("kertas" if g != Gaya.PAPAN else "tanam", -4.0)


func _susun() -> void:
	var lebar := LEBAR if gaya != Gaya.BARANG else 780.0
	_ukuran = 40 if gaya == Gaya.PAPAN else 31
	var kepala := 0.0
	if gaya == Gaya.BARANG and judul != "":
		kepala = 122.0 if sub != "" else 84.0
	var tinggi := 0.0
	while true:
		tinggi = _tinggi(isi, lebar - TEPI * 2.0, _ukuran) + TEPI * 1.7 + kepala + (54.0 if kaki != "" else 0.0)
		if tinggi < 800.0 or _ukuran <= 22:
			break
		_ukuran -= 1
	var bawah := (_tinggi(kataku, 1000.0, 32) + 64.0) if kataku != "" else 0.0
	var y := maxf((size.y - 70.0 - tinggi - bawah) * 0.5, 84.0 if judul != "" and gaya == Gaya.KERTAS else 40.0)
	_r = Rect2((size.x - lebar) * 0.5, y, lebar, tinggi)
	queue_redraw()


func _tinggi(teks: String, lebar: float, u: int) -> float:
	return Cetak.TEKS.get_multiline_string_size(teks, HORIZONTAL_ALIGNMENT_LEFT, lebar, u).y if teks != "" else 0.0


func _notification(apa: int) -> void:
	if apa == NOTIFICATION_RESIZED and visible:
		_susun()


func _process(delta: float) -> void:
	if not visible:
		return
	_umur += delta
	if _naik < 1.0:
		_naik = minf(_naik + delta * 5.0, 1.0)
		queue_redraw()


func _draw() -> void:
	var f := 1.0 - pow(1.0 - _naik, 3.0)
	draw_rect(Rect2(Vector2.ZERO, size), Cetak.tinta(0.84 * f))
	var geser := Vector2(0, 46.0 * (1.0 - f))
	var r := Rect2(_r.position + geser, _r.size)
	var papan := gaya == Gaya.PAPAN
	var huruf := Cetak.terang() if papan else Cetak.tinta()
	if papan:
		Cetak.papan(self, r.grow(16.0), Cetak.tinta().lerp(Cetak.kertas(), 0.30), 12, 4.0, 0.4)
		Cetak.papan(self, r, Cetak.tinta().lerp(Color("#1d2b27"), 0.5), 13, 3.0, 0.0)
	else:
		Cetak.lembar(self, r, Cetak.kertas(), hash(judul) % 97 + 1, Vector2(9, 11))
		if gaya == Gaya.KERTAS:
			_lipatan(r)
	var x := r.position.x + TEPI
	var y := r.position.y + TEPI * 0.72
	if gaya == Gaya.BARANG and judul != "":
		Cetak.tulis(self, Cetak.TEBAL, Vector2(x, y + 50.0), judul, 58, huruf)
		Cetak.tulis(self, Cetak.TEKS, Vector2(x, y + 92.0), sub, 30, Color(huruf, 0.72))
		y += 122.0 if sub != "" else 84.0
	elif gaya == Gaya.KERTAS and judul != "":
		Cetak.tulis(self, Cetak.TEBAL, Vector2(r.position.x, r.position.y - 26.0), judul, 40, Cetak.terang())
	draw_multiline_string(Cetak.TEKS, Vector2(x, y + Cetak.TEKS.get_ascent(_ukuran)), isi, HORIZONTAL_ALIGNMENT_CENTER if papan else HORIZONTAL_ALIGNMENT_LEFT, r.size.x - TEPI * 2.0, _ukuran, -1, huruf)
	if kaki != "":
		Cetak.tulis(self, Cetak.TEKS, Vector2(x, r.end.y - 30.0), kaki, 26, Color(huruf, 0.66), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - TEPI * 2.0)
	if kataku != "":
		var a := clampf((_umur - 0.55) * 2.2, 0.0, 1.0)
		if a < 1.0:
			queue_redraw()
		draw_multiline_string(Cetak.TEKS, Vector2((size.x - 1000.0) * 0.5, r.end.y + 44.0 + Cetak.TEKS.get_ascent(32)), kataku, HORIZONTAL_ALIGNMENT_CENTER, 1000.0, 32, -1, Cetak.terang(a))


## Bekas lipatan surat: dua garis tipis dan sudut yang lecek.
func _lipatan(r: Rect2) -> void:
	Cetak.mulai(self)
	var w := Color(Cetak.tinta(), 0.13)
	for k: float in [0.335, 0.665]:
		var y := r.position.y + r.size.y * k
		Cetak.gores(self, Vector2(r.position.x + 10.0, y), Vector2(r.position.x + r.size.x * 0.46, y + 2.0), 3.0, w)
		Cetak.gores(self, Vector2(r.position.x + r.size.x * 0.5, y + 1.0), Vector2(r.end.x - 12.0, y - 2.0), 3.0, w)
	Cetak.gores(self, Vector2(r.end.x - 74.0, r.position.y + 6.0), Vector2(r.end.x - 8.0, r.position.y + 62.0), 3.5, w)
	Cetak.selesai()


func _input(event: InputEvent) -> void:
	if not visible or _umur < 0.22:
		return
	if event.is_action_pressed("harvest") or event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel") \
			or event.is_action_pressed("pause") or Settings.baru_ditekan(event, "shoot") or event.is_action_pressed("task_list"):
		get_viewport().set_input_as_handled()
		visible = false
		Bunyi.ui("kertas", -9.0, 1.2)
		ditutup.emit()
