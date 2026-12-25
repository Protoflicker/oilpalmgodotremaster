class_name Sembunyi
extends Benda
## Lemari, loker, dan kolong ranjang. Pemain masuk ke dalamnya seperti masuk semak: tombol yang sama
## untuk keluar. Pandangannya tinggal celah.

var id: String = ""
var kolong: bool = false
var mata: float = 1.45                 # tinggi mata selama di dalam
var _daun: Array = []
var _model: Node3D = null

static func lemari(nama: String, dalam: bool) -> Sembunyi:
	var s := Sembunyi.new()
	var m := Aset.buat(nama, dalam)
	s._model = m
	s.add_child(m)
	Aset.padat(m, nama)
	for d: Array in [["DaunKi", -1.0], ["DaunKa", 1.0], ["Daun", -1.0]]:
		var b := Aset.bagian(m, d[0])
		if b:
			s._daun.append([b, d[1]])
	s.titik_lokal = Vector3(0, 1.0, Aset.UKURAN[nama].z * 0.5 + 0.05)
	return s

## Ruang di bawah sebuah ranjang.
static func bawah_ranjang() -> Sembunyi:
	var s := Sembunyi.new()
	s.kolong = true
	s.mata = 0.24
	s.titik_lokal = Vector3(0, 0.3, 0)
	return s

func _ready() -> void:
	super()
	add_to_group("tempat_sembunyi")

func bisa(p: PemainJelajah) -> bool:
	return p.semak == null and p.bawaan == null

func ajakan(_p: PemainJelajah) -> String:
	return Cerita.t("sembunyi_kolong" if kolong else "sembunyi")

func jari() -> float:
	return 0.35

func pakai(p: PemainJelajah) -> void:
	_kibas()
	p.masuk_semak(self)
	NoiseManager.emit_noise(global_position, 3.0, "lemari")

func ditinggalkan() -> void:
	tampak(true)
	_kibas()

## Dari dalam, lemarinya tidak menutupi pandangan; celahnya digambar di layar.
func tampak(ya: bool) -> void:
	if _model and not kolong:
		_model.visible = ya

func _kibas() -> void:
	if _daun.is_empty():
		return
	Bunyi.di(titik(), "pintu_buka", -16.0, 14.0, 1.3)
	for d: Array in _daun:
		var tw := create_tween()
		tw.tween_property(d[0], "rotation:y", deg_to_rad(85.0) * float(d[1]), 0.16)
		tw.tween_property(d[0], "rotation:y", 0.0, 0.34).set_delay(0.1)
