extends StaticBody3D
class_name Pondok
## Pondok (rumah/gubuk) si penghuni kebun di tengah peta (GDD: pria gila tinggal di pondok).
## Rupanya dari 3D Asset/Pondok.gltf; tabrakan, lampu, dan titik patroli dibuat di sini.
## Dinding memblokir garis pandang & gerak, jadi player bisa bersembunyi di balik/di dalamnya.

const MODEL: PackedScene = preload("res://3D Asset/Pondok.gltf")
const TERANG := 2.6                    # tenaga lampu bohlam di dalam pondok
const TERANG_LUAR := 1.7               # bohlam di atas pintu

var lampu: OmniLight3D = null
var luar: OmniLight3D = null
var _sinar: Array[MeshInstance3D] = []
var menyala: bool = true
var _waktu := 0.0

func _ready() -> void:
	add_to_group("madman_home")
	collision_layer = 1
	collision_mask = 0
	_build()

## Mati bersama gensetnya: halaman dan ruangannya gelap.
func padamkan() -> void:
	menyala = false
	lampu.visible = false
	luar.visible = false

## 0..1: seberapa terang lampu pondok mengenai sebuah titik di halaman atau di dalamnya.
func cahaya_di(titik: Vector3) -> float:
	if not menyala:
		return 0.0
	var ke := Vector2(titik.x - luar.global_position.x, titik.z - luar.global_position.z)
	var ke_dalam := Vector2(titik.x - global_position.x, titik.z - global_position.z)
	return clampf(1.25 - minf(ke.length() / 8.0, ke_dalam.length() / 5.0), 0.0, 1.0)

func _process(delta: float) -> void:
	if not menyala:
		return
	# Listrik dari genset tua: bohlam berkedip kecil dan sesekali nyaris padam.
	_waktu += delta
	var kedip := 0.94 + 0.06 * sin(_waktu * 23.0) * sin(_waktu * 3.1)
	if fposmod(sin(floorf(_waktu * 9.0) * 12.9898) * 43758.5453, 1.0) < 0.035:
		kedip = 0.35
	lampu.light_energy = TERANG * kedip
	luar.light_energy = TERANG_LUAR * kedip
	for s in _sinar:
		(s.material_override as ShaderMaterial).set_shader_parameter("isi", kedip)

func _build() -> void:
	add_child(MODEL.instantiate())

	var w := 7.0
	var d := 7.0
	var h := 3.2
	var t := 0.25
	var door := 1.7

	# Lantai & atap
	_box(Vector3(w, t, d), Vector3(0, t * 0.5, 0))
	_box(Vector3(w + 0.8, t, d + 0.8), Vector3(0, h, 0))

	# Dinding belakang & samping
	_box(Vector3(w, h, t), Vector3(0, h * 0.5, -d * 0.5))
	_box(Vector3(t, h, d), Vector3(-w * 0.5, h * 0.5, 0))
	_box(Vector3(t, h, d), Vector3(w * 0.5, h * 0.5, 0))

	# Dinding depan dengan celah pintu di tengah
	var seg := (w - door) * 0.5
	_box(Vector3(seg, h, t), Vector3(-(door * 0.5 + seg * 0.5), h * 0.5, d * 0.5))
	_box(Vector3(seg, h, t), Vector3(door * 0.5 + seg * 0.5, h * 0.5, d * 0.5))
	# Ambang atas pintu
	var lintel := h - 2.3
	_box(Vector3(door, lintel, t), Vector3(0, h - lintel * 0.5, d * 0.5))

	# Papan dinding tidak rapat, jadi cahaya lampu bocor keluar dan bergaris di halaman.
	lampu = OmniLight3D.new()
	lampu.light_color = Color(1.0, 0.60, 0.26)
	lampu.light_energy = TERANG
	lampu.omni_range = 13.0
	lampu.shadow_enabled = true
	lampu.position = Vector3(0, h - 0.72, 0)
	add_child(lampu)

	# Bohlam kedua di luar pintu: cahaya inilah yang terlihat dari jalan.
	luar = OmniLight3D.new()
	luar.light_color = lampu.light_color
	luar.light_energy = TERANG_LUAR
	luar.omni_range = 8.5
	luar.position = Vector3(1.28, 2.5, 4.06)
	add_child(luar)
	for pasangan in [[lampu, 0.8], [luar, 1.25]]:
		var s := Cukil.sinar(Color(1.0, 0.70, 0.34), pasangan[1])
		(pasangan[0] as Node3D).add_child(s)
		_sinar.append(s)

	# Marker patroli di depan pintu (penghuni kebun "menjaga" rumahnya).
	var m := Marker3D.new()
	m.add_to_group("patrol_point")
	m.position = Vector3(0, 0.5, d * 0.5 + 2.5)
	add_child(m)

func _box(size: Vector3, pos: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	cs.position = pos
	add_child(cs)
