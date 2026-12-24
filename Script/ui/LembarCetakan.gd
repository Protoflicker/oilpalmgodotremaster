class_name LembarCetakan
extends Control
## Satu level di layar pilih level. Sudah terbuka: cetakan kertas yang dijepit di tali.
## Belum terbuka: papan kayu yang belum dicukil, baru ada sketsa kapurnya.

const UKURAN := Vector2(1060, 706)
const GAMBAR := Rect2(42, 40, 976, 569)

var level: int = 1
var terbuka: bool = true
var _gambar: Texture2D
var _warna: Dictionary

func siapkan(n: int) -> void:
	level = n
	terbuka = GameState.is_unlocked(n)
	size = UKURAN
	pivot_offset = Vector2(UKURAN.x * 0.5, -26.0)       # berayun dari tali
	mouse_filter = Control.MOUSE_FILTER_STOP
	_warna = Cukil.WAKTU[Cukil.LEVEL[n]]
	_gambar = load(("res://Art/cetakan/level_%d.png" if terbuka else "res://Art/cetakan/kapur_%d.png") % n)
	queue_redraw()

func _draw() -> void:
	if terbuka:
		_cetakan()
	else:
		_balok()
	for x: float in [190.0, UKURAN.x - 190.0]:
		_jepit(Vector2(x, -4.0))

func _cetakan() -> void:
	var kertas: Color = _warna["kertas"]
	var tinta: Color = (_warna["ink"] as Color).darkened(0.3)
	tinta.a = 1.0
	Cetak.isi(self, Cetak.tepi(Rect2(Vector2(9, 12), UKURAN), level + 60, 2.0), Color(0.0, 0.0, 0.0, 0.45))
	Cetak.isi(self, Cetak.tepi(Rect2(Vector2.ZERO, UKURAN), level + 50, 2.6), kertas)
	draw_texture_rect(_gambar, GAMBAR, false)
	# tepi gambar tidak rapi: sayatan pembatas masuk sedikit ke dalam, dan serpihannya ikut tercetak
	var acak := RandomNumberGenerator.new()
	acak.seed = level * 17
	var g := GAMBAR
	Cetak.mulai(self)
	for sisi in 4:
		var a: Vector2 = [g.position, Vector2(g.end.x, g.position.y), g.end, Vector2(g.position.x, g.end.y)][sisi]
		var b: Vector2 = [Vector2(g.end.x, g.position.y), g.end, Vector2(g.position.x, g.end.y), g.position][sisi]
		var arah := (b - a).normalized()
		var dalam := Vector2(-arah.y, arah.x)
		var t := 0.0
		while t < a.distance_to(b) - 20.0:
			var l := acak.randf_range(30.0, 110.0)
			var p := a + arah * t + dalam * acak.randf_range(-3.0, 1.0)
			Cetak.gores(self, p, p + arah * l, acak.randf_range(5.0, 11.0), kertas)
			t += l * acak.randf_range(0.5, 1.1)
	Cetak.serpihan(self, g, Color(tinta, 0.55), level + 9, 11.0, 0.32)
	Cetak.selesai()
	# keterangan di pinggir bawah, seperti pada cetakan bernomor
	var y := g.end.y + 62.0
	var nama := Loc.t("lv_%d" % level)
	Cetak.tulis(self, Cetak.TEBAL, Vector2(g.position.x, y), nama, 52, tinta)
	var kuota := GameState.get_quota(level)
	var lama := int(GameState.get_config(level)["round_duration"])
	var kanan := "%s, %s" % [Loc.t("lv_quota") % kuota if kuota > 0 else Loc.t("lv_free"), (Loc.t("lv_time") % ("%d:%02d" % [lama / 60, lama % 60])).to_lower()]
	Cetak.tulis(self, Cetak.TEKS, Vector2(g.position.x, y - 4), kanan, 30, tinta, HORIZONTAL_ALIGNMENT_RIGHT, g.size.x - 92)
	Cetak.tulis(self, Cetak.TEKS, Vector2(g.position.x, y - 4), "%d/%d" % [level, GameState.TOTAL_LEVELS], 30, Cetak.MERAH, HORIZONTAL_ALIGNMENT_RIGHT, g.size.x)
	_catatan(tinta, kertas)

## Papan kecil di sudut gambar: nilai terbaik dan tujuan tambahan yang sudah pernah tercapai.
func _catatan(tinta: Color, kertas: Color) -> void:
	var hasil := GameState.get_hasil(level)
	var sudah: Array = hasil.get("tujuan", [])
	var daftar: Array = GameState.get_config(level)["tujuan"]
	var u := 25
	var w := 212.0
	for t: Array in daftar:
		w = maxf(w, Cetak.lebar_teks(Cetak.TEKS, Misi.teks(t[0], t[1]), u) + 78.0)
	var h := 84.0 + daftar.size() * 36.0
	var r := Rect2(GAMBAR.position.x + 18.0, GAMBAR.end.y - h - 18.0, w, h)
	Cetak.papan(self, r, tinta, level + 30, 3.0, 0.5)
	var nilai := int(hasil.get("nilai", 0))
	for i in 3:
		Cetak.tandan(self, r.position + Vector2(38 + i * 48.0, 38), 44.0, Cetak.PANAS if i < nilai else tinta.lerp(kertas, 0.28), tinta)
	if nilai > 0:
		Cetak.tulis(self, Cetak.TEKS, r.position + Vector2(168, 46), "Rp" + Cetak.ribuan(int(hasil["uang"])), 24, kertas)
	for i in daftar.size():
		var t: Array = daftar[i]
		var ya := sudah.has(t[0])
		var c := r.position + Vector2(34, 90 + i * 36.0)
		Cetak.isi(self, Cetak.tepi(Rect2(c - Vector2(10, 10), Vector2(20, 20)), 4, 1.0), kertas if ya else tinta.lerp(kertas, 0.5))
		Cetak.isi(self, Cetak.tepi(Rect2(c - Vector2(7, 7), Vector2(14, 14)), 9, 0.9), tinta)
		if ya:
			Cetak.gores(self, c + Vector2(-7, -2), c + Vector2(-1, 6), 5.5, kertas)
			Cetak.gores(self, c + Vector2(-3, 6), c + Vector2(12, -13), 5.5, kertas)
		Cetak.tulis(self, Cetak.TEKS, c + Vector2(24, 9), Misi.teks(t[0], t[1]), u, kertas if ya else Color(kertas, 0.7))

func _balok() -> void:
	var kayu: Color = (_warna["tengah"] as Color).lerp(Color(0.36, 0.23, 0.14), 0.72)
	var gelap := kayu.darkened(0.42)
	Cetak.isi(self, Cetak.tepi(Rect2(Vector2(9, 12), UKURAN), level + 60, 2.0), Color(0.0, 0.0, 0.0, 0.45))
	Cetak.isi(self, Cetak.tepi(Rect2(Vector2(0, 14), UKURAN), level + 50, 2.0), gelap)     # tebal papannya
	Cetak.isi(self, Cetak.tepi(Rect2(Vector2.ZERO, UKURAN), level + 50, 2.0), kayu)
	# serat kayu mendatar dengan dua mata kayu
	var acak := RandomNumberGenerator.new()
	acak.seed = level * 23
	var mata := [Vector2(acak.randf_range(180, 420), acak.randf_range(120, 260)), Vector2(acak.randf_range(640, 900), acak.randf_range(380, 560))]
	for i in 40:
		var y0 := 14.0 + i * (UKURAN.y - 28.0) / 39.0
		var titik := PackedVector2Array()
		for k in 27:
			var p := Vector2(12.0 + k * (UKURAN.x - 24.0) / 26.0, y0 + sin(k * 0.31 + i * 0.12) * 3.0)
			for m: Vector2 in mata:
				var d := p - m
				p.y += signf(d.y + 0.01) * 26.0 * exp(-(d.x * d.x) / 5200.0 - (d.y * d.y) / 2600.0)
			titik.append(p)
		draw_polyline(titik, Color(gelap, 0.30 + 0.35 * acak.randf()), acak.randf_range(1.2, 3.4), true)
	for m: Vector2 in mata:
		Cetak.isi(self, PackedVector2Array([m + Vector2(-20, 0), m + Vector2(-8, -9), m + Vector2(10, -8), m + Vector2(21, 1), m + Vector2(8, 9), m + Vector2(-9, 8)]), gelap)
	var kapur := Color(0.93, 0.92, 0.88, 0.92)
	draw_texture_rect(_gambar, GAMBAR, false, kapur)
	var y := GAMBAR.end.y + 62.0
	Cetak.tulis(self, Cetak.TEBAL, Vector2(GAMBAR.position.x, y), Loc.t("lv_%d" % level), 52, Color(kapur, 0.85))
	Cetak.tulis(self, Cetak.TEKS, Vector2(GAMBAR.position.x, y - 4), Loc.t("locked"), 30, Color(kapur, 0.85), HORIZONTAL_ALIGNMENT_RIGHT, GAMBAR.size.x)

## Penjepit jemuran dari bambu.
func _jepit(p: Vector2) -> void:
	var bambu := Color(0.80, 0.66, 0.36)
	var gelap := Color(0.36, 0.24, 0.12)
	for s: float in [-1.0, 1.0]:
		Cetak.isi(self, PackedVector2Array([p + Vector2(2 * s, -34), p + Vector2(15 * s, -30), p + Vector2(11 * s, 0), p + Vector2(13 * s, 36), p + Vector2(2 * s, 40)]), bambu if s < 0.0 else bambu.darkened(0.22))
	Cetak.isi(self, PackedVector2Array([p + Vector2(-13, -8), p + Vector2(13, -10), p + Vector2(13, -2), p + Vector2(-13, 0)]), gelap)
	Cetak.gores(self, p + Vector2(-8, -28), p + Vector2(-7, 30), 2.4, gelap)
