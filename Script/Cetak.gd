@tool
class_name Cetak
extends RefCounted
## Alat gambar untuk semua layar 2D, supaya HUD dan menu berasal dari bengkel cukil yang sama
## dengan dunianya: papan tinta bertepi sayatan, kertas nota timbang, serpihan kayu yang tidak
## ikut terbuang, dan ikon dari bentuk-bentuk sederhana. Warnanya mengikuti cetakan yang sedang
## dipakai (Cukil.aktif).

const TEBAL: Font = preload("res://Art/huruf/CukilTebal.ttf")     # judul dan angka besar, huruf balok
const TEKS: Font = preload("res://Art/huruf/CukilTeks.ttf")       # semua yang harus dibaca

const PANAS := Color("f0641e")            # buah masak; satu-satunya warna panas
const PANAS_TERANG := Color("ff9a2e")
const MERAH := Color("c62f1c")            # bahaya dan tinta stempel
const KUNING := Color("f3b63f")           # curiga, lampu senter


static func cetakan() -> Dictionary:
	return Cukil.aktif if not Cukil.aktif.is_empty() else Cukil.WAKTU["rumah"]

## Tinta untuk papan: warna tergelap pada cetakan ini, tidak pernah hitam.
static func tinta(a: float = 1.0) -> Color:
	var c: Color = cetakan()["ink"]
	return Color(c.r * 0.92, c.g * 0.92, c.b * 0.92, a)

## Warna sayatan di atas tinta.
static func terang(a: float = 1.0) -> Color:
	var c: Color = (cetakan()["kertas"] as Color).lerp(Color.WHITE, 0.30)
	return Color(c.r, c.g, c.b, a)

## Kertas nota rangkap; tiap level memakai lembar dengan warna berbeda.
static func kertas(a: float = 1.0) -> Color:
	var c: Color = cetakan()["kertas"]
	return Color(c.r, c.g, c.b, a)


# ===================== BENTUK =====================
## Persegi yang dipotong tangan: tepinya bergerigi halus dan sudutnya tidak pernah tepat.
static func tepi(r: Rect2, benih: int = 1, kasar: float = 1.6) -> PackedVector2Array:
	var acak := RandomNumberGenerator.new()
	acak.seed = benih * 7919 + 13
	var sudut := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	var hasil := PackedVector2Array()
	for i in 4:
		var a: Vector2 = sudut[i]
		var b: Vector2 = sudut[(i + 1) % 4]
		var arah := (b - a).normalized()
		var luar := Vector2(arah.y, -arah.x)
		var p := a.distance_to(b)
		var t := acak.randf_range(1.5, 6.0)
		while t < p - 3.0:
			hasil.append(a + arah * t + luar * acak.randf_range(-kasar, kasar * 0.4))
			t += acak.randf_range(26.0, 90.0)
	return hasil

## Isi sebuah bidang. Renderer Compatibility tidak punya MSAA 2D, jadi tepinya dihaluskan dengan
## garis tipis; warna tembus pandang dilewati supaya pinggirnya tidak menjadi dua kali gelap.
static func isi(ci: CanvasItem, titik: PackedVector2Array, warna: Color) -> void:
	if _ci == ci:
		_tambah(titik, warna)
		return
	ci.draw_colored_polygon(titik, warna)
	if warna.a > 0.98:
		var garis := titik.duplicate()
		garis.append(titik[0])
		ci.draw_polyline(garis, warna, 1.0, true)

# Ratusan sayatan kecil digabung menjadi satu perintah gambar: panggil mulai(), gambar gores() atau
# bentuk cembung lain lewat isi(), lalu selesai(). Jangan mengganti transform di antaranya.
static var _ci: CanvasItem = null
static var _titik := PackedVector2Array()
static var _warna := PackedColorArray()
static var _indeks := PackedInt32Array()

static func mulai(ci: CanvasItem) -> void:
	_ci = ci
	_titik.clear()
	_warna.clear()
	_indeks.clear()

static func selesai() -> void:
	if _ci and not _indeks.is_empty():
		RenderingServer.canvas_item_add_triangle_array(_ci.get_canvas_item(), _indeks, _titik, _warna)
	_ci = null

## Bidang cembung ditambah satu lingkar luar yang memudar, sebagai penghalus tepi.
static func _tambah(titik: PackedVector2Array, warna: Color) -> void:
	var n := titik.size()
	var awal := _titik.size()
	var bening := Color(warna, 0.0)
	var luas := 0.0
	for i in n:
		luas += titik[i].cross(titik[(i + 1) % n])
	var sisi := 0.8 if luas > 0.0 else -0.8
	for i in n:
		var rusuk := (titik[(i + 1) % n] - titik[i - 1]).normalized()
		_titik.append(titik[i])
		_warna.append(warna)
		_titik.append(titik[i] + Vector2(rusuk.y, -rusuk.x) * sisi)
		_warna.append(bening)
	for i in range(1, n - 1):
		_indeks.append_array([awal, awal + i * 2, awal + i * 2 + 2])
	for i in n:
		var a := awal + i * 2
		var b := awal + ((i + 1) % n) * 2
		_indeks.append_array([a, a + 1, b, b, a + 1, b + 1])

## Satu bekas pahat: lensa panjang yang runcing di kedua ujung.
static func gores(ci: CanvasItem, a: Vector2, b: Vector2, tebal: float, warna: Color, perut: float = 0.5) -> void:
	var n := (b - a).normalized().orthogonal() * tebal * 0.5
	var m := a.lerp(b, perut)
	isi(ci, PackedVector2Array([a, a.lerp(m, 0.55) + n * 0.8, m + n, m.lerp(b, 0.5) + n * 0.75, b, m.lerp(b, 0.5) - n * 0.75, m - n, a.lerp(m, 0.55) - n * 0.8]), warna)

## Serpihan: garis-garis kayu yang tertinggal di sekitar gambar dan ikut tercetak.
static func serpihan(ci: CanvasItem, r: Rect2, warna: Color, benih: int = 1, jauh: float = 11.0, rapat: float = 0.5) -> void:
	var sendiri := _ci == null
	if sendiri:
		mulai(ci)
	var acak := RandomNumberGenerator.new()
	acak.seed = benih * 104729 + 7
	var sudut := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		var a: Vector2 = sudut[i]
		var b: Vector2 = sudut[(i + 1) % 4]
		var arah := (b - a).normalized()
		var luar := Vector2(arah.y, -arah.x)
		var p := a.distance_to(b)
		var t := acak.randf_range(4.0, 30.0)
		while t < p - 14.0:
			var l := minf(acak.randf_range(12.0, 54.0), p - t)
			if acak.randf() < rapat:
				var d := acak.randf_range(5.0, jauh)
				var q := a + arah * t + luar * d
				gores(ci, q, q + arah * l + luar * acak.randf_range(-2.0, 2.0), acak.randf_range(1.3, 3.0), warna)
			t += l + acak.randf_range(4.0, 26.0)
	if sendiri:
		selesai()

## Papan tinta atau kertas lengkap dengan serpihannya.
static func papan(ci: CanvasItem, r: Rect2, warna: Color, benih: int = 1, kasar: float = 1.6, rapat: float = 0.0) -> void:
	if rapat > 0.0:
		serpihan(ci, r, warna, benih, 11.0, rapat)
	isi(ci, tepi(r, benih, kasar), warna)

## Lembar kertas: bayangan tinta di bawahnya, lalu sedikit sisa sayatan tipis di pinggir.
static func lembar(ci: CanvasItem, r: Rect2, warna: Color, benih: int = 1, bayangan: Vector2 = Vector2(5, 6)) -> void:
	isi(ci, tepi(Rect2(r.position + bayangan, r.size), benih + 1, 1.4), tinta(0.42))
	isi(ci, tepi(r, benih, 1.6), warna)
	serpihan(ci, r.grow(-15.0), Color(tinta(), 0.09), benih + 5, 7.0, 0.16)


# ===================== TULISAN =====================
static func tulis(ci: CanvasItem, huruf: Font, pos: Vector2, teks: String, ukuran: int, warna: Color, rata: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, lebar: float = -1.0) -> void:
	ci.draw_string(huruf, pos, teks, rata, lebar, ukuran, warna)

static func lebar_teks(huruf: Font, teks: String, ukuran: int) -> float:
	return huruf.get_string_size(teks, HORIZONTAL_ALIGNMENT_LEFT, -1, ukuran).x

## Angka dengan lebar sel tetap, supaya jam dan timbangan tidak bergoyang saat berubah.
static func angka(ci: CanvasItem, pos: Vector2, teks: String, ukuran: int, warna: Color) -> float:
	var sel := lebar_teks(TEBAL, "0", ukuran)
	var x := pos.x
	for h in teks:
		var w := sel if h.is_valid_int() else lebar_teks(TEBAL, h, ukuran)
		ci.draw_string(TEBAL, Vector2(x + (w - lebar_teks(TEBAL, h, ukuran)) * 0.5, pos.y), h, HORIZONTAL_ALIGNMENT_LEFT, -1, ukuran, warna)
		x += w + ukuran * 0.03
	return x - pos.x

static func lebar_angka(teks: String, ukuran: int) -> float:
	var sel := lebar_teks(TEBAL, "0", ukuran)
	var x := 0.0
	for h in teks:
		x += (sel if h.is_valid_int() else lebar_teks(TEBAL, h, ukuran)) + ukuran * 0.03
	return x

## 252000 -> "252.000"
static func ribuan(jumlah: int) -> String:
	var s := str(absi(jumlah))
	var hasil := ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0:
			hasil += "."
		hasil += s[i]
	return ("-" if jumlah < 0 else "") + hasil


# ===================== IKON =====================
static func _geser(titik: Array, pos: Vector2, skala: float, putar: float = 0.0) -> PackedVector2Array:
	var hasil := PackedVector2Array()
	for t in titik:
		hasil.append(pos + (t as Vector2).rotated(putar) * skala)
	return hasil

## Tandan buah sawit: lonjong berduri dengan tangkai. t = tinggi dalam piksel.
static func tandan(ci: CanvasItem, pusat: Vector2, t: float, warna: Color, sayatan: Color) -> void:
	var luar := PackedVector2Array()
	for i in 22:
		var a := TAU * i / 22.0
		var k := 1.0 if i % 2 == 0 else 0.84
		luar.append(pusat + Vector2(sin(a) * 0.40 * k, -cos(a) * 0.46 * k + 0.05) * t)
	isi(ci, luar, warna)
	isi(ci, _geser([Vector2(-0.05, -0.36), Vector2(0.05, -0.36), Vector2(0.075, -0.56), Vector2(-0.035, -0.54)], pusat, t), warna)
	if t >= 20.0:
		for b in [[-0.17, 2], [0.0, 3], [0.18, 2]]:
			for k in int(b[1]):
				var c := pusat + Vector2((k - (int(b[1]) - 1) * 0.5) * 0.21, float(b[0]) + 0.05) * t
				gores(ci, c + Vector2(-0.045, -0.055) * t, c + Vector2(0.045, 0.055) * t, t * 0.055, sayatan)

## Topeng penghuni kebun. buka: 0 mata terpejam .. 1 terbuka lebar.
static func topeng(ci: CanvasItem, pusat: Vector2, t: float, kayu: Color, lubang: Color, mata: Color, buka: float) -> void:
	var muka := [Vector2(-0.05, 0.2), Vector2(0.05, 0.2), Vector2(0.105, 0.06), Vector2(0.15, -0.1), Vector2(0.175, -0.2), Vector2(0.06, -0.235),
		Vector2(-0.05, -0.225), Vector2(-0.18, -0.21), Vector2(-0.15, -0.09), Vector2(-0.1, 0.07)]
	var s := t / 0.44
	isi(ci, _geser(muka, pusat, s), kayu)
	# sisi yang tidak kena cahaya
	isi(ci, _geser([Vector2(0.004, 0.05), Vector2(0.05, 0.2), Vector2(0.105, 0.06), Vector2(0.15, -0.1), Vector2(0.175, -0.2), Vector2(0.06, -0.235), Vector2(0.0, -0.09)], pusat, s), kayu.lerp(lubang, 0.30))
	for sisi in [-1.0, 1.0]:
		var naik := 0.35 + 0.65 * buka
		var lb := [Vector2(-0.118 * sisi, -0.058), Vector2(-0.030 * sisi, -0.028), Vector2(-0.030 * sisi, -0.028 - 0.040 * naik), Vector2(-0.100 * sisi, -0.058 - 0.048 * naik)]
		if sisi < 0.0:
			lb.reverse()
		isi(ci, _geser(lb, pusat, s), lubang)
		if buka > 0.03:
			var c := Vector2(-0.066 * sisi, -0.064)
			var h := 0.021 * buka
			isi(ci, _geser([c + Vector2(-0.026, 0.0), c + Vector2(0.0, h), c + Vector2(0.026, 0.0), c + Vector2(0.0, -h)], pusat, s), mata)
	gores(ci, pusat + Vector2(-0.055, 0.118) * s, pusat + Vector2(0.052, 0.112) * s, 0.022 * s, lubang)

static func ikon_egrek(ci: CanvasItem, p: Vector2, t: float, warna: Color) -> void:
	# sabit panjang yang menyatu dengan ujung galahnya
	isi(ci, _geser([Vector2(0.20, -0.30), Vector2(0.10, -0.43), Vector2(-0.08, -0.47), Vector2(-0.27, -0.38), Vector2(-0.38, -0.20), Vector2(-0.41, 0.06),
		Vector2(-0.31, -0.13), Vector2(-0.19, -0.25), Vector2(-0.05, -0.30), Vector2(0.08, -0.24), Vector2(0.14, -0.13), Vector2(0.14, 0.02),
		Vector2(0.18, 0.50), Vector2(0.28, 0.50), Vector2(0.25, 0.0)], p, t), warna)
	isi(ci, _geser([Vector2(0.08, 0.02), Vector2(0.32, -0.02), Vector2(0.33, 0.05), Vector2(0.09, 0.09)], p, t), warna)

static func ikon_tojok(ci: CanvasItem, p: Vector2, t: float, warna: Color) -> void:
	# tombak pendek: mata tombak di kiri bawah, batang tipis, pegangan melintang di ujungnya
	isi(ci, _geser([Vector2(-0.46, 0.46), Vector2(-0.31, 0.12), Vector2(-0.17, 0.09), Vector2(-0.10, 0.16), Vector2(-0.13, 0.30)], p, t), warna)
	isi(ci, _geser([Vector2(-0.18, 0.13), Vector2(-0.13, 0.18), Vector2(0.33, -0.28), Vector2(0.28, -0.33)], p, t), warna)
	isi(ci, _geser([Vector2(0.17, -0.42), Vector2(0.23, -0.46), Vector2(0.46, -0.21), Vector2(0.41, -0.16)], p, t), warna)

static func ikon_ketapel(ci: CanvasItem, p: Vector2, t: float, warna: Color) -> void:
	isi(ci, _geser([Vector2(-0.055, 0.02), Vector2(0.055, 0.02), Vector2(0.07, 0.46), Vector2(-0.07, 0.46)], p, t), warna)
	isi(ci, _geser([Vector2(-0.055, 0.08), Vector2(0.0, -0.02), Vector2(-0.24, -0.40), Vector2(-0.34, -0.36)], p, t), warna)
	isi(ci, _geser([Vector2(0.055, 0.08), Vector2(0.34, -0.36), Vector2(0.24, -0.40), Vector2(0.0, -0.02)], p, t), warna)
	gores(ci, p + Vector2(-0.29, -0.33) * t, p + Vector2(0.02, -0.14) * t, 0.045 * t, warna)
	gores(ci, p + Vector2(0.29, -0.33) * t, p + Vector2(-0.02, -0.14) * t, 0.045 * t, warna)

static func ikon_senter(ci: CanvasItem, p: Vector2, t: float, warna: Color) -> void:
	isi(ci, _geser([Vector2(-0.46, -0.09), Vector2(0.02, -0.09), Vector2(0.18, -0.19), Vector2(0.18, 0.19), Vector2(0.02, 0.09), Vector2(-0.46, 0.09)], p, t), warna)
	for a in [-0.42, 0.0, 0.42]:
		gores(ci, p + Vector2(0.25, 0.0).rotated(a) * t, p + Vector2(0.50, 0.0).rotated(a) * t, 0.06 * t, warna)

static func ikon_bot(ci: CanvasItem, p: Vector2, t: float, warna: Color) -> void:
	# sepatu bot dari samping: dipakai untuk tenaga
	isi(ci, _geser([Vector2(-0.30, -0.46), Vector2(0.08, -0.46), Vector2(0.10, 0.02), Vector2(0.40, 0.14), Vector2(0.44, 0.30), Vector2(-0.30, 0.30), Vector2(-0.26, 0.0)], p, t), warna)
	isi(ci, _geser([Vector2(-0.30, 0.36), Vector2(0.45, 0.36), Vector2(0.44, 0.46), Vector2(0.02, 0.46), Vector2(0.0, 0.41), Vector2(-0.08, 0.41), Vector2(-0.10, 0.47), Vector2(-0.31, 0.47)], p, t), warna)

## Stempel tinta merah: bingkai kasar, huruf balok, dan bagian yang tidak kena tinta.
static func stempel(ci: CanvasItem, pusat: Vector2, teks: String, ukuran: int, kertas_: Color, putar: float = -0.14, benih: int = 3, skala: float = 1.0) -> void:
	var w := lebar_teks(TEBAL, teks, ukuran) + ukuran * 0.9
	var h := ukuran * 1.55
	ci.draw_set_transform(pusat, putar, Vector2.ONE * skala)
	var r := Rect2(-w * 0.5, -h * 0.5, w, h)
	isi(ci, tepi(r, benih, 2.0), MERAH)
	isi(ci, tepi(r.grow(-ukuran * 0.13), benih + 3, 1.6), kertas_)
	ci.draw_string(TEBAL, Vector2(-w * 0.5, ukuran * 0.36), teks, HORIZONTAL_ALIGNMENT_CENTER, w, ukuran, MERAH)
	var acak := RandomNumberGenerator.new()
	acak.seed = benih * 31
	for i in 10:
		var a := Vector2(acak.randf_range(-0.5, 0.4) * w, acak.randf_range(-0.5, 0.5) * h)
		gores(ci, a, a + Vector2(acak.randf_range(8.0, 26.0), acak.randf_range(-2.0, 2.0)), acak.randf_range(0.8, 1.5), kertas_)
	ci.draw_set_transform(Vector2.ZERO)

## Sinar pendek di sekeliling lampu atau bulan.
static func sinar(ci: CanvasItem, p: Vector2, dalam: float, luar: float, n: int, warna: Color, benih: int = 1, tebal: float = 0.0) -> void:
	var sendiri := _ci == null
	if sendiri:
		mulai(ci)
	var acak := RandomNumberGenerator.new()
	acak.seed = benih * 77 + 5
	for i in n:
		var a := TAU * (i + acak.randf_range(-0.22, 0.22)) / n
		var l := luar * acak.randf_range(0.55, 1.0) if i % 2 == 0 else luar * acak.randf_range(0.32, 0.6)
		var d := Vector2.from_angle(a)
		gores(ci, p + d * dalam, p + d * maxf(l, dalam + 3.0), tebal if tebal > 0.0 else maxf(2.0, dalam * 0.3), warna, 0.25)
	if sendiri:
		selesai()

static func panah(ci: CanvasItem, p: Vector2, t: float, putar: float, warna: Color) -> void:
	isi(ci, _geser([Vector2(0.0, -0.5), Vector2(0.40, 0.34), Vector2(0.0, 0.12)], p, t, putar), warna)
	isi(ci, _geser([Vector2(0.0, -0.5), Vector2(0.0, 0.12), Vector2(-0.40, 0.34)], p, t, putar), warna.lerp(tinta(), 0.35))
