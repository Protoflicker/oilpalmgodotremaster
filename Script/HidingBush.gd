extends Area3D
class_name HidingBush
## Semak persembunyian. Satu tombol untuk masuk, tombol yang sama untuk keluar. Jongkok di dalamnya
## juga menyembunyikan pemain.

var _pemain: Player = null


func _ready() -> void:
	add_to_group("hiding_bush")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		_pemain = body
		_pemain.set_in_bush(true)


func _on_body_exited(body: Node3D) -> void:
	if body == _pemain:
		_pemain.set_in_bush(false)
		_pemain = null


## Dipanggil PlayerController sesudah pemain keluar.
func ditinggalkan() -> void:
	pass
