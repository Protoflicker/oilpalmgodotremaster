class_name Kenangan
extends Node
## Sebuah kenangan yang dijalani pemain, sebelas atau dua belas tahun sebelum ceritanya: layangan di
## jalan kampung (k97), pesta di lapangan (k98), giliran malam di pabrik (kg), dan surat yang pertama
## (ks). Pemain tidak bisa gagal di sini, dan tidak bisa mencegah apa pun. Yang kelima (k09) bukan
## kenangan: 17 Agustus 2009, hari semua keluarga datang, dijalani sesudah pilihan "undang". Yang ada
## di kelas ini sama untuk semuanya; adegannya masing-masing di KenanganLayang, KenanganPesta,
## KenanganGiliran, KenanganSurat, dan KenanganAgustus, yang semuanya punya siapkan() dan jalankan().

const TAHUN := {"k97": 1997, "k98": 1998, "kg": 1998, "ks": 1998, "k09": 2009}
const LANGIT := {"k97": "pagi", "k98": "pesta", "kg": "giliran", "ks": "hujan", "k09": "pagi"}
## Kartu pembuka: kapan, lalu di mana dan pemain jadi siapa.
const KARTU := {
	"k97": [["July 1997", "Juli 1997"], ["In front of our house. You are seven.", "Di depan rumah. Umurmu tujuh tahun."]],
	"k98": [["17 August 1998", "17 Agustus 1998"], ["The field by the barracks. You are Sarman.", "Lapangan barak. Kamu Sarman."]],
	"kg": [["18 August 1998, 1:40 a.m.", "18 Agustus 1998, pukul 01.40"], ["The mill, night shift. You are Sarman.", "Pabrik, regu malam. Kamu Sarman."]],
	"ks": [["October 1998", "Oktober 1998"], ["The foreman's study. You are Kardi.", "Ruang kerja mandor. Kamu Kardi."]],
	"k09": [["17 August 2009", "17 Agustus 2009"], ["The bus stop. Yanto's bus is an hour late.", "Halte. Busnya Yanto telat satu jam."]],
}
const TUJUAN := {
	"lari": ["Run behind the bus. Let the string out when it pulls.", "Lari di belakang bus. Kalau talinya kencang, ulur."],
	"pesta": ["Walk around the party. Talk to your friends.", "Jalan-jalan di pesta. Ngobrol sama teman-teman."],
	"panggung": ["Pak Kardi's about to say something. Go closer to the stage.", "Pak Kardi mau bicara. Dekati panggung."],
	"dipanggil": ["Somebody's calling you.", "Ada yang memanggilmu."],
	"berangkat": ["The night shift starts at ten. Walk to the mill with the others.", "Regu malam masuk jam sepuluh. Jalan ke pabrik bareng yang lain."],
	"jarum": ["Look at the needle on the boiler.", "Lihat jarum di ketel."],
	"telepon": ["Ring Pak Kardi. The telephone is in the control room, up the iron stairs.", "Telepon Pak Kardi. Teleponnya di ruang kendali, di atas tangga besi."],
	"tunggu": ["Wait for him to ring back. See how the others are doing.", "Tunggu ia menelepon balik. Tengok yang lain dulu."],
	"balik": ["Bakri's waving at you. Go back to the boiler.", "Bakri melambai. Balik ke ketel."],
	"roda": ["Help them turn the wheel.", "Bantu mereka memutar rodanya."],
	"ketik": ["Type the letter.", "Ketik suratnya."],
	"antar": ["Take them through the gate.", "Antar mereka lewat gerbang."],
	"makam": ["Go up to Father's palm. Ibu's there.", "Ke sawitnya Bapak. Ibu di sana."],
	"jemput": ["Look round as long as you like, then fetch Pak Kardi from the bottom of the hill.", "Keliling dulu tidak apa-apa. Habis itu panggil Pak Kardi, dia di bawah."],
	"atas": ["Go back up with him.", "Naik lagi sama dia."],
	"lapangan": ["Talk to the families. Mbok Sri's cooking, and Lastri's got the radio open.", "Ngobrol sama mereka. Mbok Sri sedang masak, Lastri sedang membongkar radio."],
	"piring": ["Take the plate to Mak Ijah. She's on the bench.", "Antar piringnya ke Mak Ijah. Dia di bangku."],
	"karet": ["Find something stretchy for the radio. Ratna's hair is tied up.", "Cari yang melar buat radionya. Rambut Ratna diikat."],
	"radio": ["Take the hair tie to Lastri.", "Bawa ikat rambutnya ke Lastri."],
	"cat": ["Paint your father's name on the board.", "Cat nama Bapak di papannya."],
	"daftar": ["Pak Kardi's waiting by the stage. Go over when you're ready.", "Pak Kardi menunggu di panggung. Ke sana kalau sudah siap."],
	"lampu_bapak": ["Light Father's lamp. Room five.", "Nyalakan lampu Bapak. Kamar lima."],
	"lampu_akhir": ["One window's still dark, round the back.", "Masih ada satu jendela yang gelap, di sebelah belakang."],
}
## Gerak yang diteruskan lagi sesudah orangnya selesai diajak bicara.
const KERJA := ["Joget", "Skop", "Kiper", "Cari", "Nyanyi", "Lambai", "Tepuk", "Dorong"]

var mana := ""
var tujuan := ""                       # kunci di TUJUAN; dibaca HudJelajah
var berakhir := false                  # layarnya sedang menutup; dibaca HudJelajah
var orang: Dictionary = {}             # nama -> Tokoh, atau Mandor untuk "kardi"
var j: Jelajah
var _adegan: Node


## Dipanggil Jelajah sebelum kelas ini masuk ke pohon scene.
func warna() -> Dictionary:
	return Cukil.WAKTU[LANGIT[Jelajah.kenangan]]


func mulai() -> void:
	j = Jelajah.ini
	mana = Jelajah.kenangan
	j.pemain.lock_input(true)
	match mana:
		"k97":
			_adegan = KenanganLayang.new()
		"k98":
			_adegan = KenanganPesta.new()
		"kg":
			_adegan = KenanganGiliran.new()
		"k09":
			_adegan = KenanganAgustus.new()
		_:
			_adegan = KenanganSurat.new()
	_adegan.name = "Adegan"
	_adegan.set("k", self)
	_adegan.set("j", j)
	add_child(_adegan)
	_adegan.call("siapkan")
	var l := 1 if Loc.lang == "id" else 0
	var isi: String = KARTU[mana][1][l]
	if mana == "k09":
		isi = _adegan.call("kartu", isi)
	await j.hud.awal_kenangan(KARTU[mana][0][l], isi)
	if is_inside_tree() and not berakhir:
		_adegan.call("jalankan")


func kalimat_tujuan() -> String:
	return str(TUJUAN[tujuan][1 if Loc.lang == "id" else 0]) if TUJUAN.has(tujuan) else ""


# ===================== SELESAI =====================
## Dari menu jeda.
func lewati() -> void:
	tutup(0.6)


## Layarnya menutup, lalu pemain kembali ke tahun 2009, ke tempat ia berdiri tadi.
func tutup(lama: float = 1.6, warna_: Color = Color.TRANSPARENT) -> void:
	if berakhir:
		return
	berakhir = true
	j.pemain.lock_input(true)
	await j.hud.tutup_kartu("", "", lama, warna_)
	if is_inside_tree():
		pulang()


func pulang() -> void:
	berakhir = true
	if mana == "k09":                      # sesudah hari ini tinggal penutupnya
		Jelajah.kenangan = ""
		j.data["akhir"] = {}
		j.selesai = true
		j.tulis_simpanan()
		_adegan.call("bungkam")
		j.hud.epilog("undang", [])
		return
	Alur.catat(mana)
	Jelajah.kenangan = ""
	Jelajah.dari_kenangan = mana
	if mana == "ks":                       # sesudah surat yang pertama tinggal malam yang terakhir
		j.data["lanjut"] = {}
		j.data["malam"] = int(j.data["malam"]) + 1
		j.data["jejak"] = {}
	j.selesai = true
	j.tulis_simpanan()
	Transisi.ganti(Jelajah.ADEGAN)


# ===================== DIPAKAI SEMUA ADEGANNYA =====================
func tunggu(detik: float) -> void:
	await get_tree().create_timer(detik, false).timeout


func pindahkan(p: Vector3, arah: float, angguk: float = 0.0) -> void:
	j.badan.global_position = p
	j.badan.rotation.y = arah
	j.badan.velocity = Vector3.ZERO
	j.pemain.pitch = angguk
	j.pemain.setelah_dipindah()


## Seseorang di titik dunia ini. putar: 0 menghadap ke selatan (+z).
func hadirkan(nama: String, p: Vector3, putar: float, gerak: String = "Diam", seragam: String = "") -> Tokoh:
	var t := Tokoh.buat(nama, seragam)
	j.add_child(t)
	t.taruh(p, putar, gerak)
	orang[nama] = t
	return t


func pulangkan(nama: String) -> void:
	if orang.has(nama) and orang[nama] is Tokoh:
		(orang[nama] as Tokoh).queue_free()
	orang.erase(nama)


## Mandor sebelas tahun lebih muda; badannya sama.
func kardi(p: Vector3, putar: float, gerak: String) -> Mandor:
	var m := j.mandor
	m.visible = true
	m.gaya_akhir(true)
	m.taruh_di(p, putar, gerak)
	orang["kardi"] = m
	return m


## Boleh diajak bicara selama bisa() benar.
func ajak(t: Tokoh, bisa: Callable, pakai: Callable) -> void:
	t.ajak_bicara(pakai, bisa).add_to_group("kenangan")


## Tombol di sebuah benda yang hanya ada di kenangan ini. tahan: detik, 0 untuk sekali tekan.
func tombol(induk: Node3D, titik: Vector3, kata: String, bisa: Callable, pakai: Callable, tahan: float = 0.0) -> Perangkat:
	var p := Perangkat.baru(induk, titik, func(_p: PemainJelajah) -> String: return Cerita.t(kata), func(_p: PemainJelajah) -> void: pakai.call(),
		func(_p: PemainJelajah) -> float: return tahan, func(_p: PemainJelajah) -> bool: return bool(bisa.call()))
	p.add_to_group("kenangan")
	return p


## Percakapan dari Naskah.CAKAP. Yang tadi sedang bekerja atau joget meneruskannya lagi.
func bicara(kunci: String, opsi: Dictionary = {}) -> void:
	var tadi := {}
	for n: String in orang:
		if orang[n] is Tokoh and (orang[n] as Tokoh).gerak() in KERJA:
			tadi[n] = (orang[n] as Tokoh).gerak()
	await j.hud.cakap.mainkan(Naskah.CAKAP[kunci], orang, opsi)
	if not is_inside_tree():
		return
	for n: String in tadi:
		if orang.has(n) and (orang[n] as Tokoh).gerak() == "Diam":
			(orang[n] as Tokoh).main(tadi[n])


## Naskah yang terdengar sambil pemain tetap bisa berjalan.
func dengarkan(baris: Array, jeda: float = 0.0) -> void:
	for b: Array in baris:
		if not is_inside_tree() or berakhir:
			return
		var teks := Naskah.kalimat(b)
		var lama := 1.5 + teks.length() * 0.055
		j.hud.gumam(teks, lama)
		var n: Node3D = orang.get(b[0])
		if is_instance_valid(n):
			_mengoceh(n, b[0], lama - 0.9)
		await tunggu(lama + jeda)


func _mengoceh(n: Node3D, siapa: String, lama: float) -> void:
	var t := 0.0
	while t < lama and is_inside_tree() and is_instance_valid(n):
		Bunyi.di(n.call("mulut"), "gumam", -9.0, 40.0, Percakapan.nada(siapa) * randf_range(0.94, 1.07))
		var d := randf_range(0.10, 0.18)
		t += d
		await tunggu(d)


## Suara yang berputar terus, sama kerasnya di mana pun.
func suara(berkas: String, db: float, jalur: String = "SFX") -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = load("res://soundeffect/" + berkas)
	p.bus = jalur
	p.volume_db = db
	p.finished.connect(p.play)
	add_child(p)
	p.play()
	return p


## Suara yang berputar terus di satu benda.
func suara_di(induk: Node3D, titik: Vector3, nama: String, db: float, dekat: float, jauh: float) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.stream = Bunyi.ambil(nama)
	p.bus = "SFX"
	p.volume_db = db
	p.unit_size = dekat
	p.max_distance = jauh
	p.finished.connect(p.play)
	induk.add_child(p)
	p.position = titik
	p.play()
	return p


func pudar(p: Node, db: float, lama: float) -> void:
	create_tween().tween_property(p, "volume_db", db, lama)


func lampu(induk: Node3D, titik: Vector3, tenaga: float, jangkau: float, warna_: Color = LampuRumah.HANGAT, bayangan: bool = false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = warna_
	l.light_energy = tenaga
	l.omni_range = jangkau
	l.shadow_enabled = bayangan
	induk.add_child(l)
	l.position = titik
	return l
