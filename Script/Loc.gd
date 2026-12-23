extends Node
## Loc (Autoload): teks Bahasa Indonesia dan English.
## Teks UI memakai Loc.t("key"); kalimat berisi angka memakai Loc.t("key") % [..].
## Bahasa tersimpan permanen (user://locale.cfg) dan bisa diganti di Pengaturan.

signal language_changed(lang: String)

const CONFIG_PATH := "user://locale.cfg"

var lang: String = "en"

const STRINGS := {
	"id": {
		# Nota timbang (kiri atas)
		"slip_title": "Nota timbang",
		"slip_no": "No. %d",
		"slip_quota": "/ %d kg",
		"slip_free": "kg, tanpa kuota",
		"slip_carry": "Keranjang %d dari %d kg",
		"slip_carry_none": "Keranjang kosong, muat %d kg",
		"stamp_enough": "Cukup",
		# Indera dan alat
		"noise_tag": "Suaramu",
		"detection_tag": "Terlihat",
		"alert_suspicious": "Penjaga curiga",
		"alert_seen": "Ketahuan! Lari!",
		"driver_warn": "Penjaga dekat truk! Sopir kabur dalam %d detik",
		"snake_warn": "Ada ular di semak ini. Keluar!",
		"boar_warn": "Babi hutan mau menyeruduk. Minggir!",
		"tiger_warn": "Harimau mau menerkam. Senter mukanya!",
		"time_warn": "Setengah menit lagi truk berangkat",
		"truck_at": "Truk %d m",
		"truck_ready": "Naik ke truk, %d m",
		# Ajakan di dekat bidikan. Garis di bawah nama tombol berarti ditahan.
		"p_cut": "Potong tandan, %d kg",
		"p_cut_big": "Potong tandan besar, %d kg",
		"p_cut_unripe": "Masih mentah, tidak laku",
		"p_wait": "Tunggu sampai jatuh",
		"p_pick": "Masukkan ke keranjang, %d kg",
		"p_full": "Keranjang penuh, %d kg. Bawa ke truk.",
		"p_load": "Muat ke truk, %d kg",
		"p_need_more": "Truk menunggu %d kg lagi",
		"p_gate_locked": "Gerbang terkunci. Kuncinya di pondok.",
		"p_leave": "Naik dan pergi",
		"p_hide": "Sembunyi",
		"p_unhide": "Keluar",
		# Kabar
		"no_stones": "Batumu habis",
		"quota_met": "Kuota terpenuhi. Naik ke truk, atau muat lagi supaya dapat lebih banyak.",
		# Kalah
		"lose_penjaga": "Tertangkap penjaga",
		"lose_pondok": "Orang pondok terbangun",
		"lose_babi": "Diseruduk babi hutan",
		"lose_harimau": "Diterkam harimau",
		"lose_ular": "Digigit ular",
		"lose_waktu": "Waktu habis",
		"lose_sopir": "Sopir kabur",
		# Nota akhir
		"win_title": "Lolos",
		"row_fruit": "Buah matang",
		"row_fruit_sum": "%d kg x Rp%s",
		"row_time": "Sisa waktu",
		"row_time_sum": "%d detik x Rp%s",
		"row_total": "Diterima",
		"row_money": "Uang sejauh ini",
		"stamp_paid": "Lunas",
		"next_level": "Lanjut ke %s",
		"replay": "Ulangi level ini",
		"all_done": "Semua cetakan selesai.",
		"retry": "Coba lagi",
		"menu_main": "Menu utama",
		"level_list": "Daftar level",
		# Jeda
		"pause_title": "Jeda",
		"resume": "Lanjutkan",
		"restart": "Ulangi level",
		# Menu utama dan pilih level
		"play": "Mulai",
		"settings": "Pengaturan",
		"quit": "Keluar",
		"enter": "Masuk ke kebun",
		"locked": "Belum dicukil",
		"locked_hint": "Selesaikan %s dulu.",
		"back": "Kembali",
		"lv_1": "Sore",
		"lv_2": "Malam",
		"lv_3": "Tengah malam",
		"lv_4": "Dini hari",
		"lv_1_note": "Latihan memotong dan mengangkut. Belum ada yang berjaga.",
		"lv_2_note": "Hujan. Satu penghuni kebun berkeliling membawa senter.",
		"lv_3_note": "Dua penghuni kebun, dan bulan hampir hilang.",
		"lv_4_note": "Tiga penghuni kebun. Harimau juga keluar sebelum subuh.",
		"lv_quota": "Kuota %d kg",
		"lv_free": "Tanpa kuota",
		"lv_time": "Waktu %s",
		# Pengaturan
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
		# Aksi kontrol
		"act_move_forward": "Maju",
		"act_move_back": "Mundur",
		"act_move_left": "Kiri",
		"act_move_right": "Kanan",
		"act_sprint": "Lari",
		"act_crouch": "Jongkok",
		"act_jump": "Lompat",
		"act_harvest": "Kerjakan (tahan)",
		"act_drop_load": "Jatuhkan muatan",
		"act_throw_stone": "Lempar batu",
		"act_flashlight": "Senter",
		"act_task_list": "Daftar tugas",
	},
	"en": {
		"slip_title": "Weighing slip",
		"slip_no": "No. %d",
		"slip_quota": "/ %d kg",
		"slip_free": "kg, no quota",
		"slip_carry": "Basket %d of %d kg",
		"slip_carry_none": "Basket empty, holds %d kg",
		"stamp_enough": "Enough",
		"noise_tag": "Your noise",
		"detection_tag": "Seen",
		"alert_suspicious": "A guard is suspicious",
		"alert_seen": "Spotted! Run!",
		"driver_warn": "Guard near the truck! The driver leaves in %d seconds",
		"snake_warn": "There is a snake in this bush. Get out!",
		"boar_warn": "A boar is about to charge. Step aside!",
		"tiger_warn": "The tiger is about to pounce. Shine your torch at it!",
		"time_warn": "The truck leaves in half a minute",
		"truck_at": "Truck %d m",
		"truck_ready": "Get in the truck, %d m",
		"p_cut": "Cut the bunch, %d kg",
		"p_cut_big": "Cut the heavy bunch, %d kg",
		"p_cut_unripe": "Still unripe, nobody buys it",
		"p_wait": "Wait until it lands",
		"p_pick": "Put it in the basket, %d kg",
		"p_full": "Basket full, %d kg. Take it to the truck.",
		"p_load": "Load the truck, %d kg",
		"p_need_more": "The truck waits for %d kg more",
		"p_gate_locked": "The gate is locked. The key is in the hut.",
		"p_leave": "Get in and go",
		"p_hide": "Hide",
		"p_unhide": "Come out",
		"no_stones": "You are out of stones",
		"quota_met": "Quota reached. Get in the truck, or keep loading for more money.",
		"lose_penjaga": "Caught by a guard",
		"lose_pondok": "The man in the hut woke up",
		"lose_babi": "Run down by a boar",
		"lose_harimau": "Killed by the tiger",
		"lose_ular": "Bitten by a snake",
		"lose_waktu": "Out of time",
		"lose_sopir": "The driver fled",
		"win_title": "Escaped",
		"row_fruit": "Ripe fruit",
		"row_fruit_sum": "%d kg x Rp%s",
		"row_time": "Time left",
		"row_time_sum": "%d seconds x Rp%s",
		"row_total": "Paid out",
		"row_money": "Money so far",
		"stamp_paid": "Paid",
		"next_level": "On to %s",
		"replay": "Play this level again",
		"all_done": "All four prints are finished.",
		"retry": "Try again",
		"menu_main": "Main menu",
		"level_list": "Level list",
		"pause_title": "Paused",
		"resume": "Resume",
		"restart": "Restart level",
		"play": "Play",
		"settings": "Settings",
		"quit": "Quit",
		"enter": "Go in",
		"locked": "Not carved yet",
		"locked_hint": "Finish %s first.",
		"back": "Back",
		"lv_1": "Dusk",
		"lv_2": "Night",
		"lv_3": "Midnight",
		"lv_4": "Before dawn",
		"lv_1_note": "Practise cutting and hauling. Nobody is on watch yet.",
		"lv_2_note": "Rain. One dweller walks the rows with a torch.",
		"lv_3_note": "Two dwellers, and the moon is nearly gone.",
		"lv_4_note": "Three dwellers. The tiger is out before sunrise too.",
		"lv_quota": "Quota %d kg",
		"lv_free": "No quota",
		"lv_time": "Time %s",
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
		"act_move_forward": "Forward",
		"act_move_back": "Back",
		"act_move_left": "Left",
		"act_move_right": "Right",
		"act_sprint": "Run",
		"act_crouch": "Crouch",
		"act_jump": "Jump",
		"act_harvest": "Use (hold)",
		"act_drop_load": "Drop the load",
		"act_throw_stone": "Throw a stone",
		"act_flashlight": "Torch",
		"act_task_list": "Task list",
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
