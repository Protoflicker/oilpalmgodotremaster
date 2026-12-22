extends CanvasLayer
## Transisi (Autoload): tinta menutup layar, scene diganti, lalu tinta terangkat.
## Dipakai semua menu dan GameState, jadi tidak ada layar yang berganti mendadak.

const TUTUP := 0.34
const BUKA := 0.46

var _tirai: ColorRect
var _mat: ShaderMaterial
var _sibuk := false

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://Art/transisi.gdshader")
	_tirai = ColorRect.new()
	_tirai.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tirai.material = _mat
	_tirai.mouse_filter = Control.MOUSE_FILTER_STOP
	_tirai.visible = false
	add_child(_tirai)

func ganti(path: String) -> void:
	if _sibuk:
		return
	_sibuk = true
	_mat.set_shader_parameter("warna", Cetak.tinta())
	_mat.set_shader_parameter("layar", _tirai.get_viewport_rect().size)
	_mat.set_shader_parameter("balik", 0.0)
	_mat.set_shader_parameter("tutup", 0.0)
	_tirai.visible = true
	var tw := create_tween()
	tw.tween_method(_atur, 0.0, 1.0, TUTUP).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
	# beri waktu scene baru membangun dunianya sebelum layar dibuka
	for i in 6:
		await get_tree().process_frame
	_mat.set_shader_parameter("balik", 1.0)
	tw = create_tween()
	tw.tween_method(_atur, 1.0, 0.0, BUKA).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tw.finished
	_tirai.visible = false
	_sibuk = false

func _atur(v: float) -> void:
	_mat.set_shader_parameter("tutup", v)
