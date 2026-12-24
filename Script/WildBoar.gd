extends CharacterBody3D
class_name WildBoar
## Satwa liar. Keduanya memberi tanda sebelum menyerang, dan serangannya bisa dihindari.
##
## Babi hutan mencari makan di satu tempat. Kalau didekati ia mendengus, menghadap, lalu menyeruduk
## lurus: minggir atau berdiri di balik batang. Kena batu ketapel, ia kabur.
## Harimau (level 4) mengikuti bau sawit di keranjang yang berat. Ia mundur kalau disenter, dan
## kehilangan minat kalau muatannya dijatuhkan.

enum Keadaan { CARI, ANCANG, TERJANG, PULIH, KABUR, SERANG }

const HARIMAU: PackedScene = preload("res://3D Asset/Harimau.gltf")
## kena harus lebih jauh dari moncong ditambah badan pemain (babi 1,32 m, harimau 1,62 m), kalau tidak
## badannya sudah tertahan sebelum sempat menyerang.
const SIFAT := {
	false: {"laju": 9.5, "ancang": 1.3, "jauh": 17.0, "belok": 0.25, "kena": 1.55, "pulih": 2.4},
	true: {"laju": 12.0, "ancang": 1.9, "jauh": 14.0, "belok": 0.5, "kena": 1.85, "pulih": 2.8},
}
const BAU_KG := 40                     # muatan seberat ini tercium harimau
const JARAK_BAU := 65.0
const AMAN_TRUK := 15.0                # harimau tidak mendekati lampu truk

var is_tiger: bool = false
var player_node: Player = null
var animation_player: AnimationPlayer = null
var pusat := Vector3.ZERO              # tempatnya mencari makan
var keadaan: Keadaan = Keadaan.CARI

var _waktu := 0.0
var _tuju := Vector3.ZERO
var _diam := 0.0
var _tenang := 3.0                     # sisa waktu tidak mau menyerang
var _arah := Vector3.FORWARD
var _tempuh := 0.0
var _serudukan := 0
var _pulih := 0.0
var _disenter := 0.0
var _macet := 0.0
var _langkah := 0.0

func _ready() -> void:
	add_to_group("wild_boar")
	add_to_group("enemy")
	collision_layer = 8
	collision_mask = 1
	animation_player = find_child("AnimationPlayer", true, false) as AnimationPlayer
	for a: String in ["Idle", "Chase"]:
		if animation_player and animation_player.has_animation(a):
			animation_player.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	player_node = get_tree().get_first_node_in_group("player") as Player

## Dipanggil NPCManager sesudah satwanya diletakkan.
func siapkan(titik: Vector3, harimau: bool) -> void:
	pusat = titik
	_tuju = titik
	if harimau:
		is_tiger = true
		_jadi_harimau()
	play_animation("Idle")

## Ganti rupa babi dengan harimau dan sesuaikan badan tabraknya.
func _jadi_harimau() -> void:
	var lama := get_node_or_null("Babi Hutan") as Node3D
	if lama == null:
		return
	var baru := HARIMAU.instantiate() as Node3D
	baru.name = "Harimau"
	baru.transform = lama.transform
	add_child(baru)
	remove_child(lama)
	lama.queue_free()
	animation_player = baru.find_child("AnimationPlayer", true, false) as AnimationPlayer
	for a: String in ["Idle", "Chase"]:
		if animation_player.has_animation(a):
			animation_player.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	var badan := CapsuleShape3D.new()
	badan.radius = 0.55
	badan.height = 2.6
	var cs := $CollisionShape3D as CollisionShape3D
	cs.shape = badan
	cs.position = Vector3(0.0, 0.62, 0.0)

# ===================== TIAP LANGKAH FISIKA =====================
func _physics_process(delta: float) -> void:
	if keadaan == Keadaan.SERANG or player_node == null:
		return
	_waktu += delta
	_tenang -= delta
	velocity.y = velocity.y - 20.0 * delta if not is_on_floor() else -0.5
	var mau := Vector3.ZERO
	var tenaga := 14.0
	match keadaan:
		Keadaan.CARI:
			mau = _intai(delta) if is_tiger else _cari_makan(delta)
		Keadaan.ANCANG:
			_ancang(delta)
		Keadaan.TERJANG:
			mau = _terjang(delta)
			tenaga = 60.0
		Keadaan.PULIH:
			if _waktu > _pulih:
				_selesai_pulih()
		Keadaan.KABUR:
			mau = _kabur(delta)
			tenaga = 30.0
	if keadaan == Keadaan.SERANG:
		return
	var datar := Vector3(velocity.x, 0.0, velocity.z).move_toward(mau, tenaga * delta)
	velocity.x = datar.x
	velocity.z = datar.z
	move_and_slide()
	_gerak_badan(delta)

func _sifat() -> Dictionary:
	return SIFAT[is_tiger]

func _jarak_pemain() -> float:
	return _datar(player_node.global_position)

func _datar(t: Vector3) -> float:
	return Vector2(t.x - global_position.x, t.z - global_position.z).length()

func _ganti(baru: Keadaan) -> void:
	keadaan = baru
	_waktu = 0.0

# ===================== BABI: MENCARI MAKAN =====================
func _cari_makan(delta: float) -> Vector3:
	if _tenang <= 0.0 and not player_node.is_hidden() and not player_node.tertangkap and _jarak_pemain() < _jarak_terganggu():
		_mulai_ancang()
		return Vector3.ZERO
	return _berkeliling(delta, 7.0, 1.3)

func _jarak_terganggu() -> float:
	if player_node.is_crouching():
		return 5.0
	return 11.0 if player_node.is_sprinting() else 8.0

func _berkeliling(delta: float, jari: float, laju: float) -> Vector3:
	if _diam > 0.0:
		_diam -= delta
		return Vector3.ZERO
	if _datar(_tuju) < 0.9 or _macet > 1.0:
		_macet = 0.0
		_tuju = pusat + Vector3(randf_range(2.0, jari), 0.0, 0.0).rotated(Vector3.UP, randf() * TAU)
		_diam = randf_range(1.0, 3.2)
		return Vector3.ZERO
	return _menuju(_tuju, laju, 2.2, delta)

# ===================== HARIMAU: MENGIKUTI BAU =====================
func _intai(delta: float) -> Vector3:
	_disenter = _disenter + delta if _kena_senter() else maxf(_disenter - delta * 0.5, 0.0)
	if _disenter > 0.35:
		_mundur()
		return Vector3.ZERO
	var jarak := _jarak_pemain()
	if _tenang <= 0.0 and mencium() and jarak < JARAK_BAU:
		if jarak < 9.0:
			_mulai_ancang()
			return Vector3.ZERO
		return _menuju(player_node.global_position, 3.2, 3.0, delta)
	# tidak ada bau di badan pemain: tandan yang tergeletak lebih menarik
	var makanan := _tandan_terdekat(22.0)
	if makanan != Vector3.INF:
		return _menuju(makanan, 3.0, 3.0, delta) if _datar(makanan) > 1.6 else Vector3.ZERO
	return _berkeliling(delta, 24.0, 2.0)

func mencium() -> bool:
	if player_node.tertangkap or player_node.is_hidden() or player_node.get_carried_ripe_kg() < BAU_KG:
		return false
	var truk := get_tree().get_first_node_in_group("delivery_zone") as Node3D
	return truk == null or truk.global_position.distance_to(player_node.global_position) > AMAN_TRUK

func _tandan_terdekat(jauh: float) -> Vector3:
	var hasil := Vector3.INF
	for b in get_tree().get_nodes_in_group("buah_jatuh"):
		var d := _datar((b as Node3D).global_position)
		if d < jauh:
			jauh = d
			hasil = (b as Node3D).global_position
	return hasil

func _kena_senter() -> bool:
	if not player_node.is_flashlight_on():
		return false
	var ke := global_position + Vector3.UP * 0.7 - player_node.camera.global_position
	return ke.length() < 19.0 and (-player_node.camera.global_basis.z).angle_to(ke) < deg_to_rad(18.0)

func _mundur() -> void:
	_disenter = 0.0
	_tenang = 11.0
	Bunyi.di(global_position, "auman", 0.0, 60.0, 1.25)
	get_tree().call_group("ui_manager", "peringatan_selesai", "tiger_warn")
	_ganti(Keadaan.KABUR)

# ===================== MENYERANG =====================
func _mulai_ancang() -> void:
	_ganti(Keadaan.ANCANG)
	if is_tiger:
		Bunyi.di(global_position, "auman", 5.0, 80.0)
	else:
		Bunyi.di(global_position, "dengus", 6.0, 50.0)
	get_tree().call_group("ui_manager", "peringatkan", "tiger_warn" if is_tiger else "boar_warn", float(_sifat()["ancang"]) + 1.0)

func _ancang(delta: float) -> void:
	_hadap(player_node.global_position - global_position, 9.0, delta)
	if is_tiger:
		_disenter = _disenter + delta if _kena_senter() else 0.0
		if _disenter > 0.3:
			_mundur()
			return
	if player_node.is_hidden() or (is_tiger and not mencium()):
		get_tree().call_group("ui_manager", "peringatan_selesai", "tiger_warn" if is_tiger else "boar_warn")
		_tenang = 5.0
		_ganti(Keadaan.CARI)
	elif _waktu > float(_sifat()["ancang"]):
		_arah = player_node.global_position - global_position
		_arah.y = 0.0
		_arah = _arah.normalized()
		_tempuh = 0.0
		_ganti(Keadaan.TERJANG)
		if not is_tiger:
			Bunyi.di(global_position, "babi", 6.0, 60.0)

func _terjang(delta: float) -> Vector3:
	var s := _sifat()
	var ke := player_node.global_position - global_position
	ke.y = 0.0
	# senter yang terlambat sedikit masih menghentikan harimaunya selama ia belum sampai
	if is_tiger:
		_disenter = _disenter + delta if _kena_senter() else 0.0
		if _disenter > 0.12:
			_mundur()
			return Vector3.ZERO
	if ke.length() < float(s["kena"]) and not player_node.is_hidden() and not player_node.tertangkap:
		_serang()
		return Vector3.ZERO
	# sedikit membelok ke arah pemain selama ia masih di depan
	if ke.normalized().dot(_arah) > 0.2:
		var sudut := clampf(_arah.signed_angle_to(ke.normalized(), Vector3.UP), -float(s["belok"]) * delta, float(s["belok"]) * delta)
		_arah = _arah.rotated(Vector3.UP, sudut)
	_hadap(_arah, 14.0, delta)
	_tempuh += Vector2(velocity.x, velocity.z).length() * delta
	if is_on_wall() and get_wall_normal().dot(_arah) < -0.5 and _tempuh > 1.0:
		Bunyi.di(global_position, "jatuh", 4.0, 50.0, 0.7)
		_akhiri_terjangan(float(s["pulih"]) + 1.0)      # menabrak batang: pusing lebih lama
	elif _tempuh > float(s["jauh"]) or _waktu > 2.6:
		_akhiri_terjangan(float(s["pulih"]))
	return _arah * float(s["laju"])

func _akhiri_terjangan(lama: float) -> void:
	_pulih = lama
	_serudukan += 1
	get_tree().call_group("ui_manager", "peringatan_selesai", "tiger_warn" if is_tiger else "boar_warn")
	get_tree().call_group("game_mode_manager", "catat_kejadian", "lolos_harimau" if is_tiger else "lolos_babi")
	_ganti(Keadaan.PULIH)

func _selesai_pulih() -> void:
	if not is_tiger and _serudukan < 3 and _jarak_pemain() < 10.0 and not player_node.is_hidden():
		_mulai_ancang()
		return
	_serudukan = 0
	_tenang = 6.0
	_ganti(Keadaan.CARI)

func _kabur(delta: float) -> Vector3:
	var menjauh := global_position - player_node.global_position
	menjauh.y = 0.0
	if _waktu > (3.4 if is_tiger else 4.5):
		pusat = global_position if not is_tiger else pusat
		_tuju = pusat
		_tenang = maxf(_tenang, 8.0)
		_ganti(Keadaan.CARI)
	return _menuju(global_position + menjauh.normalized() * 6.0, 8.0, 8.0, delta)

## Kena batu ketapel.
func kena_batu() -> void:
	if keadaan == Keadaan.SERANG:
		return
	if is_tiger:
		_mundur()
		return
	Bunyi.di(global_position, "babi", 6.0, 60.0, 1.15)
	get_tree().call_group("ui_manager", "peringatan_selesai", "boar_warn")
	_serudukan = 0
	_ganti(Keadaan.KABUR)

func _serang() -> void:
	keadaan = Keadaan.SERANG
	velocity = Vector3.ZERO
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF     # mulai sini digerakkan per frame
	if animation_player and animation_player.has_animation("Attack"):
		animation_player.play("Attack", 0.05)
		animation_player.seek(0.3, true)
		animation_player.speed_scale = 0.35          # gambar cetaknya menahan pose terkaman
	Bunyi.ui("auman" if is_tiger else "babi", 2.0)
	_tatap = 1.2
	_tatap_kepala()
	# bulu babi gelap: perlu cahaya lebih kuat supaya mukanya tersayat
	get_tree().call_group("horror_overlay", "atur_sorot", 1.0 if is_tiger else 5.0)
	player_node.catch("harimau" if is_tiger else "babi", {})

# ===================== WAJAH DI DEPAN MATA =====================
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
	if player_node == null:
		return
	if _rangka == null:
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
	global_position += ke.normalized() * (ke.length() - float(ukur["jarak"])) * rapat
	player_node.face_threat(sasaran, ukur["kamera"])

# ===================== BERGERAK =====================
func _hadap(arah: Vector3, laju: float, delta: float) -> void:
	if Vector2(arah.x, arah.z).length() > 0.05:
		rotation.y = rotate_toward(rotation.y, atan2(-arah.x, -arah.z), laju * delta)

func _menuju(titik: Vector3, laju: float, belok: float, delta: float) -> Vector3:
	var arah := titik - global_position
	arah.y = 0.0
	if arah.length() < 0.1:
		return Vector3.ZERO
	arah = _hindari_batang(arah.normalized())
	_hadap(arah, belok, delta)
	_macet = _macet + delta if Vector2(velocity.x, velocity.z).length() < laju * 0.25 else 0.0
	return arah * laju * clampf((-global_basis.z).dot(arah), 0.2, 1.0)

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

func _gerak_badan(delta: float) -> void:
	var laju := Vector2(velocity.x, velocity.z).length()
	if keadaan == Keadaan.PULIH and _waktu < 0.7:
		play_animation("Hurt")
	elif laju > 0.3:
		play_animation("Chase", clampf(laju / 7.0, 0.35, 1.6))
	else:
		play_animation("Idle", 2.4 if keadaan == Keadaan.ANCANG else 1.0)
	_langkah += laju * delta
	if _langkah > 2.0:
		_langkah = 0.0
		if laju > 5.0:
			Bunyi.di(global_position, "langkah", 2.0, 40.0, 0.7)

func play_animation(nama: String, laju: float = 1.0) -> void:
	if animation_player and animation_player.has_animation(nama):
		if animation_player.current_animation != nama:
			animation_player.play(nama, 0.15)
		animation_player.speed_scale = laju

# ===================== DIBACA HUD =====================
func get_detection_level() -> float:
	match keadaan:
		Keadaan.ANCANG:
			return clampf(_waktu / float(_sifat()["ancang"]), 0.1, 1.0)
		Keadaan.TERJANG, Keadaan.SERANG:
			return 1.0
	if is_tiger and _tenang <= 0.0 and player_node and mencium() and _jarak_pemain() < 30.0:
		return clampf(1.0 - (_jarak_pemain() - 9.0) / 21.0, 0.1, 0.9) * 0.6
	return 0.0

func get_alert_state() -> String:
	if keadaan in [Keadaan.TERJANG, Keadaan.SERANG]:
		return "alerted"
	return "suspicious" if get_detection_level() > 0.0 else "calm"

func is_chasing() -> bool:
	return keadaan == Keadaan.TERJANG
