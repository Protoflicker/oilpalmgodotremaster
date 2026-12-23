@tool
class_name PenunjukTruk
extends Control
## Di bawah jam: anak panah ke arah truk dan jaraknya, selalu ada supaya jalan pulang tidak perlu
## dihafal. Setelah kuota terpenuhi papannya berganti dari tinta ke kertas dan ajakannya jelas.

var jarak: int = 120
var arah: float = 0.0              # 0 = lurus ke depan, positif = ke kanan (radian)
var siap: bool = false             # kuota terpenuhi: truk menunggu

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func atur(j: int, a: float, s: bool = false) -> void:
	if j != jarak or s != siap or absf(angle_difference(a, arah)) > 0.03:
		siap = s
		jarak = j
		arah = a
		queue_redraw()

func _draw() -> void:
	var teks: String = "Truk 120 m" if Engine.is_editor_hint() else Loc.t("truck_ready" if siap else "truck_at") % jarak
	var u := 28 if siap else 24
	var w := Cetak.lebar_teks(Cetak.TEKS, teks, u)
	var t := 52.0 if siap else 44.0
	var r := Rect2(Vector2(size.x * 0.5 - (w + 84) * 0.5, 4), Vector2(w + 84, t))
	Cetak.papan(self, r, Cetak.kertas() if siap else Cetak.tinta(0.86), 17, 2.6, 0.0)
	var warna := Cetak.tinta() if siap else Cetak.terang()
	Cetak.panah(self, r.position + Vector2(33, t * 0.5), 34.0 if siap else 28.0, arah, warna)
	Cetak.tulis(self, Cetak.TEKS, r.position + Vector2(62, t * 0.5 + u * 0.36), teks, u, warna)
