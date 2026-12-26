class_name Tempat
extends RefCounted
## Tempat-tempat di luar bangunan: gapura, halte, dan warung di jalan besar; lapangan bekas pesta
## tujuh belasan; beringin dengan ayunannya; rumah-rumah lama; tanah yang akan digarap kontraktor;
## titian dan rel lori menyeberangi kali; tiang listrik; dan pohon-pohon yang bukan sawit.
## Bangunan yang bisa dimasuki ada di Denah.gd, isi rumah dan halamannya di Halaman.gd.

const JAUH := 95.0                     # yang besar-besar kelihatan sampai larut dalam kabut
const KABEL := Color("#2b2839")

## Tiang listrik: dari jalan besar naik menyusuri jalan ke rumah. Tahun 2009 kawat terakhirnya sudah
## putus, dan di kampung tahun 1997 hanya ada yang di pinggir jalan besar.
const TIANG_JALAN := [Vector2(-58, 31.4), Vector2(-38, 31.6), Vector2(-18, 31.3), Vector2(2.5, 31.5), Vector2(22, 31.4), Vector2(42, 31.6), Vector2(60, 31.3)]
const TIANG_NAIK := [Vector2(-7.0, 15.4), Vector2(-9.0, 3.6), Vector2(-12.0, -7.4), Vector2(-12.6, -18.0), Vector2(-9.8, -26.2)]

## Patok kontraktor, lurus dari tanah garapan ke bukit makam.
const PATOK := [Vector2(43.0, -1.0), Vector2(36.6, -9.6), Vector2(30.2, -18.2), Vector2(26.6, -26.6), Vector2(24.6, -35.4), Vector2(21.8, -52.0), Vector2(13.6, -57.4), Vector2(8.8, -56.6), Vector2(1.9, -57.0), Vector2(-5.2, -57.2), Vector2(-9.6, -62.4)]

const PISANG := [
	Vector2(-55.4, -29.8), Vector2(-32.4, -30.2), Vector2(13.6, -36.4), Vector2(-19.2, 15.0), Vector2(18.6, 16.8), Vector2(-22.6, -8.8), Vector2(57.4, -17.6), Vector2(46.4, -8.2),
	Vector2(21.6, -50.6), Vector2(52.4, -27.6), Vector2(36.6, 18.4), Vector2(-25.6, -15.0), Vector2(-58.6, 6.0), Vector2(-20.6, 6.6), Vector2(15.4, -18.6),
]

static var _mesh: Dictionary = {}


static func bangun(j: Jelajah) -> void:
	_jalan_besar(j)
	_lapangan(j)
	_beringin(j)
	_rumah_lama(j)
	if Halaman.tahun == 2009:
		_garapan(j)
	_titian(j)
	_rel(j)
	tiang_listrik(j)
	tumbuhan(j.kebun)


# ===================== ALAT =====================
static func _taruh(induk: Node3D, nama: String, p: Vector3, putar: float = 0.0, jauh: float = JAUH) -> Node3D:
	var n := Aset.buat(nama)
	induk.add_child(n, true)
	n.position = p
	n.rotation_degrees.y = putar
	for m in n.find_children("*", "GeometryInstance3D", true, false):
		(m as GeometryInstance3D).visibility_range_end = jauh
	return n


## Badan padat milik n: [ukuran, titik tengah] di koordinat modelnya.
static func _padat(n: Node3D, daftar: Array) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	b.add_to_group("bangunan")
	n.add_child(b)
	for d: Array in daftar:
		Rakit.badan(b, d[0], d[1])
	return b


static func _tiang_padat(b: StaticBody3D, jari: float, tinggi: float, p: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var s := CylinderShape3D.new()
	s.radius = jari
	s.height = tinggi
	cs.shape = s
	cs.position = p + Vector3.UP * tinggi * 0.5
	b.add_child(cs)


## Sepotong tali hias atau lampu pesta (panjang modelnya 4 m) direntangkan dari a ke b.
static func bentang(induk: Node3D, nama: String, a: Vector3, b: Vector3) -> Node3D:
	var n := _taruh(induk, nama, (a + b) * 0.5, 0.0, 60.0)
	var x := (b - a).normalized()
	var z := x.cross(Vector3.UP).normalized()
	n.basis = Basis(x * (a.distance_to(b) / 4.0), z.cross(x), z)
	return n


## Kawat yang melendut.
static func _kawat(t: Tukang, p: Tukang.Potong, a: Vector3, b: Vector3, lendut: float) -> void:
	const N := 8
	var dari := a
	for i in range(1, N + 1):
		var u := float(i) / N
		var ke := a.lerp(b, u) - Vector3.UP * lendut * 4.0 * u * (1.0 - u)
		t.batang(p, dari, ke, 0.022, KABEL)
		dari = ke


# ===================== JALAN BESAR =====================
static func _jalan_besar(j: Jelajah) -> void:
	gapura(j)
	var h := _taruh(j, "Halte", Medan.di(12.5, 20.0))
	h.name = "Halte"
	_padat(h, [[Vector3(3.6, 0.12, 1.9), Vector3(0, 0.04, 0)], [Vector3(3.1, 1.45, 0.1), Vector3(0, 0.82, -0.7)], [Vector3(2.7, 0.45, 0.42), Vector3(0, 0.29, -0.4)],
		[Vector3(0.14, 2.5, 0.14), Vector3(-1.55, 1.3, 0.65)], [Vector3(0.14, 2.5, 0.14), Vector3(1.55, 1.3, 0.65)], [Vector3(0.1, 2.9, 0.1), Vector3(2.15, 1.45, 0.7)]])
	var w := _taruh(j, "Warung", Medan.di(-14.2, 17.0), 4.0)
	w.name = "Warung"
	_padat(w, [[Vector3(3.15, 2.4, 2.15), Vector3(0, 1.2, 0)], [Vector3(3.2, 0.1, 0.42), Vector3(0, 1.0, 1.12)], [Vector3(2.4, 0.47, 0.3), Vector3(-0.1, 0.235, 1.75)]])
	if Halaman.tahun != 2009:
		return
	var kontrak := Halaman.temuan("Kertas", "kertas", "kontraktor", false)
	(kontrak.get_child(0) as Node3D).rotation_degrees.x = 90.0
	kontrak.titik_lokal = Vector3(0, 0, 0.04)
	h.add_child(kontrak)
	kontrak.position = Vector3(-0.7, 1.25, -0.63)
	kontrak.rotation_degrees.z = 3.0
	var k := _taruh(j, "Truk_Karat", Medan.di(3.4, -9.6, -0.12), 196.0)
	k.name = "Truk_Karat"
	k.rotation_degrees.z = 2.0
	_padat(k, [[Vector3(1.75, 1.3, 1.75), Vector3(1.3, 0.85, 0)], [Vector3(1.3, 0.9, 1.6), Vector3(1.1, 1.9, 0)], [Vector3(3.3, 1.0, 1.95), Vector3(-1.2, 0.85, 0)]])


static func gapura(induk: Node3D) -> void:
	var g := _taruh(induk, "Gapura", Medan.di(-2.0, 18.6), 0.0, 130.0)
	g.name = "Gapura"
	_padat(g, [[Vector3(1.05, 4.2, 1.05), Vector3(-3.75, 2.0, 0)], [Vector3(1.05, 4.2, 1.05), Vector3(3.75, 2.0, 0)]])


## Tiang dan kawatnya. Juga dipakai menu utama.
static func tiang_listrik(induk: Node3D) -> void:
	var letak: Array[Transform3D] = []
	var puncak: Array = [[], []]
	var badan := StaticBody3D.new()
	badan.name = "TiangListrik"
	badan.collision_layer = 1
	badan.collision_mask = 0
	badan.add_to_group("bangunan")
	induk.add_child(badan)
	var kelompok := 1 if Halaman.tahun == 1997 else 2
	for g in kelompok:
		var daftar: Array = TIANG_JALAN if g == 0 else TIANG_NAIK
		for i in daftar.size():
			var p: Vector2 = daftar[i]
			# palangnya melintang terhadap arah kawat
			var a: Vector2 = daftar[maxi(i - 1, 0)]
			var b: Vector2 = daftar[mini(i + 1, daftar.size() - 1)]
			var arah := (b - a).normalized()
			var miring := 0.03 * sin(i * 2.3 + g)
			var t := Transform3D(Basis(Vector3.UP, atan2(arah.x, arah.y)) * Basis(Vector3.BACK, miring), Medan.di(p.x, p.y))
			letak.append(t)
			(puncak[g] as Array).append(t)
			_tiang_padat(badan, 0.14, 4.0, t.origin)
	Halaman._banyak(induk, "Tiang_Listrik", letak, 130.0)
	var k := Tukang.new(induk, "Kawat", Transform3D(), 5)
	var bahan := k.potong("kawat", "luar")
	for g in kelompok:
		for i in (puncak[g] as Array).size() - 1:
			var a: Transform3D = puncak[g][i]
			var b: Transform3D = puncak[g][i + 1]
			var putus := g == 1 and i == 3 and Halaman.tahun == 2009
			for s: float in [-0.66, 0.66]:
				if putus and s > 0.0:          # yang satu ini menjuntai sampai ke tanah
					var u := a * Vector3(s, 7.3, 0)
					_kawat(k, bahan, u, u.lerp(b * Vector3(s, 7.3, 0), 0.22) - Vector3.UP * 3.4, 0.0)
					var bawah := Medan.di(lerpf(a.origin.x, b.origin.x, 0.3), lerpf(a.origin.z, b.origin.z, 0.3), 0.03)
					_kawat(k, bahan, u.lerp(b * Vector3(s, 7.3, 0), 0.22) - Vector3.UP * 3.4, bawah, -0.35)
				else:
					_kawat(k, bahan, a * Vector3(s, 7.3, 0), b * Vector3(s, 7.3, 0), 0.75 + 0.12 * (i % 3))
	# dari jalan besar ke tiang pertama
	for s: float in ([-0.66, 0.66] if kelompok == 2 else []):
		_kawat(k, bahan, (puncak[0][3] as Transform3D) * Vector3(0, 7.2, s * 0.5), (puncak[1][0] as Transform3D) * Vector3(s, 7.3, 0), 0.6)
		_kawat(k, bahan, (puncak[1][4] as Transform3D) * Vector3(s, 7.3, 0), Halaman.LETAK["rumah"] + Vector3(-5.0 + s * 0.3, 6.9, 5.6), 0.35)
	k.selesai()
	k.badan.queue_free()


# ===================== LAPANGAN: BEKAS PESTA 17 AGUSTUS 1998 =====================
static func _lapangan(j: Jelajah) -> void:
	var p := _taruh(j, "Panggung", Medan.di(-47.5, -3.0), 8.0)
	p.name = "Panggung"
	_padat(p, [[Vector3(5.3, 0.82, 3.0), Vector3(0, 0.41, 0)], [Vector3(5.4, 2.2, 0.12), Vector3(0, 1.9, -1.5)], [Vector3(0.9, 0.4, 0.8), Vector3(-1.8, 0.2, 1.9)], [Vector3(0.95, 0.75, 0.4), Vector3(-1.8, 1.17, -1.0)]])
	for d: Array in [[Vector2(-54.4, 5.0), 90.0], [Vector2(-23.8, 5.0), -90.0]]:
		var g := _taruh(j, "Gawang", Medan.di(d[0].x, d[0].y), d[1])
		_padat(g, [[Vector3(0.12, 2.1, 0.12), Vector3(-2.2, 1.05, 0)], [Vector3(0.12, 2.1, 0.12), Vector3(2.2, 1.05, 0)]])
	var tb := _taruh(j, "Tiang_Bendera", Medan.di(-36.4, -3.4), 20.0)
	_padat(tb, [[Vector3(0.7, 0.3, 0.7), Vector3(0, 0.1, 0)], [Vector3(0.12, 5.0, 0.12), Vector3(0, 2.5, 0)]])
	var pp := _taruh(j, "Panjat_Pinang", Medan.di(-30.4, 9.8), 35.0)
	_padat(pp, [[Vector3(0.3, 6.0, 0.3), Vector3(0, 3.0, 0)]])
	var kr := _taruh(j, "Kerupuk", Medan.di(-43.6, 10.6), 14.0)
	_padat(kr, [[Vector3(0.1, 1.9, 0.1), Vector3(-1.72, 0.95, 0)], [Vector3(0.1, 1.9, 0.1), Vector3(1.72, 0.95, 0)]])
	var umbul: Array[Transform3D] = []
	for u: Vector2 in [Vector2(-55.6, 13.4), Vector2(-49.4, 14.6), Vector2(-43.2, 14.8), Vector2(-37.0, 14.6), Vector2(-30.8, 14.7), Vector2(-24.6, 13.6), Vector2(-42.6, -5.9), Vector2(-38.4, -5.9)]:
		umbul.append(Transform3D(Basis(Vector3.UP, sin(u.x * 3.1) * 0.7) * Basis(Vector3.BACK, 0.07 * sin(u.x)), Medan.di(u.x, u.y)))
	Halaman._banyak(j, "Umbul", umbul, 80.0)
	var baru := Halaman.pesta()
	for i in 5:                            # sebelas tahun kemudian satu sudah hilang dan satu jatuh
		if i == 2 and not baru:
			continue
		bentang(j, "Rumbai", umbul[i].origin + Vector3.UP * 2.9, umbul[i + 1].origin + Vector3.UP * (2.9 if i != 3 or baru else 0.35))
	bentang(j, "Rumbai", umbul[6].origin + Vector3.UP * 3.0, umbul[7].origin + Vector3.UP * 3.0)
	bentang(j, "Rumbai", p.to_global(Vector3(2.6, 2.95, -1.4)), tb.position + Vector3.UP * 3.3)
	for d: Array in [[Vector2(-40.0, 13.4), 4.0], [Vector2(-33.8, 13.2), -7.0], [Vector2(-46.4, 13.0), 12.0]]:
		_padat(_taruh(j, "Bangku", Medan.di(d[0].x, d[0].y), d[1], 50.0), [[Vector3(1.5, 0.46, 0.34), Vector3(0, 0.23, 0)]])
	_taruh(j, "Sandal", Medan.di(-39.4, 4.0, 0.01), 200.0, 30.0)
	_taruh(j, "Botol", Medan.di(-44.9, -0.9, 0.04), 40.0, 30.0).rotation_degrees.z = 84.0


# ===================== BERINGIN =====================
static func _beringin(j: Jelajah) -> void:
	var b := _taruh(j, "Beringin", Medan.di(19.0, -13.0), 200.0, 130.0)
	b.name = "Beringin"
	var badan := _padat(b, [])
	_tiang_padat(badan, 1.0, 4.0, Vector3.ZERO)
	for i in 9:                            # akar banirnya
		var a := TAU * i / 9.0
		_tiang_padat(badan, 0.28, 0.7, Vector3(cos(a) * 1.25, -0.2, sin(a) * 1.25))
	var ayun := Aset.bagian(b, "Ayunan")
	if ayun:
		var g := ayun.create_tween().set_loops()
		g.tween_property(ayun, "rotation:z", 0.075, 1.9).from(-0.075).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		g.tween_property(ayun, "rotation:z", -0.075, 1.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var l := _taruh(b, "Layangan", Vector3(-3.6, 5.9, 3.2), 30.0, 60.0)
	l.rotation_degrees = Vector3(-24, 30, 38)
	_padat(_taruh(j, "Bangku", Medan.di(15.6, -9.4), 34.0, 50.0), [[Vector3(1.5, 0.46, 0.34), Vector3(0, 0.23, 0)]])


# ===================== RUMAH LAMA DAN TANAH GARAPAN =====================
static func _rumah_lama(j: Jelajah) -> void:
	var a := _taruh(j, "Rumah_Lama_A", Medan.di(50.2, -15.4), 12.0)
	var bd := _padat(a, [[Vector3(4.5, 2.6, 3.9), Vector3(0.0, 2.3, 0)]])
	for x: float in [-2.1, 2.1]:
		for z: float in [-1.8, 1.8]:
			Rakit.badan(bd, Vector3(0.18, 1.1, 0.18), Vector3(x, 0.5, z))
	var b := _taruh(j, "Rumah_Lama_B", Medan.di(52.6, -9.9), -22.0)
	_padat(b, [[Vector3(4.6, 1.1, 3.6), Vector3(-0.1, 0.55, 0)], [Vector3(0.14, 2.1, 0.14), Vector3(2.75, 1.05, 1.6)], [Vector3(0.14, 2.1, 0.14), Vector3(3.65, 1.05, 1.6)]])


static func _garapan(j: Jelajah) -> void:
	var e := _taruh(j, "Ekskavator", Medan.di(52.5, 4.6), -118.0)
	e.name = "Ekskavator"
	_padat(e, [[Vector3(2.6, 1.0, 3.5), Vector3(0, 0.5, 0)], [Vector3(2.3, 1.2, 3.0), Vector3(-0.1, 1.5, -0.4)], [Vector3(1.0, 1.4, 1.5), Vector3(0.65, 2.4, 0.3)], [Vector3(0.95, 1.5, 1.2), Vector3(1.05, 0.7, 4.2)]])
	var p := _taruh(j, "Papan_Proyek", Medan.di(43.4, 11.6), -72.0)
	_padat(p, [[Vector3(2.4, 2.3, 0.12), Vector3(0, 1.15, 0)]])
	var baca := Perangkat.baru(p, Vector3(0, 1.5, 0.1), func(_p: PemainJelajah) -> String: return Cerita.t("baca"), func(_p: PemainJelajah) -> void: j.baca("kontraktor"))
	baca.j_jari = 0.8
	baca.j_jauh = 4.0
	var acak := RandomNumberGenerator.new()
	acak.seed = 7
	var tunggul: Array[Transform3D] = []
	var b := StaticBody3D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	b.add_to_group("bangunan")
	j.add_child(b)
	for q: Vector2 in [Vector2(44.6, 2.0), Vector2(47.2, 9.4), Vector2(50.4, 12.6), Vector2(56.8, 10.4), Vector2(58.6, 3.2), Vector2(57.2, -1.6), Vector2(45.4, 6.4), Vector2(53.4, 9.2), Vector2(48.8, 2.6)]:
		tunggul.append(Transform3D(Basis(Vector3.UP, acak.randf() * TAU).scaled(Vector3.ONE * acak.randf_range(0.8, 1.2)), Medan.di(q.x, q.y)))
		_tiang_padat(b, 0.42, 0.45, Medan.di(q.x, q.y))
	Halaman._banyak(j, "Tunggul", tunggul, 70.0)
	var patok: Array[Transform3D] = []
	for q: Vector2 in PATOK:
		patok.append(Transform3D(Basis(Vector3.UP, acak.randf() * TAU) * Basis(Vector3.RIGHT, acak.randf_range(-0.08, 0.08)), Medan.di(q.x, q.y)))
	Halaman._banyak(j, "Patok", patok, 60.0)


# ===================== MENYEBERANGI KALI =====================
## Titian kayu dari jalan setapak di bawah rumah ke kaki corong pabrik.
static func _titian(j: Jelajah) -> void:
	var a := Vector3(-17.2, Medan.tinggi(-17.4, -65.4) + 0.12, -65.4)
	var b := Vector3(-25.8, Medan.tinggi(-25.8, -65.4) + 0.12, -65.4)
	var n := _taruh(j, "Titian", a)
	n.name = "Titian"
	var x := (b - a).normalized()
	n.basis = Basis(x * (a.distance_to(b) / 8.6), x.cross(Vector3.BACK), Vector3.FORWARD)
	_padat(n, [[Vector3(9.2, 0.14, 1.35), Vector3(4.3, -0.09, 0)], [Vector3(8.6, 0.9, 0.06), Vector3(4.3, 0.45, -0.7)], [Vector3(8.6, 0.9, 0.06), Vector3(4.3, 0.45, 0.7)]])


## Rel lori dari dermaga muat di barak ke gerbang pabrik, di atas kuda-kuda selama tanahnya rendah.
static func _rel(j: Jelajah) -> void:
	var akar := Node3D.new()
	akar.name = "RelLori"
	j.add_child(akar)
	var a := Medan.REL_ATAS + Vector3(0, 0.1, 0)
	var b := Medan.REL_BAWAH + Vector3(0, 0.1, 0)
	var n := ceili(a.distance_to(b) / 2.0)
	var z := (a - b).normalized()              # sumbu +z potongan rel menghadap ke atas lereng
	var dasar := Basis(Vector3.RIGHT, z.cross(Vector3.RIGHT), z)
	var rel: Array[Transform3D] = []
	var balok: Array[Transform3D] = []
	var kuda: Array[Transform3D] = []
	for i in n:
		var p := a.lerp(b, (i + 0.5) / n)
		rel.append(Transform3D(dasar, p))
		var ujung := a.lerp(b, float(i) / n)
		if p.y - Medan.tinggi(p.x, p.z) > 0.3:
			balok.append(Transform3D(dasar, p))
		if ujung.y - Medan.tinggi(ujung.x, ujung.z) > 0.45:
			kuda.append(Transform3D(Basis(), ujung + Vector3(0, -0.18, 0)))
	for i in range(1, 3):                      # di atas dermaga relnya datar
		rel.append(Transform3D(Basis(), a + Vector3(0, 0, i * 2.0 - 1.0)))
	Halaman._banyak(akar, "Rel", rel, 80.0)
	Halaman._banyak(akar, "Balok_Rel", balok, 80.0)
	Halaman._banyak(akar, "Kuda_Rel", kuda, 90.0)
	var badan := StaticBody3D.new()
	badan.collision_layer = 1
	badan.collision_mask = 0
	badan.add_to_group("bangunan")
	akar.add_child(badan)
	var cs := Rakit.badan(badan, Vector3(0.95, 0.16, a.distance_to(b)), Vector3.ZERO)
	cs.transform = Transform3D(dasar, (a + b) * 0.5)
	var h := _taruh(akar, "Penahan_Rel", a + Vector3(0, -0.05, 3.6), 180.0)
	_padat(h, [[Vector3(1.4, 0.9, 0.3), Vector3(0, 0.45, 0)]])
	if Halaman.tahun == 2009:
		var l := LoriRel.new()
		l.name = "Lori"
		akar.add_child(l)


# ===================== TUMBUHAN SELAIN SAWIT =====================
static func _mesh_rumah(nama: String) -> Mesh:
	if not _mesh.has(nama):
		_mesh[nama] = Kebun.ambil_mesh("Rumah/%s.gltf" % nama)
	return _mesh[nama]


## Di sini tidak boleh tumbuh bambu: ban berjalan pabrik, dan jalan dari titian ke kakinya.
const TANPA_BAMBU := Rect2(-34.0, -71.4, 9.6, 8.4)


## Bambu sepanjang kali, pisang di belakang rumah-rumah, eceng di air yang diam, hutan di bukit luar.
static func tumbuhan(k: Kebun) -> void:
	var acak := RandomNumberGenerator.new()
	acak.seed = 53
	var acak_putar := func(p: Vector3, kecil: float, besar: float) -> Transform3D:
		return Transform3D(Basis(Vector3.UP, acak.randf() * TAU).scaled(Vector3.ONE * acak.randf_range(kecil, besar)), p)
	var bambu: Array[Transform3D] = []
	var eceng: Array[Transform3D] = []
	var sisi := 1.0
	for i in Medan.KALI.size() - 1:
		var a: Vector2 = Medan.KALI[i]
		var b: Vector2 = Medan.KALI[i + 1]
		var samping := (b - a).normalized().orthogonal()
		var d := 0.0
		while d < a.distance_to(b):
			var p := a.lerp(b, d / a.distance_to(b))
			sisi = -sisi
			var q := p + samping * sisi * acak.randf_range(4.7, 6.2)
			if k.batas.grow(-1.0).has_point(q) and k.jarak_setapak(q) > 1.6 and absf(q.x + 40.8) > 3.0 and Medan.jarak_kali(q.x, q.y) > 4.0:
				var t: Transform3D = acak_putar.call(Medan.di(q.x, q.y, -0.1), 0.8, 1.12)
				if not TANPA_BAMBU.has_point(q):
					bambu.append(t)
			if acak.randf() < 0.75:
				var e := p + samping * acak.randf_range(-1.1, 1.1)
				eceng.append(acak_putar.call(Vector3(e.x, Medan.AIR_KALI + 0.01, e.y), 0.7, 1.2))
			d += acak.randf_range(5.0, 8.0)
	for c: Vector3 in Medan.KOLAM:
		for n in int(c.z * 2.0):
			var a := acak.randf() * TAU
			var r := c.z * acak.randf_range(0.45, 0.92)
			eceng.append(acak_putar.call(Vector3(c.x + cos(a) * r, Medan.AIR_KALI + 0.01, c.y + sin(a) * r), 0.8, 1.4))
	k.sebar("Bambu", _mesh_rumah("Bambu"), bambu, 0.0, 85.0, true)
	k.sebar("Eceng", _mesh_rumah("Eceng"), eceng, 0.0, 45.0, false)
	var pisang: Array[Transform3D] = []
	for p: Vector2 in PISANG:
		pisang.append(acak_putar.call(Medan.di(p.x, p.y, -0.05), 0.85, 1.15))
	k.sebar("Pisang", _mesh_rumah("Pisang"), pisang, 0.0, 70.0, true)
