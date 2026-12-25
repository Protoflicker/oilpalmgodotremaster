extends Node
## GameState (Autoload): pindah layar, dan apa yang harus diingat di antara dua adegan.

const MENU_SCENE := "res://Scene/Menu.tscn"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS     # pergantian adegan tetap jalan saat dijeda


func go_to_menu() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	Transisi.ganti(MENU_SCENE)
