class_name KunciGerbang
extends Node3D
## Kunci gerbang di dinding pondok (level 4), tidak jauh dari orang yang sedang tidur.

signal diambil()

var _ada := true
var _anak: Node3D
var _waktu := 0.0

func _ready() -> void:
	add_to_group("benda_kerja")
	var kayu := Color(0.42, 0.28, 0.16)
	var kuning := Color(0.95, 0.76, 0.30)
	Rakit.kotak(self, Vector3(0.46, 0.60, 0.05), Vector3(0, 0, 0), kayu)
	Rakit.kotak(self, Vector3(0.36, 0.12, 0.02), Vector3(0, 0.20, 0.035), Color(0.80, 0.18, 0.12), "cukil_cat")
	Rakit.kotak(self, Vector3(0.03, 0.03, 0.10), Vector3(0, 0.10, 0.06), Color(0.2, 0.2, 0.2))
	_anak = Node3D.new()
	_anak.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_anak.position = Vector3(0, 0.10, 0.09)
	add_child(_anak)
	var cincin := TorusMesh.new()
	cincin.inner_radius = 0.045
	cincin.outer_radius = 0.075
	cincin.rings = 12
	cincin.ring_segments = 6
	Rakit.pasang(_anak, cincin, Vector3(0, -0.06, 0), kuning, "cukil_nyala", Vector3(90, 0, 0))
	Rakit.kotak(_anak, Vector3(0.032, 0.20, 0.022), Vector3(0, -0.22, 0), kuning, "cukil_nyala")
	Rakit.kotak(_anak, Vector3(0.075, 0.030, 0.022), Vector3(0.045, -0.28, 0), kuning, "cukil_nyala")
	Rakit.kotak(_anak, Vector3(0.060, 0.026, 0.022), Vector3(0.040, -0.235, 0), kuning, "cukil_nyala")
	_anak.add_child(Cukil.sinar(Color(1.0, 0.82, 0.42), 0.34))

func _process(delta: float) -> void:
	if _ada:
		_waktu += delta
		_anak.rotation.z = sin(_waktu * 1.7) * 0.10

func bisa_dipakai() -> bool:
	return _ada

func titik_benda() -> Vector3:
	return global_transform * Vector3(0, -0.06, 0.09)

func ajakan() -> String:
	return Loc.t("p_key")

func pakai(_pemain: Player) -> void:
	_ada = false
	_anak.visible = false
	Bunyi.ui("kunci", 0.0)
	diambil.emit()
