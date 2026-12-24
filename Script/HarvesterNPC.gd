extends CharacterBody3D
class_name HarvesterNPC
## Penjaga kebun. Ia berjalan di rute tetap, menoleh kalau curiga, mendatangi suara, dan mengejar
## kalau sudah yakin melihat pemain. Setiap tahap punya tanda sendiri di layar (lihat UIManager),
## dan ia mencatat apa yang membuatnya datang supaya layar kalah bisa menceritakannya.

enum NPCState { PATROL, CURIGA, INVESTIGATE, CHASE, SEARCH, CAUGHT, PINGSAN, TIDUR }

@export var animation_player: AnimationPlayer

# --- Diisi NPCManager.configure() menurut level ---
var patrol_speed: float = 2.1
var investigate_speed: float = 3.2
var chase_speed: float = 6.4
var sight_range: float = 22.0          # jarak pandang ke pemain yang bersenter
var fov_degrees: float = 100.0
var detection_fill_time: float = 0.6   # detik melihat jelas dari dekat sampai yakin
var has_flashlight: bool = true
var rute: Array[Vector3] = []

const JANGKAU_TANGKAP := 1.3
const BATAS_CURIGA := 0.35
const TAHAN_KEJAR := 2.0               # masih mengejar selama ini setelah pemain hilang dari pandangan
const NAPAS := 11.0                    # setelah mengejar selama ini ia mulai kehabisan napas
const GRAVITASI := 25.0
const PERCEPATAN := 16.0
const LAMA_JAGA := 30.0                # orang pondok tidur lagi setelah selama ini tidak ada apa-apa

## Rentang z sungai (utara, selatan) dan setengah lebar jembatan; mengarungi air juga memperlambat penjaga.
static var sungai := Vector2.ZERO

var current_state: NPCState = NPCState.PATROL
var player_node: Player = null
var detection_level: float = 0.0       # 0..1, digambar sebagai baji kuning di sekitar bidikan
var is_stunned: bool = false

var flashlight: SpotLight3D = null
var _rute_ke := 0
var _tunggu := 0.0
var _waktu := 0.0                      # lama berada di keadaan sekarang
var _tak_lihat := 99.0                 # detik sejak terakhir melihat pemain
var _terakhir := Vector3.ZERO          # tempat pemain terakhir terlihat atau terdengar
var _tahu_semak := false               # melihat sendiri pemain masuk semak
var _cari: Array[Vector3] = []
var _puncak_curiga := 0.0
var _jeda_curiga := 0.0
var _macet := 0.0
var _samping := 0.0                    # sisa waktu menghindar ke samping setelah macet
var _sisi := 1.0
var _gagal := 0                        # berapa kali macet di jalan ke tempat yang sama
var _pondok: Pondok = null
var _langkah := 0.0
var _arah_awal := 0.0
var _bangun := 0.0
var _dengkur := 0.0
var _ranjang := Vector3.INF            # tempat tidurnya; INF berarti penjaga biasa
var _ranjang_arah := 0.0
var _jaga := 0.0
var _sebab: Dictionary = {}
var _bunyi_terakhir := ""
var _umur_bunyi := 99.0

func _ready() -> void:
	add_to_group("harvester_npc")
	add_to_group("enemy")
	collision_layer = 8                # lapisan musuh
	collision_mask = 1
	if animation_player == null:
		animation_player = find_child("AnimationPlayer", true, false) as AnimationPlayer
	NoiseManager.noise_emitted.connect(_on_noise_emitted)
	player_node = get_tree().get_first_node_in_group("player") as Player
	if has_flashlight and current_state != NPCState.TIDUR:
		_pasang_senter()
	else:
		_tampilkan_senter(false)

func configure(cfg: Dictionary) -> void:
	patrol_speed = cfg.get("patrol_speed", patrol_speed)
	chase_speed = cfg.get("chase_speed", chase_speed)
	sight_range = cfg.get("sight_range", sight_range)
	detection_fill_time = cfg.get("detection_fill_time", detection_fill_time)

## Titik-titik rute. mulai: titik tempat ia berdiri sekarang.
func atur_rute(titik: Array[Vector3], mulai: int = 0) -> void:
	rute = titik
	_rute_ke = (mulai + 1) % maxi(titik.size(), 1)

# ===================== SENTER =====================
func _tampilkan_senter(nyala: bool) -> void:
	var senter := find_child("Senter", true, false) as Node3D
	if senter:
		senter.visible = nyala

func _pasang_senter() -> void:
	_tampilkan_senter(true)
	if flashlight:
		flashlight.visible = true
		return
	flashlight = SpotLight3D.new()
	flashlight.light_energy = 5.0
	flashlight.light_color = Color(1.0, 0.93, 0.78)
	flashlight.spot_range = 22.0
	flashlight.spot_angle = 28.0
	flashlight.spot_attenuation = 1.5
	flashlight.shadow_enabled = true
	add_child(flashlight)
	flashlight.position = Vector3(0.34, 1.15, -0.62)   # ujung senter di tangan kanan
	flashlight.add_child(Cukil.sinar(Color(1.0, 0.93, 0.78), 1.15, true))

# ===================== TIAP LANGKAH FISIKA =====================
func _physics_process(delta: float) -> void:
	_waktu += delta
	_tak_lihat += delta
	_jeda_curiga -= delta
	_umur_bunyi += delta
	velocity.y = velocity.y - GRAVITASI * delta if not is_on_floor() else -0.5

	var tuju := Vector3.ZERO
	match current_state:
		NPCState.TIDUR:
			_tidur(delta)
			return
		NPCState.CAUGHT:
			velocity.x = 0.0
			velocity.z = 0.0
			move_and_slide()
			return
		NPCState.PINGSAN:
			if _waktu > 3.6:
				is_stunned = false
				_cari = [_terakhir]
				_ganti(NPCState.SEARCH)
		_:
			_lihat(delta)
			tuju = _pikir(delta)

	var datar := Vector3(velocity.x, 0.0, velocity.z).move_toward(tuju, PERCEPATAN * delta)
	velocity.x = datar.x
	velocity.z = datar.z
	move_and_slide()
	_gerakkan_kaki(delta)
	_periksa_macet(tuju, delta)

## Mengembalikan kecepatan yang diinginkan.
func _pikir(delta: float) -> Vector3:
	match current_state:
		NPCState.PATROL:
			return _patroli(delta)
		NPCState.CURIGA:
			_hadap(_terakhir - global_position, 5.0, delta)
			if _waktu > 1.4:
				if detection_level < 0.12 and _puncak_curiga < 0.55:
					_ganti(NPCState.PATROL)
				else:
					_ganti(NPCState.INVESTIGATE)
		NPCState.INVESTIGATE:
			if _datar(_terakhir) > 1.4:
				return _menuju(_terakhir, investigate_speed, 4.0, delta)
			_tengok(delta, 1.5)
			_tunggu += delta
			if _tunggu > 3.2:
				_ganti(NPCState.PATROL)
		NPCState.CHASE:
			return _kejar(delta)
		NPCState.SEARCH:
			if _cari.is_empty():
				_ganti(NPCState.PATROL)
			elif _datar(_cari[0]) > 1.4:
				return _menuju(_cari[0], investigate_speed * 1.1, 4.5, delta)
			else:
				_tengok(delta, 2.0)
				_tunggu += delta
				if _tunggu > 1.8:
					_tunggu = 0.0
					_cari.pop_front()
	return Vector3.ZERO

func _patroli(delta: float) -> Vector3:
	if rute.is_empty():
		_tengok(delta, 0.8)
		return Vector3.ZERO
	if _ranjang != Vector3.INF:
		_jaga += delta
		if _jaga > LAMA_JAGA:
			if _datar(_ranjang) > 0.4:
				return _menuju(_ranjang, patrol_speed, 2.6, delta)
			_tidur_lagi()
			return Vector3.ZERO
	if _tunggu > 0.0:
		_tunggu -= delta
		_tengok(delta, 1.1)
		return Vector3.ZERO
	if _datar(rute[_rute_ke]) < 1.2:
		_rute_ke = (_rute_ke + 1) % rute.size()
		_tunggu = randf_range(1.2, 2.6)
		_arah_awal = rotation.y
		_waktu = 0.0
		return Vector3.ZERO
	return _menuju(rute[_rute_ke], patrol_speed, 2.6, delta)

func _kejar(delta: float) -> Vector3:
	if player_node == null or player_node.tertangkap:
		return Vector3.ZERO
	var jarak := _datar(player_node.global_position)
	var bersembunyi := player_node.is_hidden()
	if _tak_lihat < 0.4 or _tahu_semak:
		_terakhir = player_node.global_position
	if jarak < JANGKAU_TANGKAP and (not bersembunyi or _tahu_semak):
		_tangkap()
		return Vector3.ZERO
	if _tak_lihat > TAHAN_KEJAR and not _tahu_semak:
		# hilang: periksa tempat terakhir, lalu dua titik di sekitarnya
		_cari = [_terakhir]
		for i in 2:
			_cari.append(_terakhir + Vector3(randf_range(4.0, 7.5), 0.0, 0.0).rotated(Vector3.UP, randf() * TAU))
		_ganti(NPCState.SEARCH)
		return Vector3.ZERO
	return _menuju(_terakhir, chase_speed * (1.0 if _waktu < NAPAS else 0.72), 9.0, delta)

# ===================== MELIHAT =====================
func _lihat(delta: float) -> void:
	if player_node == null or player_node.tertangkap:
		detection_level = 0.0
		return
	# masuk semak di depan matanya tidak menolong
	if current_state == NPCState.CHASE and player_node.is_hidden():
		if not _tahu_semak and _tak_lihat < 0.35 and _datar(player_node.global_position) < 13.0:
			_tahu_semak = true
			_sebab["semak"] = true
	elif not player_node.is_hidden():
		_tahu_semak = false

	if can_see_player():
		_tak_lihat = 0.0
		_terakhir = player_node.global_position
		var dekat := clampf(1.0 - _datar(_terakhir) / _jangkau_pandang(), 0.15, 1.0)
		var jelas := 0.45 + 0.55 * player_node.get_visibility()
		detection_level += delta * jelas * (0.35 + 0.65 * dekat) / detection_fill_time
	elif _tak_lihat > 0.35:
		detection_level -= delta * (0.4 if current_state != NPCState.CHASE else 0.1)
	detection_level = clampf(detection_level, 0.0, 1.0)

	if current_state == NPCState.CHASE:
		return
	if detection_level >= 1.0:
		_mulai_kejar()
	elif detection_level >= BATAS_CURIGA and current_state == NPCState.PATROL:
		_puncak_curiga = detection_level
		_ganti(NPCState.CURIGA)
		if _jeda_curiga <= 0.0:
			_jeda_curiga = 5.0
			Bunyi.di(global_position, "curiga", 3.0, 60.0)
	_puncak_curiga = maxf(_puncak_curiga, detection_level)

func _jangkau_pandang() -> float:
	return sight_range * (0.20 + 0.80 * player_node.get_visibility())

func can_see_player() -> bool:
	if player_node == null or player_node.is_hidden() or player_node.tertangkap:
		return false
	var mata := global_position + Vector3.UP * 1.6
	var badan := player_node.global_position + Vector3.UP * (0.65 if player_node.is_crouching() else 1.2)
	var ke := badan - mata
	var jarak := ke.length()
	if jarak > _jangkau_pandang():
		return false
	var setengah := fov_degrees * 0.5
	if current_state == NPCState.CHASE:
		setengah = 85.0
	if jarak < 2.4:
		setengah = 115.0
	var depan := -global_basis.z
	if rad_to_deg(Vector2(depan.x, depan.z).angle_to(Vector2(ke.x, ke.z))) > setengah or rad_to_deg(Vector2(depan.x, depan.z).angle_to(Vector2(ke.x, ke.z))) < -setengah:
		return false
	var q := PhysicsRayQueryParameters3D.create(mata, badan, 1, [get_rid(), player_node.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

func _mulai_kejar() -> void:
	if current_state in [NPCState.CHASE, NPCState.CAUGHT]:
		return
	_catat_sebab()
	_terakhir = player_node.global_position
	_tahu_semak = false
	_ganti(NPCState.CHASE)
	Bunyi.di(global_position, "teriak", 4.0, 70.0)
	Bunyi.di(global_position, "kentongan", 2.0, 110.0)
	get_tree().call_group("harvester_npc", "dengar_kentongan", global_position, self)
	get_tree().call_group("game_mode_manager", "pemain_terlihat")

## Yang paling mencolok saat pemain ketahuan: dipakai kalimat di layar kalah.
func _catat_sebab() -> void:
	var cara := "diam"
	if player_node.is_flashlight_on():
		cara = "senter"
	elif player_node.is_sprinting():
		cara = "lari"
	elif player_node.is_crouching():
		cara = "jongkok"
	elif player_node.player_controller.is_moving:
		cara = "jalan"
	_sebab = {"cara": cara, "jarak": maxi(roundi(_datar(player_node.global_position)), 1),
		"bunyi": _bunyi_terakhir if _umur_bunyi < 14.0 else ""}

func _tangkap() -> void:
	_ganti(NPCState.CAUGHT)
	velocity = Vector3.ZERO
	var ke := player_node.global_position - global_position
	ke.y = 0.0
	if ke.length() > 0.05:
		look_at(global_position + ke, Vector3.UP)
	# merapat atau mundur sampai mukanya pas di depan mata pemain
	global_position = player_node.global_position - ke.normalized() * 1.25
	reset_physics_interpolation()
	play_animation("Tangkap", 1.15)
	Bunyi.ui("teriak", 0.0)
	player_node.face_threat(global_position + Vector3.UP * 1.85)
	player_node.catch("pondok" if _sebab.has("pondok") else "penjaga", _sebab)

# ===================== MENDENGAR =====================
func _on_noise_emitted(titik: Vector3, keras: float) -> void:
	var jarak := _datar(titik)
	if current_state == NPCState.TIDUR:
		if jarak <= keras * 0.8:
			_bangun += 0.6 if keras < 10.0 else 1.0
		return
	if jarak > keras or current_state in [NPCState.CHASE, NPCState.CAUGHT, NPCState.PINGSAN]:
		return
	_bunyi_terakhir = NoiseManager.last_noise_kind
	_umur_bunyi = 0.0
	# suara di dekat pemain memberi tahu tempatnya kira-kira, tidak persis
	_terakhir = titik + Vector3(randf_range(-1.5, 1.5), 0.0, randf_range(-1.5, 1.5))
	if current_state != NPCState.INVESTIGATE:
		if _jeda_curiga <= 0.0:
			_jeda_curiga = 5.0
			Bunyi.di(global_position, "curiga", 3.0, 60.0)
		_ganti(NPCState.INVESTIGATE)
	_tunggu = 0.0

## Ada yang janggal di sebuah tempat (gensetnya mati): datang memeriksa.
func periksa(titik: Vector3) -> void:
	if current_state in [NPCState.PATROL, NPCState.CURIGA, NPCState.SEARCH]:
		_terakhir = titik + Vector3(randf_range(-2.0, 2.0), 0.0, randf_range(2.0, 4.0))
		_tunggu = 0.0
		Bunyi.di(global_position, "curiga", 3.0, 60.0)
		_ganti(NPCState.INVESTIGATE)

## Penjaga lain memukul kentongan: datang ke tempatnya.
func dengar_kentongan(titik: Vector3, dari: Node) -> void:
	if dari == self or current_state in [NPCState.CHASE, NPCState.CAUGHT, NPCState.PINGSAN]:
		return
	if _datar(titik) > 55.0:
		return
	if current_state == NPCState.TIDUR:
		_bangun = 1.0
		return
	_terakhir = titik
	_ganti(NPCState.INVESTIGATE)

# ===================== TIDUR (orang di pondok) =====================
## Tidur telentang di lantai pondok. Bangun kalau ada suara di dekatnya atau wajahnya disenter.
func tidurkan() -> void:
	_ranjang = global_position
	_ranjang_arah = rotation.y
	current_state = NPCState.TIDUR
	_sebab = {"pondok": true}
	_tampilkan_senter(false)
	if flashlight:
		flashlight.visible = false
	var badan := get_node_or_null("Maling") as Node3D
	if badan:
		badan.rotation_degrees.x = -88.0
		badan.position = Vector3(0.0, 0.22, 0.85)
	play_animation("Diam", 0.25)

func _tidur(delta: float) -> void:
	velocity = Vector3.ZERO
	_dengkur -= delta
	if _dengkur <= 0.0:
		_dengkur = 3.4
		Bunyi.di(global_position, "dengus", -6.0, 26.0, 0.55)
	if player_node and not player_node.tertangkap:
		var jarak := _datar(player_node.global_position)
		if jarak < 6.0 and player_node.is_flashlight_on():
			var ke := (global_position + Vector3.UP * 0.4 - player_node.camera.global_position).normalized()
			if (-player_node.camera.global_basis.z).angle_to(ke) < deg_to_rad(24.0):
				_bangun += delta * 1.1
		detection_level = clampf(_bangun, 0.0, 0.95)
	_bangun = maxf(_bangun - delta * 0.12, 0.0)
	if _bangun >= 1.0:
		bangunkan()

## Lama tidak ada apa-apa: ia masuk lagi lewat pintunya dan berbaring di tempat semula.
func _tidur_lagi() -> void:
	velocity = Vector3.ZERO
	global_position = Vector3(_ranjang.x, global_position.y, _ranjang.z)
	rotation.y = _ranjang_arah
	reset_physics_interpolation()
	detection_level = 0.0
	_bangun = 0.0
	tidurkan()

func bangunkan() -> void:
	if current_state != NPCState.TIDUR:
		return
	var badan := get_node_or_null("Maling") as Node3D
	if badan:
		badan.rotation_degrees.x = 0.0
		badan.position = Vector3(0.0, 0.1, 0.0)
	if has_flashlight:
		_pasang_senter()
	_bangun = 0.0
	_mulai_kejar()
	_sebab["pondok"] = true

# ===================== KENA BATU KETAPEL =====================
func kena_batu() -> void:
	if current_state in [NPCState.CAUGHT, NPCState.PINGSAN]:
		return
	if current_state == NPCState.TIDUR:
		_bangun = 1.0
		return
	is_stunned = true
	detection_level = 0.0
	_terakhir = player_node.global_position if player_node else global_position
	_ganti(NPCState.PINGSAN)
	Bunyi.di(global_position, "teriak", -2.0, 50.0, 0.8)

# ===================== BERGERAK =====================
func _datar(titik: Vector3) -> float:
	return Vector2(titik.x - global_position.x, titik.z - global_position.z).length()

func _hadap(arah: Vector3, laju: float, delta: float) -> void:
	if Vector2(arah.x, arah.z).length() < 0.05:
		return
	rotation.y = rotate_toward(rotation.y, atan2(-arah.x, -arah.z), laju * delta)

## Menoleh ke kiri dan kanan dari arah semula.
func _tengok(delta: float, laju: float) -> void:
	var tuju := _arah_awal + sin(_waktu * laju) * 1.05
	rotation.y = rotate_toward(rotation.y, tuju, 2.6 * delta)

func _menuju(titik: Vector3, laju: float, belok: float, delta: float) -> Vector3:
	if _pondok == null:
		_pondok = get_tree().get_first_node_in_group("madman_home") as Pondok
	if _pondok:
		titik = _pondok.jalan_ke(global_position, titik)
	var ke := titik - global_position
	ke.y = 0.0
	if ke.length() < 0.1:
		return Vector3.ZERO
	var arah := _hindari_batang(ke.normalized())
	if _samping > 0.0:
		_samping -= delta
		arah = (arah.cross(Vector3.UP) * _sisi + arah * 0.25).normalized()
	_hadap(arah, belok, delta)
	_arah_awal = rotation.y
	if sungai != Vector2.ZERO and global_position.z > sungai.x and global_position.z < sungai.y and absf(global_position.x - Kebun.JALAN_X) > RiverBridge.BRIDGE_GAP:
		laju *= 0.6
	# berbelok dulu baru melaju, supaya tidak meluncur menyamping
	var lurus := clampf((-global_basis.z).dot(arah) * 1.25, 0.25, 1.0)
	return arah * laju * lurus

## Menabrak batang sawit atau dinding: geser menyusurinya, jangan berhenti di depannya.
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

func _periksa_macet(tuju: Vector3, delta: float) -> void:
	if tuju.length() < 0.5 or Vector2(velocity.x, velocity.z).length() > tuju.length() * 0.3:
		_macet = maxf(_macet - delta, 0.0)
		return
	_macet += delta
	if _macet < 0.7:
		return
	_macet = 0.0
	_sisi = -_sisi
	_samping = 0.6
	_gagal += 1
	match current_state:
		NPCState.PATROL:
			_rute_ke = (_rute_ke + 1) % maxi(rute.size(), 1)
		NPCState.INVESTIGATE:
			if _gagal >= 3:
				_terakhir = global_position      # tidak bisa sampai ke sana: memeriksa dari sini saja
		NPCState.SEARCH:
			_cari.pop_front()

func _ganti(baru: NPCState) -> void:
	if current_state == baru:
		return
	current_state = baru
	_waktu = 0.0
	_tunggu = 0.0
	_macet = 0.0
	_gagal = 0
	_jaga = 0.0
	_arah_awal = rotation.y
	if baru == NPCState.PATROL:
		_puncak_curiga = 0.0
		_sebab = {}

func _gerakkan_kaki(delta: float) -> void:
	var laju := Vector2(velocity.x, velocity.z).length()
	if current_state == NPCState.PINGSAN:
		play_animation("Diam", 0.0)
		return
	if laju < 0.35:
		play_animation("Diam")
		return
	if laju > patrol_speed + 1.6:
		play_animation("Lari", clampf(laju / 6.2, 0.6, 1.5))
	else:
		play_animation("Jalan", clampf(laju / 1.7, 0.6, 1.7))
	_langkah += laju * delta
	if _langkah > (2.3 if laju > 4.5 else 1.5):
		_langkah = 0.0
		Bunyi.di(global_position, "langkah", 0.0 if laju > 4.5 else -5.0, 30.0, 0.85)

## Gerakan model (Maling.gltf): Jalan, Lari, Diam, Tangkap. laju menyamakan langkah dengan kecepatan.
func play_animation(nama: String, laju: float = 1.0) -> void:
	if animation_player and animation_player.has_animation(nama):
		if animation_player.current_animation != nama:
			animation_player.play(nama, 0.05 if nama == "Tangkap" else 0.22)
		animation_player.speed_scale = laju

# ===================== DIBACA HUD DAN TRUK =====================
func get_detection_level() -> float:
	return detection_level

## "calm", "suspicious", atau "alerted".
func get_alert_state() -> String:
	match current_state:
		NPCState.CHASE, NPCState.CAUGHT:
			return "alerted"
		NPCState.CURIGA, NPCState.INVESTIGATE, NPCState.SEARCH:
			return "suspicious"
	return "calm"

func is_chasing() -> bool:
	return current_state == NPCState.CHASE

func tidur() -> bool:
	return current_state == NPCState.TIDUR

## Sopir takut pada penjaga yang bangun dan berdiri.
func mengancam() -> bool:
	return not current_state in [NPCState.TIDUR, NPCState.PINGSAN, NPCState.CAUGHT]
