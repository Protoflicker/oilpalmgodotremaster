class_name HudJelajah
extends CanvasLayer
## Semua yang digambar di atas permainan rumah mandor: bidikan dan ajakan, arah mandor, kabar pendek,
## ucapannya, kertas yang dibaca, tas, kartu malam, jeda, dan saat tertangkap.

const LEBAR_AJAKAN := 800.0
const DENGAR := 34.0                   # ucapan mandor terbaca sejauh ini

static var jeda_otomatis := true       # jendela ditinggalkan: permainan berhenti sendiri

var _akar: Control
var _main: Control
var _bidik: Bidik
var _ajakan: Ajakan
var _ajakan2: Ajakan
var _penanda: PenandaSasaran
var _ancaman: ArahAncaman
var _indera: Indera
var _alat: AlatJelajah
var _celah: Celah
var _kabar: LabelPapan
var _ucapan: LabelPapan
var _hint: Ajakan
var _lembar: LembarBaca
var _buku: BukuJelajah
var _jeda: Control
var _opsi: Control
var _tombol: Dictionary = {}           # nama -> TombolCukil di menu jeda
var _kartu: ColorRect
var _kartu_judul: Label
var _kartu_isi: Label

var _sisa_kabar := 0.0
var _sisa_ucapan := 0.0
var _antre_kabar: Array = []
var _kembali_ke_buku := false
var _dijeda := false
var _kartu_naik := false
var _tertangkap := false
var _antre_petunjuk: Array = []        # [kunci, aksi yang tombolnya disebut]
var _petunjuk_kini := ""
var _petunjuk_aksi: Array = []
var _sisa_petunjuk := 0.0
var _waktu_cek := 0.0
var _awal := Vector3.ZERO
var _mode_tikus := Input.MOUSE_MODE_CAPTURED


func _init() -> void:
	layer = 1
	process_mode = Node.PROCESS_MODE_ALWAYS


func _enter_tree() -> void:
	add_to_group("hud")


func _ready() -> void:
	_akar = Control.new()
	_akar.theme = load("res://Art/tema.tres")
	_akar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_akar.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_akar)
	_main = Control.new()
	_main.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_main.set_anchors_preset(Control.PRESET_FULL_RECT)
	_akar.add_child(_main)

	_celah = Celah.new()
	_taruh(_celah, _main, Control.PRESET_FULL_RECT)
	_penanda = PenandaSasaran.new()
	_taruh(_penanda, _main, Control.PRESET_FULL_RECT)
	_bidik = Bidik.new()
	_taruh(_bidik, _main, Control.PRESET_CENTER, Rect2(-60, -60, 120, 120))
	_ancaman = ArahAncaman.new()
	_taruh(_ancaman, _main, Control.PRESET_CENTER, Rect2(-260, -260, 520, 520))
	_indera = Indera.new()
	_taruh(_indera, _main, Control.PRESET_TOP_RIGHT, Rect2(-428, 38, 384, 130))
	_ajakan = Ajakan.new()
	_taruh(_ajakan, _main, Control.PRESET_CENTER, Rect2(-400, 150, 800, 66))
	_ajakan2 = Ajakan.new()
	_taruh(_ajakan2, _main, Control.PRESET_CENTER, Rect2(-400, 216, 800, 66))
	_alat = AlatJelajah.new()
	_taruh(_alat, _main, Control.PRESET_BOTTOM_LEFT, Rect2(48, -238, 460, 190))
	_hint = Ajakan.new()
	_taruh(_hint, _main, Control.PRESET_CENTER_BOTTOM, Rect2(-520, -118, 1040, 66))
	_kabar = _label(Papan.Jenis.TINTA, 30, Control.PRESET_TOP_LEFT, Rect2(70, 58, 0, 0))
	_ucapan = _label(Papan.Jenis.KERTAS, 34, Control.PRESET_CENTER_BOTTOM, Rect2(0, -226, 0, 0))
	for n: Control in [_ajakan, _ajakan2, _hint, _kabar, _ucapan]:
		n.visible = false

	_lembar = LembarBaca.new()
	_taruh(_lembar, _akar, Control.PRESET_FULL_RECT)
	_lembar.ditutup.connect(_lembar_ditutup)
	_buku = BukuJelajah.new()
	_taruh(_buku, _akar, Control.PRESET_FULL_RECT)
	_akar.move_child(_lembar, -1)
	_buku.ditutup.connect(func() -> void: _lanjutkan())
	_buku.minta_baca.connect(func(isi: String) -> void:
		_kembali_ke_buku = true
		_lembar.buka(LembarBaca.Gaya.KERTAS, Cerita.t("j_" + isi), Cerita.isi(isi)))
	_buku.minta_milik.connect(func(isi: String) -> void:
		_kembali_ke_buku = true
		_lembar.buka(LembarBaca.Gaya.BARANG, Cerita.t("n_" + isi), Cerita.isi("m_" + isi), Cerita.t("b_" + isi)))
	_buat_kartu()
	_buat_jeda()
	Loc.language_changed.connect(func(_l: String) -> void: _tulis_jeda())


static func _taruh(n: Control, induk: Control, jangkar: Control.LayoutPreset, r: Rect2 = Rect2()) -> void:
	induk.add_child(n)
	n.set_anchors_and_offsets_preset(jangkar)
	if jangkar != Control.PRESET_FULL_RECT:
		n.offset_left = r.position.x
		n.offset_top = r.position.y
		n.offset_right = r.end.x
		n.offset_bottom = r.end.y


func _label(jenis: Papan.Jenis, ukuran: int, jangkar: Control.LayoutPreset, r: Rect2) -> LabelPapan:
	var l := LabelPapan.new()
	l.jenis = jenis
	l.add_theme_font_override("font", Cetak.TEKS)
	l.add_theme_font_size_override("font_size", ukuran)
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH if jangkar == Control.PRESET_CENTER_BOTTOM else Control.GROW_DIRECTION_END
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_taruh(l, _main, jangkar, r)
	return l


# ===================== TIAP FRAME =====================
func _process(delta: float) -> void:
	var j := Jelajah.ini
	if j == null or j.pemain == null or _dijeda or _tertangkap:
		return
	if get_tree().paused:
		return
	var p := j.pemain
	_alat.atur(p, delta)
	_bidik.ketapel = p.is_ketapel_active()
	_bidik.visible = p.semak == null or p.semak is HidingBush
	_celah.atur((p.semak as Sembunyi) if p.semak is Sembunyi and p.bersembunyi() else null)
	_perbarui_ancaman(j, p)
	if _sisa_kabar > 0.0:
		_sisa_kabar -= delta
		if _sisa_kabar <= 0.0:
			_kabar.visible = false
			if not _antre_kabar.is_empty():
				var k: Array = _antre_kabar.pop_front()
				kabar(k[0], k[1])
	if _sisa_ucapan > 0.0:
		_sisa_ucapan -= delta
		_ucapan.visible = _sisa_ucapan > 0.0
	_atur_petunjuk(delta)


func _sudut_ke(titik: Vector3) -> float:
	var ke := titik - Jelajah.ini.badan.global_position
	var depan := Vector3.FORWARD.rotated(Vector3.UP, Jelajah.ini.pemain.yaw)
	return Vector2(depan.x, depan.z).angle_to(Vector2(ke.x, ke.z))


func _perbarui_ancaman(j: Jelajah, _p: PemainJelajah) -> void:
	var m := j.mandor
	var tingkat := m.get_detection_level()
	var keadaan := m.get_alert_state()
	_indera.atur(tingkat, keadaan, true)
	if tingkat > 0.06 or keadaan != "calm":
		_ancaman.atur([[_sudut_ke(m.global_position), maxf(tingkat, 0.35 if keadaan == "suspicious" else 0.0), keadaan == "alerted"]])
	else:
		_ancaman.atur([])


# ===================== AJAKAN =====================
func ajak(teks: String, tombol: String, tahan: bool = false, peringatan: bool = false) -> void:
	_ajakan.atur(teks, tombol if not peringatan else "", tahan, peringatan)
	_ajakan.visible = true
	_ajakan2.visible = false
	_bidik.sasaran = not peringatan


func ajak_kedua(teks: String, tombol: String) -> void:
	_ajakan2.atur(teks, tombol)
	_ajakan2.visible = true


func hapus_ajakan() -> void:
	_ajakan.visible = false
	_ajakan2.visible = false
	_bidik.sasaran = false


func tolak_ajakan() -> void:
	_ajakan.tolak()


func tandai(titik: Vector3, jari: float, maju: float, bisa: bool) -> void:
	_penanda.tandai(titik, jari, maju, bisa)


func hapus_tanda() -> void:
	_penanda.hapus()


# ===================== KABAR DAN UCAPAN =====================
## Kalimat pendek di kiri atas. Yang datang bersamaan mengantre.
func kabar(teks: String, lama: float = 3.0) -> void:
	if _sisa_kabar > 0.6 and _kabar.text != teks:
		_antre_kabar.append([teks, lama])
		_sisa_kabar = minf(_sisa_kabar, 1.1)
		return
	_kabar.text = teks
	_kabar.reset_size()
	_kabar.visible = true
	_sisa_kabar = lama


## Yang dikatakan mandor, kalau cukup dekat untuk didengar.
func ucapan(teks: String, dari: Vector3) -> void:
	if Jelajah.ini.badan.global_position.distance_to(dari) > DENGAR:
		return
	_ucapan.text = "\u201c%s\u201d" % teks
	_ucapan.reset_size()
	_ucapan.visible = true
	_sisa_ucapan = 1.5 + teks.length() * 0.05


# dipanggil skrip lama lewat grup "ui_manager"
func show_notification(teks: String, lama: float = 3.0) -> void:
	kabar(teks, lama)


func peringatkan(_kunci: String, _lama: float) -> void:
	pass


func peringatan_selesai(_kunci: String) -> void:
	pass


# ===================== PETUNJUK SEKALI SEUMUR SIMPANAN =====================
func _beri_petunjuk(kunci: String, aksi: Array) -> void:
	var sudah: Dictionary = Jelajah.ini.data["petunjuk"]
	if sudah.has(kunci):
		return
	sudah[kunci] = true
	_antre_petunjuk.append([kunci, aksi])


## Ditulis ulang selama tampil: bahasa, tombol, atau gamepad bisa berganti di tengahnya.
func _tulis_petunjuk() -> void:
	var nama := PackedStringArray()
	for a: String in _petunjuk_aksi:
		var n := Settings.nama_tombol(a)
		if not nama.has(n):
			nama.append(n)
	_hint.atur(Cerita.t(_petunjuk_kini), " ".join(nama))


func _atur_petunjuk(delta: float) -> void:
	if _petunjuk_kini != "":
		_sisa_petunjuk -= delta
		_tulis_petunjuk()
		if _petunjuk_aksi.size() == 1 and Input.is_action_just_pressed(_petunjuk_aksi[0]):
			_sisa_petunjuk = minf(_sisa_petunjuk, 0.7)
		if _sisa_petunjuk <= 0.0:
			_petunjuk_kini = ""
			_hint.visible = false
	elif not _antre_petunjuk.is_empty() and not _kartu_naik:
		var h: Array = _antre_petunjuk.pop_front()
		_petunjuk_kini = h[0]
		_petunjuk_aksi = h[1]
		_sisa_petunjuk = 7.0
		_tulis_petunjuk()
		_hint.visible = true
	_waktu_cek -= delta
	if _waktu_cek > 0.0 or _kartu_naik:
		return
	_waktu_cek = 0.3
	var j := Jelajah.ini
	var p := j.badan.global_position
	if _awal == Vector3.ZERO:
		_awal = p
		_beri_petunjuk("p_gerak", ["move_forward", "move_left", "move_back", "move_right"])
		_beri_petunjuk("p_tas", ["task_list"])
	if p.z < 2.0:
		_beri_petunjuk("p_lari", ["sprint"])
	var ke_rumah := Vector2(p.x - Jelajah.RUMAH.x, p.z - Jelajah.RUMAH.z).length()
	if ke_rumah < 27.0:
		_beri_petunjuk("p_jongkok", ["crouch"])
		_beri_petunjuk("p_panjat", ["jump"])
	if ke_rumah < 19.0:
		_beri_petunjuk("p_batu", ["throw_stone"])
	if j.mandor.is_chasing():
		_beri_petunjuk("p_sembunyi", [])
	var r := j.ruang_di(p)
	if not r.is_empty() and j.pemain.terang < 0.05:
		_beri_petunjuk("p_senter", ["flashlight"])


# ===================== KERTAS DAN TAS =====================
func menutupi() -> bool:
	return _lembar.visible or _buku.visible or _dijeda or _kartu_naik or _tertangkap


func _hentikan() -> void:
	get_tree().paused = true
	_main.visible = false
	hapus_ajakan()
	hapus_tanda()


## Satu frame ditunggu supaya tombol yang menutup tidak ikut dipakai di dunia.
func _lanjutkan(tikus: bool = true) -> void:
	await get_tree().process_frame
	if _lembar.visible or _buku.visible or _dijeda or _tertangkap:
		return
	_main.visible = true
	get_tree().paused = false
	if tikus:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func baca_kertas(isi: String) -> void:
	_hentikan()
	_lembar.buka(LembarBaca.Gaya.KERTAS, Cerita.t("j_" + isi), Cerita.isi(isi))


func baca_milik(isi: String, baru: bool) -> void:
	_hentikan()
	var n: int = Jelajah.ini.data["milik"].size()
	_lembar.buka(LembarBaca.Gaya.BARANG, Cerita.t("n_" + isi), Cerita.isi("m_" + isi), Cerita.t("b_" + isi), "%d / 14" % n if baru else "")


func baca_papan(teks: String) -> void:
	_hentikan()
	_lembar.buka(LembarBaca.Gaya.PAPAN, "", teks)


## Buku di ruang bawah tanah. Ditunggu sampai ditutup.
func baca_buku(teks: String) -> void:
	_hentikan()
	_lembar.buka(LembarBaca.Gaya.KERTAS, "", teks)
	await _lembar.ditutup
	await get_tree().process_frame
	await get_tree().process_frame


## Layar akhir memakai layarnya sendiri.
func sembunyikan(ya: bool) -> void:
	_tertangkap = ya
	_main.visible = not ya


func _lembar_ditutup() -> void:
	if _kembali_ke_buku:
		_kembali_ke_buku = false
		_buku._umur = 0.0
		return
	_lanjutkan()


func _buka_tas() -> void:
	_hentikan()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_buku.buka()


func _unhandled_input(event: InputEvent) -> void:
	var j := Jelajah.ini
	if j == null or _kartu_naik or _tertangkap or j.selesai or _lembar.visible or _buku.visible:
		return
	if _dijeda:
		if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			if _opsi.visible:
				_tutup_opsi()
			else:
				_lepas_jeda()
		return
	if event.is_action_pressed("task_list"):
		get_viewport().set_input_as_handled()
		_buka_tas()
	elif Settings.minta_jeda(event):
		get_viewport().set_input_as_handled()
		jeda()


# ===================== JEDA =====================
func _buat_jeda() -> void:
	_jeda = Control.new()
	_jeda.theme = _akar.theme
	_taruh(_jeda, _akar, Control.PRESET_FULL_RECT)
	var papan := PapanKiri.new()
	_taruh(papan, _jeda, Control.PRESET_FULL_RECT)
	var judul := Label.new()
	judul.name = "Judul"
	judul.add_theme_font_override("font", Cetak.TEBAL)
	judul.add_theme_font_size_override("font_size", 96)
	judul.add_theme_color_override("font_color", Cetak.terang())
	_taruh(judul, _jeda, Control.PRESET_TOP_LEFT, Rect2(86, 150, 500, 130))
	var kotak := VBoxContainer.new()
	kotak.add_theme_constant_override("separation", 12)
	_taruh(kotak, _jeda, Control.PRESET_TOP_LEFT, Rect2(70, 330, 520, 400))
	for d: Array in [["terus", _lepas_jeda], ["pengaturan", _buka_opsi], ["ke_menu", _ke_menu]]:
		var b := TombolCukil.new()
		b.name = d[0]
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 46)
		b.pressed.connect(d[1])
		kotak.add_child(b)
		_tombol[d[0]] = b
	_opsi = (load("res://Scene/options.tscn") as PackedScene).instantiate() as Control
	_akar.add_child(_opsi)
	_opsi.visible = false
	_opsi.connect("ditutup", _tutup_opsi)
	_jeda.visible = false
	_tulis_jeda()


func _tulis_jeda() -> void:
	(_jeda.get_node("Judul") as Label).text = Cerita.t("jeda")
	for k: String in _tombol:
		(_tombol[k] as Button).text = Cerita.t(k)


func jeda() -> void:
	if _dijeda or menutupi() or Jelajah.ini.selesai:
		return
	_dijeda = true
	_hentikan()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_jeda.visible = true
	(_tombol["terus"] as Button).grab_focus()


func _lepas_jeda() -> void:
	_dijeda = false
	_jeda.visible = false
	_opsi.visible = false
	_lanjutkan()


func _buka_opsi() -> void:
	_jeda.visible = false
	_opsi.visible = true
	_opsi.call("buka")


func _tutup_opsi() -> void:
	_opsi.visible = false
	_jeda.visible = true
	(_tombol["pengaturan"] as Button).grab_focus()


func _ke_menu() -> void:
	Jelajah.ini.simpan()
	Jelajah.ini.selesai = true
	GameState.go_to_menu()


func _notification(apa: int) -> void:
	if apa == NOTIFICATION_APPLICATION_FOCUS_OUT and jeda_otomatis and is_node_ready() and Jelajah.ini != null and not get_tree().paused:
		jeda()


# ===================== KARTU MALAM =====================
func _buat_kartu() -> void:
	_kartu = ColorRect.new()
	_kartu.color = Cetak.tinta()
	_kartu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_taruh(_kartu, _akar, Control.PRESET_FULL_RECT)
	_kartu_judul = Label.new()
	_kartu_judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_kartu_judul.add_theme_font_override("font", Cetak.TEBAL)
	_kartu_judul.add_theme_font_size_override("font_size", 128)
	_kartu_judul.add_theme_color_override("font_color", Cetak.terang())
	_taruh(_kartu_judul, _kartu, Control.PRESET_CENTER, Rect2(-800, -140, 1600, 170))
	_kartu_isi = Label.new()
	_kartu_isi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_kartu_isi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_kartu_isi.add_theme_font_override("font", Cetak.TEKS)
	_kartu_isi.add_theme_font_size_override("font_size", 38)
	_kartu_isi.add_theme_color_override("font_color", Cetak.terang(0.82))
	_taruh(_kartu_isi, _kartu, Control.PRESET_CENTER, Rect2(-640, 60, 1280, 160))
	_kartu.visible = false


func _isi_kartu(judul: String, isi: String) -> void:
	_kartu.color = Cetak.tinta()
	_kartu_judul.text = judul
	_kartu_isi.text = isi
	_kartu.visible = true


## cara: lihat Jelajah.mulai.
func awal_malam(cara: String) -> void:
	var j := Jelajah.ini
	var n: int = j.data["malam"]
	var isi := ""
	match cara:
		"baru":
			isi = Cerita.t("bangun_1")
		"tertangkap":
			isi = Cerita.t("bangun_%d" % clampi(n, 2, 6))
		"tidur":
			isi = Cerita.t("tidur_pagi")
	_kartu_naik = true
	_main.visible = false
	j.pemain.lock_input(true)
	_isi_kartu(Cerita.t("malam") % n, isi)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	await _tunggu(1.4 if isi == "" else 2.9)
	if not is_inside_tree():
		return
	var tw := create_tween()
	tw.tween_property(_kartu, "modulate:a", 0.0, 0.7)
	await tw.finished
	_kartu.visible = false
	_kartu.modulate.a = 1.0
	_kartu_naik = false
	_main.visible = true
	j.pemain.lock_input(false)
	if cara == "baru":
		baca_kertas("surat_terakhir")


## Menunggu, tetapi tombol apa pun mempercepatnya.
func _tunggu(detik: float) -> void:
	var t := 0.0
	while t < detik and is_inside_tree():
		await get_tree().process_frame
		if not is_inside_tree():
			return
		t += get_process_delta_time()
		if t > 0.7 and (Input.is_action_just_pressed("harvest") or Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("shoot")):
			return


# ===================== TERTANGKAP =====================
## Mandor berdiri di depan mata; layarnya tinggal dua tinta, lalu kalimat itu.
func tertangkap() -> void:
	_tertangkap = true
	_main.visible = false
	_lembar.visible = false
	_buku.visible = false
	Bunyi.ui("stempel", -4.0, 0.7)
	await get_tree().create_timer(1.35).timeout
	Bunyi.ui("bisik", 2.0)
	_isi_kartu("", "")
	_kartu.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_kartu, "modulate:a", 1.0, 0.55)
	await tw.finished
	_kartu_judul.text = Cerita.t("pulang")
	_kartu_judul.modulate.a = 0.0
	tw = create_tween()
	tw.tween_property(_kartu_judul, "modulate:a", 1.0, 0.5)
	await get_tree().create_timer(2.1).timeout


# ===================== CELAH =====================
## Pandangan dari dalam lemari (kisi-kisi daunnya) atau dari kolong ranjang (celah rendah).
class Celah extends Control:
	var _di: Sembunyi = null
	var _buka := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	func atur(s: Sembunyi) -> void:
		if s == _di:
			return
		_di = s
		visible = s != null
		_buka = 0.0
		queue_redraw()

	func _process(delta: float) -> void:
		if visible and _buka < 1.0:
			_buka = minf(_buka + delta * 3.4, 1.0)
			queue_redraw()

	func _draw() -> void:
		if _di == null or size.x < 40.0:
			return
		var tinta := Cetak.tinta()
		var k := smoothstep(0.0, 1.0, _buka)
		var tengah := size * 0.5
		if _di.kolong:
			# kain sprei di atas, lantai di bawah
			var h := size.y * 0.30 * k
			_bilah(Rect2(-20, -20, size.x + 40, tengah.y - h * 0.72 + 20), 3, tinta)
			_bilah(Rect2(-20, tengah.y + h * 0.60, size.x + 40, size.y), 4, tinta)
			return
		var lebar := size.x * 0.52
		_bilah(Rect2(-20, -20, tengah.x - lebar * 0.5 + 20, size.y + 40), 5, tinta)
		_bilah(Rect2(tengah.x + lebar * 0.5, -20, size.x, size.y + 40), 6, tinta)
		var n := 6
		var tinggi := size.y * 0.76
		var atas := tengah.y - tinggi * 0.5
		_bilah(Rect2(-20, -20, size.x + 40, atas + 20), 7, tinta)
		_bilah(Rect2(-20, atas + tinggi, size.x + 40, size.y), 8, tinta)
		for i in n + 1:
			var y := atas + tinggi * i / n
			var t := tinggi / n * lerpf(1.06, 0.40, k)
			_bilah(Rect2(tengah.x - lebar * 0.5 - 10, y - t * 0.5, lebar + 20, t), 9 + i, tinta)
			Cetak.gores(self, Vector2(tengah.x - lebar * 0.46, y + t * 0.32), Vector2(tengah.x + lebar * 0.3, y + t * 0.30), 3.0, Cetak.terang(0.10))

	## Bilah gelap dengan sisi panjang yang bergerigi.
	func _bilah(r: Rect2, benih: int, warna: Color) -> void:
		var acak := RandomNumberGenerator.new()
		acak.seed = benih * 7919 + 13
		var tegak := r.size.y > r.size.x
		var panjang := r.size.y if tegak else r.size.x
		var n := maxi(int(panjang / 30.0), 2)
		var a0 := acak.randf_range(-4.0, 1.5)
		var b0 := acak.randf_range(-1.5, 4.0)
		Cetak.mulai(self)
		for i in n:
			var a1 := acak.randf_range(-4.0, 1.5)
			var b1 := acak.randf_range(-1.5, 4.0)
			var s0 := panjang * i / n
			var s1 := panjang * (i + 1) / n
			if tegak:
				Cetak.isi(self, PackedVector2Array([Vector2(r.position.x + a0, r.position.y + s0), Vector2(r.end.x + b0, r.position.y + s0),
					Vector2(r.end.x + b1, r.position.y + s1), Vector2(r.position.x + a1, r.position.y + s1)]), warna)
			else:
				Cetak.isi(self, PackedVector2Array([Vector2(r.position.x + s0, r.position.y + a0), Vector2(r.position.x + s1, r.position.y + a1),
					Vector2(r.position.x + s1, r.end.y + b1), Vector2(r.position.x + s0, r.end.y + b0)]), warna)
			a0 = a1
			b0 = b1
		Cetak.selesai()
