extends Control
## Pilih level: empat cetakan tergantung di satu tali. Panah kiri dan kanan menggesernya.
## Uang dari level yang selesai dibelanjakan di toko alat (lihat ui/TokoAlat.gd).
## Level yang belum terbuka masih berupa balok kayu (lihat LembarCetakan.gd).
## Layar ini menggantikan MenuLevel1 sampai MenuLevel4 yang dulu terpisah.

const JARAK := 1180.0

@onready var dinding: DindingBengkel = $Dinding
@onready var wadah: Control = $Wadah
@onready var tombol_masuk: TombolCukil = %EnterButton
@onready var catatan: Label = %Catatan

var pilih: int = 1
var toko: TokoAlat
var _letak: float = 1.0
var _laju: float = 0.0
var _lembar: Array[LembarCetakan] = []

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().paused = false
	pilih = clampi(GameState.unlocked_level, 1, GameState.TOTAL_LEVELS)
	_letak = pilih
	for n in range(1, GameState.TOTAL_LEVELS + 1):
		var l := LembarCetakan.new()
		l.siapkan(n)
		l.gui_input.connect(_klik_lembar.bind(n))
		wadah.add_child(l)
		_lembar.append(l)
	tombol_masuk.pressed.connect(_on_enter_pressed)
	(%PrevButton as Button).pressed.connect(_geser.bind(-1))
	(%NextButton as Button).pressed.connect(_geser.bind(1))
	(%BackButton as Button).pressed.connect(_on_backmenu_pressed)
	toko = TokoAlat.new()
	add_child(toko)
	(%ShopButton as Button).pressed.connect(toko.buka)
	toko.ditutup.connect(func() -> void:
		_perbarui()
		(%ShopButton as Button).grab_focus())
	_perbarui()
	tombol_masuk.grab_focus()

func _process(delta: float) -> void:
	var lama := _letak
	_letak = lerpf(_letak, float(pilih), 1.0 - exp(-delta * 9.0))
	if absf(_letak - pilih) < 0.0005:
		_letak = pilih
	_laju = lerpf(_laju, (_letak - lama) / maxf(delta, 0.001), 1.0 - exp(-delta * 6.0))
	dinding.geser = _letak
	var waktu := Time.get_ticks_msec() * 0.001
	for i in _lembar.size():
		var l := _lembar[i]
		var d := i + 1 - _letak
		l.position = Vector2(size.x * 0.5 + d * JARAK - LembarCetakan.UKURAN.x * 0.5, 158.0 - 14.0 * minf(absf(d), 1.0))
		l.rotation = _laju * 0.020 + sin(waktu * 0.9 + i * 1.7) * 0.0035
		l.visible = absf(d) < 1.6
		var redup := clampf(1.0 - absf(d) * 0.62, 0.38, 1.0)
		l.modulate = Color(redup, redup, redup)

## Kiri dan kanan selalu menggeser cetakan. Ditangkap di sini, sebelum tombol yang sedang
## terpilih sempat memakainya untuk memindahkan fokus.
func _input(event: InputEvent) -> void:
	if toko.visible:
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			toko.tutup()
		return
	if event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
		_geser(-1)
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right"):
		_geser(1)
	elif event.is_action_pressed("ui_cancel"):
		_on_backmenu_pressed()
	else:
		return
	get_viewport().set_input_as_handled()

func _klik_lembar(event: InputEvent, n: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if n == pilih:
			_on_enter_pressed()
		else:
			_geser(n - pilih)

func _geser(arah: int) -> void:
	var baru := clampi(pilih + arah, 1, GameState.TOTAL_LEVELS)
	if baru != pilih:
		pilih = baru
		_perbarui()

## Warna tombol, dinding, dan catatan mengikuti tinta level yang dipilih.
func _perbarui() -> void:
	Cukil.aktif = Cukil.untuk_level(pilih)
	var terbuka := GameState.is_unlocked(pilih)
	tombol_masuk.disabled = not terbuka
	tombol_masuk.text = Loc.t("enter") if terbuka else Loc.t("locked")
	catatan.text = Loc.t("lv_%d_note" % pilih) if terbuka else Loc.t("locked_hint") % Loc.t("lv_%d" % (pilih - 1))
	catatan.add_theme_color_override("font_color", Cetak.terang())
	(%BackButton as Button).text = Loc.t("back")
	(%ShopButton as Button).text = Loc.t("shop_open")
	(%Uang as Label).text = "Rp" + Cetak.ribuan(GameState.total_money)
	(%Uang as Label).add_theme_color_override("font_color", Cetak.terang())
	(%PrevButton as Button).disabled = pilih == 1
	(%NextButton as Button).disabled = pilih == GameState.TOTAL_LEVELS
	for t in [tombol_masuk, %BackButton, %ShopButton, %PrevButton, %NextButton]:
		(t as Button).queue_redraw()
		if t is TombolCukil:
			(t as TombolCukil).perbarui()
	dinding.queue_redraw()
	$Alas.queue_redraw()

func _on_enter_pressed() -> void:
	if GameState.is_unlocked(pilih):
		GameState.mulai_level(pilih)

func _on_backmenu_pressed() -> void:
	GameState.go_to_menu()
