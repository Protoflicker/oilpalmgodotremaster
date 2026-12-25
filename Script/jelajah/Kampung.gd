class_name Kampung
extends RefCounted
## Kampung di pinggir jalan besar, Juli 1997: rumah-rumah kayu berberanda, warung, sumur, dan jemuran.
## Tanah dan jalannya sama dengan kebun; bangunan kebunnya tidak ada.

const LAPANG: Array[Rect2] = [Rect2(-64, 6, 128, 14), Rect2(-64, 31, 128, 14)]
const MUNDUR := 15.5                   # dari tengah jalan ke tengah rumah
const LANTAI := 0.5
const ATAS := 2.95

## x, sisi jalan (-1 utara, 1 selatan), lebar, jenis dinding, warna dinding, warna daun jendela, seng baru
const RUMAH := [
	[-57.5, -1, 5.0, "sirih", Color("#a8a184"), Color("#5d7a72"), false],
	[-43.0, -1, 5.8, "papan", Color("#8fb0a6"), Color("#d8cda6"), true],        # rumah pemain
	[-29.5, -1, 5.2, "sirih", Color("#b99f77"), Color("#6b5140"), false],
	[-9.0, -1, 6.2, "papan", Color("#c9b98c"), Color("#7d9490"), true],
	[6.5, -1, 5.0, "papan", Color("#9a7f60"), Color("#c3b58d"), false],
	[23.0, -1, 5.6, "sirih", Color("#a9bcae"), Color("#8a5f4a"), true],
	[39.5, -1, 5.2, "papan", Color("#b7a58a"), Color("#5f7c85"), false],
	[55.5, -1, 5.4, "sirih", Color("#9c8a6c"), Color("#cbbf98"), true],
	[-50.5, 1, 5.4, "papan", Color("#b0a07c"), Color("#66847d"), true],
	[-34.0, 1, 5.0, "sirih", Color("#8f9f92"), Color("#c9b98c"), false],
	[-16.5, 1, 5.8, "papan", Color("#a5876a"), Color("#dccfa9"), false],
	[1.5, 1, 5.2, "sirih", Color("#c2b48e"), Color("#7a5a47"), true],
	[17.5, 1, 5.6, "papan", Color("#8aa29b"), Color("#d2c49b"), false],
	[34.0, 1, 5.0, "sirih", Color("#b59c7b"), Color("#5f7a74"), true],
	[51.0, 1, 5.8, "papan", Color("#a9a48c"), Color("#86604c"), false],
]
const PEMAIN := 1                      # nomor rumah pemain di RUMAH


## Tanah yang gundul: halaman tiap rumah dan jalan masuknya.
static func pekarangan() -> Array[Rect2]:
	var hasil: Array[Rect2] = []
	for r: Array in RUMAH:
		var x: float = r[0]
		var l: float = r[2]
		if int(r[1]) < 0:
			hasil.append(Rect2(x - l * 0.62, 14.2, l * 1.24, 4.2))
			hasil.append(Rect2(x - 0.8, 18.0, 1.6, 4.6))
		else:
			hasil.append(Rect2(x - l * 0.62, 33.7, l * 1.24, 4.0))
			hasil.append(Rect2(x - 0.8, 29.4, 1.6, 4.6))
	return hasil


static func bangun(j: Jelajah) -> void:
	for i in RUMAH.size():
		_rumah(j, RUMAH[i], i)
	var w := Tempat._taruh(j, "Warung", Medan.di(-19.2, 16.6), 3.0, 130.0)
	Tempat._padat(w, [[Vector3(3.15, 2.4, 2.15), Vector3(0, 1.2, 0)], [Vector3(3.2, 0.1, 0.42), Vector3(0, 1.0, 1.12)], [Vector3(2.4, 0.47, 0.3), Vector3(-0.1, 0.235, 1.75)]])
	for d: Array in [["Sumur", -36.4, 12.2, 0.0], ["Jemuran", -49.6, 14.6, 12.0], ["Kayu_Bakar", -39.6, 9.4, 90.0], ["Sumur", 14.4, 11.4, 30.0], ["Jemuran", 30.6, 14.4, -8.0], ["Jemuran", -25.4, 37.2, 5.0],
			["Bangku", -46.0, 15.2, 6.0], ["Bangku", -10.6, 15.4, -5.0], ["Gerobak", 9.8, 16.4, 60.0], ["Drum", -32.6, 14.0, 0.0], ["Ember", -37.5, 13.2, 0.0], ["Bangku", 3.2, 36.4, 184.0], ["Drum", 20.8, 37.0, 0.0],
			["Kandang_Ayam", 45.0, 12.0, 0.0], ["Raut_Bambu", -42.0, 16.4, 24.0], ["Kayu_Bakar", 12.0, 40.0, 0.0]]:
		var n := Tempat._taruh(j, d[0], Medan.di(d[1], d[2]), d[3], 70.0)
		if Aset.UKURAN.has(d[0]) and d[0] != "Raut_Bambu" and d[0] != "Jemuran":
			Aset.padat(n, d[0], 0.8 if d[0] == "Sumur" else -1.0)
	for a: Vector3 in [Vector3(-40.3, 17.2, 70), Vector3(-39.6, 18.0, 200), Vector3(-48.4, 17.4, 10), Vector3(-27.6, 16.8, 130), Vector3(-6.4, 17.1, 300), Vector3(25.0, 16.6, 40), Vector3(26.1, 17.4, 220), Vector3(-15.0, 35.0, 80)]:
		Tempat._taruh(j, "Ayam", Medan.di(a.x, a.y), a.z, 40.0)
	var acak := RandomNumberGenerator.new()
	acak.seed = 97
	var pisang: Array[Transform3D] = []
	var hutan: Array[Transform3D] = []
	for r: Array in RUMAH:
		var sisi: int = r[1]
		for k in 3:
			var x := float(r[0]) + acak.randf_range(3.6, 5.8) * (1.0 if k != 1 else -1.0)
			var z := Medan.JALAN_BESAR + sisi * acak.randf_range(15.0, 18.6)
			pisang.append(Transform3D(Basis(Vector3.UP, acak.randf() * TAU).scaled(Vector3.ONE * acak.randf_range(0.8, 1.2)), Medan.di(x, z, -0.05)))
		if acak.randf() < 0.6:
			var x := float(r[0]) + acak.randf_range(-6.5, 6.5)
			hutan.append(Transform3D(Basis(Vector3.UP, acak.randf() * TAU).scaled(Vector3.ONE * acak.randf_range(0.55, 0.8)), Medan.di(x, Medan.JALAN_BESAR + sisi * 19.4, -0.1)))
	j.kebun.sebar("Pisang", Tempat._mesh_rumah("Pisang"), pisang, 0.0, 120.0, true)
	j.kebun.sebar("Pohon_Kampung", Tempat._mesh_rumah("Pohon_Hutan_B"), hutan, 0.0, 200.0, true)
	Tempat.tiang_listrik(j)


## Rumah kayu dengan beranda. Di ruang tukangnya jalan ada di +z.
static func _rumah(j: Jelajah, r: Array, nomor: int) -> void:
	var sisi: int = r[1]
	var l: float = r[2]
	var dinding: Color = r[4]
	var daun: Color = r[5]
	var seng := Tukang.SENG if r[6] else Tukang.KARAT.lerp(Tukang.SENG, 0.35)
	var letak := Medan.di(r[0], Medan.JALAN_BESAR + sisi * MUNDUR)
	var putar := Basis(Vector3.UP, 0.0 if sisi < 0 else PI)
	# lantainya setinggi titik tertinggi tanah di bawahnya
	for x: float in [-l * 0.5, l * 0.5]:
		for z: float in [-2.1, 3.6]:
			var q := putar * Vector3(x, 0, z)
			letak.y = maxf(letak.y, Medan.tinggi(letak.x + q.x, letak.z + q.z))
	var t := Tukang.new(j, "Rumah_Kampung_%d" % nomor, Transform3D(putar, letak), 60 + nomor)
	var k := Rect2(-l * 0.5, -2.1, l, 4.2)
	t.kulit("luar", k, LANTAI, ATAS, r[3], dinding, "usbt", true)
	for x: float in [k.position.x, k.end.x]:
		t.segitiga("tepi_%d" % int(signf(x)), x, k.position.y, k.end.y, ATAS, 4.35, signf(x), dinding, false)
	t.pelana("atap", Rect2(k.position.x - 0.45, -2.65, l + 0.9, 5.3), 2.74, 4.42, seng)
	# beranda
	var p := t.potong("beranda", "luar")
	var muka := 3.6
	var kayu := Color("#8c7354")
	t.lantai(p, Rect2(k.position.x, 2.1, l, muka - 2.1), LANTAI, [], kayu)
	t.tabrak_kotak(Vector3(l, 0.2, muka - 2.1), Vector3(0, LANTAI - 0.1, (2.1 + muka) * 0.5))
	t.kotak(p, Vector3(l + 0.06, 0.18, 0.07), Vector3(0, LANTAI - 0.09, muka), Tukang.KAYU_TUA)
	for x: float in [k.position.x, k.end.x]:
		t.kotak(p, Vector3(0.07, 0.18, muka + 2.1), Vector3(x, LANTAI - 0.09, (muka - 2.1) * 0.5), Tukang.KAYU_TUA)
	t.kolong("kolong", Rect2(k.position.x, -2.1, l, muka + 2.1), LANTAI - 0.18, [])
	for x: float in [k.position.x + 0.1, 0.0, k.end.x - 0.1]:
		for z: float in [-2.0, 0.6, muka - 0.1]:
			t.kotak(p, Vector3(0.2, LANTAI + 0.8, 0.2), Vector3(x, (LANTAI - 0.16) * 0.5 - 0.4, z), Color("#7d776d"), Vector3.UP)
	for x: float in [k.position.x + 0.08, k.end.x - 0.08]:
		t.kotak(p, Vector3(0.1, 2.0, 0.1), Vector3(x, LANTAI + 1.0, muka - 0.1), daun.lerp(Tukang.KAYU_TUA, 0.4), Vector3.UP)
		t.tabrak_kotak(Vector3(0.1, 2.0, 0.1), Vector3(x, LANTAI + 1.0, muka - 0.1))
	t.seng("teras", Vector3(k.position.x - 0.35, 2.42, muka + 0.35), Vector3(k.end.x + 0.35, 2.42, muka + 0.35), Vector3(k.end.x + 0.35, 2.92, 2.12), Vector3(k.position.x - 0.35, 2.92, 2.12), false, seng)
	var pintu := l * (0.16 if nomor % 2 == 0 else -0.14)
	for d: Array in [[k.position.x + 0.05, pintu - 0.75], [pintu + 0.75, k.end.x - 0.05]]:
		if float(d[1]) - float(d[0]) > 0.6:
			t.langkan("langkan", Vector3(d[0], LANTAI, muka - 0.08), Vector3(d[1], LANTAI, muka - 0.08), daun.lerp(kayu, 0.35), 0.62)
	t.tangga("beranda", Vector3(pintu, 0.0, muka + 0.75), Vector3(pintu, LANTAI, muka + 0.02), 1.3, kayu, "luar")
	# pintu dan jendela
	var m := t.potong("muka", "luar")
	var z := 2.1 + Tukang.TEBAL * 0.5
	var kusen := daun.lerp(Tukang.KAYU_TUA, 0.55)
	t.kotak(m, Vector3(0.94, 2.02, 0.05), Vector3(pintu, LANTAI + 1.01, z + 0.01), Tukang.GELAP)
	for x: float in [-0.52, 0.52]:
		t.kotak(m, Vector3(0.1, 2.1, 0.1), Vector3(pintu + x, LANTAI + 1.05, z + 0.03), kusen, Vector3.UP)
	t.kotak(m, Vector3(1.14, 0.1, 0.1), Vector3(pintu, LANTAI + 2.1, z + 0.03), kusen)
	if nomor % 3 != 0:                     # daunnya terbuka ke luar, menempel di dinding
		t.kotak(m, Vector3(0.9, 1.98, 0.05), Vector3(pintu + 1.03, LANTAI + 1.0, z + 0.07), daun, Vector3.UP)
	else:
		t.kotak(m, Vector3(0.92, 1.98, 0.05), Vector3(pintu, LANTAI + 1.0, z + 0.04), daun, Vector3.UP)
	for x: float in [k.position.x + 0.95, k.end.x - 0.95]:
		if absf(x - pintu) < 1.5 and nomor % 3 != 0 and x > pintu:
			continue
		if absf(x - pintu) < 1.25:
			continue
		var buka := (nomor + int(x > 0.0)) % 2 == 0
		t.kotak(m, Vector3(0.98, 1.04, 0.05), Vector3(x, LANTAI + 1.42, z + 0.01), Tukang.GELAP if buka else daun, Vector3.UP)
		for s: float in [-1.0, 1.0]:
			t.kotak(m, Vector3(0.09, 1.16, 0.09), Vector3(x + s * 0.53, LANTAI + 1.42, z + 0.03), kusen, Vector3.UP)
			t.kotak(m, Vector3(1.15, 0.09, 0.09), Vector3(x, LANTAI + 1.42 + s * 0.56, z + 0.03), kusen)
			if buka:
				t.kotak(m, Vector3(0.44, 1.0, 0.05), Vector3(x + s * 0.80, LANTAI + 1.42, z + 0.07), daun, Vector3.UP)
			else:
				t.kotak(m, Vector3(0.44, 0.92, 0.03), Vector3(x + s * 0.235, LANTAI + 1.42, z + 0.045), daun.lerp(Color.WHITE, 0.08), Vector3.UP)
	# titian papan di atas parit
	if absf(float(r[0]) + 2.0) > 5.0 and absf(float(r[0]) - 12.5) > 4.0 and absf(float(r[0]) - 30.5) > 4.0 or sisi > 0:
		var dekat := MUNDUR - 6.5
		var y := maxf(Medan.tinggi(r[0], Medan.JALAN_BESAR + sisi * 5.0), Medan.tinggi(r[0], Medan.JALAN_BESAR + sisi * 8.0)) - letak.y + 0.05
		for i in 5:
			t.kotak(p, Vector3(0.28, 0.06, 3.0), Vector3(-0.6 + i * 0.3, y, dekat), t.beda(kayu, 0.12), Vector3.BACK)
		t.tabrak_kotak(Vector3(1.5, 0.08, 3.0), Vector3(0, y - 0.01, dekat))
	t.selesai()
