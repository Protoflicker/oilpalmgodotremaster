class_name Percakapan
extends Control
## Pita percakapan di bawah layar: nama yang bicara, kalimatnya, dan pilihan jawaban pemain.
## Naskahnya dari Naskah.gd dan bisa ditunggu:
##   await hud.cakap.mainkan(Naskah.CAKAP["temu"], {"mandor": mandor})
## Selama berjalan pemain berdiri di tempat dan menoleh ke yang sedang bicara.

signal _maju
signal _dipilih(i: int)
signal selesai

const PITA := Rect2(330, 812, 1260, 178)
const UKURAN := 35
const LAJU := 62.0                     # huruf per detik
const NADA := {"mandor": 0.74, "kardi": 0.74, "sarman": 0.92, "supir": 0.88, "yanto": 0.9, "aku": 1.22, "ibu": 1.4, "ratna": 1.46, "sahrul": 1.16, "gunadi": 0.96,
	"rendi": 1.06, "tumino": 0.8, "ngatijo": 0.82, "hotman": 0.84,
	"sri": 1.26, "opung": 1.18, "halimah": 1.32, "lastri": 1.28, "nur": 1.36, "mak_ijah": 1.24, "aisyah": 1.44, "tio": 1.42, "sari": 1.56, "endang": 1.34, "dewi": 1.68,
	"rohim": 0.9, "rahmat": 1.02, "agus": 0.96, "giarto": 1.08, "bapak_marsan": 0.84, "hasan": 1.52, "husin": 1.58, "bagus": 1.62}

var berjalan := false
var pelaku: Dictionary = {}            # nama -> Node3D yang punya mulut()
var diambil: Array[String] = []        # cabang yang sudah dipilih

var _siapa := ""
var _teks := ""
var _tampak := 0.0
var _tahan := 0.0                      # detik sebelum tombol lanjut berlaku
var _naik := 0.0
var _menunggu := false
var _pilihan: VBoxContainer
var _sasaran: Node3D = null
var _umur := 0.0
var _lepas_kamera := false
var _bunyi := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_PAUSABLE
	visible = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pilihan = VBoxContainer.new()
	_pilihan.add_theme_constant_override("separation", 6)
	_pilihan.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_pilihan.alignment = BoxContainer.ALIGNMENT_END
	HudJelajah._taruh(_pilihan, self, Control.PRESET_CENTER_BOTTOM, Rect2(-600, -390, 1200, 276))


# ===================== MEMAINKAN NASKAH =====================
## opsi: "bebas" kameranya tidak ikut menoleh, "kunci" false: pemain tidak dilepas lagi sesudahnya.
func mainkan(naskah: Array, pelaku_: Dictionary = {}, opsi: Dictionary = {}) -> void:
	while berjalan:
		await selesai
	berjalan = true
	pelaku = pelaku_
	diambil.clear()
	_lepas_kamera = opsi.get("bebas", false)
	var p := Jelajah.ini.pemain
	p.lock_input(true)
	Jelajah.ini.hud.bicara(true)
	visible = true
	_naik = 0.0
	await _jalankan(naskah)
	if not is_inside_tree():
		return
	visible = false
	_sasaran = null
	berjalan = false
	Jelajah.ini.hud.bicara(false)
	if opsi.get("kunci", true):
		p.lock_input(false)
	selesai.emit()


func _jalankan(naskah: Array) -> void:
	for b: Array in naskah:
		if not is_inside_tree():
			return
		if b[0] == "?":
			await _tawarkan(b)
		else:
			await _satu(b)


func _satu(b: Array) -> void:
	_siapa = b[0]
	_teks = Naskah.kalimat(b)
	_tampak = 0.0
	_umur = 0.0
	var opsi: Dictionary = b[3] if b.size() > 3 else {}
	_tahan = 0.16 + float(opsi.get("jeda", 0.0))
	var n: Node3D = pelaku.get(_siapa)
	if is_instance_valid(n):
		_sasaran = n
		_gerakkan(n, str(opsi.get("gerak", "Bicara")))
		if opsi.has("bunyi"):
			var asal: Node3D = pelaku.get(str(opsi.get("dari", _siapa)), n)
			Bunyi.di(asal.call("mulut"), opsi["bunyi"], -3.0, 60.0)
	elif opsi.has("bunyi"):
		Bunyi.ui(opsi["bunyi"], -6.0)
	queue_redraw()
	_menunggu = true
	await _maju
	_menunggu = false
	if is_instance_valid(n):
		_gerakkan(n, "Diam")


## Orang yang duduk, jongkok, atau bekerja meneruskannya sambil bicara.
func _gerakkan(n: Node3D, gerak: String) -> void:
	if n is Tokoh:
		var t := n as Tokoh
		if t.gerak() in ["Duduk", "Sila", "Duduk_Tangga", "Makan", "Gitar", "Nyetir", "Dorong", "Jongkok", "Skop"]:
			return
		if gerak in ["Bicara", "Diam", "Jongkok", "Lambai", "Tepuk", "Telepon"]:
			t.main(gerak)
	elif n.has_method("gaya_bicara"):
		n.call("gaya_bicara", gerak)


# ===================== PILIHAN =====================
## ["?", [[Inggris, Indonesia, cabang], ...], "sekali"?]
func _tawarkan(b: Array) -> void:
	var sisa: Array = (b[1] as Array).duplicate()
	var sekali: bool = b.size() > 2 and b[2] == "sekali"
	while not sisa.is_empty():
		_siapa = "aku"
		_teks = ""
		queue_redraw()
		_isi_pilihan(sisa)
		var i: int = await _dipilih
		_kosongkan_pilihan()
		if not is_inside_tree():
			return
		var cabang := str(sisa[i][2])
		if cabang != "":
			diambil.append(cabang)
			if Naskah.CAKAP.has(cabang):
				await _jalankan(Naskah.CAKAP[cabang])
		if cabang == "" or sekali:
			return
		sisa.remove_at(i)
		if sisa.size() == 1 and str(sisa[0][2]) == "":
			return


func _isi_pilihan(sisa: Array) -> void:
	var pertama: Button = null
	for i in sisa.size():
		var k := TombolCukil.new()
		k.name = "Pilih_%d" % i
		k.berpapan = false
		k.text = Naskah.pilihan(sisa[i])
		k.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		k.add_theme_font_override("font", Cetak.TEKS)
		k.add_theme_font_size_override("font_size", 33)
		k.pressed.connect(func() -> void: _dipilih.emit(i))
		_pilihan.add_child(k)
		if pertama == null:
			pertama = k
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	pertama.grab_focus()
	_naik = 0.0
	queue_redraw()


func _kosongkan_pilihan() -> void:
	for c in _pilihan.get_children():
		_pilihan.remove_child(c)
		c.queue_free()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func memilih() -> bool:
	return _pilihan != null and _pilihan.get_child_count() > 0


# ===================== TIAP FRAME =====================
func _process(delta: float) -> void:
	if not berjalan:
		return
	_umur += delta
	if _naik < 1.0:
		_naik = minf(_naik + delta * 5.0, 1.0)
		queue_redraw()
	if _tampak < _teks.length():
		_tampak += delta * LAJU
		queue_redraw()
		_bunyi -= delta
		if _bunyi <= 0.0 and _siapa != "pikir":
			_bunyi = 0.085
			_gumam()
	if memilih() and Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_menoleh(delta)


## Suara mulut yang samar, satu suku kata per beberapa huruf; tinggi rendahnya milik tiap orang.
func _gumam() -> void:
	Bunyi.ui("gumam", -21.0, nada(_siapa) * randf_range(0.94, 1.07))


static func nada(siapa: String) -> float:
	return float(NADA.get(siapa, 0.86 + (hash(siapa) % 13) * 0.014))


func _menoleh(delta: float) -> void:
	if _lepas_kamera or not is_instance_valid(_sasaran):
		return
	var p := Jelajah.ini.pemain
	var ke: Vector3 = (_sasaran.call("mulut") as Vector3) + Vector3.DOWN * 0.22 - p.camera_node.global_position
	var datar := Vector2(ke.x, ke.z).length()
	if datar < 0.2:
		return
	var k := 1.0 - exp(-delta * 5.0)
	p.yaw = lerp_angle(p.yaw, atan2(-ke.x, -ke.z), k)
	p.pitch = lerpf(p.pitch, clampf(atan2(ke.y, datar), -0.9, 0.9), k)


func _input(event: InputEvent) -> void:
	if not berjalan or get_tree().paused:
		return
	if memilih():
		var arah := 0
		if Settings.baru_ditekan(event, "move_forward") or Settings.baru_ditekan(event, "ui_up"):
			arah = -1
		elif Settings.baru_ditekan(event, "move_back") or Settings.baru_ditekan(event, "ui_down"):
			arah = 1
		if arah != 0 or event is InputEventJoypadMotion:       # fokus bawaan Godot jangan ikut berpindah
			get_viewport().set_input_as_handled()
		if arah != 0:
			_geser_pilihan(arah)
		elif event.is_action_pressed("harvest"):
			get_viewport().set_input_as_handled()
			for c in _pilihan.get_children():
				if (c as Button).has_focus():
					(c as Button).pressed.emit()
					return
		return
	if not _menunggu:
		return
	if event.is_action_pressed("harvest") or event.is_action_pressed("ui_accept") or Settings.baru_ditekan(event, "shoot") or event.is_action_pressed("jump"):
		get_viewport().set_input_as_handled()
		lanjutkan()


## Tombol lanjut: tekanan pertama menghabiskan kalimatnya, yang kedua menuju kalimat berikutnya.
func lanjutkan() -> void:
	if not _menunggu:
		return
	if _tampak < _teks.length():
		_tampak = _teks.length()
		queue_redraw()
	elif _umur >= _tahan:
		_maju.emit()


func _geser_pilihan(n: int) -> void:
	var semua := _pilihan.get_children()
	var kini := 0
	for i in semua.size():
		if (semua[i] as Button).has_focus():
			kini = i
	(semua[posmod(kini + n, semua.size())] as Button).grab_focus()


# ===================== GAMBAR =====================
func _draw() -> void:
	if not berjalan:
		return
	var geser := Vector2((size.x - 1920.0) * 0.5, size.y - 1080.0)
	var f := 1.0 - pow(1.0 - _naik, 3.0)
	if memilih():
		_gambar_papan_pilihan(geser, f)
	if _teks == "":
		return
	draw_set_transform(geser + Vector2(0, 26.0 * (1.0 - f)))
	var potong := _teks.substr(0, int(_tampak))
	var pikir := _siapa == "pikir"
	if pikir:
		var h := Cetak.TEKS.get_multiline_string_size(_teks, HORIZONTAL_ALIGNMENT_CENTER, PITA.size.x - 120.0, UKURAN).y
		var r := Rect2(PITA.position.x, PITA.end.y - h - 52.0, PITA.size.x, h + 52.0)
		Cetak.papan(self, r, Cetak.tinta(0.80 * f), 31, 2.0, 0.0)
		draw_multiline_string(Cetak.TEKS, Vector2(r.position.x + 60.0, r.position.y + 25.0 + Cetak.TEKS.get_ascent(UKURAN)), potong, HORIZONTAL_ALIGNMENT_CENTER, PITA.size.x - 120.0, UKURAN, -1, Color(Cetak.KUNING.lerp(Cetak.terang(), 0.62), f))
	else:
		Cetak.lembar(self, PITA, Cetak.kertas(f), 33, Vector2(6, 8))
		var nama := Naskah.nama(_siapa)
		if nama != "":
			var w := Cetak.lebar_teks(Cetak.TEBAL, nama, 34) + 44.0
			Cetak.papan(self, Rect2(PITA.position.x + 34.0, PITA.position.y - 36.0, w, 54.0), Cetak.tinta(f), 34, 1.8, 0.0)
			Cetak.tulis(self, Cetak.TEBAL, Vector2(PITA.position.x + 56.0, PITA.position.y + 4.0), nama, 34, Cetak.terang(f))
		draw_multiline_string(Cetak.TEKS, PITA.position + Vector2(56.0, 36.0 + Cetak.TEKS.get_ascent(UKURAN)), potong, HORIZONTAL_ALIGNMENT_LEFT, PITA.size.x - 128.0, UKURAN, -1, Cetak.tinta(f))
	# tanda bahwa kalimatnya habis: tombol lanjut, kecil di sudut
	if _tampak >= _teks.length() and _umur >= _tahan:
		var kunci := Settings.nama_tombol("harvest")
		var wk := maxf(Cetak.lebar_teks(Cetak.TEBAL, kunci, 20) + 18.0, 34.0)
		var t := Vector2(PITA.end.x - wk - 20.0, PITA.end.y - 44.0)
		Cetak.isi(self, Cetak.tepi(Rect2(t.x, t.y, wk, 32), 7, 1.4), Cetak.terang(0.9 * f) if pikir else Cetak.tinta(0.9 * f))
		Cetak.tulis(self, Cetak.TEBAL, Vector2(t.x, t.y + 23.0), kunci, 20, Cetak.tinta(f) if pikir else Cetak.terang(f), HORIZONTAL_ALIGNMENT_CENTER, wk)
	elif _tampak >= _teks.length():
		queue_redraw()
	draw_set_transform(Vector2.ZERO)


## Papan gelap di belakang jawaban, setinggi isinya, dengan nama pemain di sudutnya.
func _gambar_papan_pilihan(geser: Vector2, f: float) -> void:
	var tinggi := _pilihan.get_combined_minimum_size().y + 56.0
	var r := Rect2(PITA.position.x, PITA.end.y - tinggi, PITA.size.x, tinggi)
	draw_set_transform(geser)
	Cetak.papan(self, r, Cetak.tinta(0.86 * f), 35, 2.0, 0.0)
	var nama := Naskah.nama("aku")
	var w := Cetak.lebar_teks(Cetak.TEBAL, nama, 34) + 44.0
	Cetak.lembar(self, Rect2(r.position.x + 34.0, r.position.y - 36.0, w, 54.0), Cetak.kertas(f), 36, Vector2(3, 4))
	Cetak.tulis(self, Cetak.TEBAL, Vector2(r.position.x + 56.0, r.position.y + 4.0), nama, 34, Cetak.tinta(f))
	draw_set_transform(Vector2.ZERO)
