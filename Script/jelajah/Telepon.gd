class_name Telepon
extends Benda
## Dua telepon engkol yang tersambung kawat tua: satu di kantor timbang, satu di ruang kerja mandor.
## Kalau engkol yang satu diputar, yang lain berdering dan mandor datang mengangkatnya. Sesudah
## terlalu sering ditipu, gagangnya ia lepas dan nadanya sibuk terus.

const LAMA := 17.0                     # detik berdering kalau tidak ada yang datang
const SELANG := 2.6
const KERAS := {"kerja": 60.0, "kantor": 120.0}

static var _semua: Dictionary = {}     # "kantor" dan "kerja" -> Telepon

var id := ""
var _dering := 0.0
var _lagi := 0.0
var _putar := -9.0                     # kapan engkolnya terakhir diputar
var _waktu := 0.0
var _engkol: Node3D
var _gagang: Node3D


static func pasang(_j: Jelajah, id_: String, dalam: bool) -> Telepon:
	var t := Telepon.new()
	t.id = id_
	var m := Aset.buat("Telepon_Engkol", dalam)
	t.add_child(m)
	t._engkol = Aset.bagian(m, "Engkol")
	t._gagang = Aset.bagian(m, "Gagang")
	t.titik_lokal = Vector3(0, 0.12, 0)
	_semua[id_] = t
	return t


func _lain() -> Telepon:
	var t: Variant = _semua.get("kerja" if id == "kantor" else "kantor")
	return t as Telepon if is_instance_valid(t) else null


func _sibuk() -> bool:
	return Jelajah.ini.data["gembok"].has("telepon")


func ajakan(_p: PemainJelajah) -> String:
	return Cerita.t("telepon_mati" if _sibuk() else "telepon")


func tahan(_p: PemainJelajah) -> float:
	return -1.0 if _sibuk() else 1.5


func sedang_ditahan(delta: float) -> void:
	if _waktu - _putar > 0.4:
		Bunyi.di(titik(), "putar_telepon", -5.0, 14.0)
	_putar = _waktu
	if _engkol:
		_engkol.rotate_object_local(Vector3.RIGHT, delta * 13.0)


func pakai(_p: PemainJelajah) -> void:
	var j := Jelajah.ini
	if _sibuk():
		Bunyi.ui("saklar", -12.0, 0.8)
		return
	j.catat_jejak("telepon", id)
	j.amati("telepon")
	var t := _lain()
	if t:
		t.berdering()
		if t.id == "kerja" and j.ruang_rumah(j.badan.global_position) == "":
			j.hud.kabar(Cerita.t("k_telepon"), 3.0)


func berdering() -> void:
	_dering = LAMA
	_lagi = 0.5


func diam() -> void:
	_dering = 0.0
	if _gagang:
		_gagang.rotation.z = 0.0


func _process(delta: float) -> void:
	_waktu += delta
	if _dering <= 0.0:
		return
	_dering -= delta
	_lagi -= delta
	var m := Jelajah.ini.penjaga()
	var ia_datang: bool = m.call("mendatangi", global_position)
	if ia_datang:
		_dering = maxf(_dering, 1.0)       # berdering terus selama ia masih di jalan
	if _gagang:
		_gagang.rotation.z = sin(_waktu * 70.0) * 0.05 if _lagi > SELANG - 1.1 else 0.0
	if _lagi <= 0.0:
		_lagi = SELANG
		Bunyi.di(titik(), "telepon", 3.0, 90.0)
		if not ia_datang:
			NoiseManager.emit_noise(global_position, KERAS[id], "telepon")
	var d := m.global_position - global_position
	if absf(d.y) < 1.3 and Vector2(d.x, d.z).length() < 1.7 and m.call("angkat_telepon", global_position):
		diam()
		# di ujung satunya kedengaran napasnya
		var t := _lain()
		if t and t.global_position.distance_to(Jelajah.ini.badan.global_position) < 3.0:
			Jelajah.ini.hud.gumam(Cerita.t("m_telepon_kosong"), 3.6)
