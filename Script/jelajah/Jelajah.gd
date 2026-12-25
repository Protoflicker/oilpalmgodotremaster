class_name Jelajah
extends Node3D
## Permainan utama: kebun Sei Ranggas, akhir Juni 2009, malam demi malam.
##
## Yang ditemukan tetap milik pemain, yang dibuka tetap terbuka, dan Mandor mengingat jalan mana yang
## dipakai. Tertangkap berarti bangun di gardu pada malam berikutnya. Dunianya disusun Halaman.gd,
## ceritanya dijalankan Babak.gd (malam biasa) dan Kenangan.gd (1997 dan 1998), sampai mana ceritanya
## dihitung Alur.gd. Yang diucapkan orang ada di Naskah.gd, kalimat lainnya di Cerita.gd.

static var ini: Jelajah = null
## Cara malam ini dimulai: "" (melanjutkan), "baru", "tertangkap", atau "tidur".
static var mulai: String = ""
## Kenangan yang akan dijalani ("k97", "k98", "kg", "ks"), atau "" untuk malam biasa.
static var kenangan: String = ""
## Kenangan yang baru saja selesai; Babak mengosongkannya sesudah pemain sempat berpikir.
static var dari_kenangan: String = ""

const SIMPANAN := "user://sei_ranggas.cfg"
const ADEGAN := "res://Scene/Jelajah.tscn"
const RUMAH := Vector3(-2, 7.0, -42)
const GARDU := Vector3(5.5, 0.1, 13)
const BANYAK := {"paku": 4, "lonceng": 3}      # paling banyak jendela yang ia paku dan pintu berlonceng
const BANYAK_JEBAKAN := 4

var data: Dictionary = {}
var pemain: PemainJelajah = null
var badan: PemainBadan = null
var mandor: Mandor = null
var hud: HudJelajah = null
var suasana: SuasanaJelajah = null
var kebun: Kebun = null
var babak: Babak = null
var kisah: Kenangan = null             # hanya ada selama sebuah kenangan
var akhir: MalamAkhir = null           # hanya ada pada malam terakhir

## Diisi Halaman.bangun.
var bangunan: Dictionary = {}          # nama -> akar bangunan (Node3D)
var pintu: Dictionary = {}             # id -> Pintu
var jendela: Dictionary = {}           # id -> Jendela
var lampu: Dictionary = {}             # nama ruang -> Array[LampuRumah]
var ruang: Array[Dictionary] = []      # {bangunan, nama, kotak (dunia), y, tinggi}
var titik_jebak: Array[Dictionary] = []   # tempat yang masuk akal untuk jebakan: {id, pos, putar, jenis}
var titik_amatan: Array[Dictionary] = []  # yang dicatat begitu dilihat dari dekat: {pos, jari, kunci}
var besi: PintuBesi = null
var genset: GensetRumah = null
var kunci_kait: Dictionary = {}        # "ranjang", "mandi": kunci besar; "aula": seikat kunci kamar -> Ambil

var bulan: DirectionalLight3D = null
var detik_malam := 0.0                 # sejak malam ini dimulai; langit mengikutinya, lihat Cukil.malam_pada
var _warna_lagi := 0.0

var listrik := true
var selesai := false                   # layar akhir atau pergantian malam sudah berjalan
var _simpan_lagi := 0.0
var _waktu_jejak := 0.0
var _di_titik := ""


# ===================== SIMPANAN =====================
static func data_kosong() -> Dictionary:
	return {
		"malam": 1, "waktu": 0.0,
		"buka": {},                    # kunci, gembok, papan, dan tangga yang sudah dibuka: tetap terbuka
		"alat": {}, "milik": {}, "kertas": {"surat_terakhir": true}, "amatan": {}, "peta": {}, "besi": {},
		"paku": {}, "lonceng": {}, "jebakan": [], "gembok": {},      # yang dipasang Mandor
		"jejak": {},                   # yang dipakai pemain malam ini: "jenis:id" -> berapa kali
		"kenal": {},                   # tempat sembunyi yang sudah pernah ia temukan
		"tamat": {}, "petunjuk": {},
		"tahu": {},                    # fakta cerita, lihat Alur.gd
		"meja": {},                    # kursi di meja makan yang kabarnya sudah didengar
		"balasan": {},                 # surat balasan di ruang bawah tanah yang sudah dibaca
		"pesan": {},                   # SMS: tahap -> cabang yang dipilih
		"hp_baru": false,              # ada SMS yang belum dibaca
		"hadiah": {},                  # bingkisan yang sudah dibuka
		"lanjut": {},                  # sesudah sebuah kenangan: {pos, arah, detik} untuk meneruskan malamnya
		"akhir": {},                   # malam terakhir, lihat MalamAkhir.gd
	}


static func ada_simpanan() -> bool:
	return FileAccess.file_exists(SIMPANAN)


static func malam_simpanan() -> int:
	var cfg := ConfigFile.new()
	return int(cfg.get_value("jelajah", "malam", 1)) if cfg.load(SIMPANAN) == OK else 1


static func hapus_simpanan() -> void:
	if ada_simpanan():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SIMPANAN))


## Dipanggil menu.
static func masuk(baru: bool) -> void:
	if baru:
		hapus_simpanan()
		kenangan = ""
		dari_kenangan = ""
	mulai = "baru" if baru or not ada_simpanan() else ""
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	Transisi.ganti(ADEGAN)


func simpan() -> void:
	if kisah != null:                      # yang terjadi di dalam kenangan tidak disimpan
		return
	tulis_simpanan()


func tulis_simpanan() -> void:
	var cfg := ConfigFile.new()
	for k: String in data:
		cfg.set_value("jelajah", k, data[k])
	cfg.save(SIMPANAN)


func _muat() -> void:
	data = data_kosong()
	var cfg := ConfigFile.new()
	if cfg.load(SIMPANAN) != OK:
		return
	for k: String in data:
		var v: Variant = cfg.get_value("jelajah", k, data[k])
		if typeof(v) == typeof(data[k]):
			data[k] = v


# ===================== MULAI =====================
func _enter_tree() -> void:
	ini = self


func _exit_tree() -> void:
	if ini == self:
		ini = null


func _ready() -> void:
	_muat()
	add_to_group("jelajah")
	if kenangan == "" and str(data["akhir"].get("tahap", "")) == "undang":
		kenangan = "k09"                   # ditinggal di tengah harinya: lanjut dari bagiannya yang terakhir
	if kenangan != "":
		kisah = Kenangan.new()
		kisah.name = "Kenangan"
	elif Alur.bab() == 5:
		MalamAkhir.siapkan_data(data)
	NoiseManager.redam = 0.6 if cuaca() == "hujan" and kisah == null else 1.0
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	add_child(env)
	bulan = DirectionalLight3D.new()
	add_child(bulan)
	var lanjut: Dictionary = data["lanjut"] if kisah == null else {}
	detik_malam = float(lanjut.get("detik", 0.0))
	Cukil.pasang(Cukil.malam_pada(detik_malam, cuaca()) if kisah == null else kisah.warna(), env.environment, bulan)
	Cukil.lembah(0.7, 3.8, 0.55)           # kabut mengendap di lembah kali dan di cekungan pabrik

	Halaman.bangun(self)
	LampuRumah.pisahkan_lapis(self)
	_pasang_yang_dipelajari()

	badan = (load("res://Scene/PemainJelajah.tscn") as PackedScene).instantiate() as PemainBadan
	add_child(badan)
	pemain = badan.player_controller as PemainJelajah
	badan.global_position = lanjut.get("pos", GARDU + Vector3(0.4, 0.5, -0.4))
	badan.rotation.y = float(lanjut.get("arah", deg_to_rad(9.0)))
	pemain.setelah_dipindah()

	babak = Babak.new()
	babak.name = "Babak"
	add_child(babak)
	mandor = Mandor.new()
	mandor.name = "Mandor"
	mandor.malam_baru = lanjut.is_empty()
	add_child(mandor)

	add_child(HorrorOverlay.new())
	suasana = SuasanaJelajah.new()
	suasana.name = "Suasana"
	add_child(suasana)
	hud = HudJelajah.new()
	hud.name = "Hud"
	add_child(hud)
	badan.player_caught.connect(_on_tertangkap)
	_hangatkan()
	if kisah != null:
		add_child(kisah)
		kisah.mulai()
		return
	var cara := mulai if lanjut.is_empty() else "kenangan"
	mulai = ""
	data["lanjut"] = {}
	babak.mulai()
	if Alur.bab() == 5:
		akhir = MalamAkhir.new()
		akhir.name = "MalamAkhir"
		add_child(akhir)
		if akhir.tahap() == "fajar":
			akhir.lanjut_fajar()
			return
		cara = "terakhir"
	hud.awal_malam(cara)


## Kartu grafis baru menyusun gabungan bahan dan lampu ketika pertama kali digambar, dan itu terasa
## sebagai sentakan waktu senter dinyalakan. Jadi semuanya digambar sekali di balik kartu malam.
func _hangatkan() -> void:
	var n := Node3D.new()
	pemain.camera_node.add_child(n)
	n.position = Vector3(0, 0, -1.0)
	var bahan := ["cukil", "cukil_dalam", "cukil_cat", "cukil_nyala", "cukil_daun", "cukil_tanah", "cukil_mentah"]
	for i in bahan.size():
		var q := MeshInstance3D.new()
		q.mesh = QuadMesh.new()
		(q.mesh as QuadMesh).size = Vector2(0.1, 0.1)
		q.material_override = load("res://Art/bahan/%s.tres" % bahan[i])
		n.add_child(q)
		q.position = Vector3(-0.36 + i * 0.12, 0, 0)
	var jauh := OmniLight3D.new()           # lampu yang jauh tidak berbayang, yang dekat berbayang
	var dekat := OmniLight3D.new()
	var senter := SpotLight3D.new()
	senter.spot_range = 20.0
	for l: Light3D in [jauh, dekat, senter]:
		l.shadow_enabled = l != jauh
		if l is OmniLight3D:
			(l as OmniLight3D).omni_range = 14.0
		n.add_child(l)
		l.position = Vector3(0, 0, 0.7)
	for nyala: Array in [[jauh], [dekat], [senter], [jauh, dekat], [jauh, dekat, senter]]:
		for l: Light3D in [jauh, dekat, senter]:
			l.visible = l in nyala
		for i in 2:
			await get_tree().process_frame
			if not is_inside_tree():
				return
	n.queue_free()


func _process(delta: float) -> void:
	if selesai or get_tree().paused or kisah != null:
		return
	data["waktu"] = float(data["waktu"]) + delta
	detik_malam += delta
	_warna_lagi -= delta
	if akhir != null and akhir.atur_langit(delta):
		pass
	elif _warna_lagi <= 0.0:
		_warna_lagi = 0.4 if detik_malam < 280.0 else 4.0
		Cukil.geser(Cukil.malam_pada(detik_malam, cuaca()), bulan)
	if _simpan_lagi > 0.0:
		_simpan_lagi -= delta
		if _simpan_lagi <= 0.0:
			simpan()
	_waktu_jejak -= delta
	if _waktu_jejak <= 0.0:
		_waktu_jejak = 0.25
		_catat_lewat()


## Cetakan utama malam ini. Tiap malam keempat hujan: langkah lebih samar, dan pandangan lebih pendek.
func cuaca() -> String:
	return "hujan" if int(data["malam"]) % 4 == 3 and Alur.bab() in [1, 2, 3, 4] else "rumah"


## Simpan sebentar lagi; beberapa temuan sekaligus cukup satu kali tulis.
func _nanti_simpan() -> void:
	_simpan_lagi = 0.4


# ===================== YANG DITEMUKAN =====================
func punya(alat: String) -> bool:
	return data["alat"].has(alat)


func ambil_alat(isi: String) -> void:
	if punya(isi):
		return
	data["alat"][isi] = true
	hud.kabar(Cerita.t("k_ambil") % Cerita.besar(Cerita.t("alat_" + isi)), 4.0)
	if isi == "ketapel":
		pemain.pilih_ketapel(true)
	if isi == "kunci_besar":
		mandor.kunci_hilang()
	_nanti_simpan()


func lihat_milik(isi: String) -> void:
	var baru: bool = not data["milik"].has(isi)
	data["milik"][isi] = true
	hud.baca_milik(isi, baru)
	babak.dilihat(isi)
	_nanti_simpan()


func baca(isi: String) -> void:
	data["kertas"][isi] = true
	hud.baca_kertas(isi)
	babak.dibaca(isi)
	_nanti_simpan()


## Dipanggil Alur setiap kali pemain mengetahui sesuatu yang memajukan ceritanya.
func fakta_baru(_fakta: String) -> void:
	_nanti_simpan()


## Tulis di catatan bahwa ada sesuatu yang belum bisa dibuka. Diam kalau sudah pernah.
func amati(kunci: String) -> void:
	if not Cerita.AMATAN.has(kunci) or data["amatan"].has(kunci):
		return
	data["amatan"][kunci] = true
	hud.kabar(Cerita.t("k_catat") % Settings.nama_tombol("task_list"), 2.6)
	Bunyi.ui("kertas", -16.0, 1.3)
	_nanti_simpan()


## Sebuah catatan selesai kalau salah satu kuncinya sudah ada di data ("bagian:nama").
func amatan_selesai(kunci: String) -> bool:
	var syarat: String = Cerita.AMATAN[kunci][2]
	if syarat == "":
		return false
	for s in syarat.split("|"):
		if (data[s.get_slice(":", 0)] as Dictionary).has(s.get_slice(":", 1)):
			return true
	return false


func catat_buka(id: String) -> void:
	data["buka"][id] = true
	_nanti_simpan()


func catat_besi(bagian: String) -> void:
	data["besi"][bagian] = true
	_nanti_simpan()


func jatuhkan_isi(guci: Node3D) -> void:
	var isi: String = guci.get_meta("isi")
	if punya(isi):
		return
	var a := Halaman.temuan("Kunci_Kecil", "alat", isi, true)
	add_child(a)
	a.global_position = guci.global_position + Vector3.UP * 0.04


func lengkap() -> bool:
	return data["milik"].size() >= Cerita.ORANG.size() and data["kertas"].size() >= Cerita.KERTAS.size()


# ===================== JEJAK PEMAIN =====================
func catat_jejak(jenis: String, id: String) -> void:
	var k := jenis + ":" + id
	data["jejak"][k] = int(data["jejak"].get(k, 0)) + 1


func jejak(jenis: String, id: String) -> int:
	return int(data["jejak"].get(jenis + ":" + id, 0))


func jumlah_jejak(jenis: String) -> int:
	var n := 0
	for k: String in data["jejak"]:
		if k.begins_with(jenis + ":"):
			n += int(data["jejak"][k])
	return n


## Jalan yang sering dilewati di halaman: titiknya tetap, dihitung sekali setiap kali masuk.
func _catat_lewat() -> void:
	var p := badan.global_position
	var dekat := ""
	for t in titik_jebak:
		if (t["pos"] as Vector3).distance_to(p) < 1.6:
			dekat = t["id"]
			break
	if dekat != "" and dekat != _di_titik:
		catat_jejak("lewat", dekat)
	_di_titik = dekat
	for a in titik_amatan:
		if (a["pos"] as Vector3).distance_to(p) < float(a["jari"]):
			amati(a["kunci"])
	if p.y > Halaman.MENARA.y + 6.2 and Vector2(p.x - Halaman.MENARA.x, p.z - Halaman.MENARA.z).length() < 3.0 and not data["peta"].has("semua"):
		data["peta"]["semua"] = true
		hud.kabar(Cerita.t("k_peta"), 5.0)
		_nanti_simpan()
	for t: String in Halaman.TEMPAT:
		var c: Vector2 = Halaman.TEMPAT[t]
		if not data["peta"].has(t) and c.distance_to(Vector2(p.x, p.z)) < maxf((Halaman.UKURAN_PETA[t] as Vector2).x * 0.5 + 3.0, 6.0):
			data["peta"][t] = true
			_nanti_simpan()


func ruang_di(p: Vector3) -> Dictionary:
	for r in ruang:
		if (r["kotak"] as Rect2).has_point(Vector2(p.x, p.z)) and p.y > float(r["y"]) - 0.5 and p.y < float(r["y"]) + float(r["tinggi"]):
			return r
	return {}


## Nama ruang di rumah mandor, atau "" kalau di luar atau di bangunan lain.
func ruang_rumah(p: Vector3) -> String:
	var r := ruang_di(p)
	return r["nama"] if not r.is_empty() and r["bangunan"] == "rumah" else ""


## Di dalam gardu pemain aman: ke situlah mandor ingin ia pulang.
func di_gardu(p: Vector3) -> bool:
	return absf(p.x - GARDU.x) < 1.6 and absf(p.z - GARDU.z) < 1.6 and p.y < GARDU.y + 2.4


# ===================== LISTRIK =====================
func atur_listrik(hidup: bool, oleh_pemain: bool) -> void:
	if listrik == hidup:
		return
	listrik = hidup
	for l in get_tree().get_nodes_in_group("lampu"):
		(l as LampuRumah).atur_listrik(hidup)
	if oleh_pemain:
		catat_jejak("genset", "mati")
		amati("genset")
	hud.kabar(Cerita.t("k_listrik_hidup" if hidup else "k_listrik_mati"), 2.6)
	if akhir != null:
		akhir.listrik_berubah(hidup)
	else:
		mandor.listrik_berubah(hidup)


## Yang malam ini mendengar dan mencari: mandor, atau Rendi pada malam terakhir.
func penjaga() -> Node3D:
	return akhir.penjaga() if akhir != null and akhir.penjaga() != null else mandor


## Bedug di surau: kedengaran sampai ke rumah, dan Mandor tahu tidak ada orang lain yang memukulnya.
func pukul_bedug(b: Node3D) -> void:
	Bunyi.di(b.global_position + Vector3.UP, "bedug", 4.0, 160.0)
	NoiseManager.emit_noise(b.global_position, 90.0, "bedug")
	catat_jejak("bedug", "surau")


## Lampu kamar barak yang ditiup atau dinyalakan pemain.
func lampu_barak(l: LampuMinyak) -> void:
	if akhir != null:
		akhir.lampu_barak(l)
	elif not l.nyala:
		catat_jejak("lampu", l.ruang)
		mandor.lampu_padam(l)


# ===================== KUNCI BESAR DAN KUNCI KAMAR =====================
## Selama ia mandi atau tidur, kuncinya tergantung di kait. tempat: "ranjang", "mandi", atau "" (di sabuk).
func gantung_kunci(tempat: String) -> void:
	for k: String in ["ranjang", "mandi"]:
		(kunci_kait[k] as Ambil).visible = k == tempat and not punya("kunci_besar")


## Seikat kunci kamar barak: di tangannya selama ia menyalakan lampu, di aula sesudahnya.
func gantung_gelang(ya: bool) -> void:
	(kunci_kait["aula"] as Ambil).visible = ya and not punya("kunci_kamar")


# ===================== MALAM BERIKUTNYA =====================
func _on_tertangkap(_sebab: String, _data: Dictionary) -> void:
	if selesai:
		return
	selesai = true
	await hud.tertangkap()
	ganti_malam("tertangkap")


## Tidur di gardu: malam berganti tanpa kehilangan apa-apa.
func tidur() -> void:
	if selesai:
		return
	if akhir != null:
		hud.kabar(Cerita.t("k_tidak_tidur"), 2.4)
		return
	if mandor.mencari():
		hud.kabar(Cerita.t("k_belum_aman"), 2.4)
		return
	selesai = true
	pemain.lock_input(true)
	ganti_malam("tidur")


func ganti_malam(cara: String) -> void:
	if cara == "tertangkap" and punya("kunci_besar") and not data["besi"].has("kunci"):
		data["alat"].erase("kunci_besar")          # ia mengambil kembali kuncinya
	_belajar()
	data["malam"] = int(data["malam"]) + 1
	data["jejak"] = {}
	simpan()
	mulai = cara
	Transisi.ganti(ADEGAN)


## Paling banyak dua hal baru tiap malam, dipilih dari jalan yang paling sering dipakai pemain.
func _belajar() -> void:
	var usul: Array = []                   # [bobot, jenis, id]
	for k: String in data["jejak"]:
		var n := int(data["jejak"][k])
		var jenis := k.get_slice(":", 0)
		var id := k.get_slice(":", 1)
		match jenis:
			"jendela":
				if jendela.has(id) and not data["paku"].has(id):
					usul.append([n * 1.6 + 0.5, "paku", id])
			"pintu":
				if n >= 2 and pintu.has(id) and not data["lonceng"].has(id) and (pintu[id] as Pintu).milik_rumah:
					usul.append([n * 0.6, "lonceng", id])
				if id == "depan" and n >= 2 and not data["gembok"].has("depan") and data["lonceng"].has("depan"):
					usul.append([n * 0.9, "gembok", "depan"])
			"lewat":
				if n >= 2 and not _ada_jebakan(id):
					usul.append([n * 0.7, "jebakan", id])
			"genset":
				if not data["gembok"].has("genset") and not data["buka"].has("genset"):
					usul.append([n * 2.2, "gembok", "genset"])
			"bedug", "telepon", "keran":   # tipuan yang sama dua kali semalam: alatnya ia ambil
				if jumlah_jejak(jenis) >= 2 and not data["gembok"].has(jenis):
					usul.append([jumlah_jejak(jenis) * 1.4, "gembok", jenis])
	usul.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var boleh := 1 if int(data["malam"]) == 1 else 2
	for u: Array in usul:
		if boleh == 0:
			break
		if u[1] != "jebakan" and data[u[1]].has(u[2]):
			continue                       # sudah diusulkan jejak lain
		if u[1] == "jebakan":
			if data["jebakan"].size() >= BANYAK_JEBAKAN:
				data["jebakan"].pop_front()
			data["jebakan"].append(u[2])
		elif data[u[1]].size() < int(BANYAK.get(u[1], 99)):
			data[u[1]][u[2]] = true
		else:
			continue
		boleh -= 1


func _ada_jebakan(id: String) -> bool:
	return data["jebakan"].has(id)


func _pasang_yang_dipelajari() -> void:
	if Halaman.tahun != 2009:
		return
	for id: String in data["lonceng"]:
		if pintu.has(id):
			(pintu[id] as Pintu).gantung_lonceng()
	for t in titik_jebak:
		if not data["jebakan"].has(t["id"]):
			continue
		var j := Jebakan.buat(t["jenis"])
		j.id = t["id"]
		add_child(j)
		j.global_position = t["pos"]
		j.rotation.y = t["putar"]


func lucuti(j: Jebakan) -> void:
	data["jebakan"].erase(j.id)
	j.queue_free()
	_nanti_simpan()
