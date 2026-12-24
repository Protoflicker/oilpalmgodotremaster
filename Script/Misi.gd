class_name Misi
extends Node
## Tujuan dan kejadian sebuah level. Isinya dari GameState.LEVEL_CONFIG: tujuan tambahan yang
## dicatat di sini selama ronde, dan satu kejadian yang mengubah keadaan di tengah jalan.
##
## Tujuan tambahan: muat (kg), bersih, sisa_waktu (detik), tandan_besar, genset, tak_terlihat, matang.
## Kejadian: ronda (penjaga datang belakangan), badai, truk_pindah, gerbang.

enum Status { JALAN, TERCAPAI, GAGAL }

const MULAI_BADAI := 110.0
const LAMA_BADAI := 70.0
const REDAM_BADAI := 0.45              # semua bunyi terdengar kurang dari separuh jaraknya
const BANJIR := Vector2(13.0, 20.5)    # rentang z tanah rendah di utara jalan
const KERING := Vector2(29.0, 56.0)    # rentang x di dekat truk yang tetap kering
const TRUK_KEDUA := 98.0
const JAUH_MUNCUL := 38.0              # penjaga tidak boleh muncul lebih dekat dari ini

var gmm: GameModeManager
var tujuan: Array[Dictionary] = []     # {"nama", "nilai", "status"}
var acara: String = ""
var tahap: int = 0                     # 0 belum terjadi, 1 sedang, 2 selesai
var punya_kunci: bool = false
var genset: Genset = null
var kunci: KunciGerbang = null
var gerbang: Gerbang = null
var pohon_besar: PalmTree = null

var _waktu := 0.0
var _mulai_acara := 0.0
var _cek := 0.0
var _hujan: GPUParticles3D = null
var _banjir: Array[Node3D] = []
var _suara_hujan: AudioStreamPlayer = null

func siapkan(g: GameModeManager) -> void:
	gmm = g
	acara = gmm._cfg.get("acara", "")
	for t: Array in gmm._cfg.get("tujuan", []):
		tujuan.append({"nama": t[0], "nilai": int(t[1]), "status": Status.JALAN})
	var kerja := gmm.player.interaction_system
	kerja.tandan_dipotong.connect(_dipotong)
	kerja.dimuat.connect(_dimuat)
	if _ada("genset"):
		_pasang_genset()
	if pohon_besar:
		_pasang_pita()
	if acara == "gerbang":
		_pasang_gerbang()
	if acara == "badai":
		_siapkan_badai()

func _ada(nama: String) -> bool:
	return tujuan.any(func(t: Dictionary) -> bool: return t["nama"] == nama)

# ===================== MENCATAT TUJUAN =====================
func _atur(nama: String, status: Status) -> void:
	for t in tujuan:
		if t["nama"] == nama and t["status"] == Status.JALAN:
			t["status"] = status
			if gmm.has_ended:
				return
			var kalimat := teks_tujuan(t)
			if status == Status.TERCAPAI:
				Bunyi.ui("tujuan", -2.0)
				gmm.ui_manager.show_notification(Loc.t("goal_done") % kalimat, 4.5)
			else:
				Bunyi.ui("saklar", -4.0, 0.6)
				gmm.ui_manager.show_notification(Loc.t("goal_lost") % kalimat, 4.5)

func _dipotong(buah: Fruit) -> void:
	if not buah.masak():
		_atur("matang", Status.GAGAL)

func _dimuat(berat: int) -> void:
	if berat >= Fruit.BERAT_BESAR:
		_atur("tandan_besar", Status.TERCAPAI)
	for t in tujuan:
		if t["nama"] == "muat" and gmm.inventory_system.get_delivered_ripe_kg() >= int(t["nilai"]):
			_atur("muat", Status.TERCAPAI)

func terlihat() -> void:
	_atur("tak_terlihat", Status.GAGAL)

## Tandan masak yang sudah dipotong tetapi masih tergeletak.
func di_tanah() -> int:
	var n := 0
	for b in get_tree().get_nodes_in_group("buah_jatuh"):
		if (b as Fruit).masak() and not b.is_queued_for_deletion():
			n += 1
	return n

## Ronde selesai dengan selamat: putuskan tujuan yang baru bisa dinilai sekarang.
func tutup() -> Array[String]:
	var hasil: Array[String] = []
	for t in tujuan:
		if t["status"] == Status.JALAN:
			var ya := false
			match t["nama"]:
				"bersih":
					ya = di_tanah() == 0
				"sisa_waktu":
					ya = gmm.remaining_time >= float(t["nilai"])
				"tak_terlihat", "matang":
					ya = true
			t["status"] = Status.TERCAPAI if ya else Status.GAGAL
		if t["status"] == Status.TERCAPAI:
			hasil.append(t["nama"])
	return hasil

# ===================== KALIMAT UNTUK LEMBAR TUGAS =====================
static func jam(detik: int) -> String:
	return "%d:%02d" % [detik / 60, detik % 60]

static func teks(nama: String, nilai: int) -> String:
	var s := Loc.t("goal_" + nama)
	if nama == "sisa_waktu":
		return s % jam(nilai)
	return s % nilai if s.contains("%d") else s

func teks_tujuan(t: Dictionary) -> String:
	return teks(t["nama"], t["nilai"])

## Letak atau cara, satu baris kecil di bawah tujuannya. Kosong bila sudah jelas.
func _keterangan(t: Dictionary) -> String:
	if t["status"] != Status.JALAN:
		return ""
	match t["nama"]:
		"bersih":
			var n := di_tanah()
			return Loc.t("goal_bersih_now") % n if n > 0 else ""
		"tandan_besar":
			return Loc.t("goal_tandan_besar_%d" % gmm.level_number)
		"genset", "matang", "tak_terlihat":
			return Loc.t("goal_%s_how" % t["nama"])
	return ""

## [kalimat, keterangan, status] tiap tujuan tambahan.
func daftar() -> Array:
	return tujuan.map(func(t: Dictionary) -> Array: return [teks_tujuan(t), _keterangan(t), t["status"]])

## Langkah yang wajib, dengan bentuk yang sama.
func utama() -> Array:
	var kg := gmm.inventory_system.get_delivered_ripe_kg()
	var hasil := [[Loc.t("main_load") % gmm.quota_kg, Loc.t("main_load_now") % kg if kg > 0 and not gmm.quota_met else "", Status.TERCAPAI if gmm.quota_met else Status.JALAN]]
	if acara == "gerbang" and tahap > 0:
		hasil.append([Loc.t("main_key"), "" if punya_kunci else Loc.t("main_key_how"), Status.TERCAPAI if punya_kunci else Status.JALAN])
	hasil.append([Loc.t("main_leave") % jam(int(gmm.round_duration)), "", Status.JALAN])
	return hasil

## Siapa dan apa yang ada di kebun malam ini, untuk lembar pengarahan.
func penghuni() -> String:
	var c := gmm._cfg
	var bagian: Array[String] = []
	var n: int = (c["penjaga"] as Array).size()
	if n > 0:
		bagian.append(Loc.t("who_guard_%d" % n))
	if bool(c.get("orang_tidur", false)):
		bagian.append(Loc.t("who_sleeper"))
	n = (c["babi"] as Array).size()
	if n > 0:
		bagian.append(Loc.t("who_boar_%d" % n))
	if bool(c.get("harimau", false)):
		bagian.append(Loc.t("who_tiger"))
	if float(c.get("snake_chance", 0.0)) > 0.0:
		bagian.append(Loc.t("who_snake"))
	if bool(c.get("has_river", false)):
		bagian.append(Loc.t("who_river"))
	return " ".join(bagian) if not bagian.is_empty() else Loc.t("who_nobody")

func kabar_acara() -> String:
	return Loc.t("brief_" + acara)

# ===================== KEJADIAN =====================
func _process(delta: float) -> void:
	if gmm == null or not gmm.is_round_active:
		return
	_waktu += delta
	for t in tujuan:
		if t["nama"] == "sisa_waktu" and gmm.remaining_time < float(t["nilai"]):
			_atur("sisa_waktu", Status.GAGAL)
	_cek -= delta
	if _cek > 0.0:
		return
	_cek = 0.25
	var kg := gmm.inventory_system.get_delivered_ripe_kg()
	match acara:
		"ronda":
			if tahap == 0 and (gmm.quota_met or _waktu >= 150.0 or (kg > 0 and _waktu >= 75.0)):
				_ronda_mulai()
		"badai":
			if tahap == 0 and _waktu >= MULAI_BADAI:
				_badai_mulai()
			elif tahap == 1 and _waktu >= _mulai_acara + LAMA_BADAI:
				_badai_reda()
		"truk_pindah":
			if tahap == 0 and kg * 2 >= gmm.quota_kg:
				_truk_pamit()
		"gerbang":
			if tahap == 0 and kg * 2 >= gmm.quota_kg:
				_gerbang_ditutup()
			elif punya_kunci and gerbang.tertutup and gmm.truk.jarak_ke(gmm.player.global_position) < 12.0:
				gerbang.buka()

func _umumkan(nama: String, baik: bool = false) -> void:
	gmm.ui_manager.pengumuman.umumkan(Loc.t("ev_" + nama), Loc.t("ev_%s_text" % nama), baik, 7.0)

## Level 1: penjaga baru keluar setelah pemain mengerti cara memanen.
func _ronda_mulai() -> void:
	for rute: Array in gmm._cfg["penjaga_acara"]:
		var mulai := 0
		var jauh := 0.0
		for i in rute.size():
			var d := Vector2(gmm.player.global_position.x, gmm.player.global_position.z).distance_to(rute[i])
			if d > jauh:
				jauh = d
				mulai = i
		if jauh < JAUH_MUNCUL:
			return
		gmm.npc_manager.munculkan_penjaga(rute, gmm._cfg["mata_penjaga"], mulai)
	tahap = 2
	Bunyi.ui("kentongan", -6.0)
	_umumkan("ronda")

# ----- badai (level 2) -----
func _siapkan_badai() -> void:
	_hujan = get_tree().current_scene.find_child("Rain", true, false) as GPUParticles3D
	if _hujan:
		_hujan.amount_ratio = 0.45

func _badai_mulai() -> void:
	tahap = 1
	_mulai_acara = _waktu
	NoiseManager.redam = REDAM_BADAI
	if _hujan:
		_hujan.amount_ratio = 1.0
		_hujan.speed_scale = 1.35
	_suara_hujan = AudioStreamPlayer.new()
	_suara_hujan.stream = Bunyi.ambil("hujan")
	_suara_hujan.bus = "SFX"
	_suara_hujan.volume_db = -4.0
	add_child(_suara_hujan)
	_suara_hujan.play()
	_kilat()
	for x: Vector2 in [Vector2(-Kebun.BATAS_X, KERING.x), Vector2(KERING.y, Kebun.BATAS_X)]:
		_banjir.append(_buat_banjir(x))
	_umumkan("badai", true)

func _badai_reda() -> void:
	tahap = 2
	NoiseManager.redam = 1.0
	if _hujan:
		_hujan.amount_ratio = 0.45
		_hujan.speed_scale = 1.0
	for b in _banjir:
		(b.get_child(0) as Area3D).monitoring = false
		var tw := b.create_tween()
		tw.tween_property(b, "position:y", b.position.y - 0.12, 5.0)
		tw.tween_callback(b.queue_free)
	_banjir.clear()
	var tw2 := create_tween()
	tw2.tween_property(_suara_hujan, "volume_db", -40.0, 4.0)
	tw2.tween_callback(_suara_hujan.queue_free)
	gmm.ui_manager.show_notification(Loc.t("ev_badai_end"), 5.0)

## Tanah rendah di utara jalan terendam: airnya naik pelan, dan menyeberanginya lambat dan berisik.
func _buat_banjir(x: Vector2) -> Node3D:
	var n := Node3D.new()
	n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	gmm.get_tree().current_scene.add_child(n)
	n.global_position = Vector3((x.x + x.y) * 0.5, gmm.kebun.tanah_y - 0.06, (BANJIR.x + BANJIR.y) * 0.5)
	var ukuran := Vector2(x.y - x.x, BANJIR.y - BANJIR.x)
	var daerah := Genangan.new()
	var cs := CollisionShape3D.new()
	var kotak := BoxShape3D.new()
	kotak.size = Vector3(ukuran.x, 2.0, ukuran.y)
	cs.shape = kotak
	cs.position.y = 1.0
	daerah.add_child(cs)
	n.add_child(daerah)
	var air := MeshInstance3D.new()
	var bidang := PlaneMesh.new()
	bidang.size = ukuran
	air.mesh = bidang
	var bahan := RiverBridge.AIR.duplicate() as ShaderMaterial
	bahan.set_shader_parameter("half_width", ukuran.y * 0.5)
	bahan.set_shader_parameter("bank", 1.2)
	bahan.set_shader_parameter("rain", 1.0)
	air.material_override = bahan
	air.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(air)
	n.create_tween().tween_property(n, "position:y", gmm.kebun.tanah_y + 0.05, 6.0)
	return n

func _kilat() -> void:
	var bulan := gmm._cari_jenis(get_tree().current_scene, "DirectionalLight3D") as DirectionalLight3D
	if bulan == null:
		return
	var biasa := bulan.light_energy
	var tw := create_tween()
	for kuat: float in [7.0, 1.0, 4.5, 1.0]:
		tw.tween_property(bulan, "light_energy", biasa * kuat, 0.05)
		tw.tween_interval(0.07)
	tw.tween_property(bulan, "light_energy", biasa, 0.4)

# ----- truk pindah (level 3) -----
func _truk_pamit() -> void:
	tahap = 1
	gmm.truk.klakson()
	_umumkan("truk")
	await get_tree().create_timer(5.0, false).timeout
	if gmm.has_ended:
		return
	gmm.truk.sudah_pindah.connect(func() -> void:
		tahap = 2
		gmm.truk.klakson()
		gmm.ui_manager.show_notification(Loc.t("ev_truk_there"), 5.0), CONNECT_ONE_SHOT)
	gmm.truk.pindah_ke(TRUK_KEDUA)

# ----- gerbang (level 4) -----
func _pasang_gerbang() -> void:
	gerbang = Gerbang.new()
	get_tree().current_scene.add_child(gerbang)
	gerbang.global_position = Vector3(gmm.truk.global_position.x + 19.0, gmm.kebun.tanah_y, gmm.truk.global_position.z)
	var p := gmm.pondok.global_position
	kunci = KunciGerbang.new()
	get_tree().current_scene.add_child(kunci)
	kunci.global_position = p + Vector3(3.32, 1.62, -1.9)      # dinding kanan, dekat sudut belakang
	kunci.rotation.y = -PI * 0.5
	kunci.diambil.connect(_kunci_diambil)
	gmm.npc_manager.munculkan_orang_tidur(p + Vector3(-1.7, 0.27, -1.4), 0.0, gmm._cfg["mata_penjaga"])

func _gerbang_ditutup() -> void:
	tahap = 1
	if punya_kunci:
		tahap = 2
		gerbang.tutup()
		_umumkan("gerbang_siap", true)
		return
	gerbang.tutup()
	gmm.truk.gerbang_terkunci = true
	gmm.ui_manager.tempat.tunjuk(kunci.global_position, Loc.t("mark_key"))
	Bunyi.ui("kentongan", -8.0)
	_umumkan("gerbang")

func _kunci_diambil() -> void:
	punya_kunci = true
	gmm.truk.gerbang_terkunci = false
	gmm.ui_manager.tempat.hapus()
	if tahap == 1:
		tahap = 2
	_umumkan("kunci", true)

# ===================== BENDA DI KEBUN =====================
func _pasang_genset() -> void:
	genset = Genset.new()
	genset.pondok = gmm.pondok
	get_tree().current_scene.add_child(genset)
	genset.global_position = gmm.pondok.global_position + Vector3(4.6, 0.0, -2.2)
	genset.rotation.y = PI * 0.5
	genset.dimatikan.connect(func() -> void:
		_atur("genset", Status.TERCAPAI)
		_panggil_penjaga(genset.global_position))

## Penjaga yang terdekat datang melihat ada apa.
func _panggil_penjaga(titik: Vector3) -> void:
	var dekat: HarvesterNPC = null
	for g: HarvesterNPC in get_tree().get_nodes_in_group("harvester_npc"):
		if not g.tidur() and (dekat == null or g.global_position.distance_to(titik) < dekat.global_position.distance_to(titik)):
			dekat = g
	if dekat:
		dekat.periksa(titik)

## Pita merah di tengah cincin cat putih pohon yang menggantung tandan besar.
func _pasang_pita() -> void:
	var merah := Color(0.80, 0.14, 0.09)
	Rakit.tabung(pohon_besar, 0.57, 0.19, Vector3(0, 1.40, 0), merah, "cukil_cat")
	for a: float in [0.0, 1.57, 3.14, 4.71]:
		var arah := Vector3(sin(a), 0.0, cos(a))
		Rakit.kotak(pohon_besar, Vector3(0.20, 0.24, 0.05), arah * 0.575 + Vector3(0, 1.40, 0), merah.darkened(0.25), "cukil_cat", Vector3(0, rad_to_deg(a), 0.0))
		for s: float in [-1.0, 1.0]:
			Rakit.kotak(pohon_besar, Vector3(0.09, 0.46, 0.03), arah * 0.575 + arah.cross(Vector3.UP) * 0.09 * s + Vector3(0, 1.12, 0), merah, "cukil_cat", Vector3(0, rad_to_deg(a), 9.0 * s))
