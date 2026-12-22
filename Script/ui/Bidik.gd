@tool
class_name Bidik
extends Control
## Bidikan: satu titik sayatan. Saat ketapel dipegang, empat baji menandai lebar tembakan.

var ketapel: bool = false:
	set(v):
		if v != ketapel:
			ketapel = v
			queue_redraw()
var sasaran: bool = false:
	set(v):
		if v != sasaran:
			sasaran = v
			queue_redraw()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _wajik(c: Vector2, r: float, warna: Color) -> void:
	Cetak.isi(self, PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.8, 0), c + Vector2(0, r), c + Vector2(-r * 0.8, 0)]), warna)

func _draw() -> void:
	var c := size * 0.5
	var tinta := Cetak.tinta()
	var terang := Cetak.terang()
	_wajik(c, 9.0 if sasaran else 7.0, tinta)
	_wajik(c, 6.0 if sasaran else 4.0, Cetak.KUNING if sasaran else terang)
	if ketapel:
		for i in 4:
			var d := Vector2.from_angle(PI * 0.25 + i * PI * 0.5)
			Cetak.gores(self, c + d * 17.0, c + d * 40.0, 10.0, tinta, 0.75)
			Cetak.gores(self, c + d * 19.0, c + d * 37.0, 6.0, terang, 0.75)
