extends Area3D
class_name HidingBush
## Semak persembunyian. Satu tombol untuk masuk, tombol yang sama untuk keluar. Jongkok di dalamnya
## juga menyembunyikan pemain. Di sebagian semak ada ular: ia mendesis dulu, dan baru menggigit
## kalau pemain tidak keluar.

const ULAR: PackedScene = preload("res://3D Asset/Ular.gltf")
const WAKTU_KELUAR := 2.6

var berular: bool = false             # ditentukan sekali saat level mulai
var _pemain: Player = null
var _ular: Node3D = null
var _hitung := 0.0
var _diam := 0.0
var _selesai := false

func _ready() -> void:
	add_to_group("hiding_bush")
	berular = randf() < float(GameState.get_config().get("snake_chance", 0.0))
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

## Dipanggil InteractionSystem.
func masuk(p: Player) -> void:
	p.player_controller.masuk_semak(self)

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		_pemain = body
		_pemain.set_in_bush(true)

func _on_body_exited(body: Node3D) -> void:
	if body == _pemain:
		_pemain.set_in_bush(false)
		_pemain = null
		_usir()

func _process(delta: float) -> void:
	if not berular or _selesai or _pemain == null or _pemain.tertangkap:
		return
	# hanya yang bersembunyi (atau jongkok) di dalam yang mengganggu ularnya; lewat saja tidak apa-apa
	if _ular == null:
		# dan ditunggu sampai ia diam di tengah, supaya ularnya muncul di depannya
		_diam = _diam + delta if _pemain.is_hidden() and Vector2(_pemain.velocity.x, _pemain.velocity.z).length() < 0.4 else 0.0
		if _diam < 0.35:
			return
		_ular = _munculkan_ular(_pemain)
		_hitung = WAKTU_KELUAR
		Bunyi.ui("desis", -2.0)
		get_tree().call_group("ui_manager", "peringatkan", "snake_warn", WAKTU_KELUAR)
		return
	_hitung -= delta
	if _hitung <= 0.0:
		_selesai = true
		var korban := _pemain
		_sambar_muka(_ular, korban)
		korban.catch("ular", {})

## Pemain keluar dengan tombolnya. Itu sudah cukup, juga kalau ia berdiri di samping semaknya.
func ditinggalkan() -> void:
	_diam = 0.0
	_usir()

## Pemain keluar pada waktunya: ularnya ikut pergi, dan semak ini aman setelahnya.
func _usir() -> void:
	if _ular == null or _selesai or not _ular.is_inside_tree():
		return
	_selesai = true
	var ular := _ular
	_ular = null
	var arah := ular.global_transform.basis.x.normalized()
	var tw := create_tween()
	tw.tween_property(ular, "global_position", ular.global_position - arah * 1.6 - Vector3.UP * 0.4, 0.7)
	tw.tween_callback(ular.queue_free)
	get_tree().call_group("ui_manager", "peringatan_selesai", "snake_warn")

## Ular muncul di depan kaki pemain, menghadap kepadanya, selama masa peringatan.
func _munculkan_ular(p: Node3D) -> Node3D:
	var depan := -p.global_transform.basis.z
	depan.y = 0.0
	var ular := ULAR.instantiate() as Node3D
	ular.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(ular)
	var titik := p.global_position + depan.normalized() * 1.5
	ular.global_position = Vector3(titik.x, global_position.y + 0.55, titik.z)     # melingkar di antara pelepah, tudungnya di atasnya
	var ke := p.global_position - ular.global_position
	ular.global_rotation = Vector3(0.0, atan2(-ke.z, ke.x), 0.0)     # modelnya menghadap +X
	ular.scale = Vector3.ONE * 0.2
	# cahaya kecil di depan lehernya: bagian gambar yang harus terlihat, disayat paling terang
	var terang := OmniLight3D.new()
	terang.light_color = Color(1.0, 0.93, 0.74)
	terang.light_energy = 1.1
	terang.omni_range = 1.1
	terang.position = Vector3(0.55, 0.62, 0.0)
	ular.add_child(terang)
	var tw := create_tween()
	tw.tween_property(ular, "scale", Vector3.ONE * 1.2, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return ular

## Gigitan: kepala ular melesat ke depan mata. Pelepah semaknya disingkirkan selama gambar cetak,
## kalau tidak ularnya tenggelam di antara daun.
const KEPALA_ULAR := Vector3(0.06, 0.64, 0.0)
func _sambar_muka(ular: Node3D, korban: Player) -> void:
	for n in get_children():
		if n is Node3D and n != ular and not n is CollisionShape3D:
			(n as Node3D).visible = false
	# selalu dari depan, ke mana pun pemain sempat menoleh
	var depan := -korban.global_basis.z
	depan.y = 0.0
	depan = depan.normalized()
	ular.global_rotation = Vector3(0.0, atan2(depan.z, -depan.x), 0.0)
	var muka := korban.global_position + depan * 0.55 + Vector3.UP * 0.92
	ular.scale = Vector3.ONE * 1.5
	var tw := create_tween()
	tw.tween_property(ular, "global_position", muka - ular.global_basis * KEPALA_ULAR, 0.08)
	get_tree().call_group("horror_overlay", "atur_sorot", 1.6)
	korban.face_threat(muka, 1.02)
