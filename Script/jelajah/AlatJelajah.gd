class_name AlatJelajah
extends Control
## Kiri bawah selama menjelajah: kerikil di kantong dan ketapel kalau sudah ditemukan. Tenaga dan
## baterai senter hanya muncul selama terpakai, supaya layarnya tetap kosong.

const TINGGI := 58.0

var batu := 0
var kantong := 5
var punya_ketapel := false
var dipegang := false
var tenaga := 1.0
var habis := false
var baterai := 1.0
var senter := false

var _kunci_batu := ""
var _kunci_ketapel := ""
var _t_tenaga := 0.0
var _t_baterai := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func atur(p: PemainJelajah, delta: float) -> void:
	var lama := _keadaan()
	batu = p.batu
	kantong = p.kapasitas_batu()
	punya_ketapel = Jelajah.ini.punya("ketapel")
	dipegang = p.is_ketapel_active()
	tenaga = p.get_stamina_ratio()
	habis = p.is_stamina_exhausted()
	baterai = p.get_battery_ratio()
	senter = p.is_flashlight_on()
	_kunci_batu = Settings.nama_tombol("throw_stone")
	_kunci_ketapel = Settings.nama_tombol("tool_1")
	_t_tenaga = 1.8 if tenaga < 0.995 else maxf(_t_tenaga - delta * 1.6, 0.0)
	_t_baterai = 1.8 if senter or baterai < 0.2 else maxf(_t_baterai - delta * 1.6, 0.0)
	if lama != _keadaan():
		queue_redraw()


## Semua yang tergambar; papannya hanya dicetak ulang kalau salah satunya berubah.
func _keadaan() -> Array:
	return [batu, punya_ketapel, dipegang, roundi(tenaga * 80.0), habis, roundi(baterai * 80.0), senter, _kunci_batu, _kunci_ketapel, roundi(_t_tenaga * 12.0), roundi(_t_baterai * 12.0)]


func _draw() -> void:
	var tinta := Cetak.tinta()
	var terang := Cetak.terang()
	var y := size.y - TINGGI
	var x := 0.0
	# kerikil
	var wk := maxf(Cetak.lebar_teks(Cetak.TEBAL, _kunci_batu, 24) + 20.0, 38.0)
	var lebar := wk + 30.0 + kantong * 23.0
	Cetak.papan(self, Rect2(x, y, lebar, TINGGI), tinta, 71, 2.6, 0.4)
	Cetak.isi(self, Cetak.tepi(Rect2(x + 10, y + 11, wk, 36), 5, 1.6), Cetak.kertas())
	Cetak.tulis(self, Cetak.TEBAL, Vector2(x + 10, y + 38), _kunci_batu, 24, tinta, HORIZONTAL_ALIGNMENT_CENTER, wk)
	for i in kantong:
		var c := Vector2(x + wk + 32.0 + i * 23.0, y + TINGGI * 0.5)
		var s := 8.0 if i < batu else 2.6
		Cetak.isi(self, PackedVector2Array([c + Vector2(-s, 1), c + Vector2(-s * 0.4, -s * 0.8), c + Vector2(s * 0.7, -s * 0.7), c + Vector2(s, s * 0.3), c + Vector2(s * 0.2, s * 0.9)]), Color(terang, 1.0 if i < batu else 0.4))
	x += lebar + 14.0
	if punya_ketapel:
		var r := Rect2(x, y - 6.0, TINGGI + 6.0, TINGGI + 6.0)
		Cetak.papan(self, r, Cetak.kertas() if dipegang else tinta, 53, 2.6, 0.0 if dipegang else 0.4)
		Cetak.ikon_ketapel(self, r.get_center() + Vector2(4, 3), 46.0, tinta if dipegang else terang)
		Cetak.tulis(self, Cetak.TEKS, r.position + Vector2(7, 19), _kunci_ketapel, 18, tinta if dipegang else Color(terang, 0.8))
		x += r.size.x + 14.0
	var naik := y
	for d: Array in [[_t_tenaga, tenaga, Cetak.MERAH if habis else terang, true], [_t_baterai, baterai, Cetak.MERAH if baterai < 0.2 else Cetak.KUNING, false]]:
		var a := clampf(float(d[0]), 0.0, 1.0)
		if a <= 0.02:
			continue
		naik -= 50.0
		Cetak.papan(self, Rect2(0, naik, 262, 40), Color(tinta, a), 61 if d[3] else 67, 2.4, 0.0)
		if d[3]:
			Cetak.ikon_bot(self, Vector2(22, naik + 20), 26.0, Color(d[2], a))
		else:
			Cetak.ikon_senter(self, Vector2(22, naik + 20), 28.0, Color(d[2], a))
		Cetak.mulai(self)
		for i in 19:
			var px := 50.0 + i * 11.0
			if (i + 0.5) / 19.0 <= float(d[1]):
				Cetak.gores(self, Vector2(px + 3, naik + 10), Vector2(px - 3, naik + 30), 6.5, Color(d[2], a))
			else:
				Cetak.gores(self, Vector2(px + 1, naik + 16), Vector2(px - 1, naik + 24), 2.4, Color(terang, 0.35 * a))
		Cetak.selesai()


## Gambar kecil untuk tiap alat di tas. dasar: warna di belakangnya, untuk lubang kunci.
static func ikon(ci: CanvasItem, nama: String, p: Vector2, t: float, warna: Color, dasar: Color) -> void:
	match nama:
		"ketapel":
			Cetak.ikon_ketapel(ci, p, t, warna)
		"tojok":
			Cetak.ikon_tojok(ci, p, t, warna)
		"egrek":
			Cetak.ikon_egrek(ci, p, t, warna)
		"gunting":
			for s: float in [-1.0, 1.0]:
				Cetak.isi(ci, PackedVector2Array([p + Vector2(0.02 * s, 0.02) * t, p + Vector2(0.10 * s, -0.02) * t, p + Vector2(0.26 * s, 0.46) * t, p + Vector2(0.16 * s, 0.48) * t]) if s > 0.0
					else PackedVector2Array([p + Vector2(0.02 * s, 0.02) * t, p + Vector2(0.16 * s, 0.48) * t, p + Vector2(0.26 * s, 0.46) * t, p + Vector2(0.10 * s, -0.02) * t]), warna)
				Cetak.isi(ci, PackedVector2Array([p + Vector2(0.0, 0.04) * t, p + Vector2(0.16 * s, -0.10) * t, p + Vector2(0.18 * s, -0.36) * t, p + Vector2(0.05 * s, -0.46) * t, p + Vector2(0.07 * s, -0.18) * t]) if s < 0.0
					else PackedVector2Array([p + Vector2(0.0, 0.04) * t, p + Vector2(0.07 * s, -0.18) * t, p + Vector2(0.05 * s, -0.46) * t, p + Vector2(0.18 * s, -0.36) * t, p + Vector2(0.16 * s, -0.10) * t]), warna)
		"engkol":
			Cetak.gores(ci, p + Vector2(-0.40, 0.30) * t, p + Vector2(0.22, 0.30) * t, 0.16 * t, warna)
			Cetak.isi(ci, PackedVector2Array([p + Vector2(0.10, 0.36) * t, p + Vector2(0.10, -0.26) * t, p + Vector2(0.22, -0.26) * t, p + Vector2(0.22, 0.36) * t]), warna)
			Cetak.isi(ci, PackedVector2Array([p + Vector2(0.14, -0.38) * t, p + Vector2(0.46, -0.36) * t, p + Vector2(0.46, -0.20) * t, p + Vector2(0.14, -0.20) * t]), warna)
			Cetak.isi(ci, PackedVector2Array([p + Vector2(-0.44, 0.18) * t, p + Vector2(-0.26, 0.18) * t, p + Vector2(-0.26, 0.42) * t, p + Vector2(-0.44, 0.42) * t]), warna)
		"jam_tangan":
			for s: float in [-1.0, 1.0]:
				Cetak.isi(ci, PackedVector2Array([p + Vector2(-0.13, 0.22 * s) * t, p + Vector2(0.13, 0.22 * s) * t, p + Vector2(0.10, 0.50 * s) * t, p + Vector2(-0.10, 0.50 * s) * t]), warna)
			var luar := PackedVector2Array()
			var dalam := PackedVector2Array()
			for i in 14:
				luar.append(p + Vector2.from_angle(TAU * i / 14.0) * 0.29 * t)
				dalam.append(p + Vector2.from_angle(TAU * i / 14.0) * 0.21 * t)
			Cetak.isi(ci, luar, warna)
			Cetak.isi(ci, dalam, dasar)
			ci.draw_line(p, p + Vector2(0.0, -0.16) * t, warna, 0.055 * t, true)
			ci.draw_line(p, p + Vector2(0.11, 0.05) * t, warna, 0.055 * t, true)
		_:
			# anak kunci: gelang, batang, dan giginya
			var besar := nama in ["kunci_besar", "kunci_gudang"]
			var k := t * (1.0 if besar else 0.74)
			var gelang := PackedVector2Array()
			var lubang := PackedVector2Array()
			for i in 12:
				gelang.append(p + (Vector2(-0.26, 0.0) + Vector2.from_angle(TAU * i / 12.0) * 0.20) * k)
				lubang.append(p + (Vector2(-0.26, 0.0) + Vector2.from_angle(TAU * i / 12.0) * 0.095) * k)
			Cetak.isi(ci, PackedVector2Array([p + Vector2(-0.12, -0.05) * k, p + Vector2(0.46, -0.05) * k, p + Vector2(0.46, 0.05) * k, p + Vector2(-0.12, 0.05) * k]), warna)
			for d: Array in [[0.24, 0.20], [0.36, 0.26]] if besar else [[0.32, 0.18]]:
				Cetak.isi(ci, PackedVector2Array([p + Vector2(d[0], 0.03) * k, p + Vector2(d[0] + 0.09, 0.03) * k, p + Vector2(d[0] + 0.09, d[1]) * k, p + Vector2(d[0], d[1]) * k]), warna)
			Cetak.isi(ci, gelang, warna)
			Cetak.isi(ci, lubang, dasar)
