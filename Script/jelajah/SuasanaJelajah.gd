class_name SuasanaJelajah
extends Node
## Suara yang selalu ada: malam di luar, rumah yang tua di dalam, jam berdiri di ruang tamu, hujan,
## jantung sendiri kalau mandor dekat, dan musik saat dikejar. Semuanya berganti pelan. Kenangan
## membawa suaranya sendiri, jadi di sana kelas ini diam.

const NAMA := {
	"malam": ["night.ogg", -15.0, "SFX"],
	"rumah": ["suasana_rumah.ogg", -11.0, "Music"],
	"jantung": ["jantung.ogg", -4.0, "SFX"],
	"kejar": ["suasana_kejar.ogg", -7.0, "Music"],
	"hujan": ["hujanpetir.ogg", -9.0, "SFX"],
	"akhir": ["malam_akhir.ogg", -10.0, "Music"],
}

var _main: Dictionary = {}             # nama -> AudioStreamPlayer
var _kuat: Dictionary = {}             # nama -> 0..1
var _jam: AudioStreamPlayer3D
var _tahan_kejar := 0.0


func _ready() -> void:
	if Jelajah.kenangan != "":
		set_process(false)
		return
	for n: String in NAMA:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://soundeffect/" + str(NAMA[n][0]))
		p.bus = NAMA[n][2]
		p.volume_db = -80.0
		add_child(p)
		_main[n] = p
		_kuat[n] = 0.0
	_jam = AudioStreamPlayer3D.new()
	_jam.stream = Bunyi.ambil("jam_dinding")
	_jam.bus = "SFX"
	_jam.unit_size = 2.4
	_jam.max_distance = 16.0
	_jam.volume_db = -8.0
	add_child(_jam)
	_jam.global_position = Jelajah.RUMAH + Vector3(-3.7, Denah.L1 + 1.4, 0.5)
	_jam.play()


func _process(delta: float) -> void:
	var j := Jelajah.ini
	if j == null or j.badan == null or j.mandor == null:
		return
	var p := j.badan.global_position
	var di_dalam := not j.ruang_di(p).is_empty() and j.ruang_rumah(p) != "beranda"
	var m := j.penjaga()
	var jarak := m.global_position.distance_to(p)
	var dikejar: bool = m.call("is_chasing")
	_tahan_kejar = 2.5 if dikejar else maxf(_tahan_kejar - delta, 0.0)
	var terakhir := Alur.bab() == 5
	var hujan := j.cuaca() == "hujan"
	var berteman := m == j.mandor and j.mandor.tahap == Mandor.Tahap.ADEGAN
	_atur("malam", 0.0 if hujan else (0.45 if di_dalam else 1.0), delta, 0.8)
	_atur("hujan", (0.5 if di_dalam else 1.0) if hujan else 0.0, delta, 0.8)
	_atur("akhir", 1.0 if terakhir else 0.0, delta, 0.3)
	_atur("rumah", 0.0 if _tahan_kejar > 0.0 or terakhir else (1.0 if di_dalam else 0.35), delta, 0.5)
	_atur("jantung", 0.0 if dikejar or berteman else clampf(1.25 - jarak / 8.0, 0.0, 1.0) * (1.0 if m.call("mencari") or j.pemain.semak != null else 0.55), delta, 1.4)
	_atur("kejar", 1.0 if _tahan_kejar > 0.0 else 0.0, delta, 2.6 if dikejar else 0.6)


func _atur(nama: String, tuju: float, delta: float, laju: float) -> void:
	var k := move_toward(float(_kuat[nama]), tuju, delta * laju)
	_kuat[nama] = k
	var p: AudioStreamPlayer = _main[nama]
	if k <= 0.001:
		if p.playing:
			p.stop()
		return
	p.volume_db = float(NAMA[nama][1]) + linear_to_db(k)
	if not p.playing:
		p.play()
