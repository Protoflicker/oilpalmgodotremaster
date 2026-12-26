class_name Denah
extends RefCounted
## Denah semua bangunan. Tiap fungsi menerima seorang Tukang dan mengisi bukaan, ruangan, serta
## perabotnya. Koordinatnya setempat: x ke timur, z ke selatan, nol di tanah.

const L0 := -2.10                      # ruang bawah tanah
const L1 := 1.30                       # lantai dasar, di atas tiang
const L2 := 4.40
const L3 := 7.25                       # loteng
const BORDES := L0 + 0.60              # di kaki tangga bawah tanah, tiga anak tangga di atas lantainya
const PUTIH := Color("#cfc8b2")
const HIJAU := Color("#3f6652")

## Lubang ruang bawah tanah di permukaan tanah (koordinat rumah).
const LUBANG_TANAH := Rect2(-6.58, -0.48, 8.86, 5.96)


## Bukaan di dinding. mx: dindingnya memanjang ke x. c: letak dinding, s: titik tengah bukaan di
## sepanjang dinding, y: lantainya. hadap: +1 atau -1, sisi luarnya (atau arah bukanya).
static func bukaan(id: String, jenis: String, mx: bool, c: float, s: float, y: float, hadap: float = 1.0, opsi: Dictionary = {}) -> Dictionary:
	var d := {"id": id, "jenis": jenis, "mx": mx, "c": c, "s": s, "y": y, "hadap": hadap, "lebar": 0.95, "bawah": 0.0, "atas": 2.10}
	match jenis:
		"jendela":
			d.merge({"lebar": 1.0, "bawah": 0.80, "atas": 1.95}, true)
		"pintu_gudang":
			d.merge({"lebar": 2.6, "atas": 2.8}, true)
		"pintu_besi":
			d.merge({"lebar": 0.9, "atas": 1.85}, true)
	d.merge(opsi, true)
	return d


static func ruang(nama: String, gaya: String, k: Rect2, y: float, tinggi: float, opsi: Dictionary = {}) -> Dictionary:
	var d := {"nama": nama, "gaya": gaya, "kotak": k, "y": y, "tinggi": tinggi}
	d.merge(opsi, true)
	return d


# ===================== RUMAH MANDOR =====================
static func rumah(t: Tukang) -> Array[Dictionary]:
	t.lubang.append_array([
		# lantai dasar
		bukaan("depan", "pintu", true, 5.5, 0.0, L1, 1.0, {"kunci": "palang"}),
		bukaan("tamu_1", "jendela", true, 5.5, -6.1, L1, 1.0),
		bukaan("tamu_2", "jendela", true, 5.5, -3.9, L1, 1.0),
		bukaan("makan_1", "jendela", true, 5.5, 3.7, L1, 1.0),
		bukaan("makan_2", "jendela", true, 5.5, 6.0, L1, 1.0),
		bukaan("makan_3", "jendela", false, 7.5, 2.6, L1, 1.0),
		bukaan("dapur", "pintu", false, 7.5, -3.4, L1, 1.0, {"kunci": "palang"}),
		bukaan("dapur_1", "jendela", true, -5.5, 4.5, L1, -1.0, {"rusak": true}),
		bukaan("kerja_1", "jendela", true, -5.5, -4.9, L1, -1.0, {"teralis": true}),
		bukaan("kerja_2", "jendela", false, -7.5, -2.8, L1, -1.0, {"teralis": true}),
		bukaan("angin", "angin", true, -5.5, -0.9, L1, -1.0, {"lebar": 0.6, "bawah": 1.75, "atas": 2.15}),
		bukaan("tamu", "lapang", false, -2.2, 3.4, L1, 1.0, {"lebar": 1.5, "atas": 2.3}),
		bukaan("lorong", "lapang", true, -1.0, 0.0, L1, 1.0, {"lebar": 4.24, "atas": 2.9}),
		bukaan("makan", "pintu", false, 2.2, -0.25, L1, 1.0),
		bukaan("kerja", "pintu", false, -2.2, -1.8, L1, -1.0, {"kunci": "kunci_kerja"}),
		bukaan("mandi", "pintu", true, -2.6, -1.2, L1, -1.0),
		bukaan("lorong_dapur", "pintu", false, 2.2, -1.8, L1, 1.0),
		bukaan("gudang_dapur", "pintu", false, 2.2, -3.9, L1, -1.0),
		bukaan("makan_dapur", "pintu", true, -1.0, 4.6, L1, -1.0),
		# lantai atas
		bukaan("balkon", "pintu", true, 5.5, 0.0, L2, 1.0),
		bukaan("surat_1", "jendela", true, 5.5, -5.0, L2, 1.0, {"palang": true}),
		bukaan("tidur_1", "jendela", true, 5.5, 5.0, L2, 1.0),
		bukaan("tidur_2", "jendela", false, 7.5, 2.0, L2, 1.0),
		bukaan("barang_1", "jendela", false, -7.5, -2.8, L2, -1.0),
		bukaan("barang_2", "jendela", true, -5.5, -5.0, L2, -1.0),
		bukaan("kosong_1", "jendela", true, -5.5, 4.9, L2, -1.0),
		bukaan("kosong_2", "jendela", false, 7.5, -3.4, L2, 1.0),
		bukaan("tidur", "pintu", false, 2.2, -0.35, L2, 1.0),
		bukaan("kosong", "pintu", false, 2.2, -1.95, L2, 1.0),
		bukaan("barang", "pintu", false, -2.2, -1.4, L2, -1.0),
		bukaan("surat", "pintu", false, -2.2, 2.6, L2, -1.0, {"kunci": "kunci_surat"}),
		bukaan("gudang_atas", "pintu", true, -2.6, 0.0, L2, -1.0),
		# ruang bawah tanah
		bukaan("bawah", "lapang", false, 1.1, 4.90, L0, 1.0, {"lebar": 0.84, "atas": 2.46}),
		bukaan("lubang_angin", "celah", true, -0.4, -2.6, 0.0, -1.0, {"lebar": 1.0, "bawah": 0.10, "atas": 0.36}),
	])
	var tangga_lantai := Rect2(1.1, 1.46, 1.1, 3.09)      # turun ke bawah tanah; tepinya tepat di puncak landaian
	var tangga_atas := Rect2(1.1, 0.55, 1.1, 4.05)
	var palka := Rect2(0.85, -5.05, 0.9, 0.9)
	var palka_loteng := Rect2(-0.42, -3.72, 0.84, 0.92)
	var r: Array[Dictionary] = [
		ruang("aula", "aula", Rect2(-2.2, -1.0, 4.4, 6.5), L1, 2.9, {"tanpa": "u", "lubang_lantai": [tangga_lantai], "lubang_langit": [tangga_atas], "lampu": Vector2(-0.6, 2.9)}),
		ruang("lorong", "aula", Rect2(-2.2, -2.6, 4.4, 1.6), L1, 2.9, {"tanpa": "s", "tanpa_lampu": true}),
		ruang("tamu", "tamu", Rect2(-7.5, 0.0, 5.3, 5.5), L1, 2.9),
		ruang("kerja", "kerja", Rect2(-7.5, -5.5, 5.3, 5.5), L1, 2.9),
		ruang("mandi", "mandi", Rect2(-2.2, -5.5, 2.6, 2.9), L1, 2.9),
		ruang("gudang_dapur", "gudang", Rect2(0.4, -5.5, 1.8, 2.9), L1, 2.9, {"lubang_lantai": [palka]}),
		ruang("dapur", "dapur", Rect2(2.2, -5.5, 5.3, 4.5), L1, 2.9),
		ruang("makan", "makan", Rect2(2.2, -1.0, 5.3, 6.5), L1, 2.9),
		ruang("atas", "aula", Rect2(-2.2, -2.6, 4.4, 8.1), L2, 2.65, {"lubang_lantai": [tangga_atas], "lampu": Vector2(-0.6, 0.6)}),
		ruang("tidur", "tidur", Rect2(2.2, -1.2, 5.3, 6.7), L2, 2.65),
		ruang("kosong", "kosong", Rect2(2.2, -5.5, 5.3, 4.3), L2, 2.65),
		ruang("barang", "gudang", Rect2(-7.5, -5.5, 5.3, 5.5), L2, 2.65),
		ruang("surat", "surat", Rect2(-7.5, 0.0, 5.3, 5.5), L2, 2.65),
		ruang("gudang_atas", "gudang", Rect2(-2.2, -5.5, 4.4, 2.9), L2, 2.65, {"lubang_langit": [palka_loteng]}),
		ruang("tangga_bawah", "beton", Rect2(1.1, 0.55, 1.1, 4.85), L0, 3.25, {"langit": false, "tanpa_lampu": true}),
		ruang("bawah", "beton", Rect2(-6.5, -0.4, 7.6, 5.8), L0, 2.5),
	]
	for x in r:
		t.ruangan(x)

	# kulit luar
	t.kulit("luar", Rect2(-7.5, -5.5, 15.0, 11.0), 1.0, 7.15, "sirih", PUTIH)
	_kotak_bawah_tanah(t)
	_tangga_rumah(t, tangga_lantai, tangga_atas)
	_loteng(t, palka_loteng)
	_beranda(t)
	_kolong_rumah(t, [palka])
	_atap_rumah(t)
	r.append(ruang("loteng", "loteng", Rect2(-7.5, -3.75, 15.0, 7.5), L3, 2.2, {"lampu": Vector2(3.0, 0.0)}))
	r.append(ruang("beranda", "aula", Rect2(-7.5, 5.5, 15.0, 2.6), L1, 2.9, {"lampu_dinding": true}))
	return r


## Kotak beton di kolong: ruang bawah tanah yang tersembul 60 cm di atas tanah.
static func _kotak_bawah_tanah(t: Tukang) -> void:
	var k := Rect2(-6.5, -0.4, 8.7, 5.8)
	t.kulit("beton", k, -0.02, 0.6, "semen", Color("#7d776d"), "usbt", true)
	var naik := Rect2(1.1, 0.55, 1.1, 4.85)
	t.kulit("beton_naik", naik, 0.6, 1.15, "semen", Color("#7d776d"), "usbt", true)
	var p := t.potong("beton_atas", "dalam")
	for q in Tukang.kurangi(k.grow(0.08), [naik]):
		t._datar(p, q, 0.6, Color("#6f6a62"), Vector3.RIGHT)
	for q in Tukang.kurangi(k, [naik]):
		t.tabrak_kotak(Vector3(q.size.x, 0.2, q.size.y), Vector3(q.get_center().x, 0.5, q.get_center().y))
	# jeruji di lubang anginnya
	for i in 4:
		t.kotak(t.potong("beton_u", "luar"), Vector3(0.03, 0.28, 0.03), Vector3(-3.0 + i * 0.27, 0.23, -0.4), Tukang.KARAT, Vector3.UP)


static func _tangga_rumah(t: Tukang, turun: Rect2, naik: Rect2) -> void:
	var kayu := Color("#8a5a3a")
	t.tangga("r_aula", Vector3(1.65, L1, 4.6), Vector3(1.65, L2, 0.55), 1.06, kayu, "dalam", true)
	# ke bawah tanah: turun ke bordes, lalu tiga anak tangga menyamping ke ruangannya
	var semen := Color("#7a746a")
	t.tangga("r_bawah_tangga", Vector3(1.65, BORDES, 4.5), Vector3(1.65, L1, 1.46), 1.02, semen)
	t.kotak(t.potong("r_bawah_tangga", "dalam"), Vector3(1.1, BORDES - L0, 0.9), Vector3(1.65, (BORDES + L0) * 0.5, 4.95), semen, Vector3.RIGHT)
	t.tabrak_kotak(Vector3(1.1, BORDES - L0, 0.9), Vector3(1.65, (BORDES + L0) * 0.5, 4.95))
	t.tangga("r_bawah_tangga", Vector3(0.42, L0, 4.90), Vector3(1.1, BORDES, 4.90), 0.82, semen)
	# tepi lubang di lantai atas
	var p := t.potong("r_atas", "dalam")
	for d: Array in [[Vector3(0.03, 0.2, naik.size.y), Vector3(naik.position.x, L2 - 0.1, naik.get_center().y)],
			[Vector3(naik.size.x, 0.2, 0.03), Vector3(naik.get_center().x, L2 - 0.1, naik.position.y)],
			[Vector3(naik.size.x, 0.2, 0.03), Vector3(naik.get_center().x, L2 - 0.1, naik.end.y)],
			[Vector3(0.05, 0.2, naik.size.y), Vector3(naik.end.x - 0.06, L2 - 0.1, naik.get_center().y)]]:
		t.kotak(p, d[0], d[1], Tukang.KAYU_TUA)
	# langkan di sekeliling lubangnya, terbuka di puncak tangga
	t.langkan("r_atas_langkan", Vector3(naik.position.x, L2, naik.position.y + 0.1), Vector3(naik.position.x, L2, naik.end.y), kayu)
	t.langkan("r_atas_langkan", Vector3(naik.position.x, L2, naik.end.y), Vector3(naik.end.x - 0.1, L2, naik.end.y), kayu)
	# pegangan di sisi tangga
	var q := t.potong("r_aula", "dalam")
	for i in 7:
		var f := (i + 0.5) / 7.0
		var kaki := Vector3(1.14, lerpf(L1, L2, f), lerpf(4.6, 0.55, f))
		t.batang(q, kaki, kaki + Vector3.UP * 0.9, 0.04, kayu)
	t.batang(q, Vector3(1.14, L1 + 0.9, 4.6), Vector3(1.14, L2 + 0.9, 0.55), 0.075, kayu)
	t.kotak(q, Vector3(0.13, 1.15, 0.13), Vector3(1.14, L1 + 0.57, 4.66), Tukang.KAYU_TUA)
	# dinding papan di bawah tangga, dengan pintu besi di dalamnya
	var hijau: Color = Tukang.GAYA["aula"]["bawah"]
	var bolong := [Rect2(0.6, L1, 0.9, 1.85)]
	var z := 0.55
	while z < 4.58:
		var w := minf(0.18, 4.6 - z)
		var atas := L1 + 3.1 * (4.6 - (z + w * 0.5)) / 4.05 - 0.10
		if atas > L1 + 0.05:
			var warna := t.beda(hijau, 0.08)
			for q2 in Tukang.kurangi(Rect2(z, L1, w - 0.012, atas - L1), bolong):
				t.persegi(q, Tukang.Muka.new(false, 1.06, -1.0), q2, warna, Vector3.UP)
				t.persegi(q, Tukang.Muka.new(false, 1.12, 1.0), q2, Tukang.KAYU_TUA, Vector3.UP)
		z += w
	z = 0.55
	while z < 4.5:
		var atas := L1 + 3.1 * (4.6 - (z + 0.2)) / 4.05 - 0.10
		for q2 in Tukang.kurangi(Rect2(z, L1, 0.4, maxf(atas - L1, 0.05)), bolong):
			t.tabrak_kotak(Vector3(0.08, q2.size.y, q2.size.x), Vector3(1.09, q2.get_center().y, q2.get_center().x))
		z += 0.4
	# dinding di belakangnya
	var m := Tukang.Muka.new(true, 0.51, -1.0)
	t.papan(q, m, Rect2(1.06, L1, 1.08, 2.9), [], 0.17, true, hijau, 0.08)
	t.papan(q, Tukang.Muka.new(true, 0.58, 1.0), Rect2(1.1, L1, 1.04, 2.9), [], 0.2, true, Tukang.KAYU_TUA, 0.12)
	t.dinding_tabrak(true, 0.55, 1.05, 2.2, L1, L1 + 2.9)
	# lantai kecil di balik pintu besi memakai lantai aula; ujungnya ditutup balok
	t.kotak(q, Vector3(1.06, 0.2, 0.05), Vector3(1.65, L1 - 0.11, turun.position.y), Tukang.KAYU_TUA)


static func _loteng(t: Tukang, palka: Rect2) -> void:
	var g: Dictionary = Tukang.GAYA["loteng"]
	var p := t.potong("r_loteng", "dalam")
	var k := Rect2(-7.42, -3.75, 14.84, 7.5)
	t.lantai(p, k, L3, [palka], g["lantai"])
	for q in Tukang.kurangi(k, [palka]):
		t.tabrak_kotak(Vector3(q.size.x, 0.18, q.size.y), Vector3(q.get_center().x, L3 - 0.09, q.get_center().y))
	for d: Array in [[-3.75, 1.0], [3.75, -1.0]]:
		t.papan(p, Tukang.Muka.new(true, d[0], d[1]), Rect2(-7.42, L3, 14.84, 1.1), [], 0.26, true, g["bawah"], 0.18)
		t.tabrak_kotak(Vector3(15.0, 1.3, 0.1), Vector3(0, L3 + 0.6, d[0] - d[1] * 0.05))
	for d: Array in [[Vector3(palka.size.x, 0.2, 0.03), Vector3(palka.get_center().x, L3 - 0.1, palka.position.y)], [Vector3(palka.size.x, 0.2, 0.03), Vector3(palka.get_center().x, L3 - 0.1, palka.end.y)],
			[Vector3(0.03, 0.2, palka.size.y), Vector3(palka.position.x, L3 - 0.1, palka.get_center().y)], [Vector3(0.03, 0.2, palka.size.y), Vector3(palka.end.x, L3 - 0.1, palka.get_center().y)]]:
		t.kotak(p, d[0], d[1], Tukang.KAYU)
	# kuda-kuda atap
	for x: float in [-5.0, -1.8, 1.8, 5.0]:
		t.batang(p, Vector3(x, L3, -3.7), Vector3(x, 10.4, 0.0), 0.12, Tukang.KAYU)
		t.batang(p, Vector3(x, L3, 3.7), Vector3(x, 10.4, 0.0), 0.12, Tukang.KAYU)
		t.batang(p, Vector3(x, 9.35, -1.95), Vector3(x, 9.35, 1.95), 0.1, Tukang.KAYU)


static func _beranda(t: Tukang) -> void:
	var kayu := Color("#8a6a4c")
	var p := t.potong("beranda", "luar")
	var k := Rect2(-7.58, 5.58, 15.16, 2.56)
	t.lantai(p, k, L1, [], kayu)
	t.kotak(p, Vector3(15.2, 0.2, 0.1), Vector3(0, L1 - 0.11, 8.14), PUTIH, Vector3.RIGHT)
	t.tabrak_kotak(Vector3(15.16, 0.15, 2.6), Vector3(0, L1 - 0.075, 6.85))
	var q := t.potong("balkon", "luar")
	t.lantai(q, k, L2, [], kayu)
	t.langit(p, k, L2 - 0.2, [], Color("#a99a74"))
	t.kotak(q, Vector3(15.2, 0.26, 0.1), Vector3(0, L2 - 0.12, 8.14), PUTIH, Vector3.RIGHT)
	t.kotak(q, Vector3(0.1, 0.26, 2.56), Vector3(-7.56, L2 - 0.12, 6.86), PUTIH, Vector3.BACK)
	t.kotak(q, Vector3(0.1, 0.26, 2.56), Vector3(7.56, L2 - 0.12, 6.86), PUTIH, Vector3.BACK)
	t.tabrak_kotak(Vector3(15.16, 0.2, 2.6), Vector3(0, L2 - 0.1, 6.85))
	for x: float in [-7.4, -3.9, -1.3, 1.3, 3.9, 7.4]:
		t.kotak(p, Vector3(0.17, 4.2, 0.17), Vector3(x, 2.1, 8.0), PUTIH, Vector3.UP)
		t.tabrak_kotak(Vector3(0.17, 6.4, 0.17), Vector3(x, 3.2, 8.0))
		t.kotak(q, Vector3(0.14, 2.05, 0.14), Vector3(x, L2 + 1.0, 8.0), PUTIH, Vector3.UP)
	for d: Array in [[-7.4, -3.9], [-3.9, -1.3], [1.3, 3.9], [3.9, 7.4]]:
		t.langkan("beranda", Vector3(d[0], L1, 8.0), Vector3(d[1], L1, 8.0), HIJAU)
	for x: float in [-7.45, 7.45]:
		t.langkan("beranda", Vector3(x, L1, 5.6), Vector3(x, L1, 8.0), HIJAU)
	# langkan balkon putus di ujung barat: jalan masuk yang kelihatan dari halaman
	t.langkan("balkon", Vector3(-5.5, L2, 8.0), Vector3(7.4, L2, 8.0), HIJAU)
	t.langkan("balkon", Vector3(7.45, L2, 5.6), Vector3(7.45, L2, 8.0), HIJAU)
	t.batang(q, Vector3(-5.5, L2 + 0.92, 8.0), Vector3(-6.7, L2 + 0.25, 8.35), 0.08, HIJAU)
	t.batang(q, Vector3(-6.3, L2 + 0.0, 8.0), Vector3(-6.15, L2 + 0.6, 8.1), 0.035, HIJAU)
	t.tangga("beranda", Vector3(0, 0, 10.0), Vector3(0, L1, 8.12), 1.9, kayu, "luar")
	# dapur: teras kecil dan tangganya
	t.lantai(p, Rect2(7.58, -4.15, 1.4, 1.5), L1, [], kayu)
	t.tabrak_kotak(Vector3(1.45, 0.15, 1.5), Vector3(8.28, L1 - 0.075, -3.4))
	for z: float in [-4.05, -2.75]:
		t.kotak(p, Vector3(0.12, L1, 0.12), Vector3(8.85, L1 * 0.5, z), Tukang.KAYU_TUA, Vector3.UP)
		t.langkan("beranda", Vector3(7.65, L1, z), Vector3(8.9, L1, z), HIJAU)
	t.tangga("beranda", Vector3(10.85, 0, -3.4), Vector3(8.98, L1, -3.4), 1.15, kayu, "luar")


static func _kolong_rumah(t: Tukang, bolong: Array) -> void:
	var beton := Rect2(1.1, 0.55, 1.1, 4.85)
	t.kolong("kolong", Rect2(-7.5, -5.5, 15.0, 13.6), L1 - 0.15, bolong + [beton])
	var p := t.potong("kolong", "dalam")
	for x: float in [-7.3, -4.8, -2.3, 0.2, 2.6, 5.0, 7.3]:
		for z: float in [-5.3, -2.7, 0.2, 2.8, 5.45]:
			if x > -6.7 and x < 2.4 and z > -0.6:
				continue
			t.kotak(p, Vector3(0.24, L1 - 0.15, 0.24), Vector3(x, (L1 - 0.15) * 0.5, z), Color("#7d776d"), Vector3.UP)
			t.tabrak_kotak(Vector3(0.24, L1 - 0.15, 0.24), Vector3(x, (L1 - 0.15) * 0.5, z))
	# kisi-kisi di sekelilingnya; dua celah tempat orang bisa merangkak masuk
	for d: Array in [[Vector3(-7.5, 0, -5.5), Vector3(-6.9, 0, -5.5)], [Vector3(-5.5, 0, -5.5), Vector3(7.5, 0, -5.5)],
			[Vector3(-7.5, 0, -5.5), Vector3(-7.5, 0, 8.05)], [Vector3(7.5, 0, -5.5), Vector3(7.5, 0, 0.3)], [Vector3(7.5, 0, 1.8), Vector3(7.5, 0, 8.05)],
			[Vector3(-7.5, 0, 8.05), Vector3(-1.0, 0, 8.05)], [Vector3(1.0, 0, 8.05), Vector3(7.5, 0, 8.05)]]:
		t.langkan("kisi", d[0], d[1], Color("#6d6a55"), 1.06)


static func _atap_rumah(t: Tukang) -> void:
	t.segitiga("tepi_t", 7.5, -5.5, 5.5, 7.15, 10.5, 1.0, PUTIH, true, [Rect2(-0.4, 8.2, 0.8, 0.7)])
	t.segitiga("tepi_b", -7.5, -5.5, 5.5, 7.15, 10.5, -1.0, PUTIH, true, [Rect2(-0.4, 8.2, 0.8, 0.7)])
	t.pelana("atap", Rect2(-8.3, -6.4, 16.6, 12.8), 6.65, 10.55)
	# papan tepi atap
	for z: float in [-6.4, 6.4]:
		t.kotak(t.potong("atap_s", "luar"), Vector3(16.6, 0.2, 0.06), Vector3(0, 6.62, z), HIJAU, Vector3.RIGHT)
	for x: float in [-8.3, 8.3]:
		t.batang(t.potong("atap_s", "luar"), Vector3(x, 6.62, 6.4), Vector3(x, 10.5, 0.0), 0.14, HIJAU)
		t.batang(t.potong("atap_u", "luar"), Vector3(x, 6.62, -6.4), Vector3(x, 10.5, 0.0), 0.14, HIJAU)
	# atap balkon
	t.seng("atap_balkon", Vector3(-7.9, 6.32, 8.75), Vector3(7.9, 6.32, 8.75), Vector3(7.9, 6.74, 5.6), Vector3(-7.9, 6.74, 5.6))
	# gudang kayu bakar di sisi barat: atapnya landai dan bisa dinaiki
	t.seng("atap_kayu", Vector3(-10.25, 2.40, 1.5), Vector3(-10.25, 2.40, 6.7), Vector3(-7.6, 3.10, 6.7), Vector3(-7.6, 3.10, 1.5))
	var p := t.potong("gudang_kayu", "luar")
	for z: float in [1.7, 4.1, 6.5]:
		t.kotak(p, Vector3(0.12, 2.4, 0.12), Vector3(-10.0, 1.2, z), Tukang.KAYU_TUA, Vector3.UP)
		t.tabrak_kotak(Vector3(0.12, 2.4, 0.12), Vector3(-10.0, 1.2, z))


# ===================== BANGUNAN LAIN =====================
## Barak buruh: empat belas kamar dalam dua baris yang saling membelakangi, beranda keliling, dan
## gudang alat di ujung timur. Kamar 1 sampai 7 menghadap lapangan, 8 sampai 14 menghadap kali.
const LEBAR_KAMAR := 2.8
const LANTAI_BARAK := 0.5
## Penghuninya menurut nomor kamar.
const KAMAR := ["giran", "bakri", "ngatijo", "dulah", "sarman", "parlin", "usman", "marsan", "tumino", "jumadi", "rusli", "hotman", "paimin", "sahrul"]


## Sudut barat laut kamar ke-n (1..14), koordinat barak.
static func letak_kamar(n: int) -> Rect2:
	var selatan := n <= 7
	return Rect2(-9.8 + LEBAR_KAMAR * (n - 1 if selatan else 14 - n), 0.0 if selatan else -3.0, LEBAR_KAMAR, 3.0)


static func barak(t: Tukang) -> Array[Dictionary]:
	const Y := LANTAI_BARAK
	var r: Array[Dictionary] = []
	for n in range(1, 15):
		var k := letak_kamar(n)
		var hadap := 1.0 if n <= 7 else -1.0
		t.lubang.append(bukaan("kamar_%d" % n, "pintu_papan", true, 3.0 * hadap, k.position.x + 0.75, Y, hadap, {"kunci": "kunci_kamar"}))
		t.lubang.append(bukaan("jendela_%d" % n, "jendela", true, 3.0 * hadap, k.position.x + 2.05, Y, hadap, {"teralis": true}))
		r.append(ruang("kamar_%d" % n, "kamar_%s" % "abcd"[(n * 5) % 4], k, Y, 2.4))
	t.lubang.append(bukaan("barak_gudang", "pintu_papan", false, 13.0, 0.0, Y, 1.0))
	r.append(ruang("barak_gudang", "gudang", Rect2(9.8, -3.0, 3.2, 6.0), Y, 2.4))
	for x in r:
		t.ruangan(x)
	var k := Rect2(-9.8, -3.0, 22.8, 6.0)
	var cat := Color("#8c9288")
	t.kulit("luar", k, Y, 3.0, "papan", cat)
	for x: float in [-9.8, 13.0]:
		t.segitiga("tepi_%d" % int(x), x, -3.0, 3.0, 3.0, 4.62, signf(x), cat, false)
	t.pelana("atap", Rect2(-12.0, -5.2, 27.2, 10.4), 2.42, 4.85)
	# beranda keliling di atas tiang pendek
	var luar := Rect2(-11.4, -4.6, 26.0, 9.2)
	var kayu := Color("#80664c")
	var p := t.potong("beranda", "luar")
	for q in Tukang.kurangi(luar, [k.grow(0.08)]):
		t.lantai(p, q, Y, [], kayu)
		t.tabrak_kotak(Vector3(q.size.x, 0.16, q.size.y), Vector3(q.get_center().x, Y - 0.08, q.get_center().y))
	for d: Array in [[Vector3(luar.size.x, 0.2, 0.08), Vector3(luar.get_center().x, Y - 0.1, luar.end.y)], [Vector3(luar.size.x, 0.2, 0.08), Vector3(luar.get_center().x, Y - 0.1, luar.position.y)],
			[Vector3(0.08, 0.2, luar.size.y), Vector3(luar.position.x, Y - 0.1, 0.0)], [Vector3(0.08, 0.2, luar.size.y), Vector3(luar.end.x, Y - 0.1, 0.0)]]:
		t.kotak(p, d[0], d[1], Tukang.KAYU_TUA)
	t.kolong("kolong", luar, Y - 0.16, [])
	var x := -11.3
	while x < 14.6:
		for z: float in [-4.5, 4.5]:
			t.kotak(p, Vector3(0.13, 2.75, 0.13), Vector3(x, 1.38, z), beda_kayu(kayu, x), Vector3.UP)
			t.tabrak_kotak(Vector3(0.13, 2.75, 0.13), Vector3(x, 1.38, z))
		for z: float in [-3.0, 0.0, 3.0]:
			t.kotak(p, Vector3(0.2, Y - 0.1, 0.2), Vector3(x, (Y - 0.1) * 0.5, z), Color("#7d776d"), Vector3.UP)
		x += 2.58
	for d: Array in [[Vector3(-7.0, 0.0, 5.7), Vector3(-7.0, Y, 4.6)], [Vector3(4.2, 0.0, 5.7), Vector3(4.2, Y, 4.6)], [Vector3(0.0, 0.0, -5.7), Vector3(0.0, Y, -4.6)], [Vector3(15.7, 0.0, 0.0), Vector3(14.6, Y, 0.0)]]:
		t.tangga("beranda", d[0], d[1], 1.4, kayu, "luar")
	for d: Array in [[-11.3, -7.8], [-6.2, -1.0], [-1.0, 3.4], [5.0, 9.0], [9.0, 14.5]]:
		t.langkan("langkan_s", Vector3(d[0], Y, 4.5), Vector3(d[1], Y, 4.5), kayu, 0.8)
	return r


static func beda_kayu(warna: Color, x: float) -> Color:
	return warna.lerp(Tukang.KAYU_TUA, 0.25 + 0.25 * sin(x * 3.7))


## Gudang: rak, tumpukan pupuk, dan para-para tinggi yang tangganya sudah dibawa pergi.
static func gudang(t: Tukang) -> Array[Dictionary]:
	const Y := 0.12
	t.lubang.append_array([
		bukaan("gudang", "pintu_gudang", true, 4.0, -1.0, Y, 1.0, {"kunci": "kunci_gudang"}),
		bukaan("papan_gudang", "lapang", true, -4.0, 4.6, Y, -1.0, {"lebar": 0.85, "atas": 1.15}),
		bukaan("angin_1", "angin", false, -6.0, 1.0, Y, -1.0, {"lebar": 1.4, "bawah": 3.2, "atas": 3.7}),
		bukaan("angin_2", "angin", false, 6.0, -1.0, Y, 1.0, {"lebar": 1.4, "bawah": 3.2, "atas": 3.7}),
	])
	var r: Array[Dictionary] = [ruang("gudang", "gudang", Rect2(-6, -4, 12, 8), Y, 4.3, {"lampu": Vector2(1.0, 0.5)})]
	t.ruangan(r[0])
	var k := Rect2(-6, -4, 12, 8)
	t.kulit("dasar", k.grow(0.04), -0.1, Y, "semen", Color("#8b857a"))
	t.kulit("luar", k, Y, 4.5, "papan", Color("#7b5a45"))
	for x: float in [-6.0, 6.0]:
		t.segitiga("tepi_%d" % int(x), x, -4.0, 4.0, 4.5, 6.6, signf(x), Color("#7b5a45"), false)
	t.pelana("atap", Rect2(-6.8, -5.0, 13.6, 10.0), 4.12, 6.7)
	# para-para
	var p := t.potong("para", "dalam")
	t.lantai(p, Rect2(-5.9, -3.9, 3.6, 4.4), 2.72, [], Tukang.KAYU)
	t.langit(p, Rect2(-5.9, -3.9, 3.6, 4.4), 2.60, [], Tukang.KAYU_TUA)
	t.kotak(p, Vector3(0.12, 0.2, 4.4), Vector3(-2.3, 2.62, -1.7), Tukang.KAYU_TUA, Vector3.BACK)
	t.kotak(p, Vector3(3.6, 0.2, 0.12), Vector3(-4.1, 2.62, 0.5), Tukang.KAYU_TUA, Vector3.RIGHT)
	t.tabrak_kotak(Vector3(3.6, 0.14, 4.4), Vector3(-4.1, 2.65, -1.7))
	t.kotak(p, Vector3(0.14, 2.6, 0.14), Vector3(-2.35, Y + 1.25, 0.45), Tukang.KAYU_TUA, Vector3.UP)
	t.tabrak_kotak(Vector3(0.14, 2.6, 0.14), Vector3(-2.35, Y + 1.25, 0.45))
	return r


## Pabrik: gerbang dirantai, tetapi mulut ban berjalan di sisi timurnya terbuka tiga meter di atas tanah.
static func pabrik(t: Tukang) -> Array[Dictionary]:
	const Y := 0.10
	const YA := 3.0                       # lantai kendali dan jalan besi
	t.lubang.append_array([
		bukaan("pabrik", "pintu_gudang", true, 6.0, 1.2, Y, 1.0, {"kunci": "rantai"}),
		bukaan("corong", "angin", false, 9.0, 3.2, YA, 1.0, {"lebar": 1.15, "bawah": 0.0, "atas": 2.1}),
		bukaan("kendali", "pintu_papan", true, -2.5, 8.2, YA, 1.0),
		bukaan("kaca_kendali", "angin", false, 4.0, -4.3, YA, -1.0, {"lebar": 2.2, "bawah": 0.95, "atas": 1.95}),
	])
	if Halaman.tahun == 2009:
		t.lubang.append(bukaan("lubang_ledak", "angin", true, -6.0, -4.2, 0.0, -1.0, {"lebar": 2.6, "bawah": 3.4, "atas": 5.6}))
	var r: Array[Dictionary] = [
		ruang("pabrik", "pabrik", Rect2(-9, -6, 18, 12), Y, 6.6, {"langit": false, "lampu": Vector2(-1.0, 3.0), "tanpa_lampu": true}),
		ruang("kendali", "kantor", Rect2(4, -6, 5, 3.5), YA, 2.5),
	]
	for x in r:
		t.ruangan(x)
	var k := Rect2(-9, -6, 18, 12)
	t.kulit("dasar", k.grow(0.05), -0.1, Y + 0.25, "semen", Color("#7d776d"))
	t.kulit("luar", k, Y + 0.25, 6.75, "seng", Tukang.SENG)
	# dinding luar kamar kendali yang menghadap ruang mesin
	t.kulit("kendali_luar", Rect2(4, -6, 5, 3.5), YA - 0.2, YA + 2.6, "papan", Color("#6d6a55"), "bs")
	for x: float in [-9.0, 9.0]:
		t.segitiga("tepi_%d" % int(x), x, -6.0, 6.0, 6.7, 9.4, signf(x), Tukang.SENG, true)
	t.pelana("atap", Rect2(-9.8, -7.0, 19.6, 14.0), 6.28, 9.5)
	# tiang dan kolong kamar kendali
	var p := t.potong("jalan_besi", "dalam")
	var besi := Color("#4b5357")
	for q: Vector2 in [Vector2(4.1, -2.6), Vector2(4.1, -5.8), Vector2(7.7, 4.3), Vector2(7.7, 0.8)]:
		t.kotak(p, Vector3(0.16, YA - 0.1, 0.16), Vector3(q.x, (YA - 0.1) * 0.5, q.y), besi, Vector3.UP)
		t.tabrak_kotak(Vector3(0.16, YA - 0.1, 0.16), Vector3(q.x, (YA - 0.1) * 0.5, q.y))
	for q: Rect2 in [Rect2(7.5, -2.4, 1.4, 6.9)]:
		t.lantai(p, q, YA, [], besi)
		t.langit(p, q, YA - 0.1, [], besi, true)
		t.tabrak_kotak(Vector3(q.size.x, 0.12, q.size.y), Vector3(q.get_center().x, YA - 0.06, q.get_center().y))
	t.langkan("jalan_besi", Vector3(7.5, YA, -2.35), Vector3(7.5, YA, 3.3), besi)
	t.langkan("jalan_besi", Vector3(7.5, YA, 4.5), Vector3(8.9, YA, 4.5), besi)
	t.tangga("jalan_besi", Vector3(3.2, Y, 3.9), Vector3(7.5, YA, 3.9), 1.05, besi)
	t.langkan("jalan_besi", Vector3(3.4, Y + 0.05, 3.36), Vector3(7.5, YA, 3.36), besi, 0.9, false)
	# ban berjalan di luar: miring dari tanah ke mulut corong
	var q2 := t.potong("ban", "luar")
	var a := Vector3(15.6, -0.48, 3.2)     # tanahnya turun ke arah kali
	var b := Vector3(9.1, YA, 3.2)
	t.tangga("ban", a, b, 0.95, Color("#4b5357"), "luar")
	for s: float in [-0.52, 0.52]:
		t.batang(q2, a + Vector3(0, 0.12, s), b + Vector3(0, 0.12, s), 0.16, Color("#3c6f86"))
	for f: float in [0.25, 0.55, 0.85]:
		var c := a.lerp(b, f)
		for s: float in [-0.45, 0.45]:
			t.kotak(q2, Vector3(0.1, c.y + 0.6, 0.1), Vector3(c.x, c.y * 0.5 - 0.3, c.z + s), Tukang.KARAT, Vector3.UP)
	return r


## Kantor timbang di pinggir jalan utama.
static func kantor(t: Tukang) -> Array[Dictionary]:
	const Y := 0.15
	t.lubang.append_array([
		bukaan("kantor", "pintu_papan", true, 1.7, -1.05, Y, 1.0, {"kunci": "palang"}),
		bukaan("kantor_1", "jendela", true, 1.7, 0.75, Y, 1.0),
		bukaan("kantor_2", "jendela", false, 2.0, 0.0, Y, 1.0, {"terbuka": true}),
	])
	var r: Array[Dictionary] = [ruang("kantor", "kantor", Rect2(-2, -1.7, 4, 3.4), Y, 2.55)]
	t.ruangan(r[0])
	var k := Rect2(-2, -1.7, 4, 3.4)
	t.kulit("dasar", k.grow(0.04), -0.1, Y, "semen", Color("#8b857a"))
	t.kulit("luar", k, Y, 2.8, "sirih", Color("#b8a77c"))
	for x: float in [-2.0, 2.0]:
		t.segitiga("tepi_%d" % int(x), x, -1.7, 1.7, 2.8, 3.8, signf(x), Color("#b8a77c"), false)
	t.pelana("atap", Rect2(-2.6, -2.5, 5.2, 5.0), 2.42, 3.88)
	return r


## Gudang genset: sempit, dan bunyinya kedengaran sampai ke rumah.
static func genset(t: Tukang) -> Array[Dictionary]:
	const Y := 0.12
	t.lubang.append_array([
		bukaan("genset", "pintu_papan", true, 1.6, 0.0, Y, 1.0),
		bukaan("genset_angin", "angin", false, 1.7, 0.0, Y, 1.0, {"lebar": 1.2, "bawah": 1.5, "atas": 2.0}),
	])
	var r: Array[Dictionary] = [ruang("genset", "gudang", Rect2(-1.7, -1.6, 3.4, 3.2), Y, 2.4)]
	t.ruangan(r[0])
	var k := Rect2(-1.7, -1.6, 3.4, 3.2)
	t.kulit("dasar", k.grow(0.04), -0.1, Y, "semen", Color("#8b857a"))
	t.kulit("luar", k, Y, 2.6, "seng", Tukang.SENG)
	t.seng("atap", Vector3(-2.2, 2.5, 2.3), Vector3(2.2, 2.5, 2.3), Vector3(2.2, 3.05, -2.2), Vector3(-2.2, 3.05, -2.2))
	return r


## Surau di lereng, menghadap ke jalan setapak di timurnya. Pintunya tidak pernah dipasang.
static func surau(t: Tukang) -> Array[Dictionary]:
	const Y := 0.55
	var cat := Color("#d6cba8")
	t.lubang.append_array([
		bukaan("surau", "lapang", false, 1.2, 0.35, Y, 1.0, {"lebar": 1.15, "atas": 2.05}),
		bukaan("surau_1", "jendela", true, 2.0, -0.6, Y, 1.0, {"terbuka": true}),
		bukaan("surau_2", "jendela", true, -2.0, -0.6, Y, -1.0, {"terbuka": true}),
	])
	var k := Rect2(-2.2, -2.0, 3.4, 4.0)
	var r: Array[Dictionary] = [ruang("surau", "surau", k, Y, 2.35)]
	t.ruangan(r[0])
	t.kulit("luar", k, Y, 2.95, "papan", cat)
	var p := t.potong("beranda", "luar")
	var kayu := Color("#80664c")
	var luar := Rect2(-2.3, -2.1, 4.9, 4.2)
	var depan := Rect2(1.28, -2.1, 1.32, 4.2)
	t.lantai(p, depan, Y, [], kayu)
	t.tabrak_kotak(Vector3(depan.size.x, 0.16, depan.size.y), Vector3(depan.get_center().x, Y - 0.08, depan.get_center().y))
	for d: Array in [[Vector3(luar.size.x, 0.16, 0.07), Vector3(luar.get_center().x, Y - 0.08, luar.end.y)], [Vector3(luar.size.x, 0.16, 0.07), Vector3(luar.get_center().x, Y - 0.08, luar.position.y)],
			[Vector3(0.07, 0.16, luar.size.y), Vector3(luar.end.x, Y - 0.08, 0.0)], [Vector3(0.07, 0.16, luar.size.y), Vector3(luar.position.x, Y - 0.08, 0.0)]]:
		t.kotak(p, d[0], d[1], Tukang.KAYU_TUA)
	t.kolong("kolong", luar, Y - 0.16, [])
	for x: float in [-2.1, 0.0, 2.45]:
		for z: float in [-1.95, 1.95]:
			t.kotak(p, Vector3(0.26, Y - 0.1, 0.26), Vector3(x, (Y - 0.1) * 0.5, z), Color("#7d776d"), Vector3.UP)
	for z: float in [-1.98, 1.98]:
		t.kotak(p, Vector3(0.12, 2.45, 0.12), Vector3(2.48, Y + 1.2, z), HIJAU, Vector3.UP)
		t.tabrak_kotak(Vector3(0.12, 2.45, 0.12), Vector3(2.48, Y + 1.2, z))
	t.kotak(p, Vector3(0.12, 0.12, 4.2), Vector3(2.48, 2.95, 0.0), HIJAU)
	t.langkan("langkan", Vector3(1.3, Y, 1.98), Vector3(2.48, Y, 1.98), HIJAU, 0.72)
	t.langkan("langkan", Vector3(1.3, Y, -1.98), Vector3(2.48, Y, -1.98), HIJAU, 0.72)
	t.langkan("langkan", Vector3(2.48, Y, -1.98), Vector3(2.48, Y, -0.35), HIJAU, 0.72)
	t.tangga("beranda", Vector3(3.55, 0.0, 0.75), Vector3(2.6, Y, 0.75), 1.5, kayu, "luar")
	# atap limas bertumpuk dua dengan kubah seng kecil
	_limas(t, "atap", Rect2(-3.1, -2.95, 6.6, 5.9), 2.62, Rect2(-0.75, -0.95, 1.9, 1.9), 4.15)
	t.kulit("leher", Rect2(-0.7, -0.9, 1.8, 1.8), 3.95, 4.6, "papan", cat)
	_limas(t, "atap_atas", Rect2(-1.2, -1.4, 2.8, 2.8), 4.45, Rect2(0.15, -0.05, 0.1, 0.1), 5.6)
	for d: Array in [[0.30, 5.66], [0.34, 5.80], [0.24, 5.97], [0.10, 6.12], [0.04, 6.38]]:
		t.kotak(p, Vector3(d[0], 0.16, d[0]), Vector3(0.2, d[1], 0.0), Tukang.SENG)
	return r


## Empat bidang seng dari tepi bawah k ke persegi kecil di atasnya.
static func _limas(t: Tukang, kunci: String, k: Rect2, y0: float, atas: Rect2, y1: float) -> void:
	var a := [Vector3(k.position.x, y0, k.end.y), Vector3(k.end.x, y0, k.end.y), Vector3(k.end.x, y0, k.position.y), Vector3(k.position.x, y0, k.position.y)]
	var b := [Vector3(atas.position.x, y1, atas.end.y), Vector3(atas.end.x, y1, atas.end.y), Vector3(atas.end.x, y1, atas.position.y), Vector3(atas.position.x, y1, atas.position.y)]
	for i in 4:
		var j := (i + 1) % 4
		t.seng(kunci, a[i], a[j], b[j], b[i], false)
