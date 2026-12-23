@tool
class_name NotaTimbang
extends Control
## Nota timbang di kiri atas: kemajuan kuota, buah yang dibawa, dan sisa tempat di keranjang.
## Seluruh catatan panen ada di satu lembar ini, supaya mata cukup melirik ke satu tempat.

var nomor: int = 2
var kg: int = 0
var kuota: int = 120
var bawa_n: int = 0
var bawa_kg: int = 0
var kapasitas: int = 80
var cukup: bool = false

const LEBAR := 384.0
const N_TANDAN := 10

var _skala_cukup := 1.0
var _denyut := 0.0          # naik sesaat saat buah diserahkan

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if Engine.is_editor_hint():
		kg = 72
		bawa_n = 2
		bawa_kg = 71

func atur_kuota(sekarang: int, target: int) -> void:
	if sekarang > kg:
		_animasi("_denyut", 1.0, 0.0, 0.45)
	kg = sekarang
	kuota = target
	var tercapai := target > 0 and sekarang >= target
	if tercapai and not cukup:
		_animasi("_skala_cukup", 2.1, 1.0, 0.18)
	cukup = tercapai
	queue_redraw()

func atur_bawaan(n: int, berat: int, muat: int) -> void:
	bawa_n = n
	bawa_kg = berat
	kapasitas = muat
	queue_redraw()

func _animasi(apa: String, dari: float, ke: float, lama: float) -> void:
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void:
		set(apa, v)
		queue_redraw(), dari, ke, lama).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN if ke > 0.0 else Tween.EASE_OUT)

func _t(kunci: String) -> String:
	return kunci if Engine.is_editor_hint() else Loc.t(kunci)

func _draw() -> void:
	var tinta := Cetak.tinta()
	var kertas := Cetak.kertas()
	var pudar := Color(tinta, 0.62)
	var berkuota := kuota > 0
	var tinggi := 230.0 if berkuota else 182.0
	Cetak.lembar(self, Rect2(0, 0, LEBAR, tinggi), kertas, 21)

	# kepala nota: judul dan nomor lembar berwarna merah seperti nota cetakan
	Cetak.tulis(self, Cetak.TEKS, Vector2(24, 38), _t("slip_title"), 23, tinta)
	Cetak.tulis(self, Cetak.TEKS, Vector2(24, 38), _t("slip_no") % nomor if not Engine.is_editor_hint() else "No. 2", 23, Cetak.MERAH, HORIZONTAL_ALIGNMENT_RIGHT, LEBAR - 48)
	Cetak.mulai(self)
	for i in 12:
		Cetak.gores(self, Vector2(25 + i * 28.2, 53 + (i % 3)), Vector2(47 + i * 28.2, 52 + (i % 2)), 2.4, Color(tinta, 0.55))
	Cetak.selesai()

	# timbangan
	var w := Cetak.angka(self, Vector2(24, 116), str(kg), 62, tinta.lerp(Cetak.MERAH, _denyut))
	var satuan: String = "/ 120 kg"
	if not Engine.is_editor_hint():
		satuan = Loc.t("slip_quota") % kuota if berkuota else Loc.t("slip_free")
	Cetak.tulis(self, Cetak.TEKS, Vector2(24 + w + 12, 114), satuan, 29, pudar)

	var y := 150.0
	if berkuota:
		# sepuluh tandan = kuota penuh
		var penuh := clampf(float(kg) / kuota, 0.0, 1.0) * N_TANDAN
		for i in N_TANDAN:
			var p := Vector2(40 + i * 33.6, 147)
			var ada := penuh >= i + 0.999 or (cukup and i == N_TANDAN - 1)
			var warna := Cetak.PANAS if ada else kertas.lerp(tinta, 0.24)
			Cetak.tandan(self, p, 31.0, warna, tinta if ada else kertas.lerp(tinta, 0.10))
			if not ada and penuh > i:
				# tandan yang baru sebagian terisi: warnanya naik dari bawah
				_tandan_sebagian(p, 31.0, penuh - i)
		y = 190.0

	# keranjang: beratnya, lalu satu baris sayatan yang terisi sampai penuh
	var bawa: String = _t("slip_carry_none")
	if not Engine.is_editor_hint():
		bawa = Loc.t("slip_carry") % [bawa_kg, kapasitas] if bawa_n > 0 else Loc.t("slip_carry_none") % kapasitas
	var penuh_sekali := bawa_kg + 15 > kapasitas
	Cetak.tulis(self, Cetak.TEKS, Vector2(24, y - 2), bawa, 23, (Cetak.MERAH if penuh_sekali else tinta) if bawa_n > 0 else pudar)
	Cetak.mulai(self)
	for i in 24:
		var x := 27.0 + i * 14.1
		var isi := (i + 0.5) / 24.0 <= float(bawa_kg) / maxf(kapasitas, 1.0)
		if isi:
			Cetak.gores(self, Vector2(x + 3, y + 9), Vector2(x - 2, y + 25), 7.0, Cetak.MERAH if penuh_sekali else tinta)
		else:
			Cetak.gores(self, Vector2(x + 1, y + 14), Vector2(x, y + 20), 2.4, Color(tinta, 0.35))
	Cetak.selesai()

	if cukup:
		Cetak.stempel(self, Vector2(LEBAR - 64, 98), _t("stamp_enough"), 24, kertas, -0.16, 5, _skala_cukup)

func _tandan_sebagian(p: Vector2, t: float, bagian: float) -> void:
	var batas := p.y + t * 0.5 - t * bagian
	var titik := PackedVector2Array()
	for i in 23:
		var a := lerpf(0.0, TAU, i / 22.0)
		var k := 1.0 if i % 2 == 0 else 0.84
		var q := p + Vector2(sin(a) * 0.40 * k, -cos(a) * 0.46 * k + 0.05) * t
		if q.y >= batas:
			titik.append(q)
	if titik.size() >= 3:
		draw_colored_polygon(titik, Cetak.PANAS.lerp(Cetak.kertas(), 0.25))
