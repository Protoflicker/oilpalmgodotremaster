extends Node3D
class_name PalmTree
## Pohon sawit yang bisa dipanen (batangnya bercincin cat putih). Menaruh tandan masak dan mentah di
## ketiak pelepah, dan mengganti model rinci dengan model ringan bila pemain jauh.

@export var fruit_scene: PackedScene
@export var tree_model_low: PackedScene
## Jumlah tandan masak dan mentah (batas bawah, batas atas). Diisi GameModeManager menurut level.
@export var jumlah_masak := Vector2i(2, 4)
@export var jumlah_mentah := Vector2i(1, 3)

const JARAK_RINCI := 30.0
const JARAK_BUAH := 52.0               # lebih jauh dari ini tandannya tidak terlihat
const JARAK_BUAH_RINCI := 20.0
const SELANG := 0.2

var all_fruits: Array[Fruit] = []
var player_node: Node3D = null

var _rinci: Node3D = null
var _ringan: Node3D = null
var _waktu := 0.0
var _tampak_buah := true

func _ready() -> void:
	add_to_group("tree")
	($StaticBody3D as Node).add_to_group("batang")
	for c in get_children():
		if c is MeshInstance3D or (c is Node3D and String(c.name).begins_with("3d model")):
			_rinci = c as Node3D
			break
	_waktu = randf() * SELANG

func _tumbuhkan_buah() -> void:
	var titik := $SpawnPoints.get_children()
	titik.shuffle()
	var masak := randi_range(jumlah_masak.x, jumlah_masak.y)
	var mentah := randi_range(jumlah_mentah.x, jumlah_mentah.y)
	for i in mini(masak + mentah, titik.size()):
		_tumbuh(titik[i] as Marker3D, "Masak" if i < masak else "Mentah", false)

func _tumbuh(titik: Marker3D, jenis: String, besar: bool) -> Fruit:
	var buah := fruit_scene.instantiate() as Fruit
	add_child(buah)
	buah.transform = global_transform.affine_inverse() * titik.global_transform
	buah.besar = besar
	buah.berat = Fruit.BERAT_BESAR if besar else randi_range(15, 24)
	buah.set_fruit_type(jenis)
	all_fruits.append(buah)
	return buah

## Dipanggil GameModeManager setelah jumlahnya ditentukan level. besar: tambahkan satu tandan pesanan.
func isi_ulang(masak: Vector2i, mentah: Vector2i, besar: bool = false) -> void:
	for b in all_fruits:
		if is_instance_valid(b):
			b.free()
	all_fruits.clear()
	jumlah_masak = masak
	jumlah_mentah = mentah
	_tumbuhkan_buah()
	if besar:
		var dipakai := all_fruits.size()
		var titik := $SpawnPoints.get_child(dipakai % $SpawnPoints.get_child_count()) as Marker3D
		var buah := _tumbuh(titik, "Masak", true)
		buah.position += (buah.position * Vector3(1, 0, 1)).normalized() * 0.22 + Vector3(0, -0.12, 0)
		buah.add_to_group("tandan_besar")

func _process(delta: float) -> void:
	_waktu += delta
	if _waktu < SELANG:
		return
	_waktu = 0.0
	if player_node == null:
		player_node = get_tree().get_first_node_in_group("player") as Node3D
		return
	var jarak := global_position.distance_to(player_node.global_position)
	# Lewat ujung kabut, pohon memang sudah tidak terlihat.
	visible = jarak <= float(Cukil.aktif.get("haze_to", 300.0)) * 1.1
	if not visible:
		return
	_atur_model(jarak <= JARAK_RINCI)
	var tampak := jarak <= JARAK_BUAH
	for b in all_fruits:
		if not is_instance_valid(b) or b.is_falling:
			continue
		if tampak != _tampak_buah:
			b.visible = tampak
		if tampak:
			b.atur_dekat(jarak <= JARAK_BUAH_RINCI)
	_tampak_buah = tampak

func _atur_model(rinci: bool) -> void:
	if _rinci == null or _rinci.visible == rinci:
		return
	_rinci.visible = rinci
	if _ringan == null and tree_model_low:
		_ringan = tree_model_low.instantiate() as Node3D
		add_child(_ringan)
	if _ringan:
		_ringan.visible = not rinci

## Tandan yang masih tergantung.
func tandan_tergantung() -> Array[Fruit]:
	var hasil: Array[Fruit] = []
	for b in all_fruits:
		if is_instance_valid(b) and not b.is_falling:
			hasil.append(b)
	return hasil

func get_ripe_count() -> int:
	var n := 0
	for b in tandan_tergantung():
		if b.masak():
			n += 1
	return n
