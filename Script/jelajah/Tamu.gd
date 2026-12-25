class_name Tamu
extends Tokoh
## Gunadi dan Rendi, orang kantor yang datang pada malam terakhir. Mereka berjalan lewat peta jalan yang
## sama dengan Mandor, membuka pintu dan membiarkannya terbuka, dan membawa senter. Tempat yang mereka
## datangi diatur MalamAkhir.gd; kelas ini mengurus kaki, mata, dan telinga mereka.
##
## Rendi memeriksa bunyi dan mengejar. Gunadi tidak: ia berteriak memanggil Rendi.

signal tiba                            # sampai di tempat yang disebut tuju()

## PENTAS: disutradarai dengan pergi() dan taruh() seperti Tokoh yang lain.
enum Sikap { PENTAS, JALAN, KERJA, PERIKSA, KEJAR, CARI, TERPAKU }

const LAJU_JALAN := 1.9
const LAJU_PERIKSA := 2.8
const LAJU_KEJAR := 5.4
const LAMA_KEJAR := 14.0               # detik sampai napasnya habis
const LAMA_PERIKSA := 5.0
const KAGET := 0.55                    # detik ia terpana sebelum mengejar: kesempatan pemain untuk lari
const LUPA := 1.5                      # detik tanpa melihat sampai ia berhenti dan mencari
const JANGKAU := 1.15
const KERUCUT := deg_to_rad(52.0)
const SOROT := deg_to_rad(23.0)        # setengah lebar cahaya senternya
const CURIGA := 0.35
const BOSAN := 2                       # bunyi yang sama ia datangi sekian kali saja

static var _buka_pintu := false        # salah satu dari mereka sedang membuka pintu: bunyinya diabaikan

var pengejar := false                  # Rendi
var awas := false                      # false: tidak melihat dan mendengar apa-apa
var sikap: Sikap = Sikap.PENTAS
var deteksi := 0.0

var _tempat: Array = []                # [titik, putar, gerak] yang sedang ia tuju atau ia kerjakan
var _jalur := PackedVector3Array()
var _ke_langkah := 0
var _ujung := Vector3.INF
var _umur_jalur := 0.0
var _tunggu_pintu := 0.0
var _melihat := false
var _hilang := 99.0
var _lama_kejar := 0.0
var _terakhir := Vector3.ZERO
var _titik: Array[Vector3] = []        # yang akan ia periksa
var _tunda := 0.0
var _gerak_tunda := "Cari"
var _lama_lihat := LAMA_PERIKSA        # berdiri melihat-lihat di tiap titik
var _waktu_mata := 0.0
var _sering: Dictionary = {}           # jenis bunyi -> berapa kali ia datangi
var _telepon := false
var _tempat_sembunyi: Node3D = null    # ia melihat pemain masuk ke sini
var _senter: SpotLight3D
var _kata_lalu := -99.0
var _jam := 0.0


static func datang(nama: String) -> Tamu:
	var t := Tokoh.buat(nama, "", Tamu.new()) as Tamu
	t.pengejar = nama == "rendi"
	t.pegang(Aset.buat("Senter"), Vector3(0, 0.06, 0), Vector3(90, 0, 0))
	t._senter = SpotLight3D.new()
	t._senter.light_color = Color(1.0, 0.94, 0.80)
	t._senter.light_energy = 4.0
	t._senter.spot_range = 17.0
	t._senter.spot_angle = 26.0
	t._senter.shadow_enabled = true
	t._senter.shadow_bias = 0.06
	t._senter.position = Vector3(0.22, 1.12, 0.34)
	t._senter.rotation_degrees = Vector3(-11, 180, 0)
	t._senter.add_child(Cukil.sinar(Color(1.0, 0.94, 0.80), 0.55, true))
	t.add_child(t._senter)
	return t


func _ready() -> void:
	super()
	NoiseManager.noise_emitted.connect(_on_bunyi)


func senter(ya: bool) -> void:
	_senter.visible = ya


# ===================== DISURUH MalamAkhir =====================
## Berjalan ke t, lalu mengerjakan sesuatu di sana sampai disuruh pindah lagi.
func tuju(t: Vector3, putar: float, gerak_: String = "Cari") -> void:
	_tempat = [t, putar, gerak_]
	if sikap in [Sikap.PENTAS, Sikap.JALAN, Sikap.KERJA]:
		_tuju = Vector3.INF
		_ganti(Sikap.JALAN)


## Sudah berdiri di tempatnya dan mengerjakannya.
func di_tempat() -> bool:
	return sikap == Sikap.KERJA


## Sedang tidak mengerjakan yang disuruh: memeriksa bunyi, mengejar, atau mencari.
func sibuk() -> bool:
	return sikap in [Sikap.PERIKSA, Sikap.KEJAR, Sikap.CARI, Sikap.TERPAKU]


## Berhenti melihat dan mendengar, lalu meneruskan yang disuruh.
func tenangkan() -> void:
	awas = false
	deteksi = 0.0
	_melihat = false
	if sibuk():
		_balik()


## Meneruskan pekerjaannya sesudah sebuah adegan.
func lanjut() -> void:
	awas = true
	_melihat = false
	_hilang = 99.0
	_balik()


## Ada yang memanggilnya ke sini.
func panggil(t: Vector3, kunci: String = "") -> void:
	if not pengejar or not awas or sikap in [Sikap.KEJAR, Sikap.TERPAKU]:
		return
	_datangi(t, kunci, LAMA_PERIKSA)


func pentas(t: Vector3, putar: float, gerak_: String = "Diam") -> void:
	_ganti(Sikap.PENTAS)
	taruh(t, putar, gerak_)


func terpaku(detik: float, gerak_: String = "Diam") -> void:
	_ganti(Sikap.TERPAKU)
	_tunda = detik
	_gerak_tunda = gerak_


# ===================== DIBACA YANG LAIN =====================
func is_chasing() -> bool:
	return sikap == Sikap.KEJAR


func mencari() -> bool:
	return sikap in [Sikap.KEJAR, Sikap.CARI] or _melihat


func get_detection_level() -> float:
	return 1.0 if sikap == Sikap.KEJAR else deteksi


func get_alert_state() -> String:
	if sikap == Sikap.KEJAR:
		return "alerted"
	return "suspicious" if sikap in [Sikap.PERIKSA, Sikap.CARI] or deteksi >= CURIGA else "calm"


## Sedang berjalan untuk memeriksa tempat ini. Dibaca telepon dan keran.
func mendatangi(t: Vector3) -> bool:
	return sikap == Sikap.PERIKSA and not _titik.is_empty() and _datar(_titik[0], t) < 3.0


func angkat_telepon(_t: Vector3) -> bool:
	if sikap != Sikap.PERIKSA or not _telepon:
		return false
	_telepon = false
	_titik.clear()
	_tunda = 4.0
	_gerak_tunda = "Telepon"
	kata("rendi_halo", 0.0)
	return true


func kena_batu(lama: float = 1.7) -> void:
	if not awas or sikap == Sikap.TERPAKU:
		return
	Bunyi.di(mulut(), "teriak", -6.0, 50.0, 1.15)
	if not pengejar:
		_teriak()
		return
	kata("rendi_batu", 0.0)
	_terakhir = Jelajah.ini.badan.global_position
	_titik = [_terakhir]
	terpaku(lama)


## Pemain masuk ke lemari atau semak. Kalau Rendi melihatnya, ia tahu di mana harus mencari.
func pemain_sembunyi(s: Node3D) -> void:
	if sikap == Sikap.KEJAR and _hilang < 0.7:
		_tempat_sembunyi = s


func kata(kunci: String, jeda: float = 5.0) -> void:
	if _jam - _kata_lalu < jeda or not Naskah.TAMU.has(kunci):
		return
	_kata_lalu = _jam
	var baris: Array = Naskah.TAMU[kunci]
	Jelajah.ini.hud.ucapan(Naskah.kalimat(baris[randi() % baris.size()]), mulut())
	for i in 4:
		get_tree().create_timer(i * 0.13, false).timeout.connect(func() -> void:
			if is_inside_tree():
				Bunyi.di(mulut(), "gumam", -8.0, 40.0, Percakapan.nada(siapa) * randf_range(0.94, 1.07)))


# ===================== TIAP LANGKAH FISIKA =====================
func _ganti(s: Sikap) -> void:
	sikap = s
	_ujung = Vector3.INF


func _physics_process(delta: float) -> void:
	_jam += delta
	_atur_senter()
	if sikap == Sikap.PENTAS:
		super(delta)
		return
	if NavigationServer3D.map_get_iteration_id(get_world_3d().navigation_map) == 0:
		return
	_umur_jalur += delta
	_waktu_mata += delta
	if _waktu_mata >= 0.05:
		if awas:
			_mata(_waktu_mata)
		_waktu_mata = 0.0
	match sikap:
		Sikap.JALAN:
			if _ke_titik(_tempat[0], LAJU_JALAN, delta):
				_ganti(Sikap.KERJA)
				tiba.emit()
		Sikap.KERJA:
			_putar_ke(Vector3(sin(float(_tempat[1])), 0, cos(float(_tempat[1]))), 4.0, delta)
			main(_tempat[2])
		Sikap.PERIKSA, Sikap.CARI:
			_memeriksa(delta)
		Sikap.KEJAR:
			_mengejar(delta)
		Sikap.TERPAKU:
			_tunda -= delta
			main(_gerak_tunda)
			if _tunda <= 0.0:
				if _titik.is_empty():
					_balik()
				else:
					_ganti(Sikap.CARI)


## Bayangan senter hanya dihitung kalau pemainnya cukup dekat untuk melihatnya.
func _atur_senter() -> void:
	_senter.shadow_enabled = global_position.distance_to(Jelajah.ini.badan.global_position) < 24.0


func _balik() -> void:
	_tempat_sembunyi = null
	_titik.clear()
	_telepon = false
	deteksi = 0.0
	_ganti(Sikap.JALAN if not _tempat.is_empty() else Sikap.PENTAS)


# ===================== BERJALAN =====================
static func _datar(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _putar_ke(arah: Vector3, cepat: float, delta: float) -> void:
	if Vector2(arah.x, arah.z).length_squared() > 0.0004:
		rotation.y = rotate_toward(rotation.y, atan2(arah.x, arah.z), cepat * delta)


## true begitu sampai, atau sampai di titik terdekat yang bisa dicapai. segar: umur jalur sebelum dihitung lagi.
func _ke_titik(t: Vector3, laju_: float, delta: float, segar: float = 1e9) -> bool:
	if _ujung == Vector3.INF or t.distance_to(_ujung) > 0.3 or _umur_jalur > segar:
		_ujung = t
		_umur_jalur = 0.0
		_jalur = NavigationServer3D.map_get_path(get_world_3d().navigation_map, global_position, t, true)
		_ke_langkah = 1 if _jalur.size() > 1 else 0
	if _tunggu_pintu > 0.0:
		_tunggu_pintu -= delta
		main("Diam")
		return false
	if _ke_langkah >= _jalur.size():
		return true
	if _pintu_di_depan():
		return false
	var sisa := laju_ * delta
	while sisa > 0.0 and _ke_langkah < _jalur.size():
		var p := global_position
		var ke := _jalur[_ke_langkah] - p
		ke.y = 0.0
		var d := ke.length()
		if d <= sisa + 0.02:
			global_position = Vector3(_jalur[_ke_langkah].x, p.y, _jalur[_ke_langkah].z)
			_ke_langkah += 1
			sisa -= d
			continue
		global_position = p + ke / d * sisa
		sisa = 0.0
		_putar_ke(ke, 7.0 if laju_ < 4.0 else 11.0, delta)
	global_position.y = lerpf(global_position.y, _lantai(global_position), 1.0 - exp(-delta * 16.0))
	laju = laju_
	main("Lari_Senter" if laju_ > 3.6 else "Jalan_Senter", laju_ / (4.4 if laju_ > 3.6 else 1.25))
	_langkah(delta)
	return _ke_langkah >= _jalur.size()


func _lantai(p: Vector3) -> float:
	var acuan := p.y
	if _ke_langkah < _jalur.size() and _datar(_jalur[_ke_langkah], p) < 0.6:
		acuan = maxf(acuan, _jalur[_ke_langkah].y)
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, acuan + 0.75, p.z), Vector3(p.x, p.y - 1.6, p.z), Benda.LAPIS_DUNIA, [Jelajah.ini.badan.get_rid()])
	var k := get_world_3d().direct_space_state.intersect_ray(q)
	return (k["position"] as Vector3).y if k else p.y


## Titik di jalurnya sejauh ini di depan.
func _di_depan(jarak: float) -> Vector3:
	var p := global_position
	for i in range(_ke_langkah, _jalur.size()):
		var d := _datar(p, _jalur[i])
		if d >= jarak:
			return p.lerp(_jalur[i], jarak / d)
		jarak -= d
		p = _jalur[i]
	return p


## Pintu tertutup di jalannya dibuka, yang terkunci juga: orang kantor punya semua kuncinya.
func _pintu_di_depan() -> bool:
	var p := global_position
	var maju := _di_depan(1.0)
	for id: String in Jelajah.ini.pintu:
		var d: Pintu = Jelajah.ini.pintu[id]
		if d.terbuka or absf(d.global_position.y - p.y) > 1.2 or _datar(d.global_position, p) > 2.1:
			continue
		var a := d.to_local(p)
		var b := d.to_local(maju)
		if a.z * b.z > 0.0 or absf(a.z) > 1.05:
			continue
		var x := lerpf(a.x, b.x, absf(a.z) / maxf(absf(a.z) + absf(b.z), 0.001))
		if absf(x) > (1.4 if d.titik_lokal.x == 0.0 else 0.75):
			continue
		_buka_pintu = true
		_tunggu_pintu = 0.35
		if d.terkunci:
			Bunyi.di(d.titik(), "kunci", -8.0, 22.0)
			d.atur_kunci(false)
			_tunggu_pintu = 0.8
		d.buka(p, false)
		_buka_pintu = false
		return true
	return false


# ===================== MELIHAT =====================
func _mata(dt: float) -> void:
	var j := Jelajah.ini
	_melihat = _kelihatan()
	if _melihat:
		_hilang = 0.0
		_terakhir = j.badan.global_position
	else:
		_hilang += dt
	if sikap in [Sikap.KEJAR, Sikap.TERPAKU]:
		return
	if not _melihat:
		deteksi = maxf(deteksi - dt * 0.2, 0.0)
		return
	var jarak := global_position.distance_to(j.badan.global_position)
	var dekat := clampf(1.0 - jarak / _jauh_pandang(j.pemain), 0.0, 1.0)
	var cepat := 0.28 + 1.8 * pow(dekat, 1.6)
	if sikap == Sikap.CARI:
		cepat *= 1.7
	if jarak < 1.6:
		cepat = 5.0
	var lalu := deteksi
	deteksi = minf(deteksi + cepat * dt, 1.0)
	if deteksi >= 1.0:
		if pengejar:
			_mulai_kejar()
		else:
			_teriak()
	elif pengejar and lalu < CURIGA and deteksi >= CURIGA and sikap in [Sikap.JALAN, Sikap.KERJA]:
		_datangi(_terakhir, "rendi_dengar", 2.5)


func _teriak() -> void:
	deteksi = 0.0
	kata("gunadi_lihat", 0.0)
	Bunyi.di(mulut(), "teriak", -5.0, 60.0, 0.9)
	Jelajah.ini.akhir.gunadi_melihat(Jelajah.ini.badan.global_position)


func _jauh_pandang(p: PemainJelajah) -> float:
	var v := p.get_visibility()
	if v > 0.0 and _tersorot(p):
		v = maxf(v, 0.64)
	var jauh := lerpf(4.2, 21.0, v)
	return jauh if sikap != Sikap.KEJAR else maxf(jauh, 14.0)


## Kena cahaya senter di tangannya.
func _tersorot(p: PemainJelajah) -> bool:
	var ke := p.player_body.global_position - global_position
	return ke.length() < 11.0 and absf(Vector2(global_basis.z.x, global_basis.z.z).angle_to(Vector2(ke.x, ke.z))) < SOROT


func _kelihatan() -> bool:
	var j := Jelajah.ini
	var p := j.pemain
	if p.is_hidden() or j.selesai or j.akhir.kebal():
		return false
	var mata := global_position + Vector3.UP * 1.6
	var badan := j.badan.global_position
	var ke := badan + Vector3.UP * 0.8 - mata
	var jarak := ke.length()
	if jarak > _jauh_pandang(p):
		return false
	var sudut := absf(Vector2(global_basis.z.x, global_basis.z.z).angle_to(Vector2(ke.x, ke.z)))
	if Vector2(ke.x, ke.z).length() > 0.9 and sudut > (deg_to_rad(100.0) if sikap == Sikap.KEJAR or jarak < 1.6 else KERUCUT):
		return false
	var ruang := get_world_3d().direct_space_state
	for t: Vector3 in [p.camera_node.global_position, badan + Vector3.UP * 0.55]:
		if ruang.intersect_ray(PhysicsRayQueryParameters3D.create(mata, t, Benda.LAPIS_DUNIA | Benda.LAPIS_BENDA, [j.badan.get_rid()])).is_empty():
			return true
	return false


# ===================== MENDENGAR =====================
func _on_bunyi(t: Vector3, keras: float) -> void:
	if not awas or not pengejar or _buka_pintu or sikap in [Sikap.PENTAS, Sikap.TERPAKU] or not is_inside_tree():
		return
	var j := Jelajah.ini
	var sisa := keras - _datar(t, global_position) - absf(t.y - global_position.y) * 2.2
	var a := j.ruang_di(global_position)
	var b := j.ruang_di(t)
	if a.is_empty() != b.is_empty():
		sisa -= 3.0
	if sisa <= 0.0 or j.akhir.kebal():
		return
	if sikap == Sikap.KEJAR:
		if not _melihat:
			_terakhir = t
			_hilang = minf(_hilang, LUPA * 0.5)
		return
	var jenis := NoiseManager.last_noise_kind
	if jenis in ["langkah", "taruh", "lemari", "panjat", "tangga", "pintu"] and keras < 9.0:
		deteksi = minf(deteksi + clampf(0.08 + sisa * 0.03, 0.08, 0.24), 0.8)
		if deteksi < CURIGA:
			return
	elif jenis in ["bedug", "telepon", "keran", "lori", "genset"]:
		if mendatangi(t):
			return
		if int(_sering.get(jenis, 0)) >= BOSAN:
			kata("rendi_lagi", 9.0)
			return
		_sering[jenis] = int(_sering.get(jenis, 0)) + 1
	_datangi(t, "rendi_" + jenis if Naskah.TAMU.has("rendi_" + jenis) else "rendi_dengar", LAMA_PERIKSA)
	_telepon = jenis == "telepon"


func _datangi(t: Vector3, kunci: String, lama: float) -> void:
	var baru := sikap != Sikap.PERIKSA
	var dekat := NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, t)
	_ganti(Sikap.PERIKSA)
	_titik = [dekat]
	_tunda = 0.7 if baru else 0.1
	_gerak_tunda = "Diam"
	_lama_lihat = lama
	_terakhir = t
	if baru and kunci != "":
		Bunyi.ui("curiga", -9.0)
		kata(kunci)


func _memeriksa(delta: float) -> void:
	if _tunda > 0.0:
		_tunda -= delta
		if _gerak_tunda == "Diam":
			_putar_ke(_terakhir - global_position, 5.0, delta)
		elif _gerak_tunda == "Cari":
			_putar_ke(Vector3(sin(_jam * 0.9), 0, cos(_jam * 0.9)), 1.6, delta)
		main(_gerak_tunda)
		return
	if _titik.is_empty():
		kata("rendi_kosong", 4.0)
		_balik()
		return
	if _ke_titik(_titik[0], LAJU_PERIKSA if sikap == Sikap.PERIKSA else 3.4, delta):
		if _tempat_sembunyi != null and _datar(global_position, _tempat_sembunyi.global_position) < 2.2:
			Jelajah.ini.akhir.ketangkap()
			return
		_titik.pop_front()
		_tunda = _lama_lihat
		_gerak_tunda = "Cari"


# ===================== MENGEJAR =====================
func _mulai_kejar() -> void:
	deteksi = 1.0
	_lama_kejar = 0.0
	_telepon = false
	_ganti(Sikap.KEJAR)
	_tunggu_pintu = KAGET
	kata("rendi_lihat", 0.0)
	Bunyi.di(mulut(), "teriak", -5.0, 60.0, 1.15)
	for o in get_tree().get_nodes_in_group("horror_overlay"):
		if o.has_method("ketahuan"):
			o.call("ketahuan")


func _mengejar(delta: float) -> void:
	var j := Jelajah.ini
	_lama_kejar += delta
	var badan := j.badan.global_position
	if j.akhir.dekat_kardi(badan):
		j.akhir.rendi_bertemu_kardi()
		_menyerah("")
		return
	if _melihat and _lama_kejar > KAGET and global_position.distance_to(badan) < JANGKAU:
		j.akhir.ketangkap()
		return
	if _lama_kejar > LAMA_KEJAR:
		_menyerah("rendi_capek")
		return
	if _hilang > LUPA:
		_ganti(Sikap.CARI)
		_lama_lihat = 3.0
		_tunda = 0.0
		var lebih := _terakhir + (_terakhir - global_position).limit_length(4.0)
		var peta := get_world_3d().navigation_map
		_titik = [NavigationServer3D.map_get_closest_point(peta, _terakhir), NavigationServer3D.map_get_closest_point(peta, lebih)]
		if _tempat_sembunyi != null:
			_titik = [NavigationServer3D.map_get_closest_point(peta, _tempat_sembunyi.global_position + _tempat_sembunyi.global_basis.z * 0.8)]
		kata("rendi_hilang", 2.0)
		return
	_ke_titik(_terakhir, LAJU_KEJAR, delta, 0.25)


func _menyerah(kunci: String) -> void:
	deteksi = 0.0
	_titik.clear()
	terpaku(2.4)
	if kunci != "":
		kata(kunci, 0.0)
