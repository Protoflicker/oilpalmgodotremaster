@tool
class_name Papan
extends Control
## Bidang bertepi sayatan tangan untuk alas teks dan tombol. Digambar sekali, jadi murah.

enum Jenis { TINTA, KERTAS, MERAH, KUNING, TINTA_MUDA }

@export var jenis: Jenis = Jenis.TINTA:
	set(v):
		jenis = v
		queue_redraw()
@export var benih: int = 1:
	set(v):
		benih = v
		queue_redraw()
@export var kasar: float = 1.6
@export_range(0.0, 1.0) var rapat: float = 0.0
@export_range(0.0, 1.0) var pekat: float = 1.0
@export var lembaran: bool = false             # kertas dengan bayangan dan sisa sayatan

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func warna() -> Color:
	match jenis:
		Jenis.KERTAS:
			return Cetak.kertas(pekat)
		Jenis.MERAH:
			return Color(Cetak.MERAH, pekat)
		Jenis.KUNING:
			return Color(Cetak.KUNING, pekat)
		Jenis.TINTA_MUDA:
			return Cetak.tinta().lerp(Cetak.kertas(), 0.22)
		_:
			return Cetak.tinta(pekat)

func _draw() -> void:
	if size.x < 12.0 or size.y < 12.0:
		return
	var r := Rect2(Vector2.ZERO, size)
	if lembaran:
		Cetak.lembar(self, r, warna(), benih)
	else:
		Cetak.papan(self, r, warna(), benih, kasar, rapat)
