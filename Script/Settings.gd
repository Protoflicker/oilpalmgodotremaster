extends Node
## Settings (Autoload): pengaturan yang tersimpan di user://settings.cfg.
## Suara, mouse dan kamera, layar penuh, pilihan tahan/tekan, dan tombol kontrol.

signal berubah

const CONFIG_PATH := "user://settings.cfg"

const SENSITIVITAS_AWAL := 0.06       # derajat per titik mouse
const FOV_AWAL := 75.0

var master_volume: float = 1.0
var music_volume: float = 0.8
var sfx_volume: float = 1.0
var mouse_sensitivity: float = SENSITIVITAS_AWAL
var invert_y: bool = false
var fov: float = FOV_AWAL
var camera_bob: bool = true
var crouch_toggle: bool = false       # true: sekali tekan jongkok, tekan lagi berdiri
var sprint_toggle: bool = false
var fullscreen: bool = true

# Aksi yang bisa di-rebind di Options (urutan tampil).
const REBINDABLE := [
	"move_forward", "move_back", "move_left", "move_right",
	"sprint", "crouch", "jump", "harvest", "drop_load", "throw_stone", "flashlight", "task_list",
]
# action -> physical_keycode (hanya yang diubah player; sisanya pakai default project.godot)
var keybinds: Dictionary = {}

## true selama alat masukan terakhir adalah gamepad; ajakan tombol di layar mengikutinya.
var pakai_gamepad: bool = false
signal alat_masukan_berganti

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_buses()
	load_settings()
	apply_all()
	apply_keybinds()
	_gamepad_di_menu()

## Godot tidak memasang tombol gamepad pada ui_accept dan ui_cancel; tanpa ini menu hanya bisa dijelajahi, tidak ditekan.
func _gamepad_di_menu() -> void:
	for d: Array in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B]]:
		var ev := InputEventJoypadButton.new()
		ev.device = -1
		ev.button_index = d[1]
		InputMap.action_add_event(d[0], ev)

func _input(event: InputEvent) -> void:
	var pad := pakai_gamepad
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.5):
		pad = true
	elif event is InputEventKey or event is InputEventMouseButton or event is InputEventMouseMotion:
		pad = false
	if pad != pakai_gamepad:
		pakai_gamepad = pad
		alat_masukan_berganti.emit()

# ===================== KEYBINDS =====================
## Mengganti tombol papan ketik saja; tombol gamepad dan mouse pada aksi yang sama tetap ada.
func apply_keybinds() -> void:
	for action in keybinds:
		if not InputMap.has_action(action):
			continue
		for lama in InputMap.action_get_events(action):
			if lama is InputEventKey:
				InputMap.action_erase_event(action, lama)
		var ev := InputEventKey.new()
		ev.device = -1
		ev.physical_keycode = int(keybinds[action]) as Key
		InputMap.action_add_event(action, ev)

func get_keycode_for(action: String) -> int:
	if keybinds.has(action):
		return int(keybinds[action])
	if InputMap.has_action(action):
		for ev in InputMap.action_get_events(action):
			if ev is InputEventKey:
				var k := ev as InputEventKey
				return k.physical_keycode if k.physical_keycode != 0 else k.keycode
	return 0

const TOMBOL_PAD := {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_BACK: "Back", JOY_BUTTON_START: "Start",
	JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_DPAD_UP: "D-pad ^", JOY_BUTTON_DPAD_DOWN: "D-pad v", JOY_BUTTON_DPAD_LEFT: "D-pad <", JOY_BUTTON_DPAD_RIGHT: "D-pad >",
}

## Nama tombol yang sekarang terpasang pada sebuah aksi, untuk ajakan di layar dan daftar tombol.
func key_name_for(action: String) -> String:
	var kc := get_keycode_for(action)
	if kc == 0:
		return "-"
	return OS.get_keycode_string(kc)

## Esc di papan tombol sama dengan tombol jeda. Di gamepad ui_cancel adalah B, dan B untuk jongkok.
func minta_jeda(event: InputEvent) -> bool:
	return event.is_action_pressed("pause") or event is InputEventKey and event.is_action_pressed("ui_cancel")

## Tombolnya baru saja ditekan. Stik dan pelatuk mengirim banyak kejadian selama didorong; yang dihitung hanya
## saat melewati batasnya: satu dorongan, satu langkah. Untuk stik hanya ui_* yang berlaku, sebab move_* sudah
## menyala di 0,2 dan dorongan yang agak miring akan terhitung dua arah.
func baru_ditekan(event: InputEvent, action: String) -> bool:
	if event is InputEventJoypadMotion:
		return not action.begins_with("move_") and Input.is_action_just_pressed_by_event(action, event)
	return event.is_action_pressed(action)

func nama_tombol(action: String) -> String:
	if not pakai_gamepad:
		for ev in InputMap.action_get_events(action):
			if ev is InputEventMouseButton and get_keycode_for(action) == 0:
				var kanan := (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT
				return ("Klik kanan" if kanan else "Klik") if Loc.lang == "id" else ("Right click" if kanan else "Click")
		return key_name_for(action)
	for ev in InputMap.action_get_events(action):
		if ev is InputEventJoypadButton:
			return TOMBOL_PAD.get((ev as InputEventJoypadButton).button_index, "?")
		if ev is InputEventJoypadMotion:
			match (ev as InputEventJoypadMotion).axis:
				JOY_AXIS_TRIGGER_LEFT: return "LT"
				JOY_AXIS_TRIGGER_RIGHT: return "RT"
				_: return "Stick"
	return key_name_for(action)

func set_keybind(action: String, keycode: int) -> void:
	# tombol yang sudah dipakai aksi lain bertukar tempat, supaya tidak ada satu tombol untuk dua hal
	for lain in REBINDABLE:
		if lain != action and get_keycode_for(lain) == keycode:
			keybinds[lain] = get_keycode_for(action)
	keybinds[action] = keycode
	apply_keybinds()
	save_settings()

## Kembali ke tombol bawaan di project.godot.
func reset_keybinds() -> void:
	keybinds.clear()
	InputMap.load_from_project_settings()
	save_settings()

func reset_semua() -> void:
	master_volume = 1.0
	music_volume = 0.8
	sfx_volume = 1.0
	mouse_sensitivity = SENSITIVITAS_AWAL
	invert_y = false
	fov = FOV_AWAL
	camera_bob = true
	crouch_toggle = false
	sprint_toggle = false
	fullscreen = true
	apply_all()
	reset_keybinds()
	berubah.emit()

func _ensure_buses() -> void:
	# Buat bus "Music" & "SFX" (kirim ke Master) bila belum ada.
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")

func apply_all() -> void:
	_apply_bus("Master", master_volume)
	_apply_bus("Music", music_volume)
	_apply_bus("SFX", sfx_volume)
	apply_fullscreen()

func _apply_bus(bus_name: String, vol: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	if vol <= 0.001:
		AudioServer.set_bus_mute(idx, true)
	else:
		AudioServer.set_bus_mute(idx, false)
		AudioServer.set_bus_volume_db(idx, linear_to_db(clampf(vol, 0.001, 1.0)))

func set_master(v: float) -> void:
	master_volume = clampf(v, 0.0, 1.0)
	_apply_bus("Master", master_volume)
	save_settings()

func set_music(v: float) -> void:
	music_volume = clampf(v, 0.0, 1.0)
	_apply_bus("Music", music_volume)
	save_settings()

func set_sfx(v: float) -> void:
	sfx_volume = clampf(v, 0.0, 1.0)
	_apply_bus("SFX", sfx_volume)
	save_settings()

func set_sensitivity(v: float) -> void:
	mouse_sensitivity = clampf(v, 0.01, 0.3)
	save_settings()

func set_fov(v: float) -> void:
	fov = clampf(v, 60.0, 100.0)
	save_settings()
	berubah.emit()

## nama: invert_y, camera_bob, crouch_toggle, atau sprint_toggle.
func set_pilihan(nama: String, v: bool) -> void:
	set(nama, v)
	save_settings()
	berubah.emit()

func set_fullscreen(b: bool) -> void:
	fullscreen = b
	apply_fullscreen()
	save_settings()

func apply_fullscreen() -> void:
	# --windowed dan --headless di baris perintah menang atas pengaturan
	var perintah := OS.get_cmdline_args()
	if perintah.has("--windowed") or perintah.has("-w") or perintah.has("--headless"):
		return
	var mau := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() == mau:
		return
	DisplayServer.window_set_mode(mau)
	if not fullscreen:
		# jendela yang muat di layar, di tengah
		var layar := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
		var muat := Vector2i(Vector2(1920, 1080) * minf(1.0, minf(layar.size.x * 0.86 / 1920.0, layar.size.y * 0.86 / 1080.0)))
		DisplayServer.window_set_size(muat)
		DisplayServer.window_set_position(layar.position + (layar.size - muat) / 2)

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("controls", "sensitivity", mouse_sensitivity)
	cfg.set_value("controls", "invert_y", invert_y)
	cfg.set_value("controls", "crouch_toggle", crouch_toggle)
	cfg.set_value("controls", "sprint_toggle", sprint_toggle)
	cfg.set_value("video", "fov", fov)
	cfg.set_value("video", "camera_bob", camera_bob)
	cfg.set_value("video", "fullscreen", fullscreen)
	for action in keybinds:
		cfg.set_value("keybinds", action, int(keybinds[action]))
	cfg.save(CONFIG_PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CONFIG_PATH) != OK:
		return
	master_volume = float(cfg.get_value("audio", "master", master_volume))
	music_volume = float(cfg.get_value("audio", "music", music_volume))
	sfx_volume = float(cfg.get_value("audio", "sfx", sfx_volume))
	mouse_sensitivity = clampf(float(cfg.get_value("controls", "sensitivity", mouse_sensitivity)), 0.01, 0.3)
	invert_y = bool(cfg.get_value("controls", "invert_y", invert_y))
	crouch_toggle = bool(cfg.get_value("controls", "crouch_toggle", crouch_toggle))
	sprint_toggle = bool(cfg.get_value("controls", "sprint_toggle", sprint_toggle))
	fov = clampf(float(cfg.get_value("video", "fov", fov)), 60.0, 100.0)
	camera_bob = bool(cfg.get_value("video", "camera_bob", camera_bob))
	fullscreen = bool(cfg.get_value("video", "fullscreen", fullscreen))
	if cfg.has_section("keybinds"):
		for action in cfg.get_section_keys("keybinds"):
			keybinds[action] = int(cfg.get_value("keybinds", action))
