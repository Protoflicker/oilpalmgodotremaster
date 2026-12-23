class_name Pengumuman
extends Control
## Papan besar di tengah atas untuk kejadian yang mengubah jalannya level: kuota terpenuhi, penjaga
## mulai ronda, hujan deras, truk pindah. Masuk dari atas, diam sebentar, lalu pergi.

var judul: String = ""
var teks: String = ""
var kertas: bool = false
var _umur := 99.0
var _lama := 5.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

## baik: kabar baik memakai kertas, kabar buruk memakai papan merah.
func umumkan(j: String, t: String, baik: bool, lama: float = 5.5) -> void:
	judul = j
	teks = t
	kertas = baik
	_lama = lama
	_umur = 0.0
	visible = true
	queue_redraw()

func sedang_tampil() -> bool:
	return visible

func _process(delta: float) -> void:
	if not visible or get_tree().paused:
		return
	_umur += delta
	if _umur > _lama:
		visible = false
	queue_redraw()

func _draw() -> void:
	var masuk := smoothstep(0.0, 0.22, _umur) * (1.0 - smoothstep(_lama - 0.3, _lama, _umur))
	var alas := Cetak.kertas() if kertas else Cetak.MERAH
	var huruf := Cetak.tinta() if kertas else Cetak.terang()
	var uj := 62
	var ut := 28
	var w := maxf(Cetak.lebar_teks(Cetak.TEBAL, judul, uj), Cetak.lebar_teks(Cetak.TEKS, teks, ut)) + 90.0
	var r := Rect2(-w * 0.5, 0.0, w, 138.0)
	draw_set_transform(Vector2(size.x * 0.5, -40.0 * (1.0 - masuk)), -0.012, Vector2(1.0, maxf(masuk, 0.02)))
	Cetak.papan(self, r, alas, hash(judul) % 97, 4.0, 0.6 if masuk > 0.95 else 0.0)
	Cetak.tulis(self, Cetak.TEBAL, Vector2(r.position.x, 72), judul, uj, huruf, HORIZONTAL_ALIGNMENT_CENTER, w)
	Cetak.tulis(self, Cetak.TEKS, Vector2(r.position.x, 114), teks, ut, huruf, HORIZONTAL_ALIGNMENT_CENTER, w)
	draw_set_transform(Vector2.ZERO)
