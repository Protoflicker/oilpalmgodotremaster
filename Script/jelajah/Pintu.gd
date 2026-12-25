class_name Pintu
extends Benda
## Pintu biasa, pintu papan, dan pintu gudang berdaun dua. Terbuka menjauh dari yang membukanya.
## Palang hanya bisa diangkat dari dalam; gembok dan rantai perlu alat; kunci perlu anak kuncinya.

const LAMA := 0.45

var id: String = ""
var kunci: String = ""                 # "", "palang", "rantai", "gembok", atau nama anak kunci
var terkunci: bool = false
var terbuka: bool = false
var oleh_pemain: bool = false          # dibiarkan terbuka oleh pemain: Mandor heran melihatnya
var lonceng: bool = false              # Mandor menggantungkan lonceng di sini
var dari_dalam: bool = false
var milik_rumah: bool = false          # pintu rumah mandor; hanya itu yang ia jaga

var _daun: Array = []                  # [Node3D, tanda, Kena]
var _tween: Tween = null
var _rantai: Node3D = null
var _palang: Node3D = null

static func dari_bukaan(d: Dictionary, dalam: bool) -> Pintu:
	var p := Pintu.new()
	p.id = d["id"]
	p.kunci = d.get("kunci", "")
	p.dari_dalam = dalam
	p.position = letak(d)
	p.rotation.y = putaran(d)
	var gudang: bool = d["jenis"] == "pintu_gudang"
	var model := Aset.buat({"pintu": "Pintu", "pintu_papan": "Pintu_Papan", "pintu_gudang": "Pintu_Gudang"}[d["jenis"]], dalam)
	p.add_child(model)
	var nama: Array = [["Daun_Kiri", 1.0], ["Daun_Kanan", -1.0]] if gudang else [["Daun", 1.0]]
	for n: Array in nama:
		var daun := Aset.bagian(model, n[0])
		if daun == null:
			continue
		var u := Vector3(1.24, 2.74, 0.12) if gudang else Vector3(0.86, 2.04, 0.07)
		var b := Benda.badan_kena(daun, u, Vector3(u.x * 0.5 * float(n[1]), u.y * 0.5, 0.0))
		b.kena.connect(p._kena)
		p._daun.append([daun, n[1], b])
	p.titik_lokal = Vector3(0.0 if gudang else 0.3, 1.05, 0.0)
	return p

func _ready() -> void:
	super()
	add_to_group("pintu")
	atur_kunci(kunci != "" and not Jelajah.ini.data["buka"].has(id))

func atur_kunci(ya: bool) -> void:
	terkunci = ya
	if kunci in ["rantai", "gembok"]:
		if ya and _rantai == null:
			_rantai = Aset.buat("Rantai_Gerbang" if kunci == "rantai" else "Gembok")
			add_child(_rantai)
			_rantai.position = Vector3(0, 1.35, 0.16) if kunci == "rantai" else Vector3(0.36, 1.1, 0.12)
		elif not ya and _rantai:
			_rantai.queue_free()
			_rantai = null
	elif kunci == "palang":
		if ya and _palang == null:
			_palang = Node3D.new()
			add_child(_palang)
			Rakit.kotak(_palang, Vector3(1.12, 0.1, 0.06), Vector3(0.0, 1.32, -0.15), Color("#5e4532"), "cukil_dalam")
		elif not ya and _palang:
			_palang.queue_free()
			_palang = null

## Pintu depan bisa berganti cara menguncinya: dipalang dari dalam, atau digembok dari luar.
func ganti_kunci(jenis: String, ya: bool = true) -> void:
	atur_kunci(false)
	kunci = jenis
	atur_kunci(ya)

## Pasang lonceng kecil di atas pintu ini.
func gantung_lonceng() -> void:
	if lonceng:
		return
	lonceng = true
	var l := Aset.buat("Lonceng", dari_dalam)
	add_child(l)
	l.position = Vector3(0.2, 2.02, -0.16)

func di_dalam(titik_dunia: Vector3) -> bool:
	return to_local(titik_dunia).z < 0.0

func titik() -> Vector3:
	return to_global(titik_lokal) if not terbuka or _daun.is_empty() else (_daun[0][0] as Node3D).to_global(Vector3(0.62 * float(_daun[0][1]), 1.05, 0.0))

func ajakan(p: PemainJelajah) -> String:
	if terbuka:
		return Cerita.t("tutup")
	if not terkunci:
		return Cerita.t("buka")
	match kunci:
		"palang":
			if di_dalam(p.player_body.global_position):
				return Cerita.t("angkat_palang")
			return Cerita.t("ketuk" if milik_rumah else "dipalang")
		"rantai", "gembok":
			return Cerita.t("potong_" + kunci if Jelajah.ini.punya("gunting") else kunci)
		"kunci_kamar":
			if di_dalam(p.player_body.global_position):
				return Cerita.t("buka")
	return Cerita.t("buka_kunci" if Jelajah.ini.punya(kunci) else "terkunci")

func tahan(p: PemainJelajah) -> float:
	if terbuka or not terkunci:
		return 0.0
	match kunci:
		"palang":
			if di_dalam(p.player_body.global_position):
				return 0.7
			return 0.0 if milik_rumah else -1.0
		"rantai", "gembok":
			return 1.6 if Jelajah.ini.punya("gunting") else -1.0
		"kunci_kamar":                 # kunci kamar barak: dari dalam cukup diputar kenopnya
			if di_dalam(p.player_body.global_position):
				return 0.0
	return 0.6 if Jelajah.ini.punya(kunci) else -1.0

func pakai(p: PemainJelajah) -> void:
	var pelan := p.is_crouching()
	if terkunci and kunci == "palang" and milik_rumah and not di_dalam(p.player_body.global_position):
		Jelajah.ini.amati("pintu_" + id)
		Jelajah.ini.babak.diketuk(self)
		return
	if terkunci:
		if tahan(p) < 0.0:
			Bunyi.di(titik(), "pintu_kunci", -6.0, 20.0)
			NoiseManager.emit_noise(global_position, 5.0, "pintu")
			Jelajah.ini.amati("pintu_" + id)
			return
		if kunci in ["rantai", "gembok"]:
			Bunyi.di(titik(), "rantai_putus", 0.0, 40.0)
			NoiseManager.emit_noise(global_position, 15.0, "rantai")
		else:
			Bunyi.di(titik(), "kunci", -6.0, 14.0)
		atur_kunci(false)
		if id == "depan" and kunci == "gembok":
			Jelajah.ini.data["gembok"].erase("depan")
			kunci = "palang"
		elif kunci != "palang":
			Jelajah.ini.catat_buka(id)
	if terbuka:
		tutup(pelan)
		oleh_pemain = false
	else:
		buka(p.player_body.global_position, pelan)
		oleh_pemain = true
		Jelajah.ini.catat_jejak("pintu", id)

## Terbuka menjauh dari `dari`.
func buka(dari: Vector3, pelan: bool = false) -> void:
	if terbuka:
		return
	terbuka = true
	var s := 1.0 if to_local(dari).z > 0.0 else -1.0
	_ayun(s * deg_to_rad(102.0), LAMA * (2.2 if pelan else 1.0))
	Bunyi.di(titik(), "pintu_buka", -20.0 if pelan else -7.0, 26.0)
	NoiseManager.emit_noise(global_position, 1.5 if pelan else 6.0, "pintu")
	if lonceng and dari.distance_to(Jelajah.ini.mandor.global_position if Jelajah.ini.mandor else Vector3.INF) > 1.8:
		Bunyi.di(titik(), "lonceng", 2.0, 60.0)
		NoiseManager.emit_noise(global_position, 22.0, "lonceng")

func tutup(pelan: bool = false) -> void:
	if not terbuka:
		return
	terbuka = false
	oleh_pemain = false
	_ayun(0.0, LAMA * (2.2 if pelan else 1.0))
	Bunyi.di(titik(), "pintu_tutup", -20.0 if pelan else -8.0, 24.0)
	NoiseManager.emit_noise(global_position, 1.5 if pelan else 5.0, "pintu")

func _ayun(sudut: float, lama: float) -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_parallel()
	for d: Array in _daun:
		Benda.nyalakan_badan(d[2], false)
		_tween.tween_property(d[0], "rotation:y", sudut * float(d[1]), lama).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if sudut == 0.0:
		_tween.chain().tween_callback(func() -> void:
			for d: Array in _daun:
				Benda.nyalakan_badan(d[2], true))

func _kena(keras: float) -> void:
	Bunyi.di(titik(), "taruh", -4.0, 30.0, 0.8)
	NoiseManager.emit_noise(titik(), 8.0 + keras, "ketuk")
