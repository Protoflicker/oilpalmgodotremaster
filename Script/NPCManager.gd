extends Node
class_name NPCManager
## Menaruh penjaga dan satwa di kebun menurut isi level (GameState.LEVEL_CONFIG).
## Jumlah dan rutenya tetap, jadi pemain bisa mempelajari jalannya penjaga.

@export var harvester_npc_scene: PackedScene
@export var wild_boar_scene: PackedScene
## Titik-titik lama dari adegan level; tengahnya dipakai untuk menaruh pondok.
@export var manual_spawn_points: Array[Marker3D] = []

var tanah_y: float = 0.0

func _ready() -> void:
	add_to_group("npc_manager")

## rute: Array berisi Vector2 (x, z). mulai: nomor titik tempat ia berdiri.
func munculkan_penjaga(rute: Array, mata: Dictionary, mulai: int = 0) -> HarvesterNPC:
	var titik: Array[Vector3] = []
	for t: Vector2 in rute:
		titik.append(Vector3(t.x, tanah_y, t.y))
	var n := harvester_npc_scene.instantiate() as HarvesterNPC
	n.configure(mata)
	get_parent().add_child(n)
	n.global_position = titik[mulai] + Vector3.UP * 0.05
	n.atur_rute(titik, mulai)
	var ke := titik[(mulai + 1) % titik.size()] - titik[mulai]
	n.rotation.y = atan2(-ke.x, -ke.z)
	n.reset_physics_interpolation()
	return n

## Orang yang tidur di pondok (level 4).
func munculkan_orang_tidur(pos: Vector3, putar_y: float, mata: Dictionary) -> HarvesterNPC:
	var n := harvester_npc_scene.instantiate() as HarvesterNPC
	n.configure(mata)
	n.current_state = HarvesterNPC.NPCState.TIDUR
	get_parent().add_child(n)
	n.global_position = pos
	n.rotation.y = putar_y
	n.atur_rute([pos + Vector3(0.0, 0.0, 9.0), pos + Vector3(12.0, 0.0, 9.0)] as Array[Vector3], 0)
	n.tidurkan()
	n.reset_physics_interpolation()
	return n

func munculkan_satwa(pos: Vector2, harimau: bool = false) -> WildBoar:
	var n := wild_boar_scene.instantiate() as WildBoar
	get_parent().add_child(n)
	n.global_position = Vector3(pos.x, tanah_y + 0.05, pos.y)
	n.rotation.y = randf() * TAU
	n.siapkan(n.global_position, harimau)
	n.reset_physics_interpolation()
	return n
