class_name TokoAlat
extends Control
## Toko alat di layar pilih level: lima barang yang dibeli sekali dan dipakai di semua level.

signal ditutup()

const UKURAN := Vector2(1060, 736)
const BARIS := 104.0
const ATAS := 150.0

var _tombol: Dictionary = {}           # nama alat -> TombolCukil
var _kembali: TombolCukil

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for nama in GameState.DAFTAR_ALAT:
		var t := TombolCukil.new()
		t.di_kertas = true
		t.berpapan = true
		t.focus_mode = Control.FOCUS_ALL
		t.size = Vector2(230, 58)
		t.pressed.connect(_beli.bind(nama))
		add_child(t)
		_tombol[nama] = t
	_kembali = TombolCukil.new()
	_kembali.di_kertas = true
	_kembali.focus_mode = Control.FOCUS_ALL
	_kembali.size = Vector2(230, 58)
	_kembali.pressed.connect(tutup)
	add_child(_kembali)
	resized.connect(func() -> void:
		if visible: _perbarui())
	visible = false

func buka() -> void:
	visible = true
	_perbarui()
	for nama in GameState.DAFTAR_ALAT:
		if not GameState.punya_alat(nama):
			(_tombol[nama] as Button).grab_focus()
			return
	_kembali.grab_focus()

func tutup() -> void:
	visible = false
	ditutup.emit()

func _beli(nama: String) -> void:
	if GameState.beli_alat(nama):
		Bunyi.ui("stempel", -1.0)
	else:
		Bunyi.ui("saklar", -4.0, 0.6)
	_perbarui()

func _asal() -> Vector2:
	return ((size - UKURAN) * 0.5).floor()

func _perbarui() -> void:
	var asal := _asal()
	for i in GameState.DAFTAR_ALAT.size():
		var nama := GameState.DAFTAR_ALAT[i]
		var t := _tombol[nama] as TombolCukil
		var punya := GameState.punya_alat(nama)
		t.text = Loc.t("shop_owned") if punya else "Rp" + Cetak.ribuan(int(GameState.HARGA_ALAT[nama]))
		# yang belum terjangkau tetap bisa dipilih, supaya fokusnya tidak melompat
		t.modulate.a = 1.0 if punya or GameState.total_money >= int(GameState.HARGA_ALAT[nama]) else 0.45
		t.berpapan = not punya
		t.position = asal + Vector2(UKURAN.x - 282.0, ATAS + i * BARIS + 14.0)
		t.perbarui()
	_kembali.text = Loc.t("back")
	_kembali.position = asal + Vector2(UKURAN.x - 282.0, UKURAN.y - 76.0)
	_kembali.perbarui()
	queue_redraw()

func _draw() -> void:
	var tinta := Cetak.tinta()
	var pudar := Color(tinta, 0.66)
	draw_rect(Rect2(Vector2.ZERO, size), Color(tinta, 0.6))
	var o := _asal()
	Cetak.lembar(self, Rect2(o, UKURAN), Cetak.kertas(), 71)
	Cetak.tulis(self, Cetak.TEBAL, o + Vector2(52, 92), Loc.t("shop_title"), 64, tinta)
	Cetak.tulis(self, Cetak.TEKS, o + Vector2(52, 88), Loc.t("shop_money") % Cetak.ribuan(GameState.total_money), 32, Cetak.MERAH, HORIZONTAL_ALIGNMENT_RIGHT, UKURAN.x - 104.0)
	for i in GameState.DAFTAR_ALAT.size():
		var nama := GameState.DAFTAR_ALAT[i]
		var y := o.y + ATAS + i * BARIS
		Cetak.gores(self, Vector2(o.x + 52, y - 10), Vector2(o.x + UKURAN.x - 52, y - 9), 3.0, Color(tinta, 0.3))
		_ikon(nama, Vector2(o.x + 92, y + 42), tinta)
		Cetak.tulis(self, Cetak.TEBAL, Vector2(o.x + 154, y + 40), Loc.t("gear_" + nama), 34, tinta)
		Cetak.tulis(self, Cetak.TEKS, Vector2(o.x + 154, y + 74), Loc.t("gear_%s_how" % nama), 26, pudar)
	Cetak.tulis(self, Cetak.TEKS, o + Vector2(52, UKURAN.y - 36), Loc.t("shop_hint"), 25, pudar)

func _ikon(nama: String, p: Vector2, warna: Color) -> void:
	match nama:
		"keranjang":
			Cetak.isi(self, PackedVector2Array([p + Vector2(-30, -10), p + Vector2(30, -11), p + Vector2(21, 28), p + Vector2(-20, 29)]), warna)
			for i in 3:
				Cetak.gores(self, p + Vector2(-23 + i * 3, 0 + i * 9), p + Vector2(23 - i * 3, -1 + i * 9), 3.0, Cetak.kertas())
			draw_arc(p + Vector2(0, -8), 25.0, PI, TAU, 18, warna, 5.0, true)
		"sepatu":
			Cetak.ikon_bot(self, p, 58.0, warna)
		"baterai":
			Cetak.ikon_senter(self, p, 58.0, warna)
		"kantong":
			Cetak.ikon_ketapel(self, p, 58.0, warna)
		"mata_egrek":
			Cetak.ikon_egrek(self, p, 58.0, warna)
