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
		"slip_carry": "Dibawa %d tandan, %d kg",
		"slip_carry_one": "Dibawa 1 tandan, %d kg",
		"slip_carry_none": "Belum membawa buah",
		"slip_unripe": "Mentah terbuang %d kg",
		"stamp_enough": "Cukup",
		# Indera dan alat
		"noise_tag": "Suaramu",
		"detection_tag": "Terlihat",
		"alert_suspicious": "Ada yang mencarimu",
		"alert_seen": "Ketahuan! Lari!",
		"extraction_hint": "Truk %d m",
		# Ajakan di dekat bidikan
		"p_deliver": "Serahkan buah ke sopir",
		"p_nothing": "Tidak ada buah matang untuk diserahkan",
		"p_cut": "Potong tandan",
		"p_need_egrek": "Ganti ke egrek untuk memotong",
		"p_spike": "Tusuk buah matang",
		"p_spike_unripe": "Singkirkan buah mentah, tidak laku",
		"p_wait": "Tunggu sampai buahnya jatuh",
		"p_need_tojok": "Ganti ke tojok untuk mengambil",
		# Kabar dan sebab tertangkap
		"caught_madman": "Tertangkap penghuni kebun. Buah yang kamu bawa hilang.",
		"killed_boar": "Diseruduk babi hutan. Buah yang kamu bawa hilang.",
		"killed_tiger": "Diterkam harimau. Buah yang kamu bawa hilang.",
		"snake_bite": "Digigit ular. Buah yang kamu bawa hilang.",
		"snake_warn": "Ada ular di semak ini. Keluar!",
		"quota_met": "Kuota terpenuhi. Kembali ke truk sekarang.",
		"driver_fled": "Sopir kabur. Penghuni kebun terlalu dekat ke truk.",
		"driver_gone": "Sopirnya sudah kabur. Buah tidak bisa diserahkan lagi.",
		"delivered": "%d kg buah matang diserahkan",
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
		# Waktu habis
		"over_title": "Waktu habis",
		"time_up": "Sopir pergi tanpamu.",
		"retry": "Coba lagi",
		"menu_main": "Menu utama",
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
		"act_harvest": "Panen dan serahkan",
		"act_throw_stone": "Lempar batu",
		"act_flashlight": "Senter",
	},
	"en": {
		"slip_title": "Weighing slip",
		"slip_no": "No. %d",
		"slip_quota": "/ %d kg",
		"slip_free": "kg, no quota",
		"slip_carry": "Carrying %d bunches, %d kg",
		"slip_carry_one": "Carrying 1 bunch, %d kg",
		"slip_carry_none": "Carrying nothing",
		"slip_unripe": "Unripe, wasted %d kg",
		"stamp_enough": "Enough",
		"noise_tag": "Your noise",
		"detection_tag": "Seen",
		"alert_suspicious": "Someone is looking for you",
		"alert_seen": "Spotted! Run!",
		"extraction_hint": "Truck %d m",
		"p_deliver": "Hand the fruit to the driver",
		"p_nothing": "No ripe fruit to hand over",
		"p_cut": "Cut the bunch",
		"p_need_egrek": "Switch to the egrek to cut it",
		"p_spike": "Spike the ripe bunch",
		"p_spike_unripe": "Clear away the unripe bunch, it won't sell",
		"p_wait": "Wait until it lands",
		"p_need_tojok": "Switch to the tojok to pick it up",
		"caught_madman": "The dweller caught you. The fruit you carried is gone.",
		"killed_boar": "A boar ran you down. The fruit you carried is gone.",
		"killed_tiger": "The tiger got you. The fruit you carried is gone.",
		"snake_bite": "A snake bit you. The fruit you carried is gone.",
		"snake_warn": "There is a snake in this bush. Get out!",
		"quota_met": "Quota met. Get back to the truck now.",
		"driver_fled": "The driver ran. The dweller came too close to the truck.",
		"driver_gone": "The driver has run off. Nobody is left to take the fruit.",
		"delivered": "%d kg of ripe fruit handed over",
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
		"over_title": "Time's up",
		"time_up": "The driver left without you.",
		"retry": "Try again",
		"menu_main": "Main menu",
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
		"act_harvest": "Harvest and hand over",
		"act_throw_stone": "Throw a stone",
		"act_flashlight": "Torch",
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
