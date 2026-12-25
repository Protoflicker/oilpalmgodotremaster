class_name PemainBadan
extends Player
## Badan pemain di kebun. Yang memperlambat: benda besar di tangan, sandal yang mengenai, jerat, dan air.

const LAPIS_PEMAIN := 1 | 2            # lapis 2 dibaca jebakan


func _ready() -> void:
	super()
	collision_layer = LAPIS_PEMAIN


func faktor_laju() -> float:
	return super() * (player_controller as PemainJelajah).faktor_langkah()
