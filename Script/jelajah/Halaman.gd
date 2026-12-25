class_name Halaman
extends RefCounted
## Menyusun seluruh dunia permainan rumah mandor: kebun, enam bangunan, perabot, pintu, lampu, pagar,
## tempat sembunyi, dan benda yang hanya ada satu. Dipanggil sekali oleh Jelajah.

const BATAS := Rect2(-64, -94, 128, 145)
const LETAK := {
	"rumah": Vector3(-2, 0, -42), "barak": Vector3(-42, 0, -20), "gudang": Vector3(42, 0, -34),
	"pabrik": Vector3(-38, 0, -72), "kantor": Vector3(31, 0, 15), "genset": Vector3(17, 0, -47),
}
const MENARA := Vector3(10, 0, -74)
## Nama di peta -> titik tengahnya di dunia.
const TEMPAT := {
	"gardu": Vector2(5.5, 13), "kantor": Vector2(31, 15), "gudang": Vector2(42, -34), "barak": Vector2(-42, -20),
	"pabrik": Vector2(-38, -72), "genset": Vector2(17, -47), "menara": Vector2(10, -74), "rumah": Vector2(-2, -42),
}
const UKURAN_PETA := {
	"gardu": Vector2(3, 3), "kantor": Vector2(4, 3.4), "gudang": Vector2(12, 8), "barak": Vector2(20, 5),
	"pabrik": Vector2(18, 12), "genset": Vector2(3.4, 3.2), "menara": Vector2(4, 4), "rumah": Vector2(15, 13.6),
}
const HALAMAN: Array[Rect2] = [
	Rect2(-24, -63, 50, 37), Rect2(-55, -27, 28, 15), Rect2(33, -43, 20, 20), Rect2(-52, -84, 32, 30),
	Rect2(4, -80, 12, 12), Rect2(26, 8, 13, 14), Rect2(2, 9, 8, 8),
]
## Jalan setapak: titik-titik (x, z) dan lebarnya. Dipakai peta tanah, peta di tas, dan ronde Mandor.
static func setapak() -> Array:
	return [
		[PackedVector2Array([Vector2(5.5, 10.5), Vector2(3, 8), Vector2(-2, 6)]), 1.6],
		[PackedVector2Array([Vector2(30, 17), Vector2(30, 24)]), 1.8],
		[PackedVector2Array([Vector2(31, 9), Vector2(34, -2), Vector2(39, -16), Vector2(41, -28)]), 1.4],
		[PackedVector2Array([Vector2(36, -36), Vector2(27, -42), Vector2(18, -43.6), Vector2(8, -43)]), 1.4],
		[PackedVector2Array([Vector2(-12, -36), Vector2(-25, -35), Vector2(-32, -24), Vector2(-35, -17), Vector2(-48, -16)]), 1.4],
		[PackedVector2Array([Vector2(-44, -24), Vector2(-47, -40), Vector2(-44, -56), Vector2(-41, -65)]), 1.2],
		[PackedVector2Array([Vector2(-13, -49), Vector2(-24, -56), Vector2(-25, -64), Vector2(-22, -68)]), 1.2],
		[PackedVector2Array([Vector2(4, -50), Vector2(8, -58), Vector2(9.5, -71)]), 1.2],
		[PackedVector2Array([Vector2(6, -75), Vector2(-8, -77), Vector2(-20, -73)]), 1.2],
		[PackedVector2Array([Vector2(40, -39), Vector2(30, -58), Vector2(15, -73)]), 1.2],
	]

const SEMAK := [
	Vector2(-15, -29.5), Vector2(8.5, -29.5), Vector2(-20.5, -40), Vector2(22, -33), Vector2(-20, -50.5), Vector2(21.5, -56), Vector2(-13.5, -61), Vector2(13, -60.5),
	Vector2(-51, -24.5), Vector2(-30, -25.5), Vector2(-33.5, -13.5), Vector2(35.5, -25), Vector2(50.5, -41), Vector2(34.5, -41.5), Vector2(-27, -58.5), Vector2(-50, -60),
	Vector2(-23, -80), Vector2(5.5, -78.5), Vector2(15, -70), Vector2(37.5, 10.5), Vector2(27.5, 10), Vector2(-7.5, -17), Vector2(3.6, -12), Vector2(-7.5, 1.5), Vector2(28, -50),
]

static var _navigasi: NavigationMesh = null


static func bangun(j: Jelajah) -> void:
	_kebun(j)
	_tanah(j)
	for nama: String in LETAK:
		_bangunan(j, nama)
	_isi_rumah(j)
	_gardu(j)
	_menara(j)
	_pagar(j)
	_halaman_rumah(j)
	_semak(j)
	_titik_jebak(j)
	pasang_navigasi(j)


# ===================== TANAH =====================
static func _kebun(j: Jelajah) -> void:
	var k := Kebun.new()
	k.name = "Kebun"
	j.add_child(k)
	j.kebun = k
	var l := Denah.LUBANG_TANAH
	var kosong: Array[Vector3] = []
	for s: Vector2 in SEMAK:
		kosong.append(Vector3(s.x, s.y, 2.6))
	k.siapkan({
		"tanah_y": 0.0, "jarak_kabut": Cukil.WAKTU["rumah"]["haze_to"], "pondok": LETAK["rumah"], "kosong": kosong, "benih": 1998,
		"batas": BATAS, "petak_tanah": Vector2(20, 20), "halaman": HALAMAN, "setapak": setapak(),
		"lubang": Rect2(l.position + Vector2(LETAK["rumah"].x, LETAK["rumah"].z), l.size),
	})
	k.bangun()


static func _badan(induk: Node3D, nama: String = "Badan") -> StaticBody3D:
	var b := StaticBody3D.new()
	b.name = nama
	b.collision_layer = 1
	b.collision_mask = 0
	b.add_to_group("bangunan")
	induk.add_child(b, true)
	return b


static func _tanah(j: Jelajah) -> void:
	var b := _badan(j, "Tanah")
	var l := Denah.LUBANG_TANAH
	var lubang := Rect2(l.position + Vector2(LETAK["rumah"].x, LETAK["rumah"].z), l.size)
	for q in Tukang.kurangi(BATAS.grow(6.0), [lubang]):
		Rakit.badan(b, Vector3(q.size.x, 1.0, q.size.y), Vector3(q.get_center().x, -0.5, q.get_center().y))
	# parit dan pagar di tepi kebun: tidak ada yang melewatinya
	var t := BATAS.grow(-1.2)
	var c := t.get_center()
	for d: Array in [[Vector3(t.size.x, 6, 0.5), Vector3(c.x, 3, t.position.y)], [Vector3(t.size.x, 6, 0.5), Vector3(c.x, 3, t.end.y)],
			[Vector3(0.5, 6, t.size.y), Vector3(t.position.x, 3, c.y)], [Vector3(0.5, 6, t.size.y), Vector3(t.end.x, 3, c.y)]]:
		Rakit.badan(b, d[0], d[1])


# ===================== BANGUNAN =====================
static func _bangunan(j: Jelajah, nama: String) -> void:
	var asal: Vector3 = LETAK[nama]
	var t := Tukang.new(j, nama.capitalize(), Transform3D(Basis(), asal), 7 + nama.length())
	var ruang: Array[Dictionary] = Callable(Denah, nama).call(t)
	t.selesai()
	j.bangunan[nama] = t.akar
	for r in ruang:
		var k: Rect2 = r["kotak"]
		j.ruang.append({"bangunan": nama, "nama": r["nama"], "gaya": r["gaya"], "kotak": Rect2(k.position + Vector2(asal.x, asal.z), k.size), "y": r["y"], "tinggi": r["tinggi"]})
	if nama == "rumah":                   # lampu dulu: gorden jendela mengikuti lampu kamarnya
		for r in ruang:
			_lampu(j, t, r)
	for d in t.lubang:
		_bukaan(j, t, nama, d)
	var isi: Dictionary = Callable(Perabot, nama).call()
	for y: float in isi:
		for baris: Array in isi[y]:
			_perabot(j, t, nama, y, baris)


static func _bukaan(j: Jelajah, t: Tukang, nama: String, d: Dictionary) -> void:
	var id: String = d["id"]
	match d["jenis"]:
		"pintu", "pintu_papan", "pintu_gudang":
			if id == "genset" and j.data["gembok"].has("genset"):
				d["kunci"] = "gembok"
			var luar := absf(float(d["c"])) > 5.0 or nama != "rumah"
			var p := Pintu.dari_bukaan(d, not luar)
			p.milik_rumah = nama == "rumah"
			t.akar.add_child(p)
			j.pintu[id] = p
		"jendela":
			var w := Jendela.dari_bukaan(d, false)
			t.akar.add_child(w)
			j.jendela[id] = w


static func _lampu(j: Jelajah, t: Tukang, r: Dictionary) -> void:
	if r.get("tanpa_lampu", false) or r["nama"] == "bawah":
		return
	var nama: String = r["nama"]
	var k: Rect2 = r["kotak"]
	var semua: Array[LampuRumah] = []
	if r.get("lampu_dinding", false):
		for x: float in [-2.6, 2.6]:
			var l := LampuRumah.buat("Lampu_Dinding", Vector3(0, -0.01, 0.2), false)
			t.akar.add_child(l)
			l.position = Vector3(x, float(r["y"]) + 2.1, 5.6)
			semua.append(l)
	else:
		var p: Vector2 = r.get("lampu", k.get_center())
		var l := LampuRumah.buat("Lampu_Gantung", Vector3(0, -0.52, 0))
		t.akar.add_child(l)
		l.position = Vector3(p.x, float(r["y"]) + float(r["tinggi"]), p.y)
		l.jangkau = 5.6 if k.get_area() < 10.0 else 7.4
		semua.append(l)
	for l in semua:
		l.ruang = nama
	j.lampu[nama] = semua


# ===================== PERABOT =====================
const DARI_LUAR := {"Ketapel": "res://3D Asset/Ketapel.gltf", "Tojok": "res://3D Asset/Tojok.gltf", "Egrek": "res://3D Asset/Egrek.glb"}

static func model(nama: String, dalam: bool) -> Node3D:
	if DARI_LUAR.has(nama):
		var n := (load(DARI_LUAR[nama]) as PackedScene).instantiate() as Node3D
		n.name = nama
		if dalam:
			Aset.ke_dalam(n)
		return n
	return Aset.buat(nama, dalam)


## Sesuatu yang bisa diambil, dilihat, atau dibaca.
static func temuan(nama: String, jenis: String, isi: String, dalam: bool) -> Ambil:
	var a := Ambil.new()
	a.jenis = jenis
	a.isi = isi
	a.add_child(model(nama, dalam))
	var u: Vector3 = Aset.UKURAN.get(nama, Vector3(0.3, 0.3, 0.3))
	a.titik_lokal = Vector3(0, u.y * 0.5, 0)
	if nama in ["Foto_Regu", "Foto_Anak", "Helm", "Layangan"]:
		a.titik_lokal = Vector3(0, 0, 0.04)
	return a


## Benda berhenti digambar di kejauhan; yang kecil juga tidak perlu berbayang.
static func _jauh(n: Node, sampai: float, kecil: bool) -> void:
	for m in n.find_children("*", "GeometryInstance3D", true, false):
		(m as GeometryInstance3D).visibility_range_end = sampai
		if kecil:
			(m as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _perabot(j: Jelajah, t: Tukang, nama: String, y: float, baris: Array) -> void:
	var m: String = baris[0]
	var o: Dictionary = baris[4] if baris.size() > 4 else {}
	var jenis: String = o.get("jenis", "padat")
	var pos := Vector3(baris[1], y + float(o.get("y", 0.0)), baris[2])
	var putar := deg_to_rad(float(baris[3]))
	var dalam := y != 0.0 and not (nama == "rumah" and pos.z > 5.5)
	var isi: String = o.get("isi", "")
	var n: Node3D = null
	match jenis:
		"padat":
			n = model(m, dalam)
			Aset.padat(n, m, o.get("tinggi", -1.0))
			if o.get("bawah", false):
				var s := Sembunyi.bawah_ranjang()
				s.id = "%s_%.0f_%.0f" % [nama, pos.x * 10.0, pos.z * 10.0]
				t.akar.add_child(s)
				s.position = pos
				s.rotation.y = putar
		"hias":
			n = model(m, dalam)
			if o.get("tegak", false):
				_tegakkan(n)
			if o.has("kecil"):
				n.scale = Vector3.ONE * float(o["kecil"])
		"angkat":
			n = Angkat.buat(m, dalam)
		"sembunyi":
			var s := Sembunyi.lemari(m, dalam)
			s.id = "%s_%.0f_%.0f" % [nama, pos.x * 10.0, pos.z * 10.0]
			n = s
		"kertas", "milik", "alat":
			if jenis == "alat" and j.punya(isi):
				return
			n = temuan(m, jenis, isi, dalam)
			if o.get("tegak", false):
				_tegakkan(n.get_child(0) as Node3D)
			if DARI_LUAR.has(m):
				_sandarkan(n.get_child(0) as Node3D, m)
		"foto_regu":
			n = temuan(m, "kertas", "foto_regu", dalam)
		"guci":
			n = _guci(j, dalam)
		"papan_kunci":
			n = model(m, dalam)
			if not j.punya("kunci_gudang"):
				var a := temuan("Kunci_Besar", "alat", "kunci_gudang", dalam)
				a.titik_lokal = Vector3(0, -0.05, 0.05)
				(a.get_child(0) as Node3D).rotation_degrees = Vector3(0, 0, -90)
				(a.get_child(0) as Node3D).scale = Vector3.ONE * 0.7
				n.add_child(a)
				a.position = Vector3(0.1, 0.02, 0.05)
		"loker":
			n = _loker(j, dalam)
		"jam_mati":
			n = model(m, dalam)
			Perangkat.baru(n, Vector3(0, 0, 0.1), func(_p: PemainJelajah) -> String: return Cerita.t("jam_mati"),
				func(_p: PemainJelajah) -> void: j.amati("jam_mati"), Callable(), func(_p: PemainJelajah) -> bool: return not j.data["amatan"].has("jam_mati"))
			var jj := Aset.bagian(n, "Jarum_Jam")
			var jm := Aset.bagian(n, "Jarum_Menit")
			if jj and jm:                       # 02.17
				jj.rotation.z = -TAU * (2.0 + 17.0 / 60.0) / 12.0
				jm.rotation.z = -TAU * 17.0 / 60.0
		"kandang":
			n = KandangAyam.new()
			n.add_child(model(m, dalam))
			Aset.padat(n, m)
		"lilin":
			n = model(m, dalam)
			var s := Cukil.sinar(LampuRumah.HANGAT, 0.20 if m == "Pelita" else 0.34)
			s.position = Vector3(0, 0.13, 0)
			n.add_child(s)
		"akhir":
			n = model(m, dalam)
			Perangkat.baru(n, Vector3(0, 0.05, 0), func(_p: PemainJelajah) -> String: return Cerita.t("akhir"),
				func(_p: PemainJelajah) -> void: j.akhir())
	if n == null:
		return
	if o.has("nama"):
		n.name = str(o["nama"])
	t.akar.add_child(n, true)
	n.position = pos
	n.rotation.y = putar
	var u: Vector3 = Aset.UKURAN.get(m, Vector3.ONE)
	var kecil := maxf(u.x, maxf(u.y, u.z)) < 0.45 or m == "Karpet"
	_jauh(n, (18.0 if kecil else 30.0) if dalam else (30.0 if kecil else 70.0), kecil)


## Kertas yang ditempel di dinding: modelnya telentang, jadi ditegakkan menghadap +z.
static func _tegakkan(n: Node3D) -> void:
	n.rotation_degrees.x = 90.0


## Alat panjang yang bersandar atau tergeletak; arah modelnya berbeda-beda.
static func _sandarkan(n: Node3D, nama: String) -> void:
	match nama:
		"Tojok":
			n.rotation_degrees = Vector3(0, 0, 82)
		"Egrek":
			n.rotation_degrees = Vector3(-7, 0, 4)
		"Ketapel":
			n.rotation_degrees = Vector3(-84, 0, 20)


## Kunci ruang kerja ada di dalam guci dekat pintu depan. Dirogoh pelan, atau gucinya dipecahkan.
static func _guci(j: Jelajah, dalam: bool) -> Node3D:
	var g := Angkat.buat("Guci", dalam)
	if j.punya("kunci_kerja"):
		return g
	g.set_meta("isi", "kunci_kerja")
	var kotak: Array = [null]
	kotak[0] = Perangkat.baru(g, Vector3(0, 0.62, 0), func(_p: PemainJelajah) -> String: return Cerita.t("rogoh"),
		func(_p: PemainJelajah) -> void:
			Bunyi.ui("kunci_gemerincing", -8.0)
			j.ambil_alat("kunci_kerja")
			g.remove_meta("isi"),
		func(_p: PemainJelajah) -> float: return 1.4,
		func(_p: PemainJelajah) -> bool: return not g.dibawa and not j.punya("kunci_kerja"))
	(kotak[0] as Perangkat).j_jari = 0.3
	return g


## Loker Bapak di gudang barak. Isinya surat yang tidak pernah dikirim.
static func _loker(j: Jelajah, dalam: bool) -> Node3D:
	var n := model("Loker", dalam)
	Aset.padat(n, "Loker")
	var gembok := model("Gembok", dalam)
	n.add_child(gembok)
	gembok.position = Vector3(0.15, 0.98, 0.27)
	var daun := Aset.bagian(n, "Daun")
	if j.data["buka"].has("loker"):
		gembok.visible = false
		if daun:
			daun.rotation.y = deg_to_rad(-70.0)
	var kerja := Perangkat.baru(n, Vector3(0, 1.05, 0.26), func(_p: PemainJelajah) -> String:
			if j.data["buka"].has("loker"):
				return Cerita.t("baca")
			return Cerita.t("loker_potong" if j.punya("gunting") else "loker"),
		func(_p: PemainJelajah) -> void:
			if j.data["buka"].has("loker"):
				j.baca("surat_asli")
				return
			if not j.punya("gunting"):
				Bunyi.ui("pintu_kunci", -10.0)
				j.amati("loker")
				return
			Bunyi.di(n.global_position, "rantai_putus", -2.0, 30.0, 1.3)
			NoiseManager.emit_noise(n.global_position, 12.0, "rantai")
			gembok.visible = false
			if daun:
				n.create_tween().tween_property(daun, "rotation:y", deg_to_rad(-70.0), 0.5).set_trans(Tween.TRANS_SINE)
			j.catat_buka("loker"),
		func(_p: PemainJelajah) -> float:
			if j.data["buka"].has("loker"):
				return 0.0
			return 1.4 if j.punya("gunting") else -1.0)
	kerja.j_alat = "gunting"
	return n


## Papan yang menutup sebuah lubang dan bisa dicungkil dengan tojok, sekali untuk seterusnya.
static func _papan_lepas(j: Jelajah, induk: Node3D, id: String, pos: Vector3, lebar: float, tinggi: float, putar: float) -> void:
	if j.data["buka"].has(id):
		return
	var n := Node3D.new()
	n.name = "Papan_" + id
	induk.add_child(n)
	n.position = pos
	n.rotation.y = putar
	var baris := maxi(roundi(tinggi / 0.24), 3)
	for i in baris:
		var miring := (0.05 if i % 2 == 0 else -0.035)
		Rakit.kotak(n, Vector3(lebar + 0.24, tinggi / baris * 0.86, 0.03), Vector3(0.02 * (i % 3 - 1), (i + 0.5) * tinggi / baris, 0.0), Color("#7b5a45").lerp(Color("#a98a66"), 0.25 * (i % 3)), "cukil", Vector3(0, 0, rad_to_deg(miring)))
	Benda.badan_kena(n, Vector3(lebar, tinggi, 0.08), Vector3(0, tinggi * 0.5, 0), Benda.LAPIS_DUNIA)
	var p := Perangkat.baru(n, Vector3(0, tinggi * 0.5, 0), func(_p: PemainJelajah) -> String: return Cerita.t("cungkil_papan" if j.punya("tojok") else "papan_rapuh"),
		func(p: PemainJelajah) -> void:
			if not j.punya("tojok"):
				Bunyi.ui("pintu_kunci", -12.0, 1.4)
				j.amati(id)
				return
			p.hentak_tusuk()
			Bunyi.di(n.global_position, "cungkil", 0.0, 44.0)
			NoiseManager.emit_noise(n.global_position, 14.0, "cungkil")
			j.catat_buka(id)
			n.queue_free(),
		func(_p: PemainJelajah) -> float: return 2.0 if j.punya("tojok") else -1.0)
	p.j_jari = 0.4
	p.j_alat = "tojok"


# ===================== RUMAH: YANG HANYA SATU =====================
static func _isi_rumah(j: Jelajah) -> void:
	var r: Node3D = j.bangunan["rumah"]
	j.besi = PintuBesi.new()
	r.add_child(j.besi)
	j.besi.position = Vector3(1.09, Denah.L1, 1.05)
	j.besi.rotation.y = -PI * 0.5
	# kunci besar: di paku dekat ranjang atau di kait dekat kamar mandi
	for d: Array in [["ranjang", Vector3(7.38, Denah.L2 + 1.22, 1.26), -90.0], ["mandi", Vector3(-0.42, Denah.L1 + 1.45, -2.50), 0.0]]:
		var a := temuan("Kunci_Besar", "alat", "kunci_besar", true)
		(a.get_child(0) as Node3D).rotation_degrees = Vector3(0, 0, -90)
		a.titik_lokal = Vector3(0, -0.05, 0.03)
		r.add_child(a)
		a.position = d[1]
		a.rotation_degrees.y = d[2]
		a.visible = false
		j.kunci_kait[d[0]] = a
	# palka dari kolong ke gudang dapur
	var palka := Lewat.new()
	palka.id = "palka"
	palka.perlu = "tojok"
	palka.sisi_perlu = -1
	palka.kunci_kalimat = "palka"
	palka.keras_buka = 14.0
	var mp := model("Palka", true)
	palka.add_child(mp)
	var asal: Vector3 = LETAK["rumah"]
	palka.position = Vector3(1.3, Denah.L1, -4.6)
	palka.bawah = asal + Vector3(1.3, 0.0, -4.6)
	palka.atas = asal + Vector3(1.42, Denah.L1, -3.72)
	palka.tengah = asal + Vector3(1.3, Denah.L1 + 0.1, -4.5)
	palka.lama = 1.0
	palka.daun = Aset.bagian(mp, "Daun")
	r.add_child(palka)
	Benda.badan_kena(palka, Vector3(0.92, 0.08, 0.92), Vector3(0, -0.04, 0), Benda.LAPIS_DUNIA)
	# tangga loteng: talinya putus, perlu dikait dari bawah
	var lot := Lewat.new()
	lot.id = "loteng"
	lot.perlu = "egrek"
	lot.sisi_perlu = -1
	lot.kunci_kalimat = "loteng"
	lot.bunyi_buka = "tali"
	lot.keras_buka = 15.0
	lot.position = Vector3(0, Denah.L2 + 2.5, -3.26)
	lot.bawah = asal + Vector3(0.0, Denah.L2, -4.35)
	lot.atas = asal + Vector3(0.0, Denah.L3, -2.3)
	lot.tengah = asal + Vector3(0.0, Denah.L3 - 0.2, -3.3)
	lot.lama = 1.7
	var tl := model("Tangga_Loteng", true)
	var tali := Node3D.new()
	Rakit.tabung(tali, 0.012, 0.55, Vector3(0, -0.12, 0), Color("#a98a66"), "cukil_dalam")
	Rakit.kotak(tali, Vector3(0.8, 0.05, 0.88), Vector3(0, 0.16, 0), Tukang.KAYU, "cukil_dalam")
	lot.add_child(tali)
	r.add_child(tl)
	tl.position = Vector3(0, Denah.L2, -3.95)
	tl.rotation_degrees.x = 12.5
	tl.visible = false
	lot.saat_buka = func(baru: bool) -> void:
		tali.visible = false
		tl.visible = true
		if baru:
			tl.position.y = Denah.L2 + 2.4
			tl.create_tween().tween_property(tl, "position:y", Denah.L2, 0.7).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	r.add_child(lot)
	# pabrik dan gudang: jalan lain selain pintunya
	_papan_lepas(j, j.bangunan["gudang"], "papan_gudang", Vector3(4.6, 0.12, -4.12), 0.85, 1.15, 0.0)
	_papan_lepas(j, j.bangunan["pabrik"], "corong", Vector3(9.12, 3.0, 3.2), 1.15, 1.5, PI * 0.5)
	# genset
	j.genset = GensetRumah.new()
	(j.bangunan["genset"] as Node3D).add_child(j.genset)
	j.genset.position = Vector3(-0.1, 0.12, -0.55)
	# ruang bawah tanah: dua cahaya untuk empat belas pelita
	for p: Vector3 in [Vector3(-5.4, Denah.L0 + 1.15, 2.4), Vector3(-2.6, Denah.L0 + 1.2, 4.3)]:
		var o := OmniLight3D.new()
		o.light_color = LampuRumah.HANGAT
		o.light_energy = 1.1
		o.omni_range = 5.2
		o.distance_fade_enabled = true
		o.distance_fade_begin = 16.0
		o.distance_fade_length = 4.0
		r.add_child(o)
		o.position = p


# ===================== GARDU =====================
static func _gardu(j: Jelajah) -> void:
	var g := Node3D.new()
	g.name = "Gardu"
	j.add_child(g)
	g.position = Vector3(TEMPAT["gardu"].x, 0, TEMPAT["gardu"].y)
	g.rotation.y = PI
	g.add_child(model("Gardu", false))
	var b := _badan(g)
	for d: Array in [[Vector3(3.0, 0.45, 3.0), Vector3(0, 0.225, 0)], [Vector3(2.8, 0.45, 0.9), Vector3(0, 0.675, -0.98)], [Vector3(3.0, 2.6, 0.1), Vector3(0, 1.7, -1.48)],
			[Vector3(0.1, 1.0, 2.9), Vector3(-1.46, 0.9, 0)], [Vector3(0.1, 1.0, 2.9), Vector3(1.46, 0.9, 0)], [Vector3(1.3, 0.22, 0.42), Vector3(0, 0.11, 1.72)],
			[Vector3(0.16, 2.6, 0.16), Vector3(-1.4, 1.5, 1.4)], [Vector3(0.16, 2.6, 0.16), Vector3(1.4, 1.5, 1.4)], [Vector3(3.8, 0.2, 3.9), Vector3(0, 3.0, 0)]]:
		Rakit.badan(b, d[0], d[1])
	Rakit.kotak(g, Vector3(1.3, 0.22, 0.42), Vector3(0, 0.11, 1.72), Tukang.KAYU_TUA)
	var malam: int = j.data["malam"]
	# yang ditinggalkan mandor di samping pemain bertambah tiap malam
	if malam >= 2:
		var s := model("Selimut", false)
		g.add_child(s)
		s.position = Vector3(-0.3, 0.9, -0.95)
	for d: Array in [[3, "Termos", Vector3(1.05, 0.9, -0.85)], [4, "Rantang", Vector3(0.78, 0.9, -1.1)], [5, "Amplop", Vector3(1.05, 0.9, -0.55)]]:
		if malam >= int(d[0]):
			var n := model(d[1], false)
			g.add_child(n)
			n.position = d[2]
	var papan := model("Papan_Tulis_Tangan", false)
	j.add_child(papan)
	papan.position = Vector3(3.1, 0, 10.6)
	papan.rotation_degrees.y = 118.0
	var baca := Perangkat.baru(papan, Vector3(0, 0.9, 0.05), func(_p: PemainJelajah) -> String: return Cerita.t("papan_gardu"),
		func(_p: PemainJelajah) -> void: j.hud.baca_papan(Cerita.t("papan_%d" % clampi(int(j.data["malam"]), 1, 6))))
	baca.j_jari = 0.35
	var ranjang := Perangkat.baru(g, Vector3(-0.3, 1.0, -0.95), func(_p: PemainJelajah) -> String: return Cerita.t("tidur"),
		func(_p: PemainJelajah) -> void: j.tidur(), func(_p: PemainJelajah) -> float: return 1.2)
	ranjang.j_jari = 0.5


# ===================== MENARA AIR =====================
static func _menara(j: Jelajah) -> void:
	var m := Node3D.new()
	m.name = "Menara"
	j.add_child(m)
	m.position = MENARA
	m.add_child(model("Menara_Air", false))
	var b := _badan(m)
	for x: float in [-1.7, 1.7]:
		for z: float in [-1.7, 1.7]:
			Rakit.badan(b, Vector3(0.24, 6.5, 0.24), Vector3(x, 3.25, z))
	Rakit.badan(b, Vector3(4.0, 0.14, 4.0), Vector3(0, 6.53, 0))
	Rakit.badan(b, Vector3(2.35, 2.6, 2.35), Vector3(0, 7.9, 0))
	for d: Array in [[Vector3(4.0, 1.0, 0.08), Vector3(0, 7.1, -1.95)], [Vector3(0.08, 1.0, 4.0), Vector3(-1.95, 7.1, 0)], [Vector3(0.08, 1.0, 4.0), Vector3(1.95, 7.1, 0)],
			[Vector3(1.5, 1.0, 0.08), Vector3(-1.2, 7.1, 1.95)], [Vector3(1.5, 1.0, 0.08), Vector3(1.2, 7.1, 1.95)]]:
		Rakit.badan(b, d[0], d[1])
	var l := Lewat.new()
	l.id = "menara"
	l.position = Vector3(0, 1.2, 2.25)
	l.bawah = MENARA + Vector3(0, 0, 2.8)
	l.atas = MENARA + Vector3(0, 6.62, 1.6)
	l.tengah = MENARA + Vector3(0, 6.75, 2.45)
	l.lama = 3.0
	m.add_child(l)
	var buku := temuan("Buku", "milik", "tumino", false)
	m.add_child(buku)
	buku.position = Vector3(1.5, 6.61, 1.45)
	buku.rotation_degrees.y = 25.0


# ===================== HALAMAN =====================
static func _banyak(induk: Node3D, nama: String, daftar: Array[Transform3D], jauh: float) -> void:
	var mesh: Mesh = null
	var contoh := Aset.buat(nama)
	for m in contoh.find_children("*", "MeshInstance3D", true, false):
		mesh = (m as MeshInstance3D).mesh
		break
	contoh.free()
	if mesh == null or daftar.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = daftar.size()
	for i in daftar.size():
		mm.set_instance_transform(i, daftar[i])
	var mi := MultiMeshInstance3D.new()
	mi.name = nama
	mi.multimesh = mm
	mi.visibility_range_end = jauh
	induk.add_child(mi, true)


## Pagar halaman. Pemain melompatinya; Mandor harus memutar lewat celahnya.
static func _pagar(j: Jelajah) -> void:
	var acak := RandomNumberGenerator.new()
	acak.seed = 12
	var n := Node3D.new()
	n.name = "Pagar"
	j.add_child(n)
	var b := _badan(n)
	for s: Array in [
			[Vector2(-24, -27), Vector2(26, -27), [Vector2(19.0, 25.5)]],                       # depan, celah di jalan (jarak dari ujung)
			[Vector2(-24, -27), Vector2(-24, -61), [Vector2(6, 11), Vector2(26, 31.5)]],        # barat
			[Vector2(26, -27), Vector2(26, -61), [Vector2(12.5, 17.5)]]]:                       # timur
		var a: Vector2 = s[0]
		var c: Vector2 = s[1]
		var arah := (c - a).normalized()
		var panjang := a.distance_to(c)
		var letak: Array[Transform3D] = []
		var i := 1.0
		while i < panjang:
			var buka := false
			for l: Vector2 in s[2]:
				if i > l.x and i < l.y:
					buka = true
			if not buka and acak.randf() > 0.05:
				var p := a + arah * i
				var putar := atan2(-arah.y, arah.x)
				letak.append(Transform3D(Basis(Vector3.UP, putar) * Basis(Vector3.RIGHT, acak.randf_range(-0.05, 0.05)), Vector3(p.x, 0, p.y)))
				var cs := Rakit.badan(b, Vector3(2.0, 1.12, 0.14), Vector3(p.x, 0.56, p.y))
				cs.rotation.y = putar
			i += 2.0
		_banyak(n, "Pagar_Halaman", letak, 80.0)


static func _halaman_rumah(j: Jelajah) -> void:
	var asal: Vector3 = LETAK["rumah"]
	var tiang: Array[LampuRumah] = []
	for d: Array in [[Vector3(-9.5, 0, -30.0), 0.0], [Vector3(13.5, 0, -30.5), 180.0], [Vector3(12.0, 0, -45.4), 90.0]]:
		var l := LampuRumah.buat("Tiang_Lampu", Vector3(0.55, 2.90, 0), false)
		j.add_child(l)
		l.position = d[0]
		l.rotation_degrees.y = d[1]
		l.ruang = "halaman"
		l.jangkau = 8.5
		l.tenaga = 1.7
		l.berbayang = false
		l.cahaya.shadow_enabled = false
		tiang.append(l)
		var b := _badan(l)
		Rakit.badan(b, Vector3(0.18, 3.0, 0.18), Vector3(0, 1.5, 0))
	j.lampu["halaman"] = tiang
	# empat belas sawit muda, masing-masing dengan nama
	for i in 14:
		var s := model("Sawit_Muda", false)
		j.add_child(s)
		s.position = Vector3(-13.0 + (i % 7) * 2.7, 0, -56.6 - 3.1 * (i / 7))
		s.rotation_degrees.y = -4.0 + (i * 37 % 11)
		var t := Label3D.new()
		t.text = Cerita.t("n_" + Cerita.ORANG[i])
		t.font = Cetak.TEKS
		t.font_size = 44
		t.pixel_size = 0.0008
		t.outline_size = 0
		t.modulate = Color("#17131a")
		t.shaded = false
		t.double_sided = false
		s.add_child(t)
		t.position = Vector3(0.45, 0.5, 0.458)
	j.titik_amatan.append({"pos": Vector3(-5.0, 0, -56.5), "jari": 4.5, "kunci": "sawit_nama"})
	j.titik_amatan.append({"pos": asal + Vector3(4.9, Denah.L1, 2.0), "jari": 3.0, "kunci": "meja_makan"})
	j.titik_amatan.append({"pos": asal + Vector3(0.2, Denah.L1, 1.0), "jari": 1.7, "kunci": "besi"})


static func _semak(j: Jelajah) -> void:
	var adegan: PackedScene = load("res://Scene/HidingBush.tscn")
	var i := 0
	for s: Vector2 in SEMAK:
		var b := adegan.instantiate() as HidingBush
		j.add_child(b)
		b.berular = false
		b.position = Vector3(s.x, 0, s.y)
		b.rotation.y = i * 1.3
		b.set_meta("id", "semak_%d" % i)
		i += 1


static func _titik_jebak(j: Jelajah) -> void:
	var a: Vector3 = LETAK["rumah"]
	for d: Array in [
			["belakang", a + Vector3(4.4, 0, -8.0), 0.0, "kaleng"], ["kolong", a + Vector3(9.0, 0, 1.05), 0.0, "jerat"], ["kayu", a + Vector3(-12.2, 0, 5.4), 0.0, "jerat"],
			["gerbang", a + Vector3(0.0, 0, 13.0), 0.0, "kaleng"], ["barat", a + Vector3(-11.4, 0, -4.0), 0.0, "kaleng"], ["genset", Vector3(13.4, 0, -43.4), 0.0, "jerat"],
			["barak", Vector3(-28.5, 0, -29.5), 0.0, "jerat"], ["balkon", a + Vector3(-6.6, Denah.L2, 6.85), 90.0, "kaleng"], ["dapur", a + Vector3(11.8, 0, -3.4), 90.0, "kaleng"]]:
		j.titik_jebak.append({"id": d[0], "pos": d[1], "putar": deg_to_rad(d[2]), "jenis": d[3]})


# ===================== JALAN MANDOR =====================
## Tanda sederhana dari semua badan padat; berubah kalau ada yang dipindah.
static func tanda_dunia(j: Jelajah) -> int:
	var h := 17
	for b in j.get_tree().get_nodes_in_group("bangunan"):
		for c in b.get_children():
			if c is CollisionShape3D:
				var p := (c as CollisionShape3D).global_position
				var s := (c as CollisionShape3D).shape
				var u := (s as BoxShape3D).size if s is BoxShape3D else Vector3.ONE
				h = (h * 31 + roundi(p.x * 50.0) * 7 + roundi(p.y * 50.0) * 13 + roundi(p.z * 50.0) * 19 + roundi(u.x * 50.0) + roundi(u.y * 50.0) * 3 + roundi(u.z * 50.0) * 5) & 0x7fffffff
	for a in j.get_tree().get_nodes_in_group("angkat"):
		var q := (a as Node3D).global_position
		h = (h * 31 + roundi(q.x * 50.0) * 7 + roundi(q.y * 50.0) * 13 + roundi(q.z * 50.0) * 19) & 0x7fffffff
	return h


## Peta jalan dihitung sekali, sekitar sepertiga detik, lalu dipakai lagi selama dunianya sama.
static func pasang_navigasi(j: Jelajah) -> void:
	for b in j.get_tree().get_nodes_in_group("batang"):
		b.add_to_group("bangunan")
	var tanda := tanda_dunia(j)
	if _navigasi == null or int(_navigasi.get_meta("tanda", 0)) != tanda:
		_navigasi = hitung_navigasi(j)
		_navigasi.set_meta("tanda", tanda)
	var peta := j.get_world_3d().navigation_map
	NavigationServer3D.map_set_cell_size(peta, _navigasi.cell_size)
	NavigationServer3D.map_set_cell_height(peta, _navigasi.cell_height)
	var r := NavigationRegion3D.new()
	r.name = "Jalan"
	r.navigation_mesh = _navigasi
	j.add_child(r)


static func hitung_navigasi(j: Jelajah) -> NavigationMesh:
	var n := NavigationMesh.new()
	n.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	n.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_GROUPS_EXPLICIT
	n.geometry_source_group_name = "bangunan"
	n.geometry_collision_mask = 1
	n.cell_size = 0.12
	n.cell_height = 0.08
	n.agent_radius = 0.24
	n.agent_height = 1.68
	n.agent_max_climb = 0.32
	n.agent_max_slope = 44.0
	n.region_min_size = 12.0             # permukaan meja dan ranjang bukan lantai
	n.edge_max_length = 12.0
	n.edge_max_error = 1.1
	n.filter_baking_aabb = AABB(Vector3(BATAS.position.x, -3.0, BATAS.position.y), Vector3(BATAS.size.x, 9.2, BATAS.size.y))
	var g := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(n, g, j)
	# kursi dan peti di tempat asalnya: ia berjalan memutar, tidak menendang perabotnya sendiri
	for a in j.get_tree().get_nodes_in_group("angkat"):
		var b := a as Angkat
		var u := b.ukuran() * 0.5
		var sudut := PackedVector3Array()
		for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			sudut.append(b.global_transform * Vector3(u.x * s.x, 0, u.z * s.y))
		g.add_projected_obstruction(sudut, b.global_position.y - 0.1, u.y * 2.0 + 0.1, false)
	NavigationServer3D.bake_from_source_geometry_data(n, g)
	return n
