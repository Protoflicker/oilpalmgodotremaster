extends Node
## GameState (Autoload): isi tiap level, progres, uang, dan alat yang sudah dibeli.
##
## Semua angka yang menentukan sulit atau mudahnya sebuah level ada di LEVEL_CONFIG. Tujuan dan
## kejadian di tengah level dijalankan Misi.gd, sisanya GameModeManager.gd.

signal money_changed(total_money: int)

const TOTAL_LEVELS: int = 4

const LEVEL_SCENES := {
	1: "res://Scene/Level.tscn",
	2: "res://Scene/Level2.tscn",
	3: "res://Scene/Level3.tscn",
	4: "res://Scene/Level4.tscn",
}

const MENU_SCENE := "res://Scene/Menu.tscn"
const LEVEL_LIST_SCENE := "res://Script/MenuLevel1.tscn"

## masak/mentah: jumlah tandan per pohon (paling sedikit, paling banyak).
## penjaga: rute jalan kaki (x, z) tiap penjaga; mereka berputar di jalur itu selama tidak ada apa-apa.
## pohon_besar: letak pohon berpita merah yang menggantung tandan 45 kg.
## tujuan: tujuan tambahan [nama, nilai]. acara: kejadian di tengah level. Keduanya lihat Misi.gd.
const LEVEL_CONFIG := {
	1: {
		"quota_kg": 120,
		"round_duration": 420.0,
		"masak": Vector2i(2, 3),
		"mentah": Vector2i(1, 2),
		"penjaga": [],
		"penjaga_acara": [[Vector2(-2, -36), Vector2(-2, 1), Vector2(76.33, 1), Vector2(76.33, -29), Vector2(-2, -29)]],
		"mata_penjaga": {"detection_fill_time": 1.0, "chase_speed": 5.6, "sight_range": 20.0},
		"babi": [],
		"snake_chance": 0.0,
		"acara": "ronda",
		"tujuan": [["muat", 180], ["bersih", 0], ["sisa_waktu", 120]],
		"latihan": true,
	},
	2: {
		"quota_kg": 160,
		"round_duration": 420.0,
		"masak": Vector2i(1, 3),
		"mentah": Vector2i(1, 2),
		"penjaga": [[Vector2(76.33, -29), Vector2(-2, -29), Vector2(-2, 1), Vector2(76.33, 1)]],
		"mata_penjaga": {"detection_fill_time": 0.75, "chase_speed": 6.2, "sight_range": 22.0},
		"babi": [Vector2(63, -48)],
		"snake_chance": 0.12,
		"acara": "badai",
		"tujuan": [["tandan_besar", 0], ["genset", 0], ["tak_terlihat", 0]],
		"pohon_besar": Vector2(14.7, -43.3),
	},
	3: {
		"quota_kg": 200,
		"round_duration": 480.0,
		"masak": Vector2i(1, 2),
		"mentah": Vector2i(1, 3),
		"penjaga": [
			[Vector2(-2, 1), Vector2(106.33, 1), Vector2(106.33, 11), Vector2(-2, 11)],
			[Vector2(9.67, -48), Vector2(76.33, -48), Vector2(76.33, -76), Vector2(9.67, -76)],
		],
		"mata_penjaga": {"detection_fill_time": 0.62, "chase_speed": 6.5, "sight_range": 23.0},
		"babi": [Vector2(43, -66), Vector2(98, -40)],
		"snake_chance": 0.2,
		"has_river": true,
		"acara": "truk_pindah",
		"tujuan": [["tandan_besar", 0], ["matang", 0], ["tak_terlihat", 0]],
		"pohon_besar": Vector2(48.0, -62.0),
	},
	4: {
		"quota_kg": 240,
		"round_duration": 540.0,
		"masak": Vector2i(1, 2),
		"mentah": Vector2i(1, 3),
		"penjaga": [
			[Vector2(106.33, 1), Vector2(-2, 1), Vector2(-2, 11), Vector2(106.33, 11)],
			[Vector2(76.33, -48), Vector2(9.67, -48), Vector2(9.67, -76), Vector2(76.33, -76)],
		],
		"mata_penjaga": {"detection_fill_time": 0.5, "chase_speed": 6.8, "sight_range": 24.0},
		"orang_tidur": true,
		"babi": [Vector2(43, -68)],
		"harimau": true,
		"snake_chance": 0.25,
		"has_river": true,
		"acara": "gerbang",
		"tujuan": [["genset", 0], ["muat", 320], ["tak_terlihat", 0]],
	},
}

# ===================== UANG =====================
const HARGA_KG := 2000
const HARGA_DETIK := 300               # bonus tiap detik yang tersisa
const HARGA_TUJUAN := 60000            # bonus tiap tujuan tambahan
const DAFTAR_ALAT: Array[String] = ["keranjang", "sepatu", "baterai", "kantong", "mata_egrek"]
const HARGA_ALAT := {"keranjang": 360000, "sepatu": 420000, "baterai": 200000, "kantong": 200000, "mata_egrek": 300000}

var current_level: int = 1
var total_money: int = 0
var unlocked_level: int = 1            # level tertinggi yang sudah terbuka
var alat: Dictionary = {}              # nama -> true
## Hasil terbaik tiap level: {"nilai": 1..3, "uang": int, "tujuan": Array[String]}
var hasil: Dictionary = {}

## Ulangi level tidak menampilkan lembar pengarahan lagi, supaya percobaan berikutnya langsung mulai.
var lewati_pengarahan: bool = false
## Level yang baru terbuka; daftar level menampilkan capnya sekali.
var baru_terbuka: int = 0

const PROGRESS_PATH := "user://progress.cfg"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS     # pergantian scene tetap jalan saat dijeda
	_load_progress()

# ===================== PROGRES =====================
func is_unlocked(level: int) -> bool:
	return level <= unlocked_level

func unlock_level(level: int) -> void:
	var lv := clampi(level, 1, TOTAL_LEVELS)
	if lv > unlocked_level:
		unlocked_level = lv
		baru_terbuka = lv
		_save_progress()

func get_hasil(level: int) -> Dictionary:
	return hasil.get(level, {})

## Catat kemenangan: uang masuk, level berikutnya terbuka, hasil terbaik diperbarui.
## Hasilnya {"terbuka": level yang baru terbuka atau 0, "rekor": uangnya lebih banyak dari sebelumnya}.
func catat_menang(level: int, nilai: int, uang: int, tujuan: Array) -> Dictionary:
	var lama: Dictionary = get_hasil(level)
	var rekor := uang > int(lama.get("uang", 0))
	var semua: Array = (lama.get("tujuan", []) as Array).duplicate()
	for t in tujuan:
		if not semua.has(t):
			semua.append(t)
	hasil[level] = {"nilai": maxi(nilai, int(lama.get("nilai", 0))), "uang": maxi(uang, int(lama.get("uang", 0))), "tujuan": semua}
	add_money(uang)
	var sebelum := unlocked_level
	unlock_level(level + 1)
	_save_progress()
	return {"terbuka": unlocked_level if unlocked_level > sebelum else 0, "rekor": rekor}

func _save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "unlocked_level", unlocked_level)
	cfg.set_value("progress", "money", total_money)
	for nama in alat:
		cfg.set_value("alat", nama, true)
	for level in hasil:
		for kunci in hasil[level]:
			cfg.set_value("level_%d" % level, kunci, hasil[level][kunci])
	cfg.save(PROGRESS_PATH)

## Simpanan lama hanya berisi unlocked_level; sisanya mulai dari kosong.
func _load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PROGRESS_PATH) != OK:
		return
	unlocked_level = clampi(int(cfg.get_value("progress", "unlocked_level", 1)), 1, TOTAL_LEVELS)
	total_money = maxi(int(cfg.get_value("progress", "money", 0)), 0)
	for nama in DAFTAR_ALAT:
		if bool(cfg.get_value("alat", nama, false)):
			alat[nama] = true
	for level in range(1, TOTAL_LEVELS + 1):
		var bagian := "level_%d" % level
		if cfg.has_section(bagian):
			hasil[level] = {
				"nilai": clampi(int(cfg.get_value(bagian, "nilai", 1)), 1, 3),
				"uang": int(cfg.get_value(bagian, "uang", 0)),
				"tujuan": Array(cfg.get_value(bagian, "tujuan", [])),
			}

# ===================== ISI LEVEL =====================
func set_current_level(level: int) -> void:
	current_level = clampi(level, 1, TOTAL_LEVELS)

func get_config(level: int = -1) -> Dictionary:
	return LEVEL_CONFIG.get(current_level if level < 0 else level, LEVEL_CONFIG[1])

func get_quota(level: int = -1) -> int:
	return int(get_config(level).get("quota_kg", 0))

# ===================== UANG DAN ALAT =====================
func add_money(amount: int) -> void:
	total_money += amount
	money_changed.emit(total_money)

func punya_alat(nama: String) -> bool:
	return alat.has(nama)

func beli_alat(nama: String) -> bool:
	if alat.has(nama) or not HARGA_ALAT.has(nama) or total_money < int(HARGA_ALAT[nama]):
		return false
	alat[nama] = true
	add_money(-int(HARGA_ALAT[nama]))
	_save_progress()
	return true

# ===================== PINDAH LAYAR =====================
func has_next_level() -> bool:
	return current_level < TOTAL_LEVELS

func go_to_next_level() -> void:
	if has_next_level():
		mulai_level(current_level + 1)

func mulai_level(level: int) -> void:
	current_level = clampi(level, 1, TOTAL_LEVELS)
	lewati_pengarahan = false
	_change_scene(LEVEL_SCENES[current_level])

func restart_level() -> void:
	lewati_pengarahan = true
	_change_scene(LEVEL_SCENES[current_level])

func go_to_menu() -> void:
	_change_scene(MENU_SCENE)

func go_to_level_list() -> void:
	_change_scene(LEVEL_LIST_SCENE)

func _change_scene(path: String) -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	Transisi.ganti(path)
