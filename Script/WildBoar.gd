extends CharacterBody3D
class_name WildBoar

enum BoarState {
	SPAWN,
	CHASE,
	ATTACK,
	IDLE,
	FLEE
}

# DIUBAH: Hapus @export dari variabel statistik
var move_speed: float = 8.0
var attack_range: float = 2.5
var detection_range: float = 20.0
var attack_cooldown: float = 2.0

# Export variables - simple configuration
@export var attack_damage: int = 20

# GDD level 4: harimau, dengan model sendiri dan stat yang dinaikkan.
var is_tiger: bool = false
const HARIMAU: PackedScene = preload("res://3D Asset/Harimau.gltf")

func configure_boar(cfg: Dictionary) -> void:
	is_tiger = bool(cfg.get("is_tiger", false))
	if cfg.has("move_speed"):
		move_speed = float(cfg["move_speed"])
	if cfg.has("detection_range"):
		detection_range = float(cfg["detection_range"])
	if cfg.has("attack_range"):
		attack_range = float(cfg["attack_range"])
	if is_tiger:
		_jadi_harimau()

## Ganti rupa babi dengan harimau dan sesuaikan badan tabraknya.
func _jadi_harimau() -> void:
	var lama := get_node_or_null("Babi Hutan") as Node3D
	if lama == null:
		return
	var baru := HARIMAU.instantiate() as Node3D
	baru.name = "Harimau"
	baru.transform = lama.transform
	add_child(baru)
	lama.name = "Lama"
	lama.queue_free()
	animation_player = baru.find_child("AnimationPlayer", true, false)
	current_animation = ""
	play_animation(idle_animation_name if current_state != BoarState.CHASE else chase_animation_name, true)
	var cs := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if cs:
		var badan := CapsuleShape3D.new()
		badan.radius = 0.55
		badan.height = 2.6
		cs.shape = badan
		cs.position = Vector3(0.0, 0.62, 0.0)

# Variabel animasi
@export var chase_animation_name: String = "Chase"
@export var idle_animation_name: String = "Idle"
@export var attack_animation_name: String = "Attack"

var current_state: BoarState = BoarState.SPAWN
var player_node: Node3D = null
var camera_node: Camera3D = null

var attack_timer: float = 0.0
var can_attack: bool = true

# Untuk animasi sederhana
var animation_player: AnimationPlayer = null
var current_animation: String = ""
var is_attack_playing: bool = false

# Variabel audio - DITAMBAHKAN DARI BRANCH ANSELMARIO
var audio_player: AudioStreamPlayer3D
var pig3_sound: AudioStream

# Setter untuk statistik dari GameModeManager
func set_stats(new_detection_range: float, new_move_speed: float, new_attack_range: float, new_attack_cooldown: float):
	detection_range = new_detection_range
	move_speed = new_move_speed
	attack_range = new_attack_range
	attack_cooldown = new_attack_cooldown
	
	print("WildBoar statistik diatur:")
	print("  - Detection range: ", detection_range)
	print("  - Move speed: ", move_speed)
	print("  - Attack range: ", attack_range)
	print("  - Attack cooldown: ", attack_cooldown)

func _ready():
	add_to_group("wild_boar")
	add_to_group("enemy")
	setup_collision_config()
	
	# Cari AnimationPlayer secara otomatis
	find_animation_player_auto()
	
	# Setup audio player - DITAMBAHKAN DARI BRANCH ANSELMARIO
	setup_audio_player()
	
	transition_to_state(BoarState.SPAWN)

func find_animation_player_auto():
	# Cari AnimationPlayer di dalam scene tree
	animation_player = find_child("AnimationPlayer", true, false)
	
	# Jika tidak ditemukan langsung, cari secara rekursif
	if not animation_player:
		var all_nodes = get_tree().get_nodes_in_group("animation")
		for node in all_nodes:
			if node is AnimationPlayer:
				animation_player = node
				break
	
	# Debug info
	if animation_player:
		print("AnimationPlayer ditemukan untuk WildBoar")
		print("Animasi yang tersedia: ", animation_player.get_animation_list())
	else:
		print("Peringatan: AnimationPlayer tidak ditemukan untuk WildBoar")

# Setup audio player - DITAMBAHKAN DARI BRANCH ANSELMARIO
func setup_audio_player():
	# Membuat AudioStreamPlayer3D untuk suara babi
	audio_player = AudioStreamPlayer3D.new()
	add_child(audio_player)
	audio_player.bus = "SFX"
	audio_player.volume_db = 0
	audio_player.max_distance = 20
	audio_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	
	# Memuat file suara pig3.mp3
	pig3_sound = load("res://soundeffect/pig3.mp3")
	if not pig3_sound:
		print("Peringatan: File audio pig3.mp3 tidak ditemukan di res://soundeffect/")

# Play hit sound - DITAMBAHKAN DARI BRANCH ANSELMARIO
func play_hit_sound():
	if audio_player and pig3_sound:
		audio_player.stream = pig3_sound
		audio_player.play()

# Flee from player - DITAMBAHKAN DARI BRANCH ANSELMARIO
func flee_from_player():
	## Babi lari ketika terkena ketapel
	print("Babi terkena ketapel! Mulai kabur...")
	transition_to_state(BoarState.FLEE)
	play_hit_sound()
		
# Di WildBoar.gd, tambahkan fungsi:
func return_to_spawn():
	print("WildBoar kembali ke spawn dan akan hilang...")
	
	# Mainkan animasi kabur jika ada
	if animation_player and animation_player.has_animation("RunAway"):
		play_animation("RunAway", false)
		await animation_player.animation_finished
	
	# **DESTROY** objek
	queue_free()

func setup_collision_config():
	# Enemy layer (samakan dengan HarvesterNPC) supaya bisa kena raycast ketapel.
	collision_layer = 0
	set_collision_layer_value(4, true)   # layer musuh
	collision_mask = 1                    # hanya tabrakan dengan tanah

	# Tambahkan collision shape jika belum ada
	var collision_shape = find_child("CollisionShape3D", true, false)
	if not collision_shape:
		collision_shape = CollisionShape3D.new()
		collision_shape.shape = CapsuleShape3D.new()
		collision_shape.shape.height = 2.0
		collision_shape.shape.radius = 0.5
		add_child(collision_shape)
		collision_shape.owner = get_tree().edited_scene_root

func _physics_process(delta):
	state_process(delta)
	
	# Apply gravity
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0  # Reset vertical velocity on floor
	
	# Move and slide
	move_and_slide()
	
	# Update attack cooldown
	if attack_timer > 0:
		attack_timer -= delta
		if attack_timer <= 0:
			can_attack = true

func state_process(delta):
	# Cari player jika belum ada
	if not player_node or not is_instance_valid(player_node):
		find_player()
		if not player_node:
			return
	
	# Check if player is dead
	var player_is_dead = false
	if player_node.has_method("is_player_dead"):
		player_is_dead = player_node.is_player_dead()
	
	if player_is_dead:
		transition_to_state(BoarState.IDLE)
		return
	
	var distance_to_player = global_position.distance_to(player_node.global_position)
	
	match current_state:
		BoarState.SPAWN:
			initialize_boar()
			
		BoarState.CHASE:
			if distance_to_player <= attack_range:
				transition_to_state(BoarState.ATTACK)
			elif distance_to_player <= detection_range:
				# Mengejar player
				move_towards_target(player_node.global_position)
				# Play animasi Chase dengan loop
				play_animation(chase_animation_name, true)
			else:
				# Player terlalu jauh, idle
				transition_to_state(BoarState.IDLE)
			
		BoarState.ATTACK:
			if distance_to_player > attack_range * 1.2:
				# Player keluar dari jarak serang, kejar lagi
				transition_to_state(BoarState.CHASE)
			elif can_attack:
				perform_attack()
			else:
				# Tetap lihat ke player saat dalam jarak serang
				var direction = (player_node.global_position - global_position).normalized()
				direction.y = 0
				if direction.length() > 0.1:
					look_at(global_position + direction, Vector3.UP)
				# Jika tidak menyerang, kembali ke idle animasi
				if not is_attack_playing:
					play_animation(idle_animation_name, true)
			
		BoarState.IDLE:
			# Jika player masuk range deteksi, kejar
			if distance_to_player <= detection_range and not player_is_dead:
				transition_to_state(BoarState.CHASE)
			else:
				# Idle animation dengan loop
				velocity.x = 0
				velocity.z = 0
				play_animation(idle_animation_name, true)
		
		BoarState.FLEE:
			# Babi lari menjauhi player dengan kecepatan 1.5x
			var direction = (global_position - player_node.global_position).normalized()
			direction.y = 0
			velocity.x = direction.x * move_speed * 1.5
			velocity.z = direction.z * move_speed * 1.5
			
			# Play animasi lari jika ada
			play_animation(chase_animation_name, true)
			
			# Check apakah sudah cukup jauh dari player, jika ya hilang
			if distance_to_player > detection_range * 1.5:
				return_to_spawn()

func perform_attack():
	if not player_node or not is_instance_valid(player_node):
		return
	
	if not can_attack:
		return
	
	# Cek apakah player masih hidup
	if player_node.has_method("is_player_dead") and player_node.is_player_dead():
		transition_to_state(BoarState.IDLE)
		return
	
	# Tandai sedang memainkan animasi serangan
	is_attack_playing = true
	
	# Play attack animation (non-loop)
	play_animation(attack_animation_name, false)
	
	# Tunggu sedikit untuk sinkronisasi animasi dengan damage
	await get_tree().create_timer(0.3).timeout
	
	# GDD: serangan satwa liar = game over langsung (tanpa sistem health).
	var reason: String = Loc.t("killed_tiger") if is_tiger else Loc.t("killed_boar")
	_tatap = 0.75
	_tatap_kepala()
	if animation_player:
		animation_player.speed_scale = 0.35          # gambar cetaknya menahan pose terkaman
		get_tree().create_timer(0.7).timeout.connect(func() -> void:
			if is_instance_valid(animation_player):
				animation_player.speed_scale = 1.0)
	# bulu babi gelap: perlu cahaya lebih kuat supaya mukanya tersayat
	get_tree().call_group("horror_overlay", "atur_sorot", 1.0 if is_tiger else 5.0)
	if player_node.has_method("catch"):
		player_node.catch(reason)
	elif player_node.has_method("take_damage"):
		player_node.take_damage(attack_damage, reason)
	
	# Attack cooldown
	can_attack = false
	attack_timer = attack_cooldown
	
	# Tunggu animasi serangan selesai
	if animation_player and animation_player.has_animation(attack_animation_name):
		var attack_anim = animation_player.get_animation(attack_animation_name)
		if attack_anim:
			await get_tree().create_timer(attack_anim.length - 0.3).timeout
	
	# Reset flag
	is_attack_playing = false
	
	# Kembali ke chase state setelah attack
	if current_state == BoarState.ATTACK:
		transition_to_state(BoarState.CHASE)

## Selama gambar penangkapan tampil, pandangan pemain mengikuti kepala si penyerang, dan badannya
## merapat sampai mukanya memenuhi layar, dari jarak berapa pun terkamannya dimulai.
const MUKA := {
	true: {"kamera": 0.98, "jarak": 0.86, "maju": 0.16},      # harimau
	false: {"kamera": 0.92, "jarak": 0.80, "maju": 0.12},     # babi: dari sedikit di atas, supaya matanya kelihatan
}
var _tatap: float = 0.0
var _rangka: Skeleton3D = null

func _process(delta: float) -> void:
	if _tatap > 0.0:
		_tatap -= delta
		_tatap_kepala(1.0 - exp(-delta * 18.0))

func _tatap_kepala(rapat: float = 0.0) -> void:
	if not is_instance_valid(player_node) or not player_node.has_method("face_threat"):
		return
	if not is_instance_valid(_rangka) or not is_ancestor_of(_rangka):
		var semua := find_children("*", "Skeleton3D", true, false)
		_rangka = semua.back() if not semua.is_empty() else null
	var ukur: Dictionary = MUKA[is_tiger]
	var sasaran := global_position + Vector3.UP * (1.0 if is_tiger else 0.6)
	if _rangka:
		var tulang := _rangka.find_bone("Kepala")
		if tulang >= 0:
			sasaran = _rangka.global_transform * _rangka.get_bone_global_pose(tulang) * Vector3(0.0, ukur["maju"], 0.0)
	var ke := player_node.global_position - sasaran
	ke.y = 0.0
	velocity = Vector3.ZERO
	global_position += ke.normalized() * (ke.length() - float(ukur["jarak"])) * rapat
	player_node.face_threat(sasaran, ukur["kamera"])

func transition_to_state(new_state: BoarState):
	state_exit(current_state)
	current_state = new_state
	state_enter(new_state)

func state_enter(state: BoarState):
	match state:
		BoarState.SPAWN:
			play_animation(idle_animation_name, true)
			
		BoarState.CHASE:
			can_attack = true
			attack_timer = 0.0
			is_attack_playing = false
			play_animation(chase_animation_name, true)
			play_hit_sound()
			
		BoarState.ATTACK:
			# Hanya set state, animasi akan diputar di perform_attack()
			pass
			
		BoarState.IDLE:
			play_animation(idle_animation_name, true)
		
		BoarState.FLEE:
			# Play flee animation dan sound
			play_animation(chase_animation_name, true)
			play_hit_sound()

func state_exit(state: BoarState):
	# Reset attack flag saat keluar dari attack state
	if state == BoarState.ATTACK:
		is_attack_playing = false

func move_towards_target(target_position: Vector3):
	var direction = (target_position - global_position).normalized()
	direction.y = 0
	direction = _hindari_batang(direction)
	
	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed
	
	# Rotasi untuk menghadap target
	if direction.length() > 0.1:
		look_at(global_position + direction, Vector3.UP)

## Menabrak batang sawit: geser menyusurinya, jangan berhenti di depannya.
func _hindari_batang(arah: Vector3) -> Vector3:
	if not is_on_wall():
		return arah
	var n := get_wall_normal()
	n.y = 0.0
	if n.length() < 0.1 or arah.dot(-n) < 0.35:
		return arah
	var samping := n.normalized().cross(Vector3.UP)
	if samping.dot(arah) < 0.0:
		samping = -samping
	return (arah + samping * 1.3).normalized()

func initialize_boar():
	find_player()
	if player_node:
		# Langsung mulai mengejar player
		transition_to_state(BoarState.CHASE)
	else:
		# Jika player belum ditemukan, tunggu sebentar lalu coba lagi
		await get_tree().create_timer(0.5).timeout
		find_player()
		if player_node:
			transition_to_state(BoarState.CHASE)
		else:
			transition_to_state(BoarState.IDLE)

func find_player():
	if not is_inside_tree():
		await get_tree().process_frame
		if not is_inside_tree():
			return
	
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player_node = players[0]

func play_animation(anim_name: String, loop: bool = false):
	# Jika animasi sama dan sedang diputar, jangan ganggu
	if anim_name == current_animation and animation_player and animation_player.is_playing():
		return
	
	if animation_player and animation_player.has_animation(anim_name):
		current_animation = anim_name
		
		# Set loop mode jika tersedia
		var anim = animation_player.get_animation(anim_name)
		if anim:
			if loop:
				anim.loop_mode = Animation.LOOP_LINEAR
			else:
				anim.loop_mode = Animation.LOOP_NONE
		
		animation_player.play(anim_name)
	else:
		# Coba cari animasi dengan nama yang mirip
		if animation_player:
			for anim in animation_player.get_animation_list():
				if anim_name.to_lower() in anim.to_lower():
					current_animation = anim
					
					# Set loop mode
					var anim_ref = animation_player.get_animation(anim)
					if anim_ref:
						if loop:
							anim_ref.loop_mode = Animation.LOOP_LINEAR
						else:
							anim_ref.loop_mode = Animation.LOOP_NONE
					
					animation_player.play(anim)
					return
			
			# Fallback ke animasi pertama yang ada
			var animations = animation_player.get_animation_list()
			if animations.size() > 0:
				current_animation = animations[0]
				animation_player.play(animations[0])

# Public methods untuk interaksi eksternal
func stun_boar(duration: float = 1.5):
	# Interupsi state saat ini
	can_attack = false
	attack_timer = duration
	is_attack_playing = false
	
	# Coba mainkan animasi "Hurt" jika ada
	if animation_player and animation_player.has_animation("Hurt"):
		play_animation("Hurt", false)
	else:
		play_animation(idle_animation_name, true)
	
	# Stop movement selama stunned
	velocity = Vector3.ZERO
	
	# Kembali ke chase setelah stun
	await get_tree().create_timer(duration).timeout
	if is_instance_valid(self) and player_node and is_instance_valid(player_node):
		if not player_node.has_method("is_player_dead") or not player_node.is_player_dead():
			transition_to_state(BoarState.CHASE)

func is_chasing() -> bool:
	return current_state == BoarState.CHASE

func is_attacking() -> bool:
	return current_state == BoarState.ATTACK

func get_current_state() -> String:
	match current_state:
		BoarState.SPAWN:
			return "SPAWN"
		BoarState.CHASE:
			return "CHASE"
		BoarState.ATTACK:
			return "ATTACK"
		BoarState.IDLE:
			return "IDLE"
		_:
			return "UNKNOWN"
