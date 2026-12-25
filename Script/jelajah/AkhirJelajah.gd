class_name AkhirJelajah
extends CanvasLayer
## Buku di ruang bawah tanah, orang yang berdiri di kaki tangga, dan tiga cara malam ini selesai.
## Gambarnya diambil di dunia yang sama: kamera kedua, letak mandor, dan jam yang lain.

const LAMA_BARIS := 7.0

var _akar: Control
var _pita: ColorRect
var _teks: Label
var _tirai: ColorRect
var _pilihan: VBoxContainer
var _musik: AudioStreamPlayer
var _kamera: Camera3D
var _lanjut := false
var _tunggu_tombol := false


func _init() -> void:
	layer = 2
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_akar = Control.new()
	_akar.theme = load("res://Art/tema.tres")
	_akar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_akar.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_akar)
	_tirai = ColorRect.new()
	_tirai.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tirai.color = Cetak.tinta(0.0)
	HudJelajah._taruh(_tirai, _akar, Control.PRESET_FULL_RECT)
	_pita = ColorRect.new()
	_pita.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pita.color = Cetak.tinta(0.90)
	HudJelajah._taruh(_pita, _akar, Control.PRESET_BOTTOM_WIDE, Rect2(0, -250, 0, 250))
	_teks = Label.new()
	_teks.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_teks.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_teks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_teks.add_theme_font_override("font", Cetak.TEKS)
	_teks.add_theme_font_size_override("font_size", 38)
	_teks.add_theme_color_override("font_color", Cetak.terang())
	HudJelajah._taruh(_teks, _akar, Control.PRESET_CENTER_BOTTOM, Rect2(-700, -230, 1400, 200))
	_pilihan = VBoxContainer.new()
	_pilihan.add_theme_constant_override("separation", 10)
	HudJelajah._taruh(_pilihan, _akar, Control.PRESET_CENTER_BOTTOM, Rect2(-560, -388, 1120, 340))
	_pita.visible = false
	_musik = AudioStreamPlayer.new()
	_musik.stream = load("res://soundeffect/penutup.ogg")
	_musik.bus = "Music"
	_musik.volume_db = -5.0
	add_child(_musik)


func _input(event: InputEvent) -> void:
	if not _tunggu_tombol:
		return
	if event.is_action_pressed("harvest") or event.is_action_pressed("ui_accept") or event.is_action_pressed("shoot"):
		get_viewport().set_input_as_handled()
		_lanjut = true


# ===================== PILIHAN =====================
func mulai() -> void:
	var j := Jelajah.ini
	j.pemain.lock_input(true)
	j.mandor.ke_kaki_tangga()
	await j.hud.baca_buku(Cerita.isi("akhir"))
	j.hud.sembunyikan(true)
	# menoleh: ia berdiri di sana
	# pandangannya sedikit ke bawah: di layar, ia berdiri di atas pilihannya
	var ke := j.mandor.global_position + Vector3.UP * 0.35 - j.pemain.camera_node.global_position
	var yaw := atan2(-ke.x, -ke.z)
	var pitch := atan2(ke.y, Vector2(ke.x, ke.z).length())
	var tw := create_tween().set_parallel()
	tw.tween_property(j.pemain, "yaw", j.pemain.yaw + angle_difference(j.pemain.yaw, yaw), 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(j.pemain, "pitch", pitch, 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	Bunyi.di(j.mandor.global_position, "kunci_gemerincing", -2.0, 20.0)
	await tw.finished
	_pita.visible = true
	_pita.offset_top = -492.0
	_teks.offset_top = -474.0
	_teks.offset_bottom = -414.0
	_teks.text = Cerita.t("akhir_tanya")
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var lengkap := j.lengkap()
	var pertama: Button = null
	for d: Array in [["a_antar", "antar"], ["a_tulis", "tulis"], ["a_ajak" if lengkap else "a_ajak_belum", "ajak"], ["a_nanti", ""]]:
		var b := TombolCukil.new()
		b.name = "P_" + (str(d[1]) if d[1] != "" else "nanti")
		b.text = Cerita.t(d[0])
		b.add_theme_font_size_override("font_size", 36)
		b.disabled = d[1] == "ajak" and not lengkap
		if b.disabled:
			b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_pilih.bind(d[1]))
		_pilihan.add_child(b)
		if pertama == null:
			pertama = b
	pertama.grab_focus()


func _pilih(cara: String) -> void:
	for b in _pilihan.get_children():
		b.queue_free()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	var j := Jelajah.ini
	if cara == "":
		_pita.visible = false
		_teks.text = ""
		j.hud.sembunyikan(false)
		j.pemain.lock_input(false)
		queue_free()
		return
	_jalankan(cara)


# ===================== AKHIR =====================
func _jalankan(cara: String) -> void:
	var j := Jelajah.ini
	j.selesai = true
	_teks.text = ""
	await _tutup(1.0, 1.1)
	_pita.visible = false
	j.mandor.set_physics_process(false)
	j.data["tamat"][cara] = true
	j.simpan()
	_susun(cara)
	_musik.play()
	_pita.offset_top = -250.0
	_pita.visible = true
	_teks.offset_top = -230.0
	_teks.offset_bottom = -30.0
	await get_tree().create_timer(0.5).timeout
	_tutup(0.0, 1.6)
	for i in 3:
		_teks.modulate.a = 0.0
		_teks.text = Cerita.t("akhir_%s_%d" % [cara, i + 1])
		var tw := create_tween()
		tw.tween_property(_teks, "modulate:a", 1.0, 0.9)
		if cara == "tulis" and i == 1:
			Bunyi.di(_kamera.global_position + Vector3.DOWN * 0.4, "ketik", -6.0, 12.0)
		await _tunggu(LAMA_BARIS)
		tw = create_tween()
		tw.tween_property(_teks, "modulate:a", 0.0, 0.45)
		await tw.finished
	await _tutup(1.0, 1.8)
	_pita.visible = false
	_teks.offset_top = -640.0
	_teks.offset_bottom = -480.0
	var d := j.data
	_teks.text = Cerita.t("tamat") % [int(d["malam"]), d["milik"].size(), d["kertas"].size(), Cerita.KERTAS.size()]
	_teks.modulate.a = 1.0
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var pertama: Button = null
	for t: Array in [["tamat_lagi", func() -> void:
			Jelajah.mulai = ""
			Transisi.ganti(Jelajah.ADEGAN)], ["tamat_menu", func() -> void: GameState.go_to_menu()]]:
		var b := TombolCukil.new()
		b.text = Cerita.t(t[0])
		b.add_theme_font_size_override("font_size", 40)
		b.pressed.connect(t[1])
		_pilihan.add_child(b)
		if pertama == null:
			pertama = b
	pertama.grab_focus()


func _tutup(ke: float, lama: float) -> void:
	_tirai.color = Cetak.tinta(_tirai.color.a)
	var tw := create_tween()
	tw.tween_property(_tirai, "color:a", ke, lama)
	await tw.finished


## Menunggu sekian detik, atau sampai tombol ditekan (tidak sebelum satu detik).
func _tunggu(detik: float) -> void:
	var t := 0.0
	_lanjut = false
	while t < detik:
		_tunggu_tombol = t > 1.0
		if _lanjut:
			break
		await get_tree().process_frame
		t += get_process_delta_time()
	_tunggu_tombol = false


## Satu gambar untuk tiap akhir: di mana kamera, di mana mandor, dan jam berapa.
func _susun(cara: String) -> void:
	var j := Jelajah.ini
	var r := Jelajah.RUMAH
	var m := j.mandor
	_kamera = Camera3D.new()
	j.add_child(_kamera)
	_kamera.fov = 46.0
	_kamera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for nama: String in j.lampu:
		for l: LampuRumah in j.lampu[nama]:
			l.atur(false)
	m.gaya_akhir(true)
	match cara:
		"antar":
			_fajar()
			m.taruh_di(r + Vector3(-0.35, 0.36, 9.42), 0.12, "Duduk_Tangga")
			for d: Array in [[Vector3(1.55, 0, 11.3), 12.0], [Vector3(2.12, 0, 11.05), -8.0], [Vector3(1.8, 0.35, 11.2), 30.0]]:
				var k := Aset.buat("Kardus")
				j.add_child(k)
				k.position = r + (d[0] as Vector3)
				k.rotation_degrees.y = d[1]
			for i in 5:
				var a := Aset.buat("Amplop")
				j.add_child(a)
				a.position = r + Vector3(1.72 + 0.05 * i, 0.705 + 0.012 * i, 11.18 + 0.03 * (i % 2))
				a.rotation_degrees.y = 34.0 + i * 9.0
			_kamera.global_position = r + Vector3(3.9, 1.25, 15.2)
			_kamera.look_at(r + Vector3(0.25, 1.25, 9.4))
		"tulis":
			j.listrik = true
			for l: LampuRumah in j.lampu["surat"]:
				l.pecah = false
				l.atur_listrik(true)
				l.atur(true)
			m.taruh_di(r + Vector3(-3.1, Denah.L2, 2.7), atan2(-1.8, 2.4), "Diam")
			_kamera.fov = 40.0
			_kamera.global_position = r + Vector3(-4.05, Denah.L2 + 1.42, 3.35)
			_kamera.look_at(r + Vector3(-5.25, Denah.L2 + 0.86, 5.1))
		"ajak":
			_fajar()
			m.taruh_di(r + Vector3(0.9, 0, 15.6), 0.25, "Diam")
			_kamera.global_position = r + Vector3(2.7, 1.5, 20.6)
			_kamera.look_at(r + Vector3(0.1, 1.75, 12.0))
	_kamera.make_current()


func _fajar() -> void:
	var j := Jelajah.ini
	var env: Environment = null
	var bulan: DirectionalLight3D = null
	for c in j.get_children():
		if c is WorldEnvironment:
			env = (c as WorldEnvironment).environment
		elif c is DirectionalLight3D:
			bulan = c
	Cukil.pasang(Cukil.WAKTU["dini_hari"], env, bulan)
	_pita.color = Cetak.tinta(0.90)
	_tirai.color = Cetak.tinta(_tirai.color.a)
