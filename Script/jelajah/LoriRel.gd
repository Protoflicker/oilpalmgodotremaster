class_name LoriRel
extends Node3D
## Lori buah yang ditinggal di ujung atas rel, di belakang barak. Ganjalnya masih di bawah rodanya.
## Kalau ganjalnya ditendang, lorinya meluncur sendiri ke lembah dan mendobrak gerbang pabrik. Itu
## bisa dilakukan sekali saja, dan sesudahnya gerbangnya terbuka untuk seterusnya.

## Lintasannya: dermaga yang datar, turunan, jalan datar di depan gerbang, dan lantai pabrik.
const JALUR: Array[Vector3] = [Vector3(-40.8, 2.52, -34.5), Vector3(-40.8, 2.52, -36.0), Vector3(-40.8, -1.30, -63.0), Vector3(-40.8, -1.30, -66.0), Vector3(-40.8, -1.30, -68.7)]
const PERCEPATAN := 1.15
const KERAS := 110.0

var _lari := false
var _s := 0.0                          # meter dari ujung atas
var _laju := 0.0
var _panjang := 0.0
var _di_gerbang := 0.0
var _ganjal: Node3D
var _suara: AudioStreamPlayer3D


func _ready() -> void:
	for i in JALUR.size() - 1:
		if i == JALUR.size() - 2:
			_di_gerbang = _panjang
		_panjang += JALUR[i].distance_to(JALUR[i + 1])
	var m := Aset.buat("Lori")
	add_child(m)
	Benda.badan_kena(self, Vector3(1.2, 1.3, 2.0), Vector3(0, 0.65, 0), Benda.LAPIS_BENDA)
	_suara = AudioStreamPlayer3D.new()
	_suara.stream = Bunyi.ambil("lori")
	_suara.bus = "SFX"
	_suara.unit_size = 8.0
	_suara.max_distance = 120.0
	add_child(_suara)
	if Jelajah.ini.data["buka"].has("lori"):
		_taruh(_panjang)
		return
	_taruh(0.0)
	_ganjal = Aset.buat("Ganjal")
	get_parent().add_child.call_deferred(_ganjal)
	_ganjal.position = JALUR[0] + Vector3(0.32, 0.0, -0.92)
	_ganjal.rotation.y = PI * 0.5           # sisi tegaknya menjauh dari roda
	var p := Perangkat.baru(self, Vector3(0.45, 0.25, -1.1), func(_p: PemainJelajah) -> String: return Cerita.t("lori"), _lepas,
		func(_p: PemainJelajah) -> float: return 0.6, func(_p: PemainJelajah) -> bool: return not _lari and _s == 0.0)
	p.j_jari = 0.4
	p.j_jauh = 2.8


func _lepas(_p: PemainJelajah) -> void:
	_lari = true
	_laju = 0.5
	Bunyi.di(global_position, "taruh", -2.0, 40.0, 0.8)
	var tw := _ganjal.create_tween().set_parallel()
	tw.tween_property(_ganjal, "position", _ganjal.position + Vector3(1.3, -0.1, 0.4), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_ganjal, "rotation:y", 5.0, 0.35)
	_suara.play()
	NoiseManager.emit_noise(global_position, 30.0, "lori")


## Letak dan kemiringan sejauh s meter dari atas.
func _taruh(s: float) -> void:
	_s = s
	var sisa := s
	for i in JALUR.size() - 1:
		var a := JALUR[i]
		var b := JALUR[i + 1]
		var d := a.distance_to(b)
		if sisa <= d or i == JALUR.size() - 2:
			position = a.lerp(b, clampf(sisa / d, 0.0, 1.0))
			var miring := asin((b - a).normalized().y)
			rotation.x = lerp_angle(rotation.x, miring, 0.12) if _lari else miring
			return
		sisa -= d


func _physics_process(delta: float) -> void:
	if not _lari:
		return
	var di_turunan := _s > 1.0 and position.y > JALUR[2].y + 0.05
	_laju += (PERCEPATAN if di_turunan else (0.35 if _s <= 1.0 else -0.5)) * delta
	_laju = maxf(_laju, 0.6)
	if _s >= _di_gerbang:
		_laju = maxf(_laju - 5.5 * delta, 0.5)
	var lalu := _s
	_taruh(minf(_s + _laju * delta, _panjang))
	_suara.pitch_scale = clampf(0.6 + _laju * 0.09, 0.6, 1.3)
	_dorong_pemain()
	if lalu < _di_gerbang and _s >= _di_gerbang:
		_tabrak()
	if _s >= _panjang:
		_lari = false
		_suara.stop()


## Yang berdiri di rel terdorong ke samping, tidak terlindas.
func _dorong_pemain() -> void:
	var l := to_local(Jelajah.ini.badan.global_position)
	if absf(l.x) < 0.95 and l.z < 0.2 and l.z > -1.7 and absf(l.y) < 1.2:
		Jelajah.ini.pemain.kena_sandal(Vector3(1.0 if l.x >= 0.0 else -1.0, 0, -0.3))


func _tabrak() -> void:
	var j := Jelajah.ini
	_laju *= 0.5
	Bunyi.di(position, "tabrak", 6.0, 160.0)
	var g: Pintu = j.pintu["pabrik"]
	j.catat_buka("lori")
	if g.terkunci:
		j.catat_buka("pabrik")
		g.atur_kunci(false)
	g.buka(position + Vector3(0, 0, 4.0))
	NoiseManager.emit_noise(position, KERAS, "lori")
