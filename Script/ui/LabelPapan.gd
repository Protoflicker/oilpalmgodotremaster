class_name LabelPapan
extends Label
## Label dengan papan tinta di belakangnya. Lebar papan mengikuti teks.

@export var jenis: Papan.Jenis = Papan.Jenis.TINTA
@export var ruang := Vector2(22, 9)
@export var benih: int = 3

var alas: Papan = null

func _ready() -> void:
	alas = Papan.new()
	alas.show_behind_parent = true
	alas.set_anchors_preset(Control.PRESET_FULL_RECT)
	alas.offset_left = -ruang.x
	alas.offset_right = ruang.x
	alas.offset_top = -ruang.y
	alas.offset_bottom = ruang.y
	alas.benih = benih
	add_child(alas)
	atur(jenis)

func atur(j: Papan.Jenis) -> void:
	jenis = j
	if alas:
		alas.jenis = j
		alas.pekat = 0.92 if j == Papan.Jenis.TINTA else 1.0
		alas.queue_redraw()
	add_theme_color_override("font_color", Cetak.terang() if j in [Papan.Jenis.TINTA, Papan.Jenis.MERAH] else Cetak.tinta())
