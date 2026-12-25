class_name Medan
extends RefCounted
## Bentuk tanahnya: rumah mandor di atas bukit, barak di lerengnya, pabrik di cekungan seberang kali,
## dan punggung bukit di utara. Tinggi dihitung sekali di kisi satu meter. Mesh tanah, tabrakan, sawit,
## pagar, bangunan, dan jalan Mandor semuanya bertanya ke tinggi(), jadi tidak ada yang melayang.

const ASAL := Vector2(-80.0, -110.0)   # sudut barat laut kisi rapat
const KOLOM := 161                     # titik ke timur, tiap meter
const BARIS := 181                     # titik ke selatan
const PETAK := 20.0                    # satu petak mesh; juga ukuran sel di luar kisi rapat
const LUAR := Rect2(-300.0, -330.0, 600.0, 620.0)
const AIR_KALI := -2.75                # muka air kali dan kolam limbah

## Yang datar: pusat x, pusat z, setengah lebar, setengah dalam, tinggi, jarak melebur.
const DATAR := {
	"rumah": [-1.6, -40.6, 12.6, 10.6, 7.0, 6.5], "genset": [17.0, -46.6, 3.0, 3.2, 7.0, 4.0], "barak": [-40.4, -20.0, 13.6, 6.0, 2.4, 5.5],
	"gudang": [42.0, -33.6, 8.6, 6.6, 3.6, 5.5], "pabrik": [-40.0, -71.8, 15.8, 8.8, -1.5, 5.0], "kantor": [31.0, 15.4, 4.2, 4.0, 0.1, 4.0],
	"menara": [10.0, -74.0, 4.4, 4.4, 12.6, 6.0], "gardu": [5.5, 12.6, 3.4, 3.4, 0.1, 4.0], "makam": [0.5, -60.0, 9.6, 4.4, 9.8, 5.0],
	"lapangan": [-39.0, 4.5, 17.5, 11.0, 0.6, 5.0], "surau": [-18.0, -13.0, 4.6, 4.6, 3.1, 4.5], "beringin": [19.0, -13.0, 3.6, 3.6, 3.5, 6.0],
	"rel": [-40.8, -34.6, 1.8, 3.2, 2.5, 3.0], "garapan": [51.0, 6.0, 10.0, 9.0, 0.6, 6.0], "panggung_lama": [51.5, -13.0, 5.0, 5.5, 2.4, 5.0],
	"halte": [12.5, 20.0, 4.0, 1.8, 0.05, 2.5],
}
## Jalan naik ke rumah: x, tinggi, z.
const JALAN_NAIK := [
	Vector3(-2.0, 0.0, 24.0), Vector3(-2.0, 0.1, 13.0), Vector3(-4.0, 0.9, 3.0), Vector3(-7.4, 2.4, -7.0), Vector3(-7.8, 4.1, -16.0),
	Vector3(-4.8, 5.6, -23.0), Vector3(-2.4, 6.5, -28.0), Vector3(-2.0, 7.0, -32.5),
]
const LEBAR_JALAN := 2.7               # setengahnya
const JALAN_BESAR := 26.0              # z jalan utama, timur-barat
## Jalan setapak yang dipahat ke lerengnya, supaya selalu bisa didaki: lebar, lalu titik-titik
## (x, tinggi, z). Yang tidak menanjak ada di Halaman.setapak().
const SETAPAK := [
	[1.4, Vector3(-9.0, 7.0, -50.2), Vector3(-14.4, 6.0, -53.6), Vector3(-17.4, 3.9, -58.6), Vector3(-17.4, 1.7, -63.4), Vector3(-17.6, 0.7, -65.6)],          # rumah ke titian
	[1.5, Vector3(-7.6, 7.0, -33.6), Vector3(-14.0, 6.8, -34.6), Vector3(-20.5, 5.2, -33.4), Vector3(-25.6, 3.4, -29.8), Vector3(-29.6, 2.4, -26.6)],           # rumah ke barak
	[1.4, Vector3(-7.7, 3.4, -12.2), Vector3(-13.0, 3.1, -13.0)],
	[1.4, Vector3(-22.8, 3.1, -14.4), Vector3(-28.0, 2.4, -16.6)],
	[1.6, Vector3(-41.5, 2.4, -13.4), Vector3(-41.0, 1.4, -9.4), Vector3(-40.5, 0.6, -5.4)],
	[1.5, Vector3(28.6, 0.1, 11.0), Vector3(27.0, 0.9, 2.0), Vector3(23.8, 2.7, -7.0), Vector3(22.8, 3.5, -12.0)],                                              # kantor timbang ke beringin
	[1.5, Vector3(22.8, 3.5, -14.0), Vector3(26.0, 3.5, -19.0), Vector3(32.0, 3.5, -23.4), Vector3(38.0, 3.6, -27.0)],                                           # beringin ke gudang
	[1.4, Vector3(33.6, 3.6, -36.0), Vector3(28.0, 5.0, -41.0), Vector3(21.0, 7.0, -43.8), Vector3(10.0, 7.0, -43.4)],                                           # gudang ke dapur
	[1.3, Vector3(7.4, 7.0, -50.6), Vector3(11.8, 8.4, -54.4), Vector3(12.6, 9.8, -59.6), Vector3(12.2, 11.4, -65.4), Vector3(10.4, 12.6, -69.8)],               # rumah ke menara
	[1.2, Vector3(6.0, 12.6, -76.0), Vector3(-0.6, 10.8, -79.6), Vector3(-7.4, 8.0, -83.6), Vector3(-13.0, 5.2, -88.4), Vector3(-15.6, 2.6, -84.6), Vector3(-15.4, 0.0, -80.6), Vector3(-17.2, -1.9, -78.8)],   # menara ke seberangan
	[1.2, Vector3(41.0, 3.6, -40.4), Vector3(37.0, 5.0, -51.0), Vector3(28.0, 7.8, -62.0), Vector3(20.0, 10.9, -70.0), Vector3(14.6, 12.6, -73.4)],              # gudang ke menara
	[1.3, Vector3(31.0, 3.5, -22.6), Vector3(40.0, 3.0, -20.4), Vector3(46.4, 2.4, -16.4)],
	[1.3, Vector3(48.6, 2.4, -7.6), Vector3(48.6, 0.6, -2.0)],
]
## Kali: dari utara, lewat di antara pabrik dan bukit, keluar di barat.
const KALI := [
	Vector2(-12.0, -114.0), Vector2(-19.0, -98.0), Vector2(-21.5, -86.0), Vector2(-21.0, -76.0), Vector2(-21.6, -66.0), Vector2(-24.5, -57.0),
	Vector2(-31.5, -50.5), Vector2(-41.0, -47.0), Vector2(-52.0, -45.5), Vector2(-66.0, -41.0), Vector2(-84.0, -38.0),
]
const LEBAR_KALI := 1.7                # setengahnya
## Kolam limbah di selatan pabrik: pusat x, z, jari-jari.
const KOLAM := [Vector3(-56.0, -55.5, 4.6), Vector3(-34.4, -56.4, 2.4)]
## Rel lori dari dermaga muat di barak ke gerbang pabrik, turun terus: dua ujungnya.
const REL_ATAS := Vector3(-40.8, 2.42, -36.0)
const REL_BAWAH := Vector3(-40.8, -1.40, -63.0)
## Bukit dan cekungan besar: pusat x, z, jari-jari x, z, tinggi.
const BUKIT := [
	[0.0, -44.0, 34.0, 23.0, 6.4], [4.0, -76.0, 25.0, 19.0, 10.4], [44.0, -36.0, 24.0, 20.0, 3.6], [-42.0, -18.0, 24.0, 16.0, 2.3],
	[-44.0, -72.0, 27.0, 21.0, -2.4], [22.0, -14.0, 17.0, 13.0, 2.9], [54.0, -76.0, 24.0, 20.0, 8.6], [-18.0, -12.0, 12.0, 12.0, 2.3],
]

static var _h := PackedFloat32Array()  # kisi rapat
static var _luar := PackedFloat32Array()   # kisi 20 m di luarnya
static var _kali := PackedFloat32Array()   # jarak ke tengah kali atau tepi kolam; besar kalau jauh
static var _derau: FastNoiseLite = null
static var _kl := 0                    # kolom kisi luar


static func siapkan() -> void:
	if not _h.is_empty():
		return
	_derau = FastNoiseLite.new()
	_derau.seed = 1998
	_derau.frequency = 0.018
	_derau.fractal_octaves = 2
	_kisi_luar()
	_dasar()
	_datarkan()
	_jalan()
	_gali()
	_pahat()
	_haluskan()
	_jahit()


# ===================== MENGHITUNG =====================
## Bentuk besarnya sebelum ada yang dibangun orang.
static func _besar(x: float, z: float, rata: float = 5.0, penuh: float = 20.0) -> float:
	var h := _derau.get_noise_2d(x, z) * 1.5
	for b: Array in BUKIT:
		var u := (x - float(b[0])) / float(b[2])
		var v := (z - float(b[1])) / float(b[3])
		h += float(b[4]) * exp(-(u * u + v * v) * 0.9)
	# di selatan jalan besar tanahnya naik lagi; di luar pagar bukit-bukitnya meninggi
	h += 3.4 * smoothstep(33.0, 58.0, z)
	var tepi := maxf(maxf(absf(x) - 58.0, -88.0 - z), z - 54.0)
	h += smoothstep(0.0, 60.0, tepi) * (6.5 + 7.0 * _derau.get_noise_2d(x * 0.6 + 400.0, z * 0.6))
	return h * smoothstep(rata, penuh, absf(z - JALAN_BESAR))


static func _kisi_luar() -> void:
	_kl = int(LUAR.size.x / PETAK) + 1
	var n := int(LUAR.size.y / PETAK) + 1
	_luar.resize(_kl * n)
	for j in n:
		for i in _kl:
			# selnya dua puluh meter: jalurnya dilebarkan supaya jalan besarnya tetap rata
			_luar[j * _kl + i] = _besar(LUAR.position.x + i * PETAK, LUAR.position.y + j * PETAK, 16.0, 38.0)


## Kisi rapat: dihitung tiap empat meter, lalu dihaluskan ke satu meter. Lereng yang ditanami
## berundak seperti teras kebun di bukit.
static func _dasar() -> void:
	const L := 4
	var kolom := (KOLOM - 1) / L + 1
	var baris := (BARIS - 1) / L + 1
	var kasar := PackedFloat32Array()
	kasar.resize(kolom * baris)
	for j in baris:
		for i in kolom:
			kasar[j * kolom + i] = _besar(ASAL.x + i * L, ASAL.y + j * L)
	_h.resize(KOLOM * BARIS)
	_kali.resize(KOLOM * BARIS)
	_kali.fill(99.0)
	for j in BARIS:
		var v := float(j) / L
		var j0 := mini(int(v), baris - 2)
		var tv := v - j0
		tv = tv * tv * (3.0 - 2.0 * tv) * 0.5 + tv * 0.5
		for i in KOLOM:
			var u := float(i) / L
			var i0 := mini(int(u), kolom - 2)
			var tu := u - i0
			tu = tu * tu * (3.0 - 2.0 * tu) * 0.5 + tu * 0.5
			var k := j0 * kolom + i0
			var h := lerpf(lerpf(kasar[k], kasar[k + 1], tu), lerpf(kasar[k + kolom], kasar[k + kolom + 1], tu), tv)
			var t := h * 0.72
			var undak := (floorf(t) + smoothstep(0.42, 1.0, t - floorf(t))) / 0.72
			_h[j * KOLOM + i] = lerpf(h, undak, 0.62 * smoothstep(0.7, 1.6, h))


static func _datarkan() -> void:
	for nama: String in DATAR:
		var d: Array = DATAR[nama]
		var lebur: float = d[5]
		var y: float = d[4]
		var r := _rentang(d[0] - d[2] - lebur, d[1] - d[3] - lebur, d[0] + d[2] + lebur, d[1] + d[3] + lebur)
		for j in range(r.position.y, r.end.y):
			var dz := maxf(absf(ASAL.y + j - float(d[1])) - float(d[3]), 0.0)
			for i in range(r.position.x, r.end.x):
				var dx := maxf(absf(ASAL.x + i - float(d[0])) - float(d[2]), 0.0)
				var jauh := sqrt(dx * dx + dz * dz)
				if jauh < lebur:
					var k := j * KOLOM + i
					_h[k] = lerpf(y, _h[k], smoothstep(0.0, 1.0, jauh / lebur))


static func _jalan() -> void:
	for n in JALAN_NAIK.size() - 1:
		var a: Vector3 = JALAN_NAIK[n]
		var b: Vector3 = JALAN_NAIK[n + 1]
		var a2 := Vector2(a.x, a.z)
		var ab := Vector2(b.x, b.z) - a2
		var r := _rentang(minf(a.x, b.x) - 7.0, minf(a.z, b.z) - 7.0, maxf(a.x, b.x) + 7.0, maxf(a.z, b.z) + 7.0)
		for j in range(r.position.y, r.end.y):
			for i in range(r.position.x, r.end.x):
				var p := Vector2(ASAL.x + i, ASAL.y + j)
				var t := clampf((p - a2).dot(ab) / ab.length_squared(), 0.0, 1.0)
				var jauh := p.distance_to(a2 + ab * t)
				if jauh < 6.4:
					var k := j * KOLOM + i
					_h[k] = lerpf(lerpf(a.y, b.y, t), _h[k], smoothstep(LEBAR_JALAN + 0.4, 6.4, jauh))
	# jalan besar rata, dengan parit di kedua sisinya
	for j in BARIS:
		var z := absf(ASAL.y + j - JALAN_BESAR)
		if z > 9.0:
			continue
		for i in KOLOM:
			var k := j * KOLOM + i
			var x := ASAL.x + i
			var h := _h[k] * smoothstep(4.0, 9.0, z)
			if absf(z - 6.5) < 1.1 and absf(x + 2.0) > 5.5 and absf(x - 12.0) > 5.5:
				h -= 0.42
			_h[k] = h


static func _gali() -> void:
	for n in KALI.size() - 1:
		var a: Vector2 = KALI[n]
		var ab: Vector2 = KALI[n + 1] - a
		var b := a + ab
		var r := _rentang(minf(a.x, b.x) - 11.0, minf(a.y, b.y) - 11.0, maxf(a.x, b.x) + 11.0, maxf(a.y, b.y) + 11.0)
		for j in range(r.position.y, r.end.y):
			for i in range(r.position.x, r.end.x):
				var p := Vector2(ASAL.x + i, ASAL.y + j)
				var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
				var k := j * KOLOM + i
				_kali[k] = minf(_kali[k], p.distance_to(a + ab * t))
	for c: Vector3 in KOLAM:
		var r := _rentang(c.x - c.z - 7.0, c.y - c.z - 7.0, c.x + c.z + 7.0, c.y + c.z + 7.0)
		for j in range(r.position.y, r.end.y):
			for i in range(r.position.x, r.end.x):
				var k := j * KOLOM + i
				var d := Vector2(ASAL.x + i, ASAL.y + j).distance_to(Vector2(c.x, c.y))
				_kali[k] = minf(_kali[k], maxf(d - c.z + LEBAR_KALI, 0.0))
	for k in _h.size():
		var d := _kali[k]
		if d < 10.0:
			var x := ASAL.x + k % KOLOM
			var z := ASAL.y + k / KOLOM
			var lebar := LEBAR_KALI + _derau.get_noise_2d(x * 5.0, z * 5.0) * 0.7
			var tepi := minf(_h[k], AIR_KALI + 0.55)
			# palung, lalu bibir landai selebar satu langkah, baru tebingnya
			var h := lerpf(AIR_KALI - 0.75, tepi, smoothstep(lebar - 0.9, lebar + 1.1, d))
			_h[k] = lerpf(h, _h[k], smoothstep(lebar + 0.8, 9.6, d))


## Jalan setapak dan rel. Rel hanya memotong tanah yang lebih tinggi; di atas lembah ia bertiang.
static func _pahat() -> void:
	for s: Array in SETAPAK:
		_ikuti(s.slice(1), float(s[0]) * 0.5 + 0.35, 2.6, false)
	_ikuti([REL_ATAS, REL_BAWAH], 1.3, 2.2, true)


static func _ikuti(titik: Array, setengah: float, lebur: float, hanya_potong: bool) -> void:
	var kotak := Rect2((titik[0] as Vector3).x, (titik[0] as Vector3).z, 0.0, 0.0)
	for t: Vector3 in titik:
		kotak = kotak.expand(Vector2(t.x, t.z))
	kotak = kotak.grow(setengah + lebur + 1.0)
	var r := _rentang(kotak.position.x, kotak.position.y, kotak.end.x, kotak.end.y)
	for j in range(r.position.y, r.end.y):
		for i in range(r.position.x, r.end.x):
			var p := Vector2(ASAL.x + i, ASAL.y + j)
			var dekat := 99.0
			var y := 0.0
			for n in titik.size() - 1:
				var a: Vector3 = titik[n]
				var b: Vector3 = titik[n + 1]
				var ab := Vector2(b.x - a.x, b.z - a.z)
				var t := clampf((p - Vector2(a.x, a.z)).dot(ab) / ab.length_squared(), 0.0, 1.0)
				var jauh := p.distance_to(Vector2(a.x, a.z) + ab * t)
				if jauh < dekat:
					dekat = jauh
					y = lerpf(a.y, b.y, t)
			if dekat < setengah + lebur:
				var k := j * KOLOM + i
				if hanya_potong:
					y = minf(y - 0.12, _h[k])
				_h[k] = lerpf(y, _h[k], smoothstep(setengah, setengah + lebur, dekat))


## Lipatan yang tajam ditumpulkan. Tanah yang sudah rata tidak berubah.
static func _haluskan() -> void:
	var asal := _h.duplicate()
	for j in range(1, BARIS - 1):
		for i in range(1, KOLOM - 1):
			var k := j * KOLOM + i
			_h[k] = asal[k] * 0.36 + (asal[k - 1] + asal[k + 1] + asal[k - KOLOM] + asal[k + KOLOM]) * 0.11 \
					+ (asal[k - KOLOM - 1] + asal[k - KOLOM + 1] + asal[k + KOLOM - 1] + asal[k + KOLOM + 1]) * 0.05


## Tepi kisi rapat mengikuti sel dua puluh meter di luarnya, supaya sambungannya tidak bolong.
static func _jahit() -> void:
	for j in BARIS:
		for i in KOLOM:
			var tepi := mini(mini(i, KOLOM - 1 - i), mini(j, BARIS - 1 - j))
			if tepi < 10:
				var k := j * KOLOM + i
				_h[k] = lerpf(_tinggi_luar(ASAL.x + i, ASAL.y + j), _h[k], smoothstep(0.0, 10.0, tepi))


static func _rentang(x0: float, z0: float, x1: float, z1: float) -> Rect2i:
	var a := Vector2i(clampi(floori(x0 - ASAL.x), 0, KOLOM), clampi(floori(z0 - ASAL.y), 0, BARIS))
	var b := Vector2i(clampi(ceili(x1 - ASAL.x) + 1, 0, KOLOM), clampi(ceili(z1 - ASAL.y) + 1, 0, BARIS))
	return Rect2i(a, b - a)


# ===================== DITANYA YANG LAIN =====================
static func _segitiga(a: float, b: float, c: float, d: float, u: float, v: float) -> float:
	return a + (b - a) * u + (d - b) * v if u >= v else a + (c - a) * v + (d - c) * u


static func _tinggi_luar(x: float, z: float) -> float:
	var u := clampf((x - LUAR.position.x) / PETAK, 0.0, _kl - 1.001)
	var v := clampf((z - LUAR.position.y) / PETAK, 0.0, _luar.size() / _kl - 1.001)
	var i := int(u)
	var j := int(v)
	var k := j * _kl + i
	return _segitiga(_luar[k], _luar[k + 1], _luar[k + _kl], _luar[k + _kl + 1], u - i, v - j)


static func tinggi(x: float, z: float) -> float:
	siapkan()
	var u := x - ASAL.x
	var v := z - ASAL.y
	if u < 0.0 or v < 0.0 or u >= KOLOM - 1 or v >= BARIS - 1:
		return _tinggi_luar(x, z)
	var i := int(u)
	var j := int(v)
	var k := j * KOLOM + i
	return _segitiga(_h[k], _h[k + 1], _h[k + KOLOM], _h[k + KOLOM + 1], u - i, v - j)


## Titik di permukaan tanah.
static func di(x: float, z: float, naik: float = 0.0) -> Vector3:
	return Vector3(x, tinggi(x, z) + naik, z)


static func normal(x: float, z: float) -> Vector3:
	return Vector3(tinggi(x - 0.7, z) - tinggi(x + 0.7, z), 1.4, tinggi(x, z - 0.7) - tinggi(x, z + 0.7)).normalized()


## Terjalnya: 0 datar, 1 empat puluh lima derajat.
static func terjal(x: float, z: float) -> float:
	var n := normal(x, z)
	return sqrt(n.x * n.x + n.z * n.z) / n.y


## Jarak ke tengah kali; tepi kolam dihitung sama jauhnya dengan tepi kali.
static func jarak_kali(x: float, z: float) -> float:
	siapkan()
	var i := roundi(x - ASAL.x)
	var j := roundi(z - ASAL.y)
	return 99.0 if i < 0 or j < 0 or i >= KOLOM or j >= BARIS else _kali[j * KOLOM + i]


## Benda memanjang yang mengikuti tanah dari a ke b (dunia, tingginya diabaikan): poros x-nya sepanjang ab.
static func membentang(a: Vector2, b: Vector2) -> Transform3D:
	var p := di(a.x, a.y)
	var q := di(b.x, b.y)
	var arah := (q - p).normalized()
	var samping := arah.cross(Vector3.UP).normalized()
	return Transform3D(Basis(arah, samping.cross(arah), samping), (p + q) * 0.5)


# ===================== MESH =====================
static func _titik(i: int, j: int) -> Vector3:
	return Vector3(ASAL.x + i, _h[j * KOLOM + i], ASAL.y + j)


## Mesh petak kisi rapat, terpusat di pusat. lubang: yang dibiarkan terbuka di tanah datar.
static func mesh_petak(r: Rect2, pusat: Vector3, lubang: Rect2) -> ArrayMesh:
	siapkan()
	var i0 := roundi(r.position.x - ASAL.x)
	var j0 := roundi(r.position.y - ASAL.y)
	var n := roundi(r.size.x)
	var m := roundi(r.size.y)
	var titik := PackedVector3Array()
	var arah := PackedVector3Array()
	var urut := PackedInt32Array()
	titik.resize((n + 1) * (m + 1))
	arah.resize((n + 1) * (m + 1))
	for j in m + 1:
		for i in n + 1:
			var a := i0 + i
			var b := j0 + j
			var k := b * KOLOM + a
			var x0 := _h[k - 1] if a > 0 else _h[k]
			var x1 := _h[k + 1] if a < KOLOM - 1 else _h[k]
			var z0 := _h[k - KOLOM] if b > 0 else _h[k]
			var z1 := _h[k + KOLOM] if b < BARIS - 1 else _h[k]
			titik[j * (n + 1) + i] = Vector3(ASAL.x + a, _h[k], ASAL.y + b) - pusat
			arah[j * (n + 1) + i] = Vector3(x0 - x1, 2.0, z0 - z1).normalized()
	for j in m:
		for i in n:
			var sel := Rect2(ASAL.x + i0 + i, ASAL.y + j0 + j, 1.0, 1.0)
			if lubang.has_area() and sel.intersects(lubang):
				var y := _h[(j0 + j) * KOLOM + i0 + i]
				for q in Tukang.kurangi(sel, [lubang]):
					var k := titik.size()
					for p: Vector2 in [q.position, Vector2(q.end.x, q.position.y), q.end, Vector2(q.position.x, q.end.y)]:
						titik.append(Vector3(p.x, y, p.y) - pusat)
						arah.append(Vector3.UP)
					urut.append_array([k, k + 1, k + 2, k, k + 2, k + 3])
				continue
			var a := j * (n + 1) + i
			urut.append_array([a, a + 1, a + n + 2, a, a + n + 2, a + n + 1])
	return _jadikan(titik, arah, urut)


## Tanah di luar pagar jauh: sel dua puluh meter, satu mesh per bagian peta.
static func mesh_luar(r: Rect2, pusat: Vector3) -> ArrayMesh:
	siapkan()
	var rapat := Rect2(ASAL, Vector2(KOLOM - 1, BARIS - 1))
	var titik := PackedVector3Array()
	var arah := PackedVector3Array()
	var urut := PackedInt32Array()
	var z := r.position.y
	while z < r.end.y - 0.1:
		var x := r.position.x
		while x < r.end.x - 0.1:
			if not rapat.has_point(Vector2(x + 10.0, z + 10.0)):
				var k := titik.size()
				for p: Vector2 in [Vector2(x, z), Vector2(x + PETAK, z), Vector2(x + PETAK, z + PETAK), Vector2(x, z + PETAK)]:
					titik.append(Vector3(p.x, _tinggi_luar(p.x, p.y), p.y) - pusat)
					arah.append(Vector3(_tinggi_luar(p.x - 10.0, p.y) - _tinggi_luar(p.x + 10.0, p.y), 20.0, _tinggi_luar(p.x, p.y - 10.0) - _tinggi_luar(p.x, p.y + 10.0)).normalized())
				urut.append_array([k, k + 1, k + 2, k, k + 2, k + 3])
			x += PETAK
		z += PETAK
	return _jadikan(titik, arah, urut) if not urut.is_empty() else null


static func _jadikan(titik: PackedVector3Array, arah: PackedVector3Array, urut: PackedInt32Array) -> ArrayMesh:
	var isi := []
	isi.resize(Mesh.ARRAY_MAX)
	isi[Mesh.ARRAY_VERTEX] = titik
	isi[Mesh.ARRAY_NORMAL] = arah
	isi[Mesh.ARRAY_INDEX] = urut
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, isi)
	return mesh


## Permukaan air: pita sepanjang kali, dan cakram di tiap kolam.
static func mesh_air() -> ArrayMesh:
	var titik := PackedVector3Array()
	var arah := PackedVector3Array()
	var urut := PackedInt32Array()
	for n in KALI.size():
		var maju: Vector2 = ((KALI[mini(n + 1, KALI.size() - 1)] as Vector2) - (KALI[maxi(n - 1, 0)] as Vector2)).normalized()
		var samping := Vector2(-maju.y, maju.x) * (LEBAR_KALI + 1.9)
		var c: Vector2 = KALI[n]
		titik.append(Vector3(c.x - samping.x, AIR_KALI, c.y - samping.y))
		titik.append(Vector3(c.x + samping.x, AIR_KALI, c.y + samping.y))
		arah.append(Vector3.UP)
		arah.append(Vector3.UP)
		if n > 0:
			var k := n * 2
			urut.append_array([k - 2, k - 1, k + 1, k - 2, k + 1, k])
	return _jadikan(titik, arah, urut)


static func mesh_kolam(c: Vector3) -> ArrayMesh:
	var titik := PackedVector3Array([Vector3(c.x, AIR_KALI, c.y)])
	var arah := PackedVector3Array([Vector3.UP])
	var urut := PackedInt32Array()
	const N := 18
	for i in N:
		var a := TAU * i / N
		titik.append(Vector3(c.x + cos(a) * (c.z + 1.2), AIR_KALI, c.y + sin(a) * (c.z + 1.2)))
		arah.append(Vector3.UP)
		urut.append_array([0, i + 1, (i + 1) % N + 1])
	return _jadikan(titik, arah, urut)
