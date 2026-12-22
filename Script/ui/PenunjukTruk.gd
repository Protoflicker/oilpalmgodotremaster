@tool
class_name PenunjukTruk
extends Control
## Muncul setelah kuota terpenuhi: anak panah yang berputar ke arah truk dan jaraknya.

var jarak: int = 120
var arah: float = 0.0              # 0 = lurus ke depan, positif = ke kanan (radian)

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func atur(j: int, a: float) -> void:
	if j != jarak or absf(angle_difference(a, arah)) > 0.03:
		jarak = j
		arah = a
		queue_redraw()

func _draw() -> void:
	var teks: String = "Truk 120 m" if Engine.is_editor_hint() else Loc.t("extraction_hint") % jarak
	var w := Cetak.lebar_teks(Cetak.TEKS, teks, 30)
	var r := Rect2(Vector2(size.x * 0.5 - (w + 92) * 0.5, 4), Vector2(w + 92, 52))
	Cetak.papan(self, r, Cetak.kertas(), 17, 2.6, 0.0)
	Cetak.panah(self, r.position + Vector2(36, 26), 36.0, arah, Cetak.tinta())
	Cetak.tulis(self, Cetak.TEKS, r.position + Vector2(68, 37), teks, 30, Cetak.tinta())
