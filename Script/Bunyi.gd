extends Node
## Bunyi (Autoload): satu pintu untuk semua efek suara pendek.
##   Bunyi.ui("stempel")            suara antarmuka, terdengar sama di mana pun
##   Bunyi.di(titik, "langkah")     suara di dunia, makin jauh makin pelan
## Nama dengan beberapa rekaman (langkah, langkah_air) dipilih acak supaya tidak berulang sama.

const FOLDER := "res://soundeffect/"
const DAFTAR := {
	"langkah": ["langkah_1.wav", "langkah_2.wav", "langkah_3.wav", "langkah_4.wav"],
	"langkah_air": ["langkah_air_1.wav", "langkah_air_2.wav", "langkah_air_3.wav"],
	"tusuk": ["tusuk.mp3"],
	"jatuh": ["jatuh.wav"],
	"ketapel": ["katapel.mp3"],
	"teriak": ["screamman.mp3"],
	"mesin": ["engine.mp3"],
	"hujan": ["hujanpetir.ogg"],
	"curiga": ["curiga.wav"],
	"kentongan": ["kentongan.wav"],
	"stempel": ["stempel.wav"],
	"klakson": ["klakson.wav"],
	"semak": ["semak.wav"],
	"saklar": ["saklar.wav"],
	"kunci": ["kunci.wav"],
	"gong": ["gong.wav"],
	"langkah_kayu": ["langkah_kayu_1.wav", "langkah_kayu_2.wav", "langkah_kayu_3.wav", "langkah_kayu_4.wav"],
	"langkah_besi": ["langkah_besi_1.wav", "langkah_besi_2.wav", "langkah_besi_3.wav"],
	"pintu_buka": ["pintu_buka.wav"],
	"pintu_tutup": ["pintu_tutup.wav"],
	"pintu_kunci": ["pintu_kunci.wav"],
	"pintu_besi": ["pintu_besi.wav"],
	"jendela": ["jendela.wav"],
	"kaca": ["kaca.wav"],
	"cungkil": ["cungkil.wav"],
	"paku": ["paku.wav"],
	"rantai_putus": ["rantai_putus.wav"],
	"engkol": ["engkol.wav"],
	"kertas": ["kertas.wav"],
	"ambil": ["ambil.wav"],
	"taruh": ["taruh.wav"],
	"kaleng": ["kaleng.wav"],
	"jerat": ["jerat.wav"],
	"lonceng": ["lonceng.wav"],
	"kunci_gemerincing": ["kunci_gemerincing.wav"],
	"sandal": ["sandal.wav"],
	"ayam": ["ayam.wav"],
	"siram": ["siram.wav"],
	"dengkur": ["dengkur.wav"],
	"tali": ["tali.wav"],
	"tanam": ["tanam.wav"],
	"bisik": ["bisik.wav"],
	"ketik": ["ketik.ogg"],
	"tik": ["tik_1.wav", "tik_2.wav", "tik_3.wav"],
	"tik_geser": ["tik_geser.wav"],
	"jam_dinding": ["jam_dinding.ogg"],
	"genset": ["genset.ogg"],
	"jantung": ["jantung.ogg"],
	"radio": ["radio.ogg"],
	"tiup": ["tiup.wav"],
	"korek": ["korek.wav"],
	"bedug": ["bedug.wav"],
	"telepon": ["telepon.wav"],
	"putar_telepon": ["putar_telepon.wav"],
	"sms": ["sms.wav"],
	"batuk": ["batuk.wav"],
	"tabrak": ["tabrak.wav"],
	"ledakan": ["ledakan.wav"],
	"peluit": ["peluit.wav"],
	"pintu_bus": ["pintu_bus.wav"],
	"bola": ["bola.wav"],
	"bungkus": ["bungkus.wav"],
	"lori": ["lori.ogg"],
	"pabrik": ["pabrik.ogg"],
	"uap": ["uap.ogg"],
	"pesta": ["pesta.ogg"],
	"gumam": ["gumam_1.wav", "gumam_2.wav", "gumam_3.wav", "gumam_4.wav"],
	"catat": ["catat.wav"],
	"sorak": ["sorak.wav"],
	"siul": ["siul.wav"],
	"lagu_tunggu": ["lagu_tunggu.ogg"],
	"api": ["api.ogg"],
	"gerobak": ["gerobak.ogg"],
}
const BANYAK_UI := 8
const BANYAK_DUNIA := 14

var _isi: Dictionary = {}
var _ui: Array[AudioStreamPlayer] = []
var _dunia: Array[AudioStreamPlayer3D] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in BANYAK_UI:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_ui.append(p)
	for i in BANYAK_DUNIA:
		var p := AudioStreamPlayer3D.new()
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(p)
		_dunia.append(p)

func ambil(nama: String) -> AudioStream:
	if not DAFTAR.has(nama):
		return null
	if not _isi.has(nama):
		var semua: Array[AudioStream] = []
		for f: String in DAFTAR[nama]:
			semua.append(load(FOLDER + f))
		_isi[nama] = semua
	var pilihan: Array = _isi[nama]
	return pilihan[randi() % pilihan.size()]

func ui(nama: String, db: float = 0.0, nada: float = 1.0) -> void:
	var p := _bebas(_ui) as AudioStreamPlayer
	p.stream = ambil(nama)
	p.bus = "SFX"
	p.volume_db = db
	p.pitch_scale = nada
	p.play()

func di(titik: Vector3, nama: String, db: float = 0.0, jauh: float = 26.0, nada: float = 1.0) -> void:
	var p := _bebas(_dunia) as AudioStreamPlayer3D
	p.stream = ambil(nama)
	p.bus = "SFX"
	p.volume_db = db
	p.max_distance = jauh
	p.unit_size = 6.0
	p.pitch_scale = nada * randf_range(0.95, 1.06)
	p.global_position = titik
	p.play()

## Yang sedang diam; kalau semuanya berbunyi, pakai yang paling lama.
func _bebas(daftar: Array) -> Node:
	for i in daftar.size():
		if not daftar[i].playing:
			return daftar[i]
	var lama: Node = daftar.pop_front()
	daftar.append(lama)
	return lama
