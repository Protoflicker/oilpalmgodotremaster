class_name LampuRumah
extends Node3D
## Satu lampu listrik di rumah atau halaman. Menyala kalau sakelarnya hidup, gensetnya jalan, dan
## bohlamnya belum pecah. Dari luar, jendela yang terang menunjukkan di mana Mandor berada.

signal berubah

const HANGAT := Color(1.0, 0.70, 0.36)
## Renderer Compatibility menggambar tiap benda sekali lagi untuk setiap lampu berbayang yang mengenainya,
## dan bayangannya sendiri diulang tiap frame. Maka: tanaman (lapis 2) tidak dibayangkan lampu; dari jauh
## cukup dinding, lantai, dan pintu (lapis 3), supaya cahaya tetap berhenti di kamarnya; perabot ikut
## kalau pemain sudah dekat; dan di atas JAUH lampunya tanpa bayangan sama sekali.
const LAPIS_TANAMAN := 2
const LAPIS_BADAN := 4
const DEKAT := 9.0
const JAUH := 18.0

var ruang: String = ""
var nyala: bool = false
var listrik: bool = true
var pecah: bool = false
var tenaga: float = 1.9
var jangkau: float = 7.0
var berbayang: bool = true

var cahaya: OmniLight3D
var _bohlam: Node3D
var _sinar: MeshInstance3D
var _waktu := 0.0
var _kedip := 0.0
var _jeda_bayang := 0.0

## model: "Lampu_Gantung", "Lampu_Dinding", atau "Tiang_Lampu". titik: letak bohlamnya di model itu.
static func buat(model: String, titik: Vector3, dalam: bool = true) -> LampuRumah:
	var l := LampuRumah.new()
	var n := Aset.buat(model, dalam)
	l.add_child(n)
	l._bohlam = Aset.bagian(n, "Bohlam")
	l.cahaya = OmniLight3D.new()
	l.cahaya.light_color = HANGAT
	l.cahaya.shadow_enabled = true
	l.cahaya.shadow_bias = 0.05
	l.cahaya.position = titik
	l.cahaya.distance_fade_enabled = true
	l.cahaya.distance_fade_begin = 70.0        # veranda yang terang harus kelihatan dari gardu
	l.cahaya.distance_fade_length = 10.0
	l.cahaya.shadow_caster_mask = LAPIS_BADAN
	l.add_child(l.cahaya)
	l._sinar = Cukil.sinar(HANGAT, 0.55)
	l._sinar.position = titik
	l.add_child(l._sinar)
	return l

static func pisahkan_lapis(akar: Node) -> void:
	for n in akar.find_children("*", "Node3D", true, false):
		if n is Pintu or n is PintuBesi or n.has_meta("badan_rumah"):
			for g in ([n] if n is GeometryInstance3D else n.find_children("*", "GeometryInstance3D", true, false)):
				(g as GeometryInstance3D).layers |= LAPIS_BADAN
	for n in akar.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		var mesh: Mesh = null
		if g is MultiMeshInstance3D:
			mesh = (g as MultiMeshInstance3D).multimesh.mesh if (g as MultiMeshInstance3D).multimesh else null
		elif g is MeshInstance3D:
			mesh = (g as MeshInstance3D).mesh
		if mesh == null:
			continue
		for i in mesh.get_surface_count():
			var b: Material = g.material_override
			if b == null and g is MeshInstance3D:
				b = (g as MeshInstance3D).get_surface_override_material(i)
			if b == null:
				b = mesh.surface_get_material(i)
			if b is ShaderMaterial and (b as ShaderMaterial).shader and (b as ShaderMaterial).shader.resource_path.ends_with("cukil_daun.gdshader"):
				g.layers = LAPIS_TANAMAN
				break


func _ready() -> void:
	add_to_group("lampu")
	_perbarui()

func atur(hidup: bool) -> void:
	if nyala == hidup:
		return
	nyala = hidup
	_kedip = 0.35
	_perbarui()

func atur_listrik(ada: bool) -> void:
	listrik = ada
	_kedip = 0.6
	_perbarui()

func pecahkan() -> void:
	if pecah:
		return
	pecah = true
	Bunyi.di(global_position, "kaca", -4.0, 24.0, 1.4)
	_perbarui()

func terang() -> bool:
	return nyala and listrik and not pecah

func _perbarui() -> void:
	var t := terang()
	cahaya.visible = t
	_sinar.visible = t
	if _bohlam:
		_bohlam.visible = t
	cahaya.omni_range = jangkau
	cahaya.light_energy = tenaga
	set_process(t)
	berubah.emit()

func _process(delta: float) -> void:
	# bohlam tua: berkedip saat baru dinyalakan, dan sesekali meredup
	_waktu += delta
	_jeda_bayang -= delta
	if _jeda_bayang <= 0.0:
		_jeda_bayang = 0.25
		var k3 := get_viewport().get_camera_3d()
		var jarak := k3.global_position.distance_to(global_position) if k3 else 0.0
		cahaya.shadow_caster_mask = (LAPIS_BADAN | 1) if jarak < DEKAT else LAPIS_BADAN
		cahaya.shadow_enabled = berbayang and jarak < JAUH
	var k := 0.96 + 0.04 * sin(_waktu * 21.0) * sin(_waktu * 2.7)
	if _kedip > 0.0:
		_kedip -= delta
		k = 1.0 if fposmod(_waktu * 11.0, 1.0) > 0.45 else 0.25
	elif fposmod(sin(floorf(_waktu * 7.0) * 12.9898) * 43758.5453, 1.0) < 0.012:
		k = 0.5
	cahaya.light_energy = tenaga * k
	(_sinar.material_override as ShaderMaterial).set_shader_parameter("isi", k)

## 0..1: seberapa terang lampu ini di sebuah titik.
func di(titik: Vector3) -> float:
	if not terang():
		return 0.0
	return clampf(1.15 - cahaya.global_position.distance_to(titik) / jangkau, 0.0, 1.0)
