class_name MalamAkhir
extends Node
## Malam terakhir, 30 Juni 2009. Mandor demam dan baraknya gelap, jadi pemain yang menyalakan lampunya.
## Sesudah lampu keempat belas orang kantor datang membakar semua yang ada namanya, dan kotak-kotak di
## ruang bawah tanah harus sampai di gerobak sebelum mereka menemukannya. Menjelang pagi gerobaknya
## didorong ke halte, dan di sana pemain yang memutuskan bagaimana ceritanya berakhir.
##
## Tahapnya: cari, lampu, mobil, angkut, dorong, fajar. Semuanya disimpan di data["akhir"].

const BANYAK := 14
const PENUH := 2                       # kotak yang muat di tangan
const GEROBAK := Vector2(9.9, -43.8)
const KARDI := Vector2(11.0, -44.1)
const MASUK := Vector2(8.3, -45.3)     # di kaki tangga dapur: pemain mulai di sini kalau melanjutkan
const DEKAT_KARDI := 5.5               # sejauh ini dari Kardi Rendi tidak menangkap siapa pun
const PARKIR := Vector2(31.4, 24.0)
const HALTE := Vector2(12.5, 20.0)
const DATANG_BUS := Vector2(11.3, 24.3)
const LIHAT := 8                       # di titik TURUN ini Kardi berhenti: dari sini barak paling kelihatan
const LAMA_KOTAK := 12.0               # detik sampai Gunadi mengangkut satu kotak
const LAMA_TANGKAP := 18.0             # waktu yang hilang kalau tertangkap
const TURUN := [Vector2(9.0, -37.2), Vector2(7.6, -34.0), Vector2(2.6, -31.4), Vector2(-2.2, -29.4), Vector2(-4.8, -23.0), Vector2(-7.8, -16.0), Vector2(-8.0, -7.6),
	Vector2(-20.0, -2.0), Vector2(-27.5, -1.0), Vector2(-29.0, 6.0), Vector2(-24.5, 12.3), Vector2(-12.0, 14.8), Vector2(-1.4, 14.0), Vector2(3.2, 16.6), Vector2(8.4, 17.2), Vector2(10.4, 19.2)]
const TUJUAN := {
	"a_cari": ["The barracks are dark tonight. Look for Pak Kardi at the house.", "Malam ini barak gelap. Cari Pak Kardi di rumahnya."],
	"a_kunci": ["Take the ring of room keys from the hall.", "Ambil seikat kunci kamar di aula."],
	"a_lampu": ["Light the lamps in the barracks for him: %d of 14.", "Nyalakan lampu barak buat Pak Kardi: %d dari 14."],
	"a_mobil": ["The men from the office are here. Pak Kardi's waiting at the kitchen door.", "Orang kantor sudah datang. Pak Kardi menunggu di pintu dapur."],
	"a_angkut": ["Carry the boxes from the basement to the cart: %d of 14.", "Angkut kotak dari bawah tanah ke gerobak: %d dari 14."],
	"a_kembali": ["That was the last one. Go back to Pak Kardi.", "Itu yang terakhir. Balik ke Pak Kardi."],
	"a_gudang": ["Rendi didn't lock the door. Get back to the house.", "Pintunya tidak dikunci Rendi. Balik ke rumah."],
	"a_dorong": ["Push the cart to the bus stop. Pak Kardi knows the way.", "Dorong gerobaknya ke halte. Ikuti Pak Kardi."],
}
const HILANG := [" Lost: %d.", " Hilang: %d."]


## Tempat bicara tanpa badan: kepala pemain, atau bantal di ranjang Kardi.
class Mulut extends Node3D:
	func mulut() -> Vector3:
		return global_position


var j: Jelajah
var d: Dictionary                      # data["akhir"]
var gunadi: Tamu = null
var rendi: Tamu = null

var _kepala: Mulut
var _bantal: Mulut
var _gerobak: Node3D = null
var _kotak: Dictionary = {}            # nama -> kotaknya di ruang bawah tanah
var _bawa: Array[String] = []
var _di_tangan: Array[Node3D] = []
var _sibuk := false                    # sebuah adegan sedang berjalan
var _kebal := 0.0
var _di_gudang := false
var _api: Node3D = null
var _api_kuat := 0.0
var _mobil: Node3D = null

var _pos := -1                         # tempat yang sedang digeledah, -1: masih di mobil
var _sisa := 0.0
var _rendi_ke := 0
var _rendi_sisa := 0.0
var _incaran := ""                     # kotak yang sedang diangkut Gunadi
var _sampai_bawah := false
var _heran := false
var _daftar: Array = []

var _mendorong := false
var _arah_gerobak := 0.0
var _roda := 0.0
var _suara_roda: AudioStreamPlayer3D = null
var _ke := 0                           # titik TURUN yang sedang dituju Kardi
var _maju := 0.0                       # 0 malam .. 1 menjelang terbit
var _cerita := 0                       # percakapan di jalan: 0 berangkat, 1 menoleh ke barak, 2 turun, 3 selesai
var _warna_lagi := 0.0


## Dipanggil Jelajah sebelum dunianya dibangun: yang pernah dipasang Mandor sudah tidak ada gunanya.
static func siapkan_data(data: Dictionary) -> void:
	for k: String in ["paku", "lonceng", "gembok"]:
		data[k] = {}
	data["jebakan"] = []
	var a: Dictionary = data["akhir"]
	for k: Array in [["tahap", "cari"], ["lampu", {}], ["aman", {}], ["hangus", {}], ["ampun", false], ["gudang", 0]]:
		if not a.has(k[0]):
			a[k[0]] = k[1]


func _ready() -> void:
	j = Jelajah.ini
	d = j.data["akhir"]
	for id: String in ["depan", "dapur", "kantor"]:
		if j.pintu.has(id):
			(j.pintu[id] as Pintu).ganti_kunci("palang", false)
	for id: String in ["gudang", "kerja", "surat"]:
		if j.pintu.has(id):
			(j.pintu[id] as Pintu).atur_kunci(false)
	j.gantung_gelang(true)
	for n: String in ["aula", "atas", "tidur", "dapur", "beranda"]:
		for l: LampuRumah in j.lampu.get(n, []):
			l.atur(true)
	_kepala = Mulut.new()
	j.pemain.camera_node.add_child(_kepala)
	_bantal = Mulut.new()
	j.add_child(_bantal)
	for k in get_tree().get_nodes_in_group("kotak_balasan"):
		var nama: String = k.get_meta("siapa")
		_kotak[nama] = k
		if d["aman"].has(nama) or d["hangus"].has(nama):
			_hilangkan(nama)
	_mulai_tahap()


func tahap() -> String:
	return d["tahap"]


func _ke_tahap(t: String) -> void:
	d["tahap"] = t
	j._nanti_simpan()


## Dunianya disusun menurut tahap yang tersimpan.
func _mulai_tahap() -> void:
	var t := tahap()
	for n in range(1, 15):
		_lampu(n).atur(d["lampu"].has("kamar_%d" % n) or not t in ["cari", "lampu"])
	if t in ["cari", "lampu"]:
		_kardi_di_ranjang()
		return
	j.detik_malam = 420.0
	_siapkan_gerobak()
	_datangkan_mobil(false)
	if t == "fajar":
		return
	_kardi_di_gerobak()
	_nyalakan_api()
	_datangkan_tamu()
	_pindahkan(MASUK, deg_to_rad(-135.0))
	if t == "dorong":
		_tamu_di_atas()
		_ke_tahap("dorong")
	else:
		_ke_pos(0, true)


func _lampu(n: int) -> LampuMinyak:
	return j.lampu["kamar_%d" % n][0] as LampuMinyak


func _pindahkan(p: Vector2, yaw: float) -> void:
	j.badan.global_position = Medan.di(p.x, p.y, 0.06)
	j.badan.rotation.y = yaw
	j.badan.velocity = Vector3.ZERO
	j.pemain.setelah_dipindah()


func _kaki() -> Vector3:
	return j.badan.global_position


# ===================== DIBACA YANG LAIN =====================
func tujuan() -> String:
	if _sibuk:
		return ""
	match tahap():
		"cari":
			return "a_cari"
		"lampu":
			return "a_lampu" if j.punya("kunci_kamar") else "a_kunci"
		"mobil":
			return "a_mobil"
		"angkut":
			if _di_gudang:
				return "a_gudang"
			return "a_kembali" if _habis() else "a_angkut"
		"dorong":
			return "a_dorong"
	return ""


func kalimat_tujuan(k: String) -> String:
	if not TUJUAN.has(k):
		return ""
	var l := 1 if Loc.lang == "id" else 0
	var s: String = TUJUAN[k][l]
	match k:
		"a_lampu":
			return s % d["lampu"].size()
		"a_angkut":
			return s % d["aman"].size() + (str(HILANG[l]) % d["hangus"].size() if d["hangus"].size() > 0 else "")
	return s


## Yang memeriksa bunyi malam ini; null selama belum ada orang kantor.
func penjaga() -> Tamu:
	return rendi if rendi != null and rendi.awas else null


## Yang paling dekat memergoki pemain, untuk tanda di layar.
func yang_melihat() -> Tamu:
	if penjaga() == null:
		return null
	return gunadi if gunadi.deteksi > rendi.get_detection_level() else rendi


func kebal() -> bool:
	return _sibuk or _kebal > 0.0 or j.hud.cakap.berjalan


func tangan_penuh() -> bool:
	return not _bawa.is_empty() or _mendorong


func faktor_langkah() -> float:
	if _mendorong:
		var maju := Vector3(sin(_arah_gerobak), 0, cos(_arah_gerobak))
		var p := _kaki()
		var turun := Medan.tinggi(p.x, p.z) - Medan.tinggi(p.x + maju.x, p.z + maju.z)
		return clampf(0.35 + turun * 0.6, 0.29, 0.46)
	return [1.0, 0.9, 0.8][mini(_bawa.size(), 2)]


func dekat_kardi(p: Vector3) -> bool:
	return tahap() in ["mobil", "angkut"] and p.distance_to(j.mandor.global_position) < DEKAT_KARDI


func listrik_berubah(hidup: bool) -> void:
	if not hidup and penjaga() != null:
		rendi.panggil(j.genset.global_position, "rendi_listrik")


# ===================== TIAP FRAME =====================
func _process(delta: float) -> void:
	if j.selesai or get_tree().paused:
		return
	_kebal = maxf(_kebal - delta, 0.0)
	_atur_api(delta)
	for i in _di_tangan.size():
		_di_tangan[i].visible = j.pemain.semak == null
		_di_tangan[i].position = Vector3(-j.pemain._ayun.x, -0.62 + 0.202 * i + j.pemain._ayun.y, -0.66)
	if _sibuk:
		return
	match tahap():
		"mobil":
			_jalankan_tamu(delta)
			if _kaki().distance_to(j.mandor.global_position) < 3.6 and not j.hud.cakap.berjalan and not rendi.is_chasing():
				_bicara_di_gerobak()
		"angkut":
			_jalankan_tamu(delta)
			if _di_gudang and _kaki().distance_to(Halaman.LETAK["gudang"]) > 11.0:
				_di_gudang = false
			if _habis() and _kaki().distance_to(j.mandor.global_position) < 4.2 and not j.hud.cakap.berjalan:
				_semua_selesai()
		"dorong":
			_pandu(delta)


func _physics_process(delta: float) -> void:
	if _mendorong and not _sibuk:
		_dorong_gerobak(delta)


## Warna langitnya diatur di sini begitu gerobaknya jalan. Mengembalikan false selama masih malam biasa.
func atur_langit(delta: float) -> bool:
	if not tahap() in ["dorong", "fajar"]:
		return false
	_warna_lagi -= delta
	if _warna_lagi <= 0.0:
		_warna_lagi = 0.25
		Cukil.geser(_langit(_maju), j.bulan)
	return true


## f: 0 malam, 1 menjelang terbit, 1.5 matahari sudah kelihatan.
static func _langit(f: float) -> Dictionary:
	var malam: Dictionary = Cukil.WAKTU["rumah"]
	var subuh: Dictionary = Cukil.WAKTU["dini_hari"]
	var p := Cukil.campur(malam, subuh, clampf(f, 0.0, 1.0)).duplicate()
	# bulan padam dulu, baru cahaya dari timur muncul
	var sisi: Dictionary = malam if f < 0.5 else subuh
	var k := smoothstep(0.0, 0.42, absf(f - 0.5))
	for w: String in ["arah", "light", "bulan", "terang", "besar"]:
		p[w] = sisi[w]
	for w: String in ["energy", "lingkar", "terang_kuat"]:
		p[w] = float(sisi[w]) * k
	p["besar"] = float(sisi["besar"]) * (smoothstep(0.0, 0.3, k) if f < 0.5 else smoothstep(0.95, 1.25, f))
	if f > 1.0:
		var siang: Dictionary = Cukil.WAKTU["pagi"]
		var s := minf((f - 1.0) * 0.9, 0.5)
		for w: String in ["ink", "sky_tint", "haze", "puncak", "tengah", "awan"]:
			p[w] = (p[w] as Color).lerp(siang[w], s)
		p["energy"] = lerpf(p["energy"], float(siang["energy"]), s)
		p["arah"] = (p["arah"] as Vector3) + Vector3(-9.0 * s, 0, 0)
	return p


# ===================== KARDI SAKIT =====================
func _kardi_di_ranjang() -> void:
	var m := j.mandor
	m.visible = true
	m.gaya_akhir(true)
	m.taruh_di(Jelajah.RUMAH + Vector3(6.72, Denah.L2 + 0.56, -0.02), 0.0, "Tidur")
	_bantal.global_position = m.global_position + Vector3(0, 0.42, -0.62)
	var p := Perangkat.baru(_bantal, Vector3.ZERO, func(_p: PemainJelajah) -> String: return Cerita.t("bicara") % Naskah.nama("kardi"),
		func(_p: PemainJelajah) -> void: _bicara_di_ranjang(), Callable(), func(_p: PemainJelajah) -> bool: return tahap() in ["cari", "lampu"] and not _sibuk)
	p.j_jari = 0.45
	p.j_jauh = 3.0


func _bicara_di_ranjang() -> void:
	var kunci := "akhir_ranjang" if tahap() == "cari" else "akhir_ranjang_lagi"
	await j.hud.cakap.mainkan(Naskah.CAKAP[kunci], {"kardi": _bantal})
	if is_inside_tree() and tahap() == "cari":
		_ke_tahap("lampu")


# ===================== EMPAT BELAS LAMPU =====================
## Dipanggil Jelajah setiap kali pemain menyalakan atau meniup lampu barak.
func lampu_barak(l: LampuMinyak) -> void:
	if not tahap() in ["cari", "lampu"]:
		return
	if not l.nyala:
		d["lampu"].erase(l.ruang)
		return
	d["lampu"][l.ruang] = true
	j._nanti_simpan()
	var nama: String = Denah.KAMAR[l.ruang.get_slice("_", 1).to_int() - 1]
	var teks := _permisi(nama)
	j.hud.gumam(teks, 2.2 + teks.length() * 0.055)
	if d["lampu"].size() >= BANYAK and tahap() == "lampu":
		_mobil_datang()


## Salam pemain di tiap kamar. Kabar dari rumahnya ikut kalau suratnya sudah pernah dibaca.
func _permisi(nama: String) -> String:
	var s: Array = Naskah.PERMISI[nama]
	var teks := Naskah.kalimat(s[0])
	var i := 1 if j.data["balasan"].has(nama) else 0
	if nama == "parlin" and Alur.tahu("ratna"):
		i = 2
	if i > 0 and i < s.size():
		teks += " " + Naskah.kalimat(s[i])
	return teks


# ===================== MOBIL DARI KANTOR =====================
func _mobil_datang() -> void:
	_sibuk = true
	await get_tree().create_timer(4.5, false).timeout
	if not is_inside_tree():
		return
	_sibuk = false
	_ke_tahap("mobil")
	j.detik_malam = maxf(j.detik_malam, 420.0)
	_siapkan_gerobak()
	_kardi_di_gerobak()
	_datangkan_mobil(true)
	j.hud.kabar(Cerita.t("a_mobil"), 4.0)


## Mobil dinas datang dari barat lewat jalan besar, berhenti di depan kantor timbang, dan dua orang turun.
func _datangkan_mobil(jalan: bool) -> void:
	_mobil = Aset.buat("Mobil_Dinas")
	j.add_child(_mobil)
	_mobil.rotation.y = PI * 0.5
	if not jalan:
		_mobil.position = Medan.di(PARKIR.x, PARKIR.y)
		return
	_mobil.position = Medan.di(-76.0, PARKIR.y)
	var lampu: Array[Light3D] = []
	for x: float in [-0.7, 0.7]:
		var l := SpotLight3D.new()
		l.light_color = Color(1.0, 0.95, 0.82)
		l.light_energy = 5.0
		l.spot_range = 30.0
		l.spot_angle = 24.0
		_mobil.add_child(l)
		l.position = Vector3(x, 0.8, 2.3)
		l.rotation_degrees = Vector3(-4, 180, 0)
		l.add_child(Cukil.sinar(Color(1.0, 0.95, 0.82), 1.5, true))
		lampu.append(l)
	var mesin := AudioStreamPlayer3D.new()
	mesin.stream = Bunyi.ambil("mesin")
	mesin.bus = "SFX"
	mesin.volume_db = -5.0
	mesin.unit_size = 11.0
	mesin.max_distance = 150.0
	mesin.pitch_scale = 1.25
	mesin.finished.connect(mesin.play)
	_mobil.add_child(mesin)
	mesin.play()
	var tw := create_tween()
	tw.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_method(func(x: float) -> void: _mobil.position = Medan.di(x, PARKIR.y), -76.0, PARKIR.x, 13.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished
	if not is_inside_tree():
		return
	tw = create_tween()
	tw.tween_property(mesin, "volume_db", -40.0, 0.8)
	tw.tween_callback(mesin.queue_free)
	_datangkan_tamu()
	gunadi.taruh(Medan.di(PARKIR.x - 0.6, PARKIR.y - 1.8), PI)
	rendi.taruh(Medan.di(PARKIR.x + 1.0, PARKIR.y - 1.7), PI - 0.7)
	Bunyi.di(_mobil.position + Vector3.UP, "pintu_tutup", 0.0, 90.0, 0.7)
	j.babak.gumam("mobil", Naskah.GUMAM["mobil"], Callable(), 16.0, {"gunadi": gunadi, "rendi": rendi})
	await get_tree().create_timer(17.0, false).timeout
	if not is_inside_tree():
		return
	for l in lampu:
		l.queue_free()
	_nyalakan_api()
	_ke_pos(0)


func _datangkan_tamu() -> void:
	if gunadi != null:
		return
	gunadi = Tamu.datang("gunadi")
	rendi = Tamu.datang("rendi")
	for t: Tamu in [gunadi, rendi]:
		j.add_child(t)
		t.taruh(Medan.di(PARKIR.x, PARKIR.y - 2.0), PI)


# ===================== TONG YANG TERBAKAR =====================
func _nyalakan_api() -> void:
	if _api != null:
		return
	_api = Node3D.new()
	j.add_child(_api)
	_api.global_position = _tong() + Vector3.UP * 0.86
	for i in 5:
		var lidah := MeshInstance3D.new()
		var m := CylinderMesh.new()
		m.top_radius = 0.0
		m.bottom_radius = [0.20, 0.13, 0.12, 0.11, 0.09][i]
		m.height = [0.74, 0.62, 0.55, 0.48, 0.42][i]
		m.radial_segments = 6
		m.rings = 1
		lidah.mesh = m
		lidah.material_override = Rakit.bahan("cukil_nyala", Color("#ffcf6b") if i == 0 else Color("#ff9a3c"))
		lidah.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_api.add_child(lidah)
		lidah.position = Vector3(cos(i * 1.7) * 0.12, m.height * 0.5, sin(i * 1.7) * 0.12) if i > 0 else Vector3(0, m.height * 0.5, 0)
	var l := OmniLight3D.new()
	l.name = "Cahaya"
	l.light_color = Color(1.0, 0.62, 0.28)
	l.omni_range = 11.0
	_api.add_child(l)
	l.position.y = 0.7
	l.add_child(Cukil.sinar(Color(1.0, 0.62, 0.28), 1.7))
	var s := AudioStreamPlayer3D.new()
	s.stream = Bunyi.ambil("api")
	s.bus = "SFX"
	s.volume_db = -5.0
	s.unit_size = 4.0
	s.max_distance = 40.0
	s.finished.connect(s.play)
	_api.add_child(s)
	s.play()


static func _tong() -> Vector3:
	return Halaman.LETAK["kantor"] + Vector3(-2.7, 0, -0.8)


## Tiap kali Rendi memasukkan seikat kertas, apinya naik sebentar.
func _atur_api(delta: float) -> void:
	if _api == null:
		return
	_api_kuat = move_toward(_api_kuat, 0.0, delta * 0.35)
	var w := Time.get_ticks_msec() * 0.001
	var besar := 0.85 + _api_kuat * 0.8
	for i in 5:
		var n := _api.get_child(i) as MeshInstance3D
		n.scale = Vector3(0.9 + _api_kuat * 0.4, besar * (0.8 + 0.25 * sin(w * (7.0 + i * 1.9) + i * 2.1)), 0.9 + _api_kuat * 0.4)
		n.rotation = Vector3(0.12 * sin(w * 5.1 + i), 0, 0.12 * cos(w * 4.3 + i * 1.3))
	(_api.get_node("Cahaya") as OmniLight3D).light_energy = (1.5 + _api_kuat * 1.6) * (0.9 + 0.1 * sin(w * 11.0) * sin(w * 3.7))


# ===================== YANG MEREKA GELEDAH =====================
## g: tempat Gunadi [titik, putar, gerak]. r: tempat-tempat Rendi, ditambah lamanya, diulang terus.
func _daftar_pos() -> Array:
	if not _daftar.is_empty():
		return _daftar
	var r := Jelajah.RUMAH
	var k: Vector3 = Halaman.LETAK["kantor"]
	var tong := _tong()
	_daftar = [
		{"id": "kantor", "lama": 24.0, "g": [k + Vector3(-0.9, 0.15, -0.7), PI, "Cari"],
			"r": [[Medan.di(tong.x + 0.1, tong.z + 0.95), PI, "Cari", 7.0], [Medan.di(k.x - 1.0, k.z + 2.6), PI, "Diam", 3.0]]},
		{"id": "barak", "lama": 20.0, "g": [_kamar(4), 0.6, "Cari"], "r": [[_kamar(6), 0.4, "Cari", 9.0], [_kamar(2), -0.5, "Cari", 9.0]]},
		{"id": "kerja", "lama": 34.0, "g": [r + Vector3(-4.9, Denah.L1, -4.25), PI, "Cari"],
			"r": [[r + Vector3(-0.5, Denah.L1, 4.3), 0.0, "Diam", 7.0], [r + Vector3(-4.7, Denah.L1, 2.4), -PI * 0.5, "Cari", 9.0], [r + Vector3(4.0, Denah.L1, 4.7), PI * 0.5, "Cari", 9.0]]},
		{"id": "surat", "lama": 32.0, "g": [r + Vector3(-5.35, Denah.L2, 4.1), 0.0, "Cari"],
			"r": [[r + Vector3(4.9, Denah.L2, 2.2), 0.4, "Cari", 9.0], [r + Vector3(-4.6, Denah.L2, -2.6), PI, "Cari", 9.0], [r + Vector3(-0.8, Denah.L2, 4.6), 0.0, "Diam", 6.0]]},
		{"id": "bawah", "lama": 0.0, "g": [r + Vector3(-0.2, Denah.L0, 4.6), -PI * 0.5, "Cari"],
			"r": [[r + Vector3(-0.4, Denah.L1, 2.4), PI, "Diam", 9.0], [r + Vector3(0.0, Denah.L1, 4.7), 0.0, "Diam", 8.0], [r + Vector3(-4.7, Denah.L1, 2.4), -PI * 0.5, "Cari", 9.0]]},
	]
	return _daftar


func _kamar(n: int) -> Vector3:
	return j.mandor._depan_lampu(n)


func _ke_pos(i: int, langsung: bool = false) -> void:
	var daftar := _daftar_pos()
	_pos = mini(i, daftar.size() - 1)
	var p: Dictionary = daftar[_pos]
	_sisa = p["lama"]
	_rendi_ke = 0
	_rendi_sisa = p["r"][0][3]
	_incaran = ""
	for t: Tamu in [gunadi, rendi]:
		t.awas = true
		var ke: Array = p["g"] if t == gunadi else p["r"][0]
		if langsung:
			t.taruh(ke[0], ke[1], ke[2])
		t.tuju(ke[0], ke[1], ke[2])
	if langsung or _pos == 0:
		return
	var id: String = p["id"]
	j.hud.kabar(Cerita.t("a_" + id), 4.0)
	if not j.babak.bergumam():
		gunadi.kata("gunadi_" + id, 0.0)
	if id in ["barak", "kerja"]:
		_kardi_bilang("kardi_" + id)


## Kardi memberi tahu kalau pemain sedang di dekat gerobak.
func _kardi_bilang(kunci: String) -> void:
	if _kaki().distance_to(j.mandor.global_position) < 11.0:
		j.babak.gumam(kunci, [Naskah.TAMU[kunci][0]])


func _jalankan_tamu(delta: float) -> void:
	if _pos < 0:
		return
	var p: Dictionary = _daftar_pos()[_pos]
	if not rendi.sibuk() and rendi.di_tempat():
		if _pos == 0 and _rendi_ke == 0 and _rendi_sisa < 5.0 and _rendi_sisa + delta >= 5.0:
			_api_kuat = 1.0
			Bunyi.di(_tong(), "tiup", -4.0, 40.0, 0.6)
		_rendi_sisa -= delta
		if _rendi_sisa <= 0.0:
			_rendi_ke = (_rendi_ke + 1) % (p["r"] as Array).size()
			var ke: Array = p["r"][_rendi_ke]
			_rendi_sisa = ke[3]
			rendi.tuju(ke[0], ke[1], ke[2])
	if tahap() != "angkut":
		return
	if p["id"] == "bawah":
		_jarah(delta)
	elif gunadi.di_tempat() and not rendi.sibuk():     # selama Rendi pergi, Gunadi menunggunya
		_sisa -= delta
		if _sisa <= 0.0:
			_ke_pos(_pos + 1)


## Di ruang bawah tanah Gunadi mengangkut kotaknya satu per satu, mulai dari yang paling dekat tangga.
func _jarah(delta: float) -> void:
	if _incaran == "":
		for i in range(BANYAK - 1, -1, -1):
			if _ada(Cerita.ORANG[i]):
				_incaran = Cerita.ORANG[i]
				break
		if _incaran == "":
			return
		var k: Node3D = _kotak[_incaran]
		var depan := k.global_basis.z
		var t := k.global_position + depan * 0.85
		t.y = Jelajah.RUMAH.y + Denah.L0
		gunadi.tuju(t, atan2(-depan.x, -depan.z), "Cari")
		_sisa = LAMA_KOTAK
	elif not _ada(_incaran):
		_incaran = ""
		if not _heran and gunadi.di_tempat():
			_heran = true
			gunadi.kata("gunadi_hilang", 0.0)
	elif gunadi.di_tempat():
		if not _sampai_bawah:
			_sampai_bawah = true
			gunadi.kata("gunadi_karung", 0.0)
		_sisa -= delta
		if _sisa <= 0.0:
			_rugi(_incaran)
			Bunyi.di(gunadi.global_position + Vector3.UP, "bungkus", -4.0, 26.0)
			_incaran = ""


## Dipanggil Gunadi yang melihat pemain.
func gunadi_melihat(t: Vector3) -> void:
	rendi.panggil(t)


func rendi_bertemu_kardi() -> void:
	rendi.kata("rendi_kardi", 0.0)
	_kebal = 6.0


# ===================== KOTAK =====================
func _ada(nama: String) -> bool:
	return _kotak.has(nama) and (_kotak[nama] as Node3D).visible


func _hilangkan(nama: String) -> void:
	(_kotak[nama] as Node3D).visible = false


func _habis() -> bool:
	return d["aman"].size() + d["hangus"].size() >= BANYAK


func boleh_ambil() -> bool:
	return tahap() == "angkut" and not _sibuk


func ajakan_kotak(nama: String) -> String:
	if _bawa.size() >= PENUH:
		return Cerita.t("a_penuh")
	return Cerita.t("a_ambil") % Naskah.nama(nama)


func tahan_kotak() -> float:
	return -1.0 if _bawa.size() >= PENUH else 0.45


func ambil_kotak(nama: String) -> void:
	if _bawa.size() >= PENUH or not _ada(nama):
		return
	j.pemain.pilih_ketapel(false)
	j.pemain.jatuhkan()
	_hilangkan(nama)
	_bawa.append(nama)
	Bunyi.ui("ambil", -6.0, 0.8)
	_susun_tangan()


func _susun_tangan() -> void:
	for n in _di_tangan:
		n.queue_free()
	_di_tangan.clear()
	for i in _bawa.size():
		var n := Aset.buat("Kotak_Surat", true)
		n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		j.pemain.camera_node.add_child(n)
		n.rotation.y = 0.05 - 0.09 * i
		_di_tangan.append(n)


func _rugi(nama: String) -> void:
	_hilangkan(nama)
	d["hangus"][nama] = true
	j._nanti_simpan()
	j.hud.kabar(Cerita.t("a_hangus") % Naskah.nama(nama), 4.0)


# ===================== GEROBAK DI PINTU DAPUR =====================
func _siapkan_gerobak() -> void:
	if _gerobak != null:
		return
	_gerobak = Aset.buat("Gerobak")
	j.add_child(_gerobak)
	_gerobak.position = Medan.di(GEROBAK.x, GEROBAK.y)
	var i := 0
	for n: String in Cerita.ORANG:
		if d["aman"].has(n):
			_tumpuk(i)
			i += 1
	var p := Perangkat.baru(_gerobak, Vector3(0, 0.72, -0.05), func(_p: PemainJelajah) -> String: return Cerita.t("a_dorong" if tahap() == "dorong" else "a_taruh"),
		func(_p: PemainJelajah) -> void: _pakai_gerobak(), Callable(),
		func(_p: PemainJelajah) -> bool: return not _sibuk and ((tahap() == "angkut" and not _bawa.is_empty()) or (tahap() == "dorong" and not _mendorong)))
	p.j_jari = 0.55
	p.j_jauh = 3.0


## Dua berjajar, tiga ke belakang, tiga susun.
func _tumpuk(i: int) -> void:
	var n := Aset.buat("Kotak_Surat")
	n.name = "Kotak_%d" % i
	_gerobak.add_child(n)
	var susun := i / 6
	n.position = Vector3(-0.135 if i % 2 == 0 else 0.135, 0.46 + 0.203 * susun, 0.1 + ((i % 6) / 2 - 1) * 0.37 if susun < 2 else 0.1)
	n.rotation.y = PI * 0.5 + 0.06 * sin(i * 2.7)


func _kardi_di_gerobak() -> void:
	var m := j.mandor
	m.visible = true
	m.gaya_akhir(true)
	m.taruh_di(Medan.di(KARDI.x, KARDI.y), -PI * 0.5, "Diam")
	m.perhatikan(true)
	var p := Perangkat.baru(m, Vector3(0, 1.2, 0.1), func(_p: PemainJelajah) -> String: return Cerita.t("bicara") % Naskah.nama("kardi"),
		func(_p: PemainJelajah) -> void: _pergi_sekarang(), Callable(),
		func(_p: PemainJelajah) -> bool: return tahap() == "angkut" and not _sibuk and _bawa.is_empty() and not _habis())
	p.j_jari = 0.42
	p.j_jauh = 2.8


func _bicara_di_gerobak() -> void:
	_sibuk = true
	await j.hud.cakap.mainkan(Naskah.CAKAP["akhir_gerobak"], {"kardi": j.mandor})
	if not is_inside_tree():
		return
	_sibuk = false
	_ke_tahap("angkut")


func _pakai_gerobak() -> void:
	if tahap() == "dorong":
		_mulai_dorong()
		return
	var baris := []
	for nama in _bawa:
		_tumpuk(d["aman"].size())
		d["aman"][nama] = true
		baris.append(Naskah.KOTAK[nama])
	_bawa.clear()
	_susun_tangan()
	Bunyi.di(_gerobak.global_position + Vector3.UP * 0.6, "taruh", -3.0, 20.0)
	j._nanti_simpan()
	if not _habis():
		j.babak.gumam("kotak", baris)


## Pemain mengajak Kardi pergi sebelum semua kotaknya terangkut.
func _pergi_sekarang() -> void:
	var cakap := j.hud.cakap
	await cakap.mainkan(Naskah.CAKAP["akhir_cukup"], {"kardi": j.mandor})
	if not is_inside_tree() or not cakap.diambil.has("akhir_yakin"):
		return
	for n: String in Cerita.ORANG:
		if not d["aman"].has(n) and not d["hangus"].has(n):
			_hilangkan(n)
			d["hangus"][n] = true
	_semua_selesai()


# ===================== TERTANGKAP RENDI =====================
func ketangkap() -> void:
	if _sibuk or not tahap() in ["mobil", "angkut"]:
		return
	_sibuk = true
	var p := _kaki()
	j.pemain.lock_input(true)
	if j.pemain.semak != null:
		j.pemain.keluar_semak()
	var ke := p - rendi.global_position
	var berdua := _gunadi_melihat_ini(p)
	rendi.pentas(rendi.global_position, atan2(ke.x, ke.z))
	if berdua:
		ke = p - gunadi.global_position
		gunadi.pentas(gunadi.global_position, atan2(ke.x, ke.z))
	await get_tree().create_timer(0.4, false).timeout
	if not is_inside_tree():
		return
	var orang := {"rendi": rendi, "gunadi": gunadi}
	if not d["ampun"] and not berdua:
		await j.hud.cakap.mainkan(Naskah.CAKAP["akhir_ampun"], orang)
		if not is_inside_tree():
			return
		d["ampun"] = true
		j._nanti_simpan()
		_kebal = 10.0
		rendi.lanjut()
		_sibuk = false
		return
	var kunci := "akhir_tangkap_lagi"
	if berdua:
		kunci = "akhir_tangkap" if int(d["gudang"]) == 0 else "akhir_tangkap_dua"
	elif int(d["gudang"]) > 0:
		kunci = "akhir_tangkap_tiga"
	await j.hud.cakap.mainkan(Naskah.CAKAP[kunci], orang, {"kunci": false})
	if not is_inside_tree():
		return
	d["gudang"] = int(d["gudang"]) + 1
	await j.hud.sela("", Cerita.t("a_kartu_gudang"), _di_dalam_gudang, 4.0)
	if not is_inside_tree():
		return
	_di_gudang = true
	_sibuk = false
	_kebal = 4.0
	j.pemain.lock_input(false)


## Rendi hanya berani melepas kalau atasannya tidak ada di ruangan yang sama.
func _gunadi_melihat_ini(p: Vector3) -> bool:
	var g := gunadi.global_position
	if g.distance_to(p) > 8.0 or absf(g.y - p.y) > 1.6:
		return false
	var sinar := PhysicsRayQueryParameters3D.create(g + Vector3.UP * 1.6, p + Vector3.UP * 1.2, Benda.LAPIS_DUNIA, [j.badan.get_rid()])
	return j.get_world_3d().direct_space_state.intersect_ray(sinar).is_empty()


func _di_dalam_gudang() -> void:
	for nama in _bawa:
		d["hangus"][nama] = true
	_bawa.clear()
	_susun_tangan()
	j._nanti_simpan()
	var pintu: Pintu = j.pintu["gudang"]
	pintu.atur_kunci(false)
	pintu.tutup(true)
	var g: Vector3 = Halaman.LETAK["gudang"]
	j.badan.global_position = g + Vector3(-1.0, 0.18, 1.6)
	j.badan.rotation.y = PI
	j.badan.velocity = Vector3.ZERO
	j.pemain.setelah_dipindah()
	_sisa -= LAMA_TANGKAP
	for t: Tamu in [gunadi, rendi]:
		t.lanjut()
		if t._tempat.size() == 3:
			t.global_position = t._tempat[0]
			t.reset_physics_interpolation()


# ===================== BERANGKAT =====================
func _semua_selesai() -> void:
	_sibuk = true
	j.babak.hentikan_gumam()
	for t: Tamu in [gunadi, rendi]:
		t.tenangkan()
	var naskah: Array = []
	var hilang: Array[String] = []
	for n: String in Cerita.ORANG:
		if d["hangus"].has(n):
			hilang.append(n)
	if d["aman"].is_empty():
		naskah = Naskah.CAKAP["akhir_kosong"]
	elif hilang.is_empty():
		naskah = Naskah.CAKAP["akhir_lengkap"]
	else:
		var s: Array = Naskah.CAKAP["akhir_sebagian"]
		naskah = [s[0], ["aku"] + Naskah.sebut(hilang)] + s.slice(1)
	await j.hud.cakap.mainkan(naskah, {"kardi": j.mandor}, {"kunci": false})
	if not is_inside_tree():
		return
	await j.hud.sela("", Cerita.t("a_kartu_tunggu"), _sesudah_menunggu, 5.0)
	if not is_inside_tree():
		return
	j.pemain.lock_input(false)
	_sibuk = false


func _sesudah_menunggu() -> void:
	_ke_tahap("dorong")
	_tamu_di_atas()
	_pindahkan(MASUK + Vector2(0.6, 0.4), deg_to_rad(-140.0))
	Cukil.geser(_langit(0.0), j.bulan)


## Dari halaman kedua senternya kelihatan di jendela lantai atas.
func _tamu_di_atas() -> void:
	for t: Tamu in [gunadi, rendi]:
		t.awas = false
	gunadi.pentas(Jelajah.RUMAH + Vector3(-5.35, Denah.L2, 4.1), 0.0, "Cari")
	rendi.pentas(Jelajah.RUMAH + Vector3(5.0, Denah.L2, 3.4), 0.0, "Cari")


func _mulai_dorong() -> void:
	_mendorong = true
	_arah_gerobak = _gerobak.rotation.y
	_ke = 0
	j.mandor.perhatikan(false)
	j.pemain.pilih_ketapel(false)
	if _gerobak.get_node_or_null("Ketik") == null:
		var t := Aset.buat("Mesin_Tik")
		t.name = "Ketik"
		_gerobak.add_child(t)
		# di baris yang tumpukannya paling rendah, dan kalau sama tinggi di dekat rodanya
		var n: int = d["aman"].size()
		var tinggi := 3
		for baris: int in [2, 1, 0]:
			var susun := 0
			for i in n:
				if (i / 6 < 2 and (i % 6) / 2 == baris) or (i / 6 >= 2 and baris == 1):
					susun = i / 6 + 1
			if susun < tinggi:
				tinggi = susun
				t.position = Vector3(0, 0.46 + 0.203 * susun, 0.1 + (baris - 1) * 0.37)
		t.rotation.y = PI
	_suara_roda = AudioStreamPlayer3D.new()
	_suara_roda.stream = Bunyi.ambil("gerobak")
	_suara_roda.bus = "SFX"
	_suara_roda.volume_db = -60.0
	_suara_roda.unit_size = 4.0
	_suara_roda.finished.connect(_suara_roda.play)
	_gerobak.add_child(_suara_roda)
	_suara_roda.play()
	_cerita = 0
	_bercerita("jalan")


func _bercerita(kunci: String) -> void:
	j.babak.gumam(kunci, Naskah.GUMAM[kunci], func(_d: Dictionary) -> void: _cerita += 1, 18.0, {"kardi": j.mandor, "aku": _kepala})


## Gerobaknya ikut di depan pemain. Selama berdiri diam pemain bebas menoleh.
func _dorong_gerobak(delta: float) -> void:
	var p := _kaki()
	var laju := Vector2(j.badan.velocity.x, j.badan.velocity.z).length()
	if laju > 0.25:
		_arah_gerobak = rotate_toward(_arah_gerobak, j.pemain.yaw + PI, minf(laju, 3.0) * 0.8 * delta)
		var maju := Vector3(sin(_arah_gerobak), 0, cos(_arah_gerobak))
		var c := p + maju * 1.32
		var depan := Medan.tinggi(c.x + maju.x * 0.55, c.z + maju.z * 0.55)
		var belakang := Medan.tinggi(c.x - maju.x * 0.6, c.z - maju.z * 0.6)
		_roda += laju * delta
		# gagangnya terangkat, jadi bertumpu di roda depan
		var angkat := 0.07 + 0.008 * sin(_roda * 9.0)
		_gerobak.global_position = Vector3(c.x, lerpf(depan, belakang, 0.5) + 0.7 * angkat, c.z)
		_gerobak.rotation = Vector3(atan2(belakang - depan, 1.15) + angkat, _arah_gerobak, 0.012 * sin(_roda * 6.1))
	_suara_roda.volume_db = move_toward(_suara_roda.volume_db, -7.0 if laju > 0.25 else -60.0, delta * (120.0 if laju > 0.25 else 160.0))
	_suara_roda.pitch_scale = clampf(0.75 + laju * 0.14, 0.75, 1.25)


## Kardi berjalan di depan dan menunggu kalau pemain tertinggal.
func _pandu(_delta: float) -> void:
	var m := j.mandor
	if not _mendorong:
		return
	var p := _kaki()
	var jarak := Vector2(m.global_position.x - p.x, m.global_position.z - p.z).length()
	var t: Vector2 = TURUN[_ke]
	var sisa := Vector2(m.global_position.x - t.x, m.global_position.z - t.y).length()
	if sisa < 0.9:
		if _ke == LIHAT and _cerita < 2:
			_menoleh(jarak)
			return
		if _ke < TURUN.size() - 1:
			_ke += 1
			return
		m.berhenti()
		m.perhatikan(true)
		if Vector2(p.x - t.x, p.z - t.y).length() < 4.6 and not j.hud.cakap.berjalan and not j.babak.bergumam():
			_sampai_di_halte()
		return
	if jarak > 9.0:
		m.berhenti()
		m.perhatikan(true)
	elif jarak < 6.5 or m._adegan_ke != Vector3.INF:
		m.perhatikan(false)
		# pergi() menghitung jalurnya dari awal lagi, jadi hanya dipanggil kalau tujuannya ganti
		var ke := Medan.di(t.x, t.y)
		if m._adegan_ke != ke:
			m.pergi(ke, 1.75, false)
		m._adegan_laju = 2.15 if jarak < 4.0 else 1.75
	if _cerita == 2 and _ke > LIHAT and not j.babak.bergumam():
		_bercerita("jalan_turun")
	# langitnya mengikuti jalan yang sudah ditempuh, tidak pernah mundur
	_maju = maxf(_maju, 0.86 * (_ke + clampf(1.0 - sisa / 8.0, 0.0, 1.0)) / TURUN.size())


## Di lereng Kardi berhenti dan menghadap barak sampai ceritanya selesai.
func _menoleh(jarak: float) -> void:
	var m := j.mandor
	m.berhenti()
	m.perhatikan(false)
	var ke: Vector3 = Halaman.LETAK["barak"] - m.global_position
	m.rotation.y = lerp_angle(m.rotation.y, atan2(ke.x, ke.z), 0.06)
	if _cerita == 1 and jarak < 6.0 and not j.babak.bergumam():
		_bercerita("jalan_barak")


# ===================== SATU JULI =====================
func _sampai_di_halte() -> void:
	_sibuk = true
	_mendorong = false
	_suara_roda.stop()
	j.babak.hentikan_gumam()
	j.pemain.lock_input(true)
	_ke_tahap("fajar")
	j.simpan()
	var l := 1 if Loc.lang == "id" else 0
	await j.hud.sela(["1 July 2009", "1 Juli 2009"][l], Cerita.t("a_kartu_fajar"), _susun_fajar, 4.4)
	if is_inside_tree():
		_fajar()


## Permainannya ditinggal sesudah sampai di halte: langsung ke paginya.
func lanjut_fajar() -> void:
	_sibuk = true
	j.pemain.lock_input(true)
	_susun_fajar()
	var l := 1 if Loc.lang == "id" else 0
	await j.hud.awal_kenangan(["1 July 2009", "1 Juli 2009"][l], Cerita.t("a_kartu_fajar"))
	if is_inside_tree():
		_fajar()


func _susun_fajar() -> void:
	_maju = 1.0
	Cukil.geser(_langit(_maju), j.bulan)
	var m := j.mandor
	m.visible = true
	m.gaya_akhir(true)
	m.perhatikan(false)
	m.taruh_di(Medan.di(HALTE.x - 0.6, HALTE.y - 0.38), 0.0, "Duduk")
	_gerobak.global_position = Medan.di(8.9, 19.5)
	_gerobak.rotation = Vector3(0, deg_to_rad(80.0), 0)
	_pindahkan(Vector2(10.7, 21.7), deg_to_rad(-30.0))
	for t: Tamu in [gunadi, rendi]:
		if t != null:
			t.visible = false
	for n in range(1, 15):
		_lampu(n).atur(true)
	var burung := AudioStreamPlayer.new()
	burung.stream = Bunyi.ambil("bird")
	burung.bus = "SFX"
	burung.volume_db = -14.0
	burung.finished.connect(burung.play)
	add_child(burung)
	burung.play()


func _tunggu(detik: float) -> void:
	await get_tree().create_timer(detik, false).timeout


func _orang(nama: String, p: Vector2, putar: float) -> Tokoh:
	var t := Tokoh.buat(nama)
	j.add_child(t)
	t.taruh(Medan.di(p.x, p.y), putar)
	return t


func _fajar() -> void:
	var cakap := j.hud.cakap
	var m := j.mandor
	var terang := create_tween()
	terang.tween_property(self, "_maju", 1.5, 70.0)
	await cakap.mainkan(Naskah.CAKAP["fajar_bangku"], {"kardi": m}, {"kunci": false})
	if not is_inside_tree():
		return
	# bus yang jam enam
	var b := Babak.buat_bus(j)
	var bus: Node3D = b["bus"]
	var pintu: Node3D = b["pintu"]
	bus.position = Medan.di(-66.0, DATANG_BUS.y)
	Bunyi.di(bus.position + Vector3.UP * 2.0, "klakson", 4.0, 160.0)
	var tw := create_tween()
	tw.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_method(func(x: float) -> void: bus.position = Medan.di(x, DATANG_BUS.y), -66.0, DATANG_BUS.x, 8.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished
	if not is_inside_tree():
		return
	Bunyi.di(bus.position + Vector3(2.3, 1.4, -1.1), "pintu_bus", -3.0, 40.0)
	if pintu:
		create_tween().tween_property(pintu, "rotation:y", deg_to_rad(-82.0), 0.8).set_trans(Tween.TRANS_SINE)
	m.taruh_di(Medan.di(HALTE.x - 0.7, HALTE.y + 0.9), 0.3, "Diam")
	await _tunggu(0.9)
	var naskah: Array = Naskah.CAKAP["fajar"]
	await cakap.mainkan(naskah.slice(0, 2), {"yanto": b["supir"], "kardi": m}, {"kunci": false})
	if not is_inside_tree():
		return
	(b["supir"] as Node3D).visible = false
	var yanto := _orang("yanto_tua", Vector2(13.8, 22.7), PI)
	yanto.pergi(Medan.di(12.9, 21.6), 1.3)
	await yanto.sampai
	yanto.hadap_ke(m.global_position)
	await cakap.mainkan(naskah.slice(2), {"yanto": yanto, "kardi": m}, {"kunci": false})
	if not is_inside_tree():
		return
	Alur.catat("yanto")
	# Ratna turun dari pintu yang sama
	var ratna := _orang("ratna", Vector2(13.8, 22.8), PI)
	ratna.pergi(Medan.di(13.9, 21.0), 1.3)
	await ratna.sampai
	ratna.hadap_ke(_kaki())
	var punya: bool = j.data["milik"].has("parlin")
	if punya:
		ratna.pegang(Aset.buat("Sepatu_Merah"), Vector3(-0.04, 0.12, -0.13), Vector3(180, 0, 0))
	await cakap.mainkan(Naskah.CAKAP["fajar_ratna_punya" if punya else "fajar_ratna"], {"ratna": ratna, "kardi": m}, {"kunci": false})
	if not is_inside_tree():
		return
	if not d["aman"].is_empty():
		await j.hud.sela("", Cerita.t("a_kartu_muat"), func() -> void:
			for n in _gerobak.get_children():
				if str(n.name).begins_with("Kotak_") or str(n.name) == "Ketik":
					n.visible = false, 3.6)
		if not is_inside_tree():
			return
	await _gunadi_menyusul(yanto)
	if not is_inside_tree():
		return
	var orang := {"yanto": yanto, "kardi": m, "ratna": ratna}
	await cakap.mainkan(Naskah.CAKAP["fajar_tanya"], orang, {"kunci": false})
	if not is_inside_tree():
		return
	await _pilih(orang)


func _gunadi_menyusul(yanto: Tokoh) -> void:
	_datangkan_tamu()
	for t: Tamu in [gunadi, rendi]:
		t.awas = false
		t.visible = true
		t.senter(false)
	gunadi.pentas(Medan.di(-2.0, 15.0), PI * 0.5)
	rendi.pentas(Medan.di(-3.4, 14.0), PI * 0.5)
	rendi.susuri([Medan.di(3.0, 16.4), Medan.di(6.9, 18.0)], 2.9, "Lari")
	await gunadi.susuri([Medan.di(3.2, 17.0), Medan.di(8.2, 21.0)], 2.9, "Lari")
	if not is_inside_tree():
		return
	gunadi.hadap_ke(j.mandor.global_position)
	rendi.hadap_ke(j.mandor.global_position)
	var orang := {"yanto": yanto, "kardi": j.mandor, "gunadi": gunadi, "rendi": rendi}
	await j.hud.cakap.mainkan(Naskah.CAKAP["fajar_gunadi_kosong" if d["aman"].is_empty() else "fajar_gunadi"], orang, {"kunci": false})
	if is_inside_tree() and d["ampun"]:
		await j.hud.cakap.mainkan(Naskah.CAKAP["fajar_rendi"], orang, {"kunci": false})


## Ajakan ke kebun hanya berlaku kalau semua kotaknya selamat.
func _pilih(orang: Dictionary) -> void:
	var cakap := j.hud.cakap
	var tawaran: Array = Naskah.CAKAP["fajar_pilihan"][0][1]
	while is_inside_tree():
		await cakap.mainkan([["?", tawaran, "sekali"]], orang, {"kunci": false})
		if not is_inside_tree() or cakap.diambil.is_empty():
			return
		var pilih: String = cakap.diambil[0]
		if pilih == "pilih_undang" and not d["hangus"].is_empty():
			await cakap.mainkan(Naskah.CAKAP["pilih_undang_tidak"], orang, {"kunci": false})
			tawaran = tawaran.filter(func(t: Array) -> bool: return t[2] != "pilih_undang")
			continue
		if pilih == "pilih_undang":
			await cakap.mainkan(Naskah.CAKAP["pilih_undang_ya"], orang, {"kunci": false})
		if is_inside_tree():
			_tamat(pilih.trim_prefix("pilih_"))
		return


## akhir: "bilang", "tulis", atau "undang". Yang terakhir masih ada harinya sendiri, dijalani seperti kenangan.
func _tamat(akhir: String) -> void:
	j.selesai = true
	j.pemain.lock_input(true)
	var hangus: Array = (d["hangus"] as Dictionary).keys()
	j.data["tamat"][akhir] = true
	j.data["akhir"] = {"tahap": "undang", "ampun": d["ampun"]} if akhir == "undang" else {}
	j.simpan()
	Bunyi.ui("pintu_bus", -4.0)
	await j.hud.tutup_kartu("", "", 2.2)
	if not is_inside_tree():
		return
	if akhir == "undang":
		Jelajah.kenangan = "k09"
		Transisi.ganti(Jelajah.ADEGAN)
		return
	j.hud.epilog(akhir, hangus)
