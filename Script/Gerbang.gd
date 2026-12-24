class_name Gerbang
extends Node3D
## Palang di jalan truk (level 4). Terangkat sampai penjaga menutupnya.

var tertutup: bool = false
var _palang: Node3D

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var kayu := Color(0.40, 0.29, 0.20)
	for z: float in [-4.1, 4.1]:
		Rakit.kotak(self, Vector3(0.30, 1.55, 0.30), Vector3(0, 0.78, z), kayu)
		Rakit.kotak(self, Vector3(0.38, 0.10, 0.38), Vector3(0, 1.58, z), Color(0.86, 0.83, 0.74), "cukil_cat")
	_palang = Node3D.new()
	_palang.position = Vector3(0.0, 1.22, -4.1)
	add_child(_palang)
	for i in 8:
		var warna := Color(0.78, 0.16, 0.10) if i % 2 == 0 else Color(0.90, 0.87, 0.78)
		Rakit.kotak(_palang, Vector3(0.14, 0.16, 1.06), Vector3(0, 0, 0.55 + i * 1.05), warna, "cukil_cat")
	Rakit.kotak(_palang, Vector3(0.36, 0.44, 0.50), Vector3(0, -0.02, -0.55), Color(0.30, 0.30, 0.32))
	_palang.rotation.x = deg_to_rad(-76.0)

func tutup() -> void:
	tertutup = true
	Bunyi.di(global_position, "jatuh", 4.0, 90.0, 0.6)
	_putar(0.0, Tween.TRANS_BOUNCE)

func buka() -> void:
	if tertutup:
		tertutup = false
		Bunyi.di(global_position, "kunci", 4.0, 60.0)
		_putar(-76.0, Tween.TRANS_QUAD)

func _putar(derajat: float, gaya: Tween.TransitionType) -> void:
	var tw := create_tween()
	tw.tween_property(_palang, "rotation:x", deg_to_rad(derajat), 0.9).set_trans(gaya).set_ease(Tween.EASE_OUT)
