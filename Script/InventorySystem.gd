extends Node
class_name InventorySystem
## Berat buah matang yang sudah masuk ke bak truk. Dibaca kuota, nota, dan layar akhir.

var delivered_ripe_kg: int = 0

signal permanent_inventory_updated(delivered_ripe_kg: int)

func _ready() -> void:
	add_to_group("inventory_system")

func add_delivered_ripe_kg(berat: int) -> void:
	delivered_ripe_kg += berat
	permanent_inventory_updated.emit(delivered_ripe_kg)

func get_delivered_ripe_kg() -> int:
	return delivered_ripe_kg
