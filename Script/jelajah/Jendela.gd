class_name Jendela
extends Benda
## Jendela rumah. Dari dalam tinggal dibuka. Dari luar gerendelnya bisa dicungkil dengan tojok, atau
## kacanya dipecahkan. Yang pernah dipakai pemain bisa dipaku Mandor pada malam berikutnya.

var id: String = ""
var terbuka: bool = false
var pecah: bool = false
var dipalang: bool = false             # papan dipaku di luar
var teralis: bool = false
var oleh_pemain: bool = false
var tinggi_ambang: float = 0.0         # ambangnya di atas lantai luar

var _model: Node3D
var _papan: Node3D = null
var _utuh: MeshInstance3D              # jendela tertutup: sepuluh bagiannya cukup satu mesh
static var _mesh_utuh: Dictionary = {}
var _gorden_luar: Array[MeshInstance3D] = []
static var _mesh_gorden: Dictionary = {}      # celahnya -> [sisi dalam, sisi luar]
var _kaca: Benda.Kena

static func dari_bukaan(d: Dictionary, dalam: bool) -> Jendela:
	var j := Jendela.new()
	j.id = d["id"]
	j.position = letak(d, d["bawah"])
	j.rotation.y = putaran(d)
	j._model = Aset.buat("Jendela", dalam)
	j._model.set_meta("dalam", dalam)
	j.add_child(j._model)
	j.titik_lokal = Vector3(0, 0.55, 0.05)
	j._kaca = Benda.badan_kena(j, Vector3(1.0, 1.15, 0.06), Vector3(0, 0.57, 0.04), LAPIS_KACA)
	j._kaca.kena.connect(j._kena)
	j.teralis = d.get("teralis", false)
	j.dipalang = d.get("palang", false)
	j.terbuka = d.get("terbuka", false)
	j.pecah = d.get("rusak", false)
	return j

func _ready() -> void:
	super()
	add_to_group("jendela")
	for n: String in ["Pecahan_Kiri", "Pecahan_Kanan", "Pecahan"]:
		_tampak(n, false)
	_utuh = MeshInstance3D.new()
	add_child(_utuh)
	if teralis:
		for i in 7:
			Rakit.tabung(self, 0.012, 1.14, Vector3(-0.42 + i * 0.14, 0.57, -0.06), Color("#4b5357"))
	if dipalang or Jelajah.ini.data["paku"].has(id):
		palangi(false)
	_susun(0.0)
	if Jelajah.ini.lampu.has(_ruang()):
		_pasang_gorden()

## "makan_2" menghadap ruang "makan"; "jendela_5" adalah jendela kamar 5 di barak.
func _ruang() -> String:
	return "kamar_" + id.get_slice("_", 1) if id.begins_with("jendela_") else id.get_slice("_", 0)

## Gorden tipis dengan celah di tengah. Dari luar ia menyala selama lampu kamarnya menyala: begitulah
## pemain tahu di mana Mandor berada, dan lewat celahnya ia bisa mengintip. Di ruang makan dan di
## kamar barak gordennya disingkap; dari jauh yang terlihat tetap gorden lebar yang menyala.
func _pasang_gorden() -> void:
	for celah: float in [0.150, 0.375]:
		if not _mesh_gorden.has(celah):
			_mesh_gorden[celah] = [buat_gorden(false, celah), buat_gorden(true, celah)]
	var ruangnya := _ruang()
	var ganti := 30.0 if ruangnya == "makan" else (12.0 if ruangnya.begins_with("kamar_") else 0.0)
	var isi := MeshInstance3D.new()
	isi.mesh = _mesh_gorden[0.375 if ganti > 0.0 else 0.150][0]
	isi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	isi.visibility_range_end = 24.0
	add_child(isi)
	for d: Array in ([[0.375, 0.0, ganti], [0.150, ganti, 0.0]] if ganti > 0.0 else [[0.150, 0.0, 0.0]]):
		var g := MeshInstance3D.new()
		g.mesh = _mesh_gorden[d[0]][1]
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.visibility_range_begin = d[1]
		g.visibility_range_end = d[2]
		add_child(g)
		_gorden_luar.append(g)
	for l: LampuRumah in Jelajah.ini.lampu[ruangnya]:
		l.berubah.connect(_terangi)
	_terangi()

func _terangi() -> void:
	var ya := false
	for l: LampuRumah in Jelajah.ini.lampu[_ruang()]:
		ya = ya or l.terang()
	for g in _gorden_luar:
		g.material_override = Rakit.bahan("cukil_nyala", Color(1.0, 0.80, 0.42)) if ya else load("res://Art/bahan/cukil_dalam.tres")

static func buat_gorden(luar: bool, celah: float = 0.150) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var acak := RandomNumberGenerator.new()
	acak.seed = 41
	var arah := 1.0 if luar else -1.0
	# dua helai di samping dan satu lambrekin di atas, masing-masing berlipat-lipat
	for d: Array in [[-0.475, -celah, 0.045, 1.115, 7], [celah, 0.475, 0.045, 1.115, 7], [-0.475, 0.475, 0.855, 1.118, 17]]:
		var n: int = d[4]
		var lebar := (float(d[1]) - float(d[0])) / n
		for i in n:
			var x0 := float(d[0]) + lebar * i
			var x1 := x0 + lebar
			var z0 := -0.075 - (0.016 if i % 2 == 0 else 0.0) - (0.02 if n > 10 else 0.0)
			var z1 := -0.075 - (0.0 if i % 2 == 0 else 0.016) - (0.02 if n > 10 else 0.0)
			var y0 := float(d[2]) + acak.randf_range(0.0, 0.03)
			var y1 := float(d[3])
			var terang := (0.92 if i % 2 == 0 else 0.62) * acak.randf_range(0.92, 1.05)
			var warna := Color(0.86, 0.80, 0.64) * terang
			warna.a = 1.0
			var sudut := [Vector3(x0, y0, z0), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x0, y1, z0)]
			var urut := [0, 2, 1, 0, 3, 2] if luar else [0, 1, 2, 0, 2, 3]
			for q: int in urut:
				st.set_color(warna)
				st.set_normal(Vector3(0, 0, arah))
				st.set_uv(Vector2((sudut[q] as Vector3).y, (sudut[q] as Vector3).x))
				st.add_vertex(sudut[q])
	var m := st.commit()
	m.surface_set_material(0, load("res://Art/bahan/cukil_dalam.tres"))
	return m

func _tampak(n: String, ya: bool) -> void:
	var b := Aset.bagian(_model, n)
	if b:
		b.visible = ya

## Jalusi luar selalu disingkap; daun kacanya mengikuti keadaan.
func _susun(lama: float) -> void:
	_model.visible = true
	_utuh.visible = false
	var tw: Tween = null
	for d: Array in [["Jalusi_Kiri", -1.0, 1.0], ["Jalusi_Kanan", 1.0, 1.0], ["Daun_Kiri", 1.0, 0.0], ["Daun_Kanan", -1.0, 0.0], ["Kaca_Kiri", 1.0, 0.0], ["Kaca_Kanan", -1.0, 0.0], ["Pecahan_Kiri", 1.0, 0.0], ["Pecahan_Kanan", -1.0, 0.0]]:
		var b := Aset.bagian(_model, d[0])
		if b == null:
			continue
		var sudut := 0.0
		if float(d[2]) > 0.0:
			sudut = deg_to_rad(158.0) * float(d[1])
		elif terbuka:
			sudut = deg_to_rad(96.0) * float(d[1])
		if lama <= 0.0:
			b.rotation.y = sudut
		else:
			if tw == null:
				tw = create_tween().set_parallel()
			tw.tween_property(b, "rotation:y", sudut, lama).set_trans(Tween.TRANS_SINE)
	_tampak("Kaca_Kiri", not pecah)
	_tampak("Kaca_Kanan", not pecah)
	_tampak("Pecahan_Kiri", pecah)
	_tampak("Pecahan_Kanan", pecah)
	_tampak("Pecahan", pecah)
	if tw:
		tw.finished.connect(_satukan)
	else:
		_satukan()
	Benda.nyalakan_badan(_kaca, not (terbuka or pecah) or dipalang)
	_kaca.collision_layer = LAPIS_BENDA if dipalang else LAPIS_KACA       # papan juga menutup pandangan

func _satukan() -> void:
	if terbuka or pecah:
		return
	var kunci := _model.get_meta("dalam", false) as bool
	if not _mesh_utuh.has(kunci):
		_mesh_utuh[kunci] = Aset.gabung(_model)
	_utuh.mesh = _mesh_utuh[kunci]
	_utuh.visible = true
	_model.visible = false

func palangi(bunyi: bool = true) -> void:
	dipalang = true
	terbuka = false
	if _papan == null:
		_papan = Aset.buat("Palang")
		add_child(_papan)
		_papan.position = Vector3(0, 0.0, 0.07)
	if bunyi:
		Bunyi.di(titik(), "paku", 0.0, 60.0)
	_susun(0.0)

func di_dalam(titik_dunia: Vector3) -> bool:
	return to_local(titik_dunia).z < 0.0

func bisa_dilewati() -> bool:
	return (terbuka or pecah) and not dipalang and not teralis

func ajakan(p: PemainJelajah) -> String:
	var dalam := di_dalam(p.player_body.global_position)
	if dipalang:
		if dalam:
			return Cerita.t("jendela_dipaku")
		return Cerita.t("cungkil_papan" if Jelajah.ini.punya("tojok") else "jendela_dipaku")
	if teralis:
		return Cerita.t("teralis")
	if bisa_dilewati():
		return Cerita.t("panjat_jendela") if _cukup_tinggi(p) else Cerita.t("terlalu_tinggi")
	if dalam:
		return Cerita.t("buka_jendela")
	return Cerita.t("cungkil_jendela" if Jelajah.ini.punya("tojok") else "digerendel")

func tahan(p: PemainJelajah) -> float:
	var dalam := di_dalam(p.player_body.global_position)
	if dipalang:
		return 2.4 if not dalam and Jelajah.ini.punya("tojok") else -1.0
	if teralis:
		return -1.0
	if bisa_dilewati():
		return 0.0 if _cukup_tinggi(p) else -1.0
	if dalam:
		return 0.0
	return 1.5 if Jelajah.ini.punya("tojok") else -1.0

## Ambangnya paling tinggi satu setengah meter di atas kaki; selebihnya perlu pijakan.
func _cukup_tinggi(p: PemainJelajah) -> bool:
	return global_position.y - p.player_body.global_position.y < PemainJelajah.PANJAT + 0.05

func pakai(p: PemainJelajah) -> void:
	if tahan(p) < 0.0:
		if not (dipalang or teralis or bisa_dilewati()):
			Bunyi.di(titik(), "pintu_kunci", -12.0, 14.0, 1.4)
		return
	if dipalang:
		dipalang = false
		if _papan:
			_papan.queue_free()
			_papan = null
		Jelajah.ini.data["paku"].erase(id)
		terbuka = pecah
		Bunyi.di(titik(), "cungkil", -2.0, 40.0)
		NoiseManager.emit_noise(global_position, 13.0, "cungkil")
		_susun(0.2)
		return
	if bisa_dilewati():
		_lewati(p)
		return
	terbuka = true
	oleh_pemain = true
	Bunyi.di(titik(), "jendela", -10.0, 24.0)
	NoiseManager.emit_noise(global_position, 4.0, "jendela")
	_susun(0.35)

func _lewati(p: PemainJelajah) -> void:
	var asal := p.player_body.global_position
	var dari_luar := not di_dalam(asal)
	var ke := to_global(Vector3(0, 0, -0.75 if dari_luar else 0.85))
	ke.y = p.lantai_di(ke, global_position.y + 0.4)
	Jelajah.ini.catat_jejak("jendela", id)
	Bunyi.di(titik(), "tanam", -8.0, 18.0)
	NoiseManager.emit_noise(global_position, 4.0, "jendela")
	var ambang := global_position + Vector3.UP * 0.04
	p.jalankan([asal, Vector3(asal.x, maxf(asal.y, ambang.y - 0.7), asal.z).lerp(ambang, 0.35), ambang, ke], 0.85, 0.62)

func pecahkan() -> void:
	if pecah:
		return
	pecah = true
	oleh_pemain = true
	Bunyi.di(titik(), "kaca", 2.0, 60.0)
	NoiseManager.emit_noise(global_position, 24.0, "kaca")
	_susun(0.0)

func _kena(keras: float) -> void:
	if dipalang:
		Bunyi.di(titik(), "taruh", -4.0, 30.0)
		NoiseManager.emit_noise(titik(), 9.0, "ketuk")
	elif keras > 3.0:
		pecahkan()

## Mandor menutupnya kembali. Kaca yang pecah baru dipaku pada malam berikutnya.
func tutup() -> void:
	if terbuka:
		terbuka = false
		Bunyi.di(titik(), "jendela", -8.0, 24.0, 0.9)
	oleh_pemain = false
	_susun(0.3)
