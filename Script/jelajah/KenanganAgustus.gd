class_name KenanganAgustus
extends KenanganPesta
## 17 Agustus 2009. Keluarga empat belas orang itu datang naik bus Yanto, dan pemain jadi dirinya
## sendiri: menjemput di halte, naik ke bukit, sore di lapangan, absen di panggung, lalu empat belas
## lampu di barak. Sesudahnya penutup "undang".

## Bagian harinya. Tiap bagian punya _susun_... (menata tempat dan orangnya) dan _main_... (jalannya).
const BAGIAN: Array[String] = ["halte", "bukit", "lapangan", "absen", "lampu", "malam"]
const SEMPAT := 8                      # sesudah sebanyak ini obrolan, Kardi menunggu di panggung
const PINTU_BUS := Vector2(13.8, 22.9)
const BUS := Vector2(11.3, 24.3)
const KE_GERBANG := [Vector2(13.4, 21.9), Vector2(7.6, 21.7), Vector2(0.2, 21.2), Vector2(-1.9, 14.0), Vector2(-3.8, 4.0), Vector2(-7.2, -6.0)]
const TURUN: Array[String] = ["hasan", "husin", "nur", "rohim", "rahmat", "ratna", "opung", "aisyah", "agus", "halimah", "giarto", "bapak_marsan", "lastri", "sari", "tio", "bagus", "mak_ijah", "yanto_tua"]
const JALAN_TAMU := [Vector2(-1.6, -7.2), Vector2(-6.4, -6.3)]      # di tanah, di utara barak (koordinat barak)
const BUKIT_KARDI := Vector2(2.0, -51.8)
## Siapa berdiri di sawit siapa: [nama, geser x, geser z].
const DI_MAKAM := {
	"sarman": [["ibu_tua", 0.0, 1.35]], "dulah": [["rohim", -0.55, 1.6], ["rahmat", 0.45, 1.35]], "ngatijo": [["sri", 0.1, 1.35]],
	"parlin": [["opung", 0.0, 1.25], ["ratna", 0.62, 1.5]], "bakri": [["aisyah", 0.0, 1.35]], "tumino": [["agus", 0.1, 1.35]],
	"usman": [["halimah", -0.3, 1.3], ["giarto", 0.42, 1.5]], "marsan": [["bapak_marsan", 0.0, 1.35]], "giran": [["lastri", 0.0, 1.35]],
	"rusli": [["nur", 0.0, 1.6], ["hasan", -0.6, 1.2], ["husin", 0.6, 1.2]], "paimin": [["sari", 0.0, 1.35]], "hotman": [["tio", 0.0, 1.35]],
	"jumadi": [["mak_ijah", -0.25, 1.3], ["bagus", 0.45, 1.3]], "sahrul": [["yanto_tua", 0.0, 1.35]],
}
## Sore di lapangan: [x, z, putar (derajat, 0 ke selatan), gerak].
const DI_LAPANGAN := {
	"rahmat": [-33.8, -2.6, 180.0, "Diam"], "aisyah": [-29.6, -3.2, -90.0, "Diam"], "agus": [-38.6, -1.4, 60.0, "Diam"],
	"ratna": [-51.9, 0.35, 70.0, "Diam"], "lastri": [-43.05, -1.95, -140.0, "Diam"], "sari": [-43.3, -3.35, -40.0, "Diam"],
	"nur": [-40.0, 2.6, 60.0, "Diam"], "hasan": [-39.1, 2.2, -70.0, "Diam"], "husin": [-39.3, 3.4, -140.0, "Diam"], "bapak_marsan": [-25.0, 5.0, -90.0, "Kiper"],
	"rohim": [-28.8, 11.6, 90.0, "Diam"], "giarto": [-44.6, 9.2, 165.0, "Jongkok"], "halimah": [-46.3, 13.05, 192.0, "Duduk"],
	"yanto_tua": [-41.5, 11.6, -100.0, "Diam"], "bagus": [-42.3, 11.3, -160.0, "Diam"], "mak_ijah": [-33.8, 13.25, 173.0, "Duduk"],
	"sri": [-37.4, 12.25, 180.0, "Diam"], "ibu_tua": [-35.6, 12.3, 180.0, "Diam"],
}
## Kotak yang sudah diambil, di dekat pemiliknya: [x, z, putar].
const KOTAK_PULANG := [[-46.9, 12.5, 20.0], [-50.5, 1.5, -30.0], [-29.2, -2.4, 60.0], [-43.8, -3.6, 10.0], [-39.5, -1.15, 45.0], [-34.6, 12.75, 5.0], [-40.6, 1.9, 80.0], [-41.0, 12.2, 15.0], [-36.9, 12.9, 0.0], [-26.0, 7.6, 30.0], [-42.6, -1.4, 70.0]]
const LARI_KELILING := [Vector2(-34.2, 1.6), Vector2(-35.8, 6.6), Vector2(-45.4, 6.4), Vector2(-46.0, 2.8), Vector2(-39.0, 0.4)]
## Waktu absen, di koordinat panggung: [x, z, gerak].
const DI_PANGGUNG := {
	"hasan": [-2.3, 3.3, "Diam"], "husin": [-1.65, 3.2, "Diam"], "bagus": [-1.0, 3.35, "Diam"], "sari": [-0.25, 3.45, "Diam"], "opung": [0.65, 3.5, "Duduk"], "mak_ijah": [1.6, 3.5, "Duduk"], "tio": [2.75, 3.4, "Gitar"],
	"nur": [-2.25, 4.4, "Diam"], "aisyah": [-1.35, 4.5, "Diam"], "lastri": [-0.5, 4.6, "Diam"], "ratna": [0.45, 4.6, "Diam"], "halimah": [1.35, 4.6, "Diam"], "giarto": [2.2, 4.7, "Diam"], "agus": [3.25, 4.5, "Diam"],
	"rohim": [-2.75, 5.9, "Diam"], "rahmat": [-1.95, 5.7, "Diam"], "bapak_marsan": [-0.95, 5.8, "Diam"], "ibu_tua": [0.05, 5.8, "Diam"], "sri": [1.0, 5.9, "Diam"], "yanto_tua": [2.0, 5.9, "Diam"],
}
## Kamar -> siapa di sana. Yang pertama yang menyalakan lampunya.
const PENGHUNI := {1: ["lastri"], 2: ["aisyah"], 3: ["sri"], 4: ["rohim", "rahmat"], 5: ["ibu_tua"], 6: ["opung"], 7: ["giarto", "halimah"],
	8: ["bapak_marsan"], 9: ["agus"], 10: ["mak_ijah", "bagus"], 11: ["husin", "nur", "hasan"], 13: ["sari"]}
## Jam sembilan malam di lapangan.
const DI_MALAM := {
	"ibu_tua": [-39.5, 13.45, 184.0, "Duduk"], "sri": [-37.2, 12.3, 180.0, "Diam"], "rahmat": [-34.5, 10.4, -130.0, "Jongkok"], "rohim": [-33.6, 8.6, 60.0, "Diam"], "yanto_tua": [-32.6, 8.9, -110.0, "Diam"],
	"dewi": [-38.35, 9.5, 148.0, "Diam"], "endang": [-36.7, 9.1, -55.0, "Duduk"], "nur": [-45.0, 12.0, 150.0, "Sila"], "hasan": [-44.4, 12.5, 170.0, "Sila"], "husin": [-45.7, 12.5, 160.0, "Sila"], "bagus": [-44.2, 11.7, 200.0, "Sila"],
	"opung": [-46.1, 6.9, 40.0, "Duduk"], "bapak_marsan": [-45.0, 6.3, -20.0, "Duduk"], "mak_ijah": [-34.15, 13.3, 173.0, "Duduk"], "halimah": [-33.45, 13.2, 173.0, "Duduk"],
	"lastri": [-43.1, -1.9, -120.0, "Diam"], "sari": [-43.4, -3.2, -40.0, "Diam"], "agus": [-34.6, -0.8, -140.0, "Diam"], "aisyah": [-40.8, 3.2, 20.0, "Diam"], "ratna": [-40.0, 3.5, -60.0, "Diam"], "giarto": [-48.6, 1.6, 170.0, "Diam"],
}


## Suara dari sesuatu yang bukan orang: kaset di radio, burung di sangkarnya.
class Corong extends Node3D:
	func mulut() -> Vector3:
		return global_position


var _bagian := "halte"
var _obrolan := 0
var _mendengar := false
var _antre: Array = []                 # baris naskah yang menunggu giliran terdengar
var _lapangan_ada := false
var _ada_rendi := false
var _piring: Node3D = null
var _perlu_karet := false
var _karet := false
var _melukis := false
var _huruf := 0
var _papan_bapak: Label3D
var _kotak_dulah: Node3D
var _sangkar_tangan: Node3D
var _sangkar_naik := false
var _corong_sangkar: Corong
var _corong_radio: Corong
var _bus: Node3D
var _lagu: AudioStreamPlayer3D
var _burung: AudioStreamPlayer
var _malam: AudioStreamPlayer


func _putus() -> bool:
	return not is_inside_tree() or k.berakhir


## Masih sore di lapangan. _fase tidak cukup: selama kasetnya diputar isinya "sela".
func _sore() -> bool:
	return not _putus() and _bagian == "lapangan" and not _sudah.has("mulai")


## Ditaruh di sini, atau dihadirkan kalau belum ada. putar dalam derajat.
func _orang(nama: String, p: Vector3, putar: float, gerak: String = "Diam") -> Tokoh:
	var t: Tokoh = k.orang.get(nama)
	if t == null:
		t = k.hadirkan(nama, p, deg_to_rad(putar), gerak)
		k.ajak(t, func() -> bool: return _kunci(nama) != "", func() -> void: _ngobrol(nama))
	else:
		t.taruh(p, deg_to_rad(putar), gerak)
	t.perhatikan(gerak == "Diam")
	return t


func _kardi(p: Vector3, putar: float, gerak: String = "Diam") -> Mandor:
	var ada := k.orang.has("kardi")
	var m := k.kardi(p, deg_to_rad(putar), gerak)
	m.perhatikan(gerak == "Diam")
	if not ada:
		var q := Perangkat.baru(m, Vector3(0, 1.25, 0.1), func(_p: PemainJelajah) -> String: return Cerita.t("bicara") % Naskah.nama("kardi"),
			func(_p: PemainJelajah) -> void: _ngobrol("kardi"), Callable(), func(_p: PemainJelajah) -> bool: return _kunci("kardi") != "")
		q.j_jari = 0.42
		q.j_jauh = 3.0
		q.add_to_group("kenangan")
	return m


func _di_tangan(nama: String, p: Vector3) -> Node3D:
	var n := Aset.buat(nama, true)
	n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	j.pemain.camera_node.add_child(n)
	n.position = p
	return n


## Kalimat yang terdengar sambil lewat; yang datang bersamaan menunggu giliran.
func _dengar(kunci: String) -> void:
	_antre.append_array(Naskah.CAKAP[kunci])
	if _mendengar:
		return
	_mendengar = true
	while not _antre.is_empty() and not _putus():
		while not _putus() and j.hud.cakap.berjalan:
			await k.tunggu(0.2)
		if _putus() or _antre.is_empty():
			break
		await k.dengarkan([_antre.pop_front()], 0.2)
	_mendengar = false


# ===================== DARI BAGIAN KE BAGIAN =====================
func siapkan() -> void:
	kiper = "bapak_marsan"
	gesit = 0.9
	_ada_rendi = bool(j.data["akhir"].get("ampun", false))
	_sudah = (j.data["akhir"].get("sudah", {}) as Dictionary).duplicate()
	_bagian = str(j.data["akhir"].get("bagian", "halte"))
	if not BAGIAN.has(_bagian):
		_bagian = "halte"
	_burung = k.suara("bird.ogg", -18.0)
	for n in range(1, 15):
		_lampu_kamar(n).atur(false)
	call("_susun_" + _bagian)


## Kartu pembukanya. Yang berhenti di tengah hari meneruskan dari bagian yang terakhir.
func kartu(halte: String) -> String:
	return halte if _bagian == "halte" else Cerita.t("k9_" + _bagian)


func jalankan() -> void:
	while true:
		await call("_main_" + _bagian)
		if _putus():
			return
		_fase = "sela"
		_antre.clear()
		k.tujuan = ""
		j.pemain.lock_input(true)
		var i := BAGIAN.find(_bagian) + 1
		if i >= BAGIAN.size():
			k.tutup(2.8)
			return
		_bagian = BAGIAN[i]
		j.data["akhir"]["bagian"] = _bagian
		j.data["akhir"]["sudah"] = _sudah
		j.tulis_simpanan()
		await j.hud.sela("", Cerita.t("k9_" + _bagian), Callable(self, "_susun_" + _bagian), 2.6)
		if _putus():
			return


# ===================== HALTE =====================
func _susun_halte() -> void:
	_kardi(Medan.di(9.0, 21.5), -100.0)
	j.mandor.perhatikan(false)
	_orang("ibu_tua", Medan.di(11.7, 20.9), -30.0)
	k.pindahkan(Medan.di(10.8, 22.3, 0.05), deg_to_rad(74.0), 0.0)


func _main_halte() -> void:
	_fase = "halte"
	var m := j.mandor
	await k.bicara("k09_awal", {"kunci": false})
	if _putus():
		return
	# busnya
	var b := Babak.buat_bus(j)
	_bus = b["bus"]
	var pintu: Node3D = b["pintu"]
	_bus.position = Medan.di(-66.0, BUS.y)
	Bunyi.di(_bus.position + Vector3.UP * 2.0, "klakson", 6.0, 160.0)
	m.taruh_di(Medan.di(11.7, 21.4), 0.2, "Diam")
	j.pemain.lock_input(false)
	var tw := create_tween()
	tw.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_method(func(x: float) -> void: _bus.position = Medan.di(x, BUS.y), -66.0, BUS.x, 8.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished
	if _putus():
		return
	Bunyi.di(_bus.position + Vector3(2.3, 1.4, -1.1), "pintu_bus", -3.0, 40.0)
	if pintu:
		create_tween().tween_property(pintu, "rotation:y", deg_to_rad(-82.0), 0.8).set_trans(Tween.TRANS_SINE)
	await k.tunggu(3.4)                    # sebentar tidak ada yang turun
	if _putus():
		return
	j.pemain.lock_input(true)
	var sri := _orang("sri", Medan.di(PINTU_BUS.x, PINTU_BUS.y), 180.0)
	sri.perhatikan(false)
	sri.pergi(Medan.di(13.0, 21.4), 1.1)
	await sri.sampai
	if _putus():
		return
	sri.hadap_ke(m.global_position)
	await k.bicara("k09_turun_sri")
	if _putus():
		return
	(b["supir"] as Node3D).visible = false
	k.tujuan = "antar"
	sri.pergi(Medan.di(7.6, 22.3), 1.2)
	m.perhatikan(false)
	m.pergi(Medan.di(8.6, 21.9), 1.2, false)
	_turunkan()
	_dengar("k09_turun")
	var t := 0.0
	while not _putus() and (t < 16.0 or (t < 40.0 and j.badan.global_position.z > 9.0)):
		await k.tunggu(0.25)
		t += 0.25


func _turunkan() -> void:
	for i in TURUN.size():
		if _putus() or _fase != "halte":
			return
		var nama := TURUN[i]
		var t := _orang(nama, Medan.di(PINTU_BUS.x, PINTU_BUS.y), 180.0)
		t.perhatikan(false)
		if nama == "agus":
			_sangkar_tangan = Aset.buat("Sangkar")
			t.pegang(_sangkar_tangan, Vector3(0.06, 0.02, 0), Vector3(180, 0, 0))
		_ke_gerbang(t, 4.2 if nama in ["hasan", "husin"] else (1.15 if nama in ["opung", "mak_ijah", "ratna", "bagus"] else 1.55), 0.35 * sin(i * 2.1))
		await k.tunggu(0.5 if nama == "hasan" else 1.25)


func _ke_gerbang(t: Tokoh, laju: float, geser: float) -> void:
	for q: Vector2 in KE_GERBANG:
		if _putus() or _fase != "halte":
			return
		t.pergi(Medan.di(q.x + geser, q.y + geser * 0.5), laju)
		await t.sampai


# ===================== BUKIT =====================
func _main_bukit() -> void:
	await k.bicara("k09_bukit")
	if _putus():
		return
	k.tujuan = "makam"
	_fase = "bukit"
	while not _putus() and not _sudah.has("jemput"):
		await k.tunggu(0.2)
	if _putus():
		return
	# Kardi naik; yang di atas menoleh satu per satu
	k.tujuan = "atas"
	var m := j.mandor
	m.perhatikan(false)
	m.pergi(Medan.di(0.6, -55.7), 1.15, false)
	await m.sampai
	if _putus():
		return
	var i := 0
	for nama: String in k.orang:
		if nama != "kardi":
			_menoleh(nama, 0.18 * i)
			i += 1
	var rohim := k.orang["rohim"] as Tokoh
	rohim.pergi(Medan.di(-0.75, -56.3), 1.5)
	await rohim.sampai
	while not _putus() and (j.badan.global_position.distance_to(m.global_position) > 7.0 or j.hud.cakap.berjalan):
		await k.tunggu(0.2)
	if _putus():
		return
	k.tujuan = ""
	await k.bicara("k09_rohim_bukit", {"kunci": false})
	if _putus():
		return
	rohim.pergi(Medan.di(-4.2, -49.5), 2.1)
	await k.tunggu(1.6)
	if _putus():
		return
	await k.bicara("k09_rohim_pergi", {"kunci": false})


func _susun_bukit() -> void:
	if is_instance_valid(_bus):
		_bus.queue_free()
	for n: String in DI_MAKAM:
		for d: Array in DI_MAKAM[n]:
			var p := Halaman.letak_makam(Cerita.ORANG.find(n))
			_orang(d[0], Medan.di(p.x + float(d[1]), p.z + float(d[2])), 180.0).perhatikan(false)
	_kardi(Medan.di(BUKIT_KARDI.x, BUKIT_KARDI.y), -30.0)
	k.pindahkan(Medan.di(0.4, -50.4, 0.05), deg_to_rad(-24.0), 0.06)


func _menoleh(nama: String, sesudah: float) -> void:
	await k.tunggu(sesudah)
	if not _putus():
		(k.orang[nama] as Tokoh).hadap_ke(j.mandor.global_position)


## Lewat di dekat sebuah sawit: yang diucapkan di situ terdengar, sekali.
func _dekat_makam() -> void:
	if _mendengar or j.hud.cakap.berjalan:
		return
	var kaki := j.badan.global_position
	var dekat := ""
	var d := 3.1
	for i in Cerita.ORANG.size():
		var n: String = Cerita.ORANG[i]
		if _sudah.has("m_" + n) or not Naskah.CAKAP.has("k09_m_" + n):
			continue
		var jarak := kaki.distance_to(Halaman.letak_makam(i) + Vector3(0, 0, 1.4))
		if jarak < d:
			d = jarak
			dekat = n
	if dekat != "":
		_sudah["m_" + dekat] = true
		_dengar("k09_m_" + dekat)


# ===================== SORE DI LAPANGAN =====================
func _main_lapangan() -> void:
	j.pemain.lock_input(false)
	_fase = "pesta"
	_atur_tujuan()
	while not _putus() and not _sudah.has("mulai"):
		await k.tunggu(0.2)


func _susun_lapangan() -> void:
	Cukil.geser(Cukil.WAKTU["pagi"], j.bulan)
	_langit = 0.0
	_bangun_lapangan()
	for l in _lampu:
		l.light_energy = 0.0
	_kardi(Medan.di(-32.4, -4.65), 0.0)
	_orang("opung", Medan.di(-51.0, -0.6), 42.0, "Duduk")
	_pemain_gitar()
	for nama: String in DI_LAPANGAN:
		var d: Array = DI_LAPANGAN[nama]
		_orang(nama, Medan.di(d[0], d[1]), d[2], d[3]).perhatikan(nama != "rohim" and d[3] == "Diam")
	if _ada_rendi:
		_orang("rendi", Medan.di(-27.6, -1.6), -60.0)
	if _sangkar_tangan == null:
		_sangkar_tangan = Aset.buat("Sangkar")
		(k.orang["agus"] as Tokoh).pegang(_sangkar_tangan, Vector3(0.06, 0.02, 0), Vector3(180, 0, 0))
	k.pindahkan(Medan.di(-41.0, -5.0, 0.05), PI + 0.1, -0.04)


## Tio di peti panggung dengan gitar bapaknya.
func _pemain_gitar() -> Tokoh:
	var p := j.get_node("Panggung") as Node3D
	var t := _orang("tio", p.to_global(Vector3(0.75, 0.82, 0.12)), p.rotation_degrees.y, "Gitar")
	if t.get_node_or_null("Gitar") == null:
		var gitar := Aset.buat("Gitar")
		gitar.name = "Gitar"
		t.add_child(gitar)
		gitar.position = Vector3(-0.344, 0.739, 0.17) * t.tinggi()
		gitar.rotation_degrees = Vector3(0, 0, -62)
	return t


## Sesudah sore: papannya sudah dicat dan sangkarnya sudah di tiang, siapa pun yang mengerjakannya.
func _rapikan(lampu_hias: float) -> void:
	_bangun_lapangan()
	_papan_bapak.text = "SARMAN"
	_pindah_sangkar()
	for l in _lampu:
		l.light_energy = lampu_hias


## Barang-barang pestanya. Tetap di sini sampai harinya habis.
func _bangun_lapangan() -> void:
	if _lapangan_ada:
		return
	_lapangan_ada = true
	var p := j.get_node("Panggung") as Node3D
	_lampu_hias(p)
	_tahun_baru(p)
	# meja Kardi, seperti loket pos
	for x: float in [-33.4, -31.5]:
		Aset.padat(_hias("Meja_Dapur", Medan.di(x, -3.7)), "Meja_Dapur")
	var meja := Medan.di(-32.4, -3.7, 0.86)
	_hias("Mesin_Tik", meja + Vector3(0.15, 0, 0), 180.0)
	_hias("Buku", meja + Vector3(-0.42, 0, 0.05), 20.0)
	_kotak_dulah = _kotak("dulah", meja + Vector3(-1.45, 0, 0.02), -6.0)
	_kotak("sahrul", meja + Vector3(1.35, 0, 0.02), 5.0)
	for d: Array in KOTAK_PULANG:
		_hias("Kotak_Surat", Medan.di(d[0], d[1]), d[2])
	# makanan
	for d: Array in [[-37.8, 11.5], [-35.9, 11.45]]:
		var m := _hias("Meja_Dapur", Medan.di(d[0], d[1]))
		Aset.padat(m, "Meja_Dapur")
		for i in 3:
			_hias("Piring_Set", Vector3(-0.6 + i * 0.58, 0.95, -0.02), 20.0 * i, m)
	var atas := Medan.di(-37.8, 11.5, 0.95)
	_hias("Panci", atas + Vector3(-0.72, 0, -0.1))
	_hias("Panci", atas + Vector3(2.55, 0, 0.02), 40.0)
	_hias("Termos", atas + Vector3(1.15, 0, 0), 30.0)
	_hias("Rantang", atas + Vector3(1.4, 0, -0.05), 60.0)
	_hias("Kompor_Minyak", Medan.di(-38.9, 12.5))
	# kursi Opung, peti Tio di panggung
	_hias("Kursi", Medan.di(-51.0, -0.6), 42.0)
	_hias("Peti", Vector3(0.75, 0.82, -0.1), 8.0, p).scale = Vector3(1.0, 0.78, 1.0)
	# radio Giran di petinya
	var peti := _hias("Peti", Medan.di(-44.0, -2.4), 14.0)
	Aset.padat(peti, "Peti")
	_hias("Radio", Vector3(0, 0.6, 0), 0.0, peti)
	_hias("Kaset", Vector3(0.18, 0.6, 0.16), 24.0, peti)
	_corong_radio = Corong.new()
	peti.add_child(_corong_radio)
	_corong_radio.position = Vector3(0, 0.8, 0)
	# tiang sangkar Tumino
	var tiang := Medan.di(-35.5, -1.4)
	_hiasan.append(Rakit.tabung(j, 0.035, 2.3, tiang + Vector3.UP * 1.15, Color("#8c7354"), "cukil"))
	_corong_sangkar = Corong.new()
	j.add_child(_corong_sangkar)
	_corong_sangkar.position = tiang + Vector3.UP * 2.5
	_papan_papan()
	_penendang()


func _kotak(nama: String, p: Vector3, putar: float) -> Node3D:
	var n := _hias("Kotak_Surat", p, putar)
	var l := _tulisan(Naskah.nama(nama).to_upper(), 0.00055)
	n.add_child(l)
	l.position = Vector3(0, 0.1, 0.128)
	return n


## Spanduknya masih yang lama; angka tahunnya ditambal Giarto.
func _tahun_baru(p: Node3D) -> void:
	var n := Node3D.new()
	p.add_child(n)
	n.position = Vector3(0.47, 1.94, -1.37)
	n.rotation_degrees = Vector3(0, 0, -6.5)
	Rakit.kotak(n, Vector3(0.9, 0.36, 0.012), Vector3.ZERO, Color("#ddd3b8"), "cukil")
	var l := _tulisan("2009", 0.0037)
	l.modulate = Color("#a83a30")
	n.add_child(l)
	l.position = Vector3(0, 0, 0.009)


func _tulisan(teks: String, besar: float) -> Label3D:
	var l := Label3D.new()
	l.text = teks
	l.font = Cetak.TEBAL
	l.font_size = 96
	l.pixel_size = besar
	l.outline_size = 0
	l.modulate = Color("#2a2430")
	l.shaded = true
	l.double_sided = false
	return l


## Papan nama buatan Giarto. Yang sudah jadi direbahkan di rumput, punya Sarman disandarkan di peti.
func _papan(teks: String, p: Vector3, putar: Vector3) -> Label3D:
	var n := Node3D.new()
	j.add_child(n)
	_hiasan.append(n)
	n.position = p
	n.rotation_degrees = putar
	Rakit.kotak(n, Vector3(0.05, 0.62, 0.02), Vector3(0, -0.18, -0.022), Color("#80664c"), "cukil")
	Rakit.kotak(n, Vector3(0.78, 0.2, 0.025), Vector3.ZERO, Color("#ddd3b8"), "cukil")
	var l := _tulisan(teks, 0.0013)
	n.add_child(l)
	l.position = Vector3(0, 0, 0.0145)
	return l


func _papan_papan() -> void:
	var i := 0
	for nama: String in ["bakri", "giran", "tumino", "usman", "ngatijo", "paimin"]:
		_papan(Naskah.nama(nama).to_upper(), Medan.di(-46.7 + (i % 3) * 0.95, 10.2 + (i / 3) * 0.75, 0.05), Vector3(-84.0, 6.0 * sin(i * 2.4), 0))
		i += 1
	var peti := _hias("Peti", Medan.di(-43.95, 8.2), 82.0)
	Aset.padat(peti, "Peti")
	_hias("Kaleng", Vector3(0.1, 0.6, 0.0), 10.0, peti).scale = Vector3(0.12, 0.5, 1.2)
	var arah := Vector3(-0.36, 0.56, 0.0)
	_papan_bapak = _papan("", peti.position + arah, Vector3(-14.0, -98.0, 0))
	var q := Perangkat.baru(_papan_bapak.get_parent() as Node3D, Vector3(0, 0, 0.05),
		func(_p: PemainJelajah) -> String: return Cerita.t("cat_huruf") % "SARMAN"[mini(_huruf, 5)],
		func(_p: PemainJelajah) -> void: _cat(), func(_p: PemainJelajah) -> float: return 0.45,
		func(_p: PemainJelajah) -> bool: return _melukis and _huruf < 6)
	q.j_jari = 0.4
	q.j_jauh = 2.8
	q.add_to_group("kenangan")


# ----- siapa bisa diajak bicara soal apa -----
func _kunci(nama: String) -> String:
	if _fase == "bukit":
		if nama == "ibu_tua" and not _sudah.has("makam"):
			return "k09_makam"
		if nama == "kardi" and _sudah.has("makam") and not _sudah.has("jemput"):
			return "k09_jemput"
		return ""
	if _fase == "lampu":
		if nama == "ibu_tua" and not _sudah.has("kamar"):
			return "k09_kamar"
		if nama == "kardi" and _lampu_kamar(5).nyala and not _sudah.has("kamar_akhir"):
			return "k09_kamar_akhir"
		return ""
	if _fase != "pesta" or _melukis:
		return ""
	match nama:
		"kardi":
			if _sudah.has("naik"):
				return "k09_daftar"
			if _sudah.has("berangkat_naik"):   # sedang berjalan ke panggung
				return ""
			if _sudah.has("rohim_ambil"):
				return "" if _sudah.has("kardi_lagi") else "k09_kardi_lagi"
		"mak_ijah":
			if _piring != null:
				return "k09_mak_ijah"
			return "" if _sudah.has("mak_ijah") or _sudah.has("mak_ijah_dulu") else "k09_mak_ijah_dulu"
		"ratna":
			if _perlu_karet and not _karet:
				return "k09_karet"
		"lastri":
			if _karet and not _sudah.has("radio"):
				return "k09_radio"
		"sari":
			if _sudah.has("radio"):
				return ""
		"hasan", "husin":
			nama = "nur"
		"bagus":
			nama = "yanto_tua"
	return "k09_" + nama if Naskah.CAKAP.has("k09_" + nama) and not _sudah.has(nama) else ""


func _ngobrol(nama: String) -> void:
	var kunci := _kunci(nama)
	if kunci == "":
		return
	if kunci != "k09_daftar":
		_sudah[kunci.trim_prefix("k09_")] = true
		_obrolan += int(_fase == "pesta")
	await k.bicara(kunci)
	if _putus():
		return
	var diambil := j.hud.cakap.diambil
	match kunci:
		"k09_makam":
			k.tujuan = "jemput"
		"k09_sri":
			_piring = _di_tangan("Piring_Set", Vector3(0.24, -0.3, -0.58))
		"k09_mak_ijah":
			_piring.queue_free()
			_piring = null
			_hias("Piring_Set", Medan.di(-33.35, 13.2, 0.47))
			Bunyi.di(Medan.di(-33.35, 13.2, 0.5), "taruh", -8.0, 14.0, 1.3)
		"k09_rohim":
			_ambil_kotak()
		"k09_agus":
			_gantung_sangkar()
		"k09_nur":
			_keliling()
		"k09_giarto":
			_melukis = true
			if "k09_cat_dia" in diambil:
				_cat_sendiri()
		"k09_lastri":
			_perlu_karet = true
		"k09_karet":
			_karet = true
		"k09_radio":
			_putar_kaset()
		"k09_daftar":
			if "k09_mulai" in diambil:
				_fase = "sela"
				_sudah["mulai"] = true
				j.pemain.lock_input(true)
				return
	if _fase == "pesta":
		_atur_tujuan()


func _atur_tujuan() -> void:
	if _melukis:
		k.tujuan = "cat"
	elif _piring != null:
		k.tujuan = "piring"
	elif _karet and not _sudah.has("radio"):
		k.tujuan = "radio"
	elif _perlu_karet and not _karet:
		k.tujuan = "karet"
	elif _obrolan >= SEMPAT:
		k.tujuan = "daftar"
	else:
		k.tujuan = "lapangan"
	if _obrolan >= SEMPAT and not _sudah.has("naik") and not _sudah.has("berangkat_naik"):
		_sudah["berangkat_naik"] = true
		_ke_panggung()


## Kardi meninggalkan mejanya dan menunggu di depan panggung.
func _ke_panggung() -> void:
	var m := j.mandor
	var p := j.get_node("Panggung") as Node3D
	while not _putus() and j.hud.cakap.berjalan:
		await k.tunggu(0.3)
	if _putus():
		return
	m.perhatikan(false)
	for q: Vector2 in [Vector2(-35.2, -5.2), Vector2(-41.0, -4.6), Vector2(-42.0, 0.2)]:
		m.pergi(Medan.di(q.x, q.y), 1.35, false)
		await m.sampai
		if not _sore():
			return
	m.pergi(p.to_global(Vector3(-0.5, 0, 3.1)), 1.35, false)
	await m.sampai
	if _sore():
		m.perhatikan(true)
		_sudah["naik"] = true


# ----- yang terjadi sesudah obrolannya -----
func _ambil_kotak() -> void:
	var t := k.orang["rohim"] as Tokoh
	t.perhatikan(false)
	await t.susuri([Medan.di(-27.9, 7.6), Medan.di(-29.3, -0.9), Medan.di(-32.6, -2.55)], 1.7)
	if not _sore():
		return
	t.hadap_ke(_kotak_dulah.global_position)
	await k.tunggu(0.6)
	if not _sore():
		return
	_sudah["rohim_ambil"] = true
	_kotak_dulah.queue_free()
	t.pegang(Aset.buat("Kotak_Surat"), Vector3(0.04, 0.03, -0.1), Vector3(180, 90, 0))
	_dengar("k09_rohim_ambil")
	t.hadap_ke((k.orang["rahmat"] as Node3D).global_position)
	(k.orang["rahmat"] as Tokoh).perhatikan(false)
	(k.orang["rahmat"] as Tokoh).hadap_ke(t.global_position)


func _gantung_sangkar() -> void:
	var t := k.orang["agus"] as Tokoh
	t.perhatikan(false)
	t.pergi(Medan.di(-36.0, -1.0), 1.4)
	await t.sampai
	if not _sore():
		return
	t.hadap_ke(_corong_sangkar.global_position)
	await k.tunggu(0.7)
	if not _sore():
		return
	_pindah_sangkar()
	t.perhatikan(true)


func _pindah_sangkar() -> void:
	if not _sangkar_naik:
		_sangkar_naik = true
		if is_instance_valid(_sangkar_tangan):
			_sangkar_tangan.queue_free()
		_hias("Sangkar", _corong_sangkar.position + Vector3.DOWN * 0.22)
		Bunyi.di(_corong_sangkar.position, "taruh", -10.0, 20.0, 1.6)


func _keliling() -> void:
	for nama: String in ["hasan", "husin"]:
		_lari(nama, 4.9 if nama == "hasan" else 5.1)
	await k.tunggu(1.4)
	if _sore():
		await k.bicara("k09_nur_sesudah")


func _lari(nama: String, laju: float) -> void:
	var t := k.orang[nama] as Tokoh
	var g := 0.45 if nama == "hasan" else -0.45
	t.perhatikan(false)
	for putaran in 2:
		for q: Vector2 in LARI_KELILING:
			t.pergi(Medan.di(q.x + g, q.y + g), laju)
			await t.sampai
			if not _sore():
				return
	t.pergi(Medan.di(-39.1 + g, 1.7), 2.6)
	await t.sampai
	if _sore():
		t.main("Jongkok")


func _cat() -> void:
	_huruf += 1
	_papan_bapak.text = "SARMAN".substr(0, _huruf)
	Bunyi.di(_papan_bapak.global_position, "catat", -4.0, 14.0, 0.8)
	if _huruf >= 6:
		_melukis = false
		await k.tunggu(0.5)
		if _putus():
			return
		await k.bicara("k09_papan_jadi")
		if _sore():
			_atur_tujuan()


## Giarto yang mengerjakan.
func _cat_sendiri() -> void:
	_melukis = false
	while _huruf < 6:
		await k.tunggu(1.5)
		if not _sore():
			return
		_huruf += 1
		_papan_bapak.text = "SARMAN".substr(0, _huruf)
		Bunyi.di(_papan_bapak.global_position, "catat", -10.0, 12.0, 0.8)


## Kasetnya diputar: pesta tahun 1998, dengan suara orang-orangnya.
func _putar_kaset() -> void:
	_fase = "sela"
	j.pemain.lock_input(true)
	Bunyi.di(_corong_radio.global_position, "saklar", 0.0, 20.0)
	(k.orang["lastri"] as Tokoh).hadap_ke(_corong_radio.global_position)
	await k.tunggu(0.7)
	if _putus():
		return
	_musik = k.suara_di(_corong_radio, Vector3.ZERO, "pesta", -12.0, 7.0, 90.0)
	_musik.bus = "Music"
	_musik.pitch_scale = 0.97
	Bunyi.di(_corong_radio.global_position, "batuk", -4.0, 30.0, 1.12)
	await k.tunggu(1.3)
	if _putus():
		return
	var lalu := {}
	for nama: String in ["giran", "hotman", "paimin", "marsan"]:
		lalu[nama] = true
		k.orang[nama] = _corong_radio
	await k.dengarkan(Naskah.CAKAP["k09_kaset"], 0.15)
	for nama: String in lalu:
		k.orang.erase(nama)
	if _putus():
		return
	await k.bicara("k09_kaset_sesudah")
	if _putus():
		return
	k.pudar(_musik, -2.0, 2.0)
	_fase = "pesta"
	_atur_tujuan()
	for nama: String in ["bagus", "sari"]:
		(k.orang[nama] as Tokoh).perhatikan(false)
		(k.orang[nama] as Tokoh).main("Joget")


func _sesudah_gol() -> void:
	if _sudah.has("bapak_marsan") and not _sudah.has("gol"):
		_sudah["gol"] = true
		await k.bicara("k09_gol")


# ===================== ABSEN =====================
func _main_absen() -> void:
	var lentera := _di_tangan("Lentera", Vector3(-0.8, -0.74, -1.1))
	k.lampu(lentera, Vector3(0, 0.24, 0), 1.3, 8.0)
	await k.tunggu(0.8)
	if _putus():
		return
	# yang menoleh hanya ke yang menjawab: Kardi berdiri di sebelah pemain
	var pelaku := k.orang.duplicate()
	pelaku.erase("kardi")
	pelaku["sangkar"] = _corong_sangkar
	var naskah: Array = Naskah.CAKAP["k09_absen"].duplicate()
	if _sudah.has("radio"):
		for i in naskah.size():
			if naskah[i][0] == "sari":
				naskah[i] = Naskah.CAKAP["k09_sari_pilek"][0]
	j.mandor.gaya("Bicara")
	var cakap := j.hud.cakap
	await cakap.mainkan(naskah, pelaku, {"kunci": false})
	if _putus():
		return
	await cakap.mainkan(Naskah.CAKAP["k09_absen_rul"], pelaku, {"kunci": false})
	if _putus():
		return
	if "k09_rul_b" in cakap.diambil:
		await k.tunggu(2.6)                # tidak ada yang menjawab
		if _putus():
			return
		await cakap.mainkan(Naskah.CAKAP["k09_rul_sri"], pelaku, {"kunci": false})
		if _putus():
			return
	await cakap.mainkan(Naskah.CAKAP["k09_absen_akhir"], k.orang, {"kunci": false})
	if not _putus():
		lentera.queue_free()


func _susun_absen() -> void:
	Cukil.geser(Cukil.WAKTU["petang"], j.bulan)
	_rapikan(1.3)
	if is_instance_valid(_musik):
		k.pudar(_musik, -60.0, 1.0)
	if _piring != null:
		_piring.queue_free()
		_piring = null
	var p := j.get_node("Panggung") as Node3D
	var putar := p.rotation_degrees.y + 180.0
	for nama: String in DI_PANGGUNG:
		var d: Array = DI_PANGGUNG[nama]
		var t := p.to_global(Vector3(d[0], 0, d[1]))
		var di := Medan.di(t.x, t.z)
		if d[2] == "Duduk":
			_hias("Kursi", di, putar)
		elif d[2] == "Gitar":
			_hias("Peti", di, putar).scale = Vector3(1.0, 0.78, 1.0)
		_orang(nama, di, putar + rad_to_deg(atan2(float(d[0]) - 0.2, 5.0)) * -0.6, d[2]).perhatikan(false)
	if _ada_rendi:
		var t := p.to_global(Vector3(3.0, 0, 5.8))
		_orang("rendi", Medan.di(t.x, t.z), putar).perhatikan(false)
	_kardi(p.to_global(Vector3(-0.42, 0.82, 0.72)), p.rotation_degrees.y, "Diam")
	j.mandor.perhatikan(false)
	k.pindahkan(p.to_global(Vector3(0.62, 0.87, 0.6)), p.rotation.y + PI, -0.24)


# ===================== EMPAT BELAS LAMPU =====================
func _lampu_kamar(n: int) -> LampuMinyak:
	return j.lampu["kamar_%d" % n][0] as LampuMinyak


## Titik di kamar atau beranda kamar ke-n. x dari sudut kamarnya, z dari tengah barak ke arah luar.
func _titik(n: int, x: float, z: float) -> Vector3:
	return (j.bangunan["barak"] as Node3D).to_global(Vector3(Denah.letak_kamar(n).position.x + x, Denah.LANTAI_BARAK, z if n <= 7 else -z))


func _main_lampu() -> void:
	j.pemain.lock_input(false)
	_fase = "lampu"
	k.tujuan = "lampu_bapak"
	_nyalakan_semua()
	while not _putus() and not _lampu_kamar(14).nyala:
		await k.tunggu(0.2)
	if not _putus():
		await _tamu_terakhir()


## Yang menghadap lapangan dulu. Yang di belakang menunggu sampai pemainnya ke sana.
func _nyalakan_semua() -> void:
	for n: int in [1, 3, 7, 2, 6, 4]:
		_nyalakan(n)
		await k.tunggu(2.9)
		if _putus():
			return
	while not _putus() and not _di_utara():
		await k.tunggu(0.2)
	for n: int in [8, 9, 10, 11, 13]:
		if _putus():
			return
		_nyalakan(n)
		await k.tunggu(2.4)


func _di_utara() -> bool:
	return (j.bangunan["barak"] as Node3D).to_local(j.badan.global_position).z < -2.9


func _susun_lampu() -> void:
	Cukil.geser(Cukil.WAKTU["rumah"], j.bulan)
	_rapikan(1.3)
	_suara_malam()
	var b := j.bangunan["barak"] as Node3D
	var hadap := b.rotation_degrees.y
	for n in range(1, 15):
		var d := j.pintu["kamar_%d" % n] as Pintu
		d.atur_kunci(false)
		d.buka(_titik(n, 0.75, 4.2), true)
		_lampu_kamar(n).atur(n == 12)
		var i := 0
		for nama: String in PENGHUNI.get(n, []):
			var x: float = [0.75, 1.5, 0.05][i]
			_orang(nama, _titik(n, x, 3.75 if i == 0 else 3.5), hadap + (180.0 if n <= 7 else 0.0)).perhatikan(false)
			i += 1
	(k.orang["ibu_tua"] as Tokoh).taruh(_titik(5, 1.55, 3.55), deg_to_rad(hadap), "Diam")
	(k.orang["ibu_tua"] as Tokoh).perhatikan(true)
	_orang("yanto_tua", b.to_global(Vector3(-7.7, 0.0, 6.4)), hadap + 200.0)
	if _ada_rendi:
		_orang("rendi", b.to_global(Vector3(-6.4, 0.0, 6.6)), hadap + 160.0)
	k.pulangkan("ratna")
	_hias("Peti", _titik(12, 2.0, 3.45), hadap).scale = Vector3(1.0, 0.78, 1.0)
	_pemain_gitar().taruh(_titik(12, 2.0, 3.62), deg_to_rad(hadap + 180.0), "Gitar")
	_nina_bobo()
	_kardi(_titik(14, 2.45, 3.6), hadap - 100.0)
	var sulut := Vector3(0, 0.18, 0)
	k.tombol(_lampu_kamar(5), sulut, "lampu_sulut", func() -> bool: return _fase == "lampu" and not _lampu_kamar(5).nyala, func() -> void: _sulut(5), 0.7).j_jari = 0.35
	k.tombol(_lampu_kamar(14), sulut, "lampu_sulut", func() -> bool: return _fase == "lampu" and _sudah.has("kamar_akhir") and not _lampu_kamar(14).nyala, func() -> void: _sulut(14), 0.7).j_jari = 0.35
	k.pindahkan(Medan.di(-41.4, -9.6, 0.05), 0.0, 0.1)


func _suara_malam() -> void:
	if _malam == null:
		k.pudar(_burung, -60.0, 1.0)
		_malam = k.suara("night.ogg", -17.0)


func _nina_bobo() -> void:
	if _lagu == null:
		_lagu = k.suara_di(k.orang["tio"], Vector3(0, 1.0, 0), "nina_bobo", -3.0, 9.0, 120.0)
		_lagu.bus = "Music"


## Orangnya masuk, lampunya menyala, lalu ia keluar lagi ke beranda.
func _nyalakan(n: int) -> void:
	var t := k.orang[PENGHUNI[n][0]] as Tokoh
	var l := _lampu_kamar(n)
	_dengar("k09_lampu_%d" % n)
	if n in [4, 11]:
		await k.tunggu(1.8)
	await t.susuri([_titik(n, 0.75, 2.4), _titik(n, 1.75, 2.1)], 1.2)
	if _putus():
		return
	t.hadap_ke(l.global_position)
	await k.tunggu(0.5)
	if _putus():
		return
	Bunyi.di(l.global_position, "korek", -2.0, 40.0)
	await k.tunggu(0.3)
	if _putus():
		return
	l.atur(true)
	await k.tunggu(1.0)
	if _putus() or _fase != "lampu":
		return
	await t.susuri([_titik(n, 0.75, 2.4), _titik(n, 0.75, 3.75)], 1.2)
	if not _putus() and _fase == "lampu":
		t.hadap_ke(_titik(n, 0.75, 9.0))


func _sulut(n: int) -> void:
	var l := _lampu_kamar(n)
	Bunyi.di(l.global_position, "korek", -4.0, 20.0)
	l.atur(true)
	if n == 5:
		_dengar("k09_lampu_5")
		k.tujuan = "lampu_akhir"


# ===================== TAMU YANG TERAKHIR =====================
func _tamu_terakhir() -> void:
	k.tujuan = ""
	var b := j.bangunan["barak"] as Node3D
	var i := 0
	for nama: String in ["ratna", "endang", "dewi"]:
		var g: Vector2 = [Vector2(1.15, -0.75), Vector2.ZERO, Vector2(0.62, 0.3)][i]
		var t := _orang(nama, b.to_global(Vector3(3.5 + g.x, 0.0, -9.6 + g.y)), -60.0)
		t.perhatikan(false)
		if nama == "ratna":
			t.pegang(Aset.buat("Senter"), Vector3(0, 0.06, 0), Vector3(90, 0, 0))
			var s := SpotLight3D.new()
			s.light_color = Color(1.0, 0.93, 0.76)
			s.light_energy = 2.6
			s.spot_range = 11.0
			s.spot_angle = 26.0
			t.add_child(s)
			s.position = Vector3(0.24, 1.05, 0.3)
			s.rotation_degrees = Vector3(-17, 180, 0)
		_menyusul(t, g, 0.35 * i)
		i += 1
	var kepala := k.orang["endang"] as Tokoh
	var t := 0.0
	while not _putus():
		await k.tunggu(0.2)
		t += 0.2
		var dekat := b.to_local(kepala.global_position)
		if t > 3.0 and dekat.x < -5.9 and _di_utara() and not j.hud.cakap.berjalan and j.badan.global_position.distance_to(j.mandor.global_position) < 9.0:
			break
	if _putus():
		return
	_fase = "sela"
	_antre.clear()
	kepala.hadap_ke(j.mandor.global_position)
	(k.orang["dewi"] as Tokoh).hadap_ke(j.mandor.global_position)
	(k.orang["ratna"] as Tokoh).hadap_ke(j.mandor.global_position)
	j.mandor.perhatikan(false)
	j.mandor.pergi(_titik(14, 2.9, 4.15), 0.8, false)
	await j.mandor.sampai
	if _putus():
		return
	j.mandor.rotation.y = atan2(kepala.global_position.x - j.mandor.global_position.x, kepala.global_position.z - j.mandor.global_position.z)
	await k.bicara("k09_endang", {"kunci": false})
	if not _putus():
		await k.tunggu(0.8)


func _menyusul(t: Tokoh, geser: Vector2, sesudah: float) -> void:
	await k.tunggu(sesudah)
	for q: Vector2 in JALAN_TAMU:
		if _putus() or _fase != "lampu":
			return
		var p := (j.bangunan["barak"] as Node3D).to_global(Vector3(q.x + geser.x, 0, q.y + geser.y))
		t.pergi(Medan.di(p.x, p.z), 1.35)
		await t.sampai


# ===================== JAM SEMBILAN =====================
func _main_malam() -> void:
	_fase = "malam"
	j.pemain.lock_input(false)
	await k.tunggu(5.0)
	if _putus():
		return
	await k.dengarkan(Naskah.CAKAP["k09_malam"], 0.9)
	if _putus():
		return
	k.pudar(_lagu, -60.0, 4.0)
	k.pudar(_malam, -60.0, 4.0)
	await k.tunggu(0.8)


func _susun_malam() -> void:
	Cukil.geser(Cukil.WAKTU["rumah"], j.bulan)
	_rapikan(1.3)
	_suara_malam()
	for n in range(1, 15):
		_lampu_kamar(n).atur(true)
	for d: Array in [[-38.0, 8.6, -32.0], [-36.7, 9.1, -55.0], [-46.1, 6.9, 40.0], [-45.0, 6.3, -20.0]]:
		_hias("Kursi", Medan.di(d[0], d[1]), d[2])
	_hias("Tikar", Medan.di(-44.9, 12.3, 0.01), 12.0)
	for d: Array in [[-38.4, 11.35, 0.95], [-44.3, 11.0, 0.0], [-36.0, 7.9, 0.0]]:
		var l := _hias("Lentera", Medan.di(d[0], d[1], d[2]))
		_lampu.append(k.lampu(l, Vector3(0, 0.3, 0), 1.1, 6.5))
	_hias("Ember", Medan.di(-35.1, 10.0))
	for nama: String in DI_MALAM:
		var d: Array = DI_MALAM[nama]
		_orang(nama, Medan.di(d[0], d[1]), d[2], d[3]).perhatikan(false)
	_pemain_gitar()
	_nina_bobo()
	if _ada_rendi:
		_orang("rendi", Medan.di(-32.3, 7.7), -40.0).perhatikan(false)
	_lagu.volume_db = -5.0
	_lagu.unit_size = 14.0
	_kardi(Medan.di(-38.0, 8.6), -32.0, "Duduk")
	j.pemain.duduk = true
	k.pindahkan(Medan.di(-40.35, 13.05, 0.05), -0.12, -0.02)


# ===================== TIAP FRAME =====================
func _process(delta: float) -> void:
	_jalankan_bola(delta)
	if _fase == "bukit":
		_dekat_makam()
	elif _fase == "pesta":
		var lalu := _langit
		_langit = move_toward(_langit, clampf(_obrolan / 14.0, 0.0, 1.0), delta * 0.02)
		if _langit != lalu:
			Cukil.geser(Cukil.campur(Cukil.WAKTU["pagi"], Cukil.WAKTU["pesta"], _langit), j.bulan)
			for l in _lampu:
				l.light_energy = maxf(0.0, _langit - 0.4) * 1.6


## Dipanggil sebelum penutupnya: hari ini tidak bersuara lagi.
func bungkam() -> void:
	for p: Node in [_lagu, _musik, _burung, _malam]:
		if is_instance_valid(p):
			k.pudar(p, -60.0, 1.0)
