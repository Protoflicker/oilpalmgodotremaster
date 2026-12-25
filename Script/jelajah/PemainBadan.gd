class_name PemainBadan
extends Player
## Badan pemain di permainan rumah mandor. Tidak ada keranjang; yang memperlambat adalah benda besar
## di tangan, sandal yang mengenai, dan jerat.

const LAPIS_PEMAIN := 1 | 2            # lapis 2 dibaca jebakan

func _ready() -> void:
	super()
	collision_layer = LAPIS_PEMAIN

func beban() -> float:
	return 0.0

func faktor_laju() -> float:
	return (player_controller as PemainJelajah).faktor_langkah()

func jatuhkan_muatan() -> void:
	(player_controller as PemainJelajah).taruh()
