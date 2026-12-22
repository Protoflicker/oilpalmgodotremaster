class_name GeserCukil
extends HSlider
## Penggeser: sederet sayatan miring. Yang sudah terlewati disayat penuh, sisanya hanya bekas.

@export var di_kertas: bool = true
const JARAK := 13.0

func _ready() -> void:
	value_changed.connect(func(_v: float) -> void: queue_redraw())
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	mouse_entered.connect(grab_focus)

func _draw() -> void:
	var warna := Cetak.tinta() if di_kertas else Cetak.terang()
	var r := (value - min_value) / maxf(max_value - min_value, 0.0001)
	var n := int(size.x / JARAK)
	var y := size.y * 0.5
	Cetak.mulai(self)
	for i in n:
		var x := (i + 0.5) * size.x / n
		var isi := (i + 0.5) / n <= r
		var h := 11.0 if isi else 5.0
		Cetak.gores(self, Vector2(x + h * 0.32, y - h), Vector2(x - h * 0.32, y + h), 7.5 if isi else 3.0, warna if isi else Color(warna, 0.45))
	Cetak.selesai()
	var gx := clampf(r * size.x, 8.0, size.x - 8.0)
	var b := 1.35 if has_focus() else 1.0
	Cetak.isi(self, PackedVector2Array([Vector2(gx, y - 17 * b), Vector2(gx + 9 * b, y - 6 * b), Vector2(gx + 5 * b, y + 16 * b), Vector2(gx - 6 * b, y + 15 * b), Vector2(gx - 9 * b, y - 7 * b)]), warna)
	if has_focus():
		Cetak.isi(self, PackedVector2Array([Vector2(gx, y - 8), Vector2(gx + 4, y), Vector2(gx, y + 9), Vector2(gx - 4, y)]), Cetak.kertas() if di_kertas else Cetak.tinta())
