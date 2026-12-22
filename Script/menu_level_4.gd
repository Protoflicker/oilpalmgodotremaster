extends Control
## Tombol TENGAH = MASUK Level 4 (terkunci sampai Level 4 terbuka).
## Level 4 adalah level terakhir, jadi tidak ada tombol NEXT. KIRI = Back ke Level 3.

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().paused = false
	_update_locks()

func _update_locks() -> void:
	var enter_btn := get_node_or_null("NextLevelButton") as Button
	if enter_btn:
		var unlocked := GameState.is_unlocked(4)
		enter_btn.disabled = not unlocked
		enter_btn.text = Loc.t("enter") if unlocked else Loc.t("locked")

func _on_enter_pressed() -> void:
	if GameState.is_unlocked(4):
		get_tree().change_scene_to_file("res://Scene/Level4.tscn")

func _on_backmenu_pressed() -> void:
	get_tree().change_scene_to_file("res://Script/MenuLevel3.tscn")
