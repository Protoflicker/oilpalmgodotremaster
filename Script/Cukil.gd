@tool
class_name Cukil
extends RefCounted
## Tinta untuk setiap jam malam.
##
## Game ini digambar sebagai cukil kayu: kayu yang tidak disayat berwarna hitam, dan cahaya adalah
## bagian yang disayat. Satu level = satu cetakan, dan satu entri di bawah ini adalah seluruh
## tintanya. Tidak ada tempat lain yang menentukan warna malam: ubah di sini, lalu semua model,
## langit, tanah, dan menu mengikuti.

const WAKTU: Dictionary = {
	# Menu utama: lembar putih, cetakan pertama. Bulan besar menggantung rendah di ujung jalan kontrol.
	"menu": {
		"ink": Color(0.034, 0.036, 0.058), "sky_tint": Color(0.40, 0.47, 0.62), "sky_amount": 0.50,
		"haze": Color(0.190, 0.225, 0.325), "haze_max": 0.97, "haze_from": 7.0, "haze_to": 64.0,
		"light": Color(0.94, 0.92, 0.80), "energy": 0.85, "arah": Vector3(-10.0, 166.0, 0.0),
		"puncak": Color(0.036, 0.044, 0.082), "tengah": Color(0.105, 0.130, 0.205), "awan": Color(0.205, 0.235, 0.330),
		"bulan": Color(0.965, 0.935, 0.790), "besar": 0.150, "sinar": 0.85, "mega": 0.50, "bintang": 0.35, "lampu": 0.0,
		"kertas": Color(0.850, 0.865, 0.855),
	},
	# Rumah mandor: malam yang sama setiap kali. Bulan rendah di belakang rumahnya, kabut jauh, dan
	# jendela yang terang adalah satu-satunya warna hangat.
	"rumah": {
		"ink": Color(0.032, 0.036, 0.060), "sky_tint": Color(0.38, 0.47, 0.64), "sky_amount": 0.50,
		"haze": Color(0.150, 0.188, 0.290), "haze_max": 0.96, "haze_from": 10.0, "haze_to": 112.0,
		"light": Color(0.90, 0.92, 0.84), "energy": 0.74, "arah": Vector3(-24.0, 142.0, 0.0),
		"puncak": Color(0.028, 0.036, 0.074), "tengah": Color(0.080, 0.104, 0.178), "awan": Color(0.165, 0.198, 0.298),
		"bulan": Color(0.945, 0.930, 0.815), "besar": 0.075, "sinar": 0.62, "mega": 0.55, "bintang": 0.60, "lampu": 0.0,
		"kertas": Color(0.862, 0.846, 0.776),
	},
	# Level 1: matahari hampir hilang, seluruh kebun tersinari dari belakang
	"sore": {
		"ink": Color(0.150, 0.070, 0.085), "sky_tint": Color(0.86, 0.55, 0.44), "sky_amount": 0.86,
		"haze": Color(0.945, 0.640, 0.310), "haze_max": 0.95, "haze_from": 16.0, "haze_to": 150.0,
		"light": Color(1.0, 0.77, 0.43), "energy": 1.30, "arah": Vector3(-15.0, -118.0, 0.0),
		"puncak": Color(0.655, 0.270, 0.215), "tengah": Color(0.855, 0.430, 0.225), "awan": Color(0.985, 0.790, 0.470),
		"bulan": Color(1.0, 0.925, 0.690), "besar": 0.085, "sinar": 0.95, "mega": 0.62, "bintang": 0.0, "lampu": 0.0,
		"kertas": Color(0.905, 0.765, 0.440),
	},
	# Level 2: hujan, bulan biru yang tenggelam
	"malam": {
		"ink": Color(0.035, 0.052, 0.080), "sky_tint": Color(0.36, 0.52, 0.62), "sky_amount": 0.50,
		"haze": Color(0.150, 0.250, 0.305), "haze_max": 0.97, "haze_from": 9.0, "haze_to": 88.0,
		"light": Color(0.70, 0.86, 0.93), "energy": 0.62, "arah": Vector3(-27.0, -140.0, 0.0),
		"puncak": Color(0.035, 0.062, 0.095), "tengah": Color(0.080, 0.145, 0.190), "awan": Color(0.125, 0.205, 0.255),
		"bulan": Color(0.80, 0.90, 0.88), "besar": 0.060, "sinar": 0.42, "mega": 0.75, "bintang": 0.12, "lampu": 0.8, "hujan": 1.0,
		"kertas": Color(0.690, 0.785, 0.800),
	},
	# Level 3: tengah malam, hijau botol, hampir tanpa bulan
	"tengah_malam": {
		"ink": Color(0.022, 0.036, 0.040), "sky_tint": Color(0.33, 0.50, 0.44), "sky_amount": 0.50,
		"haze": Color(0.085, 0.165, 0.150), "haze_max": 0.98, "haze_from": 7.0, "haze_to": 70.0,
		"light": Color(0.76, 0.90, 0.70), "energy": 0.46, "arah": Vector3(-38.0, -160.0, 0.0),
		"puncak": Color(0.018, 0.035, 0.040), "tengah": Color(0.045, 0.090, 0.088), "awan": Color(0.070, 0.135, 0.120),
		"bulan": Color(0.86, 0.90, 0.66), "besar": 0.040, "sinar": 0.35, "mega": 0.40, "bintang": 0.75, "lampu": 1.0,
		"kertas": Color(0.700, 0.765, 0.560),
	},
	# Level 4: sebelum matahari terbit, ungu abu dengan tepi merah muda
	"dini_hari": {
		"ink": Color(0.070, 0.048, 0.095), "sky_tint": Color(0.60, 0.50, 0.64), "sky_amount": 0.72,
		"haze": Color(0.720, 0.500, 0.500), "haze_max": 0.95, "haze_from": 10.0, "haze_to": 105.0,
		"light": Color(1.0, 0.74, 0.66), "energy": 0.72, "arah": Vector3(-11.0, 64.0, 0.0),
		"puncak": Color(0.150, 0.130, 0.225), "tengah": Color(0.385, 0.280, 0.390), "awan": Color(0.880, 0.590, 0.520),
		"bulan": Color(1.0, 0.850, 0.720), "besar": 0.050, "sinar": 0.75, "mega": 0.52, "bintang": 0.25, "lampu": 0.5,
		"kertas": Color(0.880, 0.685, 0.660),
	},
}

## Cetakan untuk tiap level.
const LEVEL: Dictionary = {1: "sore", 2: "malam", 3: "tengah_malam", 4: "dini_hari"}

const GOUGE_PX := 6.0      # lebar satu sayatan di layar 1080p

## Cetakan yang sedang dipakai (salah satu entri di atas).
static var aktif: Dictionary = {}


## Sinar sayatan di sekitar sebuah lampu. terarah: untuk senter, menyorot ke -Z node ini.
static func sinar(warna: Color, jari: float, terarah: bool = false) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = Vector2.ONE * jari * 2.0
	var m := ShaderMaterial.new()
	m.shader = load("res://Art/cukil_sinar.gdshader")
	m.set_shader_parameter("warna", warna)
	m.set_shader_parameter("terarah", terarah)
	var mi := MeshInstance3D.new()
	mi.name = "Sinar"
	mi.mesh = q
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = jari
	return mi


static func untuk_level(level: int) -> Dictionary:
	return WAKTU[LEVEL.get(level, "malam")]


static func _v4(c: Color, a: float) -> Vector4:
	return Vector4(c.r, c.g, c.b, a)


## Tintai seluruh adegan: nilai global shader, langit, dan satu lampu arah.
static func pasang(p: Dictionary, env: Environment, light: DirectionalLight3D = null, gouge: float = GOUGE_PX) -> void:
	aktif = p
	RenderingServer.global_shader_parameter_set("ck_ink", _v4(p["ink"], 1.0))
	RenderingServer.global_shader_parameter_set("ck_sky", _v4(p["sky_tint"], p["sky_amount"]))
	RenderingServer.global_shader_parameter_set("ck_haze", _v4(p["haze"], p["haze_max"]))
	RenderingServer.global_shader_parameter_set("ck_haze_range", Vector4(p["haze_from"], p["haze_to"], gouge, 1.0))
	if light:
		light.rotation_degrees = p["arah"]
		light.light_color = p["light"]
		light.light_energy = p["energy"]
		light.shadow_enabled = true
		light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		light.directional_shadow_max_distance = 70.0
		light.shadow_bias = 0.06
	if env:
		var m := ShaderMaterial.new()
		m.shader = load("res://Art/cukil_langit.gdshader")
		for k in ["puncak", "tengah", "awan", "bulan"]:
			m.set_shader_parameter(k, _v4(p[k], 1.0))
		m.set_shader_parameter("kaki", _v4(p["haze"], 1.0))
		m.set_shader_parameter("siluet", _v4((p["haze"] as Color).lerp(p["puncak"], 0.42), 1.0))
		m.set_shader_parameter("lampu_pabrik", p["lampu"])
		var b := Basis.from_euler(Vector3(deg_to_rad(p["arah"].x), deg_to_rad(p["arah"].y), 0.0))
		m.set_shader_parameter("arah_bulan", b.z)
		m.set_shader_parameter("besar_bulan", p["besar"])
		m.set_shader_parameter("sinar", p["sinar"])
		m.set_shader_parameter("jumlah_awan", p["mega"])
		m.set_shader_parameter("bintang", p["bintang"])
		var s := Sky.new()
		s.sky_material = m
		s.radiance_size = Sky.RADIANCE_SIZE_32
		s.process_mode = Sky.PROCESS_MODE_QUALITY
		env.background_mode = Environment.BG_SKY
		env.sky = s
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = p["sky_tint"]
		env.ambient_light_energy = 0.2
		env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
		env.fog_enabled = false            # shader cukil punya kabut berlapis sendiri
		env.glow_enabled = false
		env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
