class_name DindingBengkel
extends Control
## Latar layar pilih level: dinding papan bengkel cukil pada malam hari, tali jemuran, dan bohlam.
## Celah papannya berwarna langit dari level yang sedang dipilih.

var geser: float = 0.0:                 # ikut bergeser sedikit saat cetakan digulir
	set(v):
		if absf(v - geser) > 0.002:
			geser = v
			queue_redraw()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var p := Cetak.cetakan()
	var tinta := Cetak.tinta()
	var langit: Color = p["haze"]
	draw_rect(Rect2(Vector2.ZERO, size), langit.lerp(tinta, 0.18))
	var acak := RandomNumberGenerator.new()
	acak.seed = 606
	var x := -260.0 - geser * 60.0
	while x < size.x + 40.0:
		var w := acak.randf_range(116.0, 208.0)
		var papan := tinta.lerp(langit, acak.randf_range(0.02, 0.10))
		var c1 := acak.randf_range(3.0, 11.0)
		var c2 := acak.randf_range(3.0, 11.0)
		var titik := PackedVector2Array([Vector2(x, -4)])
		titik.append(Vector2(x + w - c1, -4))
		titik.append(Vector2(x + w - (c1 + c2) * 0.35, size.y * acak.randf_range(0.3, 0.7)))
		titik.append(Vector2(x + w - c2, size.y + 4))
		titik.append(Vector2(x, size.y + 4))
		Cetak.isi(self, titik, papan)
		Cetak.mulai(self)
		for i in 13:
			var a := Vector2(x + acak.randf_range(8.0, w - 16.0), acak.randf_range(-60.0, size.y))
			Cetak.gores(self, a, a + Vector2(acak.randf_range(-4.0, 4.0), acak.randf_range(60.0, 300.0)), acak.randf_range(1.5, 4.0), papan.lerp(langit, 0.22))
		Cetak.selesai()
		x += w
	# bohlam di atas tali
	var b := Vector2(size.x * 0.5, 22.0)
	Cetak.sinar(self, b, 24.0, 330.0, 44, Color(Cetak.KUNING, 0.30), 8, 13.0)
	Cetak.sinar(self, b, 20.0, 130.0, 26, Cetak.KUNING, 5, 8.0)
	Cetak.isi(self, PackedVector2Array([b + Vector2(-12, -8), b + Vector2(-7, -40), b + Vector2(7, -40), b + Vector2(12, -8), b + Vector2(9, 13), b + Vector2(-9, 13)]), Color("fff0c8"))
	# tali
	var tali := PackedVector2Array()
	for i in 41:
		var t := i / 40.0
		tali.append(Vector2(size.x * t, 106.0 + 26.0 * (1.0 - pow(absf(t * 2.0 - 1.0), 2.0))))
	draw_polyline(tali, tinta, 9.0, true)
	draw_polyline(tali, Color(0.72, 0.60, 0.38), 4.5, true)
