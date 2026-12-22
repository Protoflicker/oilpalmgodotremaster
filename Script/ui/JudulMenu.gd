@tool
class_name JudulMenu
extends Control
## Judul di atas blok tinta selebar layar. Huruf A pertama adalah setandan buah sawit masak:
## satu-satunya warna panas di layar ini.

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _notification(apa: int) -> void:
	if apa == NOTIFICATION_RESIZED:
		queue_redraw()

func _draw() -> void:
	var tinta := Cetak.tinta()
	var terang := Cetak.terang()
	_blok(tinta)
	# ukuran huruf dihitung supaya judul memenuhi lebar layar
	var kiri := 76.0
	var lebar := size.x - kiri * 2.0
	var u := 100
	var tandan_l := 0.80                       # lebar tandan terhadap ukuran huruf
	var jarak := 0.03
	var w0 := Cetak.lebar_teks(Cetak.TEBAL, "PL", u) + Cetak.lebar_teks(Cetak.TEBAL, "NTATION", u) + (tandan_l + jarak * 2.0) * u
	var uk := int(u * lebar / w0)
	var dasar := size.y - 74.0
	var x := kiri
	Cetak.tulis(self, Cetak.TEBAL, Vector2(x, dasar), "PL", uk, terang)
	x += Cetak.lebar_teks(Cetak.TEBAL, "PL", uk) + jarak * uk
	_tandan(Vector2(x + tandan_l * uk * 0.5, dasar - uk * 0.375), uk * 0.80)
	x += (tandan_l + jarak) * uk
	Cetak.tulis(self, Cetak.TEBAL, Vector2(x, dasar), "NTATION", uk, terang)

func _blok(tinta: Color) -> void:
	var acak := RandomNumberGenerator.new()
	acak.seed = 88
	var titik := PackedVector2Array([Vector2(-20, size.y + 20)])
	var x := -20.0
	var ujung := []
	while x < size.x + 20.0:
		var l := acak.randf_range(14.0, 40.0)
		var dasar := 96.0 + 16.0 * sin(x * 0.006 + 1.0)
		var t := acak.randf_range(12.0, 92.0) if acak.randf() < 0.55 else acak.randf_range(2.0, 14.0)
		titik.append(Vector2(x, dasar))
		titik.append(Vector2(x + l * 0.55, dasar - t))
		ujung.append(Vector2(x + l * 0.55, dasar - t))
		x += l
	titik.append(Vector2(x, 96.0))
	titik.append(Vector2(x, size.y + 20))
	Cetak.isi(self, titik, tinta)
	Cetak.mulai(self)
	for q: Vector2 in ujung:
		if acak.randf() < 0.4:
			var a := q + Vector2(acak.randf_range(-2.0, 2.0), acak.randf_range(-34.0, -8.0))
			Cetak.gores(self, a, a + Vector2(acak.randf_range(-3.0, 3.0), acak.randf_range(-46.0, -14.0)), acak.randf_range(2.0, 5.0), tinta, 0.2)
	Cetak.selesai()

## Setandan buah: brondolan disusun berbaris selang-seling, yang di tepi lebih gelap, dan tiap
## butir punya satu sayatan terang di sisi bulan.
func _tandan(p: Vector2, t: float) -> void:
	var acak := RandomNumberGenerator.new()
	acak.seed = 12
	# tangkai dan duri pelindung
	Cetak.isi(self, PackedVector2Array([p + Vector2(-0.075, -0.36) * t, p + Vector2(-0.055, -0.66) * t, p + Vector2(0.085, -0.68) * t, p + Vector2(0.075, -0.36) * t]), Color("8a7a3c"))
	Cetak.gores(self, p + Vector2(-0.03, -0.64) * t, p + Vector2(-0.035, -0.42) * t, 0.03 * t, Color("d8cf8a"))
	for i in 26:
		var a := TAU * i / 26.0 + acak.randf_range(-0.05, 0.05)
		var d := Vector2(sin(a) * 0.86, -cos(a))
		Cetak.gores(self, p + d * 0.36 * t, p + d * acak.randf_range(0.50, 0.60) * t, 0.06 * t, Color("6d1f16"), 0.25)
	var latar := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		latar.append(p + Vector2(sin(a) * 0.40, -cos(a) * 0.475) * t)
	Cetak.isi(self, latar, Color("4a120f"))
	Cetak.mulai(self)
	var baris := 9
	for b in baris:
		var v := (b + 0.5) / baris * 2.0 - 1.0
		var setengah := sqrt(maxf(1.0 - v * v, 0.0)) * 0.40
		var n := maxi(int(round(setengah * 2.0 / 0.106)), 1)
		for k in n:
			var f := (k + 0.5) / n * 2.0 - 1.0
			var c := p + Vector2(f * setengah + acak.randf_range(-0.008, 0.008), v * 0.445 + acak.randf_range(-0.008, 0.008)) * t
			var luar := maxf(absf(f) * (setengah / 0.40), absf(v))
			var arah := Vector2(f * setengah, v * 0.45 + 0.10).normalized()
			_brondolan(c, arah, 0.072 * t * acak.randf_range(0.94, 1.08), luar, f - v * 0.6)
	Cetak.selesai()

func _brondolan(c: Vector2, arah: Vector2, r: float, luar: float, gelap: float) -> void:
	var s := arah.orthogonal()
	var dasar := Cetak.PANAS.lerp(Color("a8290f"), clampf(gelap * 0.55 + luar * 0.25, 0.0, 0.85))
	Cetak.isi(self, PackedVector2Array([c - arah * r * 0.80, c - arah * r * 0.35 + s * r * 0.68, c + arah * r * 0.35 + s * r * 0.62, c + arah * r * 1.10, c + arah * r * 0.35 - s * r * 0.62, c - arah * r * 0.35 - s * r * 0.68]), dasar)
	# pucuknya gelap; di tengah tandan pucuk itu menghadap ke kita, di tepi menghadap ke luar
	var u := c + arah * r * 0.80 * luar
	Cetak.isi(self, PackedVector2Array([u + arah * r * 0.36, u + s * r * 0.26, u - arah * r * 0.22, u - s * r * 0.26]), Color("3a0f12"))
	if gelap < 0.4:
		var h := Vector2(-0.34, -0.36) * r
		Cetak.gores(self, c + h - Vector2(0.24, -0.22) * r, c + h + Vector2(0.38, -0.16) * r, r * 0.26, Cetak.PANAS_TERANG.lerp(Color("ffd98a"), 0.35))
