class_name TombolCukil
extends Button
## Tombol menu. Diam: huruf saja. Disorot atau dipilih dengan keyboard: terang dan gelapnya
## bertukar, seperti cetakan yang dibalik. Tepi papannya bergerak pelan selama disorot.
## Huruf dan jarak dasarnya ada di Art/tema.tres.

@export var di_kertas: bool = false            # true: tombol berada di atas kertas (huruf tinta)
@export var berpapan: bool = false             # true: papannya selalu terlihat

var _alas: Papan = null
var _waktu := 0.0

func _ready() -> void:
	_alas = Papan.new()
	_alas.show_behind_parent = true
	_alas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_alas.benih = hash(name) % 997
	add_child(_alas, false, Node.INTERNAL_MODE_BACK)
	mouse_entered.connect(_kursor_masuk)
	perbarui()

func _kursor_masuk() -> void:
	if not disabled and focus_mode != Control.FOCUS_NONE:
		grab_focus()

func _notification(apa: int) -> void:
	match apa:
		NOTIFICATION_FOCUS_ENTER, NOTIFICATION_FOCUS_EXIT, NOTIFICATION_MOUSE_ENTER, NOTIFICATION_MOUSE_EXIT, NOTIFICATION_VISIBILITY_CHANGED:
			perbarui()

func _disorot() -> bool:
	return not disabled and (has_focus() or is_hovered())

func perbarui() -> void:
	if _alas == null:
		return
	var sorot := _disorot()
	_alas.visible = sorot or berpapan
	if di_kertas:
		_alas.jenis = Papan.Jenis.TINTA if sorot else Papan.Jenis.TINTA_MUDA
	else:
		_alas.jenis = Papan.Jenis.KERTAS
	_alas.rapat = 0.55 if sorot else 0.0
	_alas.queue_redraw()
	# huruf selalu berlawanan dengan apa yang ada di belakangnya
	var huruf := Cetak.terang() if di_kertas == _alas.visible else Cetak.tinta()
	for w in ["font_color", "font_hover_color", "font_focus_color", "font_hover_pressed_color", "font_pressed_color"]:
		add_theme_color_override(w, huruf)
	add_theme_color_override("font_disabled_color", Color(huruf, 0.4))

func _process(delta: float) -> void:
	if not _disorot() or not is_visible_in_tree():
		return
	_waktu += delta
	if _waktu > 0.16:
		_waktu = 0.0
		_alas.benih += 1
