extends RigidBody3D
class_name DecoyStone
## Batu dekoy (Q). Saat mendarat ia berbunyi, dan penghuni kebun datang memeriksa titik itu.

const MAX_LIFETIME: float = 8.0
var has_landed: bool = false
var life_timer: float = 0.0

func _ready() -> void:
	add_to_group("decoy_stone")
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	collision_layer = 0
	collision_mask = 1
	contact_monitor = true
	max_contacts_reported = 4
	mass = 0.4
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	life_timer += delta
	if life_timer >= MAX_LIFETIME:
		queue_free()

func _on_body_entered(body: Node) -> void:
	if has_landed or body.is_in_group("player"):
		return
	has_landed = true
	life_timer = MAX_LIFETIME - 2.5
	NoiseManager.emit_noise(global_position, NoiseManager.LOUDNESS_STONE, "batu")
	Bunyi.di(global_position, "ketapel", -2.0, 40.0, 1.35)
