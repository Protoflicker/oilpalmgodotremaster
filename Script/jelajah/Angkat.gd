class_name Angkat
extends RigidBody3D
## Benda yang bisa dibawa, ditumpuk, dan dilempar. Setelah diam ia membeku, jadi tumpukannya kokoh
## dan bisa dipijak.

const KERAS := {"Peti": 15.0, "Kursi": 13.0, "Kardus": 7.0, "Ember": 16.0, "Botol": 17.0, "Panci": 21.0, "Guci": 19.0}

var model: String = "Peti"
var dibawa: bool = false
var _ukuran := Vector3.ONE
var _diam := 0.0
var _jeda := 0.0
var _laju_lalu := 0.0
var _dilempar := false
var _oleh_mandor := false              # ditendang Mandor sendiri: jatuhnya tidak membuat ia curiga

static func buat(nama: String, dalam: bool) -> Angkat:
	var a := Angkat.new()
	a.model = nama
	a._ukuran = Aset.UKURAN[nama]
	a.add_child(Aset.buat(nama, dalam))
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = a._ukuran * 0.985
	cs.shape = s
	cs.position.y = a._ukuran.y * 0.5
	a.add_child(cs)
	a.collision_layer = Benda.LAPIS_BENDA
	a.collision_mask = Benda.LAPIS_PADAT
	a.mass = clampf(a._ukuran.x * a._ukuran.y * a._ukuran.z * 60.0, 0.6, 12.0)
	a.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	a.center_of_mass = Vector3(0, a._ukuran.y * 0.4, 0)
	a.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	a.freeze = true
	a.contact_monitor = true
	a.max_contacts_reported = 3
	a.angular_damp = 2.5
	return a

func _ready() -> void:
	add_to_group("benda")
	add_to_group("angkat")
	body_entered.connect(_kena_apa)

func ukuran() -> Vector3:
	return _ukuran

## Perlu dua tangan: pemain jalan lebih pelan, dan benda ini bisa dipijak.
func besar() -> bool:
	return _ukuran.x > 0.38 and _ukuran.y > 0.3

func bisa(p: PemainJelajah) -> bool:
	return not dibawa and p.bawaan == null and not p.tangan_penuh()

func titik() -> Vector3:
	return to_global(Vector3(0, _ukuran.y * 0.55, 0))

func ajakan(_p: PemainJelajah) -> String:
	return Cerita.t("angkat")

func tahan(_p: PemainJelajah) -> float:
	return 0.0

func jauh() -> float:
	return 2.2

func jari() -> float:
	return clampf(_ukuran.length() * 0.35, 0.1, 0.36)

func pakai(p: PemainJelajah) -> void:
	p.angkat(self)

## Di tangan: tidak menabrak apa-apa, digerakkan PemainJelajah.
func ambil() -> void:
	dibawa = true
	freeze = true
	collision_layer = 0
	bangunkan_sekitar()
	Bunyi.ui("ambil", -6.0, 0.8)

## Yang bertumpu di atasnya harus ikut jatuh.
func bangunkan_sekitar(oleh_mandor: bool = false) -> void:
	for a in get_tree().get_nodes_in_group("angkat"):
		var b := a as Angkat
		var ke := b.global_position - global_position
		if b != self and not b.dibawa and Vector2(ke.x, ke.z).length() < 1.0 and ke.y > 0.05 and ke.y < 2.8:
			b.lepas(Vector3.ZERO, oleh_mandor)

func lepas(laju: Vector3, oleh_mandor: bool = false) -> void:
	dibawa = false
	_oleh_mandor = oleh_mandor
	if oleh_mandor and laju != Vector3.ZERO:
		bangunkan_sekitar(true)
	collision_layer = Benda.LAPIS_BENDA
	freeze = false
	sleeping = false
	_diam = 0.0
	_jeda = 0.0
	_dilempar = laju.length() > 4.0
	linear_velocity = laju
	angular_velocity = Vector3(randf_range(-2, 2), randf_range(-2, 2), randf_range(-2, 2)) if _dilempar else Vector3.ZERO

func _physics_process(delta: float) -> void:
	if freeze:
		return
	_jeda -= delta
	_laju_lalu = linear_velocity.length()
	if _dilempar and _laju_lalu > 3.0:
		_cek_mandor()
	if _laju_lalu < 0.12 and angular_velocity.length() < 0.25:
		_diam += delta
		if _diam > 0.45:
			freeze = true
			_dilempar = false
	else:
		_diam = 0.0
	if global_position.y < -12.0:
		queue_free()

## Mandor bukan benda fisika, jadi lemparan yang mengenainya diperiksa di sini.
func _cek_mandor() -> void:
	var m := Jelajah.ini.penjaga()
	var ke := titik() - m.global_position
	if _oleh_mandor or ke.y < 0.1 or ke.y > 2.0 or Vector2(ke.x, ke.z).length() > 0.42 + _ukuran.x * 0.5:
		return
	_dilempar = false
	m.call("kena_batu", 2.6 if besar() else 1.9)
	if model in ["Botol", "Guci"]:
		_pecah()
		return
	linear_velocity = Vector3(-linear_velocity.x * 0.25, 1.4, -linear_velocity.z * 0.25)
	Bunyi.di(global_position, "kaleng" if model in ["Panci", "Ember"] else "taruh", 0.0, 40.0)


## Kena batu ketapel: yang rapuh pecah, sisanya terdorong.
func kena_lempar(keras: float) -> void:
	if dibawa:
		return
	if model in ["Botol", "Guci"]:
		_pecah()
	elif keras > 3.0:
		lepas(Vector3(randf_range(-1.2, 1.2), 1.6, randf_range(-1.2, 1.2)))
		Bunyi.di(global_position, "kaleng" if model in ["Panci", "Ember"] else "taruh", -2.0, 40.0)
		NoiseManager.emit_noise(global_position, float(KERAS.get(model, 12.0)), "lempar")

func _pecah() -> void:
	Bunyi.di(global_position, "kaca", -2.0, 44.0, 1.25)
	NoiseManager.emit_noise(global_position, float(KERAS.get(model, 12.0)), "lempar")
	if has_meta("isi"):
		Jelajah.ini.jatuhkan_isi(self)
	bangunkan_sekitar()
	queue_free()

func _kena_apa(badan: Node) -> void:
	if dibawa or _jeda > 0.0 or _laju_lalu < 1.4:
		return
	_jeda = 0.25
	var kuat := clampf(_laju_lalu / 9.0, 0.15, 1.0)
	var keras: float = float(KERAS.get(model, 12.0)) * (0.35 + 0.65 * kuat)
	if badan.has_method("kena_lempar") and _dilempar:
		badan.call("kena_lempar", _laju_lalu)
	if model in ["Botol", "Guci"] and _laju_lalu > 4.5:
		_pecah()
		return
	Bunyi.di(global_position, "kaleng" if model in ["Panci", "Ember"] else "taruh", linear_to_db(kuat) - 2.0, 40.0)
	if not _oleh_mandor:
		NoiseManager.emit_noise(global_position, keras, "lempar")
