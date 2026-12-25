extends Node3D
class_name PlayerController
## Gerak, pandangan, dan alat di tangan pemain.
##
## Badan dihitung di _physics_process (120 kali per detik). Kamera disusun di _process dari letak
## badan yang sudah dihaluskan mesin, jadi mulus di layar 60 maupun 240 Hz. Putaran mouse langsung
## dipakai pada frame yang sama, tanpa penghalusan. Alat hanya mengikuti kamera dan tidak pernah
## mengubah arah pandang.

@export var player_body: CharacterBody3D
@export var camera_node: Camera3D
@export var egrek_node: Node3D
@export var tojok_node: Node3D
@export var ketapel_node: Node3D

enum Tool { EGREK, TOJOK, KETAPEL }
enum MoveState { WALK, SPRINT, CROUCH }

# ---------------------------------------------------------------- gerak
const LAJU_JALAN := 4.6
const LAJU_LARI := 7.6
const LAJU_JONGKOK := 2.4
const PERCEPATAN := 46.0              # m/s2: laju jalan penuh dalam 0,1 detik
const PERLAMBATAN := 54.0
const PERCEPATAN_UDARA := 15.0
const GRAVITASI := 22.0
const LOMPAT := 6.5                   # kira-kira 0,95 m, cukup melewati batang tumbang
const KOYOTE := 0.12                  # masih boleh lompat sesaat setelah kaki lepas dari tanah
const TUNGGU_LOMPAT := 0.14           # lompat yang ditekan sedikit terlalu cepat tetap jadi
const UNDAK := 0.38                   # setinggi ini dinaiki tanpa melompat

const JARI_BADAN := 0.32
const TINGGI_BERDIRI := 1.72
const TINGGI_JONGKOK := 1.05
const MATA_BERDIRI := 1.58
const MATA_JONGKOK := 0.92

# ---------------------------------------------------------------- pandangan
const DONGAK := deg_to_rad(84.0)
const TUNDUK := deg_to_rad(-80.0)
const LAJU_STIK := deg_to_rad(210.0)

# ---------------------------------------------------------------- tenaga dan senter
const STAMINA_MAX: float = 100.0
const STAMINA_DRAIN: float = 17.0      # per detik saat lari, hampir enam detik penuh
const STAMINA_REGEN: float = 24.0
const STAMINA_JEDA: float = 0.45       # mulai pulih setelah berhenti berlari selama ini
const STAMINA_RECOVER_THRESHOLD: float = 25.0
const BATTERY_MAX: float = 100.0
const BATTERY_DRAIN: float = 2.6
const BATTERY_REGEN: float = 0.9

const SHOOT_COOLDOWN: float = 0.75
const KETAPEL_RANGE: float = 45.0
const STONE_THROW_COOLDOWN: float = 0.5
const STONE_THROW_FORCE: float = 17.0

var current_tool: Tool = Tool.EGREK
var move_state: MoveState = MoveState.WALK
var is_moving: bool = false
var input_locked: bool = false        # dikunci saat pengarahan, tertangkap, dan naik truk

var yaw: float = 0.0
var pitch: float = 0.0

var stamina: float = STAMINA_MAX
var stamina_exhausted: bool = false
var battery: float = BATTERY_MAX
var flashlight: SpotLight3D = null
var flashlight_on: bool = false
var in_bush: bool = false

var stone_scene: PackedScene = preload("res://Scene/Stone.tscn")
var batu: int = 3                     # peluru untuk lemparan (Q) dan ketapel
var shoot_timer: float = 0.0
var stone_timer: float = 0.0

## Diisi InteractionSystem: titik tangkai yang sedang dibidik (INF bila tidak ada) dan seberapa jauh
## pekerjaannya (0..1). Egrek menjangkau titik ini.
var titik_kerja := Vector3.INF
var sedang_memotong: bool = false

## Semak tempat pemain bersembunyi dengan satu tombol, atau null.
var semak: Node3D = null

var _jongkok_tetap := false
var _lari_tetap := false
var _jongkok := 0.0                   # 0 berdiri .. 1 jongkok
var _lantai_terakhir := 0.0
var _tunda_lompat := 0.0
var _tadi_di_lantai := true
var _laju_jatuh := 0.0
var _jeda_tenaga := 0.0
var _bentuk: CapsuleShape3D
var _tabrak: CollisionShape3D

var _normal_batang := Vector3.ZERO    # batang yang sedang disentuh
var _ingat_batang := 0.0
var _sisi_batang := 1.0

var _jarak_langkah := 0.0
var _abaikan_mouse := 0               # frame setelah mouse ditangkap lagi
var _mode_mouse_lalu := Input.MOUSE_MODE_VISIBLE

# kamera
# sisa ketinggian undakan yang sedang disusul kamera, pada dua langkah fisika terakhir
var _undak := 0.0
var _undak_lalu := 0.0
var _fase := 0.0
var _kuat_goyang := 0.0
var _miring := 0.0
var _hentak := Vector2.ZERO           # hentakan kecil saat memotong, menembak, mendarat
var _fov_lari := 0.0
var _mata_tambahan := 0.0             # air sungai menurunkan pandangan

# alat
var _naik := 0.0                      # egrek: 0 istirahat .. 1 diangkat
var _jangkau := 0.0                   # egrek: 0 di tangan .. 1 bilahnya di tangkai
var _titik_terakhir := Vector3.INF
var _ayun := Vector2.ZERO
var _ganti := 1.0                     # 0 alat baru masih di bawah layar .. 1 siap
var _tusuk := 0.0
var _sentak := 0.0
var _gerak_kerja := 0.0
var _anim_ketapel: AnimationPlayer = null

# dipaksa menatap si penangkap
var _tatap_ke := Vector3.INF
var _tinggi_jatuh: float = -1.0
const GESER_TATAP := deg_to_rad(17.0)  # wajahnya di kanan layar, karena layar kalah menempati sisi kiri
const FOV_TATAP := 62.0

const EGREK_UP_POSITION := Vector3(0.45, -0.25, -1.4)
const EGREK_UP_ROTATION := Vector3(-45.5, -70, 80)
const EGREK_DOWN_POSITION := Vector3(0.2, -0.4, 1.1)
const EGREK_DOWN_ROTATION := Vector3(-45.5, -90.0, 80)
const TOJOK_POSISI := Vector3(0.215, -0.15, -0.735)
const TOJOK_PUTAR := Vector3(51.5, 90.0, 82.0)
const KETAPEL_POSISI := Vector3(0.35, -0.4, -0.65)

# ===================== PERSIAPAN =====================
func _ready() -> void:
	if player_body == null:
		player_body = get_parent() as CharacterBody3D
	if camera_node == null:
		camera_node = get_node_or_null("Camera3D") as Camera3D
	_siapkan_badan()
	_siapkan_kamera()
	_siapkan_senter()
	for n: Node3D in [egrek_node, tojok_node, ketapel_node]:
		if n:
			n.visible = n == _alat(current_tool)
	batu = kapasitas_batu()
	Settings.berubah.connect(_ikuti_pengaturan)
	_ikuti_pengaturan()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _siapkan_badan() -> void:
	if player_body == null:
		return
	_tabrak = player_body.get_node_or_null("CollisionShape3D") as CollisionShape3D
	_bentuk = CapsuleShape3D.new()
	_bentuk.radius = JARI_BADAN
	_bentuk.height = TINGGI_BERDIRI
	if _tabrak:
		_tabrak.shape = _bentuk
		_tabrak.position = Vector3(0, TINGGI_BERDIRI * 0.5, 0)
	player_body.collision_mask = 1
	player_body.floor_snap_length = 0.3
	player_body.floor_max_angle = deg_to_rad(50.0)
	player_body.wall_min_slide_angle = 0.0        # jangan berhenti mati di depan batang
	player_body.safe_margin = 0.01
	yaw = player_body.rotation.y

func _siapkan_kamera() -> void:
	if camera_node == null:
		return
	camera_node.top_level = true
	camera_node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	camera_node.near = 0.06
	_susun_kamera(0.0)

func _siapkan_senter() -> void:
	if camera_node == null:
		return
	flashlight = SpotLight3D.new()
	flashlight.name = "Flashlight"
	flashlight.light_energy = 6.0
	flashlight.light_color = Color(1.0, 0.95, 0.82)
	flashlight.spot_range = 24.0
	flashlight.spot_angle = 30.0
	flashlight.spot_attenuation = 1.2
	flashlight.shadow_enabled = true
	flashlight.visible = false
	camera_node.add_child(flashlight)
	flashlight.position = Vector3(0.0, -0.1, 0.0)

func _ikuti_pengaturan() -> void:
	if not Settings.crouch_toggle:
		_jongkok_tetap = false
	if not Settings.sprint_toggle:
		_lari_tetap = false

func _boleh_masukan() -> bool:
	return not input_locked and not get_tree().paused

# ===================== MASUKAN =====================
func _unhandled_input(event: InputEvent) -> void:
	if not _boleh_masukan():
		return
	if event is InputEventMouseMotion:
		_putar_mouse(event as InputEventMouseMotion)
	elif event.is_action_pressed("jump"):
		_tunda_lompat = TUNGGU_LOMPAT
	elif event.is_action_pressed("crouch") and Settings.crouch_toggle:
		_jongkok_tetap = not _jongkok_tetap
	elif event.is_action_pressed("sprint") and Settings.sprint_toggle:
		_lari_tetap = not _lari_tetap
	elif event.is_action_pressed("tool_1"):
		switch_tool(Tool.EGREK)
	elif event.is_action_pressed("tool_2"):
		switch_tool(Tool.TOJOK)
	elif event.is_action_pressed("tool_3"):
		switch_tool(Tool.KETAPEL)
	elif event.is_action_pressed("tool_next"):
		switch_tool(((current_tool + 1) % 3) as Tool)
	elif event.is_action_pressed("tool_prev"):
		switch_tool(((current_tool + 2) % 3) as Tool)
	elif event.is_action_pressed("flashlight"):
		toggle_flashlight()
	elif event.is_action_pressed("throw_stone"):
		throw_stone()
	elif event.is_action_pressed("drop_load"):
		(player_body as Player).jatuhkan_muatan()
	elif event.is_action_pressed("shoot") and is_ketapel_active():
		shoot_ketapel()

func _putar_mouse(event: InputEventMouseMotion) -> void:
	# Gerak pertama setelah mouse ditangkap lagi bisa berisi loncatan kursor ke tengah layar.
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and DisplayServer.get_name() != "headless":
		return
	if Engine.get_process_frames() <= _abaikan_mouse:
		return
	# screen_relative tidak ikut diperbesar bersama gambar, jadi kepekaannya sama di jendela berapa pun
	var geser := event.screen_relative.limit_length(900.0) * deg_to_rad(Settings.mouse_sensitivity)
	_putar(geser)

func _putar(geser: Vector2) -> void:
	yaw = wrapf(yaw - geser.x, -PI, PI)
	pitch = clampf(pitch + (geser.y if Settings.invert_y else -geser.y), TUNDUK, DONGAK)
	_ayun = (_ayun + geser * 0.35).limit_length(0.09)

func _baca_stik(delta: float) -> void:
	var v := Input.get_vector("look_left", "look_right", "look_up", "look_down", 0.16)
	if v == Vector2.ZERO:
		return
	# kurva: dorongan kecil untuk membidik, dorongan penuh untuk berbalik
	v *= pow(v.length(), 0.9)
	_putar(Vector2(v.x, v.y * 0.72) * LAJU_STIK * delta)

# ===================== BADAN =====================
func _physics_process(delta: float) -> void:
	if player_body == null:
		return
	_undak_lalu = _undak
	_undak = lerpf(_undak, 0.0, 1.0 - exp(-delta * 13.0))
	if semak != null:
		_ikut_semak(delta)
		return

	var masukan := Vector2.ZERO
	if not input_locked:
		masukan = Input.get_vector("move_left", "move_right", "move_forward", "move_back", 0.18)
	is_moving = masukan.length() > 0.05
	var di_lantai := player_body.is_on_floor()

	_atur_jongkok(delta)
	_atur_gerak(masukan, delta)

	var mau := Basis(Vector3.UP, yaw) * Vector3(masukan.x, 0.0, masukan.y)
	var laju := _laju_tujuan()
	mau = _lewati_batang(mau, delta)

	var datar := Vector3(player_body.velocity.x, 0.0, player_body.velocity.z)
	var tenaga := PERCEPATAN if mau != Vector3.ZERO else PERLAMBATAN
	if not di_lantai:
		tenaga = PERCEPATAN_UDARA
	datar = datar.move_toward(mau * laju, tenaga * delta)

	var tegak := player_body.velocity.y
	if di_lantai:
		_lantai_terakhir = 0.0
		tegak = minf(tegak, 0.0)
	else:
		_lantai_terakhir += delta
		tegak -= GRAVITASI * delta
	_tunda_lompat -= delta
	if _tunda_lompat > 0.0 and _lantai_terakhir < KOYOTE and not input_locked and _jongkok < 0.6:
		tegak = LOMPAT
		_tunda_lompat = 0.0
		_lantai_terakhir = KOYOTE
		Bunyi.ui("langkah", -9.0, 1.2)

	player_body.velocity = Vector3(datar.x, tegak, datar.z)
	player_body.rotation.y = yaw
	_laju_jatuh = -tegak
	player_body.move_and_slide()
	_periksa_tabrakan(mau)
	if di_lantai and mau != Vector3.ZERO and player_body.is_on_wall():
		_naik_undakan(mau, laju, delta)
	_periksa_mendarat()
	_langkah(delta)
	_atur_baterai(delta)
	shoot_timer = maxf(shoot_timer - delta, 0.0)
	stone_timer = maxf(stone_timer - delta, 0.0)

## Kecepatan yang dituju menurut cara bergerak, beban di keranjang, dan air.
func _laju_tujuan() -> float:
	var laju := LAJU_JALAN
	match move_state:
		MoveState.SPRINT:
			laju = LAJU_LARI
		MoveState.CROUCH:
			laju = LAJU_JONGKOK
	return laju * _faktor_badan()

func _faktor_badan() -> float:
	return player_body.faktor_laju() if player_body.has_method("faktor_laju") else 1.0

func _atur_gerak(masukan: Vector2, delta: float) -> void:
	if not is_moving:
		_lari_tetap = false
	var mau_lari := _lari_tetap if Settings.sprint_toggle else Input.is_action_pressed("sprint")
	var bisa := mau_lari and not input_locked and is_moving and masukan.y < 0.25 and _jongkok < 0.5 and not stamina_exhausted and stamina > 0.0
	if _jongkok >= 0.5:
		move_state = MoveState.CROUCH
	elif bisa:
		move_state = MoveState.SPRINT
	else:
		move_state = MoveState.WALK

	if move_state == MoveState.SPRINT:
		_jeda_tenaga = STAMINA_JEDA
		stamina -= STAMINA_DRAIN * delta * (1.0 + _beban() * 0.5)
		if stamina <= 0.0:
			stamina = 0.0
			stamina_exhausted = true
			_lari_tetap = false
	else:
		_jeda_tenaga -= delta
		if _jeda_tenaga <= 0.0:
			stamina = minf(stamina + STAMINA_REGEN * delta, STAMINA_MAX)
			if stamina_exhausted and stamina >= STAMINA_RECOVER_THRESHOLD:
				stamina_exhausted = false

func _beban() -> float:
	return player_body.beban() if player_body.has_method("beban") else 0.0

func _atur_jongkok(delta: float) -> void:
	var mau := _jongkok_tetap if Settings.crouch_toggle else Input.is_action_pressed("crouch")
	if input_locked:
		mau = _jongkok > 0.5
	var tuju := 1.0 if mau or (_jongkok > 0.5 and not _bisa_berdiri()) else 0.0
	_jongkok = move_toward(_jongkok, tuju, delta * 6.5)
	var tinggi := TINGGI_JONGKOK if _jongkok > 0.5 else TINGGI_BERDIRI
	if _bentuk and not is_equal_approx(_bentuk.height, tinggi):
		_bentuk.height = tinggi
		_tabrak.position.y = tinggi * 0.5

func _bisa_berdiri() -> bool:
	return not player_body.test_move(player_body.global_transform, Vector3.UP * (TINGGI_BERDIRI - TINGGI_JONGKOK))

## Berjalan lurus ke batang sawit tidak menghentikan pemain: ia menyisir ke sisi yang lebih dekat.
func _lewati_batang(mau: Vector3, delta: float) -> Vector3:
	_ingat_batang -= delta
	if _ingat_batang <= 0.0 or mau == Vector3.ZERO:
		return mau
	var tekan := mau.normalized().dot(-_normal_batang)
	if tekan < 0.25:
		return mau
	var sisi := Vector3(-_normal_batang.z, 0.0, _normal_batang.x)
	var condong := sisi.dot(mau.normalized())
	if absf(condong) > 0.06:
		_sisi_batang = signf(condong)
	return (sisi * _sisi_batang + mau.normalized() * 0.12).normalized() * mau.length() * 0.94

func _periksa_tabrakan(mau: Vector3) -> void:
	for i in player_body.get_slide_collision_count():
		var k := player_body.get_slide_collision(i)
		var benda := k.get_collider() as Node
		if benda == null or not benda.is_in_group("batang"):
			continue
		var n := k.get_normal()
		n.y = 0.0
		if n.length() < 0.5:
			continue
		if _ingat_batang <= 0.0 and mau != Vector3.ZERO:
			# sentuhan pertama yang nyaris tepat di tengah: pilih sisi menurut arah pandang
			var sisi := Vector3(-n.z, 0.0, n.x)
			_sisi_batang = 1.0 if sisi.dot(mau) >= 0.0 else -1.0
		_normal_batang = n.normalized()
		_ingat_batang = 0.14

## Undakan rendah (lantai pondok, papan jembatan) dinaiki tanpa berhenti; kameranya menyusul halus.
func _naik_undakan(mau: Vector3, laju: float, delta: float) -> void:
	# cukup jauh supaya dasar kapsulnya bertumpu di atas undakan, bukan tergelincir di tepinya
	var maju := mau.normalized() * maxf(laju * delta, 0.12)
	var t := player_body.global_transform
	if not player_body.test_move(t, maju):
		return
	if player_body.test_move(t, Vector3.UP * UNDAK):
		return
	var atas := t.translated(Vector3.UP * UNDAK)
	if player_body.test_move(atas, maju):
		return
	var turun := KinematicCollision3D.new()
	if not player_body.test_move(atas.translated(maju), Vector3.DOWN * UNDAK, turun):
		return
	if turun.get_normal().y < 0.64:
		return
	var baru := atas.origin + maju + turun.get_travel()
	var naik := baru.y - t.origin.y
	if naik < 0.02:
		return
	player_body.global_position = baru
	player_body.velocity = mau * laju
	_undak -= naik

func _periksa_mendarat() -> void:
	var di_lantai := player_body.is_on_floor()
	if di_lantai and not _tadi_di_lantai and _laju_jatuh > 3.0:
		var kuat := clampf(_laju_jatuh / 9.0, 0.0, 1.0)
		_hentak.y -= 0.05 * kuat
		Bunyi.ui("langkah", -6.0 + 5.0 * kuat, 0.8)
		NoiseManager.emit_noise(player_body.global_position, NoiseManager.LOUDNESS_WALK_STEP * 1.4 * _redam_langkah(), "langkah")
	_tadi_di_lantai = di_lantai

# ===================== LANGKAH =====================
func _langkah(_delta: float) -> void:
	var v := Vector2(player_body.velocity.x, player_body.velocity.z).length()
	if v < 0.4 or not player_body.is_on_floor():
		_kuat_goyang = move_toward(_kuat_goyang, 0.0, _delta * 5.0)
		return
	var panjang := 1.85
	match move_state:
		MoveState.SPRINT:
			panjang = 2.5
		MoveState.CROUCH:
			panjang = 1.35
	_kuat_goyang = move_toward(_kuat_goyang, clampf(v / LAJU_JALAN, 0.25, 1.5), _delta * 5.0)
	_jarak_langkah += v * _delta
	_fase = fposmod(_fase + v * _delta / panjang * PI, TAU)
	if _jarak_langkah < panjang:
		return
	_jarak_langkah = 0.0
	var di_air := bool(player_body.get("is_in_water"))
	var keras := NoiseManager.LOUDNESS_WALK_STEP
	var db := -13.0
	match move_state:
		MoveState.SPRINT:
			keras = NoiseManager.LOUDNESS_RUN_STEP
			db = -6.0
		MoveState.CROUCH:
			keras = NoiseManager.LOUDNESS_CROUCH_STEP
			db = -24.0
	keras *= _redam_langkah()
	if di_air:
		keras = maxf(keras, NoiseManager.LOUDNESS_WADE * (0.5 if move_state == MoveState.CROUCH else 1.0))
	NoiseManager.emit_noise(player_body.global_position, keras, "air" if di_air else ("lari" if move_state == MoveState.SPRINT else "langkah"))
	if _redam_langkah() < 1.0:
		db -= 5.0
	Bunyi.ui("langkah_air" if di_air else _bunyi_langkah(), db + (4.0 if di_air else 0.0), randf_range(0.92, 1.08))

## Bunyi langkah di atas lantai yang sekarang; di kebun selalu tanah.
func _bunyi_langkah() -> String:
	return "langkah"

func _redam_langkah() -> float:
	return 0.55 if GameState.punya_alat("sepatu") else 1.0

# ===================== KAMERA =====================
func _process(delta: float) -> void:
	if camera_node == null or player_body == null:
		return
	if Input.mouse_mode != _mode_mouse_lalu:
		_mode_mouse_lalu = Input.mouse_mode
		if _mode_mouse_lalu == Input.MOUSE_MODE_CAPTURED:
			_abaikan_mouse = Engine.get_process_frames() + 1
	if _boleh_masukan():
		_baca_stik(delta)
	if input_locked and _tatap_ke != Vector3.INF:
		_arahkan_ke(_tatap_ke, 1.0 if _tinggi_jatuh < 0.0 else 1.0 - exp(-delta * 22.0))
	_susun_kamera(delta)
	_gerak_alat(delta)

func _tinggi_mata() -> float:
	if input_locked and _tinggi_jatuh >= 0.0:
		return _tinggi_jatuh
	return lerpf(MATA_BERDIRI, MATA_JONGKOK, smoothstep(0.0, 1.0, _jongkok))

var _mata := MATA_BERDIRI
func _susun_kamera(delta: float) -> void:
	var badan := player_body.get_global_transform_interpolated().origin if player_body.is_inside_tree() else player_body.position
	# ikut dihaluskan di antara dua langkah fisika, sama seperti letak badannya
	var undak := lerpf(_undak_lalu, _undak, Engine.get_physics_interpolation_fraction())
	_mata = lerpf(_mata, _tinggi_mata(), 1.0 - exp(-delta * (16.0 if input_locked else 30.0))) if delta > 0.0 else _tinggi_mata()
	var air := -0.32 if bool(player_body.get("is_in_water")) and player_body.is_on_floor() else 0.0
	_mata_tambahan = lerpf(_mata_tambahan, air, 1.0 - exp(-delta * 7.0))
	_hentak = _hentak.lerp(Vector2.ZERO, 1.0 - exp(-delta * 11.0))

	var goyang := Vector3.ZERO
	var sisi := 0.0
	if Settings.camera_bob:
		var g := _kuat_goyang * (0.5 if move_state == MoveState.CROUCH else 1.0)
		goyang = Vector3(cos(_fase) * 0.018, -absf(sin(_fase)) * 0.034 + 0.017, 0.0) * g
		var samping := Basis(Vector3.UP, yaw).x.dot(player_body.velocity) if not input_locked else 0.0
		sisi = clampf(-samping / LAJU_JALAN, -1.0, 1.0) * deg_to_rad(0.7)
	_miring = lerpf(_miring, sisi, 1.0 - exp(-delta * 9.0))

	var dasar := Basis.from_euler(Vector3(clampf(pitch + _hentak.y * 0.35, TUNDUK, DONGAK), yaw, _miring))
	var mata := badan + Vector3.UP * (_mata + undak + _mata_tambahan + _hentak.y) + Basis(Vector3.UP, yaw) * goyang
	camera_node.global_transform = Transform3D(dasar, mata)

	var tambah := 5.0 if move_state == MoveState.SPRINT and is_moving and Settings.camera_bob and not input_locked else 0.0
	_fov_lari = lerpf(_fov_lari, tambah, 1.0 - exp(-delta * 7.0))
	camera_node.fov = Settings.fov + _fov_lari if _tatap_ke == Vector3.INF else FOV_TATAP

## Dipanggil setelah pemain dipindahkan, supaya gambar tidak meluncur dari tempat lama.
func setelah_dipindah() -> void:
	player_body.reset_physics_interpolation()
	yaw = player_body.rotation.y
	_susun_kamera(0.0)

# ===================== ALAT DI TANGAN =====================
func _alat(t: Tool) -> Node3D:
	match t:
		Tool.EGREK: return egrek_node
		Tool.TOJOK: return tojok_node
		_: return ketapel_node

func switch_tool(new_tool: Tool) -> void:
	if current_tool == new_tool:
		return
	var lama := _alat(current_tool)
	if lama:
		lama.visible = false
	current_tool = new_tool
	var baru := _alat(new_tool)
	if baru:
		baru.visible = true
	_ganti = 0.0
	_jangkau = 0.0
	Bunyi.ui("semak", -20.0, 1.5)

func _gerak_alat(delta: float) -> void:
	_ganti = move_toward(_ganti, 1.0, delta * 7.0)
	_ayun = _ayun.lerp(Vector2.ZERO, 1.0 - exp(-delta * 10.0))
	_tusuk = move_toward(_tusuk, 0.0, delta * 5.5)
	_sentak = move_toward(_sentak, 0.0, delta * 3.2)
	# alat tertinggal sedikit di belakang putaran kamera, dan turun dulu saat diganti
	var masuk := smoothstep(0.0, 1.0, _ganti)
	var bawa := Vector3(-_ayun.x, _ayun.y, 0.0) * 0.55 + Vector3(0.0, -0.55 * (1.0 - masuk), 0.0)
	if Settings.camera_bob:
		bawa += Vector3(cos(_fase) * 0.007, -absf(sin(_fase)) * 0.011, 0.0) * _kuat_goyang
	match current_tool:
		Tool.EGREK:
			_pose_egrek(delta, bawa)
		Tool.TOJOK:
			if tojok_node:
				var maju := sin(clampf(_tusuk, 0.0, 1.0) * PI) * 0.34
				tojok_node.position = TOJOK_POSISI + bawa + Vector3(-0.07 * maju, 0.02 * maju, -maju)
				tojok_node.rotation_degrees = TOJOK_PUTAR
		Tool.KETAPEL:
			if ketapel_node:
				ketapel_node.position = KETAPEL_POSISI + bawa + Vector3(0.0, 0.0, _sentak * 0.08)

func _pose_egrek(delta: float, bawa: Vector3) -> void:
	if egrek_node == null:
		return
	var tuju := clampf(rad_to_deg(pitch) / 35.0, 0.0, 1.0)
	if titik_kerja != Vector3.INF:
		tuju = 1.0
		_titik_terakhir = titik_kerja
	_naik = lerpf(_naik, tuju, 1.0 - exp(-delta * 11.0))
	_jangkau = move_toward(_jangkau, 1.0 if sedang_memotong or _sentak > 0.35 else 0.0, delta * 8.0)
	_gerak_kerja += delta * (17.0 if sedang_memotong else 0.0)

	var putar := EGREK_DOWN_ROTATION.lerp(EGREK_UP_ROTATION, _naik)
	var diam := Transform3D(Basis.from_euler(Vector3(deg_to_rad(putar.x), deg_to_rad(putar.y), deg_to_rad(putar.z))),
		EGREK_DOWN_POSITION.lerp(EGREK_UP_POSITION, _naik) + bawa)
	if _jangkau > 0.0 and _titik_terakhir != Vector3.INF:
		diam = diam.interpolate_with(_pose_jangkau(), smoothstep(0.0, 1.0, _jangkau))
	egrek_node.transform = diam

## Galah menjulur dari tangan sampai bilahnya tepat di tangkai yang dipotong.
func _pose_jangkau() -> Transform3D:
	# sedikit di depan tandannya, supaya bilah sabitnya kelihatan dan tidak tenggelam di antara buah
	var titik := camera_node.global_transform.affine_inverse() * _titik_terakhir + Vector3(0.06, 0.10, 0.42)
	var tangan := Vector3(0.36, -0.50, -0.30)
	var ke := titik - tangan
	var y := ke.normalized()
	var x := (Vector3.RIGHT - y * y.x).normalized()
	var z := x.cross(y)
	var panjang := maxf(1.0, (ke.length() + 0.15) / 3.30)          # galahnya bersambung, bisa memanjang
	var gergaji := sin(_gerak_kerja) * 0.07 if sedang_memotong else 0.0
	var tarik := -0.45 * sin(clampf(_sentak, 0.0, 1.0) * PI)
	return Transform3D(Basis(x, y * panjang, z), titik - y * (1.78 * panjang) + y * (gergaji + tarik))

## Dipanggil InteractionSystem saat sebuah tandan putus atau terambil.
func hentak_potong() -> void:
	_sentak = 1.0
	_hentak.y -= 0.045

func hentak_tusuk() -> void:
	_tusuk = 1.0
	_hentak.y -= 0.012

# ===================== SENTER =====================
func toggle_flashlight() -> void:
	if flashlight == null:
		return
	if not flashlight_on and battery <= 1.0:
		Bunyi.ui("saklar", -8.0, 0.7)       # terdengar mencoba, tetapi baterainya habis
		return
	flashlight_on = not flashlight_on
	flashlight.visible = flashlight_on
	Bunyi.ui("saklar", -4.0, 1.1 if flashlight_on else 0.92)

func matikan_senter() -> void:
	if flashlight_on:
		toggle_flashlight()

func _atur_baterai(delta: float) -> void:
	if flashlight == null:
		return
	if flashlight_on:
		battery -= BATTERY_DRAIN * delta * (0.5 if GameState.punya_alat("baterai") else 1.0)
		flashlight.light_energy = 6.0 * clampf(battery / 12.0, 0.35, 1.0)
		if battery <= 0.0:
			battery = 0.0
			flashlight_on = false
			flashlight.visible = false
			Bunyi.ui("saklar", -4.0, 0.7)
	else:
		battery = minf(battery + BATTERY_REGEN * delta, BATTERY_MAX)

# ===================== BATU DAN KETAPEL =====================
func kapasitas_batu() -> int:
	return 6 if GameState.punya_alat("kantong") else 3

## Di samping truk ada kerikil: tiap kali memuat, kantongnya penuh lagi.
func isi_batu() -> void:
	if batu < kapasitas_batu():
		batu = kapasitas_batu()
		_kabar("stones_full", false)

func throw_stone() -> void:
	if stone_timer > 0.0 or camera_node == null or semak != null:
		return
	if batu <= 0:
		_kabar("no_stones")
		return
	batu -= 1
	stone_timer = STONE_THROW_COOLDOWN
	var stone := stone_scene.instantiate() as RigidBody3D
	get_tree().current_scene.add_child(stone)
	var arah := -camera_node.global_basis.z
	stone.global_position = camera_node.global_position + arah * 0.6
	stone.linear_velocity = (arah + Vector3.UP * 0.30).normalized() * STONE_THROW_FORCE
	stone.collision_mask = player_body.collision_mask
	stone.reset_physics_interpolation()
	_hentak.y += 0.02
	Bunyi.ui("semak", -8.0, 1.3)

func shoot_ketapel() -> void:
	if shoot_timer > 0.0 or camera_node == null or semak != null:
		return
	if batu <= 0:
		_kabar("no_stones")
		return
	batu -= 1
	shoot_timer = SHOOT_COOLDOWN
	_sentak = 1.0
	_hentak.y += 0.03
	Bunyi.ui("ketapel", -5.0)
	if _anim_ketapel == null and ketapel_node:
		_anim_ketapel = ketapel_node.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim_ketapel and _anim_ketapel.has_animation("Shoot"):
		_anim_ketapel.stop()
		_anim_ketapel.play("Shoot")
	var kena := _sapuan_ketapel()
	if kena.has("musuh"):
		if kena["musuh"].has_method("kena_batu"):
			kena["musuh"].kena_batu()
	elif kena.has("titik"):
		NoiseManager.emit_noise(kena["titik"], NoiseManager.LOUDNESS_STONE * 0.6, "batu")
		Bunyi.di(kena["titik"], "ketapel", -10.0, 30.0, 1.6)

## Bidikan ketapel dimaafkan sedikit: musuh dalam kerucut kecil di sekitar titik tengah tetap kena.
func _sapuan_ketapel() -> Dictionary:
	var asal := camera_node.global_position
	var arah := -camera_node.global_basis.z
	var ruang := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(asal, asal + arah * KETAPEL_RANGE, 1, [player_body.get_rid()])
	var dinding := ruang.intersect_ray(q)
	var batas := asal.distance_to(dinding["position"]) if dinding else KETAPEL_RANGE
	var terbaik: Node3D = null
	var sudut_terbaik := deg_to_rad(4.0)
	for grup in ["harvester_npc", "wild_boar"]:
		for m in get_tree().get_nodes_in_group(grup):
			var badan := m as Node3D
			if badan == null or not badan.visible:
				continue
			var tengah := badan.global_position + Vector3.UP * (1.2 if grup == "harvester_npc" else 0.6)
			var ke := tengah - asal
			if ke.length() > batas + 0.8:
				continue
			var sudut := arah.angle_to(ke) - atan(0.45 / maxf(ke.length(), 0.5))
			if sudut < sudut_terbaik:
				sudut_terbaik = sudut
				terbaik = badan
	if terbaik:
		return {"musuh": terbaik}
	return {"titik": dinding["position"]} if dinding else {}

func _kabar(kunci: String, gagal: bool = true) -> void:
	var ui := get_tree().get_first_node_in_group("ui_manager")
	if ui:
		ui.show_notification(Loc.t(kunci))
	if gagal:
		Bunyi.ui("saklar", -8.0, 0.7)

# ===================== SEMBUNYI =====================
var _dari := Vector3.ZERO
var _ke := Vector3.ZERO
var _waktu_pindah := 1.0
var _keluar := false
var _tahan_gerak := 0.0
const LAMA_PINDAH := 0.24

func masuk_semak(s: Node3D) -> void:
	if semak != null or input_locked:
		return
	semak = s
	_dari = player_body.global_position
	_ke = Vector3(s.global_position.x, _dari.y, s.global_position.z)
	_waktu_pindah = 0.0
	_keluar = false
	_tahan_gerak = 0.0
	matikan_senter()
	player_body.velocity = Vector3.ZERO
	is_moving = false
	_kuat_goyang = 0.0
	_bunyi_sembunyi(true)

func keluar_semak() -> void:
	if semak == null or _keluar:
		return
	_keluar = true
	_dari = player_body.global_position
	_ke = _titik_keluar()
	_waktu_pindah = 0.0
	_bunyi_sembunyi(false)

func _bunyi_sembunyi(masuk: bool) -> void:
	Bunyi.ui("semak", -2.0 if masuk else -4.0, 1.0 if masuk else 1.15)

## Keluar ke arah pandang bila kosong; kalau tidak, ke sisi terdekat yang kosong.
func _titik_keluar() -> Vector3:
	var pusat := Vector3(semak.global_position.x, player_body.global_position.y, semak.global_position.z)
	var q := PhysicsShapeQueryParameters3D.new()
	var bentuk := CapsuleShape3D.new()
	bentuk.radius = JARI_BADAN + 0.05
	bentuk.height = TINGGI_BERDIRI - 0.1
	q.shape = bentuk
	q.collision_mask = 1
	q.exclude = [player_body.get_rid()]
	for putar: float in [0.0, 0.6, -0.6, 1.2, -1.2, 1.9, -1.9, 2.6, -2.6, PI]:
		var arah := Basis(Vector3.UP, yaw + putar) * Vector3.FORWARD
		var titik := pusat + arah * 2.0
		q.transform = Transform3D(Basis(), titik + Vector3.UP * (TINGGI_BERDIRI * 0.5 + 0.12))
		if player_body.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty():
			return titik
	return pusat

func _ikut_semak(delta: float) -> void:
	move_state = MoveState.CROUCH
	_jongkok = move_toward(_jongkok, 1.0, delta * 6.5)
	stamina = minf(stamina + STAMINA_REGEN * delta, STAMINA_MAX)
	if stamina >= STAMINA_RECOVER_THRESHOLD:
		stamina_exhausted = false
	_atur_baterai(delta)
	player_body.rotation.y = yaw
	if _waktu_pindah < 1.0:
		_waktu_pindah = minf(_waktu_pindah + delta / LAMA_PINDAH, 1.0)
		player_body.global_position = _dari.lerp(_ke, smoothstep(0.0, 1.0, _waktu_pindah))
		if _waktu_pindah >= 1.0 and _keluar:
			semak.call("ditinggalkan")
			semak = null
			in_bush = false
			_tadi_di_lantai = true
		return
	# menahan tombol jalan juga mengeluarkan pemain, jadi tidak ada cara untuk terjebak
	var jalan := Input.get_vector("move_left", "move_right", "move_forward", "move_back", 0.3)
	_tahan_gerak = _tahan_gerak + delta if jalan != Vector2.ZERO and _boleh_masukan() else 0.0
	if _tahan_gerak > 0.45:
		keluar_semak()

func bersembunyi() -> bool:
	return semak != null and not _keluar

# ===================== DIBACA MUSUH DAN HUD =====================
func is_crouching() -> bool:
	return move_state == MoveState.CROUCH

func is_sprinting() -> bool:
	return move_state == MoveState.SPRINT and is_moving

func is_flashlight_on() -> bool:
	return flashlight_on

func set_in_bush(value: bool) -> void:
	in_bush = value

## Tersembunyi penuh: di dalam semak (lewat tombol, atau jongkok di dalamnya) dengan senter mati.
func is_hidden() -> bool:
	return (bersembunyi() or (in_bush and is_crouching())) and not flashlight_on

## Seberapa mudah player terlihat musuh (0 = tak terlihat, 1 = sangat mencolok).
func get_visibility() -> float:
	if is_hidden():
		return 0.0
	var vis := 0.5
	match move_state:
		MoveState.CROUCH:
			vis = 0.22
		MoveState.SPRINT:
			vis = 0.7
	if not is_moving:
		vis *= 0.8
	if in_bush:
		vis *= 0.5
	# di bawah lampu pondok, jongkok pun kelihatan
	var pondok := get_tree().get_first_node_in_group("madman_home") as Pondok
	if pondok:
		vis = maxf(vis, 0.7 * pondok.cahaya_di(player_body.global_position))
	return 1.0 if flashlight_on else vis

func get_stamina_ratio() -> float:
	return stamina / STAMINA_MAX

func is_stamina_exhausted() -> bool:
	return stamina_exhausted

func get_battery_ratio() -> float:
	return battery / BATTERY_MAX

func is_egrek_active() -> bool:
	return current_tool == Tool.EGREK

func is_tojok_active() -> bool:
	return current_tool == Tool.TOJOK

func is_ketapel_active() -> bool:
	return current_tool == Tool.KETAPEL

func get_current_tool() -> Tool:
	return current_tool

# ===================== DIKUNCI DAN DIPAKSA MENATAP =====================
func lock_input(locked: bool) -> void:
	input_locked = locked
	titik_kerja = Vector3.INF
	sedang_memotong = false
	if locked:
		if player_body:
			player_body.velocity = Vector3.ZERO
		is_moving = false
	else:
		_tatap_ke = Vector3.INF
		_tinggi_jatuh = -1.0

## Tertangkap: pandangan dipaksa ke wajah si penangkap. Yang diterkam satwa sekaligus terjatuh,
## jadi kameranya turun sampai sejajar moncong (tinggi >= 0).
func snap_look_at(target_pos: Vector3, tinggi: float = -1.0) -> void:
	_tatap_ke = target_pos
	_tinggi_jatuh = tinggi

func _arahkan_ke(titik: Vector3, rapat: float) -> void:
	var ke := titik - camera_node.global_position
	var datar := Vector2(ke.x, ke.z).length()
	if datar < 0.05:
		return
	yaw = lerp_angle(yaw, atan2(-ke.x, -ke.z) + GESER_TATAP, rapat)
	pitch = lerpf(pitch, clampf(atan2(ke.y, maxf(datar, 0.6)), deg_to_rad(-50.0), deg_to_rad(40.0)), rapat)
	player_body.rotation.y = yaw
