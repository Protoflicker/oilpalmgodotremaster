class_name LatarMenu
extends Node3D
## Adegan di balik menu utama: ujung jalan kontrol, pondok di kejauhan, dan penghuni kebun yang
## berdiri menunggu di depan bulan. Dunianya dibangun oleh Kebun.gd yang sama dengan di level.

const PENGHUNI: PackedScene = preload("res://3D Asset/Maling.gltf")
const PONDOK: PackedScene = preload("res://Scene/Pondok.tscn")
const SAWIT: PackedScene = preload("res://3D Asset/Pohon_Sawit.gltf")
const MASAK: PackedScene = preload("res://3D Asset/Buah_Sawit_Masak.gltf")

@export var letak_kamera := Vector3(-3.2, 0.62, -17.0)
@export var arah_kamera := Vector3(5.2, 6.5, 0.0)          # derajat
@export var letak_penghuni := Vector3(-1.45, 0.0, -23.4)

var kamera: Camera3D
var senter: SpotLight3D
var _waktu := 0.0

func _ready() -> void:
	var dunia := WorldEnvironment.new()
	dunia.environment = Environment.new()
	add_child(dunia)
	var bulan := DirectionalLight3D.new()
	add_child(bulan)
	Cukil.pasang(Cukil.WAKTU["menu"], dunia.environment, bulan)

	var letak_pondok := Vector3(-3.0, 0.0, -48.0)
	var panen: Array[Vector3] = [Vector3(7.4, 0.0, -30.0), Vector3(-9.2, 0.0, -29.0)]
	var kebun := Kebun.new()
	add_child(kebun)
	kebun.siapkan({
		"tanah_y": 0.0, "jarak_kabut": Cukil.WAKTU["menu"]["haze_to"], "pondok": letak_pondok,
		"pohon": panen, "kosong": [Vector3(letak_kamera.x, letak_kamera.z, 3.0)], "benih": 41,
	})
	kebun.bangun()
	var pondok := PONDOK.instantiate() as Node3D
	add_child(pondok)
	pondok.position = letak_pondok
	for p in panen:
		_pohon_berbuah(p)

	var penghuni := PENGHUNI.instantiate() as Node3D
	add_child(penghuni)
	penghuni.position = letak_penghuni
	penghuni.rotation_degrees.y = -14.0
	var gerak := penghuni.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if gerak and gerak.has_animation("Diam"):
		gerak.get_animation("Diam").loop_mode = Animation.LOOP_LINEAR
		gerak.play("Diam", -1, 0.6)
	senter = SpotLight3D.new()
	senter.light_color = Color(1.0, 0.93, 0.78)
	senter.light_energy = 5.0
	senter.spot_range = 20.0
	senter.spot_angle = 26.0
	senter.shadow_enabled = true
	penghuni.add_child(senter)
	senter.position = Vector3(-0.34, 1.05, 0.62)
	senter.add_child(Cukil.sinar(Color(1.0, 0.93, 0.78), 1.0, true))

	kamera = Camera3D.new()
	kamera.fov = 42.0
	kamera.far = 600.0
	add_child(kamera)
	kamera.current = true
	_process(0.0)

func _pohon_berbuah(p: Vector3) -> void:
	var pohon := SAWIT.instantiate() as Node3D
	add_child(pohon)
	pohon.position = p
	for i in 5:
		var a := TAU * i / 5.0 + 0.4
		var buah := MASAK.instantiate() as Node3D
		add_child(buah)
		buah.position = p + Vector3(cos(a) * 0.62, 4.55, sin(a) * 0.62)
		buah.rotation.y = -a

func _process(delta: float) -> void:
	_waktu += delta
	# kamera bernapas pelan; senter menyapu jalan dan sesekali tepat mengenai penonton
	kamera.position = letak_kamera + Vector3(sin(_waktu * 0.21) * 0.05, sin(_waktu * 0.33) * 0.03, 0.0)
	kamera.rotation_degrees = arah_kamera + Vector3(sin(_waktu * 0.27) * 0.25, sin(_waktu * 0.19) * 0.45, 0.0)
	var sapu := sin(_waktu * 0.42 - 1.1)
	senter.rotation_degrees = Vector3(-7.0 - 9.0 * absf(sapu), 180.0 + 12.0 - 34.0 * sapu, 0.0)
