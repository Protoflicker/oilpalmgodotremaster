@tool
class_name JamRonde
extends Control
## Sisa waktu di tengah atas. Setengah menit terakhir papannya dicetak merah.

var sisa: float = 280.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func atur(detik: float) -> void:
	sisa = maxf(detik, 0.0)
	queue_redraw()

func _draw() -> void:
	var genting := sisa <= 30.0
	var teks := "%02d:%02d" % [int(sisa) / 60, int(sisa) % 60]
	var w := Cetak.lebar_angka(teks, 46)
	var r := Rect2(Vector2(size.x * 0.5 - w * 0.5 - 24, 0), Vector2(w + 48, 66))
	Cetak.papan(self, r, Cetak.MERAH if genting else Cetak.tinta(), int(sisa) if genting else 11, 3.0, 0.55)
	Cetak.angka(self, Vector2(r.position.x + 24, 49), teks, 46, Cetak.terang())
