extends RigidBody3D
class_name Fruit
## Satu tandan sawit: diam di pohon, jatuh saat dipotong, lalu menunggu diambil di tanah.
## Di pohon ia tidak bekerja sama sekali; pohonnya yang mengatur kapan ia terlihat (lihat Tree.gd).

const MASAK_DEKAT: PackedScene = preload("res://3D Asset/Buah_Sawit_Masak.gltf")
const MENTAH_DEKAT: PackedScene = preload("res://3D Asset/Buah_Sawit_Mentah.gltf")
const MASAK_JAUH: PackedScene = preload("res://3D Asset/Buah_Sawit_Masak_LowMesh.gltf")
const MENTAH_JAUH: PackedScene = preload("res://3D Asset/Buah_Sawit_Mentah_LowMesh.gltf")

const BERAT_BESAR := 45                # tandan pesanan
const LAPIS_BUAH := 16                 # lapisan tabrak 5: tidak pernah menghalangi pemain

var fruit_type: String = "Masak"
var berat: int = 18
var besar: bool = false                # tandan pesanan yang jauh lebih berat
var is_falling: bool = false
var has_touched_surface: bool = false
var can_be_collected: bool = false

var _dekat := false
var _model: Node3D = null
var _umur := 0.0
var _meluncur := false
var _tidur := 0.0

func _ready() -> void:
	add_to_group("buah")
	freeze = true
	mass = 1.0
	gravity_scale = 1.5
	linear_damp = 0.5
	angular_damp = 3.0
	collision_layer = LAPIS_BUAH
	collision_mask = 1
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	set_physics_process(false)

func masak() -> bool:
	return fruit_type == "Masak"

func set_fruit_type(type: String) -> void:
	fruit_type = type
	_pasang_model()

func atur_dekat(dekat: bool) -> void:
	if dekat != _dekat:
		_dekat = dekat
		_pasang_model()

func _pasang_model() -> void:
	if _model:
		_model.queue_free()
	var adegan := (MASAK_DEKAT if _dekat else MASAK_JAUH) if masak() else (MENTAH_DEKAT if _dekat else MENTAH_JAUH)
	_model = adegan.instantiate() as Node3D
	if besar:
		_model.scale = Vector3.ONE * 1.5
	($ModelContainer as Node3D).add_child(_model)

## Titik tangkainya, tempat bilah egrek mengait.
func titik_tangkai() -> Vector3:
	return global_position + Vector3.UP * (0.30 if not besar else 0.45)

## Dipotong dari pohon: jatuh ke arah pemotongnya, tidak ke balik batang.
func fall_from_tree(pemotong: Vector3) -> void:
	if is_falling:
		return
	var ke := pemotong - global_position
	ke.y = 0.0
	var arah := ke.normalized() * clampf(ke.length() * 0.42, 0.9, 1.9)
	jatuhkan(arah + Vector3(randf_range(-0.45, 0.45), randf_range(0.3, 0.9), randf_range(-0.45, 0.45)))

func jatuhkan(dorong: Vector3) -> void:
	remove_from_group("buah")
	add_to_group("buah_jatuh")
	process_mode = Node.PROCESS_MODE_INHERIT
	visible = true
	freeze = false
	is_falling = true
	_umur = 0.0
	_meluncur = false
	atur_dekat(true)
	reset_physics_interpolation()
	apply_impulse(dorong * mass, Vector3(0.05, 0.1, 0.0))
	set_physics_process(true)

func _physics_process(delta: float) -> void:
	_umur += delta
	if not has_touched_surface:
		# mendarat: kecepatan jatuhnya tadi besar, lalu tiba-tiba hilang
		if linear_velocity.y < -2.0:
			_meluncur = true
		if (_meluncur and linear_velocity.y > -0.6) or _umur > 2.0:
			has_touched_surface = true
			can_be_collected = true
			_tidur = 0.0
			Bunyi.di(global_position, "jatuh", -2.0, 34.0, 0.85 if besar else 1.0)
			NoiseManager.emit_noise(global_position, NoiseManager.LOUDNESS_FRUIT_LAND * (1.5 if besar else 1.0), "panen")
		return
	_tidur += delta
	if _tidur > 1.6 or (_tidur > 0.4 and linear_velocity.length() < 0.05):
		freeze = true
		set_physics_process(false)

func get_fruit_type() -> String:
	return fruit_type
