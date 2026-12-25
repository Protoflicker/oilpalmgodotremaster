class_name Keran
extends Benda
## Keran pembuangan di kaki menara air. Kalau dibuka, airnya menyiram tanah berbatu dan kedengaran
## sampai ke rumah; mandor naik ke sana untuk menutupnya. Kalau terlalu sering, rodanya ia copot.

const KERAS := 70.0
const UJUNG_PIPA := Vector3(1.7, 0.42, 2.3)

var _buka := false
var _lagi := 0.0
var _bunyi := 0.0
var _di_sini := 0.0                    # detik mandor sudah berdiri di depannya
var _roda: Node3D
var _air: MeshInstance3D
var _tw: Tween = null


func pasang(menara: Node3D) -> void:
	_roda = Aset.bagian(menara.get_child(0), "Keran")
	menara.add_child(self)
	position = Vector3(1.7, 1.1, 2.03)
	_air = Rakit.tabung(menara, 0.045, 0.46, UJUNG_PIPA - Vector3(0, 0.21, -0.03), Color("#9fb4c4"), "cukil_nyala")
	_air.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_air.visible = false
	if _hilang() and _roda:
		_roda.visible = false


func _hilang() -> bool:
	return Jelajah.ini.data["gembok"].has("keran")


func ajakan(_p: PemainJelajah) -> String:
	if _hilang():
		return Cerita.t("keran_hilang")
	return Cerita.t("keran_tutup" if _buka else "keran")


func tahan(_p: PemainJelajah) -> float:
	return -1.0 if _hilang() else 0.6


func pakai(_p: PemainJelajah) -> void:
	if _hilang():
		return
	var j := Jelajah.ini
	_atur(not _buka)
	if _buka:
		j.catat_jejak("keran", "menara")
		j.amati("keran")
		j.hud.kabar(Cerita.t("k_keran"), 3.0)


func _atur(ya: bool) -> void:
	_buka = ya
	_lagi = 0.8
	_bunyi = 0.0
	_di_sini = 0.0
	_air.visible = ya
	Bunyi.di(titik(), "engkol", -9.0, 20.0, 1.5)
	if _roda:
		if _tw and _tw.is_valid():
			_tw.kill()
		_tw = create_tween()
		_tw.tween_property(_roda, "rotation:z", 3.0 if ya else 0.0, 0.7).set_trans(Tween.TRANS_SINE)


func _process(delta: float) -> void:
	if not _buka:
		return
	_bunyi -= delta
	if _bunyi <= 0.0:
		_bunyi = 1.3
		Bunyi.di(titik(), "siram", -4.0, 60.0, 0.8)
	_air.scale.x = 1.0 + 0.16 * sin(Time.get_ticks_msec() * 0.031)
	_air.scale.z = 1.0 + 0.16 * sin(Time.get_ticks_msec() * 0.043)
	var m := Jelajah.ini.penjaga()
	_lagi -= delta
	if _lagi <= 0.0:
		_lagi = 4.5
		if not m.call("mendatangi", global_position):
			NoiseManager.emit_noise(global_position, KERAS, "keran")
	var d := m.global_position - global_position
	if absf(d.y) < 1.8 and Vector2(d.x, d.z).length() < 2.6 and not m.call("is_chasing"):
		_di_sini += delta
		if _di_sini > 1.2:
			_atur(false)
	else:
		_di_sini = 0.0
