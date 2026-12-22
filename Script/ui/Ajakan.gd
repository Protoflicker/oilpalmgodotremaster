@tool
class_name Ajakan
extends Control
## Ajakan di bawah bidikan: nama tombol di atas kertas kecil, lalu kalimatnya.

var teks: String = "Potong tandan"
var tombol: String = "E"

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func atur(t: String, k: String) -> void:
	if t != teks or k != tombol:
		teks = t
		tombol = k
		queue_redraw()

func _draw() -> void:
	var u := 28
	var w := Cetak.lebar_teks(Cetak.TEKS, teks, u)
	var wk := 0.0
	if tombol != "":
		wk = maxf(Cetak.lebar_teks(Cetak.TEBAL, tombol, 26) + 24.0, 44.0)
	var total := w + wk + (62.0 if wk > 0.0 else 44.0)
	var r := Rect2(Vector2(size.x * 0.5 - total * 0.5, 4), Vector2(total, 54))
	Cetak.papan(self, r, Cetak.tinta(0.9), hash(teks) % 89, 2.8, 0.0)
	var x := r.position.x + 22.0
	if wk > 0.0:
		var rk := Rect2(r.position + Vector2(10, 7), Vector2(wk, 40))
		Cetak.isi(self, Cetak.tepi(rk, 7, 1.8), Cetak.kertas())
		Cetak.tulis(self, Cetak.TEBAL, Vector2(rk.position.x, rk.position.y + 30), tombol, 26, Cetak.tinta(), HORIZONTAL_ALIGNMENT_CENTER, wk)
		x = rk.end.x + 18.0
	Cetak.tulis(self, Cetak.TEKS, Vector2(x, r.position.y + 37), teks, u, Cetak.terang())
