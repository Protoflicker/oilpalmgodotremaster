class_name KandangAyam
extends Node3D
## Tiga ekor ayam di halaman timur. Yang lewat dekat-dekat tanpa jongkok membuat semuanya ribut.

const DEKAT := 3.6
var _ayam: Array[Node3D] = []
var _tidur_lagi := 0.0
var _waktu := 0.0
var _periksa := 0.0

func _ready() -> void:
	for d: Array in [[Vector3(-0.4, 0.55, 0.05), 20.0], [Vector3(0.15, 0.55, -0.15), -50.0], [Vector3(0.55, 0.0, 1.35), 140.0]]:
		var a := Aset.buat("Ayam")
		add_child(a)
		a.position = d[0]
		a.rotation_degrees.y = d[1]
		_ayam.append(a)

func _process(delta: float) -> void:
	_waktu += delta
	_tidur_lagi -= delta
	var ribut := _tidur_lagi > 9.0
	for i in _ayam.size():
		var k := Aset.bagian(_ayam[i], "Kepala")
		if k:
			k.rotation.x = sin(_waktu * (16.0 if ribut else 1.6) + i * 2.1) * (0.5 if ribut else 0.16)
		for s: String in ["SayapKa", "SayapKi"]:
			var w := Aset.bagian(_ayam[i], s)
			if w:
				w.rotation.z = (0.6 + 0.6 * sin(_waktu * 34.0)) * (1.0 if s == "SayapKa" else -1.0) if ribut else 0.0
	_periksa -= delta
	if _periksa > 0.0 or _tidur_lagi > 0.0:
		return
	_periksa = 0.2
	var j := Jelajah.ini
	if j == null or j.pemain == null or j.badan.global_position.distance_to(global_position) > DEKAT:
		return
	if j.pemain.is_moving and not j.pemain.is_crouching():
		_tidur_lagi = 12.0
		Bunyi.di(global_position + Vector3.UP * 0.6, "ayam", 0.0, 60.0)
		NoiseManager.emit_noise(global_position, 30.0, "ayam")
