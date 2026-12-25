class_name Latihan
extends Node
## Latihan di level 1: satu hal pada satu waktu, dan langkah berikutnya muncul setelah yang ini
## dikerjakan. Langkah yang sudah selesai tidak diulang kalau levelnya dicoba lagi.

const URUT: Array[String] = ["lihat", "jalan", "potong", "ambil", "penuhi", "bawa", "muat", "lari"]

## Langkah yang sudah selesai sejak game dibuka.
static var selesai: Dictionary = {}

var gmm: GameModeManager
var _p: Player
var _kini: String = ""
var _pohon: PalmTree = null
var _hitung := 0.0                     # kemajuan langkah: derajat, meter, atau detik
var _yaw := 0.0
var _jeda := 0.0
var _kejadian: Dictionary = {}

func siapkan(g: GameModeManager) -> void:
	gmm = g
	_p = gmm.player
	_yaw = _p.player_controller.yaw
	var kerja := _p.interaction_system
	kerja.tandan_dipotong.connect(func(b: Fruit) -> void:
		if b.masak(): _kejadian["potong"] = true)
	kerja.tandan_diambil.connect(func(_b: Fruit) -> void: _kejadian["ambil"] = true)
	kerja.dimuat.connect(func(_w: int) -> void: _kejadian["muat"] = true)

func _process(delta: float) -> void:
	if gmm == null or not gmm.is_round_active or gmm.ui_manager.pengumuman.sedang_tampil():
		return
	if _jeda > 0.0:
		_jeda -= delta
		if _jeda <= 0.0:
			_kini = ""
		return
	if _kini == "":
		_berikutnya()
		return
	_ukur(delta)
	gmm.ui_manager.petunjuk.tulis(Loc.t("train_" + _kini), _tombol(_kini))
	if _sudah():
		selesai[_kini] = true
		gmm.ui_manager.petunjuk.centang()
		gmm.ui_manager.tempat.hapus()
		Bunyi.ui("tujuan", -10.0, 1.2)
		_jeda = 0.8

func _berikutnya() -> void:
	for langkah in URUT:
		if not selesai.has(langkah):
			_mulai(langkah)
			return
	# yang terakhir menunggu penjaganya keluar
	if not selesai.has("sembunyi"):
		gmm.ui_manager.petunjuk.visible = false
		if gmm.misi.tahap == 2:
			_mulai("sembunyi")
		return
	gmm.ui_manager.petunjuk.visible = false
	queue_free()

func _tombol(langkah: String) -> Array[String]:
	var nama: Array = {
		"jalan": ["move_forward", "move_left", "move_back", "move_right"], "potong": ["harvest"], "ambil": ["harvest"],
		"penuhi": ["harvest"], "muat": ["harvest"], "lari": ["sprint"], "sembunyi": ["crouch", "harvest"],
	}.get(langkah, [])
	var hasil: Array[String] = []
	for n: String in nama:
		var t := Settings.nama_tombol(n)
		if not hasil.has(t):           # di gamepad keempat arah adalah satu stik
			hasil.append(t)
	return hasil

func _mulai(langkah: String) -> void:
	_kini = langkah
	_hitung = 0.0
	_kejadian.clear()
	_yaw = _p.player_controller.yaw
	gmm.ui_manager.petunjuk.tampilkan(Loc.t("train_" + langkah), _tombol(langkah), (URUT + ["sembunyi"]).find(langkah) + 1, URUT.size() + 1)
	if langkah in ["jalan", "potong"]:
		_pohon = _pohon_terdekat()
	if langkah == "jalan" and _pohon:
		gmm.ui_manager.tempat.tunjuk(_pohon.global_position + Vector3.UP * 3.1, "mark_palm")

func _pohon_terdekat() -> PalmTree:
	var baik: PalmTree = null
	for t: PalmTree in get_tree().get_nodes_in_group("tree"):
		if t.get_ripe_count() > 0 and (baik == null or _p.global_position.distance_to(t.global_position) < _p.global_position.distance_to(baik.global_position)):
			baik = t
	return baik

func _ukur(delta: float) -> void:
	match _kini:
		"lihat":
			var y := _p.player_controller.yaw
			_hitung += absf(rad_to_deg(angle_difference(_yaw, y)))
			_yaw = y
		"lari":
			if _p.is_sprinting():
				_hitung += delta
		"sembunyi":
			if _p.is_hidden() or _p.is_crouching():
				_hitung += delta

func _sudah() -> bool:
	match _kini:
		"lihat":
			return _hitung > 60.0
		"jalan":
			return _pohon == null or Vector2(_p.global_position.x - _pohon.global_position.x, _p.global_position.z - _pohon.global_position.z).length() < 5.0
		"potong", "ambil", "muat":
			return _kejadian.has(_kini) or (_kini == "potong" and _p.get_carried_ripe_kg() > 0)
		"penuhi":
			return _p.get_carried_ripe_kg() >= 50 or gmm.inventory_system.get_delivered_ripe_kg() > 0
		"bawa":
			return gmm.truk.bisa_dijangkau(_p.global_position) or gmm.inventory_system.get_delivered_ripe_kg() > 0
		"lari":
			return _hitung > 1.0
		"sembunyi":
			return _hitung > 1.5
	return true
