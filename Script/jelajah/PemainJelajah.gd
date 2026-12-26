class_name PemainJelajah
extends PlayerController
## Pemain di rumah mandor: gerak dasarnya sama dengan di kebun, ditambah memanjat tepian, melewati
## jendela dan tangga, membawa dan menumpuk benda, serta bersembunyi di lemari.

const PANJAT := 1.5                    # tepian setinggi ini masih bisa dipanjat
const PANJAT_LAMA := 0.34
const KANTONG := 5
const KERIKIL_BARU := 4.0              # detik di tanah luar sampai satu kerikil lagi terpungut
const JANGKAU_TARUH := 2.3
const EGREK_POSISI := Vector3(0.45, -0.25, -1.4)
const EGREK_PUTAR := Vector3(-45.5, -70, 80)
const TOJOK_POSISI := Vector3(0.215, -0.15, -0.735)
const TOJOK_PUTAR := Vector3(51.5, 90.0, 82.0)
const KECIL_MATA := 0.71                # umur tujuh tahun
const KECIL_LAJU := 0.78

var bawaan: Angkat = null
var terang := 0.0                      # cahaya lampu yang mengenai badan, 0..1
var lantai := "tanah"                  # "tanah", "kayu", "semen", atau "besi"
var duduk := false                     # di bangku: hanya bisa menoleh

var _memegang_ketapel := false
var _jalur: Array[Vector3] = []        # gerak yang dijalankan sendiri: panjat, tangga, jendela
var _jalur_waktu := 0.0
var _jalur_lama := 1.0
var _jalur_badan := 1.0
var _lambat := 0.0
var _jatuh := 0.0
var _dorong := Vector3.ZERO
var _waktu_batu := 0.0
var _waktu_terang := 0.0
var _bayang: Node3D = null
var _bayang_bahan: ShaderMaterial = null
var _titik_taruh := Vector3.INF
var _putar_taruh := 0.0
var _bisa_taruh := false
var _alat_kerja: Dictionary = {}       # nama -> model di tangan
var _kerja := ""
var _maju_kerja := 0.0
var _waktu_kerja := 0.0


func _ready() -> void:
	super()
	player_body.collision_mask = Benda.LAPIS_PADAT
	var egrek_node := camera_node.get_node("Egrek") as Node3D
	var tojok_node := camera_node.get_node("Tojok") as Node3D
	for n: Node3D in [egrek_node, tojok_node, ketapel_node]:
		n.visible = false
	var g := Aset.buat("Gunting_Besi", true)
	var e := Aset.buat("Engkol_Lepas", true)
	for n: Node3D in [g, e]:
		camera_node.add_child(n)
		n.visible = false
	_alat_kerja = {"tojok": tojok_node, "egrek": egrek_node, "gunting": g, "engkol": e}
	_waktu_batu = KERIKIL_BARU


func _boleh_masukan() -> bool:
	return super() and Jelajah.ini != null and not Jelajah.ini.hud.menutupi()


# ===================== MASUKAN =====================
func _unhandled_input(event: InputEvent) -> void:
	if not _boleh_masukan():
		return
	if event is InputEventMouseMotion:
		_putar_mouse(event as InputEventMouseMotion)
	elif duduk:
		return
	elif event.is_action_pressed("jump"):
		if not _coba_panjat():
			_tunda_lompat = TUNGGU_LOMPAT
	elif event.is_action_pressed("crouch") and Settings.crouch_toggle:
		_jongkok_tetap = not _jongkok_tetap
	elif Settings.sprint_toggle and Settings.baru_ditekan(event, "sprint"):
		_lari_tetap = not _lari_tetap
	elif event.is_action_pressed("tool_1") or event.is_action_pressed("tool_2") or event.is_action_pressed("tool_3") \
			or event.is_action_pressed("tool_next") or event.is_action_pressed("tool_prev"):
		pilih_ketapel(not _memegang_ketapel)
	elif event.is_action_pressed("flashlight"):
		toggle_flashlight()
	elif event.is_action_pressed("throw_stone"):
		throw_stone()
	elif event.is_action_pressed("drop_load"):
		taruh()


## Gerakan kecil waktu tangannya mengambil atau mencungkil sesuatu.
func hentakkan() -> void:
	_hentak.y -= 0.04


## Pada malam terakhir tangannya dipakai untuk kotak surat, lalu untuk gerobaknya.
func tangan_penuh() -> bool:
	return Jelajah.ini.akhir != null and Jelajah.ini.akhir.tangan_penuh()


func pilih_ketapel(ya: bool) -> void:
	if ya and (not Jelajah.ini.punya("ketapel") or bawaan != null or tangan_penuh()):
		return
	if ya == _memegang_ketapel:
		return
	_memegang_ketapel = ya
	_ganti = 0.0
	ketapel_node.visible = ya
	Bunyi.ui("semak", -20.0, 1.5)


func is_ketapel_active() -> bool:
	return _memegang_ketapel


# ===================== GERAK =====================
func _physics_process(delta: float) -> void:
	if player_body == null:
		return
	_lambat = maxf(_lambat - delta, 0.0)
	_jatuh = maxf(_jatuh - delta, 0.0)
	_atur_kantong(delta)
	if not _jalur.is_empty():
		_undak_lalu = _undak
		_undak = lerpf(_undak, 0.0, 1.0 - exp(-delta * 13.0))
		_ikut_jalur(delta)
		return
	super(delta)
	if _dorong.length() > 0.2 and semak == null:
		player_body.move_and_collide(_dorong * delta)
		_dorong = _dorong.lerp(Vector3.ZERO, 1.0 - exp(-delta * 6.0))


func faktor_langkah() -> float:
	if _jatuh > 0.0 or duduk:
		return 0.0
	var f := 0.45 if _lambat > 0.0 else 1.0
	if Jelajah.kenangan == "k97":
		f *= KECIL_LAJU
	if bawaan != null and bawaan.besar():
		f *= 0.86
	if Jelajah.ini.akhir != null:
		f *= Jelajah.ini.akhir.faktor_langkah()
	return f


func sedang_lewat() -> bool:
	return not _jalur.is_empty()


## Pindahkan badan sepanjang titik-titik ini selama `lama` detik. tinggi < 0.8: sambil membungkuk.
func jalankan(titik: Array, lama: float, tinggi: float = 1.0) -> void:
	_jalur.assign(titik)
	_jalur_waktu = 0.0
	_jalur_lama = maxf(lama, 0.05)
	_jalur_badan = tinggi
	player_body.velocity = Vector3.ZERO
	_tunda_lompat = 0.0


func _ikut_jalur(delta: float) -> void:
	_jalur_waktu = minf(_jalur_waktu + delta / _jalur_lama, 1.0)
	var total := 0.0
	for i in _jalur.size() - 1:
		total += _jalur[i].distance_to(_jalur[i + 1])
	var s := smoothstep(0.0, 1.0, _jalur_waktu) * total
	var letak := _jalur[_jalur.size() - 1]
	for i in _jalur.size() - 1:
		var l := _jalur[i].distance_to(_jalur[i + 1])
		if s <= l and l > 0.0:
			letak = _jalur[i].lerp(_jalur[i + 1], s / l)
			break
		s -= l
	player_body.global_position = letak
	player_body.rotation.y = yaw
	is_moving = true
	_kuat_goyang = move_toward(_kuat_goyang, 0.0, delta * 5.0)
	_jongkok = move_toward(_jongkok, 1.0 if _jalur_badan < 0.8 else 0.0, delta * 5.0)
	if _jalur_waktu < 1.0:
		return
	_jalur.clear()
	player_body.velocity = Vector3.ZERO
	_tadi_di_lantai = true
	# di kolong tidak bisa berdiri: tetap jongkok di sana
	_bentuk.height = TINGGI_JONGKOK
	_tabrak.position.y = TINGGI_JONGKOK * 0.5
	if _bisa_berdiri():
		_bentuk.height = TINGGI_BERDIRI
		_tabrak.position.y = TINGGI_BERDIRI * 0.5
	else:
		_jongkok = 1.0


## Muat berdiri (atau jongkok) di titik ini.
func _muat(kaki: Vector3, tinggi: float) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var b := CapsuleShape3D.new()
	b.radius = JARI_BADAN - 0.04
	b.height = tinggi
	q.shape = b
	q.collision_mask = Benda.LAPIS_PADAT
	q.exclude = [player_body.get_rid()]
	q.transform = Transform3D(Basis(), kaki + Vector3.UP * (tinggi * 0.5 + 0.02))
	return player_body.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func _sinar_ke(dari: Vector3, ke: Vector3, mask: int = Benda.LAPIS_PADAT, dalam: bool = false) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(dari, ke, mask, [player_body.get_rid()])
	q.hit_from_inside = dalam
	return player_body.get_world_3d().direct_space_state.intersect_ray(q)


## Tinggi lantai di bawah titik ini, mencari ke bawah mulai dari y.
func lantai_di(p: Vector3, y: float) -> float:
	var k := _sinar_ke(Vector3(p.x, y, p.z), Vector3(p.x, y - 5.0, p.z))
	return (k["position"] as Vector3).y if k else p.y


## Tepian setinggi lutut sampai dada di depan badan dinaiki; pagar tipis dilompati sekalian.
func _coba_panjat() -> bool:
	if semak != null or not _jalur.is_empty() or _jatuh > 0.0 or bawaan != null:
		return false
	var kaki := player_body.global_position
	var maju := Basis(Vector3.UP, yaw) * Vector3.FORWARD
	for jarak: float in [0.42, 0.58, 0.76, 0.94]:
		var p := kaki + maju * jarak
		var k := _sinar_ke(Vector3(p.x, kaki.y + PANJAT + 0.3, p.z), Vector3(p.x, kaki.y + 0.4, p.z), Benda.LAPIS_PADAT, true)
		if not k:
			continue
		if (k["normal"] as Vector3).y < 0.7:
			return false                       # dinding, atau tepian yang terlalu tinggi
		var atas: Vector3 = k["position"]
		var h := atas.y - kaki.y
		if h > PANJAT + 0.07 or not _muat(kaki + Vector3.UP * (h + 0.04), TINGGI_JONGKOK):
			return false
		var lama := PANJAT_LAMA + h * 0.16
		# pagar tipis dilompati sekalian; yang cukup tebal untuk berdiri (peti, palet) dinaiki
		var dalam := p + maju * 0.30
		var t := _sinar_ke(Vector3(dalam.x, atas.y + 0.15, dalam.z), Vector3(dalam.x, atas.y - 0.12, dalam.z), Benda.LAPIS_PADAT)
		var balik := p + maju * 0.62
		var b := _sinar_ke(Vector3(balik.x, atas.y + 0.2, balik.z), Vector3(balik.x, kaki.y - 0.7, balik.z), Benda.LAPIS_PADAT, true)
		var turun: Vector3 = b["position"] if b else Vector3.ZERO
		if not t and b and (b["normal"] as Vector3).y > 0.7 and turun.y < atas.y - 0.45 and _muat(turun, TINGGI_JONGKOK):
			jalankan([kaki, kaki + Vector3.UP * h * 0.8, atas + Vector3.UP * 0.04, turun], lama + 0.16, 0.62)
		else:
			var tujuan := atas + maju * 0.16
			if not _muat(tujuan, TINGGI_JONGKOK):
				tujuan = atas
				if not _muat(tujuan, TINGGI_JONGKOK):
					continue
			if not b:
				return false                   # tepian tipis dengan jurang di baliknya
			jalankan([kaki, kaki + Vector3.UP * h * 0.85, kaki + Vector3.UP * (h + 0.05) + maju * 0.12, tujuan], lama, 0.62 if h > 0.85 else 1.0)
		Bunyi.ui("tanam", -12.0, 1.1)
		NoiseManager.emit_noise(kaki, 4.0, "panjat")
		return true
	return false


# ===================== LANGKAH DAN KERIKIL =====================
func _jenis_lantai() -> String:
	var p := player_body.global_position
	var naik := p.y - Medan.tinggi(p.x, p.z)
	var r := Jelajah.ini.ruang_di(p)
	if not r.is_empty():
		match r["gaya"]:
			"beton", "kantor", "dapur", "mandi":
				return "semen"
			"pabrik":
				return "besi" if naik > 1.4 else "semen"
		return "semen" if r["bangunan"] in ["gudang", "genset"] and naik < 1.0 else "kayu"
	if naik < 0.3:
		return "tanah"
	var a := p - Jelajah.RUMAH
	return "besi" if (a.x < -7.6 and a.x > -11.0 and naik > 2.0) or naik > 6.0 else "kayu"


## Di dalam kali langkahnya berat, dan berbunyi.
func _atur_air() -> void:
	var p := player_body.global_position
	var basah := p.y < Medan.AIR_KALI - 0.12 and Medan.jarak_kali(p.x, p.z) < 5.0
	if basah != player_body.is_in_water:
		if basah:
			player_body.apply_water_slowdown(0.42)
		else:
			player_body.remove_water_slowdown()


func _bunyi_langkah() -> String:
	return {"kayu": "langkah_kayu", "besi": "langkah_besi"}.get(lantai, "langkah")


func _redam_langkah() -> float:
	return 1.35 if lantai == "besi" else 1.0


func kapasitas_batu() -> int:
	return KANTONG


func _atur_kantong(delta: float) -> void:
	lantai = _jenis_lantai()
	_atur_air()
	if batu >= KANTONG or lantai != "tanah" or not player_body.is_on_floor():
		return
	_waktu_batu -= delta
	if _waktu_batu <= 0.0:
		_waktu_batu = KERIKIL_BARU
		batu += 1


func throw_stone() -> void:
	var n := batu
	super()
	if batu < n:
		Jelajah.ini.mandor.catat_lemparan(player_body.global_position)


func _kabar(kunci: String, gagal: bool = true) -> void:
	if kunci == "no_stones":
		Jelajah.ini.hud.kabar(Cerita.t("k_batu_habis"), 2.6)
	if gagal:
		Bunyi.ui("saklar", -8.0, 0.7)


## Batu ketapel juga memecahkan lampu, kaca, botol, dan guci.
func _sapuan_ketapel() -> Dictionary:
	Jelajah.ini.mandor.catat_lemparan(player_body.global_position)
	var asal := camera_node.global_position
	var arah := -camera_node.global_basis.z
	var kena := _sinar_ke(asal, asal + arah * KETAPEL_RANGE)
	var batas := asal.distance_to(kena["position"]) if kena else KETAPEL_RANGE
	for l in get_tree().get_nodes_in_group("lampu"):
		var lampu := l as LampuRumah
		var ke := lampu.cahaya.global_position - asal
		if lampu.pecah or ke.length() > batas + 0.5:
			continue
		if arah.angle_to(ke) - atan(0.12 / maxf(ke.length(), 0.4)) < deg_to_rad(2.4):
			lampu.pecahkan()
			NoiseManager.emit_noise(lampu.global_position, 15.0, "kaca")
			return {}
	var m := Jelajah.ini.penjaga()
	if m and m.visible:
		var ke := m.global_position + Vector3.UP * 1.2 - asal
		if ke.length() < batas + 0.6 and arah.angle_to(ke) - atan(0.42 / maxf(ke.length(), 0.5)) < deg_to_rad(3.0):
			return {"musuh": m}
	if kena:
		var badan := kena["collider"] as Node
		if badan and badan.has_method("kena_lempar"):
			badan.call("kena_lempar", 12.0)
			return {}
		return {"titik": kena["position"]}
	return {}


# ===================== MEMBAWA BENDA =====================
func angkat(b: Angkat) -> void:
	if bawaan != null or semak != null:
		return
	pilih_ketapel(false)
	bawaan = b
	b.ambil()
	b.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_buat_bayang(b.ukuran())


func _buat_bayang(u: Vector3) -> void:
	_hapus_bayang()
	_bayang = Node3D.new()
	_bayang.top_level = true
	_bayang.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_bayang)
	_bayang_bahan = Rakit.bahan("cukil_nyala", Cetak.terang())
	const T := 0.014
	for x: float in [-0.5, 0.5]:
		for z: float in [-0.5, 0.5]:
			_rusuk(Vector3(T, u.y, T), Vector3(x * u.x, u.y * 0.5, z * u.z))
	for y: float in [0.0, 1.0]:
		for s: float in [-0.5, 0.5]:
			_rusuk(Vector3(u.x, T, T), Vector3(0, y * u.y, s * u.z))
			_rusuk(Vector3(T, T, u.z), Vector3(s * u.x, y * u.y, 0))


func _rusuk(u: Vector3, p: Vector3) -> void:
	var m := BoxMesh.new()
	m.size = u
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = _bayang_bahan
	mi.position = p
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bayang.add_child(mi)


func _hapus_bayang() -> void:
	if _bayang:
		_bayang.queue_free()
		_bayang = null
	_titik_taruh = Vector3.INF
	_bisa_taruh = false


## Letak benda yang dibawa, dan garis tepi di tempat ia akan ditaruh.
func _susun_bawaan() -> void:
	if bawaan == null:
		return
	if not is_instance_valid(bawaan):
		bawaan = null
		_hapus_bayang()
		return
	var u := bawaan.ukuran()
	var letak := Vector3(0.0, -0.44 - u.y * 0.62, -0.62 - u.z * 0.5) if bawaan.besar() else Vector3(0.30, -0.36 - u.y * 0.4, -0.62)
	bawaan.global_transform = Transform3D(Basis(Vector3.UP, yaw), camera_node.global_transform * letak)
	_hitung_taruh(u)
	if _bayang == null:
		_buat_bayang(u)
	_bayang.visible = _titik_taruh != Vector3.INF and not input_locked
	if _bayang.visible:
		_bayang.global_transform = Transform3D(Basis(Vector3.UP, _putar_taruh), _titik_taruh)
		_bayang_bahan.set_shader_parameter("tint", Cetak.terang() if _bisa_taruh else Cetak.MERAH)


func _hitung_taruh(u: Vector3) -> void:
	_titik_taruh = Vector3.INF
	_bisa_taruh = false
	var asal := camera_node.global_position
	var arah := -camera_node.global_basis.z
	var kena := _sinar_ke(asal, asal + arah * JANGKAU_TARUH)
	var titik: Vector3
	if kena and (kena["normal"] as Vector3).y > 0.7:
		titik = kena["position"]
	else:
		var p: Vector3 = (kena["position"] as Vector3) + (kena["normal"] as Vector3) * (maxf(u.x, u.z) * 0.5 + 0.04) if kena else asal + arah * JANGKAU_TARUH * 0.8
		kena = _sinar_ke(p, p + Vector3.DOWN * 3.2)
		if not kena or (kena["normal"] as Vector3).y < 0.7:
			return
		titik = kena["position"]
	_putar_taruh = yaw
	# menumpuk: menempel di tengah benda di bawahnya
	var alas := kena["collider"] as Angkat
	if alas and alas.besar():
		_putar_taruh = alas.global_rotation.y
		var c := alas.global_position
		if Vector2(c.x - titik.x, c.z - titik.z).length() < 0.34:
			titik = Vector3(c.x, titik.y, c.z)
	_titik_taruh = titik + Vector3.UP * 0.004
	var q := PhysicsShapeQueryParameters3D.new()
	var s := BoxShape3D.new()
	s.size = u * Vector3(0.92, 0.9, 0.92)
	q.shape = s
	q.collision_mask = Benda.LAPIS_PADAT
	q.transform = Transform3D(Basis(Vector3.UP, _putar_taruh), titik + Vector3.UP * (u.y * 0.5 + 0.03))
	_bisa_taruh = player_body.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func bisa_taruh() -> bool:
	return bawaan != null and _bisa_taruh


func taruh() -> bool:
	if not bisa_taruh():
		return false
	var b := bawaan
	b.global_transform = Transform3D(Basis(Vector3.UP, _putar_taruh), _titik_taruh + Vector3.UP * 0.01)
	_lepaskan(Vector3.ZERO)
	Bunyi.ui("taruh", -9.0)
	NoiseManager.emit_noise(b.global_position, 2.5 if is_crouching() else 5.0, "taruh")
	return true


func lempar() -> void:
	if bawaan == null:
		return
	var arah := -camera_node.global_basis.z
	var asal := camera_node.global_position
	var kena := _sinar_ke(asal, asal + arah * 0.9)
	bawaan.global_position = asal + arah * (0.35 if kena else 0.8) - Vector3.UP * bawaan.ukuran().y * 0.5
	_hentak.y += 0.03
	Bunyi.ui("semak", -8.0, 1.2)
	Jelajah.ini.mandor.catat_lemparan(player_body.global_position)
	_lepaskan((arah + Vector3.UP * 0.2).normalized() * (8.0 if bawaan.besar() else 13.0))


## Jatuhkan begitu saja di depan kaki (terkejut, terjerat, atau masuk lemari).
func jatuhkan() -> void:
	if bawaan == null:
		return
	bawaan.global_position = player_body.global_position + Basis(Vector3.UP, yaw) * Vector3(0, 0.6, -0.55)
	_lepaskan(Vector3.ZERO)


func _lepaskan(laju: Vector3) -> void:
	var b := bawaan
	bawaan = null
	_hapus_bayang()
	b.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
	b.reset_physics_interpolation()
	b.lepas(laju)


# ===================== ALAT YANG SEDANG DIPAKAI =====================
## Dipanggil TanganJelajah tiap frame: alat ini sedang bekerja ("" kalau tidak ada).
func kerjakan(nama: String, maju: float) -> void:
	if nama != _kerja:
		if _alat_kerja.has(_kerja):
			(_alat_kerja[_kerja] as Node3D).visible = false
		_kerja = nama if _alat_kerja.has(nama) else ""
		if _kerja != "":
			(_alat_kerja[_kerja] as Node3D).visible = true
			ketapel_node.visible = false
			_ganti = 0.0
		else:
			ketapel_node.visible = _memegang_ketapel
	_maju_kerja = maju


func _gerak_alat(delta: float) -> void:
	super(delta)
	if _kerja == "":
		return
	_waktu_kerja += delta
	var masuk := smoothstep(0.0, 1.0, _ganti)
	var goyang := sin(_waktu_kerja * 15.0) * 0.022
	var bawa := Vector3(-_ayun.x, _ayun.y - 0.5 * (1.0 - masuk), 0.0)
	var n: Node3D = _alat_kerja[_kerja]
	match _kerja:
		"tojok":
			n.position = TOJOK_POSISI + bawa + Vector3(-0.06, 0.03, -0.16 + goyang)
			n.rotation_degrees = TOJOK_PUTAR + Vector3(0, 0, goyang * 160.0)
		"egrek":
			n.position = EGREK_POSISI + bawa + Vector3(0, 0.05 + goyang, 0.3)
			n.rotation_degrees = EGREK_PUTAR
		"gunting":
			n.position = Vector3(0.16, -0.20, -0.62) + bawa + Vector3(0, goyang * 0.6, 0)
			n.rotation_degrees = Vector3(12.0, 96.0, goyang * 300.0)
		"engkol":
			n.position = Vector3(0.10, -0.16, -0.55) + bawa
			n.rotation_degrees = Vector3(0, 20, 90.0 * _maju_kerja)


# ===================== KAMERA =====================
func _process(delta: float) -> void:
	super(delta)
	_susun_bawaan()
	_waktu_terang -= delta
	if _waktu_terang <= 0.0:
		_waktu_terang = 0.15
		_ukur_terang()


func _tinggi_mata() -> float:
	if semak is Sembunyi and not _keluar:
		return (semak as Sembunyi).mata
	if _jatuh > 0.0 and not input_locked:
		return 0.42
	if duduk:
		return 1.14
	return super() * (KECIL_MATA if Jelajah.kenangan == "k97" else 1.0)


# ===================== TERLIHAT =====================
func _ukur_terang() -> void:
	terang = 0.0
	var p := player_body.global_position + Vector3.UP * 0.8
	for l in get_tree().get_nodes_in_group("lampu"):
		var t := (l as LampuRumah).di(p)
		if t <= terang or t < 0.08:
			continue
		if not _sinar_ke((l as LampuRumah).cahaya.global_position, p, Benda.LAPIS_DUNIA | Benda.LAPIS_BENDA):
			terang = t


func get_visibility() -> float:
	if is_hidden():
		return 0.0
	var vis := 0.48
	match move_state:
		MoveState.CROUCH:
			vis = 0.2
		MoveState.SPRINT:
			vis = 0.72
	if not is_moving:
		vis *= 0.8
	if in_bush:
		vis *= 0.5
	vis = maxf(vis, terang * (0.62 if move_state == MoveState.CROUCH else 0.9))
	return 1.0 if flashlight_on else vis


# ===================== SEMBUNYI =====================
func masuk_semak(s: Node3D) -> void:
	if semak != null or input_locked:
		return
	jatuhkan()
	pilih_ketapel(false)
	super(s)
	if s is Sembunyi:
		(s as Sembunyi).tampak(false)
		if not (s as Sembunyi).kolong:
			yaw = wrapf(s.global_rotation.y + PI, -PI, PI)
			pitch = 0.0
	Jelajah.ini.penjaga().call("pemain_sembunyi", s)


func _bunyi_sembunyi(masuk: bool) -> void:
	if semak is Sembunyi:
		return
	super(masuk)


func _titik_keluar() -> Vector3:
	if not semak is Sembunyi:
		return super()
	var pusat := semak.global_position
	var y := player_body.global_position.y
	var depan := semak.global_basis.z
	if not (semak as Sembunyi).kolong:
		return Vector3(pusat.x, y, pusat.z) + depan * 0.78
	for a: Vector3 in [-semak.global_basis.x, semak.global_basis.x, depan * 1.5, -depan * 1.5]:
		for s: float in [0.95, 1.15]:
			var t := Vector3(pusat.x, y, pusat.z) + a * s
			if _muat(t + Vector3.UP * 0.02, TINGGI_JONGKOK):
				return t
	return Vector3(pusat.x, y, pusat.z) + depan * 1.4


# ===================== DIGANGGU MANDOR =====================
func terjerat(_titik: Vector3) -> void:
	jatuhkan()
	_jatuh = 1.5
	_lambat = 2.8
	_hentak.y -= 0.14
	player_body.velocity = Vector3.ZERO
	Jelajah.ini.hud.kabar(Cerita.t("k_jerat"), 1.8)


## Sandal yang mengenai: tersentak, lalu lambat sebentar.
func kena_sandal(arah: Vector3) -> void:
	_lambat = 1.0
	_hentak += Vector2(0.0, -0.09)
	_dorong = Vector3(arah.x, 0.0, arah.z).normalized() * 5.0
	Bunyi.ui("sandal", 0.0)
	if bawaan:
		jatuhkan()


## Mandor lewat di tempat yang sempit: pemain bergeser ke samping.
func sisihkan(arah: Vector3) -> void:
	if _dorong.length() < 1.0:
		_dorong = Vector3(arah.x, 0.0, arah.z).normalized() * 1.7


func lock_input(locked: bool) -> void:
	super(locked)
	if locked:
		kerjakan("", 0.0)
		_jalur.clear()
		if _bayang:
			_bayang.visible = false
