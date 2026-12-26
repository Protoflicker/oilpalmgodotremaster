class_name Mandor
extends Node3D
## Mandor Kardi. Malamnya dimulai di barak: ia menyalakan lampu keempat belas kamar, lalu pulang dan
## menjalani urutan yang sama berulang-ulang (lihat jadwal di dinding dapur). Ia meninggalkannya kalau
## mendengar, melihat, atau menemukan sesuatu, atau kalau Babak.gd memberinya tugas. Ia berjalan di peta
## jalan yang dibuat Halaman.gd, membawa semua anak kunci, dan tidak pernah menyakiti siapa pun: yang
## tertangkap diantar kembali ke gardu.

enum Tahap { RUTIN, PERIKSA, KEJAR, CARI, TANGKAP, TANGGA, BICARA, ADEGAN }

signal sampai                          # selesai berjalan ke tempat yang disuruh pergi()

const LAJU_JALAN := 1.55
const LAJU_PERIKSA := 2.7
const LAJU_KEJAR := 5.6
const LAJU_LELAH := 4.9
const LELAH := 14.0                    # detik mengejar sampai napasnya habis
const KAGET := 0.55                    # detik ia terpaku dan berteriak sebelum mulai lari
const ANCANG := 0.7                    # detik dari diam sampai lari penuh
const JANGKAU := 1.15                  # sedekat ini ia menangkap
const MATA := 1.58
const CURIGA := 0.35                   # di atas ini ia datang memeriksa
const KERUCUT := deg_to_rad(62.0)
const LUPA := 1.2                      # detik tanpa melihat sampai kejarannya jadi pencarian
const LAMA_CARI := 18.0
const KAKI_TANGGA := Vector3(-0.1, Denah.L0, 4.75)
const DEPAN_PABRIK := Vector3(3.6, 0, 8.6)     # dari sudut pabrik; lebih dekat dari ini ia tidak mau
const DEPAN_GARDU := Jelajah.GARDU + Vector3(0, 0, -3.2)
const NAFAS_LISTRIK := 14.0            # detik gelap sebelum ia berangkat ke genset
const BUNYI_ACARA := {"radio": -7.0, "ketik": -3.0}
const SABAR_LAMPU := 16.0              # detik sampai ia sadar ada jendela barak yang gelap
const TENGGANG := 2.5                  # detik sesudah pemain bisa bergerak lagi sampai ia bisa curiga
const MAKLUM := [8.0, 26.0]            # sesudah percakapan pertama ia membiarkan pemain: paling sedikit, paling lama
const MAKLUM_JAUH := 11.0              # sejauh ini dari dia, pemain dianggap sudah pergi

var malam_baru := true                 # false: malamnya diteruskan sesudah sebuah kenangan
var tahap: Tahap = Tahap.RUTIN
var deteksi := 0.0                     # 0 tidak sadar .. 1 mengejar

var _acara: Array[Dictionary] = []
var _ke := 0                           # acara yang sedang dijalani
var _tugas: Array[Dictionary] = []     # yang didahulukan sebelum acara biasa: lampu barak, dan adegan dari Babak
var _di_acara := false
var _sisa := 0.0

var _jalur := PackedVector3Array()
var _langkah := 0
var _tujuan := Vector3.INF
var _umur_jalur := 0.0
var _laju := 0.0
var _tempel := false                   # duduk atau berbaring tepat di perabotnya
var _naik_dari := Vector3.INF          # tempat ia berdiri sebelum duduk atau berbaring
var _tw: Tween = null

var _melihat := false
var _hilang := 99.0                    # detik sejak terakhir melihat pemain
var _lama_kejar := 0.0
var _terakhir := Vector3.ZERO
var _arah_lari := Vector3.ZERO
var _tahu_tempat: Node3D = null        # ia melihat pemain masuk ke sini
var _waktu_mata := 0.0
var _buta := 3.0                       # detik di awal malam sebelum ia bisa curiga
var _maklum := 0                       # 2: baru kenal, pemain ia biarkan. 1: ia menegur sekali. 0: ia mengejar
var _waktu_maklum := 0.0
var _menegur := false

var _titik: Array[Vector3] = []        # yang akan diperiksa
var _sembunyi: Array[Node3D] = []      # tempat sembunyi yang akan dibuka
var _tunda := 0.0
var _anim_tunda := ""                  # gerak selama menunda, kalau bukan celingukan
var _waktu_cari := 0.0
var _mencari_kunci := false
var _kunci_hilang := false
var _ke_genset := false
var _gelap := -1.0
var _lemparan: Array = []              # [waktu, tempat pelemparnya, terdengar]
var _jam := 0.0

var _bunyi_sendiri := false
var _menunggu_pintu := 0.0
var _ganjal := 0.0
var _pintu_lewat: Array = []           # [Pintu, sisi asal, dikunci lagi]
var _pingsan := 0.0
var _kebal := 0.0
var _sandal := 2
var _jeda_sandal := 0.0
var _melempar := -1.0
var _buntu := 0.0
var _di_depan := 0.0                   # detik ia berdiri di depan gardu
var _damai := false
var _minggir := false
var _gaya := "Diam"                    # gerak selama diajak bicara atau disutradarai
var _adegan_ke := Vector3.INF
var _adegan_laju := LAJU_JALAN
var _perhatikan := false
var _dekati := 0.0
var _sudah_bicara := false             # di meja makan malam ini
var _tunggu_meja := 0.0
var _padam: Array[LampuMinyak] = []    # lampu barak yang ditiup pemain
var _sabar := 0.0
var _heran: Dictionary = {}            # id pintu yang sudah ia herankan malam ini

var _model: Node3D
var _anim: AnimationPlayer
var _nama_anim := ""
var _mesh_kunci: Node3D
var _mesh_lentera: Node3D
var _mesh_sandal: Node3D
var _lentera: OmniLight3D
var _suara: AudioStreamPlayer3D
var _nama_suara := ""
var _siklus := 0.0
var _hitung_langkah := 0
var _dengkur := 0.0
var _waktu_lampu := 0.0
var _ruang := ""
var _kata_lalu := -99.0
var _berbayang := true


# ===================== MULAI =====================
func _ready() -> void:
	add_to_group("penjaga")
	_model = Aset.buat("Mandor")
	add_child(_model)
	LampuMinyak.sinari(_model)
	_anim = _model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim:
		_anim.playback_default_blend_time = 0.22
		for n in _anim.get_animation_list():
			if n not in ["Buka", "Lempar", "Tangkap", "Paku", "Pintu_Besi", "Batuk", "Sulut"]:
				_anim.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	_mesh_kunci = _mesh("Kunci")
	_mesh_lentera = _mesh("Lentera")
	_mesh_sandal = _mesh("Sandal")
	_pasang_lentera()
	_suara = AudioStreamPlayer3D.new()
	_suara.bus = "SFX"
	_suara.unit_size = 5.0
	_suara.max_distance = 60.0
	add_child(_suara)
	_suara.position = Vector3(0, 1.0, 0)
	_suara.finished.connect(func() -> void:
		if _nama_suara != "":
			_suara.play())
	_damai = Jelajah.ini.data["buka"].has("bawah")
	_susun_acara()
	_pasang_ajakan()
	if Jelajah.kenangan != "" or Alur.bab() == 5:
		adegan(true)
		visible = false
		return
	NoiseManager.noise_emitted.connect(_on_bunyi)
	_kunci_depan(false)
	if malam_baru:
		_mulai_keliling_lampu()
	else:
		_nyalakan_barak()
		Jelajah.ini.gantung_gelang(true)
		var a := _acara[0]
		global_position = a["rute"][0]
		rotation.y = a["putar"]
		_di_acara = true
		_tempel = true
		_sisa = a["lama"]
		_mulai_acara()
	reset_physics_interpolation()


## Awal malam: lampu keempat belas kamar, duduk sebentar di kamar nomor lima, lalu pulang dan menggantung
## seikat kuncinya di aula. Rumahnya kosong selama itu.
func _mulai_keliling_lampu() -> void:
	var asal: Vector3 = Halaman.LETAK["barak"]
	var rute := []
	var putar := []
	for n in range(1, 15):
		rute.append(_depan_lampu(n))
		putar.append(atan2(0.81, 0.25 if n <= 7 else -0.25))
	_tugas = [{"id": "lampu", "rute": rute, "putar": putar, "berdiri": true, "anim": "Sulut", "lama": 2.5, "lampu": ["beranda", "aula"], "telinga": 0.9, "mata": 0.9, "lentera": true}]
	if Alur.tahu("pintu"):
		var k := Denah.letak_kamar(5)
		_tugas.append({"id": "kamar", "rute": [asal + Vector3(k.position.x + 1.94, Denah.LANTAI_BARAK, 1.12)], "putar": -PI * 0.5, "anim": "Duduk", "lama": 13.0, "lampu": ["beranda", "aula"],
			"telinga": 0.5, "mata": 0.7, "lentera": true, "mulai": func() -> void: Jelajah.ini.babak.bicara_di_kamar()})
	_tugas.append({"id": "gantung", "rute": [Jelajah.RUMAH + Vector3(1.45, Denah.L1, 4.95)], "putar": PI * 0.5, "berdiri": true, "anim": "Buka", "lama": 1.4, "lampu": ["beranda", "aula"], "telinga": 0.9, "mata": 0.8,
		"mulai": _gantung_kunci_kamar})
	_ke = 0 if Alur.tahu("piring") else _nomor_acara("masak")
	_tampak_kunci(true)
	Jelajah.ini.gantung_gelang(false)
	var pintu1 := Denah.letak_kamar(1)
	global_position = asal + Vector3(pintu1.position.x + 0.75, Denah.LANTAI_BARAK, 4.1)
	rotation.y = PI


func _depan_lampu(n: int) -> Vector3:
	return Halaman.LETAK["barak"] + Vector3(Denah.letak_kamar(n).position.x + 1.52, Denah.LANTAI_BARAK, 2.32 if n <= 7 else -2.32)


func _nyalakan_barak() -> void:
	for n in range(1, 15):
		(Jelajah.ini.lampu["kamar_%d" % n][0] as LampuMinyak).atur(true)


func _gantung_kunci_kamar() -> void:
	if Jelajah.ini.punya("kunci_kamar"):
		_kata("m_gelang", 0.0)
		return
	Bunyi.di(global_position + Vector3.UP, "kunci_gemerincing", -4.0, 26.0)
	Jelajah.ini.gantung_gelang(true)


## Ajakan "Bicara dengan ..." yang hanya berlaku waktu ia duduk di ruang bawah tanah.
func _pasang_ajakan() -> void:
	var p := Perangkat.baru(self, Vector3(0, 1.2, 0.1), func(_p: PemainJelajah) -> String: return Cerita.t("bicara") % Naskah.nama("kardi"),
		func(_p: PemainJelajah) -> void: Jelajah.ini.babak.bicara_tangga(), Callable(),
		func(_p: PemainJelajah) -> bool: return tahap == Tahap.TANGGA and Jelajah.ini.babak.sedang == "")
	p.j_jari = 0.45
	p.j_jauh = 3.0


func _mesh(nama: String) -> Node3D:
	for m in _model.find_children(nama, "MeshInstance3D", true, false):
		return m as Node3D
	return null


func _pasang_lentera() -> void:
	_lentera = lentera_di(_model, 1.5, 0.42)
	_lentera.distance_fade_enabled = true
	_lentera.distance_fade_begin = 50.0
	_bawa_lentera(false)


## Api di lentera yang ia pegang. Tulangnya bernama "Lentera_2" di Godot, karena "Lentera" sudah dipakai
## mesh-nya, dan menghadap ke bawah: 0,2 m sepanjang tulang itu tepat di sumbunya.
static func lentera_di(model: Node3D, tenaga: float, jari: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = LampuRumah.HANGAT
	l.light_energy = tenaga
	l.omni_range = 7.0
	l.shadow_enabled = true
	l.position = Vector3(0, 0.2, 0)
	l.add_child(Cukil.sinar(LampuRumah.HANGAT, jari))
	for r in model.find_children("*", "Skeleton3D", true, false):
		var rangka := r as Skeleton3D
		for i in rangka.get_bone_count():
			if rangka.get_bone_name(i).begins_with("Lentera"):
				var tulang := BoneAttachment3D.new()
				rangka.add_child(tulang)
				tulang.bone_name = rangka.get_bone_name(i)
				tulang.add_child(l)
				return l
	push_error("Mandor: tulang lentera tidak ada")
	model.add_child(l)
	return l


func _bawa_lentera(ya: bool) -> void:
	_lentera.visible = ya
	if _mesh_lentera:
		_mesh_lentera.visible = ya


## Selama ia berbayang, semua lampu di sekitarnya digambar ulang tiap frame. Dari jauh tidak perlu.
func _atur_bayangan() -> void:
	var dekat := global_position.distance_to(Jelajah.ini.badan.global_position) < 13.0
	if dekat == _berbayang:
		return
	_berbayang = dekat
	for mi in _model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if dekat else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Kunci besar kelihatan di sabuknya, kecuali sedang digantung atau sudah diambil pemain.
func _tampak_kunci(ya: bool) -> void:
	if _mesh_kunci:
		_mesh_kunci.visible = ya and not Jelajah.ini.punya("kunci_besar") and not Jelajah.ini.data["besi"].has("kunci")


## Urutannya sama dengan kertas "jadwal". lampu: ruang yang ia nyalakan. telinga: seberapa tajam ia
## mendengar selama itu. mata: seberapa ia memperhatikan sekitarnya.
func _susun_acara() -> void:
	var r := Jelajah.RUMAH
	_acara = [
		{"id": "duduk", "rute": [r + Vector3(-4.6, Denah.L1, 6.6)], "putar": deg_to_rad(20.0), "anim": "Duduk", "lama": 50.0, "lampu": ["beranda", "aula"], "telinga": 0.75, "mata": 0.9, "suara": "radio"},
		{"id": "masak", "rute": [r + Vector3(6.35, Denah.L1, -4.42)], "putar": PI, "anim": "Memasak", "lama": 30.0, "lampu": ["dapur"], "telinga": 0.85, "mata": 0.8},
		{"id": "makan", "rute": [r + Vector3(4.9, Denah.L1, 0.15)], "putar": 0.0, "anim": "Makan", "lama": 26.0, "lampu": ["makan"], "telinga": 0.9, "mata": 0.75},
		{"id": "ronde", "rute": [Medan.di(-1.4, -29.6), Medan.di(-14.0, -33.4), Medan.di(-14.6, -46.4), Medan.di(-3.6, -52.4), Medan.di(7.6, -52.0), Medan.di(13.4, -45.0), Medan.di(10.6, -32.6)],
			"anim": "Celingak", "lama": 3.0, "lampu": ["aula"], "telinga": 1.0, "mata": 1.0, "lentera": true},
		_acara_tulis(),
		{"id": "besi", "rute": [r + Vector3(0.42, Denah.L1, 1.05)], "putar": PI * 0.5, "anim": "Pintu_Besi", "lama": 8.0, "lampu": ["aula"], "telinga": 1.0, "mata": 0.8},
		{"id": "panen", "rute": [_dekat_sawit()], "anim": "Panen", "lama": 45.0, "lampu": ["aula"], "telinga": 0.9, "mata": 0.8, "lentera": true},
		{"id": "mandi", "rute": [r + Vector3(-0.72, Denah.L1, -4.15)], "putar": atan2(-0.75, -0.65), "anim": "Mandi", "lama": 38.0, "lampu": ["mandi"], "telinga": 0.5, "mata": 0.8, "kunci": "mandi"},
		{"id": "tidur", "rute": [r + Vector3(6.72, Denah.L2 + 0.56, -0.02)], "putar": 0.0, "anim": "Tidur", "lama": 90.0, "lampu": [], "telinga": 0.42, "mata": 0.0, "kunci": "ranjang"},
	]


## Selama pemain belum tahu, ia mengetik di ruang kerja. Sesudah kamar surat terbuka ia kembali ke sana.
func _acara_tulis() -> Dictionary:
	var atas: bool = Jelajah.ini.data["buka"].has("surat")
	return {"id": "tulis", "rute": [Jelajah.RUMAH + (Vector3(-5.35, Denah.L2, 4.25) if atas else Vector3(-4.9, Denah.L1, -4.25))], "putar": 0.0 if atas else PI, "anim": "Mengetik", "lama": 50.0,
		"lampu": ["surat" if atas else "kerja"], "telinga": 0.6, "mata": 0.7, "suara": "ketik"}


func _nomor_acara(id: String) -> int:
	for i in _acara.size():
		if _acara[i]["id"] == id:
			return i
	return 0


## Tempat memanen berganti tiap malam: dekat barak, dekat gudang, atau di jalan ke pabrik.
func _dekat_sawit() -> Vector3:
	var pilihan := [Medan.di(-14, -22), Medan.di(28, -30), Medan.di(27, -48)]
	var sekitar: Vector3 = pilihan[int(Jelajah.ini.data["malam"] - 1) % pilihan.size()]
	var pohon := Vector3.INF
	for b in get_tree().get_nodes_in_group("batang"):
		var p := (b as Node3D).global_position
		if p.distance_squared_to(sekitar) < pohon.distance_squared_to(sekitar) or pohon == Vector3.INF:
			pohon = p
	if pohon == Vector3.INF:
		return sekitar
	var ke := Jelajah.RUMAH - pohon
	ke.y = 0.0
	pohon += ke.normalized() * 1.5
	return Medan.di(pohon.x, pohon.z)


# ===================== DIBACA YANG LAIN =====================
func is_chasing() -> bool:
	return tahap in [Tahap.KEJAR, Tahap.TANGKAP]


func mencari() -> bool:
	return tahap in [Tahap.KEJAR, Tahap.CARI, Tahap.TANGKAP] or (_melihat and not _damai)


func get_detection_level() -> float:
	return 1.0 if is_chasing() else deteksi


func get_alert_state() -> String:
	if tahap == Tahap.KEJAR:
		return "alerted"
	return "suspicious" if tahap in [Tahap.PERIKSA, Tahap.CARI] or deteksi >= CURIGA else "calm"


func acara() -> Dictionary:
	return _tugas[0] if not _tugas.is_empty() else _acara[_ke]


## Id acara yang sedang ia kerjakan di tempatnya; kosong selama berjalan atau mencari.
func sedang() -> String:
	return acara()["id"] if tahap == Tahap.RUTIN and _di_acara else ""


## Masih di barak, menyalakan lampu atau duduk di kamar nomor lima.
func keliling_lampu() -> bool:
	return _tugas.any(func(t: Dictionary) -> bool: return t["id"] in ["lampu", "kamar"])


func mulut() -> Vector3:
	return global_position + Vector3.UP * (1.18 if _tempel else 1.56)


## Tidak ada yang menghalangi antara dia dan pemain, ke mana pun ia menghadap.
func tampak_pemain() -> bool:
	var p := Jelajah.ini.pemain
	if p.is_hidden():
		return false
	var q := PhysicsRayQueryParameters3D.create(mulut(), p.camera_node.global_position, Benda.LAPIS_DUNIA | Benda.LAPIS_BENDA, [Jelajah.ini.badan.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


# ===================== TUGAS DARI BABAK =====================
## Didahulukan sebelum acara biasa. t: seperti baris acara, ditambah "mulai" dan "selesai" (func), "tenang"
## (tidak menghiraukan apa pun), dan "potong": paling lama sekian detik sampai ia tiba.
func tugaskan(t: Dictionary) -> void:
	if tahap == Tahap.RUTIN:
		_tinggalkan_acara()
	_tugas.push_front(t)
	_tujuan = Vector3.INF
	if t.has("potong"):
		_potong_jalan(t["rute"][0], float(t["potong"]))


## Sesudah bicara di kamar nomor lima ia pulang sambil melamun. Pemain yang baru mendengar semuanya dari
## jendela tidak langsung ketahuan.
func melamun() -> void:
	for t: Dictionary in _tugas:
		t["tenang"] = true
		t["telinga"] = 0.3


## Kalau tempatnya terlalu jauh, sebagian jalannya dilompati, asal pemain tidak melihatnya.
func _potong_jalan(t: Vector3, detik: float) -> void:
	var peta := get_world_3d().navigation_map
	var jalur := NavigationServer3D.map_get_path(peta, _naik_dari if _tempel and _naik_dari != Vector3.INF else global_position, t, true)
	var sisa := LAJU_JALAN * detik
	var q := Vector3.INF
	for i in range(jalur.size() - 1, 0, -1):
		var d := jalur[i].distance_to(jalur[i - 1])
		if d >= sisa:
			q = jalur[i].lerp(jalur[i - 1], sisa / d)
			break
		sisa -= d
	if q == Vector3.INF or _dilihat_pemain(global_position) or _dilihat_pemain(q):
		return
	if _tw and _tw.is_valid():
		_tw.kill()
	_tempel = false
	_naik_dari = Vector3.INF
	global_position = q
	_pintu_lewat.clear()
	reset_physics_interpolation()


func _dilihat_pemain(t: Vector3) -> bool:
	var k := Jelajah.ini.pemain.camera_node
	var ke := t + Vector3.UP - k.global_position
	if ke.length() > 3.0 and ke.normalized().dot(-k.global_basis.z) < 0.35:
		return false
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(k.global_position, t + Vector3.UP, Benda.LAPIS_DUNIA, [Jelajah.ini.badan.get_rid()])).is_empty()


# ===================== DIAJAK BICARA =====================
## Ia berhenti, mendekat, dan menghadap pemain sampai percakapannya selesai.
func diajak_bicara(ya: bool) -> void:
	if ya:
		_tinggalkan_acara()
		tahap = Tahap.BICARA
		deteksi = 0.0
		_gaya = "Diam"
		_dekati = 6.0
		return
	_kembali_rutin()
	_buta = 7.0
	if _tugas.is_empty() and not Alur.tahu("piring"):
		_ke = _nomor_acara("masak")


## Percakapan pertamanya selesai: ia berbalik dan meneruskan kerjanya. Pemain yang masih berdiri di dekatnya
## ia biarkan, lalu ia tegur sekali. Baru sesudah itu ia mengejar.
func lepas_tamu() -> void:
	diajak_bicara(false)
	_maklum = 2
	_waktu_maklum = 0.0


func _cek_maklum(delta: float) -> void:
	_waktu_maklum += delta
	if _waktu_maklum < MAKLUM[0]:
		return
	if _datar(global_position, Jelajah.ini.badan.global_position) > MAKLUM_JAUH or not tampak_pemain():
		_maklum = 1
	elif _waktu_maklum > MAKLUM[1]:
		_tegur()


## Ia berhenti, menghadap pemain, dan menyuruhnya ke gardu. Sesudahnya pemain sempat pergi.
func _tegur() -> void:
	_maklum = 0
	_tinggalkan_acara()
	if _tempel:
		_lepas_tempel()
	tahap = Tahap.PERIKSA
	_menegur = true
	_titik.clear()
	_terakhir = Jelajah.ini.badan.global_position
	_tunda = 3.4
	_anim_tunda = "Bicara"
	deteksi = 0.0
	_buta = _tunda + 6.0
	_kata("m_tegur", 0.0)
	Bunyi.ui("curiga", -7.0)


func gaya(nama: String) -> void:
	_gaya = nama if _anim and _anim.has_animation(nama) else "Diam"


## Gerak selama ia mengucapkan sesuatu. Kalau sedang duduk, ia tetap duduk.
func gaya_bicara(nama: String) -> void:
	if _gaya in ["Duduk", "Duduk_Bicara"]:
		nama = "Duduk_Bicara" if nama == "Bicara" else "Duduk"
	gaya(nama)


func _berbicara(delta: float) -> void:
	var kaki := Jelajah.ini.badan.global_position
	_bawa_lentera(_ruang == "" or not Jelajah.ini.listrik)
	if _tempel:
		_lepas_tempel()
	if _tw and _tw.is_running():
		return
	_dekati -= delta
	if _dekati > 0.0 and _datar(global_position, kaki) > 2.4:
		var arah := global_position - kaki
		arah.y = 0.0
		if not _ke_titik(NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, kaki + arah.normalized() * 1.8), LAJU_JALAN, delta, 0.7):
			return
		_dekati = 0.0
	_hadap(kaki - global_position, 4.0, delta)
	if _gaya == "Batuk" and _nama_anim == "Batuk" and not _anim.is_playing():
		_gaya = "Bicara"
	_main(_gaya)


# ===================== DISUTRADARAI =====================
## Dalam kenangan dan pada malam terakhir ia tidak menjalani jadwalnya: ia berdiri, duduk, dan berjalan
## seperti yang disuruh Kenangan.gd dan MalamAkhir.gd.
func adegan(ya: bool) -> void:
	if ya:
		tahap = Tahap.ADEGAN
		_gaya = "Diam"
		_adegan_ke = Vector3.INF
		_bunyikan("")
	else:
		_kembali_rutin()


func pergi(t: Vector3, laju: float = LAJU_JALAN, lentera: bool = true) -> void:
	_adegan_ke = t
	_adegan_laju = laju
	_tujuan = Vector3.INF
	_bawa_lentera(lentera)


func berhenti() -> void:
	_adegan_ke = Vector3.INF


## Menoleh ke pemain selama tidak berjalan.
func perhatikan(ya: bool) -> void:
	_perhatikan = ya


func _beradegan(delta: float) -> void:
	if _adegan_ke != Vector3.INF:
		if _lurus_ke(_adegan_ke, _adegan_laju, delta) if Jelajah.kenangan != "" else _ke_titik(_adegan_ke, _adegan_laju, delta):
			_adegan_ke = Vector3.INF
			_main(_gaya)
			sampai.emit()
		return
	if _perhatikan:
		_hadap(Jelajah.ini.badan.global_position - global_position, 3.0, delta)
	_main(_gaya)


## Dalam kenangan tidak ada peta jalan: ia berjalan lurus.
func _lurus_ke(t: Vector3, laju: float, delta: float) -> bool:
	var ke := t - global_position
	ke.y = 0.0
	var d := ke.length()
	if d <= laju * delta + 0.02:
		return true
	global_position += ke / d * laju * delta
	global_position.y = lerpf(global_position.y, _lantai(global_position), 1.0 - exp(-delta * 16.0))
	_hadap(ke, 6.0, delta)
	_laju = laju
	_main("Jalan" if laju < 3.6 else "Lari", clampf(laju / 1.12, 0.8, 2.0) if laju < 3.6 else laju / 4.7)
	return false


## Pemain mengetuk: kalau ia di rumah, ia keluar lewat pintu itu.
func bukakan(pintu: Pintu) -> void:
	if tahap != Tahap.RUTIN and tahap != Tahap.PERIKSA:
		return
	if Jelajah.ini.ruang_rumah(global_position) == "":
		if global_position.distance_to(pintu.global_position) > 26.0:
			Jelajah.ini.hud.kabar(Cerita.t("k_tidak_ada_orang"), 3.6)
		return
	_periksa(pintu.global_position + pintu.global_basis.z * 0.9, "m_ketuk")
	_tunda = 0.2


## Pemain meniup salah satu lampu barak. Dari halaman jendelanya kelihatan gelap.
func lampu_padam(l: LampuMinyak) -> void:
	if _damai or not Alur.tahu("pintu") or keliling_lampu() or l in _padam:
		return
	_padam.append(l)
	_sabar = SABAR_LAMPU


func _cek_lampu_padam(delta: float) -> void:
	if _padam.is_empty() or sedang() in ["tidur", "mandi"] or not _tugas.is_empty():
		return
	_sabar -= delta
	if _sabar > 0.0:
		return
	_padam = _padam.filter(func(l: LampuMinyak) -> bool: return not l.nyala)
	if _padam.is_empty():
		return
	if Jelajah.ini.jumlah_jejak("lampu") > 3:
		_kata("m_lampu_lagi", 0.0)
		_padam.clear()
		return
	var l: LampuMinyak = _padam.pop_front()
	var n := l.ruang.get_slice("_", 1).to_int()
	_sabar = 6.0
	_kata("m_lampu", 0.0)
	tugaskan({"id": "sulut", "rute": [_depan_lampu(n)], "putar": atan2(0.81, 0.25 if n <= 7 else -0.25), "berdiri": true, "anim": "Sulut", "lama": 2.5, "lampu": ["aula"], "telinga": 0.9, "mata": 0.9, "lentera": true,
		"mulai": func() -> void: _sulut(l)})


func _sulut(l: LampuMinyak) -> void:
	await get_tree().create_timer(0.9, false).timeout
	if is_instance_valid(l) and not l.nyala:
		l.atur(true)
		Bunyi.di(l.global_position, "korek", -5.0, 22.0)


# ===================== TIAP LANGKAH FISIKA =====================
func _physics_process(delta: float) -> void:
	_jam += delta
	_buta = maxf(_buta - delta, 0.0)
	_kebal = maxf(_kebal - delta, 0.0)
	_jeda_sandal = maxf(_jeda_sandal - delta, 0.0)
	_umur_jalur += delta
	_laju = 0.0
	var j := Jelajah.ini
	if j == null or j.pemain == null or tahap == Tahap.TANGKAP:
		return
	if tahap == Tahap.ADEGAN:
		if visible:
			_beradegan(delta)
			_langkah_kaki(delta)
		return
	if NavigationServer3D.map_get_iteration_id(get_world_3d().navigation_map) == 0:
		return
	if _pemain_terpaku():
		_buta = maxf(_buta, TENGGANG)
	elif _maklum == 2 and tahap == Tahap.RUTIN:
		_cek_maklum(delta)
	_atur_lampu(delta)
	_atur_pintu()
	if _pingsan > 0.0:
		_pingsan -= delta
		_main("Celingak", 1.6)
		if _pingsan <= 0.0 and tahap != Tahap.KEJAR:
			_periksa(_terakhir, "m_batu")
		return
	_waktu_mata += delta
	if _waktu_mata >= 0.05:
		_mata(_waktu_mata)
		_waktu_mata = 0.0
	_cek_bawah()
	if tahap == Tahap.RUTIN:
		_cek_lampu_padam(delta)
	match tahap:
		Tahap.RUTIN:
			_rutin(delta)
		Tahap.PERIKSA:
			_memeriksa(delta)
		Tahap.KEJAR:
			_mengejar(delta)
		Tahap.CARI:
			_mencari(delta)
		Tahap.TANGGA:
			_di_tangga(delta)
		Tahap.BICARA:
			_berbicara(delta)
	_menyamping(delta)
	_langkah_kaki(delta)


## Selama ada percakapan atau pikiran di layar, pemain tidak bisa lari. Ia tidak boleh ketahuan saat itu.
func _pemain_terpaku() -> bool:
	var h := Jelajah.ini.hud
	return h != null and h.cakap != null and h.cakap.berjalan


func _main(nama: String, laju: float = 1.0) -> void:
	if _anim == null or not _anim.has_animation(nama):
		return
	_anim.speed_scale = laju
	if _nama_anim == nama and _anim.is_playing():
		return
	_nama_anim = nama
	_anim.play(nama)


func _kata(kunci: String, jeda: float = 6.0) -> void:
	if _jam - _kata_lalu < jeda or not Cerita.KATA.has(kunci):
		return
	_kata_lalu = _jam
	Jelajah.ini.hud.ucapan(Cerita.t(kunci), global_position + Vector3.UP * 1.7)


# ===================== BERJALAN =====================
func _datar(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _hitung_jalur(t: Vector3) -> void:
	_tujuan = t
	_umur_jalur = 0.0
	_jalur = NavigationServer3D.map_get_path(get_world_3d().navigation_map, global_position, t, true)
	_langkah = 1 if _jalur.size() > 1 else 0


## Berjalan ke t. Mengembalikan true begitu sampai (atau sampai di titik terdekat yang bisa dicapai).
func _ke_titik(t: Vector3, laju: float, delta: float, segar: float = 1e9) -> bool:
	if _tempel:
		_lepas_tempel()
	if _tw and _tw.is_running():
		_main("Diam")
		return false
	if _tujuan == Vector3.INF or t.distance_to(_tujuan) > 0.3 or _umur_jalur > segar:
		_hitung_jalur(t)
	if _menunggu_pintu > 0.0:
		_menunggu_pintu -= delta
		return false
	if _langkah >= _jalur.size():
		return true
	if _pintu_di_depan(delta):
		return false
	var sisa := laju * delta
	while sisa > 0.0 and _langkah < _jalur.size():
		var p := global_position
		var ke := _jalur[_langkah] - p
		ke.y = 0.0
		var d := ke.length()
		if d <= sisa + 0.02:
			global_position = Vector3(_jalur[_langkah].x, p.y, _jalur[_langkah].z)
			_langkah += 1
			sisa -= d
			continue
		global_position = p + ke / d * sisa
		sisa = 0.0
		_hadap(ke, 7.0 if laju < 4.0 else 11.0, delta)
	global_position.y = lerpf(global_position.y, _lantai(global_position), 1.0 - exp(-delta * 16.0))
	_singkirkan()
	_laju = laju
	if laju > 3.6:
		_main("Lari", laju / 4.7)
	else:
		_main("Jalan", clampf(laju / 1.12, 0.8, 2.0))
	return _langkah >= _jalur.size()


## Pemain yang berdiri di jalannya tidak ia tembus: badannya menyamping, dan pemainnya bergeser sedikit.
func _menyamping(delta: float) -> void:
	var geser := 0.0
	if _laju > 0.0 and tahap != Tahap.KEJAR and not Jelajah.ini.pemain.is_hidden():
		var l := to_local(Jelajah.ini.badan.global_position)
		if absf(l.y) < 1.2 and absf(l.x) < 0.8 and l.z > -0.6 and l.z < 1.5:
			var sisi := 1.0 if l.x >= 0.0 else -1.0
			geser = -sisi * minf(0.9 - absf(l.x), 0.45)
			if absf(l.x) < 0.6 and l.z < 1.1:
				Jelajah.ini.pemain.sisihkan(global_basis.x * sisi)
	_model.position.x = move_toward(_model.position.x, geser, delta * 1.3)


func _lantai(p: Vector3) -> float:
	var acuan := p.y
	if _langkah < _jalur.size():
		acuan = maxf(acuan, _jalur[_langkah].y) if _datar(_jalur[_langkah], p) < 0.6 else p.y
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, acuan + 0.75, p.z), Vector3(p.x, p.y - 1.6, p.z), Benda.LAPIS_DUNIA, [Jelajah.ini.badan.get_rid()])
	var k := get_world_3d().direct_space_state.intersect_ray(q)
	return (k["position"] as Vector3).y if k else p.y


func _hadap(arah: Vector3, laju: float, delta: float) -> void:
	if Vector2(arah.x, arah.z).length_squared() > 0.0004:
		rotation.y = rotate_toward(rotation.y, atan2(arah.x, arah.z), laju * delta)


## Duduk dan berbaring terjadi tepat di perabotnya, di luar peta jalan.
func _tempelkan(t: Vector3, putar: float) -> void:
	if not _tempel:
		_naik_dari = global_position
	_tempel = true
	_geser(t, putar, 0.55)


func _lepas_tempel() -> void:
	_tempel = false
	var turun := _naik_dari
	_naik_dari = Vector3.INF
	if turun == Vector3.INF:
		turun = NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, global_position)
		if turun.y > global_position.y + 0.3:
			turun.y = global_position.y
	_tujuan = Vector3.INF
	_geser(turun, rotation.y, 0.5)


## Dari tempatnya berdiri tidak ada jalan ke t (misalnya ia terdorong ke atas perabot): cari pijakan
## di sekitarnya yang tersambung.
func _tersesat(t: Vector3) -> void:
	var peta := get_world_3d().navigation_map
	_tujuan = Vector3.INF
	for i in 24:
		var a := i * TAU / 8.0
		var c := NavigationServer3D.map_get_closest_point(peta, global_position + Vector3(cos(a), -0.3, sin(a)) * (0.7 + 0.5 * (i / 8)))
		if _tersambung(c, t):
			_geser(c, rotation.y, 0.4)
			return
	global_position = NavigationServer3D.map_get_closest_point(peta, t)
	reset_physics_interpolation()


func _tersambung(dari: Vector3, t: Vector3) -> bool:
	var jalur := NavigationServer3D.map_get_path(get_world_3d().navigation_map, dari, t, true)
	return not jalur.is_empty() and _datar(jalur[-1], t) < 2.2 and absf(jalur[-1].y - t.y) < 1.3


func _geser(t: Vector3, putar: float, lama: float) -> void:
	if _tw and _tw.is_valid():
		_tw.kill()
	_tw = create_tween().set_parallel()
	_tw.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tw.tween_property(self, "global_position", t, lama).set_trans(Tween.TRANS_SINE)
	_tw.tween_property(self, "rotation:y", rotation.y + angle_difference(rotation.y, putar), lama).set_trans(Tween.TRANS_SINE)


## Bunyi kaki dan gemerincing kuncinya adalah peringatan untuk pemain.
func _langkah_kaki(delta: float) -> void:
	if _laju <= 0.0:
		_siklus = 0.0
		return
	var tempo := (1.2 / clampf(_laju / 1.12, 0.8, 2.0) if _laju < 3.6 else 0.6 / (_laju / 4.7)) * 0.5
	_siklus += delta
	if _siklus < tempo:
		return
	_siklus -= tempo
	_hitung_langkah += 1
	var r := Jelajah.ini.ruang_di(global_position)
	var kayu: bool = (not r.is_empty() and r["gaya"] not in ["beton", "kantor", "dapur", "mandi", "pabrik"]) or (r.is_empty() and global_position.y > Medan.tinggi(global_position.x, global_position.z) + 0.3)
	Bunyi.di(global_position, "langkah_kayu" if kayu else "langkah", -5.0 if _laju < 3.6 else 0.0, 30.0, 0.82)
	if _hitung_langkah % 2 == 0 and _mesh_kunci and _mesh_kunci.visible:
		Bunyi.di(global_position + Vector3.UP, "kunci_gemerincing", -13.0 if _laju < 3.6 else -7.0, 24.0)


# ===================== PINTU DAN PENGHALANG =====================
func _pintu_di_depan(delta: float) -> bool:
	var p := global_position
	var maju := _titik_depan(1.0)
	for id: String in Jelajah.ini.pintu:
		var d: Pintu = Jelajah.ini.pintu[id]
		if absf(d.global_position.y - p.y) > 1.2 or _datar(d.global_position, p) > 2.1:
			continue
		var a := d.to_local(p)
		var b := d.to_local(maju)
		if a.z * b.z > 0.0 or absf(a.z) > 1.05:
			continue
		var x := lerpf(a.x, b.x, absf(a.z) / maxf(absf(a.z) + absf(b.z), 0.001))
		if absf(x) > (1.4 if d.get_child_count() > 0 and d.titik_lokal.x == 0.0 else 0.75):
			continue
		if not _sudah_dicatat(d):
			_pintu_lewat.append([d, signf(a.z) if a.z != 0.0 else 1.0, d.terkunci or (d.kunci != "" and not Jelajah.ini.data["buka"].has(d.id))])
		var peti := _ganjalan(d)
		if peti and not d.terbuka:
			# pintunya diganjal: didorong sampai bendanya bergeser
			_ganjal += delta
			_main("Buka", 1.4)
			_hadap(d.global_position - p, 9.0, delta)
			if fposmod(_ganjal, 0.6) < delta:
				Bunyi.di(d.titik(), "taruh", 0.0, 44.0, 0.7)
			if _ganjal > 2.5:
				_ganjal = 0.0
				var dorong := d.global_position - p
				dorong.y = 0.0
				for a2 in get_tree().get_nodes_in_group("angkat"):
					if not (a2 as Angkat).dibawa and _datar((a2 as Angkat).global_position, d.global_position) < 1.1 and absf((a2 as Angkat).global_position.y - d.global_position.y) < 1.4:
						(a2 as Angkat).lepas(dorong.normalized() * 3.4 + Vector3.UP * 1.2, true)
				_buka(d)
			return true
		_ganjal = 0.0
		if not d.terbuka:
			_buka(d)
			return true
	return false


func _sudah_dicatat(d: Pintu) -> bool:
	for l: Array in _pintu_lewat:
		if l[0] == d:
			return true
	return false


func _buka(d: Pintu) -> void:
	_bunyi_sendiri = true
	if d.terkunci:
		Bunyi.di(d.titik(), "kunci", -8.0, 22.0)
		d.atur_kunci(false)
		_menunggu_pintu = 0.7
	else:
		_menunggu_pintu = 0.3
	# pintu yang ditutup pemain sambil lari memberinya jarak
	if tahap == Tahap.KEJAR:
		_menunggu_pintu = 0.55
	d.buka(global_position, false)
	_bunyi_sendiri = false
	_main("Buka", 1.5)


## Benda besar yang ditaruh tepat di balik pintu.
func _ganjalan(d: Pintu) -> Angkat:
	for a in get_tree().get_nodes_in_group("angkat"):
		var b := a as Angkat
		if b.dibawa or not b.besar() or absf(b.global_position.y - d.global_position.y) > 0.5:
			continue
		var l := d.to_local(b.global_position)
		if absf(l.x) < 0.7 and absf(l.z) < 0.75:
			return b
	return null


## Titik di jalurnya sejauh ini di depan.
func _titik_depan(jarak: float) -> Vector3:
	var p := global_position
	for i in range(_langkah, _jalur.size()):
		var d := _datar(p, _jalur[i])
		if d >= jarak:
			return p.lerp(_jalur[i], jarak / d)
		jarak -= d
		p = _jalur[i]
	return p


## Pintu yang sudah dilewati ditutup lagi, dan dikunci lagi kalau tadinya terkunci.
func _atur_pintu() -> void:
	var tetap: Array = []
	for l: Array in _pintu_lewat:
		var d: Pintu = l[0]
		var s := d.to_local(global_position)
		var jauh := _datar(global_position, d.global_position)
		if jauh < 1.0 or (signf(s.z) == l[1] and jauh < 2.2):
			tetap.append(l)
			continue
		if tahap == Tahap.KEJAR or not d.terbuka:
			continue
		if _datar(Jelajah.ini.badan.global_position, d.global_position) < 0.95:
			tetap.append(l)
			continue
		_bunyi_sendiri = true
		d.tutup(false)
		_bunyi_sendiri = false
		if d.id == "depan":
			_kunci_depan(d.di_dalam(global_position))
		elif d.kunci == "palang":
			# palang hanya bisa dipasang dari dalam
			if d.di_dalam(global_position):
				d.atur_kunci(true)
		elif l[2]:
			d.atur_kunci(true)
	_pintu_lewat = tetap


## Pintu depan dipalang selama ia di dalam. Kalau pemain sudah terlalu sering lewat situ, ia
## menggemboknya dari luar setiap kali keluar.
func _kunci_depan(di_dalam: bool) -> void:
	var d: Pintu = Jelajah.ini.pintu.get("depan")
	if d == null:
		return
	if di_dalam:
		d.ganti_kunci("palang")
	elif Jelajah.ini.data["gembok"].has("depan"):
		d.ganti_kunci("gembok")
	else:
		d.ganti_kunci("palang", false)


## Peti yang menghalangi jalannya ditendang.
func _singkirkan() -> void:
	var depan := global_basis.z
	for a in get_tree().get_nodes_in_group("angkat"):
		var b := a as Angkat
		if b.dibawa or not b.freeze:
			continue
		var ke := b.global_position - global_position
		if absf(ke.y) > 0.9 or ke.x * ke.x + ke.z * ke.z > 0.36:
			continue
		ke.y = 0.0
		if ke.dot(depan) <= 0.0:
			continue
		b.lepas((ke.normalized() + depan * 0.6).normalized() * 2.4 + Vector3.UP * 1.1, true)


# ===================== MELIHAT =====================
func _mata(dt: float) -> void:
	var j := Jelajah.ini
	var p := j.pemain
	_melihat = _kelihatan(p)
	if _melihat:
		_hilang = 0.0
		var kini := j.badan.global_position
		_arah_lari = _arah_lari.lerp((kini - _terakhir) / dt, 0.3) if tahap == Tahap.KEJAR else Vector3.ZERO
		_terakhir = kini
	else:
		_hilang += dt
	if tahap in [Tahap.KEJAR, Tahap.TANGGA, Tahap.BICARA]:
		return
	# belum kenal: ia menyapa, lihat Babak._cek_temu
	if _damai or _maklum == 2 or not Alur.tahu("pintu") or (tahap == Tahap.RUTIN and acara().get("tenang", false)):
		deteksi = 0.0
		return
	if not _melihat:
		deteksi = maxf(deteksi - dt * (0.10 if tahap == Tahap.CARI else 0.22), 0.0)
		return
	var jarak := global_position.distance_to(j.badan.global_position)
	var dekat := clampf(1.0 - jarak / _jauh_pandang(p), 0.0, 1.0)
	var laju := 0.25 + 1.9 * pow(dekat, 1.6)     # tujuh meter di tempat gelap: satu setengah detik
	if tahap == Tahap.RUTIN and _di_acara:
		laju *= float(acara()["mata"])
	elif tahap == Tahap.CARI:
		laju *= 1.8
	if jarak < 1.7:
		laju = 6.0
	var lalu := deteksi
	deteksi = minf(deteksi + laju * dt, 1.0)
	if deteksi >= 1.0:
		_mulai_kejar()
	elif lalu < CURIGA and deteksi >= CURIGA and tahap == Tahap.RUTIN:
		_periksa(_terakhir, "m_siapa")
	elif tahap == Tahap.PERIKSA and deteksi > CURIGA:
		if _titik.is_empty():
			_titik.append(_terakhir)
		else:
			_titik[0] = _terakhir


func _jauh_pandang(p: PemainJelajah) -> float:
	if tahap != Tahap.KEJAR and not p.flashlight_on and _silau(p):
		if not Alur.tahu("piring"):
			return 0.0
		return 0.9 if p.is_crouching() else 1.7
	var v := p.get_visibility()
	if _lentera.visible and _datar(global_position, p.player_body.global_position) < 6.0 and v > 0.0:
		v = maxf(v, 0.55)
	return lerpf(4.5, 24.0, v) if tahap != Tahap.KEJAR else maxf(lerpf(4.5, 24.0, v), 15.0)


## Dari ruangan yang lampunya menyala, kaca jendela cuma memantulkan ruangannya sendiri. Pemain yang
## berdiri di luar dalam gelap baru ia lihat kalau hampir menempel.
func _silau(p: PemainJelajah) -> bool:
	var j := Jelajah.ini
	if _ruang in ["", "beranda"] or not j.ruang_rumah(p.player_body.global_position) in ["", "beranda"]:
		return false
	return (j.lampu.get(_ruang, []) as Array).any(func(l: LampuRumah) -> bool: return l.terang())


func _kelihatan(p: PemainJelajah) -> bool:
	if _buta > 0.0 or p.is_hidden() or Jelajah.ini.badan.tertangkap or sedang() == "tidur":
		return false
	if tahap != Tahap.KEJAR and Jelajah.ini.di_gardu(p.player_body.global_position):
		return false
	var mata := global_position + Vector3.UP * (MATA if not _tempel else 1.15)
	var badan := p.player_body.global_position
	var ke := badan + Vector3.UP * 0.8 - mata
	var jarak := ke.length()
	if jarak > _jauh_pandang(p):
		return false
	var depan := Vector2(global_basis.z.x, global_basis.z.z)
	var sudut := absf(depan.angle_to(Vector2(ke.x, ke.z)))
	# tepat di atas kepalanya, arah mendatar tidak berarti apa-apa
	if Vector2(ke.x, ke.z).length() > 0.9 and sudut > (deg_to_rad(105.0) if tahap == Tahap.KEJAR or jarak < 1.7 else KERUCUT):
		return false
	var ruang := get_world_3d().direct_space_state
	for t: Vector3 in [p.camera_node.global_position, badan + Vector3.UP * 0.55]:
		var q := PhysicsRayQueryParameters3D.create(mata, t, Benda.LAPIS_DUNIA | Benda.LAPIS_BENDA, [Jelajah.ini.badan.get_rid()])
		if not ruang.intersect_ray(q):
			return true
	return false


# ===================== MENDENGAR =====================
## Berapa meter terasa jauhnya bunyi dari sini: naik turun lantai dan dinding meredamnya.
func _jauh_dengar(t: Vector3) -> float:
	var d := _datar(t, global_position) + absf(t.y - global_position.y) * 2.2
	var a := Jelajah.ini.ruang_di(global_position)
	var b := Jelajah.ini.ruang_di(t)
	if a.is_empty() != b.is_empty():
		d += 3.0
	elif not a.is_empty() and a["nama"] != b["nama"]:
		d += 1.6
	return d


func _on_bunyi(t: Vector3, keras: float) -> void:
	if _bunyi_sendiri or _buta > 0.0 or _damai or _pingsan > 0.0 or tahap in [Tahap.TANGKAP, Tahap.TANGGA, Tahap.BICARA, Tahap.ADEGAN] or not is_inside_tree():
		return
	if _maklum == 2:
		if keras < 9.0:
			return
		_maklum = 1                        # melempar batu atau memukul bedug: sudah bukan tamu lagi
	var jenis := NoiseManager.last_noise_kind
	var telinga := 1.0
	if tahap == Tahap.RUTIN and (_di_acara or acara().get("tenang", false)):
		telinga = acara()["telinga"]
	if not Alur.tahu("piring") and keras < 9.0:
		telinga *= 0.4                     # malam pertama ia belum curiga sama sekali
	var sisa := keras * telinga - _jauh_dengar(t)
	if sisa <= 0.0:
		return
	if jenis == "ketuk" and not Alur.tahu("pintu") and Jelajah.ini.ruang_rumah(global_position) != "":
		return                             # tamu yang mengetuk: ia datang membukakan, lihat bukakan()
	if tahap == Tahap.KEJAR:
		if not _melihat:
			_terakhir = t
			_hilang = minf(_hilang, LUPA * 0.5)
		return
	if jenis in ["langkah", "taruh", "lemari", "panjat", "tangga", "pintu"] and keras < 9.0:
		# suara kecil: baru dipedulikan kalau berulang atau sangat dekat
		deteksi = minf(deteksi + clampf(0.09 + sisa * 0.03, 0.09, 0.26), 0.8)
		if deteksi < CURIGA:
			return
	var ke := t
	var kunci := "m_siapa"
	if jenis in ["bedug", "lori", "telepon", "keran"]:
		kunci = "m_" + jenis
	elif jenis in ["batu", "lempar", "kaca", "ketuk"]:
		var asal := _pelempar()
		if asal != Vector3.INF:
			ke = asal + Vector3(randf_range(-2.0, 2.0), 0.0, randf_range(-2.0, 2.0))
			kunci = "m_lempar"
			_lemparan.clear()
	if tahap == Tahap.CARI:
		_titik.push_front(ke)
		_tunda = 0.0
		_tujuan = Vector3.INF
		_waktu_cari = maxf(_waktu_cari, 9.0)
		return
	_periksa(ke, kunci)


## Dipanggil pemain setiap kali ia melempar atau menembak.
func catat_lemparan(dari: Vector3) -> void:
	_lemparan.append([_jam, dari, false])


## Tiga lemparan terdengar dalam satu setengah menit: ia tidak lagi mendatangi batunya, tetapi yang
## melempar.
func _pelempar() -> Vector3:
	while not _lemparan.is_empty() and _jam - float(_lemparan[0][0]) > 90.0:
		_lemparan.pop_front()
	if _lemparan.is_empty():
		return Vector3.INF
	_lemparan[-1][2] = true
	return _lemparan[-1][1] if _lemparan.filter(func(l: Array) -> bool: return l[2]).size() >= 3 else Vector3.INF


# ===================== RUTIN =====================
func _rutin(delta: float) -> void:
	var a := acara()
	if Jelajah.ini.babak.sedang == "bus":     # malamnya belum dimulai
		_main("Diam")
		return
	if _di_acara:
		_sisa -= delta
		_kerjakan(a, delta)
		if _sisa <= 0.0 and (a["id"] == "lampu" or not Jelajah.ini.babak.bergumam()):
			_akhiri_henti()
		return
	if not a.get("tenang", false) and _maklum < 2 and Alur.tahu("pintu"):
		_tanda_heran()
	if tahap != Tahap.RUTIN:
		return
	_bawa_lentera(_perlu_lentera(a))
	var t: Vector3 = a["rute"][int(a.get("henti", 0))]
	if not _ke_titik(t, LAJU_JALAN, delta):
		return
	if _datar(global_position, t) > 2.2 or absf(global_position.y - t.y) > 1.3:
		_tersesat(t)
		return
	_di_acara = true
	_sisa = float(a["lama"]) * randf_range(0.9, 1.15)
	if a.get("berdiri", false):
		pass
	elif a.has("putar"):
		_tempelkan(t, a["putar"])
	elif a["id"] == "panen":
		_tempelkan(t, atan2(t.x - Jelajah.RUMAH.x, t.z - Jelajah.RUMAH.z))
	_mulai_acara()


func _perlu_lentera(a: Dictionary) -> bool:
	return (a.get("lentera", false) or not Jelajah.ini.listrik) and (_ruang == "" or not Jelajah.ini.listrik)


func _mulai_acara() -> void:
	var a := acara()
	if a.has("suara"):
		_bunyikan(a["suara"])
	if a.has("kunci"):
		_tampak_kunci(false)
		Jelajah.ini.gantung_kunci(a["kunci"])
		Bunyi.di(global_position + Vector3.UP, "kunci_gemerincing", -8.0, 20.0)
	else:
		_tampak_kunci(true)
	if not a.get("lentera", false):
		_bawa_lentera(false)
	_sudah_bicara = false
	_tunggu_meja = 0.0
	if a.has("mulai"):
		(a["mulai"] as Callable).call()
	if a["id"] == "lampu":
		var n := int(a.get("henti", 0)) + 1
		Jelajah.ini.babak.sapa(n)
		_sulut(Jelajah.ini.lampu["kamar_%d" % n][0])


## Hal kecil yang terjadi selama ia mengerjakan sesuatu.
func _kerjakan(a: Dictionary, delta: float) -> void:
	if a.get("berdiri", false):
		var q: Variant = a["putar"]
		var putar: float = q[int(a.get("henti", 0))] if q is Array else q
		_hadap(Vector3(sin(putar), 0, cos(putar)), 7.0, delta)
		if a["anim"] in ["Sulut", "Buka"] and _nama_anim == a["anim"] and not _anim.is_playing():
			return
	var bicara: bool = Jelajah.ini.babak.bergumam()
	_main({"Makan": "Duduk_Bicara", "Duduk": "Duduk_Bicara"}.get(a["anim"], a["anim"]) if bicara and a["id"] in ["makan", "kamar"] else a["anim"], 1.0)
	match a["id"]:
		"makan":
			_di_meja_makan(delta)
		"tidur":
			_dengkur -= delta
			if _dengkur <= 0.0 and _sisa < float(a["lama"]) * 0.93:
				_dengkur = 4.0
				Bunyi.di(global_position, "dengkur", -2.0, 30.0)
		"mandi":
			_dengkur -= delta
			if _dengkur <= 0.0:
				_dengkur = 3.5
				Bunyi.di(global_position + Vector3.UP, "siram", -3.0, 30.0)
		"besi":
			if _sisa < 4.0 and _sisa + delta >= 4.0:
				Bunyi.di(global_position + Vector3.UP, "kertas", 0.0, 20.0, 0.8)
		"panen":
			_dengkur -= delta
			if _dengkur <= 0.0:
				_dengkur = 6.0
				Bunyi.di(global_position + Vector3.UP * 2.0, "tusuk", -4.0, 40.0, 0.8)


## Makan malam: ia menceritakan kabar satu keluarga ke kursi yang kosong. Pada malam pertama ia menunggu
## sampai pemain cukup dekat untuk mendengarnya.
func _di_meja_makan(delta: float) -> void:
	if _sudah_bicara:
		return
	_tunggu_meja += delta
	var n := Jelajah.ini.babak.kursi()
	var dekat := global_position.distance_to(Jelajah.ini.badan.global_position) < 14.0
	if n == "":
		_sudah_bicara = true
	elif _tunggu_meja > (3.5 if dekat else (240.0 if n == "sarman" else 22.0)):
		_sudah_bicara = true
		Jelajah.ini.babak.bicara_di_meja()
	_sisa = maxf(_sisa, 2.0)


func _akhiri_henti() -> void:
	var a := acara()
	_di_acara = false
	_tujuan = Vector3.INF
	_bunyikan("")
	if a.has("kunci"):
		Jelajah.ini.gantung_kunci("")
		_tampak_kunci(true)
	a["henti"] = int(a.get("henti", 0)) + 1
	if int(a["henti"]) < (a["rute"] as Array).size():
		return
	a["henti"] = 0
	if not _tugas.is_empty():
		_tugas.pop_front()
		if a.has("selesai"):
			(a["selesai"] as Callable).call()
		return
	if Alur.tahu("piring"):
		_ke = (_ke + 1) % _acara.size()
	else:                                  # sampai pemain mendengarnya di meja makan, malamnya berputar di sekitar dapur
		_ke = _nomor_acara({"masak": "makan", "makan": "duduk"}.get(a["id"], "masak"))
	if _acara[_ke]["id"] == "tulis":
		_acara[_ke] = _acara_tulis()
	if _ke == 0:
		_heran.clear()
	if a.has("kunci") and _kunci_hilang:
		_kunci_hilang = false
		_mulai_cari_kunci()


## Berhenti di tengah acara karena ada yang lebih penting. Acaranya diulang dari awal nanti.
func _tinggalkan_acara() -> void:
	if _di_acara:
		_di_acara = false
		_bunyikan("")
		Jelajah.ini.babak.hentikan_gumam()
		if acara().has("kunci"):
			Jelajah.ini.gantung_kunci("")
			_tampak_kunci(true)
			if _kunci_hilang:
				_kata("m_kunci", 0.0)
	_tujuan = Vector3.INF


func _bunyikan(nama: String) -> void:
	if nama == _nama_suara:
		return
	_nama_suara = nama
	if nama == "":
		_suara.stop()
		return
	_suara.stream = Bunyi.ambil(nama)
	_suara.volume_db = BUNYI_ACARA.get(nama, -4.0)
	_suara.play()


func _kembali_rutin() -> void:
	tahap = Tahap.RUTIN
	_tujuan = Vector3.INF
	_titik.clear()
	_sembunyi.clear()
	_mencari_kunci = false
	_ke_genset = false
	_tahu_tempat = null
	_lama_kejar = 0.0
	_menegur = false
	deteksi = minf(deteksi, 0.2)
	# sandalnya dipungut lagi
	_sandal = 2
	if _mesh_sandal:
		_mesh_sandal.visible = true
	# gensetnya masih mati: niatnya semula dilanjutkan
	if not Jelajah.ini.listrik and _gelap <= 0.0:
		_gelap = NAFAS_LISTRIK * 0.5


# ===================== MEMERIKSA =====================
func _periksa(t: Vector3, kunci: String = "m_siapa") -> void:
	if tahap in [Tahap.KEJAR, Tahap.TANGKAP, Tahap.TANGGA, Tahap.BICARA, Tahap.ADEGAN]:
		return
	var baru := tahap != Tahap.PERIKSA
	var tidur := sedang() == "tidur"
	_tinggalkan_acara()
	tahap = Tahap.PERIKSA
	var dekat := NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, DEPAN_GARDU if Jelajah.ini.di_gardu(t) else _luar_pabrik(t))
	_titik = [dekat, _acak_sekitar(dekat, 2.5, 5.0)]
	_anim_tunda = ""
	_tunda = (1.4 if tidur else 0.7) if baru else 0.15
	_terakhir = t
	if baru:
		Bunyi.ui("curiga", -7.0)
		_kata(kunci)


func _memeriksa(delta: float) -> void:
	_bawa_lentera(_ruang == "" or not Jelajah.ini.listrik)
	if _tunda > 0.0:
		_tunda -= delta
		if not _tempel:
			_hadap(_terakhir - global_position, 5.0, delta)
		if _anim_tunda != "":
			_main(_anim_tunda)
			if _tunda <= 0.0:
				_anim_tunda = ""
		else:
			_main("Celingak" if _ada_di_titik() else "Diam", 1.2)
		return
	if _titik.is_empty():
		if _ke_genset:
			_ke_genset = false
		var kaki := Jelajah.ini.badan.global_position
		if not _menegur:
			_kata("m_gardu" if Jelajah.ini.di_gardu(kaki) and _datar(kaki, global_position) < 9.0 else "m_angin", 3.0)
		_kembali_rutin()
		return
	if _ke_titik(_titik[0], LAJU_PERIKSA, delta):
		_titik.pop_front()
		_tujuan = Vector3.INF
		_tunda = 3.4 if _titik.size() > 0 else 2.4
		if _ke_genset and _datar(global_position, Halaman.LETAK["genset"]) < 5.0:
			_hidupkan_genset()


func _ada_di_titik() -> bool:
	return _tujuan == Vector3.INF


func _acak_sekitar(t: Vector3, dari: float, sampai: float) -> Vector3:
	var peta := get_world_3d().navigation_map
	for i in 8:
		var a := randf() * TAU
		var c := NavigationServer3D.map_get_closest_point(peta, t + Vector3(cos(a), 0, sin(a)) * randf_range(dari, sampai))
		if absf(c.y - t.y) < 0.6 and _datar(c, t) > dari * 0.5 and not _di_pabrik(c):
			return c
	return t


# ===================== TELEPON DAN PABRIK =====================
## Sedang berjalan untuk memeriksa tempat ini.
func mendatangi(t: Vector3) -> bool:
	return tahap == Tahap.PERIKSA and not _titik.is_empty() and _datar(_titik[0], t) < 3.0


## Ia sampai di telepon yang berdering, mengangkatnya, dan tidak ada siapa-siapa.
func angkat_telepon(t: Vector3) -> bool:
	if tahap not in [Tahap.RUTIN, Tahap.PERIKSA] or _tempel:
		return false
	_tinggalkan_acara()
	tahap = Tahap.PERIKSA
	_titik.clear()
	_terakhir = t
	_tunda = 5.0
	_anim_tunda = "Telepon"
	_kata("m_telepon_kosong", 0.0)
	return true


func _di_pabrik(t: Vector3) -> bool:
	var r := Jelajah.ini.ruang_di(t)
	return not r.is_empty() and r["bangunan"] == "pabrik"


## Sejak malam itu ia tidak pernah masuk ke pabrik lagi. Paling jauh ia berdiri di depan gerbangnya.
func _luar_pabrik(t: Vector3) -> Vector3:
	if not _di_pabrik(t):
		return t
	var a: Vector3 = Halaman.LETAK["pabrik"]
	return Medan.di(a.x + DEPAN_PABRIK.x, a.z + DEPAN_PABRIK.z)


## Pemain lari ke dalam pabrik: ia menunggu di luar, memanggil, lalu pulang.
func _sampai_gerbang(kaki: Vector3, delta: float) -> void:
	_tahu_tempat = null
	if not _ke_titik(_luar_pabrik(Halaman.LETAK["pabrik"] + Vector3(0, 0.3, 0)), LAJU_KEJAR if _lama_kejar < LELAH else LAJU_LELAH, delta):
		return
	_hadap(kaki - global_position, 6.0, delta)
	_main("Diam")
	if _di_depan == 0.0:
		_kata("m_pabrik", 0.0)
	_di_depan += delta
	if _di_depan > 9.0:
		_di_depan = 0.0
		_buta = 5.0
		deteksi = 0.0
		_kembali_rutin()


# ===================== YANG IA PERHATIKAN =====================
## Pintu yang dibiarkan terbuka oleh pemain ditutupnya, lalu ia melihat-lihat.
func _tanda_heran() -> void:
	for id: String in Jelajah.ini.pintu:
		var d: Pintu = Jelajah.ini.pintu[id]
		if not (d.oleh_pemain and d.terbuka and d.milik_rumah) or absf(d.global_position.y - global_position.y) > 1.2:
			continue
		if _datar(d.global_position, global_position) > 5.0 or not _tampak_titik(d.titik()):
			continue
		d.oleh_pemain = false
		if not _sudah_dicatat(d):
			_pintu_lewat.append([d, signf(d.to_local(global_position).z), d.kunci != "" and not Jelajah.ini.data["buka"].has(id)])
		if _heran.has(id) or _damai:
			continue
		_heran[id] = true
		_periksa(d.global_position, "m_pintu")
		return


func _tampak_titik(t: Vector3) -> bool:
	var mata := global_position + Vector3.UP * MATA
	var ke := t - mata
	if absf(Vector2(global_basis.z.x, global_basis.z.z).angle_to(Vector2(ke.x, ke.z))) > KERUCUT:
		return false
	var k := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(mata, t, Benda.LAPIS_DUNIA, [Jelajah.ini.badan.get_rid()]))
	return k.is_empty() or (k["position"] as Vector3).distance_to(t) < 0.6


## Dipanggil Jelajah saat pemain mengambil kunci besar dari kaitnya.
func kunci_hilang() -> void:
	_kunci_hilang = true


func _mulai_cari_kunci() -> void:
	if _damai:
		return
	_kata("m_kunci", 0.0)
	Jelajah.ini.hud.kabar(Cerita.t("k_kunci_dicari"), 3.0)
	tahap = Tahap.CARI
	_mencari_kunci = true
	_waktu_cari = 40.0
	_tunda = 1.0
	_titik = []
	for r in Jelajah.ini.ruang:
		if r["bangunan"] == "rumah" and absf(float(r["y"]) - global_position.y) < 0.8 and r["nama"] not in ["beranda", "tangga_bawah", "bawah"]:
			var k: Rect2 = r["kotak"]
			_titik.append(NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, Vector3(k.get_center().x, r["y"], k.get_center().y)))
	_titik.shuffle()


func listrik_berubah(hidup: bool) -> void:
	_gelap = -1.0 if hidup else NAFAS_LISTRIK


func _hidupkan_genset() -> void:
	_ke_genset = false
	_bunyi_sendiri = true
	Jelajah.ini.genset.atur(true, false)
	_bunyi_sendiri = false
	_main("Buka", 0.8)
	_titik.clear()
	_tunda = 2.0


func _atur_lampu(delta: float) -> void:
	var j := Jelajah.ini
	if _gelap > 0.0 and tahap == Tahap.RUTIN and not _damai:
		_gelap -= delta * (0.45 if sedang() == "tidur" else 1.0)
		if _gelap <= 0.0:
			_gelap = -1.0
			_tinggalkan_acara()
			_ke_genset = true
			tahap = Tahap.PERIKSA
			var g: Vector3 = Halaman.LETAK["genset"]
			_titik = [NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, g + Vector3(0.5, 0.12, 0.35))]
			_tunda = 1.0
			_terakhir = g
			_kata("m_genset", 0.0)
	_waktu_lampu -= delta
	if _waktu_lampu > 0.0:
		return
	_waktu_lampu = 0.3
	_atur_bayangan()
	var kini := j.ruang_rumah(global_position)
	if kini != _ruang:
		_ruang = kini
		if kini != "" and j.lampu.has(kini) and not (j.lampu[kini] as Array).is_empty() and not (j.lampu[kini][0] as LampuRumah).nyala and sedang() != "tidur":
			Bunyi.di(global_position + Vector3.UP, "saklar", -14.0, 14.0)
	var ribut := tahap != Tahap.RUTIN
	for nama: String in j.lampu:
		if nama.begins_with("kamar_"):         # lampu minyak di barak, disulut satu per satu
			continue
		var ya := false
		if nama == "halaman":
			ya = true
		elif sedang() == "tidur":
			ya = false
		elif nama == _ruang or (nama == "aula" and _ruang == "lorong"):
			ya = true
		elif ribut:
			ya = (j.lampu[nama] as Array).size() > 0 and (j.lampu[nama][0] as LampuRumah).nyala
		else:
			ya = nama in acara()["lampu"] or (nama == "aula" and not _di_acara)
		for l: LampuRumah in j.lampu[nama]:
			l.atur(ya)


# ===================== MENGEJAR =====================
func _mulai_kejar() -> void:
	if tahap in [Tahap.KEJAR, Tahap.TANGKAP, Tahap.TANGGA, Tahap.BICARA, Tahap.ADEGAN]:
		return
	if _maklum > 0:
		_tegur()
		return
	_tinggalkan_acara()
	tahap = Tahap.KEJAR
	deteksi = 1.0
	_lama_kejar = 0.0
	_hilang = 0.0
	_tahu_tempat = null
	_buntu = 0.0
	_jeda_sandal = maxf(_jeda_sandal, 2.2)
	_tujuan = Vector3.INF
	_kata_lalu = -99.0
	_kata("m_kejar", 0.0)
	Bunyi.di(global_position + Vector3.UP * 1.5, "teriak", -9.0, 60.0, 0.72)


func _mengejar(delta: float) -> void:
	var j := Jelajah.ini
	var p := j.pemain
	_lama_kejar += delta
	_bawa_lentera(not j.listrik)
	if _lama_kejar < KAGET and _datar(global_position, j.badan.global_position) > JANGKAU:
		if not _tempel:
			_hadap(_terakhir - global_position, 9.0, delta)
			_main("Diam", 1.0)
		return
	if _melempar >= 0.0:
		_lempar_sandal(delta)
		return
	var kaki := j.badan.global_position
	if j.di_gardu(kaki):
		_sampai_gardu(kaki, delta)
		return
	if _di_pabrik(kaki if _melihat else _terakhir):
		if _melihat and _datar(global_position, kaki) < JANGKAU and absf(global_position.y - kaki.y) < 1.1:
			_tangkap()
		else:
			_sampai_gerbang(kaki, delta)
		return
	_di_depan = 0.0
	if _tahu_tempat != null:
		# ia melihat tempatnya: dibuka
		if p.semak != _tahu_tempat:
			_tahu_tempat = null
		else:
			_terakhir = _depan_tempat(_tahu_tempat)
			if _datar(global_position, _terakhir) < 0.9 and absf(global_position.y - _terakhir.y) < 1.2:
				_temukan(_tahu_tempat)
				return
	var tuju := _terakhir
	if _melihat:
		tuju = kaki
		if _datar(global_position, kaki) < JANGKAU and absf(global_position.y - kaki.y) < 1.1:
			_tangkap()
			return
	elif _hilang < 1.0 and _tahu_tempat == null:
		tuju = _terakhir + _arah_lari.limit_length(7.0) * _hilang
	var laju := LAJU_KEJAR if _lama_kejar < LELAH else LAJU_LELAH
	laju *= clampf(0.35 + (_lama_kejar - KAGET) / ANCANG * 0.65, 0.35, 1.0)
	var sampai := _ke_titik(tuju, laju, delta, 0.22)
	# pemain di tempat yang tidak bisa ia capai
	if sampai and _melihat:
		_hadap(kaki - global_position, 9.0, delta)
		_main("Celingak", 1.0)
		_buntu += delta
		if _buntu > 1.5:
			_kata("m_turun", 7.0)
		# diminta turun tidak mau: petinya ditendang, atau sandalnya yang bicara
		if _buntu > 3.0 and _tendang_pijakan(kaki):
			return
		if _buntu > 4.0 and _sandal > 0 and _jeda_sandal <= 0.0:
			_melempar = 0.0
			return
		if _buntu > 26.0:
			_kata("m_jatuh", 0.0)
			_kebal = 10.0
			_buta = 7.0
			_kembali_rutin()
			return
	elif not sampai:
		_buntu = maxf(_buntu - delta * 0.5, 0.0)
	if _melihat and _sandal > 0 and _jeda_sandal <= 0.0 and _lama_kejar > 1.2:
		var d := _datar(global_position, kaki)
		if d > 4.5 and d < 10.0:
			_melempar = 0.0
			return
	if _hilang > LUPA and _tahu_tempat == null and (sampai or _hilang > 5.5):
		_mulai_cari()


## Tumpukan di bawah kaki pemain, kalau terjangkau.
func _tendang_pijakan(kaki: Vector3) -> bool:
	for a in get_tree().get_nodes_in_group("angkat"):
		var b := a as Angkat
		if b.dibawa or b.global_position.y > kaki.y or absf(b.global_position.y - global_position.y) > 0.6 \
				or _datar(b.global_position, kaki) > 0.8 or _datar(b.global_position, global_position) > 1.5:
			continue
		var ke := b.global_position - global_position
		ke.y = 0.0
		_hadap(ke, 20.0, 0.1)
		b.lepas((ke.normalized() if ke.length() > 0.1 else global_basis.z) * 4.2 + Vector3.UP * 1.0, true)
		Bunyi.di(b.global_position, "taruh", 0.0, 40.0, 0.7)
		_buntu = 1.6
		return true
	return false


## Pemain lari pulang ke gardu. Lebih dari itu tidak ia minta: ia berhenti di depannya, lalu kembali.
func _sampai_gardu(kaki: Vector3, delta: float) -> void:
	_terakhir = kaki
	_hilang = 0.0
	_tahu_tempat = null
	if not _ke_titik(DEPAN_GARDU, LAJU_PERIKSA, delta):
		return
	_hadap(kaki - global_position, 6.0, delta)
	_main("Diam")
	if _di_depan == 0.0:
		_kata("m_gardu", 0.0)
	_di_depan += delta
	if _di_depan > 3.2:
		_di_depan = 0.0
		_buta = 9.0
		deteksi = 0.0
		_kembali_rutin()


func _depan_tempat(s: Node3D) -> Vector3:
	var peta := get_world_3d().navigation_map
	var c := s.global_position
	if s is Sembunyi and not (s as Sembunyi).kolong:
		c += s.global_basis.z * 0.75
	return NavigationServer3D.map_get_closest_point(peta, c)


## Dipanggil pemain begitu ia masuk ke tempat sembunyi.
func pemain_sembunyi(s: Node3D) -> void:
	if tahap == Tahap.KEJAR and _hilang < 0.7:
		_tahu_tempat = s


static func id_tempat(s: Node3D) -> String:
	return (s as Sembunyi).id if s is Sembunyi else str(s.get_meta("id", ""))


func _temukan(s: Node3D) -> void:
	Jelajah.ini.data["kenal"][id_tempat(s)] = true
	if s is Sembunyi:
		(s as Sembunyi).tampak(false)
		Bunyi.di(global_position, "pintu_buka", -4.0, 20.0, 1.2)
	_tangkap()


# ===================== SANDAL =====================
func _lempar_sandal(delta: float) -> void:
	var lalu := _melempar
	_melempar += delta
	var kaki := Jelajah.ini.badan.global_position
	_hadap(kaki - global_position, 12.0, delta)
	_main("Lempar", 1.1)
	if lalu < 0.38 and _melempar >= 0.38:
		_sandal -= 1
		_jeda_sandal = 4.5
		var asal := global_position + Vector3.UP * 1.55 + global_basis.z * 0.4
		var sasaran := kaki + Vector3.UP * 0.9
		var lama := asal.distance_to(sasaran) / SandalTerbang.LAJU
		sasaran += Jelajah.ini.badan.velocity * lama * 0.7
		var s := SandalTerbang.new()
		Jelajah.ini.add_child(s)
		s.global_position = asal
		s.laju = (sasaran - asal) / lama + Vector3.UP * SandalTerbang.BERAT * lama * 0.5
		s.reset_physics_interpolation()
		Bunyi.di(asal, "semak", -4.0, 24.0, 1.6)
		if _mesh_sandal and _sandal <= 0:
			_mesh_sandal.visible = false
	if _melempar > 0.62:
		_melempar = -1.0
		_nama_anim = ""


## Sandal jepit yang sedang terbang. Bisa dihindari dengan bergeser.
class SandalTerbang extends Node3D:
	const LAJU := 12.5
	const BERAT := 9.0
	var laju := Vector3.ZERO
	var _umur := 0.0
	var _diam := false

	func _ready() -> void:
		var m := Aset.buat("Sandal")
		add_child(m)
		m.scale = Vector3.ONE * 1.25

	func _physics_process(delta: float) -> void:
		_umur += delta
		if _umur > 9.0:
			queue_free()
		if _diam:
			return
		var p := global_position
		laju.y -= BERAT * delta
		var ke := p + laju * delta
		var badan := Jelajah.ini.badan
		var tengah := badan.global_position + Vector3.UP * clampf(ke.y - badan.global_position.y, 0.2, 1.5)
		if tengah.distance_to(ke) < 0.46 and Jelajah.ini.pemain.semak == null:
			Jelajah.ini.pemain.kena_sandal(laju)
			_jatuh(ke)
			return
		var k := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p, ke, Benda.LAPIS_PADAT, [badan.get_rid()]))
		if k:
			Bunyi.di(k["position"], "sandal", -5.0, 24.0)
			_jatuh(k["position"])
			return
		global_position = ke
		rotation.x += delta * 13.0
		rotation.z += delta * 5.0

	func _jatuh(t: Vector3) -> void:
		_diam = true
		var k := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(t + Vector3.UP * 0.1, t + Vector3.DOWN * 3.0, Benda.LAPIS_DUNIA, [Jelajah.ini.badan.get_rid()]))
		global_position = (k["position"] as Vector3) if k else t
		rotation = Vector3(0, randf() * TAU, 0)
		reset_physics_interpolation()


# ===================== MENCARI =====================
func _mulai_cari() -> void:
	tahap = Tahap.CARI
	_waktu_cari = LAMA_CARI
	_mencari_kunci = false
	_tunda = 0.6
	_tujuan = Vector3.INF
	var maju := _arah_lari
	maju.y = 0.0
	var pusat := _luar_pabrik(_terakhir + maju.limit_length(4.0))
	_titik = [NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, pusat)]
	for i in 3:
		_titik.append(_acak_sekitar(pusat, 3.0, 8.5))
	# tempat sembunyi yang sudah ia kenal, dan satu tebakan di dekat situ
	_sembunyi.clear()
	var dekat: Array = []
	for g: String in ["tempat_sembunyi", "hiding_bush"]:
		for s in get_tree().get_nodes_in_group(g):
			var n := s as Node3D
			if absf(n.global_position.y - _terakhir.y) > 1.2 or _datar(n.global_position, _terakhir) > 11.0:
				continue
			if Jelajah.ini.data["kenal"].has(id_tempat(n)):
				_sembunyi.append(n)
			else:
				dekat.append(n)
	if _sembunyi.is_empty() and not dekat.is_empty() and randf() < 0.3:
		_sembunyi.append(dekat[randi() % dekat.size()])
	_kata("m_hilang", 2.0)
	Bunyi.ui("curiga", -9.0, 0.8)


func _mencari(delta: float) -> void:
	_waktu_cari -= delta
	_bawa_lentera(_ruang == "" or not Jelajah.ini.listrik)
	if _tunda > 0.0:
		_tunda -= delta
		_main("Celingak", 1.35)
		return
	if not _sembunyi.is_empty():
		var s := _sembunyi[0]
		if _ke_titik(_depan_tempat(s), LAJU_PERIKSA, delta):
			_sembunyi.pop_front()
			_tujuan = Vector3.INF
			_tunda = 1.5
			_main("Buka", 1.0)
			if s is Sembunyi:
				(s as Sembunyi)._kibas()
			else:
				Bunyi.di(s.global_position, "semak", -2.0, 26.0)
			if Jelajah.ini.pemain.semak == s:
				_temukan(s)
		return
	if _waktu_cari <= 0.0 or _titik.is_empty():
		_kata("m_angin" if not _mencari_kunci else "m_hilang", 4.0)
		_kembali_rutin()
		return
	if _ke_titik(_titik[0], LAJU_PERIKSA, delta):
		_titik.pop_front()
		_tujuan = Vector3.INF
		_tunda = 1.9


# ===================== KENA KETAPEL ATAU LEMPARAN =====================
func kena_batu(lama: float = 1.7) -> void:
	if tahap in [Tahap.TANGKAP, Tahap.TANGGA, Tahap.BICARA, Tahap.ADEGAN] or _kebal > 0.0:
		return
	_kebal = 5.0 + lama
	_pingsan = lama if tahap == Tahap.KEJAR else lama * 0.65
	_terakhir = Jelajah.ini.badan.global_position
	if tahap != Tahap.KEJAR:
		_tinggalkan_acara()
	_maklum = 0
	Bunyi.di(global_position + Vector3.UP * 1.5, "teriak", -6.0, 50.0, 0.8)
	_kata("m_batu", 0.0)


# ===================== MENANGKAP =====================
func _tangkap() -> void:
	var j := Jelajah.ini
	if tahap == Tahap.TANGKAP or j.badan.tertangkap or j.selesai or _pemain_terpaku():
		return
	tahap = Tahap.TANGKAP
	_bunyikan("")
	if _tw and _tw.is_valid():
		_tw.kill()
	var kaki := j.badan.global_position
	var ke := kaki - global_position
	ke.y = 0.0
	if ke.length() < 0.05:
		ke = Vector3.FORWARD
	# berdiri tepat di depan mata pemain
	var y := global_position.y
	_model.position.x = 0.0
	global_position = Vector3(kaki.x, y, kaki.z) - ke.normalized() * 1.02
	global_position.y = lerpf(y, kaki.y, 0.5) if absf(y - kaki.y) < 0.6 else y
	rotation.y = atan2(ke.x, ke.z)
	reset_physics_interpolation()
	if _mesh_sandal:
		_mesh_sandal.visible = true
	_nama_anim = ""
	_main("Tangkap", 1.0)
	for o in get_tree().get_nodes_in_group("horror_overlay"):
		(o as HorrorOverlay).tangkap()
	j.badan.face_threat(global_position + Vector3.UP * 1.6)
	j.badan.catch("mandor", {})


# ===================== SETELAH RUANG BAWAH TANAH TERBUKA =====================
## Begitu pemain turun ke sana, tidak ada lagi yang bisa ia sembunyikan. Ia berdiri di kaki tangga,
## dan sejak malam itu tidak mengejar lagi.
func _cek_bawah() -> void:
	var j := Jelajah.ini
	if tahap == Tahap.TANGGA or j.besi == null or not j.besi.terbuka:
		return
	if j.ruang_rumah(j.badan.global_position) != "bawah":
		return
	if not _damai:
		_damai = true
		j.catat_buka("bawah")
	_tinggalkan_acara()
	deteksi = 0.0
	tahap = Tahap.TANGGA
	_sisa = 0.0


func _di_tangga(delta: float) -> void:
	var kaki := Jelajah.RUMAH + KAKI_TANGGA
	var badan := Jelajah.ini.badan.global_position
	if _minggir:
		# pemain mau lewat: ia duduk di kursi di antara foto-foto itu
		_bawa_lentera(not _tempel)
		if _tempel:
			_main("Duduk_Bicara" if _gaya == "Bicara" else "Duduk")
		elif _ke_titik(Jelajah.RUMAH + Vector3(-2.7, Denah.L0, 4.6), LAJU_JALAN, delta):
			_tempelkan(Jelajah.RUMAH + Vector3(-2.7, Denah.L0, 4.6), PI)
		return
	_bawa_lentera(true)
	if _ke_titik(kaki, LAJU_JALAN, delta):
		_main(_gaya)
		_hadap(badan - global_position, 3.0, delta)
		_minggir = _datar(badan, global_position) < 1.9


func taruh_di(t: Vector3, putar: float, gerak: String) -> void:
	global_position = t
	rotation.y = putar
	reset_physics_interpolation()
	_nama_anim = ""
	_gaya = gerak
	_adegan_ke = Vector3.INF
	_main(gerak)


## Tanpa lentera dan tanpa kunci di sabuknya.
func gaya_akhir(polos: bool) -> void:
	_bunyikan("")
	_bawa_lentera(false)
	if _mesh_kunci:
		_mesh_kunci.visible = not polos
