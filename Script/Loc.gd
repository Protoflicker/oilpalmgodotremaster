extends Node
## Loc (Autoload): bahasa yang dipakai, dan teks menu serta pengaturan. Semua kalimat permainannya
## ada di Script/jelajah/Cerita.gd. Bahasa tersimpan di user://locale.cfg dan diganti di Pengaturan.

signal language_changed(lang: String)

const CONFIG_PATH := "user://locale.cfg"

var lang: String = "en"

const STRINGS := {
	"id": {
		"settings": "Pengaturan",
		"quit": "Keluar",
		"back": "Kembali",
		"master": "Semua suara",
		"music": "Musik",
		"sfx": "Efek suara",
		"sensitivity": "Kepekaan mouse",
		"fov": "Lebar pandangan",
		"invert_y": "Balik atas bawah",
		"crouch_toggle": "Jongkok sekali tekan",
		"sprint_toggle": "Lari sekali tekan",
		"camera_bob": "Kamera ikut langkah",
		"fullscreen": "Layar penuh",
		"reset": "Kembalikan semula",
		"controls_title": "Tombol",
		"language": "Bahasa",
		"press_key": "Tekan tombol",
		"noise_tag": "Suaramu",
		"act_move_forward": "Maju",
		"act_move_back": "Mundur",
		"act_move_left": "Kiri",
		"act_move_right": "Kanan",
		"act_sprint": "Lari",
		"act_crouch": "Jongkok",
		"act_jump": "Lompat",
		"act_harvest": "Pakai, ambil, buka",
		"act_drop_load": "Taruh barang",
		"act_throw_stone": "Lempar batu",
		"act_flashlight": "Senter",
		"act_task_list": "Tas",
	},
	"en": {
		"settings": "Settings",
		"quit": "Quit",
		"back": "Back",
		"master": "All sound",
		"music": "Music",
		"sfx": "Sound effects",
		"sensitivity": "Mouse sensitivity",
		"fov": "Field of view",
		"invert_y": "Invert up and down",
		"crouch_toggle": "Crouch is a toggle",
		"sprint_toggle": "Run is a toggle",
		"camera_bob": "Camera moves with steps",
		"fullscreen": "Full screen",
		"reset": "Reset to defaults",
		"controls_title": "Controls",
		"language": "Language",
		"press_key": "Press a key",
		"noise_tag": "Your noise",
		"act_move_forward": "Forward",
		"act_move_back": "Back",
		"act_move_left": "Left",
		"act_move_right": "Right",
		"act_sprint": "Run",
		"act_crouch": "Crouch",
		"act_jump": "Jump",
		"act_harvest": "Use, take, open",
		"act_drop_load": "Put down",
		"act_throw_stone": "Throw a stone",
		"act_flashlight": "Torch",
		"act_task_list": "Bag",
	},
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load()

func t(key: String) -> String:
	var table: Dictionary = STRINGS.get(lang, STRINGS["id"])
	if table.has(key):
		return str(table[key])
	return str(STRINGS["id"].get(key, key))

func set_language(l: String) -> void:
	if l != "id" and l != "en":
		return
	if l == lang:
		return
	lang = l
	_save()
	language_changed.emit(lang)

func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CONFIG_PATH) == OK:
		var saved := str(cfg.get_value("locale", "language", "en"))
		if saved == "id" or saved == "en":
			lang = saved

func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("locale", "language", lang)
	cfg.save(CONFIG_PATH)
