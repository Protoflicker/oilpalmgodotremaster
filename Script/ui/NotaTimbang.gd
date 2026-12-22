@tool
class_name NotaTimbang
extends Control
## Nota timbang di kiri atas: kemajuan kuota, buah yang dibawa, dan stempel tiap kali tertangkap.
## Seluruh catatan panen ada di satu lembar ini, supaya mata cukup melirik ke satu tempat.

var nomor: int = 2
var kg: int = 0
var kuota: int = 120
var bawa_n: int = 0
var bawa_kg: int = 0
var mentah: int = 0
var tangkap: int = 0
var cukup: bool = false

const LEBAR := 384.0
const N_TANDAN := 10

var _skala_cukup := 1.0
var _skala_topeng := 1.0
var _denyut := 0.0          # naik sesaat saat buah diserahkan

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if Engine.is_editor_hint():
		kg = 72
		bawa_n = 2
		bawa_kg = 71
		tangkap = 1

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

func atur_bawaan(n: int, berat: int) -> void:
	bawa_n = n
	bawa_kg = berat
	queue_redraw()

func atur_mentah(berat: int) -> void:
	mentah = berat
	queue_redraw()

func atur_tangkap(n: int) -> void:
	tangkap = n
	_animasi("_skala_topeng", 2.4, 1.0, 0.16)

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
	var tinggi := 206.0 if berkuota else 158.0
	if mentah > 0:
		tinggi += 28.0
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

	var bawa: String = _t("slip_carry_none")
	if not Engine.is_editor_hint():
		if bawa_n == 1:
			bawa = Loc.t("slip_carry_one") % bawa_kg
		elif bawa_n > 1:
			bawa = Loc.t("slip_carry") % [bawa_n, bawa_kg]
	Cetak.tulis(self, Cetak.TEKS, Vector2(24, y - 4), bawa, 23, tinta if bawa_n > 0 else pudar)
	if mentah > 0 and not Engine.is_editor_hint():
		Cetak.tulis(self, Cetak.TEKS, Vector2(24, y + 24), Loc.t("slip_unripe") % mentah, 23, Cetak.MERAH)

	if cukup:
		Cetak.stempel(self, Vector2(LEBAR - 64, 98), _t("stamp_enough"), 24, kertas, -0.16, 5, _skala_cukup)

	# satu cap topeng untuk tiap kali tertangkap, menempel di tepi bawah nota
	for i in mini(tangkap, 6):
		var s := _skala_topeng if i == mini(tangkap, 6) - 1 else 1.0
		var p := Vector2(LEBAR - 34 - i * 40, tinggi - 2)
		draw_set_transform(p, 0.12 * sin(i * 2.4 + 1.0), Vector2.ONE * s)
		Cetak.isi(self, Cetak.tepi(Rect2(-21, -25, 42, 50), 40 + i, 1.6), Cetak.MERAH)
		Cetak.topeng(self, Vector2(0, 0), 40.0, kertas, Cetak.MERAH, kertas, 0.0)
		draw_set_transform(Vector2.ZERO)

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
