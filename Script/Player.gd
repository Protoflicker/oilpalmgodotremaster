extends CharacterBody3D
class_name Player
## Badan pemain: isi keranjang, pengaruh berat dan air pada kecepatan, dan saat tertangkap.
## Gerak dan kamera ada di PlayerController, memotong dan mengambil ada di InteractionSystem.

@onready var player_controller: PlayerController = $PlayerController
@onready var interaction_system: InteractionSystem = $InteractionSystem
@onready var camera: Camera3D = $PlayerController/Camera3D

signal carried_fruits_updated(ripe_count: int, total_kg: int)
signal player_fully_ready
## sebab: kunci akhir di Loc ("penjaga", "pondok", "babi", "harimau", "ular"); data: jarak, cara, dll.
signal player_caught(sebab: String, data: Dictionary)

const KAPASITAS := 80                  # kg di keranjang biasa
const KAPASITAS_BESAR := 120
const LAMBAT_PER_KG := 0.0034          # 80 kg membuat pemain 27 persen lebih lambat

## Berat tiap tandan di keranjang. Tandan yang dijatuhkan kembali punya berat yang sama.
var bawaan: Array[int] = []
var is_in_water: bool = false
var water_slow_factor: float = 0.0
var tertangkap: bool = false

var _buah: PackedScene = preload("res://Scene/fruit.tscn")

func _enter_tree() -> void:
	add_to_group("player")
	var pc := $PlayerController as PlayerController
	pc.player_body = self
	pc.camera_node = $PlayerController/Camera3D
	pc.egrek_node = $PlayerController/Camera3D/Egrek
	pc.tojok_node = $PlayerController/Camera3D/Tojok
	pc.ketapel_node = $PlayerController/Camera3D/Ketapel

func _ready() -> void:
	interaction_system.camera = camera
	interaction_system.player_controller = player_controller
	await get_tree().process_frame
	player_fully_ready.emit()

# ===================== KERANJANG =====================
func kapasitas() -> int:
	return KAPASITAS_BESAR if GameState.punya_alat("keranjang") else KAPASITAS

func get_carried_ripe_fruits() -> int:
	return bawaan.size()

func get_carried_ripe_kg() -> int:
	var total := 0
	for b in bawaan:
		total += b
	return total

func muat_lagi(berat: int) -> bool:
	return get_carried_ripe_kg() + berat <= kapasitas()

func add_to_inventory(berat: int) -> void:
	bawaan.append(berat)
	carried_fruits_updated.emit(bawaan.size(), get_carried_ripe_kg())

## Ambil satu tandan dari keranjang (untuk dilempar ke truk). 0 bila kosong.
func keluarkan_satu() -> int:
	if bawaan.is_empty():
		return 0
	var berat: int = bawaan.pop_back()
	carried_fruits_updated.emit(bawaan.size(), get_carried_ripe_kg())
	return berat

## Jatuhkan semua supaya bisa lari. Tandannya tetap di tanah dan bisa diambil lagi.
func jatuhkan_muatan() -> void:
	if bawaan.is_empty():
		return
	var arah := -global_basis.z
	for i in bawaan.size():
		var b := _buah.instantiate() as Fruit
		get_parent().add_child(b)
		var geser := arah.rotated(Vector3.UP, (i - (bawaan.size() - 1) * 0.5) * 0.55) * 1.0
		b.global_position = global_position + geser + Vector3.UP * 0.7
		b.berat = bawaan[i]
		b.set_fruit_type("Masak")
		b.jatuhkan(geser * 0.6)
	bawaan.clear()
	carried_fruits_updated.emit(0, 0)
	NoiseManager.emit_noise(global_position, NoiseManager.LOUDNESS_LOAD, "muat")
	Bunyi.ui("jatuh", -4.0)

## 0 kosong .. 1 keranjang biasa penuh.
func beban() -> float:
	return float(get_carried_ripe_kg()) / KAPASITAS

func faktor_laju() -> float:
	var f := maxf(1.0 - get_carried_ripe_kg() * LAMBAT_PER_KG, 0.58)
	if is_in_water:
		f *= 1.0 - water_slow_factor
	return f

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

## Arahkan pandangan pemain ke si penangkap. tinggi >= 0: pemain terjatuh, kamera turun ke ketinggian itu.
func face_threat(pos: Vector3, tinggi: float = -1.0) -> void:
	player_controller.snap_look_at(pos, tinggi)

# ===================== DIBACA MUSUH DAN HUD =====================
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
