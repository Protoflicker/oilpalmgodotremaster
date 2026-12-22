@tool
class_name PapanKiri
extends Control
## Layar jeda dan layar akhir: tinta menutup sisi kiri layar, tepinya disobek oleh sayatan panjang,
## dan sisa pemandangan di kanan ikut meredup.

@export var lebar: float = 640.0:
	set(v):
		lebar = v
		queue_redraw()
@export var benih: int = 4
@export_range(0.0, 1.0) var redup: float = 0.5

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var acak := RandomNumberGenerator.new()
	acak.seed = benih * 131
	var tinta := Cetak.tinta()
	draw_rect(Rect2(Vector2.ZERO, size), Color(tinta, redup))
	var titik := PackedVector2Array([Vector2(-20, -20)])
	var y := -20.0
	var gigi := []
	while y < size.y + 20.0:
		var h := acak.randf_range(16.0, 46.0)
		# lengkung pelan ditambah gigi sayatan yang menunjuk ke kanan bawah
		var dasar := lebar + 34.0 * sin(y * 0.0042 + 0.6) - 0.05 * y
		var ujung := acak.randf_range(14.0, 120.0) if acak.randf() < 0.6 else acak.randf_range(4.0, 22.0)
		titik.append(Vector2(dasar, y))
		titik.append(Vector2(dasar + ujung, y + h * 0.42))
		gigi.append([dasar + ujung, y + h * 0.42])
		y += h
	titik.append(Vector2(lebar * 0.9, y + 4.0))
	titik.append(Vector2(-20, y + 4.0))
	Cetak.isi(self, titik, tinta)
	Cetak.mulai(self)
	# serpihan yang terlepas di ujung gigi
	for g in gigi:
		if acak.randf() < 0.5:
			var a := Vector2(g[0] + acak.randf_range(10.0, 60.0), g[1] + acak.randf_range(-3.0, 3.0))
			Cetak.gores(self, a, a + Vector2(acak.randf_range(18.0, 90.0), acak.randf_range(1.0, 7.0)), acak.randf_range(2.0, 5.0), tinta, 0.2)
	# bekas pahat tipis di dalam tinta, supaya bidang besarnya tidak kosong
	var bekas := Color(Cetak.terang(), 0.055)
	for i in 34:
		var p := Vector2(acak.randf_range(10.0, lebar - 160.0), acak.randf_range(0.0, size.y))
		Cetak.gores(self, p, p + Vector2(acak.randf_range(40.0, 150.0), acak.randf_range(2.0, 10.0)), acak.randf_range(1.5, 3.5), bekas)
	Cetak.selesai()
