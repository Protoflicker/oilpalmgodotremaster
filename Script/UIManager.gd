extends Control
class_name UIManager
## HUD, peringatan, menu jeda, layar menang, dan layar kalah.
## Gambarnya dibuat oleh komponen di Script/ui/; skrip ini hanya mengantar data ke sana.

@onready var hud: Control = $HUD
@onready var nota: NotaTimbang = $HUD/Nota
@onready var jam: JamRonde = $HUD/Jam
@onready var indera: Indera = $HUD/Indera
@onready var alat: AlatHud = $HUD/Alat
@onready var crosshair: Bidik = $HUD/Crosshair
@onready var ajakan: Ajakan = $HUD/Ajakan
@onready var penanda: PenandaSasaran = $HUD/Penanda
@onready var ancaman: ArahAncaman = $HUD/Ancaman
@onready var penunjuk: PenunjukTruk = $HUD/Penunjuk
@onready var alert_label: LabelPapan = $HUD/AlertLabel
@onready var notification_label: LabelPapan = $HUD/NotificationLabel
@onready var pengumuman: Pengumuman = $HUD/Pengumuman
@onready var petunjuk: KartuPetunjuk = $HUD/Petunjuk
@onready var tempat: PenandaTempat = $HUD/Tempat
@onready var tugas: LembarTugas = $Tugas

@onready var pause_menu: Control = $PauseMenu
@onready var options_panel: Control = $OptionsPanel
@onready var round_end_panel: Control = $RoundEndPanel
@onready var game_over_panel: Control = $GameOverPanel

## Jeda sendiri saat jendela game kehilangan fokus. Dimatikan oleh adegan uji.
static var jeda_otomatis: bool = true

var is_paused: bool = false
var player: Player = null
var _sisa_kabar := 0.0

## Peringatan yang sedang berlaku: kunci di Loc -> sisa detik. Yang paling atas di URUT yang tampil.
const URUT: Array[String] = ["driver_warn", "snake_warn", "tiger_warn", "boar_warn", "alert_seen", "time_warn", "alert_suspicious"]
var _peringatan: Dictionary = {}
var _hitung_sopir := 0
var _tampil := ""

func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("ui_manager")

func _ready() -> void:
	visible = true
	for n: Control in [ajakan, penanda, notification_label, alert_label, pause_menu, options_panel, round_end_panel, game_over_panel]:
		n.visible = false

	(%ResumeButton as Button).pressed.connect(resume_game)
	(%RestartButton as Button).pressed.connect(GameState.restart_level)
	(%OptionsButton as Button).pressed.connect(_on_pause_options_pressed)
	(%LevelsButton as Button).pressed.connect(GameState.go_to_level_list)
	(%QuitButton as Button).pressed.connect(GameState.go_to_menu)
	options_panel.connect("ditutup", _on_options_back)
	(%NextButton as Button).pressed.connect(GameState.go_to_next_level)
	(%ReplayButton as Button).pressed.connect(GameState.restart_level)
	(%EndMenuButton as Button).pressed.connect(GameState.go_to_level_list)
	(%RetryButton as Button).pressed.connect(GameState.restart_level)
	tugas.mulai.connect(_mulai_bermain)
	(%MenuButton as Button).pressed.connect(GameState.go_to_level_list)

	Loc.language_changed.connect(_apply_localization)
	_apply_localization()
	_sambungkan.call_deferred()

func _sambungkan() -> void:
	player = get_tree().get_first_node_in_group("player") as Player
	player.carried_fruits_updated.connect(func(n: int, kg: int) -> void: nota.atur_bawaan(n, kg, player.kapasitas()))
	nota.atur_bawaan(0, 0, player.kapasitas())
	var gmm := get_tree().get_first_node_in_group("game_mode_manager") as GameModeManager
	gmm.game_time_updated.connect(jam.atur)
	gmm.quota_updated.connect(nota.atur_kuota)
	gmm.kuota_tercapai.connect(func() -> void: pengumuman.umumkan(Loc.t("quota_title"), Loc.t("quota_met"), true, 7.0))
	gmm.menang.connect(_on_menang)
	gmm.kalah.connect(_on_kalah)
	gmm.round_started.connect(_cetak_ulang)
	var truk := get_tree().get_first_node_in_group("delivery_zone") as DeliveryZone
	truk.sopir_cemas.connect(_on_sopir_cemas)

## Warna tinta dan kertas mengikuti cetakan level, yang baru dipasang setelah scene siap.
func _cetak_ulang() -> void:
	nota.nomor = GameState.current_level
	for n in find_children("*", "Control", true, false):
		if n is TombolCukil:
			(n as TombolCukil).perbarui()
		elif n is LabelPapan:
			(n as LabelPapan).atur((n as LabelPapan).jenis)
		elif n is Label and not options_panel.is_ancestor_of(n):
			(n as Label).add_theme_color_override("font_color", Cetak.terang())
		(n as Control).queue_redraw()
	_apply_localization()

# ===================== HUD TIAP FRAME =====================
func _process(delta: float) -> void:
	if player == null or not bermain():
		return
	var pc := player.player_controller
	alat.atur(int(pc.current_tool), pc.get_stamina_ratio(), pc.is_stamina_exhausted(), pc.get_battery_ratio(), pc.is_flashlight_on(), pc.batu, pc.kapasitas_batu())
	crosshair.ketapel = pc.is_ketapel_active()
	petunjuk.modulate.a = 0.0 if pengumuman.sedang_tampil() else 1.0     # papannya menutupi kartu itu
	_perbarui_ancaman()
	_perbarui_penunjuk()
	_perbarui_peringatan(delta)
	if _sisa_kabar > 0.0:
		_sisa_kabar -= delta
		notification_label.visible = _sisa_kabar > 0.0

## Permainan sedang berjalan: tidak dijeda dan belum berakhir.
func bermain() -> bool:
	return not (is_paused or (tugas.visible and tugas.pengarahan) or round_end_panel.visible or game_over_panel.visible or player == null or player.tertangkap)

## Sudut ke sebuah titik dilihat dari pemain: 0 lurus ke depan, positif ke kanan.
func _sudut_ke(titik: Vector3) -> float:
	var ke := titik - player.global_position
	var depan := Vector3.FORWARD.rotated(Vector3.UP, player.player_controller.yaw)
	return Vector2(depan.x, depan.z).angle_to(Vector2(ke.x, ke.z))

func _perbarui_ancaman() -> void:
	var terbesar := 0.0
	var keadaan := "calm"
	var daftar := []
	var penjaga := get_tree().get_nodes_in_group("harvester_npc")
	for grup: Array in [penjaga, get_tree().get_nodes_in_group("wild_boar")]:
		for e: Node3D in grup:
			var tingkat: float = e.call("get_detection_level")
			var k: String = e.call("get_alert_state")
			if tingkat > 0.08 or k == "alerted":
				daftar.append([_sudut_ke(e.global_position), tingkat, k == "alerted"])
			if e is HarvesterNPC:
				terbesar = maxf(terbesar, tingkat)
				if k == "alerted" or (k == "suspicious" and keadaan == "calm"):
					keadaan = k
	ancaman.atur(daftar)
	indera.atur(terbesar, keadaan, not penjaga.is_empty())
	if keadaan == "alerted":
		peringatkan("alert_seen", 0.3)
	elif keadaan == "suspicious":
		peringatkan("alert_suspicious", 0.3)

func _perbarui_penunjuk() -> void:
	var truk := get_tree().get_first_node_in_group("delivery_zone") as DeliveryZone
	penunjuk.atur(int(truk.jarak_ke(player.global_position)), _sudut_ke(truk.global_position), truk.boleh_naik())

# ===================== PERINGATAN =====================
## Papan merah atau kuning di bawah jam selama `lama` detik. kunci: salah satu di URUT.
func peringatkan(kunci: String, lama: float) -> void:
	_peringatan[kunci] = lama

func peringatan_selesai(kunci: String) -> void:
	_peringatan.erase(kunci)

func _on_sopir_cemas(sisa: float) -> void:
	if sisa < 0.0:
		peringatan_selesai("driver_warn")
		return
	_hitung_sopir = int(sisa)
	_peringatan["driver_warn"] = 1.3
	Bunyi.ui("detak", -4.0, 0.8)

func _perbarui_peringatan(delta: float) -> void:
	for k: String in _peringatan.keys():
		_peringatan[k] -= delta
		if _peringatan[k] <= 0.0:
			_peringatan.erase(k)
	var kunci := ""
	for k in URUT:
		if _peringatan.has(k):
			kunci = k
			break
	alert_label.visible = kunci != ""
	if kunci == "":
		_tampil = ""
		return
	alert_label.text = Loc.t(kunci) % _hitung_sopir if kunci == "driver_warn" else Loc.t(kunci)
	if kunci != _tampil:
		_tampil = kunci
		alert_label.atur(Papan.Jenis.KUNING if kunci == "alert_suspicious" else Papan.Jenis.MERAH)

# ===================== AJAKAN DAN KABAR =====================
## Baris di bawah bidikan. tombol: nama tombolnya, kosong bila kalimatnya hanya keterangan.
func ajak(teks: String, tombol: String, tahan: bool = false, peringatan: bool = false) -> void:
	ajakan.atur(teks, tombol, tahan, peringatan)
	ajakan.visible = true
	crosshair.sasaran = tombol != ""

func hapus_ajakan() -> void:
	ajakan.visible = false
	crosshair.sasaran = false
	penanda.hapus()

func tolak_ajakan() -> void:
	ajakan.tolak()

func tandai(titik: Vector3, jari: float, maju: float, masak: bool) -> void:
	penanda.tandai(titik, jari, maju, masak)

func hapus_tanda() -> void:
	penanda.hapus()

func show_notification(text: String, lama: float = 3.5) -> void:
	notification_label.text = text
	notification_label.visible = true
	_sisa_kabar = lama

# ===================== JEDA =====================
func _notification(apa: int) -> void:
	if apa == NOTIFICATION_APPLICATION_FOCUS_OUT and jeda_otomatis and is_node_ready() and bermain() and not get_tree().paused:
		pause_game()

func _unhandled_input(event: InputEvent) -> void:
	if tugas.visible and tugas.pengarahan:
		if event.is_action_pressed("harvest") or event.is_action_pressed("shoot") or event.is_action_pressed("ui_accept"):
			get_viewport().set_input_as_handled()
			_mulai_bermain()
		elif event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
			get_viewport().set_input_as_handled()
			GameState.go_to_level_list()
		return
	if event.is_action_pressed("task_list") and bermain():
		get_viewport().set_input_as_handled()
		if tugas.visible:
			tugas.tutup()
		else:
			pengumuman.visible = false
			tugas.buka(_misi(), false)
	elif Settings.minta_jeda(event):
		get_viewport().set_input_as_handled()
		if tugas.visible and not is_paused:
			tugas.tutup()
		elif is_paused or bermain():
			toggle_pause()
	elif event.is_action_pressed("ui_cancel") and is_paused:
		get_viewport().set_input_as_handled()
		toggle_pause()
	if event.is_action_pressed("ui_cancel") and (game_over_panel.visible or round_end_panel.visible):
		get_viewport().set_input_as_handled()
		GameState.go_to_level_list()

# ===================== LEMBAR TUGAS =====================
func _misi() -> Misi:
	return (get_tree().get_first_node_in_group("game_mode_manager") as GameModeManager).misi

## Sebelum mulai: apa yang harus dikerjakan dan siapa yang ada di kebun. Permainan menunggu.
func tampilkan_pengarahan() -> void:
	get_tree().paused = true
	hud.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	tugas.buka(_misi(), true)

func _mulai_bermain() -> void:
	if not tugas.pengarahan or not tugas.visible:
		return
	tugas.tutup()
	hud.visible = true
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	Bunyi.ui("stempel", -4.0, 1.1)

func toggle_pause() -> void:
	if options_panel.visible:
		_on_options_back()         # Esc di Pengaturan kembali ke menu jeda dulu
	elif is_paused:
		resume_game()
	else:
		pause_game()

func pause_game() -> void:
	if is_paused:
		return
	is_paused = true
	tugas.tutup()
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	hud.visible = false
	pause_menu.visible = true
	(%ResumeButton as Button).grab_focus()

func resume_game() -> void:
	if not is_paused:
		return
	is_paused = false
	pause_menu.visible = false
	options_panel.visible = false
	hud.visible = true
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func is_game_paused() -> bool:
	return is_paused

func _on_pause_options_pressed() -> void:
	pause_menu.visible = false
	options_panel.visible = true
	options_panel.call("buka")

func _on_options_back() -> void:
	options_panel.visible = false
	pause_menu.visible = true
	(%OptionsButton as Button).grab_focus()

# ===================== LAYAR AKHIR =====================
func _on_menang(hasil: Dictionary) -> void:
	tugas.tutup()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	hud.visible = false
	round_end_panel.visible = true
	get_tree().call_group("horror_overlay", "redupkan", 0.55)
	var baris := [
		[Loc.t("row_fruit"), Loc.t("row_fruit_sum") % [hasil["kg"], Cetak.ribuan(GameState.HARGA_KG)], Cetak.ribuan(hasil["uang_buah"])],
		[Loc.t("row_time"), Loc.t("row_time_sum") % [hasil["detik"], Cetak.ribuan(GameState.HARGA_DETIK)], Cetak.ribuan(hasil["uang_waktu"])],
	]
	var daftar: Array = hasil["daftar_tujuan"]
	if not daftar.is_empty():
		baris.append([Loc.t("row_goals"), Loc.t("row_goals_sum") % [hasil["tujuan"].size(), Cetak.ribuan(GameState.HARGA_TUJUAN)], Cetak.ribuan(hasil["uang_tujuan"])])
	(%NotaAkhir as NotaAkhir).isi(GameState.current_level, baris, Cetak.ribuan(hasil["total"]), "Rp" + Cetak.ribuan(GameState.total_money),
		"Rp" + Cetak.ribuan(int(GameState.get_hasil(GameState.current_level)["uang"])), hasil["rekor"])
	var baru := int(hasil["terbuka"])
	(%HasilAkhir as HasilAkhir).isi(hasil["nilai"], daftar, Loc.t("lv_%d" % baru) if baru > 0 else "", hasil["rekor"])
	Bunyi.ui("lolos", -1.0)
	var lanjut := %NextButton as Button
	lanjut.visible = GameState.has_next_level()
	if lanjut.visible:
		lanjut.text = Loc.t("next_level") % Loc.t("lv_%d" % (GameState.current_level + 1)).to_lower()
		lanjut.grab_focus()
	else:
		(%EndMenuButton as Button).grab_focus()
	(%SelesaiSemua as Label).visible = not lanjut.visible

func _on_kalah(sebab: String, data: Dictionary) -> void:
	tugas.tutup()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	hud.visible = false
	(%OverTitle as Label).text = Loc.t("lose_" + sebab)
	(%Catatan as CatatanKalah).isi(sebab, data)
	game_over_panel.visible = true
	Bunyi.ui("gong", -1.0)
	(%RetryButton as Button).grab_focus()

# ===================== BAHASA =====================
func _apply_localization(_lang: String = "") -> void:
	for pasangan in [["PauseTitle", "pause_title"], ["ResumeButton", "resume"], ["RestartButton", "restart"], ["OptionsButton", "settings"],
			["LevelsButton", "level_list"], ["QuitButton", "menu_main"], ["EndTitle", "win_title"], ["ReplayButton", "replay"], ["EndMenuButton", "level_list"],
			["SelesaiSemua", "all_done"], ["RetryButton", "retry"], ["MenuButton", "level_list"]]:
		get_node("%" + pasangan[0]).set("text", Loc.t(pasangan[1]))
	(%PauseLevel as Label).text = "%s. %s." % [Loc.t("lv_%d" % GameState.current_level), Loc.t("lv_quota") % GameState.get_quota()]
	_tampil = ""
	nota.queue_redraw()
	indera.queue_redraw()
