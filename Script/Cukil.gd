@tool
class_name Cukil
extends RefCounted
## Warna untuk setiap jam dan setiap babak.
##
## Game ini digambar sebagai cukil warna: beberapa papan dicetak bertumpuk, masing-masing satu warna
## rata. Satu entri di bawah ini adalah seluruh tintanya. Tidak ada tempat lain yang menentukan
## warna: ubah di sini, lalu semua model, langit, tanah, dan layar 2D mengikuti.
##
## Aturannya supaya enak dilihat lama-lama: tidak ada hitam pekat, bagian tergelap adalah biru tua,
## dan yang boleh menyala terang hanya lampu dan bulan.

const WAKTU: Dictionary = {
	# Menu: sesaat sesudah gelap, bulan besar di ujung jalan.
	"menu": {
		"ink": Color(0.088, 0.106, 0.180), "sky_tint": Color(0.52, 0.58, 0.76), "sky_amount": 0.66,
		"haze": Color(0.370, 0.405, 0.535), "haze_max": 0.94, "haze_from": 9.0, "haze_to": 96.0,
		"light": Color(0.98, 0.93, 0.82), "energy": 0.62, "arah": Vector3(-11.0, 166.0, 0.0),
		"puncak": Color(0.100, 0.135, 0.245), "tengah": Color(0.215, 0.265, 0.410), "awan": Color(0.400, 0.440, 0.570),
		"bulan": Color(0.985, 0.945, 0.820), "besar": 0.105, "lingkar": 0.62, "mega": 0.52, "bintang": 0.45,
		"terang": Color(0.560, 0.545, 0.600), "terang_kuat": 0.75, "kertas": Color(0.905, 0.890, 0.835),
	},
	# Awal malam di kebun: matahari baru saja tenggelam di balik pabrik.
	"petang": {
		"ink": Color(0.120, 0.112, 0.180), "sky_tint": Color(0.72, 0.62, 0.72), "sky_amount": 0.76,
		"haze": Color(0.590, 0.505, 0.560), "haze_max": 0.93, "haze_from": 14.0, "haze_to": 170.0,
		"light": Color(1.0, 0.74, 0.54), "energy": 0.50, "arah": Vector3(-7.0, -98.0, 0.0),
		"puncak": Color(0.180, 0.205, 0.345), "tengah": Color(0.425, 0.390, 0.500), "awan": Color(0.780, 0.560, 0.520),
		"bulan": Color(1.0, 0.840, 0.640), "besar": 0.0, "lingkar": 0.55, "mega": 0.58, "bintang": 0.08,
		"terang": Color(0.950, 0.660, 0.440), "terang_kuat": 0.85, "kertas": Color(0.900, 0.868, 0.800),
	},
	# Malam: biru, bulan di belakang rumah mandor. Jendela yang menyala adalah satu-satunya warna hangat.
	"rumah": {
		"ink": Color(0.078, 0.098, 0.172), "sky_tint": Color(0.47, 0.57, 0.77), "sky_amount": 0.62,
		"haze": Color(0.262, 0.330, 0.475), "haze_max": 0.93, "haze_from": 12.0, "haze_to": 165.0,
		"light": Color(0.82, 0.89, 0.97), "energy": 0.56, "arah": Vector3(-20.0, 140.0, 0.0),
		"puncak": Color(0.072, 0.098, 0.186), "tengah": Color(0.152, 0.203, 0.335), "awan": Color(0.292, 0.360, 0.500),
		"bulan": Color(0.965, 0.950, 0.865), "besar": 0.052, "lingkar": 0.52, "mega": 0.50, "bintang": 0.70,
		"terang": Color(0.440, 0.495, 0.600), "terang_kuat": 0.70, "kertas": Color(0.893, 0.878, 0.822),
	},
	# Malam hujan: abu kebiruan, bulannya di balik awan.
	"hujan": {
		"ink": Color(0.088, 0.108, 0.165), "sky_tint": Color(0.50, 0.58, 0.70), "sky_amount": 0.62,
		"haze": Color(0.270, 0.325, 0.415), "haze_max": 0.95, "haze_from": 8.0, "haze_to": 105.0,
		"light": Color(0.80, 0.87, 0.92), "energy": 0.30, "arah": Vector3(-30.0, 140.0, 0.0),
		"puncak": Color(0.120, 0.150, 0.220), "tengah": Color(0.190, 0.235, 0.320), "awan": Color(0.250, 0.300, 0.385),
		"bulan": Color(0.80, 0.86, 0.90), "besar": 0.0, "lingkar": 0.25, "mega": 0.95, "bintang": 0.0,
		"terang": Color(0.330, 0.385, 0.470), "terang_kuat": 0.45, "kertas": Color(0.870, 0.872, 0.845), "hujan": 1.0,
	},
	# Menjelang matahari terbit.
	"dini_hari": {
		"ink": Color(0.150, 0.130, 0.195), "sky_tint": Color(0.80, 0.70, 0.76), "sky_amount": 0.80,
		"haze": Color(0.800, 0.660, 0.630), "haze_max": 0.93, "haze_from": 14.0, "haze_to": 180.0,
		"light": Color(1.0, 0.82, 0.66), "energy": 0.80, "arah": Vector3(-9.0, 64.0, 0.0),
		"puncak": Color(0.330, 0.375, 0.540), "tengah": Color(0.640, 0.560, 0.625), "awan": Color(0.965, 0.780, 0.690),
		"bulan": Color(1.0, 0.910, 0.770), "besar": 0.045, "lingkar": 0.60, "mega": 0.52, "bintang": 0.05,
		"terang": Color(1.0, 0.800, 0.620), "terang_kuat": 0.85, "kertas": Color(0.930, 0.890, 0.835),
	},
	# Juli 1997: pagi yang cerah di jalan kampung. Mataharinya rendah di timur.
	"pagi": {
		"ink": Color(0.165, 0.170, 0.215), "sky_tint": Color(0.80, 0.84, 0.86), "sky_amount": 0.86,
		"haze": Color(0.760, 0.800, 0.800), "haze_max": 0.90, "haze_from": 22.0, "haze_to": 230.0,
		"light": Color(1.0, 0.95, 0.84), "energy": 1.02, "arah": Vector3(-40.0, -95.0, 0.0),
		"puncak": Color(0.470, 0.610, 0.740), "tengah": Color(0.700, 0.785, 0.815), "awan": Color(0.960, 0.945, 0.900),
		"bulan": Color(1.0, 0.970, 0.850), "besar": 0.045, "lingkar": 0.45, "mega": 0.55, "bintang": 0.0,
		"terang": Color(0.960, 0.930, 0.820), "terang_kuat": 0.85, "kertas": Color(0.940, 0.915, 0.860),
	},
	# 17 Agustus 1998: sore terakhir, seluruh kebun tersinari dari samping.
	"pesta": {
		"ink": Color(0.175, 0.120, 0.150), "sky_tint": Color(0.86, 0.70, 0.66), "sky_amount": 0.82,
		"haze": Color(0.905, 0.690, 0.500), "haze_max": 0.92, "haze_from": 16.0, "haze_to": 190.0,
		"light": Color(1.0, 0.83, 0.58), "energy": 1.05, "arah": Vector3(-14.0, -104.0, 0.0),
		"puncak": Color(0.360, 0.390, 0.540), "tengah": Color(0.780, 0.590, 0.530), "awan": Color(1.0, 0.850, 0.670),
		"bulan": Color(1.0, 0.930, 0.740), "besar": 0.070, "lingkar": 0.70, "mega": 0.55, "bintang": 0.0,
		"terang": Color(1.0, 0.800, 0.520), "terang_kuat": 0.90, "kertas": Color(0.930, 0.880, 0.790),
	},
	# Pabrik pada giliran malam yang terakhir: tungku dan lampu kerja.
	"giliran": {
		"ink": Color(0.120, 0.098, 0.140), "sky_tint": Color(0.60, 0.55, 0.64), "sky_amount": 0.62,
		"haze": Color(0.380, 0.300, 0.330), "haze_max": 0.92, "haze_from": 10.0, "haze_to": 130.0,
		"light": Color(0.90, 0.86, 0.90), "energy": 0.36, "arah": Vector3(-30.0, 120.0, 0.0),
		"puncak": Color(0.085, 0.092, 0.160), "tengah": Color(0.215, 0.190, 0.260), "awan": Color(0.420, 0.330, 0.340),
		"bulan": Color(0.960, 0.920, 0.830), "besar": 0.045, "lingkar": 0.40, "mega": 0.60, "bintang": 0.35,
		"terang": Color(0.520, 0.400, 0.370), "terang_kuat": 0.60, "kertas": Color(0.900, 0.862, 0.800),
	},
}

## Perjalanan satu malam: [detik sejak malam dimulai, entri]. Di antaranya dicampur.
const MALAM: Array = [[0.0, "petang"], [70.0, "petang"], [230.0, "rumah"]]
const GANTI_CAHAYA := 150.0         # di sekitar detik ini cahaya senja padam dan bulan mulai terbit
const MINGGIR := 26.0

const GOUGE_PX := 6.0               # lebar satu sayatan di layar 1080p

## Cetakan yang sedang dipakai (salah satu entri di atas, atau campurannya).
static var aktif: Dictionary = {}
static var _langit: ShaderMaterial = null


## Lingkar cahaya di sekitar sebuah lampu. terarah: untuk senter, menyorot ke -Z node ini.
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


static func _v4(c: Color, a: float) -> Vector4:
	return Vector4(c.r, c.g, c.b, a)


## Campuran dua cetakan. Arah cahaya ikut dicampur hanya kalau bedanya kecil.
static func campur(a: Dictionary, b: Dictionary, t: float) -> Dictionary:
	if t <= 0.0:
		return a
	if t >= 1.0:
		return b
	var hasil := {}
	for k: String in b:
		var x: Variant = a.get(k, b[k])
		if b[k] is Color:
			hasil[k] = (x as Color).lerp(b[k], t)
		elif b[k] is Vector3:
			hasil[k] = (x as Vector3).lerp(b[k], t) if (x as Vector3).distance_to(b[k]) < 60.0 else (b[k] if t > 0.5 else x)
		else:
			hasil[k] = lerpf(float(x), float(b[k]), t)
	return hasil


## Warna malam di kebun pada detik ini. utama: entri untuk malam yang sudah gelap ("rumah" atau "hujan").
static func malam_pada(detik: float, utama: String = "rumah") -> Dictionary:
	if utama == "hujan":
		return WAKTU["hujan"]
	var p: Dictionary = WAKTU[utama]
	for i in MALAM.size() - 1:
		if detik < float(MALAM[i + 1][0]):
			p = campur(WAKTU[MALAM[i][1]], WAKTU[MALAM[i + 1][1]], (detik - float(MALAM[i][0])) / (float(MALAM[i + 1][0]) - float(MALAM[i][0])))
			break
	if detik < GANTI_CAHAYA + MINGGIR * 4.0:
		# senja dan bulan tidak pernah bercampur: yang satu padam dulu, baru yang lain muncul
		p = p.duplicate()
		var sisi: Dictionary = WAKTU["petang"] if detik < GANTI_CAHAYA else WAKTU[utama]
		var k := smoothstep(0.0, 1.0, absf(detik - GANTI_CAHAYA) / (MINGGIR * (1.0 if detik < GANTI_CAHAYA else 4.0)))
		for w: String in ["arah", "light", "bulan", "terang", "besar"]:
			p[w] = sisi[w]
		p["energy"] = float(sisi["energy"]) * k
		p["lingkar"] = float(sisi["lingkar"]) * k
		p["terang_kuat"] = float(sisi["terang_kuat"]) * k
		p["besar"] = float(sisi["besar"]) * smoothstep(0.0, 0.35, k)
	else:
		# sesudah itu bulan naik pelan sepanjang malam
		p = p.duplicate()
		var naik := clampf((detik - 260.0) / 2400.0, 0.0, 1.0)
		p["arah"] = (p["arah"] as Vector3) + Vector3(-16.0 * naik, 18.0 * naik, 0.0)
	return p


## Warnai seluruh adegan: nilai global shader, langit, dan satu lampu arah.
static func pasang(p: Dictionary, env: Environment, light: DirectionalLight3D = null, gouge: float = GOUGE_PX) -> void:
	if light:
		light.shadow_enabled = true
		light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		light.directional_shadow_max_distance = 80.0
		light.shadow_bias = 0.06
	if env:
		_langit = ShaderMaterial.new()
		_langit.shader = load("res://Art/cukil_langit.gdshader")
		var s := Sky.new()
		s.sky_material = _langit
		s.radiance_size = Sky.RADIANCE_SIZE_32
		s.process_mode = Sky.PROCESS_MODE_QUALITY
		env.background_mode = Environment.BG_SKY
		env.sky = s
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_energy = 0.2
		env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
		env.fog_enabled = false            # shader cukil punya kabutnya sendiri
		env.glow_enabled = false
		env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	RenderingServer.global_shader_parameter_set("ck_haze_range", Vector4(p["haze_from"], p["haze_to"], gouge, 1.0))
	geser(p, light, gouge)


## Ganti warnanya saja, tanpa menyusun ulang langit. Dipakai saat malam berjalan.
static func geser(p: Dictionary, light: DirectionalLight3D = null, gouge: float = GOUGE_PX) -> void:
	aktif = p
	RenderingServer.global_shader_parameter_set("ck_ink", _v4(p["ink"], 1.0))
	RenderingServer.global_shader_parameter_set("ck_sky", _v4(p["sky_tint"], p["sky_amount"]))
	RenderingServer.global_shader_parameter_set("ck_haze", _v4(p["haze"], p["haze_max"]))
	RenderingServer.global_shader_parameter_set("ck_haze_range", Vector4(p["haze_from"], p["haze_to"], gouge, 1.0))
	var b := Basis.from_euler(Vector3(deg_to_rad(p["arah"].x), deg_to_rad(p["arah"].y), 0.0))
	RenderingServer.global_shader_parameter_set("ck_moon", _v4(p["terang"], p["terang_kuat"]))
	RenderingServer.global_shader_parameter_set("ck_moon_dir", Vector4(b.z.x, b.z.y, b.z.z, 0.0))
	if light:
		light.rotation_degrees = p["arah"]
		light.light_color = p["light"]
		light.light_energy = p["energy"]
		light.visible = float(p["energy"]) > 0.01
	if _langit:
		for k: String in ["puncak", "tengah", "awan", "bulan"]:
			_langit.set_shader_parameter(k, _v4(p[k], 1.0))
		_langit.set_shader_parameter("siluet", _v4((p["ink"] as Color).lerp(p["puncak"], 0.45), 1.0))
		_langit.set_shader_parameter("besar_bulan", p["besar"])
		_langit.set_shader_parameter("lingkar", p["lingkar"])
		_langit.set_shader_parameter("jumlah_awan", p["mega"])
		_langit.set_shader_parameter("bintang", p["bintang"])


## Kabut yang mengendap di tempat rendah: puncak kabut (tinggi dunia), tebal, dan pekatnya.
static func lembah(puncak: float, tebal: float, pekat: float) -> void:
	RenderingServer.global_shader_parameter_set("ck_valley", Vector4(puncak, tebal, pekat, 0.0))
