@tool
class_name Ajakan
extends Control
## Satu baris di bawah bidikan: nama tombol di atas kertas kecil, lalu apa yang terjadi.
## Selalu menyebut tombol yang sedang terpasang. Kalau tidak bisa dikerjakan, papannya merah atau
## bergoyang saat tombolnya tetap ditekan.

var teks: String = "Potong tandan"
var tombol: String = "E"
var tahan: bool = false                # tombolnya ditahan, bukan ditekan sekali
var peringatan: bool = false
var _goyang := 0.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func atur(t: String, k: String, h: bool = false, p: bool = false) -> void:
	if t != teks or k != tombol or h != tahan or p != peringatan:
		teks = t
		tombol = k
		tahan = h
		peringatan = p
		queue_redraw()

func tolak() -> void:
	_goyang = 1.0

func _process(delta: float) -> void:
	if _goyang > 0.0:
		_goyang = maxf(_goyang - delta * 3.6, 0.0)
		queue_redraw()

func _draw() -> void:
	var u := 28
	var w := Cetak.lebar_teks(Cetak.TEKS, teks, u)
	var wk := 0.0
	if tombol != "":
		wk = maxf(Cetak.lebar_teks(Cetak.TEBAL, tombol, 26) + 24.0, 44.0)
	var total := w + wk + (62.0 if wk > 0.0 else 44.0)
	var geser := sin(_goyang * 26.0) * 13.0 * _goyang
	var r := Rect2(Vector2(size.x * 0.5 - total * 0.5 + geser, 4), Vector2(total, 54))
	Cetak.papan(self, r, Cetak.MERAH if peringatan else Cetak.tinta(0.9), hash(teks) % 89, 2.8, 0.0)
	var x := r.position.x + 22.0
	if wk > 0.0:
		var rk := Rect2(r.position + Vector2(10, 7), Vector2(wk, 40))
		Cetak.isi(self, Cetak.tepi(rk, 7, 1.8), Cetak.kertas())
		Cetak.tulis(self, Cetak.TEBAL, Vector2(rk.position.x, rk.position.y + (27 if tahan else 30)), tombol, 26, Cetak.tinta(), HORIZONTAL_ALIGNMENT_CENTER, wk)
		if tahan:
			# garis di bawah huruf: tombol ini ditahan
			Cetak.gores(self, rk.position + Vector2(7, 34), rk.position + Vector2(wk - 7, 34), 5.0, Cetak.tinta())
		x = rk.end.x + 18.0
	Cetak.tulis(self, Cetak.TEKS, Vector2(x, r.position.y + 37), teks, u, Cetak.terang())
