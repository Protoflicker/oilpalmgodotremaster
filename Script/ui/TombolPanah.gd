class_name TombolPanah
extends Button
## Panah kiri/kanan untuk menggeser cetakan.

@export var ke_kanan: bool = true

func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)

func _draw() -> void:
	if disabled:
		return
	var sorot := is_hovered()
	Cetak.papan(self, Rect2(Vector2.ZERO, size), Cetak.kertas() if sorot else Cetak.tinta(), 5 if ke_kanan else 6, 3.0, 0.5)
	Cetak.panah(self, size * 0.5, 50.0, PI * 0.5 if ke_kanan else -PI * 0.5, Cetak.tinta() if sorot else Cetak.terang())
