class_name Tukang
extends RefCounted
## Membangun satu bangunan dari denahnya: ruangan, dinding luar, lantai, tangga, dan atap.
##
## Semuanya digambar langsung dengan bahan cukil yang sama dengan model Blender. Tiap papan satu muka,
## warnanya di warna titik dan arah sayatannya di UV. Tabrakannya dibuat dari ukuran yang sama, jadi
## yang kelihatan selalu sama dengan yang menghalangi.
##
## Ukuran dalam meter di ruang bangunan itu sendiri: x ke timur, z ke selatan, y ke atas, nol di tanah.

const TEBAL := 0.16                    # tebal dinding
const BAHAN := {
	"luar": "res://Art/bahan/cukil.tres",
	"dalam": "res://Art/bahan/cukil_dalam.tres",
	"cat": "res://Art/bahan/cukil_cat.tres",
	"nyala": "res://Art/bahan/cukil_nyala.tres",
}

## Warna tiap jenis ruangan. lis: tinggi papan bagian bawah (0: tanpa).
## jenis: "papan", "semen", "ubin", "seng", atau "mentah" (papan tanpa cat).
const GAYA := {
	"aula": {"lis": 1.05, "bawah": Color("#456a55"), "atas": Color("#d2c598"), "lantai": Color("#80573a"), "langit": Color("#a99a74")},
	"tamu": {"lis": 1.05, "bawah": Color("#8a5533"), "atas": Color("#d1b184"), "lantai": Color("#7a5236"), "langit": Color("#a4906c")},
	"kerja": {"lis": 1.05, "bawah": Color("#5e342c"), "atas": Color("#b08d6c"), "lantai": Color("#5e4532"), "langit": Color("#8a7558")},
	"makan": {"lis": 1.05, "bawah": Color("#3c6f86"), "atas": Color("#d8cca4"), "lantai": Color("#80573a"), "langit": Color("#a99a74")},
	"dapur": {"lis": 1.30, "bawah": Color("#9fb0a6"), "atas": Color("#c2ba9e"), "lantai": Color("#8d6b52"), "langit": Color("#8f8468"), "jenis_bawah": "ubin", "jenis_lantai": "ubin"},
	"mandi": {"lis": 1.60, "bawah": Color("#b9c4bd"), "atas": Color("#b8b39c"), "lantai": Color("#7d8a86"), "langit": Color("#8f8468"), "jenis_bawah": "ubin", "jenis_lantai": "ubin"},
	"tidur": {"lis": 1.05, "bawah": Color("#6f5a68"), "atas": Color("#cdb49c"), "lantai": Color("#7a5236"), "langit": Color("#a4906c")},
	"surat": {"lis": 1.05, "bawah": Color("#94793f"), "atas": Color("#e0d3a4"), "lantai": Color("#80573a"), "langit": Color("#b0a27c")},
	"kosong": {"lis": 1.05, "bawah": Color("#7f9f9f"), "atas": Color("#ddd6b8"), "lantai": Color("#7a5236"), "langit": Color("#a99a74")},
	"gudang": {"lis": 0.0, "bawah": Color("#8f6a45"), "atas": Color("#8f6a45"), "lantai": Color("#6a4c36"), "langit": Color("#6a5238"), "jenis": "mentah"},
	"loteng": {"lis": 0.0, "bawah": Color("#7d5f41"), "atas": Color("#7d5f41"), "lantai": Color("#6a4c36"), "langit": Color("#5e4532"), "jenis": "mentah"},
	"beton": {"lis": 0.0, "bawah": Color("#8b857a"), "atas": Color("#8b857a"), "lantai": Color("#6f6a62"), "langit": Color("#66615a"), "jenis": "semen", "jenis_lantai": "semen"},
	"kamar_a": {"lis": 1.05, "bawah": Color("#4c6a66"), "atas": Color("#cfc6ac"), "lantai": Color("#7a5236"), "langit": Color("#8f8468")},
	"kamar_b": {"lis": 1.05, "bawah": Color("#7d6a3c"), "atas": Color("#d3c99e"), "lantai": Color("#7a5236"), "langit": Color("#8f8468")},
	"kamar_c": {"lis": 1.05, "bawah": Color("#5f6f8a"), "atas": Color("#c9c8bb"), "lantai": Color("#7a5236"), "langit": Color("#8f8468")},
	"kamar_d": {"lis": 1.05, "bawah": Color("#8a5a48"), "atas": Color("#d2bf9c"), "lantai": Color("#7a5236"), "langit": Color("#8f8468")},
	"surau": {"lis": 1.05, "bawah": Color("#3f6652"), "atas": Color("#ddd3b0"), "lantai": Color("#80573a"), "langit": Color("#a99a74")},
	"kantor": {"lis": 1.05, "bawah": Color("#7d6a3c"), "atas": Color("#d0c496"), "lantai": Color("#8b857a"), "langit": Color("#8f8468"), "jenis_lantai": "semen"},
	"pabrik": {"lis": 0.0, "bawah": Color("#7f8688"), "atas": Color("#7f8688"), "lantai": Color("#6f6a62"), "langit": Color("#4b5357"), "jenis": "seng", "jenis_lantai": "semen"},
}
const GELAP := Color("#2b2839")          # campuran untuk sisi teduh dan celah, bukan hitam
const KAYU := Color("#8f6a45")
const KAYU_TUA := Color("#5e4532")
const KARAT := Color("#9c5230")
const SENG := Color("#8f989a")

class Potong:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var u := PackedVector2Array()

var akar: Node3D
var badan: StaticBody3D
var acak := RandomNumberGenerator.new()
var lubang: Array[Dictionary] = []     # bukaan di dinding, lihat Denah
var _isi := {}                         # "kunci|bahan" -> Potong
var _dinding_sudah := {}
var _geser := Vector2.ZERO


func _init(induk: Node3D, nama: String, letak: Transform3D, benih: int = 1) -> void:
	acak.seed = benih
	akar = Node3D.new()
	akar.name = nama
	induk.add_child(akar)
	akar.transform = letak
	badan = StaticBody3D.new()
	badan.name = "Badan"
	badan.collision_layer = 1
	badan.collision_mask = 0
	badan.add_to_group("bangunan")
	akar.add_child(badan)


# ===================== BENTUK DASAR =====================
func potong(kunci: String, bahan: String = "luar") -> Potong:
	var k := kunci + "|" + bahan
	if not _isi.has(k):
		_isi[k] = Potong.new()
	return _isi[k]


## Satu muka bersegi empat. a-b-c-d berlawanan arah jarum jam dilihat dari depannya.
func kuad(p: Potong, a: Vector3, b: Vector3, c: Vector3, d: Vector3, warna: Color, arah: Vector3) -> void:
	var n := (b - a).cross(c - a)
	if n.length_squared() < 1e-10:
		n = (c - a).cross(d - a)
	if n.length_squared() < 1e-10:
		return
	n = n.normalized()
	var t := arah - n * arah.dot(n)
	t = t.normalized() if t.length() > 0.001 else (b - a).normalized()
	var bn := n.cross(t)
	for q: Vector3 in [a, c, b, a, d, c]:
		p.v.append(q)
		p.n.append(n)
		p.c.append(warna)
		p.u.append(Vector2(q.dot(bn), q.dot(t)) + _geser)


func _acak_geser() -> void:
	_geser = Vector2(acak.randf() * 7.0, acak.randf() * 7.0)


## Balok berpusat di xf. arah: sumbu sayatan di ruang balok itu. sisi: muka yang digambar ("xXyYzZ").
func balok(p: Potong, ukuran: Vector3, xf: Transform3D, warna: Color, arah: Vector3 = Vector3.ZERO, sisi: String = "xXyYzZ") -> void:
	var h := ukuran * 0.5
	if arah == Vector3.ZERO:
		arah = Vector3.UP if h.y >= maxf(h.x, h.z) else (Vector3.RIGHT if h.x >= h.z else Vector3.BACK)
	var g := xf.basis * arah
	_acak_geser()
	var v := func(x: float, y: float, z: float) -> Vector3: return xf * Vector3(x * h.x, y * h.y, z * h.z)
	if sisi.contains("X"):
		kuad(p, v.call(1, -1, 1), v.call(1, -1, -1), v.call(1, 1, -1), v.call(1, 1, 1), warna, g)
	if sisi.contains("x"):
		kuad(p, v.call(-1, -1, -1), v.call(-1, -1, 1), v.call(-1, 1, 1), v.call(-1, 1, -1), warna, g)
	if sisi.contains("Y"):
		kuad(p, v.call(-1, 1, 1), v.call(1, 1, 1), v.call(1, 1, -1), v.call(-1, 1, -1), warna, g)
	if sisi.contains("y"):
		kuad(p, v.call(-1, -1, -1), v.call(1, -1, -1), v.call(1, -1, 1), v.call(-1, -1, 1), warna, g)
	if sisi.contains("Z"):
		kuad(p, v.call(-1, -1, 1), v.call(1, -1, 1), v.call(1, 1, 1), v.call(-1, 1, 1), warna, g)
	if sisi.contains("z"):
		kuad(p, v.call(1, -1, -1), v.call(-1, -1, -1), v.call(-1, 1, -1), v.call(1, 1, -1), warna, g)


## Balok lurus sumbu, disebut dengan titik tengahnya.
func kotak(p: Potong, ukuran: Vector3, pos: Vector3, warna: Color, arah: Vector3 = Vector3.ZERO, sisi: String = "xXyYzZ") -> void:
	balok(p, ukuran, Transform3D(Basis(), pos), warna, arah, sisi)


## Batang dari a ke b (tiang miring, pegangan tangga).
func batang(p: Potong, a: Vector3, b: Vector3, tebal: float, warna: Color) -> void:
	var y := (b - a).normalized()
	var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
	balok(p, Vector3(tebal, a.distance_to(b), tebal), Transform3D(Basis(x, y, x.cross(y)), (a + b) * 0.5), warna, Vector3.UP)


func tabrak(ukuran: Vector3, xf: Transform3D) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = ukuran
	cs.shape = s
	cs.transform = xf
	badan.add_child(cs)
	return cs


func tabrak_kotak(ukuran: Vector3, pos: Vector3) -> CollisionShape3D:
	return tabrak(ukuran, Transform3D(Basis(), pos))


func beda(warna: Color, banyak: float = 0.09) -> Color:
	var k := 1.0 + acak.randf_range(-banyak, banyak)
	return Color(warna.r * k, warna.g * k, warna.b * k)


## Persegi dikurangi lubang-lubangnya, sebagai potongan persegi.
static func kurangi(r: Rect2, daftar: Array) -> Array[Rect2]:
	var hasil: Array[Rect2] = [r]
	for l: Rect2 in daftar:
		var baru: Array[Rect2] = []
		for q in hasil:
			var i := q.intersection(l)
			if i.size.x <= 0.002 or i.size.y <= 0.002:
				baru.append(q)
				continue
			if i.position.y > q.position.y + 0.002:
				baru.append(Rect2(q.position, Vector2(q.size.x, i.position.y - q.position.y)))
			if i.end.y < q.end.y - 0.002:
				baru.append(Rect2(q.position.x, i.end.y, q.size.x, q.end.y - i.end.y))
			if i.position.x > q.position.x + 0.002:
				baru.append(Rect2(q.position.x, i.position.y, i.position.x - q.position.x, i.size.y))
			if i.end.x < q.end.x - 0.002:
				baru.append(Rect2(i.end.x, i.position.y, q.end.x - i.end.x, i.size.y))
		hasil = baru
	return hasil


# ===================== DINDING =====================
## Satu muka dinding tegak. mx: memanjang ke x (kalau tidak, ke z). c: letaknya di sumbu lain.
## hadap: +1 atau -1, arah mukanya. Koordinat r: x = sepanjang dinding, y = tinggi.
class Muka:
	var mx: bool
	var c: float
	var hadap: float
	func _init(memanjang_x: bool, letak: float, arah: float) -> void:
		mx = memanjang_x
		c = letak
		hadap = arah
	func titik(s: float, y: float, maju: float = 0.0) -> Vector3:
		var k := c + hadap * maju
		return Vector3(s, y, k) if mx else Vector3(k, y, s)
	func dibalik() -> bool:
		return (mx and hadap < 0.0) or (not mx and hadap > 0.0)
	func sepanjang() -> Vector3:
		return Vector3.RIGHT if mx else Vector3.BACK


func persegi(p: Potong, m: Muka, r: Rect2, warna: Color, arah: Vector3, maju: float = 0.0, condong: float = 0.0) -> void:
	var s0 := r.position.x
	var s1 := r.end.x
	if m.dibalik():
		s0 = r.end.x
		s1 = r.position.x
	kuad(p, m.titik(s0, r.position.y, maju + condong), m.titik(s1, r.position.y, maju + condong), m.titik(s1, r.end.y, maju), m.titik(s0, r.end.y, maju), warna, arah)


## Deretan papan di sebidang dinding. Celahnya hanya sedikit lebih gelap daripada papannya, supaya
## dinding terbaca sebagai satu bidang.
func papan(p: Potong, m: Muka, r: Rect2, bolong: Array, lebar: float, tegak: bool, warna: Color, ragam: float = 0.05, condong: float = 0.0) -> void:
	var arah := Vector3.UP if tegak else m.sepanjang()
	for q in kurangi(r, bolong):
		persegi(p, m, q, warna.lerp(GELAP, 0.38), arah, -0.006)
	var a := r.position.x if tegak else r.position.y
	var akhir := r.end.x if tegak else r.end.y
	while a < akhir - 0.01:
		var w := minf(lebar * acak.randf_range(0.86, 1.16), akhir - a)
		if akhir - a - w < lebar * 0.4:
			w = akhir - a
		var satu := Rect2(a, r.position.y, w - 0.012, r.size.y) if tegak else Rect2(r.position.x, a, r.size.x, w - 0.012)
		var cc := beda(warna, ragam)
		_acak_geser()
		for q in kurangi(satu, bolong):
			persegi(p, m, q, cc, arah, 0.0, condong)
		a += w


func _ubin(p: Potong, m: Muka, r: Rect2, bolong: Array, sisi: float, warna: Color) -> void:
	for q in kurangi(r, bolong):
		persegi(p, m, q, warna.lerp(GELAP, 0.26), Vector3.UP, -0.004)
	var y := r.position.y
	while y < r.end.y - 0.02:
		var h := minf(sisi, r.end.y - y)
		var s := r.position.x
		while s < r.end.x - 0.02:
			var w := minf(sisi, r.end.x - s)
			_acak_geser()
			for q in kurangi(Rect2(s, y, w - 0.012, h - 0.012), bolong):
				persegi(p, m, q, beda(warna, 0.05 if acak.randf() < 0.94 else 0.22), m.sepanjang())
			s += w
		y += h


## Seng bergelombang: jalur tegak yang bergantian terang dan gelap, dengan bercak karat.
func seng_tegak(p: Potong, m: Muka, r: Rect2, bolong: Array, warna: Color = SENG) -> void:
	var s := r.position.x
	var i := 0
	var lembar := 0.0
	while s < r.end.x - 0.01:
		var w := minf(0.16, r.end.x - s)
		if i % 7 == 0:
			lembar = acak.randf()
		var c := warna if i % 2 == 0 else warna * Color(0.86, 0.86, 0.88)
		c = beda(c, 0.025).lerp(KARAT, 0.08 + 0.30 * maxf(lembar - 0.55, 0.0))
		var batas := r.position.y + r.size.y * (0.10 + 0.05 * sin(s * 1.7) + 0.02 * acak.randf()) * (1.8 if lembar > 0.7 else 0.9)
		_acak_geser()
		for q in kurangi(Rect2(s, r.position.y, w, batas - r.position.y), bolong):
			persegi(p, m, q, c.lerp(KARAT, 0.45), Vector3.UP, 0.012 if i % 2 == 0 else 0.0)
		for q in kurangi(Rect2(s, batas, w, r.end.y - batas), bolong):
			persegi(p, m, q, c, Vector3.UP, 0.012 if i % 2 == 0 else 0.0)
		s += w
		i += 1


func _semen(p: Potong, m: Muka, r: Rect2, bolong: Array, warna: Color) -> void:
	var y := r.position.y
	while y < r.end.y - 0.01:
		var h := minf(acak.randf_range(0.55, 0.8), r.end.y - y)
		var s := r.position.x
		while s < r.end.x - 0.01:
			var w := minf(acak.randf_range(1.1, 2.4), r.end.x - s)
			_acak_geser()
			for q in kurangi(Rect2(s, y, w, h), bolong):
				persegi(p, m, q, beda(warna, 0.03), m.sepanjang())
			s += w
		y += h


func _muka_gaya(p: Potong, m: Muka, r: Rect2, bolong: Array, g: Dictionary) -> void:
	var jenis: String = g.get("jenis", "papan")
	if jenis == "semen":
		_semen(p, m, r, bolong, g["atas"])
		return
	if jenis == "seng":
		seng_tegak(p, m, r, bolong, g["atas"])
		return
	if jenis == "mentah":
		papan(p, m, r, bolong, 0.34, true, g["atas"], 0.07)
		return
	var lis: float = minf(g["lis"], r.size.y)
	if lis > 0.0:
		var bawah := Rect2(r.position, Vector2(r.size.x, lis))
		if g.get("jenis_bawah", "") == "ubin":
			_ubin(p, m, bawah, bolong, 0.2, g["bawah"])
		else:
			papan(p, m, bawah, bolong, 0.30, true, g["bawah"], 0.035)
		# palang di atas papan bawah, dan alas di lantai
		for d: Array in [[lis - 0.02, 0.06, 0.035], [0.0, 0.13, 0.025]]:
			for q in kurangi(Rect2(r.position.x, r.position.y + d[0], r.size.x, d[1]), bolong):
				_pita(p, m, q, d[2], (g["bawah"] as Color).lerp(GELAP, 0.24))
	papan(p, m, Rect2(r.position.x, r.position.y + lis, r.size.x, r.size.y - lis), bolong, 0.62, false, g["atas"], 0.022)


## Pita kayu yang menonjol dari dinding: palang, alas, bingkai.
func _pita(p: Potong, m: Muka, r: Rect2, tonjol: float, warna: Color) -> void:
	if r.size.x < 0.02 or r.size.y < 0.02:
		return
	_acak_geser()
	var g := m.sepanjang() if r.size.x > r.size.y else Vector3.UP
	var tengah := m.titik(r.get_center().x, r.get_center().y, tonjol * 0.5)
	var u := Vector3(r.size.x, r.size.y, tonjol) if m.mx else Vector3(tonjol, r.size.y, r.size.x)
	kotak(p, u, tengah, warna, g)


## Lubang dinding yang terletak di garis ini, sebagai persegi (sepanjang, tinggi).
func bolong_di(mx: bool, c: float, y0: float, y1: float) -> Array[Rect2]:
	var hasil: Array[Rect2] = []
	for l in lubang:
		if bool(l["mx"]) != mx or absf(float(l["c"]) - c) > 0.13:
			continue
		var b: float = l["y"] + l["bawah"]
		var t: float = l["y"] + l["atas"]
		if t <= y0 or b >= y1:
			continue
		hasil.append(Rect2(l["s"] - l["lebar"] * 0.5, b, l["lebar"], t - b))
	return hasil


## Empat dinding, lantai, dan langit-langit satu ruangan. Lihat Denah untuk isinya.
func ruangan(r: Dictionary) -> void:
	var k: Rect2 = r["kotak"]
	var y: float = r["y"]
	var h: float = r["tinggi"]
	var g: Dictionary = GAYA[r["gaya"]]
	var p := potong("r_" + str(r["nama"]), r.get("bahan", "dalam"))
	var tanpa: String = r.get("tanpa", "")              # sisi yang tidak digambar: u s b t
	var t := TEBAL * 0.5
	for d: Array in [["u", true, k.position.y, 1.0], ["s", true, k.end.y, -1.0], ["b", false, k.position.x, 1.0], ["t", false, k.end.x, -1.0]]:
		if tanpa.contains(d[0]):
			continue
		var mx: bool = d[1]
		var m := Muka.new(mx, float(d[2]) + float(d[3]) * t, d[3])
		var s0 := (k.position.x if mx else k.position.y) + t
		var s1 := (k.end.x if mx else k.end.y) - t
		var bolong := bolong_di(mx, d[2], y, y + h)
		_muka_gaya(p, m, Rect2(s0, y, s1 - s0, h), bolong, g)
		_kusen_lapang(p, mx, d[2], y, d[3], g)
		dinding_tabrak(mx, d[2], s0 - t * 2.0, s1 + t * 2.0, y, y + h)
	var dalam := k.grow(-t)
	var ll: Array = r.get("lubang_lantai", [])
	if r.get("lantai", true):
		lantai(p, dalam, y, ll, g["lantai"], g.get("jenis_lantai", "papan"))
		for q in kurangi(k, ll):
			tabrak_kotak(Vector3(q.size.x, 0.15, q.size.y), Vector3(q.get_center().x, y - 0.075, q.get_center().y))
	if r.get("langit", true):
		langit(p, dalam, y + h, r.get("lubang_langit", []), g["langit"], g.get("jenis", "") == "semen")


## Tepi bukaan tanpa daun pintu: sisi tebal dindingnya dan bingkai kayu.
func _kusen_lapang(p: Potong, mx: bool, c: float, y: float, hadap: float, g: Dictionary) -> void:
	for l in lubang:
		if l["jenis"] != "lapang" or bool(l["mx"]) != mx or absf(float(l["c"]) - c) > 0.02 or absf(float(l["y"]) - y) > 0.3:
			continue
		if float(l["lebar"]) > 3.5:
			continue
		var s: float = l["s"]
		var w: float = l["lebar"]
		var h: float = l["atas"]
		var m := Muka.new(mx, c + hadap * TEBAL * 0.5, hadap)
		var cc := (g["bawah"] as Color).lerp(GELAP, 0.22)
		for d: Array in [[s - w * 0.5 - 0.09, y, 0.11, h + 0.09], [s + w * 0.5 - 0.02, y, 0.11, h + 0.09], [s - w * 0.5 - 0.09, y + h - 0.02, w + 0.18, 0.11]]:
			_pita(p, m, Rect2(d[0], d[1], d[2], d[3]), 0.03, cc)
		if hadap > 0.0:
			for sisi: float in [-1.0, 1.0]:
				var u := Vector3(0.02, h, TEBAL) if mx else Vector3(TEBAL, h, 0.02)
				var pos := Vector3(s + sisi * w * 0.5, y + h * 0.5, c) if mx else Vector3(c, y + h * 0.5, s + sisi * w * 0.5)
				kotak(p, u, pos, cc, Vector3.UP)
			var ua := Vector3(w, 0.02, TEBAL) if mx else Vector3(TEBAL, 0.02, w)
			kotak(p, ua, Vector3(s, y + h, c) if mx else Vector3(c, y + h, s), cc)


func dinding_tabrak(mx: bool, c: float, s0: float, s1: float, y0: float, y1: float) -> void:
	var tanda := "%s %.2f %.2f %.2f %.2f" % [mx, c, s0, s1, y0]
	if _dinding_sudah.has(tanda):
		return
	_dinding_sudah[tanda] = true
	for q in kurangi(Rect2(s0, y0, s1 - s0, y1 - y0), bolong_di(mx, c, y0, y1)):
		var tengah := q.get_center()
		if mx:
			tabrak_kotak(Vector3(q.size.x, q.size.y, TEBAL), Vector3(tengah.x, tengah.y, c))
		else:
			tabrak_kotak(Vector3(TEBAL, q.size.y, q.size.x), Vector3(c, tengah.y, tengah.x))


## Kulit luar sebuah badan rumah persegi. jenis: "sirih" (papan mendatar bertumpuk), "papan", "seng", "semen".
func kulit(kunci: String, k: Rect2, y0: float, y1: float, jenis: String, warna: Color, sisi: String = "usbt", tabrak_juga: bool = false) -> void:
	var t := TEBAL * 0.5
	for d: Array in [["u", true, k.position.y, -1.0], ["s", true, k.end.y, 1.0], ["b", false, k.position.x, -1.0], ["t", false, k.end.x, 1.0]]:
		if not sisi.contains(d[0]):
			continue
		var mx: bool = d[1]
		var m := Muka.new(mx, float(d[2]) + float(d[3]) * t, d[3])
		var s0 := (k.position.x if mx else k.position.y) - t
		var s1 := (k.end.x if mx else k.end.y) + t
		var p := potong(kunci + "_" + str(d[0]), "luar")
		var r := Rect2(s0, y0, s1 - s0, y1 - y0)
		var bolong := bolong_di(mx, d[2], y0, y1)
		match jenis:
			"sirih":
				papan(p, m, r, bolong, 0.30, false, warna, 0.035, 0.02)
			"papan":
				papan(p, m, r, bolong, 0.34, true, warna, 0.07)
			"seng":
				seng_tegak(p, m, r, bolong, warna)
			_:
				_semen(p, m, r, bolong, warna)
		if tabrak_juga:
			dinding_tabrak(mx, d[2], s0, s1, y0, y1)
	# tiang sudut
	if jenis in ["sirih", "papan"]:
		for x: float in [k.position.x, k.end.x]:
			for z: float in [k.position.y, k.end.y]:
				kotak(potong(kunci + "_u", "luar"), Vector3(0.22, y1 - y0, 0.22), Vector3(x, (y0 + y1) * 0.5, z), warna.lerp(GELAP, 0.28), Vector3.UP)


# ===================== LANTAI DAN LANGIT-LANGIT =====================
func lantai(p: Potong, r: Rect2, y: float, bolong: Array, warna: Color, jenis: String = "papan") -> void:
	if jenis == "ubin" or jenis == "semen":
		var sisi := 0.32 if jenis == "ubin" else 1.5
		for q in kurangi(r, bolong):
			_datar(p, q, y - 0.004, warna.lerp(GELAP, 0.30), Vector3.RIGHT)
		var x := r.position.x
		var i := 0
		while x < r.end.x - 0.01:
			var w := minf(sisi, r.end.x - x)
			var z := r.position.y
			var j := 0
			while z < r.end.y - 0.01:
				var d := minf(sisi, r.end.y - z)
				var c := beda(warna if (i + j) % 2 == 0 or jenis == "semen" else warna * Color(0.88, 0.88, 0.88), 0.03)
				_acak_geser()
				for q in kurangi(Rect2(x, z, w - 0.012, d - 0.012), bolong):
					_datar(p, q, y, c, Vector3.RIGHT if (i + j) % 2 == 0 else Vector3.BACK)
				z += d
				j += 1
			x += w
			i += 1
		return
	var arah_x := r.size.x >= r.size.y
	for q in kurangi(r, bolong):
		_datar(p, q, y - 0.006, warna.lerp(GELAP, 0.42), Vector3.RIGHT)
	var a := r.position.y if arah_x else r.position.x
	var akhir := r.end.y if arah_x else r.end.x
	while a < akhir - 0.01:
		var w := minf(acak.randf_range(0.25, 0.33), akhir - a)
		# papan disambung di tempat acak supaya tidak seperti garis lurus tanpa putus
		var s := r.position.x if arah_x else r.position.y
		var ujung := r.end.x if arah_x else r.end.y
		while s < ujung - 0.01:
			var l := minf(acak.randf_range(2.2, 4.8), ujung - s)
			var c := beda(warna, 0.055)
			var satu := Rect2(s, a, l - 0.01, w - 0.012) if arah_x else Rect2(a, s, w - 0.012, l - 0.01)
			_acak_geser()
			for q in kurangi(satu, bolong):
				_datar(p, q, y, c, Vector3.RIGHT if arah_x else Vector3.BACK)
			s += l
		a += w


func _datar(p: Potong, r: Rect2, y: float, warna: Color, arah: Vector3, ke_bawah: bool = false) -> void:
	var a := Vector3(r.position.x, y, r.end.y)
	var b := Vector3(r.end.x, y, r.end.y)
	var c := Vector3(r.end.x, y, r.position.y)
	var d := Vector3(r.position.x, y, r.position.y)
	if ke_bawah:
		kuad(p, d, c, b, a, warna, arah)
	else:
		kuad(p, a, b, c, d, warna, arah)


func langit(p: Potong, r: Rect2, y: float, bolong: Array, warna: Color, polos: bool = false) -> void:
	var arah_x := r.size.x < r.size.y
	var a := r.position.y if arah_x else r.position.x
	var akhir := r.end.y if arah_x else r.end.x
	while a < akhir - 0.01:
		var w := minf(0.60 if not polos else 1.6, akhir - a)
		var satu := Rect2(r.position.x, a, r.size.x, w - 0.015) if arah_x else Rect2(a, r.position.y, w - 0.015, r.size.y)
		_acak_geser()
		var c := beda(warna, 0.03)
		for q in kurangi(satu, bolong):
			_datar(p, q, y, c, Vector3.RIGHT if arah_x else Vector3.BACK, true)
		a += w
	if polos:
		return
	# balok melintang
	var b := (r.position.x if arah_x else r.position.y) + 0.7
	var ujung := r.end.x if arah_x else r.end.y
	while b < ujung - 0.3:
		var rr := Rect2(b - 0.05, r.position.y, 0.1, r.size.y) if arah_x else Rect2(r.position.x, b - 0.05, r.size.x, 0.1)
		for q in kurangi(rr, bolong):
			kotak(p, Vector3(q.size.x, 0.13, q.size.y), Vector3(q.get_center().x, y - 0.065, q.get_center().y), warna.lerp(GELAP, 0.22), Vector3.BACK if arah_x else Vector3.RIGHT)
		b += 1.45


## Sisi bawah lantai panggung, dilihat dari kolong.
func kolong(kunci: String, r: Rect2, y: float, bolong: Array) -> void:
	var p := potong(kunci, "dalam")
	for q in kurangi(r, bolong):
		_acak_geser()
		_datar(p, q, y, KAYU_TUA, Vector3.RIGHT, true)
	var x := r.position.x + 0.5
	while x < r.end.x:
		for q in kurangi(Rect2(x - 0.05, r.position.y, 0.1, r.size.y), bolong):
			kotak(p, Vector3(0.1, 0.1, q.size.y), Vector3(x, y - 0.05, q.get_center().y), beda(KAYU, 0.1), Vector3.BACK)
		x += 1.25


# ===================== TANGGA DAN ATAP =====================
## Tangga lurus dari `dari` (kaki) ke `ke` (puncak), titik tengah lebarnya. Kakinya landaian mulus.
func tangga(kunci: String, dari: Vector3, ke: Vector3, lebar: float, warna: Color, bahan: String = "dalam", isi_bawah: bool = false) -> void:
	var p := potong(kunci, bahan)
	var datar := Vector3(ke.x - dari.x, 0.0, ke.z - dari.z)
	var panjang := datar.length()
	var maju := datar / panjang
	var samping := maju.cross(Vector3.UP)
	var naik := ke.y - dari.y
	var n := maxi(roundi(absf(naik) / 0.2), 2)
	var b := Basis(samping, Vector3.UP, -maju)
	for i in n:
		var tengah := dari + maju * (panjang * (i + 0.5) / n) + Vector3.UP * (naik * (i + 1.0) / n)
		var dalam := panjang / n + 0.03
		balok(p, Vector3(lebar, 0.045, dalam), Transform3D(b, tengah - Vector3.UP * 0.0225), beda(warna, 0.1), Vector3.RIGHT)
		var tegak := absf(naik) / n
		balok(p, Vector3(lebar - 0.02, tegak, 0.03), Transform3D(b, tengah - maju * (dalam * 0.5 - 0.02) - Vector3.UP * (tegak * 0.5 + 0.02)), beda(warna.lerp(GELAP, 0.28), 0.04), Vector3.RIGHT)
	for sisi: float in [-1.0, 1.0]:
		var a0 := dari + samping * (lebar * 0.5 * sisi) - Vector3.UP * 0.04
		var a1 := ke + samping * (lebar * 0.5 * sisi) - Vector3.UP * 0.04
		var yy := (a1 - a0).normalized()
		balok(p, Vector3(0.05, a0.distance_to(a1) + 0.1, 0.26), Transform3D(Basis(samping, yy, samping.cross(yy)), (a0 + a1) * 0.5), warna.lerp(GELAP, 0.18), Vector3.UP)
	# landaian untuk kaki
	var arah := (ke - dari).normalized()
	var atas := samping.cross(arah).normalized()
	if atas.y < 0.0:
		atas = -atas
	var pl := dari.distance_to(ke)
	tabrak(Vector3(lebar, 0.12, pl + 0.06), Transform3D(Basis(samping, atas, samping.cross(atas)), (dari + ke) * 0.5 - atas * 0.06))
	if isi_bawah:
		tabrak(Vector3(lebar, 0.12, pl), Transform3D(Basis(samping, atas, samping.cross(atas)), (dari + ke) * 0.5 - atas * 0.18))


## Bidang seng: a kiri bawah, b kanan bawah, c kanan atas, d kiri atas, dilihat dari luar.
func seng(kunci: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, tabrakan: bool = true, warna: Color = SENG, bahan_bawah: String = "dalam") -> void:
	var p := potong(kunci, "luar")
	var q := potong(kunci + "_bawah", bahan_bawah)
	var n := maxi(int(a.distance_to(b) / 0.30), 2)
	var nor := (b - a).cross(d - a).normalized()
	var turun := (a - d).normalized()
	var lembar := 0.0
	var selip := 0.0
	for i in n:
		var t0 := float(i) / n
		var t1 := float(i + 1) / n
		if i % 5 == 0:
			lembar = acak.randf()
			selip = 0.12 if acak.randf() < 0.12 else 0.0
		var e := nor * (0.03 if i % 2 == 0 else 0.0)
		var f := nor * (0.0 if i % 2 == 0 else 0.03)
		var b0 := a.lerp(b, t0) + e + turun * selip
		var b1 := a.lerp(b, t1) + f + turun * selip
		var a0 := d.lerp(c, t0) + e
		var a1 := d.lerp(c, t1) + f
		var cc := beda(warna if i % 2 == 0 else warna * Color(0.87, 0.87, 0.89), 0.025)
		var putus := acak.randf_range(0.35, 0.7)
		var m0 := b0.lerp(a0, putus)
		var m1 := b1.lerp(a1, putus)
		_acak_geser()
		kuad(p, b0, b1, m1, m0, cc.lerp(KARAT, 0.42 if lembar > 0.62 else 0.14), turun)
		kuad(p, m0, m1, a1, a0, cc.lerp(KARAT, 0.09), turun)
		kuad(q, a0 - nor * 0.05, a1 - nor * 0.05, b1 - nor * 0.05, b0 - nor * 0.05, KAYU_TUA.lerp(SENG, 0.25 if i % 2 == 0 else 0.1), turun)
	if tabrakan:
		var x := (b - a).normalized()
		tabrak(Vector3(a.distance_to(b), 0.1, a.distance_to(d)), Transform3D(Basis(x, nor, x.cross(nor)), (a + b + c + d) * 0.25 - nor * 0.05))


## Atap pelana: bubungan memanjang ke x. k: bidang yang ditutupi, termasuk tritisannya.
func pelana(kunci: String, k: Rect2, y_tepi: float, y_bubung: float, warna: Color = SENG) -> void:
	var zt := k.get_center().y
	var x0 := k.position.x
	var x1 := k.end.x
	seng(kunci + "_s", Vector3(x0, y_tepi, k.end.y), Vector3(x1, y_tepi, k.end.y), Vector3(x1, y_bubung, zt), Vector3(x0, y_bubung, zt), true, warna)
	seng(kunci + "_u", Vector3(x1, y_tepi, k.position.y), Vector3(x0, y_tepi, k.position.y), Vector3(x0, y_bubung, zt), Vector3(x1, y_bubung, zt), true, warna)
	kotak(potong(kunci + "_s", "luar"), Vector3(k.size.x + 0.05, 0.07, 0.42), Vector3((x0 + x1) * 0.5, y_bubung + 0.03, zt), KARAT, Vector3.RIGHT)


## Segitiga di ujung atap pelana. x: letaknya, hadap: +1 ke timur. dalam: papan sisi dalamnya juga digambar.
func segitiga(kunci: String, x: float, z0: float, z1: float, y0: float, y1: float, hadap: float, warna: Color, dalam: bool = true, bolong: Array = []) -> void:
	var tengah := (z0 + z1) * 0.5
	var n := maxi(int((z1 - z0) / 0.36), 4)
	var p := potong(kunci, "luar")
	var q := potong(kunci + "_dalam", "dalam")
	for i in n:
		var a := lerpf(z0, z1, float(i) / n)
		var b := lerpf(z0, z1, float(i + 1) / n) - 0.014
		var ha := y1 - (y1 - y0) * absf(a - tengah) / (tengah - z0)
		var hb := y1 - (y1 - y0) * absf(b - tengah) / (tengah - z0)
		var c := beda(warna, 0.05)
		_acak_geser()
		var bawah := y0
		for l: Rect2 in bolong:
			if (a + b) * 0.5 > l.position.x and (a + b) * 0.5 < l.end.x:
				var x3 := x + hadap * TEBAL * 0.5
				if hadap > 0.0:
					kuad(p, Vector3(x3, y0, b), Vector3(x3, y0, a), Vector3(x3, l.position.y, a), Vector3(x3, l.position.y, b), c, Vector3.UP)
				else:
					kuad(p, Vector3(x3, y0, a), Vector3(x3, y0, b), Vector3(x3, l.position.y, b), Vector3(x3, l.position.y, a), c, Vector3.UP)
				bawah = l.end.y
		var xl := x + hadap * TEBAL * 0.5
		var xd := x - hadap * TEBAL * 0.5
		if hadap > 0.0:
			kuad(p, Vector3(xl, bawah, b), Vector3(xl, bawah, a), Vector3(xl, maxf(ha, bawah), a), Vector3(xl, maxf(hb, bawah), b), c, Vector3.UP)
			if dalam:
				kuad(q, Vector3(xd, bawah, a), Vector3(xd, bawah, b), Vector3(xd, maxf(hb, bawah), b), Vector3(xd, maxf(ha, bawah), a), c, Vector3.UP)
		else:
			kuad(p, Vector3(xl, bawah, a), Vector3(xl, bawah, b), Vector3(xl, maxf(hb, bawah), b), Vector3(xl, maxf(ha, bawah), a), c, Vector3.UP)
			if dalam:
				kuad(q, Vector3(xd, bawah, b), Vector3(xd, bawah, a), Vector3(xd, maxf(ha, bawah), a), Vector3(xd, maxf(hb, bawah), b), c, Vector3.UP)
	# tabrakannya cukup sampai setinggi orang
	for q2 in kurangi(Rect2(z0, y0, z1 - z0, minf(2.2, y1 - y0)), bolong):
		tabrak_kotak(Vector3(TEBAL, q2.size.y, q2.size.x), Vector3(x, q2.get_center().y, q2.get_center().x))


## Pagar beranda: tiang, dua palang, dan jari-jari. Dari a ke b di ketinggian lantai a.y.
func langkan(kunci: String, a: Vector3, b: Vector3, warna: Color, tinggi: float = 0.92, tabrakan: bool = true) -> void:
	var p := potong(kunci, "luar")
	var l := a.distance_to(b)
	var d := (b - a) / l
	batang(p, a + Vector3.UP * tinggi, b + Vector3.UP * tinggi, 0.085, warna)
	batang(p, a + Vector3.UP * 0.14, b + Vector3.UP * 0.14, 0.05, warna)
	var s := 0.0
	while s <= l + 0.01:
		var q := a + d * s
		if acak.randf() < 0.93:
			batang(p, q + Vector3.UP * 0.1, q + Vector3.UP * tinggi, 0.035, beda(warna, 0.12))
		s += 0.23
	if tabrakan:
		var x := d
		var tengah := (a + b) * 0.5 + Vector3.UP * tinggi * 0.5
		tabrak(Vector3(l, tinggi, 0.08), Transform3D(Basis(x, Vector3.UP, x.cross(Vector3.UP)), tengah))


## Papan ambang di setiap bukaan setinggi lantai, menutup celah di antara dua lantai ruangan.
func ambang() -> void:
	var p := potong("ambang", "dalam")
	for l in lubang:
		if float(l["bawah"]) > 0.01 or l["jenis"] == "celah":
			continue
		var w: float = l["lebar"]
		var u := Vector3(w, 0.05, TEBAL + 0.07) if l["mx"] else Vector3(TEBAL + 0.07, 0.05, w)
		var y: float = float(l["y"]) - 0.019
		kotak(p, u, Vector3(l["s"], y, l["c"]) if l["mx"] else Vector3(l["c"], y, l["s"]), beda(KAYU_TUA, 0.06), Vector3.RIGHT if l["mx"] else Vector3.BACK)


# ===================== SELESAI =====================
func selesai() -> void:
	ambang()
	for k: String in _isi:
		var p: Potong = _isi[k]
		if p.v.is_empty():
			continue
		var nama := k.get_slice("|", 0)
		var bahan := k.get_slice("|", 1)
		var larik := []
		larik.resize(Mesh.ARRAY_MAX)
		larik[Mesh.ARRAY_VERTEX] = p.v
		larik[Mesh.ARRAY_NORMAL] = p.n
		larik[Mesh.ARRAY_COLOR] = p.c
		larik[Mesh.ARRAY_TEX_UV] = p.u
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, larik)
		mesh.surface_set_material(0, load(BAHAN[bahan]))
		var mi := MeshInstance3D.new()
		mi.name = nama.validate_node_name()
		mi.mesh = mesh
		mi.set_meta("badan_rumah", true)      # yang menahan cahaya lampu, lihat LampuRumah
		if nama.begins_with("r_kamar_"):      # kamar barak diterangi lampu minyaknya sendiri
			mi.layers |= LampuMinyak.LAPIS_BARAK
		akar.add_child(mi, true)
	_isi.clear()


func jumlah_segitiga() -> int:
	var n := 0
	for k in _isi:
		n += (_isi[k] as Potong).v.size() / 3
	return n
