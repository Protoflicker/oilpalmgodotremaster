extends Node3D
class_name Kebun
## Menata kebun sawit di sekitar hal-hal yang bisa dimainkan: barisan sawit, jalan tanah, parit,
## piringan (lingkaran bersih di pangkal pohon), tumpukan pelepah, rumput, papan blok, dan pagar.
##
## Tata letaknya meniru kebun sungguhan. Baris sawit lurus dan rapat, jalur panen ("pasar pikul")
## berselang-seling dengan gawangan mati tempat pelepah ditumpuk, satu jalan kontrol membelah blok
## dan lurus menuju pondok, dan batas peta adalah parit serta pagar, bukan dinding tak terlihat.
##
## Cara pakai (lihat GameModeManager): siapkan() → ambil petak untuk pohon panen & semak → bangun().
## Semua digambar dengan MultiMesh per petak supaya ringan; tabrakan batang memakai satu
## StaticBody3D per petak.

const ASET := "res://3D Asset/"

const LANGKAH := 10.0                 # jarak sawit dalam satu baris (m)
const PETAK := 20.0                   # ukuran petak MultiMesh (m)
const JARAK_DEKAT := 36.0             # di dalam jarak ini dipakai model rinci

const JALAN_Z := 26.0                 # jalan utama, timur-barat
const JALAN_X := -2.0                 # jalan kontrol, utara-selatan, berujung di pondok
const BATAS_X := 236.4
const BATAS_UTARA := -118.0
const BATAS_SELATAN := 51.0

const PETA_ASAL := Vector2(-256.0, -128.0)
const PETA_UKURAN := Vector2(512.0, 200.0)
const PETA_SKALA := 4.0               # piksel per meter

# Isi peta tanah (dibaca Art/cukil_tanah.gdshader): merah = tanah terbuka, hijau = bekas roda,
# biru = air, alfa = goresan searah utara-selatan.
const TANAH := Color(1, 0, 0, 0)
const TANAH_US := Color(1, 0, 0, 1)
const RODA := Color(1, 1, 0, 0)
const RODA_US := Color(1, 1, 0, 1)
const AIR := Color(0, 0, 1, 0)

var tanah_y: float = 0.0
var jarak_kabut: float = 90.0         # setelah jarak ini semuanya sudah larut dalam kabut
var hujan: float = 0.0
var sungai := Vector2.ZERO            # rentang z sungai (x: utara, y: selatan); nol = tidak ada
var batas_x := BATAS_X                # pagar dan parit di tepi peta
var batas_utara := BATAS_UTARA
var batas_selatan := BATAS_SELATAN

var _acak := RandomNumberGenerator.new()
var _petak_pohon: Array[Dictionary] = []   # {pos, baris, luar}
var _pohon_panen: Array[Vector3] = []
var _sela: Array[Vector3] = []             # titik di gawangan yang kosong
var _kosong: Array[Vector3] = []           # xyz: x, z, jari-jari yang harus dibiarkan terbuka
var _pondok := Vector3.ZERO
var _halaman: Array[Rect2] = []            # tanah terbuka di sekitar bangunan
var _setapak: Array = []                   # jalan setapak: [titik-titik Vector2, lebarnya]
var _lubang := Rect2()                     # lubang di permukaan tanah untuk ruang bawah tanah
var _petak_tanah := Vector2(150.0, 160.0)
var _peta: Image


## Hitung letak semua petak. opsi: tanah_y, jarak_kabut, hujan, sungai, pohon (Array[Vector3]),
## pondok, kosong (Array[Vector3] berisi x, z, jari-jari), benih. Untuk peta rumah mandor juga:
## batas (Rect2 x, z), halaman (Array[Rect2]), setapak, lubang (Rect2), petak_tanah (Vector2).
func siapkan(opsi: Dictionary) -> void:
	tanah_y = opsi.get("tanah_y", 0.0)
	jarak_kabut = opsi.get("jarak_kabut", 90.0)
	hujan = opsi.get("hujan", 0.0)
	sungai = opsi.get("sungai", Vector2.ZERO)
	_pondok = opsi.get("pondok", Vector3(-3.0, 0.0, -48.0))
	_acak.seed = int(opsi.get("benih", 1998))
	_kosong.assign(opsi.get("kosong", []))
	_kosong.append(Vector3(_pondok.x, _pondok.z, 14.0))
	_pohon_panen.assign(opsi.get("pohon", []))
	_halaman.assign(opsi.get("halaman", []))
	_setapak = opsi.get("setapak", [])
	_lubang = opsi.get("lubang", Rect2())
	_petak_tanah = opsi.get("petak_tanah", _petak_tanah)
	if opsi.has("batas"):
		var b: Rect2 = opsi["batas"]
		batas_x = b.end.x
		batas_utara = b.position.y
		batas_selatan = b.end.y
	_hitung_petak()


func _z_baris(i: int) -> float:
	if i < 0:
		return -92.0 + LANGKAH * i
	if i <= 11:
		return [-92.0, -82.0, -72.0, -62.0, -52.667, -43.333, -34.0, -24.0, -14.0, -4.0, 6.0, 16.0][i]
	return 36.0 + LANGKAH * (i - 13)       # nomor 12 adalah jalan utama


func _hitung_petak() -> void:
	_petak_pohon.clear()
	_sela.clear()
	var panen := {}
	for p in _pohon_panen:
		panen[Vector2i(roundi(p.x / 4.0), roundi(p.z / 4.0))] = true
	for i in range(-9, 22):
		if i == 12:
			continue
		var z := _z_baris(i)
		var geser := float(posmod(i, 3)) * LANGKAH / 3.0
		var kosong_sungai := sungai != Vector2.ZERO and z > sungai.x - 2.5 and z < sungai.y + 2.5
		for k in range(-32, 33):
			# dua blok, kiri dan kanan jalan kontrol, masing-masing punya garis tanamnya sendiri
			for blok in 2:
				var x: float = (28.0 if blok == 1 else -38.0) + LANGKAH * k + geser
				if blok == 1 and x < 7.5:
					continue
				if blok == 0 and x > -11.5:
					continue
				if absf(x) > batas_x + 68.6:
					continue
				var luar := absf(x) > batas_x or z < batas_utara or z > batas_selatan
				if luar and z < batas_utara - 70.0:
					continue
				if not luar and _di_halaman(Vector2(x, z), 1.6):
					continue
				# sela antarbaris di selatan pohon ini
				if not luar and i >= 0 and i < 11 and (posmod(i, 3) == 2 or i == 10) and _bebas(x + 5.0, z + 5.0, 3.0) \
						and (sungai == Vector2.ZERO or z + 5.0 < sungai.x - 4.0 or z + 5.0 > sungai.y + 4.0):
					_sela.append(Vector3(x + 5.0, tanah_y, z + 5.0))
				if kosong_sungai or panen.has(Vector2i(roundi(x / 4.0), roundi(z / 4.0))):
					continue
				if absf(absf(x) - batas_x) < 1.6 or not _bebas(x, z, 0.0):
					continue
				_petak_pohon.append({"pos": Vector3(x, tanah_y, z), "baris": i, "luar": luar})


func _bebas(x: float, z: float, tambahan: float) -> bool:
	for k in _kosong:
		if Vector2(x - k.x, z - k.y).length() < k.z + tambahan:
			return false
	return true


func _di_halaman(p: Vector2, tambahan: float) -> bool:
	for h in _halaman:
		if h.grow(tambahan).has_point(p):
			return true
	for j: Array in _setapak:
		var titik: PackedVector2Array = j[0]
		for i in titik.size() - 1:
			if Geometry2D.get_closest_point_to_segment(p, titik[i], titik[i + 1]).distance_to(p) < float(j[1]) * 0.5 + 0.9:
				return true
	return false


## Ambil n petak pohon secara acak untuk dijadikan pohon panen. Hanya di utara jalan utama: di selatan
## tidak ada yang berjaga, jadi buah di sana terlalu gampang.
func ambil_petak(n: int, batas: Vector2, jauhi: Array[Vector3]) -> Array[Vector3]:
	var calon: Array[int] = []
	for i in range(_petak_pohon.size()):
		var d := _petak_pohon[i]
		var p: Vector3 = d["pos"]
		if d["luar"] or absf(p.x) > batas.x or absf(p.z) > batas.y or p.z > JALAN_Z:
			continue
		var ok := true
		for j in jauhi:
			if Vector2(p.x - j.x, p.z - j.z).length() < 12.0:
				ok = false
				break
		if ok:
			calon.append(i)
	calon.shuffle()
	calon.resize(mini(n, calon.size()))
	calon.sort()
	var hasil: Array[Vector3] = []
	for i in range(calon.size() - 1, -1, -1):
		var p: Vector3 = _petak_pohon[calon[i]]["pos"]
		hasil.append(p)
		_pohon_panen.append(p)
		_petak_pohon.remove_at(calon[i])
	return hasil


## Petak pohon baris yang terdekat dari sebuah titik (x, z), dijadikan pohon panen.
func ambil_petak_di(titik: Vector2) -> Vector3:
	var pilih := 0
	var jarak := INF
	for i in _petak_pohon.size():
		var p: Vector3 = _petak_pohon[i]["pos"]
		var d := Vector2(p.x, p.z).distance_to(titik)
		if d < jarak:
			jarak = d
			pilih = i
	var hasil: Vector3 = _petak_pohon[pilih]["pos"]
	_petak_pohon.remove_at(pilih)
	_pohon_panen.append(hasil)
	return hasil


## Ambil n titik kosong di antara baris untuk semak persembunyian. Jaraknya diratakan, supaya di mana
## pun pemain berada selalu ada semak yang bisa dicapai.
func ambil_sela(n: int, batas: Vector2) -> Array[Vector3]:
	var calon := _sela.filter(func(p: Vector3) -> bool: return absf(p.x) <= batas.x and absf(p.z) <= batas.y)
	calon.shuffle()
	var hasil: Array[Vector3] = []
	var renggang := 21.0
	while hasil.size() < n and renggang > 6.0:
		for p: Vector3 in calon:
			if hasil.size() >= n:
				break
			if hasil.all(func(q: Vector3) -> bool: return p.distance_to(q) > renggang):
				hasil.append(p)
		renggang -= 5.0
	for i in hasil.size():
		_sela.erase(hasil[i])
		hasil[i] += Vector3(randf_range(-1.2, 1.2), 0.0, randf_range(-0.8, 0.8))
		_kosong.append(Vector3(hasil[i].x, hasil[i].z, 2.5))
	return hasil


## Gambar semuanya. Dipanggil sekali, setelah pohon panen dan semak mengambil tempatnya.
func bangun() -> void:
	var mulai := Time.get_ticks_msec()
	_lukis_peta()
	_tanah()
	_barisan()
	_tumpukan_dan_tumbang()
	_rumput()
	_batas_dan_papan()
	print("Kebun: ", _petak_pohon.size(), " sawit baris, ", get_child_count(), " node, ", Time.get_ticks_msec() - mulai, " ms")


# ===================== PETA TANAH =====================
func _kotak(x0: float, z0: float, x1: float, z1: float, warna: Color) -> void:
	var a := (Vector2(x0, z0) - PETA_ASAL) * PETA_SKALA
	var b := (Vector2(x1, z1) - PETA_ASAL) * PETA_SKALA
	_peta.fill_rect(Rect2i(Vector2i(a.round()), Vector2i((b - a).round())), warna)


func _cap_bulat(jari: float) -> Image:
	var s := int(ceil(jari * PETA_SKALA)) * 2 + 1
	var im := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var c := Vector2(s, s) * 0.5
	for y in s:
		for x in s:
			if (Vector2(x + 0.5, y + 0.5) - c).length() <= jari * PETA_SKALA:
				im.set_pixel(x, y, Color.WHITE)
	return im


func _lingkaran(cap: Image, warna: Image, x: float, z: float) -> void:
	var p := Vector2i(((Vector2(x, z) - PETA_ASAL) * PETA_SKALA).round()) - cap.get_size() / 2
	_peta.blit_rect_mask(warna, cap, Rect2i(Vector2i.ZERO, cap.get_size()), p)


func _lukis_peta() -> void:
	var u := Vector2i(PETA_UKURAN * PETA_SKALA)
	_peta = Image.create(u.x, u.y, false, Image.FORMAT_RGBA8)
	_peta.fill(Color(0, 0, 0, 0))
	var kiri := PETA_ASAL.x
	var kanan := PETA_ASAL.x + PETA_UKURAN.x

	# pasar pikul: jalur panen di selatan setiap baris panen
	for i in [0, 3, 6, 9]:
		var z := (_z_baris(i) + _z_baris(i + 1)) * 0.5
		_kotak(-batas_x + 4.0, z - 0.65, JALAN_X - 3.0, z + 0.65, TANAH)
		_kotak(JALAN_X + 3.0, z - 0.65, batas_x - 4.0, z + 0.65, TANAH)

	# piringan: setiap pohon berdiri di lingkaran yang bersih dari rumput
	var kecil := _cap_bulat(1.55)
	var besar := _cap_bulat(2.1)
	var w_kecil := Image.create(kecil.get_width(), kecil.get_height(), false, Image.FORMAT_RGBA8)
	w_kecil.fill(TANAH)
	var w_besar := Image.create(besar.get_width(), besar.get_height(), false, Image.FORMAT_RGBA8)
	w_besar.fill(TANAH)
	for d in _petak_pohon:
		_lingkaran(kecil, w_kecil, d["pos"].x, d["pos"].z)
	for p in _pohon_panen:
		_lingkaran(besar, w_besar, p.x, p.z)

	# parit: kiri-kanan jalan utama, sepanjang jalan kontrol, dan parit batas
	var s := JALAN_Z
	for sisi in [-1.0, 1.0]:
		_kotak(kiri, s + sisi * 6.6 - 0.45, kanan, s + sisi * 6.6 + 0.45, AIR)
	_kotak(JALAN_X + 5.0, _pondok.z + 13.0, JALAN_X + 5.8, s - 6.2, AIR)
	_kotak(-batas_x + 1.6, batas_utara + 1.6, batas_x - 1.6, batas_utara + 3.4, AIR)
	_kotak(-batas_x + 1.6, batas_utara + 1.6, -batas_x + 3.4, batas_selatan - 1.6, AIR)
	_kotak(batas_x - 3.4, batas_utara + 1.6, batas_x - 1.6, batas_selatan - 1.6, AIR)
	_kotak(-batas_x + 1.6, batas_selatan - 3.4, batas_x - 1.6, batas_selatan - 1.6, AIR)

	# tepi sungai: tanah yang tergerus, lebarnya berubah-ubah
	if sungai != Vector2.ZERO:
		var x := kiri
		while x < kanan:
			var p := _acak.randf_range(1.5, 5.0)
			for sisi in [[sungai.x, -1.0], [sungai.y, 1.0]]:
				var lebar := _acak.randf_range(0.5, 1.7)
				var z0: float = sisi[0]
				var z1: float = z0 + float(sisi[1]) * lebar
				_kotak(x, minf(z0, z1) - 0.5, x + p, maxf(z0, z1) + 0.5, TANAH)
			x += p

	# jalan utama dan bekas roda; gorong-gorong menutup parit di persimpangan & tempat mobil parkir
	_kotak(kiri, s - 3.6, kanan, s + 3.6, TANAH)
	_kotak(JALAN_X - 5.5, s - 8.0, JALAN_X + 7.5, s + 8.0, TANAH)
	_kotak(33.0, s - 8.0, 52.0, s - 3.0, TANAH)
	for o in [-1.75, -0.75, 0.55, 1.6]:
		_kotak(kiri, s + o - 0.22, kanan, s + o + 0.22, RODA)

	# jalan kontrol: lurus dari jalan utama ke pintu pondok, lalu lanjut ke batas utara
	_kotak(JALAN_X - 2.6, _pondok.z + 6.0, JALAN_X + 2.6, s - 3.0, TANAH_US)
	_kotak(JALAN_X - 2.0, batas_utara, JALAN_X + 2.0, _pondok.z - 8.0, TANAH_US)
	_kotak(JALAN_X - 2.6, s + 3.0, JALAN_X + 2.6, batas_selatan + 8.0, TANAH_US)
	for o in [-0.95, 0.75]:
		_kotak(JALAN_X + o - 0.22, _pondok.z + 6.0, JALAN_X + o + 0.22, s - 3.4, RODA_US)
		_kotak(JALAN_X + o - 0.22, s + 3.4, JALAN_X + o + 0.22, batas_selatan + 8.0, RODA_US)
	if _halaman.is_empty():
		var halaman := _cap_bulat(9.5)
		var w_halaman := Image.create(halaman.get_width(), halaman.get_height(), false, Image.FORMAT_RGBA8)
		w_halaman.fill(TANAH)
		_lingkaran(halaman, w_halaman, _pondok.x, _pondok.z + 1.0)
	else:
		_lukis_halaman()

	# genangan hujan di bekas roda; torehannya melintang jalan supaya terlihat mendatar saat dilewati
	if hujan > 0.0:
		var x := -230.0
		while x < 230.0:
			var o: float = [-1.75, -0.75, 0.55, 1.6][_acak.randi() % 4]
			var p := _acak.randf_range(1.2, 4.5)
			if absf(x - 39.0) > 5.0:
				_genangan(Vector2(x, s + o), Vector2(p, 0.0), Color(0, 0, 1, 1))
			x += p + _acak.randf_range(2.0, 14.0)
		var z := _pondok.z + 14.0
		while z < s - 6.0:
			var o2: float = [-0.95, 0.75][_acak.randi() % 2]
			var p2 := _acak.randf_range(1.0, 3.0)
			_genangan(Vector2(JALAN_X + o2, z), Vector2(0.0, p2), AIR)
			z += p2 + _acak.randf_range(3.0, 10.0)


## Halaman dan jalan setapak: tanah yang gundul karena diinjak, tepinya tidak rata.
func _lukis_halaman() -> void:
	for h in _halaman:
		var z := h.position.y
		while z < h.end.y:
			var p := minf(_acak.randf_range(0.8, 2.6), h.end.y - z)
			_kotak(h.position.x - _acak.randf_range(-0.6, 0.9), z, h.end.x + _acak.randf_range(-0.6, 0.9), z + p, TANAH)
			z += p
	for j: Array in _setapak:
		var cap := _cap_bulat(float(j[1]) * 0.5)
		var warna := Image.create(cap.get_width(), cap.get_height(), false, Image.FORMAT_RGBA8)
		warna.fill(TANAH_US)
		var titik: PackedVector2Array = j[0]
		for i in titik.size() - 1:
			var n := maxi(int(titik[i].distance_to(titik[i + 1]) / 0.3), 1)
			for k in n + 1:
				var p := titik[i].lerp(titik[i + 1], float(k) / n)
				_lingkaran(cap, warna, p.x + _acak.randf_range(-0.12, 0.12), p.y + _acak.randf_range(-0.12, 0.12))


## Genangan lonjong dengan tepi tidak rata, memanjang ke arah `panjang`.
func _genangan(dari: Vector2, panjang: Vector2, warna: Color) -> void:
	var n := int(ceil(panjang.length() * PETA_SKALA))
	for i in n:
		var t := (i + 0.5) / n
		var w := (0.16 + 0.34 * sqrt(sin(PI * t))) * _acak.randf_range(0.7, 1.15)
		var c := dari + panjang * t
		var tegak := Vector2(w, 0.13) if panjang.x == 0.0 else Vector2(0.13, w)
		_kotak(c.x - tegak.x, c.y - tegak.y, c.x + tegak.x, c.y + tegak.y, warna)


func _tanah() -> void:
	var gambar := _peta.duplicate() as Image
	gambar.generate_mipmaps()
	var m := (load("res://Art/bahan/cukil_tanah.tres") as ShaderMaterial).duplicate() as ShaderMaterial
	m.set_shader_parameter("denah", ImageTexture.create_from_image(gambar))
	m.set_shader_parameter("denah_area", Vector4(PETA_ASAL.x, PETA_ASAL.y, 1.0 / PETA_UKURAN.x, 1.0 / PETA_UKURAN.y))
	m.set_shader_parameter("rain", hujan)
	# Dipecah menjadi beberapa bidang karena satu mesh hanya boleh terkena delapan lampu.
	var bidang := PlaneMesh.new()
	bidang.size = Vector2(150.0, 160.0)
	var rapat := Rect2()
	if _petak_tanah != bidang.size:
		# peta rumah mandor: di dalam pagar petaknya kecil, karena di sana banyak lampu
		rapat = Rect2(-150.0, -190.0, 300.0, 320.0)
		var kecil := PlaneMesh.new()
		kecil.size = _petak_tanah
		var x := rapat.position.x
		while x < rapat.end.x - 0.1:
			var z := rapat.position.y
			while z < rapat.end.y - 0.1:
				var r := Rect2(x, z, _petak_tanah.x, _petak_tanah.y)
				if r.intersects(_lubang):
					for q in Tukang.kurangi(r, [_lubang]):
						var sisa := PlaneMesh.new()
						sisa.size = q.size
						_bidang_tanah(sisa, m, q.get_center())
				else:
					_bidang_tanah(kecil, m, r.get_center())
				z += _petak_tanah.y
			x += _petak_tanah.x
	for i in 6:
		for j in 4:
			var c := Vector2(-375.0 + 150.0 * i, -270.0 + 160.0 * j)
			if not rapat.has_point(c):
				_bidang_tanah(bidang, m, c)
	if sungai != Vector2.ZERO:
		_tebing(m)


func _bidang_tanah(mesh: Mesh, bahan: Material, pusat: Vector2) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "Tanah"
	mi.mesh = mesh
	mi.material_override = bahan
	mi.position = Vector3(pusat.x, tanah_y, pusat.y)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi, true)


## Tebing sungai: gundukan rendah yang memakai bahan tanah yang sama, jadi menyatu dengan sekitarnya.
func _tebing(bahan: Material) -> void:
	var mesh := ambil_mesh("Tebing.gltf")
	var x := -305.0
	while x < 306.0:
		if absf(x) > 9.7:                  # jembatan dan jalannya tetap terbuka
			for sisi in 2:
				var mi := MeshInstance3D.new()
				mi.name = "Tebing"
				mi.mesh = mesh
				mi.material_override = bahan
				mi.position = Vector3(x, tanah_y, sungai.x if sisi == 0 else sungai.y)
				mi.rotation.y = 0.0 if sisi == 0 else PI
				mi.visibility_range_end = jarak_kabut * 1.1 + 10.0
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(mi, true)
		x += 10.0


# ===================== PENEMPATAN =====================
static func ambil_mesh(nama: String) -> Mesh:
	var ps := load(ASET + nama) as PackedScene
	var n := ps.instantiate()
	var mi := n.find_children("*", "MeshInstance3D", true, false)
	var hasil: Mesh = (mi[0] as MeshInstance3D).mesh if mi.size() > 0 else null
	n.free()
	return hasil


func _petak_dari(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / PETAK), floori(p.z / PETAK))


func _pusat(k: Vector2i) -> Vector3:
	return Vector3((k.x + 0.5) * PETAK, tanah_y, (k.y + 0.5) * PETAK)


## Kelompokkan daftar Transform3D (koordinat dunia) per petak, satu MultiMesh untuk tiap petak.
func _sebar(nama: String, mesh: Mesh, daftar: Array[Transform3D], dari: float, sampai: float, bayangan: bool) -> void:
	var petak := {}
	for t in daftar:
		var k := _petak_dari(t.origin)
		if not petak.has(k):
			petak[k] = []
		petak[k].append(t)
	for k in petak:
		var c := _pusat(k)
		var isi := PackedFloat32Array()
		for t: Transform3D in petak[k]:
			var b := t.basis
			isi.append_array(PackedFloat32Array([
				b.x.x, b.y.x, b.z.x, t.origin.x - c.x,
				b.x.y, b.y.y, b.z.y, t.origin.y - c.y,
				b.x.z, b.y.z, b.z.z, t.origin.z - c.z]))
		_petak_mesh(nama, mesh, isi, c, dari, sampai, bayangan)


func _petak_mesh(nama: String, mesh: Mesh, isi: PackedFloat32Array, pusat: Vector3, dari: float, sampai: float, bayangan: bool) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = isi.size() / 12
	mm.buffer = isi
	var mi := MultiMeshInstance3D.new()
	mi.name = nama
	mi.multimesh = mm
	mi.position = pusat
	mi.visibility_range_begin = dari
	mi.visibility_range_end = sampai
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bayangan else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi, true)


func _barisan() -> void:
	var semua: Array[Transform3D] = []
	var badan := {}
	var batang := CylinderShape3D.new()
	batang.radius = 0.55
	batang.height = 4.0
	for d in _petak_pohon:
		var p: Vector3 = d["pos"] + Vector3(_acak.randf_range(-0.22, 0.22), 0.0, _acak.randf_range(-0.22, 0.22))
		var b := Basis(Vector3.UP, _acak.randf() * TAU) * Basis(Vector3.RIGHT, _acak.randf_range(-0.035, 0.035))
		semua.append(Transform3D(b.scaled(Vector3.ONE * _acak.randf_range(0.93, 1.09)), p))
		if d["luar"]:
			continue
		var k := _petak_dari(p)
		if not badan.has(k):
			var sb := StaticBody3D.new()
			sb.name = "Batang"
			sb.add_to_group("batang")          # pemain menyisir batang, tidak berhenti di depannya
			sb.collision_layer = 1
			sb.collision_mask = 0
			sb.position = _pusat(k)
			badan[k] = sb
		var sb2: StaticBody3D = badan[k]
		var pemilik := sb2.create_shape_owner(sb2)
		sb2.shape_owner_set_transform(pemilik, Transform3D(Basis(), p - sb2.position + Vector3(0, 2.0, 0)))
		sb2.shape_owner_add_shape(pemilik, batang)
	for k in badan:
		add_child(badan[k], true)
	_sebar("SawitDekat", ambil_mesh("Sawit_Baris.gltf"), semua, 0.0, JARAK_DEKAT, true)
	_sebar("SawitJauh", ambil_mesh("Sawit_Baris_Jauh.gltf"), semua, JARAK_DEKAT, jarak_kabut * 1.1 + 14.0, true)


func _tumpukan_dan_tumbang() -> void:
	var tumpuk: Array[Transform3D] = []
	for i in [1, 4, 7, 10]:
		var z := (_z_baris(i) + _z_baris(i + 1)) * 0.5
		var x := -228.0
		while x < 228.0:
			var px := x + _acak.randf_range(-0.8, 0.8)
			if (px < -11.0 or px > 7.0) and _bebas(px, z, 1.5) and _acak.randf() < 0.86 and not _di_halaman(Vector2(px, z), 3.2):
				tumpuk.append(Transform3D(Basis(Vector3.UP, _acak.randf_range(-0.14, 0.14) + (PI if _acak.randf() < 0.5 else 0.0)), Vector3(px, tanah_y, z + _acak.randf_range(-0.5, 0.5))))
			x += LANGKAH if _acak.randf() < 0.7 else 5.6
	_sebar("Tumpukan", ambil_mesh("Tumpukan_Pelepah.gltf"), tumpuk, 0.0, minf(jarak_kabut * 0.7, 75.0), true)

	# beberapa sawit tumbang yang dibiarkan, menghalangi jalur
	var tumbang: Array[Transform3D] = []
	var calon := _sela.duplicate()
	var bentuk := BoxShape3D.new()
	bentuk.size = Vector3(6.3, 0.75, 0.8)
	for n in 7:
		if calon.is_empty():
			break
		var p: Vector3 = calon.pop_at(_acak.randi() % calon.size())
		_sela.erase(p)
		var t := Transform3D(Basis(Vector3.UP, _acak.randf_range(-0.5, 0.5)), p)
		tumbang.append(t)
		var sb := StaticBody3D.new()
		sb.name = "Tumbang"
		sb.collision_layer = 1
		sb.collision_mask = 0
		sb.transform = t
		var cs := CollisionShape3D.new()
		cs.shape = bentuk
		cs.position = Vector3(0, 0.37, 0)
		sb.add_child(cs)
		add_child(sb, true)
	_sebar("SawitTumbang", ambil_mesh("Sawit_Tumbang.gltf"), tumbang, 0.0, 70.0, true)


func _rumput() -> void:
	var mesh := {"Rumput": ambil_mesh("Rumput.gltf"), "Pakis": ambil_mesh("Pakis.gltf"), "Ilalang": ambil_mesh("Ilalang.gltf")}
	var jauh: float = clampf(jarak_kabut * 0.36, 27.0, 44.0)
	var per_petak := int(PETAK * PETAK * 0.62)
	for kx in range(floori(-batas_x / PETAK) - 1, ceili(batas_x / PETAK) + 1):
		for kz in range(floori((batas_utara - 14.0) / PETAK), ceili((batas_selatan + 12.0) / PETAK)):
			var c := _pusat(Vector2i(kx, kz))
			var rumput := PackedFloat32Array()
			var pakis := PackedFloat32Array()
			var ilalang := PackedFloat32Array()
			for n in per_petak:
				var lx := _acak.randf_range(-PETAK * 0.5, PETAK * 0.5)
				var lz := _acak.randf_range(-PETAK * 0.5, PETAK * 0.5)
				var wx := c.x + lx
				var wz := c.z + lz
				if sungai != Vector2.ZERO and wz > sungai.x - 0.2 and wz < sungai.y + 0.2:
					continue
				var px := Vector2i((Vector2(wx, wz) - PETA_ASAL) * PETA_SKALA)
				var basah := false
				if px.x >= 1 and px.y >= 1 and px.x < _peta.get_width() - 5 and px.y < _peta.get_height() - 5:
					var w := _peta.get_pixelv(px)
					if w.r > 0.4 or w.b > 0.4:
						continue
					# tepi parit ditumbuhi ilalang
					basah = _peta.get_pixel(px.x, px.y + 4).b > 0.4 or _peta.get_pixel(px.x, maxi(px.y - 4, 0)).b > 0.4 \
						or _peta.get_pixel(px.x + 4, px.y).b > 0.4 or _peta.get_pixel(maxi(px.x - 4, 0), px.y).b > 0.4
				if sungai != Vector2.ZERO and (absf(wz - sungai.x) < 2.2 or absf(wz - sungai.y) < 2.2):
					basah = true
				if _pondok.distance_to(Vector3(wx, _pondok.y, wz)) < 5.5:
					continue
				var r := _acak.randf()
				var a := _acak.randf() * TAU
				var s := _acak.randf_range(0.8, 1.35)
				var cs := cos(a) * s
				var sn := sin(a) * s
				var satu := PackedFloat32Array([cs, 0.0, sn, lx, 0.0, s, 0.0, 0.0, -sn, 0.0, cs, lz])
				if (basah and r < 0.75) or (not basah and r > 0.785 and r <= 0.80):
					ilalang.append_array(satu)
				elif basah or r > 0.80:
					pakis.append_array(satu)
				else:
					rumput.append_array(satu)
			if rumput.size() > 0:
				_petak_mesh("Rumput", mesh["Rumput"], rumput, c, 0.0, jauh, false)
			if pakis.size() > 0:
				_petak_mesh("Pakis", mesh["Pakis"], pakis, c, 0.0, jauh, false)
			if ilalang.size() > 0:
				_petak_mesh("Ilalang", mesh["Ilalang"], ilalang, c, 0.0, jauh * 1.3, false)


func _batas_dan_papan() -> void:
	var pagar: Array[Transform3D] = []
	var putar := Basis(Vector3.UP, PI * 0.5)
	var x := -batas_x + 2.5
	while x < batas_x:
		if absf(x - JALAN_X) > 6.0:
			pagar.append(Transform3D(Basis(), Vector3(x, tanah_y, batas_utara)))
			pagar.append(Transform3D(Basis(), Vector3(x, tanah_y, batas_selatan)))
		x += 5.0
	var z := batas_utara + 2.5
	while z < batas_selatan:
		# pagar samping berhenti di tepi sungai
		if absf(z - JALAN_Z) > 6.0 and (sungai == Vector2.ZERO or z < sungai.x - 2.0 or z > sungai.y + 2.0):
			pagar.append(Transform3D(putar, Vector3(-batas_x, tanah_y, z)))
			pagar.append(Transform3D(putar, Vector3(batas_x, tanah_y, z)))
		z += 5.0
	_sebar("Pagar", ambil_mesh("Pagar.gltf"), pagar, 0.0, minf(jarak_kabut, 90.0), false)

	var jauh := jarak_kabut * 1.1
	var portal: Array[Transform3D] = [
		Transform3D(putar, Vector3(-batas_x, tanah_y, JALAN_Z)), Transform3D(putar, Vector3(batas_x, tanah_y, JALAN_Z)),
		Transform3D(Basis(), Vector3(JALAN_X, tanah_y, batas_utara)),
		Transform3D(Basis(), Vector3(JALAN_X, tanah_y, batas_selatan - 0.5))]
	_sebar("Portal", ambil_mesh("Portal.gltf"), portal, 0.0, jauh, true)

	# papan blok di empat sudut persimpangan, menghadap ke jalan
	for d in [["A1", -7.6, -8.6, 0.0], ["A2", 6.6, -8.6, 0.0], ["B1", -7.6, 8.6, PI], ["B2", 6.6, 8.6, PI]]:
		_taruh("Papan_Blok_%s.gltf" % d[0], Vector3(JALAN_X + d[1], tanah_y, JALAN_Z + d[2]), d[3], jauh)
	_taruh("Papan_Larangan.gltf", Vector3(30.5, tanah_y, JALAN_Z - 8.9), 0.22, jauh)
	for d in [[-7.9, -14.0, 1.2], [118.0, 15.0, -0.4], [-126.0, 15.0, 0.5], [12.0, -88.0, -0.8]]:
		_taruh("Rumah_Burung_Hantu.gltf", Vector3(d[0], tanah_y, d[1]), d[2], jauh)


func _taruh(nama: String, pos: Vector3, putar_y: float, jauh: float) -> void:
	var n := (load(ASET + nama) as PackedScene).instantiate() as Node3D
	add_child(n, true)
	n.position = pos
	n.rotation.y = putar_y
	for mi in n.find_children("*", "GeometryInstance3D", true, false):
		(mi as GeometryInstance3D).visibility_range_end = jauh
