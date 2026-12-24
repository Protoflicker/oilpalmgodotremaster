extends Node3D
class_name RiverBridge
## Sungai + jembatan (level 3 & 4). Airnya memakai Art/cukil_air.gdshader; mengarungi air di luar
## jembatan memperlambat (zona Genangan di kiri/kanan), sedangkan menyeberang lewat jembatan
## batang sawit tidak melambat. Jembatannya di titik asal node ini, pada jalan kontrol.
## Tebingnya dibuat Kebun.gd supaya menyatu dengan tanah.

@export var length: float = 200.0   # panjang sungai (sepanjang sumbu X)
@export var width: float = 16.0     # lebar sungai (sepanjang sumbu Z)

const BRIDGE_GAP: float = 4.5       # setengah-lebar celah jembatan (x dalam [-gap, gap])
const JEMBATAN: PackedScene = preload("res://3D Asset/Jembatan.gltf")
const AIR: Material = preload("res://Art/bahan/cukil_air.tres")

func _ready() -> void:
	add_to_group("river")
	_build()

func _build() -> void:
	var water := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(length, width)
	water.mesh = pm
	var mat := AIR.duplicate() as ShaderMaterial
	mat.set_shader_parameter("half_width", width * 0.5)
	mat.set_shader_parameter("bank", 1.6)
	water.material_override = mat
	water.position = Vector3(0, 0.06, 0)
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)

	# Zona lambat (mengarungi air) di kiri & kanan celah jembatan.
	var half := length / 2.0
	var seg := half - BRIDGE_GAP
	if seg > 1.0:
		_add_slow(Vector3(-(half + BRIDGE_GAP) / 2.0, 1.0, 0.0), Vector3(seg, 2.0, width))
		_add_slow(Vector3((half + BRIDGE_GAP) / 2.0, 1.0, 0.0), Vector3(seg, 2.0, width))

	# Jembatan: batang sawit dijajarkan, dengan dua jalur papan untuk roda.
	add_child(JEMBATAN.instantiate())

func _add_slow(pos: Vector3, box_size: Vector3) -> void:
	var area := Area3D.new()
	area.set_script(load("res://Script/Genangan.gd"))
	area.position = pos
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = box_size
	cs.shape = box
	area.add_child(cs)
	add_child(area)
