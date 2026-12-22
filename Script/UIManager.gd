extends Control
class_name UIManager
## HUD, menu jeda, nota pembayaran (menang), dan layar waktu habis (kalah).
## Gambarnya dibuat oleh komponen di Script/ui/; skrip ini hanya mengantar data ke sana.

@onready var hud: Control = $HUD
@onready var nota: NotaTimbang = $HUD/Nota
@onready var jam: JamRonde = $HUD/Jam
@onready var indera: Indera = $HUD/Indera
@onready var alat: AlatHud = $HUD/Alat
@onready var crosshair: Bidik = $HUD/Crosshair
@onready var ajakan: Ajakan = $HUD/Ajakan
@onready var penunjuk: PenunjukTruk = $HUD/Penunjuk
@onready var alert_label: LabelPapan = $HUD/AlertLabel
@onready var notification_label: LabelPapan = $HUD/NotificationLabel

@onready var pause_menu: Control = $PauseMenu
@onready var options_panel: Control = $OptionsPanel
@onready var round_end_panel: Control = $RoundEndPanel
@onready var game_over_panel: Control = $GameOverPanel

const LAMA_TERTANGKAP := 1.5       # sama dengan HorrorOverlay.TERTUTUP: HUD kembali saat tinta membuka

var notification_timer: Timer
var is_paused: bool = false
var capture_count_ui: int = 0
var quota_met_ui: bool = false
var _keadaan: String = ""

func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("ui_manager")         # DeliveryZone dan HidingBush mencari UI lewat grup ini

func _ready() -> void:
	visible = true
	notification_timer = Timer.new()
	notification_timer.one_shot = true
	notification_timer.timeout.connect(func() -> void: notification_label.visible = false)
	add_child(notification_timer)

	for n in [ajakan, notification_label, alert_label, penunjuk, pause_menu, options_panel, round_end_panel, game_over_panel]:
		n.visible = false

	(%ResumeButton as Button).pressed.connect(resume_game)
	(%RestartButton as Button).pressed.connect(GameState.restart_level)
	(%OptionsButton as Button).pressed.connect(_on_pause_options_pressed)
	(%QuitButton as Button).pressed.connect(GameState.go_to_menu)
	options_panel.connect("ditutup", _on_options_back)
	(%NextButton as Button).pressed.connect(_on_next_level_pressed)
	(%ReplayButton as Button).pressed.connect(GameState.restart_level)
	(%EndMenuButton as Button).pressed.connect(GameState.go_to_menu)
	(%RetryButton as Button).pressed.connect(GameState.restart_level)
	(%MenuButton as Button).pressed.connect(GameState.go_to_menu)

	Loc.language_changed.connect(_apply_localization)
	_apply_localization()
	connect_to_game_systems.call_deferred()

func connect_to_game_systems() -> void:
	await get_tree().process_frame
	var inventory_system := _get_inventory()
	if inventory_system:
		inventory_system.permanent_inventory_updated.connect(update_permanent_display)

	var player := _get_player()
	if player:
		player.carried_fruits_updated.connect(update_carried_fruits)
		player.player_fully_ready.connect(update_ui_from_player)
		player.player_caught.connect(_on_caught_respawn)

	var gmm := get_tree().get_first_node_in_group("game_mode_manager")
	if gmm:
		gmm.game_time_updated.connect(update_timer_display)
		gmm.round_ended_with_score.connect(show_round_end_notification)
		gmm.game_over_triggered.connect(show_game_over)
		gmm.quota_updated.connect(update_quota_display)
		gmm.round_started.connect(_cetak_ulang)
	_cetak_ulang()

## Warna tinta dan kertas mengikuti cetakan level, yang baru dipasang setelah scene siap.
func _cetak_ulang() -> void:
	nota.nomor = GameState.current_level
	update_ui_from_player()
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
func _process(_delta: float) -> void:
	var player := _get_player() as Node3D
	if player == null or not should_show_ui_labels():
		return
	var pc := player.get_node_or_null("PlayerController")
	if pc:
		alat.atur(int(pc.current_tool), pc.get_stamina_ratio(), pc.is_stamina_exhausted(), pc.get_battery_ratio(), pc.is_flashlight_on())
		crosshair.ketapel = pc.is_ketapel_active()
	_update_indera()
	_update_penunjuk(player)

func _update_indera() -> void:
	var terbesar := 0.0
	var keadaan := "calm"
	var musuh := get_tree().get_nodes_in_group("harvester_npc")
	for e in musuh:
		if not is_instance_valid(e) or not e.has_method("get_detection_level"):
			continue
		terbesar = maxf(terbesar, e.get_detection_level())
		match e.get_alert_state():
			"alerted":
				keadaan = "alerted"
			"suspicious":
				if keadaan != "alerted":
					keadaan = "suspicious"
	indera.atur(terbesar, keadaan, not musuh.is_empty())
	if keadaan == _keadaan:
		return
	_keadaan = keadaan
	alert_label.visible = keadaan != "calm"
	if keadaan == "alerted":
		alert_label.text = Loc.t("alert_seen")
		alert_label.atur(Papan.Jenis.MERAH)
	elif keadaan == "suspicious":
		alert_label.text = Loc.t("alert_suspicious")
		alert_label.atur(Papan.Jenis.KUNING)

func _update_penunjuk(player: Node3D) -> void:
	var truk := get_tree().get_first_node_in_group("delivery_zone") as Node3D
	var kamera := player.get_node_or_null("PlayerController/Camera3D") as Camera3D
	penunjuk.visible = quota_met_ui and GameState.get_quota() > 0 and truk != null and kamera != null
	if not penunjuk.visible:
		return
	var ke := truk.global_position - player.global_position
	var depan := -kamera.global_basis.z
	penunjuk.atur(int(ke.length()), Vector2(depan.x, depan.z).angle_to(Vector2(ke.x, ke.z)))

# ===================== DATA PANEN =====================
func update_timer_display(remaining_time: float) -> void:
	jam.atur(remaining_time)

func update_quota_display(current_kg: int, target_kg: int) -> void:
	quota_met_ui = target_kg <= 0 or current_kg >= target_kg
	nota.atur_kuota(current_kg, target_kg)

func update_permanent_display(delivered_ripe_kg: int, collected_unripe_kg: int) -> void:
	nota.atur_kuota(delivered_ripe_kg, GameState.get_quota())
	nota.atur_mentah(collected_unripe_kg)

func update_carried_fruits(carried_ripe: int, carried_kg: int) -> void:
	nota.atur_bawaan(carried_ripe, carried_kg)

func update_ui_from_player() -> void:
	var inventory_system := _get_inventory()
	if inventory_system:
		update_permanent_display(inventory_system.get_delivered_ripe_kg(), inventory_system.get_collected_unripe_kg())
	var player := _get_player()
	if player and player.has_method("get_carried_ripe_kg"):
		update_carried_fruits(player.get_carried_ripe_fruits(), player.get_carried_ripe_kg())

# ===================== AJAKAN DAN KABAR =====================
## tombol: nama tombol yang harus ditekan, kosong bila kalimatnya hanya keterangan.
func show_interaction_label(text: String, tombol: String = "") -> void:
	if not should_show_ui_labels():
		ajakan.visible = false
		return
	ajakan.atur(text, tombol)
	ajakan.visible = true
	crosshair.sasaran = tombol != ""

func hide_interaction_label() -> void:
	ajakan.visible = false
	crosshair.sasaran = false

func clear_target() -> void:
	hide_interaction_label()

func show_delivery_notification(total_kg: int) -> void:
	show_notification(Loc.t("delivered") % total_kg)

## Kabar umum (dipakai GameModeManager, DeliveryZone, HidingBush).
func show_notification(text: String) -> void:
	if not should_show_ui_labels():
		return
	notification_label.text = text
	notification_label.visible = true
	notification_timer.start(3.5)

func should_show_ui_labels() -> bool:
	return not (is_paused or round_end_panel.visible or game_over_panel.visible)

# ===================== TERTANGKAP (respawn, bukan game over) =====================
## HUD menyingkir selama gambar penangkapnya memenuhi layar, lalu kembali dengan satu cap baru.
func _on_caught_respawn(reason: String) -> void:
	capture_count_ui += 1
	get_tree().call_group("horror_overlay", "tangkap")
	hud.visible = false
	await get_tree().create_timer(LAMA_TERTANGKAP, false).timeout
	if not is_inside_tree():
		return
	hud.visible = should_show_ui_labels()
	nota.atur_tangkap(capture_count_ui)
	show_notification(reason)

# ===================== JEDA =====================
func _unhandled_input(event: InputEvent) -> void:
	if not (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		return
	get_viewport().set_input_as_handled()
	if not round_end_panel.visible and not game_over_panel.visible:
		toggle_pause()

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
func show_round_end_notification(final_score: int, score_details: Dictionary) -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	hud.visible = false
	round_end_panel.visible = true
	get_tree().call_group("horror_overlay", "redupkan", 0.55)
	var harga := int(score_details.get("ripe_fruit_price", 2000))
	var kg := int(score_details.get("delivered_ripe_kg", 0))
	var detik := int(score_details.get("remaining_time", 0))
	var bonus := int(score_details.get("time_bonus", 0))
	var per_detik := bonus / detik if detik > 0 else 50
	var baris := [
		[Loc.t("row_fruit"), Loc.t("row_fruit_sum") % [kg, Cetak.ribuan(harga)], Cetak.ribuan(int(score_details.get("ripe_income", 0)))],
		[Loc.t("row_time"), Loc.t("row_time_sum") % [detik, Cetak.ribuan(per_detik)], Cetak.ribuan(bonus)],
	]
	(%NotaAkhir as NotaAkhir).isi(GameState.current_level, baris, Cetak.ribuan(final_score), "Rp" + Cetak.ribuan(GameState.total_money))
	var lanjut := %NextButton as Button
	lanjut.visible = GameState.has_next_level()
	if lanjut.visible:
		lanjut.text = Loc.t("next_level") % Loc.t("lv_%d" % (GameState.current_level + 1)).to_lower()
		lanjut.grab_focus()
	else:
		(%EndMenuButton as Button).grab_focus()
	(%SelesaiSemua as Label).visible = not lanjut.visible

func _on_next_level_pressed() -> void:
	if GameState.has_next_level():
		GameState.go_to_next_level()
	else:
		GameState.go_to_menu()

func show_game_over(reason: String) -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	hud.visible = false
	(%ReasonLabel as Label).text = reason
	game_over_panel.visible = true
	get_tree().call_group("delivery_zone", "pergi")
	(%RetryButton as Button).grab_focus()

# ===================== BAHASA =====================
func _apply_localization(_lang: String = "") -> void:
	for pasangan in [["PauseTitle", "pause_title"], ["ResumeButton", "resume"], ["RestartButton", "restart"], ["OptionsButton", "settings"],
			["QuitButton", "menu_main"], ["EndTitle", "win_title"], ["ReplayButton", "replay"], ["EndMenuButton", "menu_main"],
			["SelesaiSemua", "all_done"], ["OverTitle", "over_title"], ["RetryButton", "retry"], ["MenuButton", "menu_main"]]:
		get_node("%" + pasangan[0]).set("text", Loc.t(pasangan[1]))
	var kuota := GameState.get_quota()
	(%PauseLevel as Label).text = "%s. %s." % [Loc.t("lv_%d" % GameState.current_level), Loc.t("lv_quota") % kuota if kuota > 0 else Loc.t("lv_free")]
	_keadaan = ""
	nota.queue_redraw()
	indera.queue_redraw()

# ===================== PENCARI NODE =====================
func _get_player() -> Node:
	return get_tree().get_first_node_in_group("player")

func _get_inventory() -> Node:
	return get_tree().get_first_node_in_group("inventory_system")
