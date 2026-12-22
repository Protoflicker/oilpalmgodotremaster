class_name CentangCukil
extends CheckBox
## Kotak centang formulir: bertepi kasar, dicentang dengan dua sayatan.

const SISI := 30.0

func _ready() -> void:
	toggled.connect(func(_v: bool) -> void: queue_redraw())
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	mouse_entered.connect(grab_focus)

func _draw() -> void:
	var tinta := Cetak.tinta()
	var r := Rect2(Vector2(3, (size.y - SISI) * 0.5), Vector2(SISI, SISI))
	Cetak.isi(self, Cetak.tepi(r.grow(3.0 if has_focus() else 0.0), 4, 1.6), tinta)
	Cetak.isi(self, Cetak.tepi(r.grow(-4.0), 9, 1.4), Cetak.kertas())
	if button_pressed:
		var c := r.get_center()
		Cetak.gores(self, c + Vector2(-10, -1), c + Vector2(-1, 11), 8.0, tinta)
		Cetak.gores(self, c + Vector2(-5, 10), c + Vector2(15, -17), 8.0, tinta)
