extends Control
## Menu utama. Gambarnya adegan 3D (LatarMenu.gd); tulisannya komponen cukil di Script/ui/.

@onready var daftar: Control = $Daftar
@onready var pengaturan: Control = $Pengaturan

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().paused = false
	pengaturan.visible = false
	pengaturan.connect("ditutup", _on_pengaturan_ditutup)
	Loc.language_changed.connect(_apply_localization)
	_apply_localization()
	_cetak_ulang()
	%StartButton.grab_focus()

## Tinta menu baru dipasang oleh LatarMenu, jadi warnanya disegarkan sekali di sini.
func _cetak_ulang() -> void:
	for n in find_children("*", "Control", true, false):
		if n is TombolCukil:
			(n as TombolCukil).perbarui()
		(n as Control).queue_redraw()

func _apply_localization(_lang: String = "") -> void:
	%StartButton.text = Loc.t("play")
	%OptionButton.text = Loc.t("settings")
	%QuitButton.text = Loc.t("quit")

func _on_start_button_pressed() -> void:
	# Mulai dari awal: uang kembali nol. Level yang sudah terbuka tetap terbuka.
	GameState.start_new_campaign()
	Transisi.ganti("res://Script/MenuLevel1.tscn")

func _on_option_button_pressed() -> void:
	daftar.visible = false
	pengaturan.visible = true
	pengaturan.call("buka")

func _on_pengaturan_ditutup() -> void:
	pengaturan.visible = false
	daftar.visible = true
	%OptionButton.grab_focus()

func _on_quit_button_pressed() -> void:
	get_tree().quit()
