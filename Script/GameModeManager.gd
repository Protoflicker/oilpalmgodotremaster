extends Node3D
class_name GameModeManager
## Menjalankan satu level: menyusun kebun, menaruh penghuninya, menghitung waktu dan kuota, lalu
## menentukan akhirnya. Isi tiap level ada di GameState.LEVEL_CONFIG.
##
## MENANG: kuota terpenuhi, lalu pemain naik ke truk (atau waktunya habis selagi ia di samping truk).
## KALAH : tertangkap penjaga, diserang satwa, digigit ular, sopirnya kabur, atau waktu habis.

@export var level_number: int = 1

# Peta di adegan level dibuat separuh ukuran; di sini diperbesar.
@export var world_scale: float = 2.0
@export var hiding_bush_count: int = 38
@export var hiding_bush_area: Vector3 = Vector3(110, 0, 110)
# Pohon panen tambahan selain yang sudah ada di adegan.
@export var extra_tree_count: int = 35

const LEBAR_SUNGAI: float = 16.0
const TENGAH_SUNGAI := -19.0          # di antara dua blok; penyeberangan keringnya hanya jembatan
const LAMA_TERTANGKAP := 0.62          # dunia masih bergerak selama ini, lalu berhenti pada wajahnya
const GENTING := 30.0                  # detik terakhir

var hiding_bush_scene: PackedScene = preload("res://Scene/HidingBush.tscn")
var pondok_scene: PackedScene = preload("res://Scene/Pondok.tscn")
var tree_scene: PackedScene = preload("res://Scene/Tree.tscn")
var river_scene: PackedScene = preload("res://Scene/RiverBridge.tscn")

var kebun: Kebun = null
var truk: DeliveryZone = null
var pondok: Pondok = null
var inventory_system: InventorySystem
var npc_manager: NPCManager
var ui_manager: UIManager
var player: Player = null
var misi: Misi = null

var quota_kg: int = 0
var round_duration: float = 300.0
var remaining_time: float = 0.0
var is_round_active: bool = false
var has_ended: bool = false
var quota_met: bool = false
## Berapa kali penjaga mengejar pemain di ronde ini.
var kali_terlihat: int = 0
var _cfg: Dictionary = {}
var _pohon_besar: PalmTree = null
var _terkirim := -1
var _detik := -1

signal game_time_updated(remaining_time: float)
signal quota_updated(current_kg: int, target_kg: int)
signal round_started()
signal kuota_tercapai()
signal menang(hasil: Dictionary)
signal kalah(sebab: String, data: Dictionary)

func _ready() -> void:
	add_to_group("game_mode_manager")
	GameState.set_current_level(level_number)
	NoiseManager.redam = 1.0
	NoiseManager.current_noise_level = 0.0
	_mulai.call_deferred()

func _mulai() -> void:
	inventory_system = get_tree().get_first_node_in_group("inventory_system") as InventorySystem
	npc_manager = get_tree().get_first_node_in_group("npc_manager") as NPCManager
	ui_manager = get_tree().get_first_node_in_group("ui_manager") as UIManager
	player = get_tree().get_first_node_in_group("player") as Player
	truk = get_tree().get_first_node_in_group("delivery_zone") as DeliveryZone
	await get_tree().process_frame
	_cfg = GameState.get_config(level_number)
	quota_kg = int(_cfg["quota_kg"])
	round_duration = float(_cfg["round_duration"])
	_scale_world()
	_apply_atmosphere()
	_taruh_pondok()
	get_tree().current_scene.add_child(HorrorOverlay.new())
	_siapkan_kebun()
	_fill_plantation()
	_isi_pohon()
	_scatter_hiding_bushes()
	_spawn_river()
	kebun.bangun()
	_taruh_pemain()
	_taruh_penghuni()
	truk.weight_threshold_per_model = maxi(quota_kg / 4, 15)       # tumpukan di bak naik tiap seperempat kuota
	truk.pemain_naik.connect(_win)
	truk.sopir_kabur.connect(_lose.bind("sopir", {}))
	player.player_caught.connect(_lose)
	misi = Misi.new()
	add_child(misi)
	misi.pohon_besar = _pohon_besar
	misi.siapkan(self)
	if bool(_cfg.get("latihan", false)):
		var latihan := Latihan.new()
		add_child(latihan)
		latihan.siapkan(self)
	start_round()
	if not GameState.lewati_pengarahan:
		ui_manager.tampilkan_pengarahan()

# ===================== RONDE =====================
func start_round() -> void:
	remaining_time = round_duration
	is_round_active = true
	has_ended = false
	quota_met = false
	truk.aktif = true
	round_started.emit()
	game_time_updated.emit(remaining_time)
	quota_updated.emit(0, quota_kg)

func _process(delta: float) -> void:
	if not is_round_active or has_ended:
		return
	remaining_time = maxf(remaining_time - delta, 0.0)
	var detik := ceili(remaining_time)
	if detik != _detik:
		_detik = detik
		game_time_updated.emit(remaining_time)
		_tiap_detik(detik)
	_periksa_kuota()
	if remaining_time <= 0.0:
		# yang sudah di samping truk dengan kuota penuh sempat melompat naik
		if quota_met and truk.boleh_naik() and truk.bisa_dijangkau(player.global_position):
			_win()
		else:
			_lose("waktu", {})

func _tiap_detik(detik: int) -> void:
	if detik == int(GENTING):
		truk.klakson()
		truk.siap_berangkat()
		if ui_manager:
			ui_manager.peringatkan("time_warn", GENTING)
	elif detik < int(GENTING):
		Bunyi.ui("detak", -10.0 + 8.0 * (1.0 - detik / GENTING))
		if detik == 10:
			truk.klakson()

func _periksa_kuota() -> void:
	var sekarang := inventory_system.get_delivered_ripe_kg()
	if sekarang == _terkirim:
		return
	_terkirim = sekarang
	quota_updated.emit(sekarang, quota_kg)
	if not quota_met and sekarang >= quota_kg:
		quota_met = true
		truk.kuota_cukup = true
		truk.siap_berangkat()
		truk.klakson()
		Bunyi.ui("cukup", -2.0)
		kuota_tercapai.emit()

## Dipanggil penjaga saat ia mulai mengejar.
func pemain_terlihat() -> void:
	kali_terlihat += 1
	misi.terlihat()

func _win() -> void:
	if has_ended:
		return
	has_ended = true
	is_round_active = false
	truk.aktif = false
	player.player_controller.lock_input(true)
	get_tree().paused = true
	var hasil := _hitung_hasil()
	hasil.merge(GameState.catat_menang(level_number, hasil["nilai"], hasil["total"], hasil["tujuan"]))
	truk.pergi()
	menang.emit(hasil)

func _hitung_hasil() -> Dictionary:
	var kg := inventory_system.get_delivered_ripe_kg()
	var detik := int(remaining_time)
	var tercapai := misi.tutup()
	var daftar := misi.daftar().map(func(d: Array) -> Array: return [d[0], d[2] == Misi.Status.TERCAPAI])
	return {
		"kg": kg, "uang_buah": kg * GameState.HARGA_KG,
		"detik": detik, "uang_waktu": detik * GameState.HARGA_DETIK,
		"tujuan": tercapai, "daftar_tujuan": daftar, "uang_tujuan": tercapai.size() * GameState.HARGA_TUJUAN,
		"total": kg * GameState.HARGA_KG + detik * GameState.HARGA_DETIK + tercapai.size() * GameState.HARGA_TUJUAN,
		"nilai": 1 + (1 if tercapai.size() >= 2 else 0) + (1 if tercapai.size() >= 3 else 0),
	}

func _lose(sebab: String, data: Dictionary) -> void:
	if has_ended:
		return
	has_ended = true
	is_round_active = false
	truk.aktif = false
	player.player_controller.lock_input(true)
	data["kg"] = inventory_system.get_delivered_ripe_kg()
	data["bawa"] = player.get_carried_ripe_kg()
	data["kuota"] = quota_kg
	if sebab in ["waktu", "sopir"]:
		get_tree().paused = true
		truk.pergi(true)
	else:
		get_tree().call_group("horror_overlay", "tangkap")
		await get_tree().create_timer(LAMA_TERTANGKAP, false).timeout
		if not is_inside_tree():
			return
		get_tree().paused = true
	kalah.emit(sebab, data)

func get_remaining_time() -> float:
	return remaining_time

# ===================== DUNIA =====================
## Tanah diperbesar utuh; yang lain hanya direnggangkan, ukuran dan ketinggiannya tetap.
func _scale_world() -> void:
	var f := world_scale
	var root := get_tree().current_scene
	var tanah := root.get_node_or_null("StaticBody3D") as Node3D
	if tanah:
		# tebal lantainya ikut membesar; permukaannya harus tetap di ketinggian semula
		tanah.position.y -= 0.05 * tanah.scale.y * (f - 1.0)
		tanah.scale *= f
	for nama: String in ["Trees", "DeliveryZones"]:
		var induk := root.get_node_or_null(nama) as Node3D
		if induk == null:
			continue
		_scale_xz(induk, f)
		for c in induk.get_children():
			if c is Node3D:
				_scale_xz(c as Node3D, f)
	for m in npc_manager.manual_spawn_points:
		_scale_xz(m, f)
	_scale_xz(player, f)
	hiding_bush_area *= f

func _scale_xz(n: Node3D, f: float) -> void:
	n.position = Vector3(n.position.x * f, n.position.y, n.position.z * f)

func _taruh_pondok() -> void:
	var jumlah := Vector3.ZERO
	for m in npc_manager.manual_spawn_points:
		jumlah += m.global_position
	var tengah := jumlah / maxf(npc_manager.manual_spawn_points.size(), 1.0)
	pondok = pondok_scene.instantiate() as Pondok
	var pos := _ground_at(tengah)
	get_tree().current_scene.add_child(pondok)
	pondok.global_position = pos

func _ground_at(p: Vector3) -> Vector3:
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, 40.0, p.z), Vector3(p.x, -40.0, p.z), 1, [player.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return hit["position"] if hit else Vector3(p.x, 0.0, p.z)

## Satu level = satu cetakan. Warna tinta, langit, kabut, dan bulannya ada di Cukil.gd.
func _apply_atmosphere() -> void:
	var root := get_tree().current_scene
	var env_node := _cari_jenis(root, "WorldEnvironment") as WorldEnvironment
	var sun := _cari_jenis(root, "DirectionalLight3D") as DirectionalLight3D
	Cukil.pasang(Cukil.untuk_level(level_number), env_node.environment if env_node else null, sun)

func _cari_jenis(root: Node, jenis: String) -> Node:
	if root.is_class(jenis):
		return root
	for n in root.find_children("*", jenis, true, false):
		return n
	return null

# ===================== KEBUN =====================
func _siapkan_kebun() -> void:
	var pohon: Array[Vector3] = []
	for t in get_tree().get_nodes_in_group("tree"):
		pohon.append((t as Node3D).global_position)
		(t as Node3D).rotation.y = randf() * TAU

	# Tempat yang harus tetap terbuka: titik awal, truk, dan halaman pondok.
	var kosong: Array[Vector3] = []
	kosong.append(Vector3(player.global_position.x, player.global_position.z, 7.0))
	kosong.append(Vector3(truk.global_position.x, truk.global_position.z, 8.0))
	var cetakan := Cukil.untuk_level(level_number)
	kebun = Kebun.new()
	kebun.name = "Kebun"
	get_tree().current_scene.add_child(kebun)
	kebun.siapkan({
		"tanah_y": pondok.global_position.y,
		"jarak_kabut": cetakan["haze_to"],
		"hujan": cetakan.get("hujan", 0.0),
		"sungai": _rentang_sungai(),
		"pohon": pohon,
		"pondok": pondok.global_position,
		"kosong": kosong,
		"benih": 1998 + level_number,
	})
	npc_manager.tanah_y = kebun.tanah_y

func _batas_ambil() -> Vector2:
	return Vector2(hiding_bush_area.x, hiding_bush_area.z) * 0.5

func _scatter_hiding_bushes() -> void:
	for pos in kebun.ambil_sela(hiding_bush_count, _batas_ambil()):
		var bush := hiding_bush_scene.instantiate() as Node3D
		get_tree().current_scene.add_child(bush)
		bush.global_position = pos
		bush.rotation.y = randf() * TAU

## Pohon panen tambahan menempati petak acak di barisan, bukan sembarang titik.
func _fill_plantation() -> void:
	var jauhi: Array[Vector3] = [player.global_position, pondok.global_position, truk.global_position]
	for pos in kebun.ambil_petak(extra_tree_count, _batas_ambil(), jauhi):
		_tanam(pos)
	if _cfg.has("pohon_besar"):
		_pohon_besar = _tanam(kebun.ambil_petak_di(_cfg["pohon_besar"]))

func _tanam(pos: Vector3) -> PalmTree:
	var t := tree_scene.instantiate() as PalmTree
	get_tree().current_scene.add_child(t)
	t.global_position = pos
	t.rotation.y = randf() * TAU
	return t

func _isi_pohon() -> void:
	var masak: Vector2i = _cfg["masak"]
	var mentah: Vector2i = _cfg["mentah"]
	for p: PalmTree in get_tree().get_nodes_in_group("tree"):
		var isi := masak
		if bool(_cfg.get("has_river", false)):
			# seberang sungai lebih lebat, supaya menyeberang ada gunanya
			isi += Vector2i.ONE if p.global_position.z < TENGAH_SUNGAI else Vector2i(-1, 0)
		p.isi_ulang(isi, mentah, p == _pohon_besar)

## Rentang z sungai (utara, selatan), atau nol bila level ini tidak punya sungai.
func _rentang_sungai() -> Vector2:
	if not bool(_cfg.get("has_river", false)):
		return Vector2.ZERO
	return Vector2(TENGAH_SUNGAI - LEBAR_SUNGAI * 0.5, TENGAH_SUNGAI + LEBAR_SUNGAI * 0.5)

func _spawn_river() -> void:
	var rentang := _rentang_sungai()
	HarvesterNPC.sungai = rentang
	if rentang == Vector2.ZERO:
		return
	var rb := river_scene.instantiate() as RiverBridge
	rb.length = 620.0        # dari ujung ke ujung peta
	rb.width = LEBAR_SUNGAI
	get_tree().current_scene.add_child(rb)
	rb.global_position = Vector3(Kebun.JALAN_X, kebun.tanah_y, TENGAH_SUNGAI)

# ===================== PENGHUNI =====================
func _taruh_pemain() -> void:
	player.global_position.y = kebun.tanah_y + 0.02
	player.player_controller.setelah_dipindah()

func _taruh_penghuni() -> void:
	var mata: Dictionary = _cfg.get("mata_penjaga", {})
	for rute: Array in _cfg.get("penjaga", []):
		npc_manager.munculkan_penjaga(rute, mata)
	for titik: Vector2 in _cfg.get("babi", []):
		npc_manager.munculkan_satwa(titik)
	if bool(_cfg.get("harimau", false)):
		npc_manager.munculkan_satwa(Vector2(-40.0, -72.0), true)
