class_name GensetRumah
extends Benda
## Genset yang menyalakan semua lampu rumah. Dimatikan pemain, dihidupkan lagi oleh Mandor.

var hidup := true
var _roda: Node3D
var _tuas: Node3D
var _suara: AudioStreamPlayer3D
var _putar := 9.0

func _ready() -> void:
	super()
	var m := Aset.buat("Genset_Tua", true)
	add_child(m)
	Aset.padat(m, "Genset_Tua")
	_roda = Aset.bagian(m, "Roda_Gila")
	_tuas = Aset.bagian(m, "Tuas")
	titik_lokal = Vector3(0.55, 1.05, 0.45)
	_suara = AudioStreamPlayer3D.new()
	_suara.stream = Bunyi.ambil("genset")
	_suara.bus = "SFX"
	_suara.unit_size = 5.0
	_suara.max_distance = 46.0
	_suara.volume_db = -5.0
	add_child(_suara)
	_suara.position = Vector3(0, 0.8, 0)
	_suara.play()

func ajakan(_p: PemainJelajah) -> String:
	return Cerita.t("genset_mati" if hidup else "genset_hidup")

func tahan(_p: PemainJelajah) -> float:
	return 0.6 if hidup else 1.6

func jari() -> float:
	return 0.35

func pakai(_p: PemainJelajah) -> void:
	atur(not hidup, true)

func atur(ya: bool, oleh_pemain: bool) -> void:
	if ya == hidup:
		return
	hidup = ya
	Bunyi.di(global_position, "saklar", 0.0, 30.0, 0.6)
	if ya:
		_suara.pitch_scale = 0.6
		_suara.play()
		create_tween().tween_property(_suara, "pitch_scale", 1.0, 1.6)
	else:
		var tw := create_tween()
		tw.tween_property(_suara, "pitch_scale", 0.35, 1.4)
		tw.tween_callback(_suara.stop)
	Jelajah.ini.atur_listrik(ya, oleh_pemain)

func _process(delta: float) -> void:
	_putar = move_toward(_putar, 9.0 if hidup else 0.0, delta * 5.0)
	if _roda:
		_roda.rotation.x += _putar * delta
	if _tuas:
		_tuas.rotation.x = lerpf(_tuas.rotation.x, 0.0 if hidup else deg_to_rad(65.0), 1.0 - exp(-delta * 9.0))
