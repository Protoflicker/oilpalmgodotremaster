class_name KenanganGiliran
extends Node
## 18 Agustus 1998, dari jam 01.40 sampai 02.17. Pemain adalah Sarman, yang malam itu menggantikan Yanto.
## Jarum ketelnya naik, mandor menyuruh menunggu, dan akhirnya semua orang mendorong roda yang sama.
## Tidak ada pilihan pemain yang mengubah akhirnya. Semua letak di sini dihitung dari tengah pabriknya.

const ASAL := Vector3(-42, -1.5, -72)
const LANTAI := 0.10
const ATAS := 3.0
const CUKUP := 4                       # sesudah mengobrol dengan sebanyak ini, Bakri melambai
const SABAR := 95.0
const LAMA_DORONG := 8.6

static var _awan: ArrayMesh = null
## Pipa besi yang disisipkan Bakri di jari-jari rodanya. Dari roda ke luar, ke arah selatan.
const PIPA_X := -5.92
const PIPA_Z := [0.62, 4.35]
const TEMPAT_PEMAIN := Vector2(-6.46, 1.98)
## nama -> [x, z, menghadap (derajat, 0 ke selatan), gerak]
const KERJA := {
	"bakri": [-6.75, 1.45, 138.0, "Diam"], "hotman": [-6.62, -0.62, 62.0, "Skop"], "usman": [-7.35, -1.9, 48.0, "Skop"],
	"tumino": [-7.7, 4.4, 150.0, "Diam"], "dulah": [0.0, 1.9, 118.0, "Diam"], "jumadi": [2.55, 1.2, -100.0, "Diam"],
	"paimin": [4.75, 0.5, 90.0, "Diam"], "parlin": [1.6, -3.5, 215.0, "Diam"], "marsan": [-1.6, 4.7, 200.0, "Diam"],
	"ngatijo": [2.7, 5.15, -120.0, "Diam"], "sahrul": [1.65, 4.5, 60.0, "Diam"],
}
## Barisan di pipanya: [x, z, menghadap]. Yang di sisi barat menghadap ke ketel, yang di timur ke luar.
const BARISAN := {
	"bakri": [-6.46, 1.30, 90.0], "hotman": [-6.46, 2.56, 90.0], "marsan": [-6.46, 3.02, 90.0], "usman": [-6.46, 3.48, 90.0], "dulah": [-6.46, 3.94, 90.0], "tumino": [-6.46, 4.42, 90.0],
	"giran": [-5.38, 2.02, -90.0], "parlin": [-5.38, 2.50, -90.0], "paimin": [-5.38, 2.96, -90.0], "ngatijo": [-5.38, 3.42, -90.0], "jumadi": [-5.38, 3.90, -90.0], "sahrul": [-5.38, 4.36, -90.0],
}
const DORONGAN := [
	[0.04, "bakri", "Together now. One, two, three.", "Bareng-bareng. Satu, dua, tiga."],
	[0.36, "hotman", "My grandmother pushes harder than you lot.", "Opungku lebih kuat dari kalian."],
	[0.66, "bakri", "It's moving! Keep going, keep going!", "Gerak! Terus, terus!"],
]

var k: Kenangan
var j: Jelajah
var _fase := ""                        # "", "jarum", "telepon", "tunggu", "balik", "roda", "habis"
var _bar := 3.6
var _waktu := 0.0
var _jam := 100.0                      # menit sesudah tengah malam
var _sudah: Dictionary = {}
var _sibuk := false
var _dorong := 0.0                     # 0..1
var _tarik := 0.0                      # sebentar di atas nol selama pemain ikut mendorong
var _diam := 0.0
var _baris := 0
var _ketel: Node3D
var _jarum: Node3D
var _roda: Node3D
var _rantang: Node3D = null
var _pipa: Node3D
var _telepon: Node3D
var _api: OmniLight3D
var _jam_jarum: Array = [null, null]
var _pabrik: AudioStreamPlayer
var _uap: AudioStreamPlayer3D
var _kepul: Array[CPUParticles3D] = []


static func _p(x: float, z: float, y: float = LANTAI) -> Vector3:
	return ASAL + Vector3(x, y, z)


func siapkan() -> void:
	var rumah := j.bangunan["pabrik"] as Node3D
	_ketel = rumah.get_node("ketel") as Node3D
	_telepon = rumah.get_node("telepon") as Node3D
	_jarum = Aset.bagian(_ketel, "Jarum")
	_roda = Aset.bagian(_ketel, "Roda")
	var jam := rumah.get_node_or_null("jam") as Node3D
	if jam:
		_jam_jarum = [Aset.bagian(jam, "Jarum_Jam"), Aset.bagian(jam, "Jarum_Menit")]
	for id: String in ["pabrik", "kendali"]:
		var d := j.pintu[id] as Pintu
		d.atur_kunci(false)
		d.buka(_p(1.2, 0.0) if id == "pabrik" else _p(8.2, -1.0, ATAS), true)
	for n in range(1, 15):
		(j.lampu["kamar_%d" % n][0] as LampuMinyak).atur(true)
	_penerangan(rumah)
	_kepulan(rumah)
	_pagar()
	_teman()
	_pabrik = k.suara("pabrik.ogg", -13.0)
	_uap = k.suara_di(_ketel, Vector3(0.5, 3.4, 0.3), "uap", -14.0, 5.0, 40.0)
	k.tombol(_ketel, Vector3(1.66, 2.62, 0), "jarum", func() -> bool: return _fase == "jarum" and not _sibuk, _lihat_jarum).j_jauh = 4.2
	k.tombol(_telepon, Vector3(0, 0.14, 0), "telepon_kardi", func() -> bool: return _fase == "telepon" and not _sibuk, _menelepon, 1.5)
	k.pindahkan(_p(-8.1, 0.5, LANTAI + 0.03), -PI * 0.5 - 0.12, 0.10)


# ===================== TEMPATNYA =====================
func _penerangan(rumah: Node3D) -> void:
	for d: Array in [[-7.0, 3.2, 4.7, 9.0, 1.7], [-1.0, 3.7, 4.9, 9.5, 1.6], [3.0, -2.2, 4.9, 9.0, 1.3], [6.6, -4.2, 5.45, 6.0, 1.5]]:
		var g := Aset.buat("Lampu_Gantung", true)
		rumah.add_child(g)
		g.position = Vector3(d[0], d[2], d[1])
		if float(d[2]) < 5.3:                  # kawatnya sampai ke rangka atap
			Rakit.tabung(rumah, 0.012, 3.2, Vector3(d[0], d[2] + 1.6, d[1]), Color("#3a3634"), "cukil_dalam")
		var s := Cukil.sinar(LampuRumah.HANGAT, 0.7)
		rumah.add_child(s)
		s.position = Vector3(d[0], d[2] - 0.52, d[1])
		k.lampu(rumah, Vector3(d[0], d[2] - 0.62, d[1]), d[4], d[3])
	_api = k.lampu(rumah, Vector3(-6.2, 1.4, 0.05), 1.9, 5.6, Color("#ff8a3a"))


## Uapnya bulatan-bulatan yang membesar lalu habis, seperti dicukil satu per satu.
func _kepulan(rumah: Node3D) -> void:
	for d: Array in [[Vector3(-4.5, 3.85, -0.1), Vector3(0, 1, 0), 1.0, 0.5], [Vector3(-5.6, 1.35, 1.05), Vector3(-0.6, 0.5, 0.2), 0.6, 0.0], [Vector3(-2.2, 3.4, 1.0), Vector3(0.2, 0.7, 1.0), 0.8, 0.0]]:
		var u := kepul(d[0], d[1], d[2])
		rumah.add_child(u)
		u.emitting = float(d[3]) > 0.0
		_kepul.append(u)
	var asap := kepul(Vector3(-11.5, 13.2, -3.0), Vector3(0.35, 1, 0.1), 2.6, Color("#6c6674"))
	asap.amount = 26
	asap.lifetime = 7.0
	rumah.add_child(asap)


static func kepul(titik: Vector3, arah: Vector3, besar: float, warna: Color = Color("#cfcac6")) -> CPUParticles3D:
	var u := CPUParticles3D.new()
	u.mesh = _gumpal()
	var m := Rakit.bahan("cukil", warna)
	m.set_shader_parameter("glow", 0.42)
	u.material_override = m
	u.position = titik
	u.amount = 14
	u.lifetime = 2.2
	u.direction = arah
	u.spread = 16.0
	u.gravity = Vector3(0, 0.5, 0)
	u.initial_velocity_min = 0.9 * besar
	u.initial_velocity_max = 1.6 * besar
	u.scale_amount_min = 0.6 * besar
	u.scale_amount_max = 1.3 * besar
	var c := Curve.new()
	c.add_point(Vector2(0, 0.15))
	c.add_point(Vector2(0.45, 1.0))
	c.add_point(Vector2(1, 0.0))
	u.scale_amount_curve = c
	u.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return u


## Satu gumpal uap: beberapa bola yang menyatu.
static func _gumpal() -> ArrayMesh:
	if _awan != null:
		return _awan
	var s := SurfaceTool.new()
	for d: Array in [[0.0, 0.0, 0.0, 0.17], [0.15, 0.03, 0.04, 0.12], [-0.13, 0.05, -0.03, 0.13], [0.03, 0.13, -0.05, 0.12], [0.02, -0.04, 0.14, 0.11], [-0.05, 0.0, -0.14, 0.10]]:
		var b := SphereMesh.new()
		b.radius = d[3]
		b.height = float(d[3]) * 2.0
		b.radial_segments = 10
		b.rings = 5
		s.append_from(b, 0, Transform3D(Basis.IDENTITY, Vector3(d[0], d[1], d[2])))
	_awan = s.commit()
	return _awan


## Regu malam tidak meninggalkan pabriknya.
func _pagar() -> void:
	var b := StaticBody3D.new()
	b.collision_layer = Benda.LAPIS_BENDA
	b.collision_mask = 0
	j.add_child(b)
	for d: Array in [[Vector3(12, 5, 0.3), _p(1.2, 9.2, 2.0)], [Vector3(0.3, 5, 4.0), _p(-4.6, 7.4, 2.0)], [Vector3(0.3, 5, 4.0), _p(7.0, 7.4, 2.0)]]:
		Rakit.badan(b, d[0], d[1])


func _teman() -> void:
	for n: String in KERJA:
		var d: Array = KERJA[n]
		var t := k.hadirkan(n, _p(d[0], d[1]), deg_to_rad(d[2]), d[3], "kerja")
		t.padatkan()
		if d[3] == "Diam":
			t.perhatikan(true)
		else:
			Sekop.pasang(t)
		if n not in ["bakri", "ngatijo", "sahrul", "usman"]:
			k.ajak(t, func() -> bool: return _fase == "tunggu" and not _sibuk and not _sudah.has(n), func() -> void: _ngobrol(n))
	var g := k.hadirkan("giran", _p(7.25, -4.5, ATAS), deg_to_rad(128.0), "Diam", "kerja")
	g.padatkan()
	g.perhatikan(true)


# ===================== JALANNYA =====================
func jalankan() -> void:
	_sibuk = true
	await k.bicara("kg_awal")
	_sibuk = false
	if _masih():
		_fase = "jarum"
		k.tujuan = "jarum"


func _masih() -> bool:
	return is_inside_tree() and not k.berakhir


func _lihat_jarum() -> void:
	_sibuk = true
	await k.bicara("kg_jarum")
	_sibuk = false
	if _masih():
		_fase = "telepon"
		k.tujuan = "telepon"


func _menelepon() -> void:
	_sibuk = true
	var gagang := Aset.bagian(_telepon, "Gagang")
	if gagang:
		gagang.visible = false
	Bunyi.di(_telepon.global_position, "putar_telepon", -4.0, 14.0)
	await k.bicara("kg_telepon", {"bebas": true})
	if gagang:
		gagang.visible = true
	Bunyi.di(_telepon.global_position, "saklar", -8.0, 14.0, 0.7)
	_sibuk = false
	if _masih():
		_fase = "tunggu"
		k.tujuan = "tunggu"
		_waktu = 0.0


## Ngatijo menyuruh Sahrul keluar dari pabrik. Pemain mendengarnya waktu turun dari tangga besi.
func _suruh_sahrul() -> void:
	_sibuk = true
	_sudah["ngatijo"] = true
	await k.bicara("kg_ngatijo")
	_sibuk = false
	if not _masih():
		return
	var s := k.orang["sahrul"] as Tokoh
	s.perhatikan(false)
	s.susuri([_p(1.4, 6.4), _p(1.0, 13.0), _p(1.0, 20.0)], 2.3)


func _ngobrol(n: String) -> void:
	_sudah[n] = true
	_sibuk = true
	await k.bicara("kg_" + n)
	_sibuk = false


## Jarumnya sampai di daerah merah. Bakri sudah mencoba memutar rodanya sendirian, pakai pipa.
func _memanas() -> void:
	_fase = "balik"
	k.tujuan = "balik"
	k.pudar(_uap, -2.0, 4.0)
	for u in _kepul:
		u.emitting = true
	create_tween().tween_property(self, "_bar", 3.9, 5.0)
	Bunyi.di(_ketel.global_position + Vector3.UP * 3.4, "peluit", -8.0, 40.0, 0.7)
	_pasang_pipa()
	var b := k.orang["bakri"] as Tokoh
	b.perhatikan(true)
	b.taruh(_p(-7.0, 1.6), deg_to_rad(90.0), "Lambai")
	var n := k.orang["ngatijo"] as Tokoh
	n.perhatikan(false)
	n.susuri([_p(-1.0, 3.3), _p(-5.6, 3.5), _p(-7.2, 3.0)], 2.2)
	# yang dititipi rantang pulang terlalu cepat
	var s := k.orang["sahrul"] as Tokoh
	s.berhenti()
	s.taruh(_p(1.0, 14.0), PI)
	_rantang = Aset.buat("Rantang", true)
	s.pegang(_rantang, Vector3(0, 0.35, 0), Vector3(180, 0, 0))
	s.susuri([_p(1.3, 5.6), _p(-0.6, 3.6), _p(-5.4, 3.9), _p(-6.4, 3.3)], 3.6)


func _pasang_pipa() -> void:
	var lantai := (j.bangunan["pabrik"] as Node3D).get_node_or_null("pipa") as Node3D
	if lantai:
		lantai.visible = false
	_pipa = Node3D.new()
	_roda.add_child(_pipa)
	_pipa.global_position = Vector3(ASAL.x + PIPA_X, _roda.global_position.y, _roda.global_position.z)
	_pipa.global_rotation = Vector3.ZERO
	var tengah: float = (PIPA_Z[0] + PIPA_Z[1]) * 0.5 + ASAL.z - _pipa.global_position.z
	Rakit.tabung(_pipa, 0.035, PIPA_Z[1] - PIPA_Z[0], Vector3(0, 0, tengah), Color("#7d8288"), "cukil_dalam", Vector3(90, 0, 0))
	_roda.rotation.x = 0.05


func _di_ketel() -> void:
	_sibuk = true
	k.tujuan = ""
	await k.bicara("kg_kembali", {"kunci": false})
	if not _masih():
		return
	j.pemain.lock_input(false)
	_sibuk = false
	_fase = "roda"
	k.tujuan = "roda"
	for n: String in BARISAN:
		_ke_pipa(n)
	# tanpa giliran jaga di telepon: semuanya turun
	var r := Roda.new()
	r.adegan = self
	_ketel.add_child(r)
	r.global_position = _p(PIPA_X, TEMPAT_PEMAIN.y, LANTAI + 1.12)
	r.add_to_group("kenangan")


## Dari tempatnya bekerja ke tempatnya di barisan, memutar lewat sisi selatan ketel.
func _ke_pipa(n: String) -> void:
	var t := k.orang[n] as Tokoh
	var d: Array = BARISAN[n]
	var tuju := _p(d[0], d[1])
	t.perhatikan(false)
	if Sekop.lepas(t):
		Bunyi.di(t.global_position, "taruh", -4.0, 20.0, 1.3)
	var kini := t.global_position - ASAL
	var jalan: Array = []
	if n == "sahrul" and _rantang:           # ditaruh dulu; kedua tangannya untuk pipa
		_rantang.get_parent().remove_child(_rantang)
		j.add_child(_rantang)
		_rantang.transform = Transform3D(Basis.IDENTITY, t.global_position + Vector3(-0.35, 0, 0.45))
		Bunyi.di(t.global_position, "taruh", -8.0, 14.0, 1.5)
	if n == "giran":
		t.taruh(_p(3.4, 3.4), -PI * 0.5)       # ia sudah di kaki tangga waktu yang lain dipanggil
		kini = Vector3(3.4, 0, 3.4)
	if kini.x > -5.0:
		if kini.z < 1.9:
			jalan.append(_p(minf(kini.x, -0.4) if kini.x < 2.0 else 3.2, 2.9))
		jalan.append(_p(-1.4, 3.3))
		if float(d[2]) > 0.0:                    # sisi barat: memutari ujung pipanya
			jalan.append(_p(-4.6, 5.1))
			jalan.append(_p(-6.6, 5.0))
	elif float(d[2]) < 0.0:
		jalan.append(_p(-6.4, 5.0))
		jalan.append(_p(-5.2, 5.0))
	jalan.append(tuju)
	await t.susuri(jalan, 2.9)
	if _masih():
		t.taruh(t.position, t.rotation.y)
		var tw := create_tween()
		tw.tween_property(t, "rotation:y", deg_to_rad(d[2]), 0.25)
		t.main("Dorong", 0.45)


## Dipanggil Roda selama tombolnya ditahan.
func mendorong(delta: float) -> void:
	_tarik = 0.25
	var b := j.badan
	var ke := _p(TEMPAT_PEMAIN.x, TEMPAT_PEMAIN.y, b.global_position.y - ASAL.y) - b.global_position
	b.global_position += ke * (1.0 - exp(-delta * 5.0))


func _maju(delta: float) -> void:
	_tarik = maxf(_tarik - delta, 0.0)
	_diam += delta
	var cepat := 0.0
	if _tarik > 0.0:
		cepat = 1.0
		_diam = 0.0
	elif _diam > 18.0:                      # yang lain tidak menunggu pemain selamanya
		cepat = 0.5
	if cepat == 0.0:
		return
	_dorong += delta * cepat / LAMA_DORONG
	_bar = 3.9 + _dorong * 0.75
	# sentakan demi sentakan: sekali dorong, rodanya bergeser beberapa derajat
	var irama := pow(maxf(sin(_dorong * LAMA_DORONG * 2.6), 0.0), 3.0)
	_roda.rotation.x = 0.05 - _dorong * 0.11 - irama * 0.02
	j.pemain._hentak.y -= irama * delta * 0.35
	_uap.volume_db = lerpf(-2.0, 5.0, _dorong)
	_uap.pitch_scale = lerpf(1.0, 1.35, _dorong)
	_pabrik.pitch_scale = lerpf(1.0, 1.16, _dorong)
	if _baris < DORONGAN.size() and _dorong > float(DORONGAN[_baris][0]):
		var b: Array = DORONGAN[_baris]
		_baris += 1
		if _baris > 1:
			Bunyi.di(_roda.global_position, "engkol", 0.0, 30.0, 0.55)
		k.dengarkan([[b[1], b[2], b[3]]])
	if _dorong > 0.92:
		_putus()


## Jam 02.17.
func _putus() -> void:
	_fase = "habis"
	k.tujuan = ""
	k.berakhir = true
	j.pemain.lock_input(true)
	Bunyi.ui("ledakan", 3.0)
	_uap.stop()
	_pabrik.stop()
	await j.hud.tutup_kartu("", "", 0.07, Color(1.0, 0.95, 0.86))
	if not is_inside_tree():
		return
	await k.tunggu(0.5)
	var tw := create_tween()
	tw.tween_property(j.hud._kartu, "color", Cetak.tinta(), 1.5)
	await k.tunggu(2.6)
	if not is_inside_tree():
		return
	# di ujung kawat yang satunya mandor masih menunggu kantor pusat
	var lagu := AudioStreamPlayer.new()
	lagu.stream = Bunyi.ambil("lagu_tunggu")
	lagu.bus = "SFX"
	lagu.volume_db = -5.0
	add_child(lagu)
	lagu.play()
	await k.tunggu(5.2)
	if not is_inside_tree():
		return
	lagu.stop()
	Bunyi.ui("saklar", -10.0, 0.8)
	j.hud._kartu_isi.text = "\u201c%s\u201d" % ["Thank you for holding, sir. How may I help you?", "Terima kasih sudah menunggu, Pak. Ada yang bisa kami bantu?"][1 if Loc.lang == "id" else 0]
	await k.tunggu(4.0)
	if is_inside_tree():
		k.pulang()


# ===================== TIAP FRAME =====================
func _process(delta: float) -> void:
	_waktu += delta
	_jam = minf(_jam + delta * 0.115, 136.0)
	if _jam_jarum[0] and _jam_jarum[1]:
		(_jam_jarum[0] as Node3D).rotation.z = -TAU * _jam / 720.0
		(_jam_jarum[1] as Node3D).rotation.z = -TAU * fposmod(_jam, 60.0) / 60.0
	if _jarum:
		var getar := sin(Time.get_ticks_msec() * 0.041) * 0.5 + sin(Time.get_ticks_msec() * 0.017)
		_jarum.rotation.x = -deg_to_rad((_bar + getar * 0.012 * (1.0 if _bar < 3.8 else 2.4)) / 5.0 * 270.0 - 135.0)
	if _api:
		_api.light_energy = 1.9 + 0.35 * sin(_waktu * 9.0) * sin(_waktu * 3.7)
	if _sibuk or not _masih():
		return
	var kaki := j.badan.global_position - ASAL
	match _fase:
		"tunggu":
			if not _sudah.has("ngatijo") and kaki.y < 1.2 and Vector2(kaki.x - 2.2, kaki.z - 4.6).length() < 3.6:
				_suruh_sahrul()
			elif _sudah.has("ngatijo") and (_sudah.size() > CUKUP or _waktu > SABAR):
				_memanas()
			elif _waktu > SABAR * 1.6:
				_memanas()
		"balik":
			if Vector2(kaki.x + 7.0, kaki.z - 2.2).length() < 2.9 and kaki.y < 1.0 and (k.orang["sahrul"] as Tokoh).global_position.distance_to(_p(-6.4, 3.3)) < 0.8:
				_di_ketel()
		"roda":
			_maju(delta)


# ===================== RODA DAN SEKOP =====================
## Tempat pemain di pipanya. Selama tombolnya ditahan ia ikut mendorong; dilepas pun tidak apa-apa.
class Roda extends Benda:
	var adegan: KenanganGiliran

	func ajakan(_pemain: PemainJelajah) -> String:
		return Cerita.t("dorong_roda")

	func tahan(_pemain: PemainJelajah) -> float:
		return LAMA_DORONG * 1.4

	func bisa(_pemain: PemainJelajah) -> bool:
		return adegan._fase == "roda"

	func sedang_ditahan(delta: float) -> void:
		adegan.mendorong(delta)

	func jauh() -> float:
		return 2.6

	func jari() -> float:
		return 0.45


## Sekop yang mengikuti kedua tangan orangnya.
class Sekop extends Node3D:
	var _rangka: Skeleton3D
	var _kiri := -1
	var _kanan := -1

	static func pasang(t: Tokoh) -> void:
		var s := Sekop.new()
		s.name = "Sekop"
		t.add_child(s)
		s._rangka = t.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		for i in s._rangka.get_bone_count():
			var n := s._rangka.get_bone_name(i)
			if n.begins_with("TanganL"):
				s._kiri = i
			elif n.begins_with("TanganR"):
				s._kanan = i
		# gagangnya sepanjang -z, dari tangan kanan ke tangan kiri lalu ke daunnya
		Rakit.tabung(s, 0.017, 1.15, Vector3(0, 0, -0.42), Color("#8a6a45"), "cukil_dalam", Vector3(90, 0, 0))
		Rakit.kotak(s, Vector3(0.13, 0.025, 0.03), Vector3(0, 0, 0.15), Color("#8a6a45"), "cukil_dalam")
		Rakit.kotak(s, Vector3(0.25, 0.02, 0.32), Vector3(0, -0.03, -1.12), Color("#5a6166"), "cukil_dalam", Vector3(10, 0, 0))

	static func lepas(t: Tokoh) -> bool:
		var s := t.get_node_or_null("Sekop")
		if s == null:
			return false
		s.queue_free()
		return true

	func _process(_delta: float) -> void:
		if _kiri < 0 or _kanan < 0:
			return
		var a := _ujung(_kanan)
		var b := _ujung(_kiri)
		if a.distance_to(b) > 0.05:
			look_at_from_position(a, a + (b - a), Vector3.UP)

	## Telapak: sedikit di luar pangkal tulang tangannya.
	func _ujung(i: int) -> Vector3:
		var g := _rangka.global_transform * _rangka.get_bone_global_pose(i)
		return g * Vector3(0, 0.27, 0)
