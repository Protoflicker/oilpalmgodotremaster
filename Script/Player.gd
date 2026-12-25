extends CharacterBody3D
class_name Player
## Badan pemain: pengaruh air pada kecepatan, dan saat tertangkap. Gerak dan kamera ada di
## PlayerController, menyentuh benda ada di TanganJelajah.

@onready var player_controller: PlayerController = $PlayerController
@onready var tangan: TanganJelajah = $Tangan
@onready var camera: Camera3D = $PlayerController/Camera3D

## sebab: siapa yang menangkap; data: jarak, cara, dan lain-lain.
signal player_caught(sebab: String, data: Dictionary)

var is_in_water: bool = false
var water_slow_factor: float = 0.0
var tertangkap: bool = false


func _enter_tree() -> void:
	add_to_group("player")
	var pc := $PlayerController as PlayerController
	pc.player_body = self
	pc.camera_node = $PlayerController/Camera3D
	pc.ketapel_node = $PlayerController/Camera3D/Ketapel


func _ready() -> void:
	tangan.camera = camera


func faktor_laju() -> float:
	return 1.0 - water_slow_factor if is_in_water else 1.0


# ===================== AIR =====================
var _di_air := 0
func apply_water_slowdown(factor: float) -> void:
	_di_air += 1
	is_in_water = true
	water_slow_factor = factor


func remove_water_slowdown() -> void:
	_di_air = maxi(_di_air - 1, 0)
	if _di_air == 0:
		is_in_water = false
		water_slow_factor = 0.0


# ===================== TERTANGKAP =====================
func catch(sebab: String, data: Dictionary = {}) -> void:
	if tertangkap:
		return
	tertangkap = true
	player_controller.lock_input(true)
	velocity = Vector3.ZERO
	player_caught.emit(sebab, data)


## Arahkan pandangan pemain ke si penangkap. tinggi >= 0: kamera turun ke ketinggian itu.
func face_threat(pos: Vector3, tinggi: float = -1.0) -> void:
	player_controller.snap_look_at(pos, tinggi)


# ===================== DIBACA MANDOR DAN HUD =====================
func is_crouching() -> bool:
	return player_controller.is_crouching()


func is_sprinting() -> bool:
	return player_controller.is_sprinting()


func is_flashlight_on() -> bool:
	return player_controller.is_flashlight_on()


func get_visibility() -> float:
	return player_controller.get_visibility()


func is_hidden() -> bool:
	return player_controller.is_hidden()


func set_in_bush(value: bool) -> void:
	player_controller.set_in_bush(value)
