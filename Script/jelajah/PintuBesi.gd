class_name PintuBesi
extends Benda
## Pintu besi di bawah tangga. Tiga hal menahannya: rantai, engkol yang hilang, dan kunci besar.
## Urutannya bebas, dan yang sudah beres tetap beres. Membukanya lama dan terdengar ke seluruh rumah.

const LAMA_ENGKOL := 4.5

var terbuka := false
var _model: Node3D
var _badan: Benda.Kena
var _bunyi := 0.0

func _ready() -> void:
	super()
	_model = Aset.buat("Pintu_Besi", true)
	add_child(_model)
	_badan = Benda.badan_kena(self, Vector3(0.9, 1.85, 0.1), Vector3(0, 0.92, 0), LAPIS_DUNIA)
	_badan.kena.connect(func(_k: float) -> void:
		Bunyi.di(global_position + Vector3.UP, "pintu_besi", -14.0, 40.0, 1.6)
		NoiseManager.emit_noise(global_position, 16.0, "ketuk"))
	titik_lokal = Vector3(0, 1.0, 0.1)
	_susun()
	if _beres("buka"):
		_buka(false)

func _beres(bagian: String) -> bool:
	return Jelajah.ini.data["besi"].has(bagian)

func _tampak(nama: String, ya: bool) -> void:
	var b := Aset.bagian(_model, nama)
	if b:
		b.visible = ya

func _susun() -> void:
	_tampak("Rantai", not _beres("rantai"))
	_tampak("Engkol", _beres("engkol"))
	_tampak("Kunci", _beres("kunci"))

func bisa(_p: PemainJelajah) -> bool:
	return not terbuka

func jari() -> float:
	return 0.42

## Yang bisa dikerjakan sekarang, atau yang masih kurang. [ajakan, bisa dikerjakan, bagian]
func _langkah() -> Array:
	var j := Jelajah.ini
	if not _beres("rantai") and j.punya("gunting"):
		return ["potong_rantai", true, "rantai"]
	if not _beres("engkol") and j.punya("engkol"):
		return ["besi_pasang", true, "engkol"]
	if not _beres("kunci") and j.punya("kunci_besar"):
		return ["besi_putar", true, "kunci"]
	for b: String in ["rantai", "engkol", "kunci"]:
		if not _beres(b):
			return ["besi_" + b, false, b]
	return ["besi_buka", true, "buka"]

func bagian_sekarang() -> String:
	return _langkah()[2]

func ajakan(_p: PemainJelajah) -> String:
	return Cerita.t(_langkah()[0])

func tahan(_p: PemainJelajah) -> float:
	var l := _langkah()
	if not l[1]:
		return -1.0
	return {"rantai": 1.8, "engkol": 1.0, "kunci": 0.8, "buka": LAMA_ENGKOL}[l[2]]

## Selama engkolnya diputar, giginya berderak: Mandor pasti datang.
func sedang_ditahan(delta: float) -> void:
	if _langkah()[2] != "buka":
		return
	var e := Aset.bagian(_model, "Engkol")
	if e:
		e.rotation.z -= delta * 5.0
	_bunyi -= delta
	if _bunyi <= 0.0:
		_bunyi = 0.55
		Bunyi.di(global_position + Vector3.UP, "engkol", 0.0, 50.0)
		NoiseManager.emit_noise(global_position, 20.0, "engkol")

func pakai(_p: PemainJelajah) -> void:
	var l := _langkah()
	if not l[1]:
		Bunyi.di(global_position + Vector3.UP, "pintu_kunci", -8.0, 20.0, 0.8)
		Jelajah.ini.amati("besi_" + str(l[2]))
		return
	match l[2]:
		"rantai":
			Bunyi.di(global_position + Vector3.UP, "rantai_putus", 0.0, 44.0)
			NoiseManager.emit_noise(global_position, 17.0, "rantai")
		"engkol":
			Bunyi.di(global_position + Vector3.UP, "engkol", -6.0, 24.0)
			NoiseManager.emit_noise(global_position, 6.0, "engkol")
		"kunci":
			Bunyi.di(global_position + Vector3.UP, "kunci", -2.0, 24.0, 0.8)
			Jelajah.ini.data["alat"].erase("kunci_besar")
	Jelajah.ini.catat_besi(l[2])
	_susun()
	if l[2] == "buka":
		_buka(true)

func _buka(baru: bool) -> void:
	terbuka = true
	Benda.nyalakan_badan(_badan, false)
	var d := Aset.bagian(_model, "Daun")
	for n: String in ["Engkol", "Kunci", "Poros"]:
		var b := Aset.bagian(_model, n)
		if b and d and b.get_parent() != d:
			b.reparent(d)
	if d:
		if baru:
			create_tween().tween_property(d, "rotation:y", deg_to_rad(-112.0), 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		else:
			d.rotation.y = deg_to_rad(-112.0)
	if baru:
		Bunyi.di(global_position + Vector3.UP, "pintu_besi", 3.0, 70.0)
		NoiseManager.emit_noise(global_position, 34.0, "pintu_besi")
		Jelajah.ini.simpan()
