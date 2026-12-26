class_name Babak
extends Node
## Yang menjalankan ceritanya di malam biasa: siapa bertemu siapa, apa yang digumamkan mandor dan apakah
## pemain mendengarnya, dan kapan sebuah kenangan dimulai. Sampai mana ceritanya dihitung Alur.gd.

const DENGAR := 11.0                   # sejauh ini gumamannya terbaca
const SAMAR := 1.65                    # kali DENGAR: sampai sini hanya kedengaran ada yang bicara
const HALTE := Vector3(12.5, 0.05, 20)
## Kertas yang memajukan ceritanya begitu ditutup.
const KERTAS_FAKTA := {
	"ketikan": "surat", "daftar_kamar": "nomor", "surat_asli": "kamar", "log_ketel": "log", "surat_perusahaan": "perusahaan",
	"surat_ibu": "ibu", "slip_tukar": "slip", "surat_endang": "endang",
}

var sedang := ""                       # adegan yang sedang berjalan: bus, temu, ketik, gerbang, tangga, kenangan

var j: Jelajah
var _g: Dictionary = {}                # gumaman yang sedang berjalan
var _sudah: Dictionary = {}            # kunci gumaman -> {nomor kalimat yang didengar: true}
var _cek := 0.0
var _suku := 0.0
var _diketuk := false
var _nanti: Array[String] = []         # kertas atau barang yang masih terbuka di layar


func mulai() -> void:
	j = Jelajah.ini
	var k := Jelajah.dari_kenangan
	Jelajah.dari_kenangan = ""
	if not Alur.tahu("bus"):
		_turun_dari_bus()
	elif Naskah.CAKAP.has(k + "_sesudah"):
		_sesudah_kenangan(k + "_sesudah")


func _sesudah_kenangan(kunci: String) -> void:
	await _sampai_layar_bersih()
	await get_tree().create_timer(0.9, false).timeout
	if is_inside_tree() and not j.selesai:
		await j.hud.cakap.mainkan(Naskah.CAKAP[kunci], {}, {"bebas": true})


func _process(delta: float) -> void:
	if j == null or j.mandor == null or j.selesai:
		return
	while not _nanti.is_empty():
		_sesudah(_nanti.pop_front())
	if not _g.is_empty():
		_jalankan_gumam(delta)
	_cek -= delta
	if _cek > 0.0:
		return
	_cek = 0.2
	if sedang == "":
		_cek_temu()
		_cek_sms()


# ===================== TURUN DARI BUS =====================
## Bus dengan sopir, lampu dalam, dan mesin yang hidup, menghadap ke timur. {bus, pintu, supir, mesin}
static func buat_bus(induk: Node3D) -> Dictionary:
	var bus := Aset.buat("Bus")
	induk.add_child(bus)
	bus.rotation.y = PI * 0.5
	var supir := Tokoh.buat("supir")
	bus.add_child(supir)
	supir.position = Vector3(-0.58, 0.62, 1.72)
	supir.main("Nyetir")
	var lampu := OmniLight3D.new()
	lampu.light_color = LampuRumah.HANGAT
	lampu.light_energy = 1.3
	lampu.omni_range = 5.0
	bus.add_child(lampu)
	lampu.position = Vector3(0, 2.0, 1.2)
	var mesin := AudioStreamPlayer3D.new()
	mesin.stream = Bunyi.ambil("mesin")
	mesin.bus = "SFX"
	mesin.volume_db = -9.0
	mesin.unit_size = 7.0
	mesin.max_distance = 90.0
	mesin.finished.connect(mesin.play)
	bus.add_child(mesin)
	mesin.play()
	return {"bus": bus, "pintu": Aset.bagian(bus, "Pintu"), "supir": supir, "mesin": mesin}


## Bus berhenti di halte dengan pintu terbuka. Sesudah percakapannya ia pergi, dan di kejauhan jendela
## barak mulai menyala satu per satu.
func _turun_dari_bus() -> void:
	sedang = "bus"
	var tempat := Medan.di(HALTE.x - 1.2, 24.3)
	var b := buat_bus(j)
	var bus: Node3D = b["bus"]
	var pintu: Node3D = b["pintu"]
	var supir: Tokoh = b["supir"]
	var mesin: AudioStreamPlayer3D = b["mesin"]
	bus.position = tempat
	if pintu:
		pintu.rotation.y = deg_to_rad(-168.0)
	supir.perhatikan()
	var depan_pintu := tempat + Vector3(1.55, 0, -2.6)
	j.badan.global_position = Medan.di(depan_pintu.x, depan_pintu.z, 0.05)
	j.badan.rotation.y = PI
	j.pemain.setelah_dipindah()
	await _sampai_layar_bersih()
	if not is_inside_tree():
		return
	j.pemain.lock_input(true)
	await j.hud.cakap.mainkan(Naskah.CAKAP["bus"], {"supir": supir}, {"kunci": false})
	if not is_inside_tree():
		return
	# pintunya menutup, lalu tancap gas
	Bunyi.di(tempat + Vector3(2.3, 1.4, -1.1), "pintu_bus", -3.0, 40.0)
	var tw := create_tween()
	if pintu:
		tw.tween_property(pintu, "rotation:y", 0.0, 0.9).set_trans(Tween.TRANS_SINE)
	await tw.finished
	j.pemain.lock_input(false)
	tw = create_tween().set_parallel()
	tw.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(bus, "position:x", 78.0, 11.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(mesin, "pitch_scale", 1.7, 5.0)
	tw.chain().tween_callback(bus.queue_free)
	await get_tree().create_timer(3.2, false).timeout
	if not is_inside_tree():
		return
	await j.hud.cakap.mainkan(Naskah.CAKAP["bus_pergi"])
	sedang = ""
	Alur.catat("bus")


## Menunggu sampai tidak ada kartu atau kertas di layar.
func _sampai_layar_bersih() -> void:
	await get_tree().process_frame
	while is_inside_tree() and j.hud.menutupi():
		await get_tree().process_frame


# ===================== SMS =====================
func _cek_sms() -> void:
	if j.hud.cakap.berjalan or j.mandor.mencari() or (j.akhir != null and not j.akhir.tahap() in ["cari", "lampu"]) or Hp.masuk() == "":
		return
	j.data["hp_baru"] = true
	Bunyi.ui("sms", -7.0)
	j.hud.kabar(Cerita.t("k_sms") % Settings.nama_tombol("task_list"), 5.0)
	j._nanti_simpan()


# ===================== BERTEMU MANDOR =====================
func _cek_temu() -> void:
	if Alur.tahu("pintu"):
		return
	var m := j.mandor
	if m.global_position.distance_to(j.badan.global_position) < (4.2 if _diketuk else 7.0) and m.tampak_pemain():
		_temu()


## Pemain mengetuk pintu rumahnya. Selama belum kenal ia datang membukakan; sesudahnya ia datang memeriksa.
func diketuk(pintu: Pintu) -> void:
	Bunyi.di(pintu.titik(), "taruh", 2.0, 40.0, 1.5)
	get_tree().create_timer(0.26, false).timeout.connect(func() -> void: Bunyi.di(pintu.titik(), "taruh", 2.0, 40.0, 1.45))
	get_tree().create_timer(0.52, false).timeout.connect(func() -> void: Bunyi.di(pintu.titik(), "taruh", 1.0, 40.0, 1.55))
	NoiseManager.emit_noise(pintu.global_position, 20.0, "ketuk")
	j.catat_jejak("ketuk", pintu.id)
	if not Alur.tahu("pintu"):
		_diketuk = true
		j.mandor.bukakan(pintu)


func _temu() -> void:
	sedang = "temu"
	var m := j.mandor
	hentikan_gumam()
	m.diajak_bicara(true)
	var ruang := j.ruang_rumah(j.badan.global_position)
	var cara := "temu_luar"
	if _diketuk:
		cara = "temu_pintu"
	elif ruang != "" and ruang != "beranda":
		cara = "temu_dalam"
	await j.hud.cakap.mainkan(Naskah.CAKAP[cara] + Naskah.CAKAP["temu"], {"mandor": m}, {"kunci": false})
	if not is_inside_tree():
		return
	# ia berbalik dan pergi; selama pemain berpikir ia sudah berjalan
	j.hud.bicara(true)
	Alur.catat("pintu")
	m.lepas_tamu()
	await get_tree().create_timer(1.2, false).timeout
	if not is_inside_tree():
		return
	await j.hud.cakap.mainkan(Naskah.CAKAP["temu_selesai"], {}, {"bebas": true})
	sedang = ""


# ===================== GUMAMAN =====================
## Mandor bicara sendiri, kalimat demi kalimat. baris: dari Naskah.GUMAM. sesudah: func(didengar: Dictionary).
func gumam(kunci: String, baris: Array, sesudah: Callable = Callable(), jauh: float = DENGAR, pelaku: Dictionary = {}) -> void:
	_g = {"kunci": kunci, "baris": baris, "i": -1, "sisa": 0.9, "jauh": jauh, "sesudah": sesudah, "pelaku": pelaku, "samar": false}
	if not _sudah.has(kunci):
		_sudah[kunci] = {}


func bergumam() -> bool:
	return not _g.is_empty()


func hentikan_gumam() -> void:
	_g = {}


## Yang sedang bicara: baris dengan tiga kolom menyebut orangnya, sisanya mandor sendiri.
func _yang_bicara(b: Array) -> Node3D:
	if b.size() > 2 and b[2] is String:
		return (_g["pelaku"] as Dictionary).get(b[0], j.mandor)
	return j.mandor


func _jalankan_gumam(delta: float) -> void:
	_g["sisa"] = float(_g["sisa"]) - delta
	var baris: Array = _g["baris"]
	var i: int = _g["i"]
	if float(_g["sisa"]) <= 0.0:
		i += 1
		_g["i"] = i
		if i >= baris.size():
			var s: Callable = _g["sesudah"]
			var kunci: String = _g["kunci"]
			_g = {}
			if s.is_valid():
				s.call(_sudah[kunci])
			return
		var panjang := Naskah.kalimat(baris[i]).length()
		_g["sisa"] = 1.5 + panjang * 0.058
		_g["lama"] = _g["sisa"]
		_g["tampil"] = ""
	if i < 0:
		return
	var b: Array = baris[i]
	var orang := _yang_bicara(b)
	if not is_instance_valid(orang):
		return
	var dari: Vector3 = orang.call("mulut")
	var jarak := dari.distance_to(j.badan.global_position + Vector3.UP * 1.2)
	var jauh: float = _g["jauh"]
	var kini := "jelas" if jarak <= jauh else ("samar" if jarak <= jauh * SAMAR else "")
	# yang mendekat di tengah kalimat masih menangkapnya
	if kini != _g["tampil"] and (_g["tampil"] == "" or kini == "jelas") and kini != "":
		_g["tampil"] = kini
		var teks := Naskah.kalimat(b)
		if kini == "jelas":
			if float(_g["sisa"]) > float(_g["lama"]) * 0.3:
				_sudah[_g["kunci"]][i] = true
		else:
			teks = _samarkan(teks)
			if not _g["samar"] and j.akhir == null:
				_g["samar"] = true
				j.hud.kabar(Cerita.t("k_samar"), 3.4)
		j.hud.gumam(teks, float(_g["sisa"]))
	_suku -= delta
	if _suku <= 0.0 and float(_g["sisa"]) > 1.1:
		_suku = randf_range(0.10, 0.19)
		Bunyi.di(dari, "gumam", -13.0, jauh * 1.8, Percakapan.nada(b[0] if b.size() > 2 and b[2] is String else "mandor"))


## Dari jauh hanya sebagian katanya yang sampai.
func _samarkan(teks: String) -> String:
	var hasil := PackedStringArray()
	for k in teks.split(" ", false):
		if (hash(k) >> 3) % 5 < 2:
			hasil.append(k)
		elif hasil.is_empty() or hasil[-1] != "\u2026":
			hasil.append("\u2026")
	return " ".join(hasil)


# ===================== YANG IA LAKUKAN TIAP MALAM =====================
## Di tiap kamar barak ia menyapa pemiliknya sambil menyalakan lampu.
func sapa(n: int) -> void:
	if bergumam():
		return
	var nama: String = Denah.KAMAR[n - 1]
	gumam("sapa_" + nama, [Naskah.SALAM[nama]], func(didengar: Dictionary) -> void:
		if nama == "sarman" and didengar.has(0) and Alur.tahu("surat"):
			Alur.catat("nomor"))


## Kursi yang ia ajak bicara waktu makan malam ini, atau "" kalau semua kabarnya sudah didengar pemain.
func kursi() -> String:
	if not Alur.tahu("pintu"):
		return ""
	for n in Naskah.MEJA:
		if not j.data["meja"].has(n):
			return n
	return ""


func bicara_di_meja() -> void:
	var n := kursi()
	if n == "":
		return
	var baris: Array = Naskah.GUMAM["makan_" + n]
	gumam("makan_" + n, baris, func(didengar: Dictionary) -> void:
		if didengar.size() < baris.size() - 1:
			return
		j.data["meja"][n] = true
		if n == "sarman":
			Alur.catat("piring")
		else:
			j.hud.kabar(Cerita.t("k_meja") % Naskah.nama(n), 3.4)
			Bunyi.ui("catat", -14.0)
		j._nanti_simpan())


## Duduk di ranjang nomor lima. Sebelum pemain tahu siapa yang menulis suratnya, ia hanya duduk.
func bicara_di_kamar() -> void:
	if not Alur.tahu("surat") or Alur.tahu("kamar_dengar"):
		return
	gumam("kamar", Naskah.GUMAM["kamar"], func(didengar: Dictionary) -> void:
		if didengar.has(4) and didengar.size() >= 5:
			_baru_tahu_meninggal(), 9.0)


func _baru_tahu_meninggal() -> void:
	Alur.catat("nomor")
	Alur.catat("kamar_dengar")
	j.mandor.melamun()
	# ia keluar dulu, baru pemain sempat berpikir
	await get_tree().create_timer(7.0, false).timeout
	while is_inside_tree() and (j.mandor.mencari() or j.hud.menutupi()):
		await get_tree().create_timer(1.0, false).timeout
	if is_inside_tree() and not j.selesai:
		await j.hud.cakap.mainkan(Naskah.CAKAP["kamar_sesudah"], {}, {"bebas": true})


# ===================== SESUDAH MEMBACA =====================
func dibaca(isi: String) -> void:
	_nanti.append("kertas:" + isi)


func dilihat(isi: String) -> void:
	_nanti.append("milik:" + isi)


func _sesudah(apa: String) -> void:
	var isi := apa.get_slice(":", 1)
	if apa.begins_with("kertas:"):
		if KERTAS_FAKTA.has(isi):
			Alur.catat(KERTAS_FAKTA[isi])
		match isi:
			"ketikan":
				if not Alur.tahu("ketik"):
					_mulai_ketik()
			"kotak_sarman":
				if not Alur.tahu("k97"):
					kenang("k97")
			"log_ketel":
				if not Alur.tahu("gerbang"):
					_mulai_gerbang()
	elif isi == "sarman" and siap_k98():
		kenang("k98")


# ===================== IA DATANG MENGETIK =====================
## Begitu kertas di mesin tiknya dibaca, ia naik. Kakinya kedengaran di tangga sekitar lima belas detik.
func _mulai_ketik() -> void:
	if sedang != "":
		return
	sedang = "ketik"
	j.mandor.tugaskan({"id": "ketik", "rute": [Jelajah.RUMAH + Vector3(-5.35, Denah.L2, 4.25)], "putar": 0.0, "anim": "Mengetik", "lama": 4.0, "lampu": ["surat", "aula"],
		"telinga": 0.55, "mata": 0.7, "suara": "ketik", "potong": 15.0,
		"mulai": func() -> void: gumam("ketik", Naskah.GUMAM["ketik"]),
		"selesai": func() -> void: _adegan_selesai("ketik")})


# ===================== IA BERCERITA DARI LUAR GERBANG =====================
func _mulai_gerbang() -> void:
	if sedang != "":
		return
	sedang = "gerbang"
	var t: Vector3 = Halaman.LETAK["pabrik"] + Vector3(3.6, 0, 8.6)
	j.mandor.tugaskan({"id": "gerbang", "rute": [Medan.di(t.x, t.z)], "putar": PI + 0.5, "anim": "Bicara", "lama": 3.0, "lampu": ["aula"], "telinga": 0.0, "mata": 0.0, "lentera": true,
		"tenang": true, "potong": 9.0,
		"mulai": func() -> void: gumam("gerbang", Naskah.GUMAM["gerbang"], func(didengar: Dictionary) -> void:
			if didengar.size() >= 8:
				Alur.catat("gerbang"), 27.0),
		"selesai": func() -> void: _sesudah_gerbang()})


func _sesudah_gerbang() -> void:
	_adegan_selesai("gerbang")
	if not Alur.tahu("gerbang") or j.selesai:
		return
	await get_tree().create_timer(3.0, false).timeout
	if is_inside_tree() and not j.hud.menutupi() and not j.selesai:
		await j.hud.cakap.mainkan(Naskah.CAKAP["gerbang_sesudah"], {}, {"bebas": true})


func _adegan_selesai(nama: String) -> void:
	if sedang == nama:
		sedang = ""
	if nama == "ketik":
		Alur.catat("ketik")


# ===================== DI KAKI TANGGA BAWAH =====================
func bicara_tangga() -> void:
	if sedang != "":
		return
	var m := j.mandor
	if not (Alur.tahu("ibu") and Alur.tahu("perusahaan")):
		await j.hud.cakap.mainkan(Naskah.CAKAP["tangga_dulu"], {"kardi": m})
		return
	sedang = "tangga"
	await j.hud.cakap.mainkan(Naskah.CAKAP["tangga"], {"kardi": m}, {"kunci": false})
	if not is_inside_tree():
		return
	Alur.catat("tangga")
	sedang = ""
	kenang("ks")


## Layangan di kamar nomor lima baru membawa pemain ke malam pestanya sesudah ia tahu Bapak sudah meninggal.
func siap_k98() -> bool:
	return Alur.tahu("kamar") and Alur.tahu("kamar_dengar") and not Alur.tahu("k98")


# ===================== KENANGAN =====================
## Dunia yang sama, sebelas atau dua belas tahun sebelumnya. Sesudahnya pemain kembali ke tempatnya berdiri.
func kenang(k: String) -> void:
	if j.selesai or sedang == "kenangan":
		return
	if j.mandor.mencari():
		j.hud.kabar(Cerita.t("k_nanti_dulu"), 3.0)
		return
	sedang = "kenangan"
	hentikan_gumam()
	j.selesai = true
	j.pemain.lock_input(true)
	j.data["lanjut"] = {"pos": j.badan.global_position + Vector3.UP * 0.05, "arah": j.pemain.yaw, "detik": j.detik_malam}
	j.simpan()
	Jelajah.kenangan = k
	await j.hud.tutup_kartu("", "", 1.4)
	if is_inside_tree():
		Transisi.ganti(Jelajah.ADEGAN)

