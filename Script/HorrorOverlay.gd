extends CanvasLayer
class_name HorrorOverlay
## Lapisan di atas gambar 3D dan di bawah HUD (layer -1). Tepi layar meredup pelan ketika mandor
## mendekat, dan warnanya bergeser ke merah hanya selama ia mengejar. Saat tertangkap, gambar menjadi
## cetakan tiga warna lalu tertutup (lihat tangkap()). Kenangan memakai lapisan yang sama untuk
## melunturkan warnanya.

var rect: ColorRect
var mat: ShaderMaterial
var player: Node3D = null

const NEAR_DIST: float = 16.0

var cur_intensity: float = 0.0
var _kejar: float = 0.0
var _denyut: float = 0.0
var _tween: Tween = null
var _sorot: OmniLight3D = null
var _kuat_sorot: float = 1.0

func _ready() -> void:
	layer = -1
	add_to_group("horror_overlay")

	# BackBufferCopy agar hint_screen_texture terisi (penting di renderer GL Compatibility).
	var bb := BackBufferCopy.new()
	bb.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(bb)

	rect = ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)

	mat = ShaderMaterial.new()
	mat.shader = load("res://Scene/horror_overlay.gdshader")
	rect.material = mat
	add_child(rect)

	_find_player()

func _find_player() -> void:
	player = get_tree().get_first_node_in_group("player") as Node3D

## Dipanggil saat pemain tertangkap: wajah penangkapnya tersorot dalam tiga tinta, dan tetap begitu
## di belakang layar kalah.
func tangkap() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_atur_cap(1.0)
	_atur_tutup(0.0)
	_sorot_wajah()

## Dipanggil penyerang tepat sebelum menangkap, bila warnanya terlalu gelap untuk cahaya biasa.
func atur_sorot(kuat: float) -> void:
	_kuat_sorot = kuat

## Cahaya pendek dari arah mata pemain: hanya yang tepat di depan muka yang tersayat terang.
func _sorot_wajah() -> void:
	var kamera := player.get_node_or_null("PlayerController/Camera3D") as Node3D if player else null
	if kamera == null:
		return
	_sorot = OmniLight3D.new()
	_sorot.light_energy = 2.2 * _kuat_sorot
	_sorot.omni_range = 2.7
	_sorot.position = Vector3(0.35 if _kuat_sorot <= 2.0 else 0.06, 0.25, 0.0)      # bulu gelap disorot lurus
	kamera.add_child(_sorot)
	_kuat_sorot = 1.0

## Kenangan: 0 warna biasa, 1 setengah luntur dan hangat.
func luntur(v: float) -> void:
	mat.set_shader_parameter("abu_abu", v)

func _atur_cap(v: float) -> void:
	mat.set_shader_parameter("cap", v)

## Dipakai layar akhir: tinta menutup sebagian dan berhenti di sana.
func redupkan(sampai: float) -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.tween_method(_atur_tutup, 0.0, sampai, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _atur_tutup(v: float) -> void:
	mat.set_shader_parameter("tutup", v)

func _process(delta: float) -> void:
	if not player or not is_instance_valid(player):
		_find_player()

	var target := 0.0
	var dikejar := false
	if player:
		var nearest := 99999.0
		for e in get_tree().get_nodes_in_group("penjaga"):
			if is_instance_valid(e) and (e as Node3D).visible:
				nearest = minf(nearest, player.global_position.distance_to((e as Node3D).global_position))
				if e.has_method("is_chasing") and e.is_chasing():
					dikejar = true
		if nearest < NEAR_DIST:
			target = clampf(1.0 - nearest / NEAR_DIST, 0.0, 1.0)
		if dikejar:
			target = maxf(target, 0.8)

	cur_intensity = lerpf(cur_intensity, target, clampf(delta * 3.0, 0.0, 1.0))
	_kejar = move_toward(_kejar, 1.0 if dikejar else 0.0, delta * (2.5 if dikejar else 0.7))
	# Detak jantung: dua denyut rapat lalu jeda, makin cepat makin dekat ancamannya.
	_denyut = fposmod(_denyut + delta * lerpf(0.9, 1.8, cur_intensity), 1.0)
	var detak := maxf(exp(-_denyut * 12.0), 0.7 * exp(-absf(_denyut - 0.24) * 14.0))
	mat.set_shader_parameter("intensity", cur_intensity)
	mat.set_shader_parameter("kejar", _kejar)
	mat.set_shader_parameter("detak", detak)
