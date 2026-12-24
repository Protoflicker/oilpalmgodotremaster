class_name Genset
extends StaticBody3D
## Genset di samping pondok. Selama menyala, lampu pondok menerangi siapa pun yang lewat di
## halaman. Kalau dimatikan, halamannya gelap dan penjaga terdekat datang memeriksa.

signal dimatikan()

const BESI := Color(0.30, 0.31, 0.33)
const CAT := Color(0.62, 0.16, 0.11)

var menyala: bool = true
var pondok: Pondok = null
var _mesin: Node3D
var _suara: AudioStreamPlayer3D
var _lampu: OmniLight3D
var _waktu := 0.0

func _ready() -> void:
	add_to_group("benda_kerja")
	collision_layer = 1
	collision_mask = 0
	Rakit.badan(self, Vector3(1.25, 0.95, 0.72), Vector3(0, 0.48, 0))
	# rangka pipa
	for sx: float in [-0.58, 0.58]:
		for sz: float in [-0.31, 0.31]:
			Rakit.tabung(self, 0.03, 0.92, Vector3(sx, 0.46, sz), BESI)
		Rakit.tabung(self, 0.03, 0.62, Vector3(sx, 0.91, 0), BESI, "cukil", Vector3(90, 0, 0))
	for sz: float in [-0.31, 0.31]:
		for y: float in [0.08, 0.91]:
			Rakit.tabung(self, 0.03, 1.16, Vector3(0, y, sz), BESI, "cukil", Vector3(0, 0, 90))
	# mesin, tangki, knalpot: bergetar selama menyala
	_mesin = Node3D.new()
	_mesin.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_mesin)
	Rakit.kotak(_mesin, Vector3(0.86, 0.24, 0.46), Vector3(0.0, 0.76, 0), CAT, "cukil_cat")
	Rakit.tabung(_mesin, 0.21, 0.44, Vector3(0.28, 0.38, 0), BESI.lightened(0.18), "cukil", Vector3(0, 0, 90))
	Rakit.kotak(_mesin, Vector3(0.46, 0.44, 0.40), Vector3(-0.24, 0.36, 0), BESI)
	for i in 5:
		Rakit.kotak(_mesin, Vector3(0.50, 0.022, 0.46), Vector3(-0.24, 0.20 + i * 0.08, 0), BESI.lightened(0.3))
	Rakit.tabung(_mesin, 0.045, 0.42, Vector3(-0.40, 0.74, -0.24), Color(0.36, 0.22, 0.14), "cukil", Vector3(16, 0, 20))
	# sakelarnya, dengan lampu kecil yang menyala
	Rakit.kotak(_mesin, Vector3(0.20, 0.20, 0.05), Vector3(0.30, 0.62, 0.30), Color(0.80, 0.74, 0.58), "cukil_cat")
	Rakit.kotak(_mesin, Vector3(0.05, 0.11, 0.05), Vector3(0.30, 0.64, 0.34), Color(0.12, 0.10, 0.10), "cukil", Vector3(-24, 0, 0))
	_lampu = OmniLight3D.new()
	_lampu.light_color = Color(1.0, 0.78, 0.40)
	_lampu.light_energy = 0.9
	_lampu.omni_range = 2.6
	_lampu.position = Vector3(0.30, 0.86, 0.48)
	add_child(_lampu)
	_lampu.add_child(Cukil.sinar(Color(1.0, 0.78, 0.40), 0.26))
	_suara = AudioStreamPlayer3D.new()
	_suara.stream = Bunyi.ambil("mesin").duplicate()
	(_suara.stream as AudioStreamMP3).loop = true
	_suara.bus = "SFX"
	_suara.unit_size = 3.0
	_suara.max_distance = 34.0
	_suara.volume_db = 0.0
	_suara.pitch_scale = 1.5
	add_child(_suara)
	_suara.play()

func _process(delta: float) -> void:
	if not menyala:
		return
	_waktu += delta
	_mesin.position = Vector3(sin(_waktu * 71.0) * 0.004, absf(sin(_waktu * 55.0)) * 0.006, 0.0)

# ===================== DIKERJAKAN PEMAIN =====================
func bisa_dipakai() -> bool:
	return menyala

func titik_benda() -> Vector3:
	return global_transform * Vector3(0.30, 0.66, 0.34)

func ajakan() -> String:
	return Loc.t("p_genset")

func pakai(_pemain: Player) -> void:
	menyala = false
	_suara.stop()
	_lampu.visible = false
	_mesin.position = Vector3.ZERO
	Bunyi.ui("saklar", 0.0, 0.8)
	if pondok:
		pondok.padamkan()
	dimatikan.emit()
