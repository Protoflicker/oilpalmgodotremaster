extends Control
## Menu utama. Gambarnya adegan 3D (LatarMenu.gd); tulisannya komponen cukil di Script/ui/.
## Permainan utamanya rumah mandor (Script/jelajah); empat kebun berjatah ada di "Kerja malam".

@onready var daftar: Control = $Daftar
@onready var pengaturan: Control = $Pengaturan

var _tanya: VBoxContainer = null       # "mulai dari awal?" menggantikan daftarnya sebentar

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().paused = false
	pengaturan.visible = false
	pengaturan.connect("ditutup", _on_pengaturan_ditutup)
	Loc.language_changed.connect(_apply_localization)
	_apply_localization()
	_cetak_ulang()
	%ContinueButton.visible = Jelajah.ada_simpanan()
	_fokus_awal()

func _fokus_awal() -> void:
	if %ContinueButton.visible:
		%ContinueButton.grab_focus()
	else:
		%StartButton.grab_focus()

## Tinta menu baru dipasang oleh LatarMenu, jadi warnanya disegarkan sekali di sini.
func _cetak_ulang() -> void:
	for n in find_children("*", "Control", true, false):
		if n is TombolCukil:
			(n as TombolCukil).perbarui()
		(n as Control).queue_redraw()

func _apply_localization(_lang: String = "") -> void:
	%ContinueButton.text = Cerita.t("lanjut") % Jelajah.malam_simpanan()
	%StartButton.text = Cerita.t("mulai_baru")
	%NightButton.text = Cerita.t("kerja_malam")
	%OptionButton.text = Loc.t("settings")
	%QuitButton.text = Loc.t("quit")

func _on_continue_button_pressed() -> void:
	Jelajah.masuk(false)

func _on_start_button_pressed() -> void:
	if Jelajah.ada_simpanan():
		_tanyakan()
	else:
		Jelajah.masuk(true)

func _on_night_button_pressed() -> void:
	GameState.go_to_level_list()

## Simpanan lama hilang kalau mulai baru, jadi ditanyakan dulu.
func _tanyakan() -> void:
	daftar.visible = false
	_tanya = VBoxContainer.new()
	add_child(_tanya)
	_tanya.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_tanya.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_tanya.offset_left = 54.0
	_tanya.offset_right = 900.0
	_tanya.offset_top = daftar.offset_top
	_tanya.offset_bottom = daftar.offset_bottom
	_tanya.alignment = BoxContainer.ALIGNMENT_END
	_tanya.add_theme_constant_override("separation", 10)
	var l := LabelPapan.new()
	l.text = Cerita.t("hapus_tanya")
	l.add_theme_font_size_override("font_size", 36)
	l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var alas := MarginContainer.new()
	alas.add_theme_constant_override("margin_left", 22)
	alas.add_theme_constant_override("margin_bottom", 18)
	alas.add_child(l)
	_tanya.add_child(alas)
	for d: Array in [["ya_baru", func() -> void: Jelajah.masuk(true)], ["batal", _batal_tanya]]:
		var b := TombolCukil.new()
		b.text = Cerita.t(d[0])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		b.add_theme_font_size_override("font_size", 56)
		b.pressed.connect(d[1])
		_tanya.add_child(b)
		if d[0] == "batal":
			b.grab_focus()

func _batal_tanya() -> void:
	if _tanya:
		_tanya.queue_free()
		_tanya = null
	daftar.visible = true
	%StartButton.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if _tanya and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_batal_tanya()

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
