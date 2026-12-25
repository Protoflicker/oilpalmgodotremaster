class_name KenanganLayang
extends Node
## Juli 1997: Bapak berangkat kerja, dan anaknya lari di belakang bus sambil menerbangkan layangan.
## Matahari ada di belakang, jadi bayangan layangannya jatuh ke jalan di depan. Makin tinggi
## layangannya, makin jauh bayangan itu, sampai ke atap bus.

const JALUR := 25.0                    # z jalur bus
const BUS := -33.0                     # x bus waktu menunggu
const UJUNG := 78.0                    # kalau bus sampai di sini, tidak ada gunanya mengejar lagi
const CUKUP := 26.0                    # tali sepanjang ini mengangkat layangannya sampai terlihat dari bus
const JATUH := Vector2(1.187, 0.104)   # geseran bayangan ke x dan z untuk tiap meter ketinggian
const RENDAH := deg_to_rad(14.0)
const TINGGI := deg_to_rad(62.0)
const PANJANG := 42.0
const BESAR := 1.5

var k: Kenangan
var j: Jelajah
var _fase := ""                        # "", "berangkat", "lari", "pergi"
var _bus: Node3D
var _mesin: AudioStreamPlayer3D
var _laju_bus := 0.0
var _bapak: Tokoh
var _ibu: Tokoh
var _layang: Node3D
var _bayang: MeshInstance3D
var _benang: MeshInstance3D
var _kaleng: Node3D
var _garis: ImmediateMesh
var _tali := 4.0                       # meter yang sudah diulur
var _angkat := 0.35                    # 0 hampir jatuh .. 1 tinggi
var _hembus := 0.0                     # sisa detik angin kencang
var _ke_hembus := 1.2
var _tegang := 0.3
var _umur := 0.0
var _lama := 0.0                       # detik sejak bus jalan
var _kena := 0.0                       # detik bayangannya ada di atas bus
var _bunyi := 0.0


func siapkan() -> void:
	k.suara("bird.ogg", -13.0)
	k.suara("kenangan.ogg", -12.0, "Music")
	_buat_bus()
	_bapak = k.hadirkan("sarman", Medan.di(-42.6, 17.3), deg_to_rad(-76.0), "Jongkok")
	_ibu = k.hadirkan("ibu", Medan.di(-45.2, 15.2), deg_to_rad(16.0))
	var tas := Tempat._taruh(j, "Tas", Medan.di(-42.1, 17.9), 40.0)
	tas.name = "TasBapak"
	k.pindahkan(Medan.di(-44.1, 17.7, 0.05), deg_to_rad(-76.0), 0.05)
	_buat_layangan()
	j.badan.tangan.set_process(false)      # satu-satunya yang dikerjakan di sini adalah mengulur tali


func _buat_bus() -> void:
	_bus = Aset.buat("Bus")
	j.add_child(_bus)
	_bus.position = Medan.di(BUS, JALUR)
	_bus.rotation.y = PI * 0.5
	var pintu := Aset.bagian(_bus, "Pintu")
	if pintu:
		pintu.rotation.y = deg_to_rad(-82.0)
	Tempat._padat(_bus, [[Vector3(2.5, 2.4, 6.3), Vector3(0, 1.6, 0)]])
	var supir := Tokoh.buat("supir")
	_bus.add_child(supir)
	supir.position = Vector3(-0.58, 0.62, 1.72)
	supir.main("Nyetir")
	k.orang["supir"] = supir
	_mesin = k.suara_di(_bus, Vector3(0, 1, 2.4), "mesin", -9.0, 7.0, 110.0)


func _buat_layangan() -> void:
	_layang = Aset.buat("Layangan")
	j.add_child(_layang)
	_layang.scale = Vector3.ONE * BESAR
	_layang.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for m in _layang.find_children("*", "GeometryInstance3D", true, false):
		(m as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_layang.global_position = _tangan() + Vector3(-3.4, 1.8, 0.2)
	# bayangannya: satu bidang belah ketupat yang rebah di jalan
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var titik := [Vector3(1.15, 0, 0), Vector3(0.1, 0, 0.62), Vector3(-0.95, 0, 0), Vector3(0.1, 0, -0.62)]
	for t: Array in [[0, 1, 2], [0, 2, 3]]:
		for n: int in t:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(titik[n].x, titik[n].z))
			st.set_color(Color.WHITE)
			st.add_vertex(titik[n])
	_bayang = MeshInstance3D.new()
	_bayang.mesh = st.commit()
	_bayang.material_override = _polos(Cetak.tinta().lerp(Cukil.aktif["haze"], 0.12))
	_bayang.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bayang.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	j.add_child(_bayang)
	_garis = ImmediateMesh.new()
	_benang = MeshInstance3D.new()
	_benang.mesh = _garis
	_benang.material_override = _polos(Cetak.tinta())
	_benang.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_benang.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_benang.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 120, 400))
	j.add_child(_benang)
	# gulungan talinya: kaleng susu di tangan kanan
	_kaleng = Node3D.new()
	j.pemain.camera_node.add_child(_kaleng)
	_kaleng.position = Vector3(0.27, -0.25, -0.48)
	_kaleng.rotation_degrees = Vector3(12, 0, 78)
	Rakit.tabung(_kaleng, 0.034, 0.12, Vector3.ZERO, Color("#8d897b"))
	Rakit.tabung(_kaleng, 0.041, 0.07, Vector3.ZERO, Color("#b5aa8c"))


static func _polos(warna: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = warna
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


# ===================== JALANNYA =====================
func jalankan() -> void:
	await k.bicara("k97_awal", {"kunci": false})
	if not is_inside_tree() or k.berakhir:
		return
	var tas := j.get_node_or_null("TasBapak") as Node3D
	if tas:
		tas.queue_free()
	_bapak.pegang(Aset.buat("Tas"), Vector3(0, 0.05, 0), Vector3(0, 0, 180))
	k.tujuan = "lari"
	_fase = "berangkat"
	j.pemain.lock_input(false)
	var tepi := _bus.position + Vector3(2.35, 0, -2.5)
	await _bapak.susuri([Medan.di(-43.0, 18.6), Medan.di(-43.0, 21.2), Vector3(tepi.x, 0, tepi.z)], 2.5)
	if not is_inside_tree() or k.berakhir:
		return
	# naik ke pintunya, lalu berdiri di situ menghadap ke belakang
	_bapak.reparent(_bus)
	_bapak.main("Jalan", 1.2)
	var tw := create_tween()
	tw.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(_bapak, "position", Vector3(1.42, 0.35, 2.3), 0.7)
	tw.parallel().tween_property(_bapak, "rotation:y", PI + 0.5, 0.7)
	await tw.finished
	if not is_inside_tree() or k.berakhir:
		return
	_bapak.main("Diam")
	Bunyi.di(_bus.position, "klakson", -2.0, 90.0)
	await k.tunggu(0.7)
	if is_inside_tree() and not k.berakhir:
		_fase = "lari"


func _tangan() -> Vector3:
	return j.pemain.camera_node.global_transform * Vector3(0.27, -0.21, -0.5)


func _physics_process(delta: float) -> void:
	if _fase not in ["lari", "pergi"]:
		return
	_lama += delta
	var aku := j.badan.global_position.x
	var mau := 13.0
	if _fase == "lari":                    # busnya sedikit di depan bayangan, sampai talinya cukup panjang
		var jarak := maxf(_bayang.position.x - aku + (1.0 - smoothstep(10.0, CUKUP + 3.0, _tali)) * 7.0, 8.0)
		mau = clampf(maxf(j.badan.velocity.x, 0.0) * 0.8 + 1.0 + (jarak - _bus.position.x + aku) * 0.9, 1.4, 8.0)
	_laju_bus = move_toward(_laju_bus, mau, delta * (6.0 if _fase == "lari" else 2.2))
	_bus.position.x += _laju_bus * delta
	_bus.position.y = 0.02 * sin(_lama * 11.0) * clampf(_laju_bus / 5.0, 0.0, 1.0)
	_mesin.pitch_scale = 0.9 + _laju_bus * 0.07
	if _fase == "lari" and (_kena > 0.55 or _bus.position.x > UJUNG or _lama > 80.0):
		_terlihat()


## Bapak melihat layangannya. Busnya tancap gas, dan sesudah itu tinggal dipanggil Ibu.
func _terlihat() -> void:
	_fase = "pergi"
	j.hud.hapus_ajakan()
	k.tujuan = ""
	_bapak.main("Lambai")
	Bunyi.di(_bapak.mulut(), "siul", 6.0, 140.0)
	await k.tunggu(1.7)
	if not is_inside_tree() or k.berakhir:
		return
	Bunyi.di(_bus.position, "klakson", 0.0, 140.0)
	await k.tunggu(5.2)
	if not is_inside_tree() or k.berakhir:
		return
	await k.dengarkan([["ibu_jauh", "That's enough, come back! Your breakfast's getting cold!", "Sudah, Nak, sini! Sarapannya keburu dingin!"]])
	if is_inside_tree():
		k.tutup(2.6, Color(Cukil.aktif["kertas"]))


# ===================== LAYANGAN =====================
func _process(delta: float) -> void:
	if _layang == null:
		return
	_umur += delta
	j.pemain.stamina = PlayerController.STAMINA_MAX
	var v := Vector2(j.badan.velocity.x, j.badan.velocity.z).length()
	var lari := clampf(v / 5.4, 0.0, 1.0)
	_ke_hembus -= delta
	if _ke_hembus <= 0.0:
		_ke_hembus = randf_range(2.4, 3.2)
		_hembus = randf_range(1.4, 1.9)
	_hembus = maxf(_hembus - delta, 0.0)
	var kencang := _hembus > 0.0 and (lari > 0.3 or _fase == "berangkat")
	_tegang = move_toward(_tegang, 1.0 if kencang else 0.35 * lari, delta * 4.0)
	_ulur(delta, kencang)
	var mau := 0.3 + 0.7 * lari
	if _fase == "lari" and _bayang.position.x > _bus.position.x + 0.8:
		_angkat = maxf(_angkat - delta * 0.9, 0.2)     # bayangannya sudah sampai; jangan melewati busnya
	else:
		_angkat = move_toward(_angkat, mau, delta * (0.36 if mau > _angkat else 0.10))
	var naik := lerpf(RENDAH, TINGGI, _angkat)
	var tangan := _tangan()
	var goyang := sin(_umur * 0.9) * 0.05 * _tali
	var tinggi := sin(naik) * _tali
	# angin meniupnya ke belakang; makin dekat ke bus bayangannya makin lurus ke jalur bus
	var ke_bus := absf(_bayang.position.x - _bus.position.x)
	var z := lerpf(tangan.z, JALUR, smoothstep(16.0, 4.0, ke_bus)) - tinggi * JATUH.y + goyang
	var tuju := Vector3(tangan.x - cos(naik) * _tali, tangan.y + tinggi + sin(_umur * 1.7) * 0.02 * _tali, z)
	_layang.global_position = _layang.global_position.lerp(tuju, 1.0 - exp(-delta * 3.6))
	var dari := _layang.global_position
	var arah := (tangan - dari).normalized()
	_layang.global_basis = Basis.looking_at(-arah, Vector3.UP) * Basis(Vector3.RIGHT, -0.35) * Basis(Vector3.BACK, sin(_umur * 2.3) * 0.16 + goyang * 0.04)
	_layang.scale = Vector3.ONE * BESAR
	_taruh_bayangan(dari, delta)
	_gambar_benang(tangan, dari + _layang.global_basis.y * 0.02)


func _ulur(delta: float, kencang: bool) -> void:
	if _fase not in ["berangkat", "lari"] or j.hud.menutupi():
		return
	var ditekan := Input.is_action_pressed("harvest") or Input.is_action_pressed("shoot")
	var batas := 7.0 if _fase == "berangkat" else PANJANG
	if ditekan and _tali < batas:
		_tali = minf(_tali + (4.6 if kencang else 0.8) * delta, batas)
		if not kencang:
			_angkat = move_toward(_angkat, 0.1, delta * 0.4)
		_kaleng.rotate_object_local(Vector3.UP, delta * (26.0 if kencang else 6.0))
		_bunyi -= delta
		if _bunyi <= 0.0 and kencang:
			_bunyi = 0.34
			Bunyi.ui("tali", -15.0, randf_range(1.2, 1.4))
	if _tali < batas and _tegang > 0.5:
		j.hud.ajak(Cerita.t("ulur"), Settings.nama_tombol("harvest"), true)
	else:
		j.hud.hapus_ajakan()


func _taruh_bayangan(dari: Vector3, delta: float) -> void:
	var x := dari.x + dari.y * JATUH.x
	var z := dari.z + dari.y * JATUH.y
	var tanah := Medan.tinggi(x, z)
	var h := dari.y - tanah
	x = dari.x + h * JATUH.x
	z = dari.z + h * JATUH.y
	var di_bus := absf(x - _bus.position.x) < 3.1 and absf(z - _bus.position.z) < 1.3
	_bayang.global_position = Vector3(x, 3.16 if di_bus else tanah + 0.05, z)
	_bayang.global_basis = Basis(Vector3.UP, sin(_umur * 2.3) * 0.2)
	_kena = _kena + delta if absf(x - _bus.position.x) < 2.9 and _tali > CUKUP and _fase == "lari" else 0.0


## Talinya: pita tipis yang selalu menghadap kamera, melendut kalau kendor.
func _gambar_benang(a: Vector3, b: Vector3) -> void:
	const N := 14
	var kamera := j.pemain.camera_node.global_position
	var lendut := _tali * lerpf(0.10, 0.012, _tegang)
	_garis.clear_surfaces()
	_garis.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var arah := (b - a).normalized()
	for i in N + 1:
		var u := float(i) / N
		var p := a.lerp(b, u) - Vector3.UP * lendut * 4.0 * u * (1.0 - u)
		var ke := p - kamera
		var samping := arah.cross(ke).normalized() * (0.0012 + ke.length() * 0.00085)
		_garis.surface_set_normal(Vector3.UP)
		_garis.surface_add_vertex(p - samping)
		_garis.surface_set_normal(Vector3.UP)
		_garis.surface_add_vertex(p + samping)
	_garis.surface_end()
