extends Control
## Panel pengaturan: volume, mouse, lebar pandangan, pilihan gerak, bahasa, dan tombol kontrol.
## Satu scene untuk tiga tempat: di atas menu utama, di dalam menu jeda (HudJelajah), dan
## bila dijalankan sendiri. Pemakainya mendengarkan sinyal ditutup.

signal ditutup

@onready var geser := {
	"master": %MasterSlider as HSlider,
	"music": %MusicSlider as HSlider,
	"sfx": %SfxSlider as HSlider,
	"sensitivity": %SensSlider as HSlider,
	"fov": %FovSlider as HSlider,
}
# kotak centang -> nama pengaturan
@onready var centang := {
	"invert_y": %InvertCheck as CheckBox,
	"crouch_toggle": %CrouchCheck as CheckBox,
	"sprint_toggle": %SprintCheck as CheckBox,
	"camera_bob": %BobCheck as CheckBox,
}

var listening_action: String = ""
var rebind_buttons: Dictionary = {}
var rebind_labels: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_isi_dari_pengaturan()
	(geser["master"] as HSlider).value_changed.connect(func(v: float) -> void: Settings.set_master(v); _segarkan())
	(geser["music"] as HSlider).value_changed.connect(func(v: float) -> void: Settings.set_music(v); _segarkan())
	(geser["sfx"] as HSlider).value_changed.connect(func(v: float) -> void: Settings.set_sfx(v); _segarkan())
	(geser["sensitivity"] as HSlider).value_changed.connect(func(v: float) -> void: Settings.set_sensitivity(v); _segarkan())
	(geser["fov"] as HSlider).value_changed.connect(func(v: float) -> void: Settings.set_fov(v); _segarkan())
	(%FullscreenCheck as CheckBox).toggled.connect(Settings.set_fullscreen)
	for nama: String in centang:
		(centang[nama] as CheckBox).toggled.connect(func(v: bool) -> void: Settings.set_pilihan(nama, v))
	(%ResetButton as Button).pressed.connect(_on_reset)
	(%BackButton as Button).pressed.connect(_on_back_pressed)
	(%LangID as Button).pressed.connect(Loc.set_language.bind("id"))
	(%LangEN as Button).pressed.connect(Loc.set_language.bind("en"))

	_buat_daftar_tombol()
	Loc.language_changed.connect(_apply_localization)
	_apply_localization()

	if get_tree().current_scene == self:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		get_tree().paused = false
		buka()

func _isi_dari_pengaturan() -> void:
	(geser["master"] as HSlider).set_value_no_signal(Settings.master_volume)
	(geser["music"] as HSlider).set_value_no_signal(Settings.music_volume)
	(geser["sfx"] as HSlider).set_value_no_signal(Settings.sfx_volume)
	(geser["sensitivity"] as HSlider).set_value_no_signal(Settings.mouse_sensitivity)
	(geser["fov"] as HSlider).set_value_no_signal(Settings.fov)
	(%FullscreenCheck as CheckBox).set_pressed_no_signal(Settings.fullscreen)
	for nama: String in centang:
		(centang[nama] as CheckBox).set_pressed_no_signal(bool(Settings.get(nama)))
	for n: Control in geser.values() + centang.values() + [%FullscreenCheck]:
		n.queue_redraw()

## Dipanggil pemakainya setiap kali panel ditampilkan.
func buka() -> void:
	listening_action = ""
	_segarkan()
	(%BackButton as Button).grab_focus()

# ===================== TOMBOL KONTROL =====================
func _buat_daftar_tombol() -> void:
	for action in Settings.REBINDABLE:
		var baris := HBoxContainer.new()
		baris.custom_minimum_size.y = 47.0
		var nama := Label.new()
		nama.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nama.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		nama.add_theme_color_override("font_color", Color(0.05, 0.05, 0.07))
		baris.add_child(nama)
		var tombol := TombolCukil.new()
		tombol.name = "Ganti_" + action
		tombol.di_kertas = true
		tombol.berpapan = true
		tombol.custom_minimum_size = Vector2(196, 40)
		tombol.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tombol.add_theme_font_override("font", Cetak.TEKS)
		tombol.add_theme_font_size_override("font_size", 24)
		tombol.pressed.connect(_on_rebind_pressed.bind(action))
		baris.add_child(tombol)
		%ControlsList.add_child(baris)
		rebind_buttons[action] = tombol
		rebind_labels[action] = nama

func _on_rebind_pressed(action: String) -> void:
	listening_action = action
	_segarkan()

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if listening_action != "" and event is InputEventKey and event.pressed and not event.echo:
		var k := event as InputEventKey
		if k.keycode != KEY_ESCAPE:
			Settings.set_keybind(listening_action, k.physical_keycode if k.physical_keycode != 0 else k.keycode)
		listening_action = ""
		_segarkan()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel") and get_tree().current_scene is not Node3D:
		_on_back_pressed()             # di dalam permainan, Esc sudah diurus HudJelajah
		get_viewport().set_input_as_handled()

# ===================== LAINNYA =====================
func _on_reset() -> void:
	Settings.reset_semua()
	_isi_dari_pengaturan()
	_segarkan()

func _apply_localization(_lang: String = "") -> void:
	for pasangan in [["Title", "settings"], ["ControlsTitle", "controls_title"], ["LangLabel", "language"],
			["FullscreenCheck", "fullscreen"], ["ResetButton", "reset"], ["BackButton", "back"],
			["MasterLabel", "master"], ["MusicLabel", "music"], ["SfxLabel", "sfx"], ["SensLabel", "sensitivity"], ["FovLabel", "fov"],
			["InvertCheck", "invert_y"], ["CrouchCheck", "crouch_toggle"], ["SprintCheck", "sprint_toggle"], ["BobCheck", "camera_bob"]]:
		get_node("%" + pasangan[0]).set("text", Loc.t(pasangan[1]))
	for action in rebind_labels:
		(rebind_labels[action] as Label).text = Loc.t("act_" + action)
	for pilihan in [["LangID", "id"], ["LangEN", "en"]]:
		var tombol := get_node("%" + pilihan[0]) as TombolCukil
		tombol.berpapan = Loc.lang == pilihan[1]
		tombol.perbarui()
	_segarkan()

func _segarkan() -> void:
	(%MasterValue as Label).text = "%d%%" % roundi(Settings.master_volume * 100.0)
	(%MusicValue as Label).text = "%d%%" % roundi(Settings.music_volume * 100.0)
	(%SfxValue as Label).text = "%d%%" % roundi(Settings.sfx_volume * 100.0)
	(%SensValue as Label).text = "%d" % roundi(Settings.mouse_sensitivity * 1000.0)
	(%FovValue as Label).text = "%d°" % roundi(Settings.fov)
	for action in rebind_buttons:
		(rebind_buttons[action] as Button).text = Loc.t("press_key") if action == listening_action else Settings.key_name_for(action)

func _on_back_pressed() -> void:
	listening_action = ""
	if get_tree().current_scene == self:
		get_tree().change_scene_to_file("res://Scene/Menu.tscn")
	else:
		ditutup.emit()
