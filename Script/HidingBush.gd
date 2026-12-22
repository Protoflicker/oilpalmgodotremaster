extends Area3D
class_name HidingBush
## Semak persembunyian (GDD: Hiding & Stealth Mechanic) + bahaya ULAR (Wildlife Hazard).
## Saat player di dalam semak ia bisa bersembunyi (jongkok + senter mati = nyaris tak terlihat).
## Namun ada peluang ular bersembunyi di semak: bila player berlama-lama, ular menggigit
## (game over). Pola acak ini menambah elemen kejutan sesuai GDD.

var snake_chance: float = 0.0
var has_snake_rolled: bool = false
var player_inside: Node = null

const ULAR: PackedScene = preload("res://3D Asset/Ular.gltf")

func _ready() -> void:
	add_to_group("hiding_bush")
	snake_chance = float(GameState.get_config().get("snake_chance", 0.0))
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	if body.has_method("set_in_bush"):
		body.set_in_bush(true)
	player_inside = body
	_maybe_snake(body)

func _on_body_exited(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	if body.has_method("set_in_bush"):
		body.set_in_bush(false)
	if player_inside == body:
		player_inside = null

func _maybe_snake(body: Node) -> void:
	if snake_chance <= 0.0 or has_snake_rolled:
		return
	has_snake_rolled = true
	if randf() > snake_chance:
		return

	# Peringatan 2 detik sebelum gigitan — beri waktu player bereaksi & kabur dari semak.
	var uis = get_tree().get_nodes_in_group("ui_manager")
	if uis.size() > 0 and uis[0].has_method("show_notification"):
		uis[0].show_notification(Loc.t("snake_warn"))

	var ular := _munculkan_ular(body)

	await get_tree().create_timer(2.0).timeout
	var kena := player_inside == body and is_instance_valid(body)
	if is_instance_valid(ular):
		_ular_menyambar(ular, kena)
	if is_instance_valid(self) and kena:
		if is_instance_valid(ular) and body.has_method("face_threat"):
			_sambar_muka(ular, body as Node3D)
		if body.has_method("catch"):
			body.catch(Loc.t("snake_bite"))

## Ular muncul di depan kaki player, menghadap kepadanya, selama masa peringatan.
func _munculkan_ular(body: Node) -> Node3D:
	if not body is Node3D:
		return null
	var p := body as Node3D
	var depan := -p.global_transform.basis.z
	depan.y = 0.0
	var ular := ULAR.instantiate() as Node3D
	add_child(ular)
	var titik := p.global_position + depan.normalized() * 1.5
	ular.global_position = Vector3(titik.x, global_position.y + 0.55, titik.z)     # melingkar di antara pelepah, tudungnya di atasnya
	var ke := p.global_position - ular.global_position
	ular.global_rotation = Vector3(0.0, atan2(-ke.z, ke.x), 0.0)     # modelnya menghadap +X
	ular.scale = Vector3.ONE * 0.2
	var tw := create_tween()
	# cahaya kecil di depan lehernya: bagian gambar yang harus terlihat, disayat paling terang
	var terang := OmniLight3D.new()
	terang.light_color = Color(1.0, 0.93, 0.74)
	terang.light_energy = 1.1
	terang.omni_range = 1.1
	terang.position = Vector3(0.55, 0.62, 0.0)
	ular.add_child(terang)
	tw.tween_property(ular, "scale", Vector3.ONE * 1.2, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return ular

func _ular_menyambar(ular: Node3D, kena: bool) -> void:
	if kena:
		return
	var arah := ular.global_transform.basis.x.normalized()
	var tw := create_tween()
	tw.tween_property(ular, "global_position", ular.global_position - arah * 1.6 - Vector3.UP * 0.4, 0.7)
	tw.tween_callback(ular.queue_free)

## Gigitan: kepala ular melesat ke depan mata. Pelepah semaknya disingkirkan selama gambar cetak,
## kalau tidak ularnya tenggelam di antara daun.
const KEPALA_ULAR := Vector3(0.06, 0.64, 0.0)
func _sambar_muka(ular: Node3D, body: Node3D) -> void:
	var disembunyikan: Array[Node3D] = []
	for n in get_children():
		if n is Node3D and n != ular and not n is CollisionShape3D and (n as Node3D).visible:
			(n as Node3D).visible = false
			disembunyikan.append(n)
	var ke := body.global_position - ular.global_position
	ke.y = 0.0
	var muka := body.global_position - ke.normalized() * 0.55 + Vector3.UP * 0.92
	ular.scale = Vector3.ONE * 1.5
	var tw := create_tween()
	tw.tween_property(ular, "global_position", muka - ular.global_basis * KEPALA_ULAR, 0.08)
	tw.tween_interval(1.1)
	tw.tween_callback(func() -> void:
		ular.queue_free()
		for n in disembunyikan:
			if is_instance_valid(n):
				n.visible = true)
	get_tree().call_group("horror_overlay", "atur_sorot", 1.6)
	body.call("face_threat", muka, 1.02)
