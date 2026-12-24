extends Node3D
class_name InteractionSystem
## Semua yang dikerjakan dengan satu tombol (E, atau klik kiri selama bukan ketapel): memotong,
## mengambil, memuat ke truk, naik truk, bersembunyi, mematikan genset, mengambil kunci.
##
## Sasaran dicari dengan kerucut di sekitar arah pandang dan menempel pada sasaran yang sekarang, jadi
## pemain cukup melihat ke arahnya. Pekerjaan jalan selama tombol ditahan, dan batal kalau dilepas.

enum Aksi { TIDAK, POTONG, AMBIL, MUAT, NAIK, SEMBUNYI, KELUAR, BENDA, KETERANGAN }

var camera: Camera3D
var player_controller: PlayerController

const JANGKAU_POTONG := 5.7            # dari mata ke tandan di pohon
const JANGKAU_AMBIL := 2.7             # dari kaki ke tandan di tanah
const JANGKAU_BENDA := 2.8
const JANGKAU_SEMAK := 2.7
const KERUCUT_POTONG := deg_to_rad(20.0)
const KERUCUT_AMBIL := deg_to_rad(38.0)
const KERUCUT_BENDA := deg_to_rad(28.0)
const LENGKET := 0.72                  # sasaran yang sekarang dianggap lebih dekat sebanyak ini
const LEPAS := deg_to_rad(7.0)         # dan baru dilepas sejauh ini di luar kerucutnya
const JARAK_POHON := 7.5

const LAMA := {Aksi.POTONG: 0.75, Aksi.AMBIL: 0.2, Aksi.MUAT: 0.15, Aksi.NAIK: 0.7, Aksi.BENDA: 1.2}

var aksi: Aksi = Aksi.TIDAK
var sasaran: Node3D = null
var maju: float = 0.0                  # kemajuan pekerjaan, 0..1

signal tandan_dipotong(buah: Fruit)
signal tandan_diambil(buah: Fruit)
signal dimuat(berat: int)

var _pemain: Player
var _ui: UIManager = null
var _baru_ditekan := false             # tombolnya ditekan khusus untuk sasaran ini
var _tahan_lalu := false
var _pohon_dekat: Array[PalmTree] = []
var _waktu_pohon := 0.0

func _ready() -> void:
	_pemain = get_parent() as Player

func _ambil_ui() -> UIManager:
	if _ui == null:
		_ui = get_tree().get_first_node_in_group("ui_manager") as UIManager
	return _ui

func _process(delta: float) -> void:
	if camera == null or player_controller == null or _ambil_ui() == null:
		return
	if player_controller.input_locked:
		_bersihkan()
		return
	_waktu_pohon -= delta
	if _waktu_pohon <= 0.0:
		_waktu_pohon = 0.2
		_kumpulkan_pohon()
	_cari()
	_kerjakan(delta)
	_tampilkan()

func _bersihkan() -> void:
	aksi = Aksi.TIDAK
	sasaran = null
	maju = 0.0
	player_controller.titik_kerja = Vector3.INF
	player_controller.sedang_memotong = false
	_ui.hapus_ajakan()

func _kumpulkan_pohon() -> void:
	_pohon_dekat.clear()
	for p in get_tree().get_nodes_in_group("tree"):
		if p is PalmTree and _datar(p.global_position) < JARAK_POHON:
			_pohon_dekat.append(p)

func _datar(titik: Vector3) -> float:
	var p := _pemain.global_position
	return Vector2(titik.x - p.x, titik.z - p.z).length()

# ===================== MENCARI SASARAN =====================
func _cari() -> void:
	var aksi_lalu := aksi
	var sasaran_lalu := sasaran
	aksi = Aksi.TIDAK
	sasaran = null

	if player_controller.semak != null:
		aksi = Aksi.KELUAR
		sasaran = player_controller.semak
	else:
		var asal := camera.global_position
		var arah := -camera.global_basis.z
		var terbaik := INF
		# tandan di pohon
		for p in _pohon_dekat:
			if not is_instance_valid(p):
				continue
			for b in p.tandan_tergantung():
				var ke := b.global_position - asal
				if ke.length() > JANGKAU_POTONG:
					continue
				var sudut := arah.angle_to(ke)
				var nilai := sudut + (0.0 if b.masak() else deg_to_rad(4.0))
				if b == sasaran_lalu:
					nilai *= LENGKET
				if sudut > KERUCUT_POTONG + (LEPAS if b == sasaran_lalu else 0.0) or nilai >= terbaik:
					continue
				if _terhalang(asal, b):
					continue
				terbaik = nilai
				aksi = Aksi.POTONG
				sasaran = b
		# tandan di tanah: yang masak di dekat kaki tidak perlu dibidik tepat
		for n in get_tree().get_nodes_in_group("buah_jatuh"):
			var b := n as Fruit
			if b == null or not b.masak() or b.is_queued_for_deletion():
				continue
			if not b.can_be_collected and aksi != Aksi.TIDAK:
				continue                    # yang masih jatuh tidak menghalangi tandan berikutnya
			var d := _datar(b.global_position)
			if d > JANGKAU_AMBIL:
				continue
			var ke := b.global_position - asal
			var sudut := arah.angle_to(ke)
			var nilai := sudut * 0.6 + d * 0.05
			if b == sasaran_lalu:
				nilai *= LENGKET
			if (sudut > KERUCUT_AMBIL and not (d < 1.7 and arah.y < -0.25)) or nilai >= terbaik:
				continue
			terbaik = nilai
			aksi = Aksi.AMBIL
			sasaran = b
		# benda khusus: genset, kunci
		for n in get_tree().get_nodes_in_group("benda_kerja"):
			var b := n as Node3D
			if b == null or not b.call("bisa_dipakai"):
				continue
			if _datar(b.global_position) > JANGKAU_BENDA:
				continue
			var sudut := arah.angle_to(b.call("titik_benda") - asal)
			if sudut < KERUCUT_BENDA and sudut < terbaik:
				terbaik = sudut
				aksi = Aksi.BENDA
				sasaran = b
		# keranjang penuh: tandan di tanah tidak boleh menghalangi truk atau semak di dekatnya
		if aksi == Aksi.TIDAK or (aksi == Aksi.AMBIL and not _pemain.muat_lagi((sasaran as Fruit).berat)):
			_cari_truk_dan_semak(arah)

	if aksi != aksi_lalu or sasaran != sasaran_lalu:
		maju = 0.0
		# berpindah ke pekerjaan sejenis boleh tanpa melepas tombol; yang lain perlu tekanan baru
		if not (aksi in [Aksi.POTONG, Aksi.AMBIL] and aksi_lalu in [Aksi.POTONG, Aksi.AMBIL, Aksi.TIDAK] and not _mentah()):
			_baru_ditekan = false

func _cari_truk_dan_semak(arah: Vector3) -> void:
	var truk := get_tree().get_first_node_in_group("delivery_zone") as DeliveryZone
	if truk and truk.bisa_dijangkau(_pemain.global_position):
		sasaran = truk
		if _pemain.get_carried_ripe_fruits() > 0:
			aksi = Aksi.MUAT
		elif truk.boleh_naik():
			aksi = Aksi.NAIK
		else:
			aksi = Aksi.KETERANGAN
		return
	var terdekat := JANGKAU_SEMAK
	for s in get_tree().get_nodes_in_group("hiding_bush"):
		var semak := s as Node3D
		var d := _datar(semak.global_position)
		if d >= terdekat:
			continue
		var ke := semak.global_position - _pemain.global_position
		ke.y = 0.0
		var datar := Vector3(arah.x, 0.0, arah.z)
		if d > 1.5 and datar.angle_to(ke) > deg_to_rad(60.0):
			continue
		terdekat = d
		aksi = Aksi.SEMBUNYI
		sasaran = semak

func _mentah() -> bool:
	return aksi == Aksi.POTONG and sasaran is Fruit and not (sasaran as Fruit).masak()

## Tandan di balik batang tidak bisa dibidik.
func _terhalang(asal: Vector3, b: Fruit) -> bool:
	var q := PhysicsRayQueryParameters3D.create(asal, b.global_position, 1, [_pemain.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return not hit.is_empty() and (hit["position"] as Vector3).distance_to(b.global_position) > 0.62

# ===================== BEKERJA =====================
func _tombol_ditahan() -> bool:
	return Input.is_action_pressed("harvest") or (Input.is_action_pressed("shoot") and not player_controller.is_ketapel_active())

func _kerjakan(delta: float) -> void:
	var tahan := _tombol_ditahan()
	if tahan and not _tahan_lalu:
		_baru_ditekan = true
		_mulai()
	elif not tahan:
		_baru_ditekan = false
	_tahan_lalu = tahan

	var kerja := tahan and _boleh_jalan()
	player_controller.sedang_memotong = kerja and aksi == Aksi.POTONG
	player_controller.titik_kerja = (sasaran as Fruit).titik_tangkai() if aksi == Aksi.POTONG else Vector3.INF
	if not kerja:
		maju = move_toward(maju, 0.0, delta * 5.0)
		return
	if maju == 0.0 and aksi == Aksi.POTONG:
		Bunyi.ui("potong", -7.0, randf_range(0.9, 1.1))
	maju += delta / _lama()
	if maju >= 1.0:
		maju = 0.0
		_selesai()

func _lama() -> float:
	var t: float = LAMA.get(aksi, 0.5)
	if aksi == Aksi.POTONG:
		if GameState.punya_alat("mata_egrek"):
			t *= 0.6
		if (sasaran as Fruit).besar:
			t *= 2.2
	return t

## Pekerjaan yang mengubah banyak hal hanya jalan kalau tombolnya memang ditekan untuk itu.
func _boleh_jalan() -> bool:
	match aksi:
		Aksi.POTONG:
			return _baru_ditekan or not _mentah()
		Aksi.AMBIL:
			return (sasaran as Fruit).can_be_collected and _pemain.muat_lagi((sasaran as Fruit).berat)
		Aksi.MUAT:
			return true
		Aksi.NAIK, Aksi.BENDA:
			return _baru_ditekan
	return false

## Yang terjadi tepat saat tombol ditekan, supaya setiap tekanan langsung dijawab.
func _mulai() -> void:
	match aksi:
		Aksi.POTONG:
			player_controller.switch_tool(PlayerController.Tool.EGREK)
		Aksi.AMBIL:
			player_controller.switch_tool(PlayerController.Tool.TOJOK)
			if not _pemain.muat_lagi((sasaran as Fruit).berat):
				Bunyi.ui("saklar", -8.0, 0.7)
				_ui.tolak_ajakan()
		Aksi.SEMBUNYI:
			(sasaran as HidingBush).masuk(_pemain)
		Aksi.KELUAR:
			player_controller.keluar_semak()
		Aksi.KETERANGAN:
			Bunyi.ui("saklar", -10.0, 0.7)
			_ui.tolak_ajakan()
		Aksi.TIDAK:
			player_controller.hentak_tusuk()

func _selesai() -> void:
	match aksi:
		Aksi.POTONG:
			var b := sasaran as Fruit
			player_controller.hentak_potong()
			Bunyi.ui("potong", -3.0, 0.85)
			NoiseManager.emit_noise(_pemain.global_position, NoiseManager.LOUDNESS_HARVEST, "panen")
			b.fall_from_tree(_pemain.global_position)
			tandan_dipotong.emit(b)
			if not b.masak():
				_baru_ditekan = false
		Aksi.AMBIL:
			var b := sasaran as Fruit
			player_controller.switch_tool(PlayerController.Tool.TOJOK)
			player_controller.hentak_tusuk()
			Bunyi.ui("tusuk", -5.0, randf_range(0.92, 1.1))
			_pemain.add_to_inventory(b.berat)
			tandan_diambil.emit(b)
			b.remove_from_group("buah_jatuh")
			b.queue_free()
		Aksi.MUAT:
			var berat := _pemain.keluarkan_satu()
			if berat > 0:
				(sasaran as DeliveryZone).terima(berat, camera.global_position)
				player_controller.hentak_tusuk()
				player_controller.isi_batu()
				NoiseManager.emit_noise(_pemain.global_position, NoiseManager.LOUDNESS_LOAD, "muat")
				dimuat.emit(berat)
			_baru_ditekan = false          # naik truk butuh tekanan tersendiri
		Aksi.NAIK:
			_baru_ditekan = false
			(sasaran as DeliveryZone).naik()
		Aksi.BENDA:
			_baru_ditekan = false
			sasaran.call("pakai", _pemain)

# ===================== AJAKAN DAN PENANDA =====================
func _tampilkan() -> void:
	var e := Settings.nama_tombol("harvest")
	match aksi:
		Aksi.POTONG:
			var b := sasaran as Fruit
			if b.masak():
				_ui.ajak(Loc.t("p_cut_big" if b.besar else "p_cut") % b.berat, e, true)
			else:
				_ui.ajak(Loc.t("p_cut_unripe"), e, true, true)
			_ui.tandai(b.global_position, 0.34 if not b.besar else 0.5, maju, b.masak())
		Aksi.AMBIL:
			var b := sasaran as Fruit
			if not _pemain.muat_lagi(b.berat):
				_ui.ajak(Loc.t("p_full") % _pemain.kapasitas(), "", false, true)
			elif b.can_be_collected:
				_ui.ajak(Loc.t("p_pick") % b.berat, e, true)
			else:
				_ui.ajak(Loc.t("p_wait"), "")
			_ui.tandai(b.global_position, 0.34 if not b.besar else 0.5, maju, true)
		Aksi.MUAT:
			_ui.ajak(Loc.t("p_load") % _pemain.get_carried_ripe_kg(), e, true)
			_ui.tandai((sasaran as DeliveryZone).titik_bak(), 0.8, maju, true)
		Aksi.NAIK:
			_ui.ajak(Loc.t("p_leave"), e, true)
			_ui.tandai((sasaran as DeliveryZone).titik_kabin(), 0.7, maju, true)
		Aksi.KETERANGAN:
			_ui.ajak((sasaran as DeliveryZone).keterangan(), "")
			_ui.hapus_tanda()
		Aksi.SEMBUNYI:
			_ui.ajak(Loc.t("p_hide"), e)
			_ui.hapus_tanda()
		Aksi.KELUAR:
			_ui.ajak(Loc.t("p_unhide"), e)
			_ui.hapus_tanda()
		Aksi.BENDA:
			_ui.ajak(sasaran.call("ajakan"), e, true)
			_ui.tandai(sasaran.call("titik_benda"), 0.35, maju, true)
		_:
			_ui.hapus_ajakan()
