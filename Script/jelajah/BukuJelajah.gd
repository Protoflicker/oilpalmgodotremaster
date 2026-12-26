class_name BukuJelajah
extends Control
## Tas pemain (Tab), lima halaman: yang sudah ia ketahui, HP, kertas yang ditemukan, empat belas orang
## regu malam, dan peta dengan catatan tempatnya.

signal ditutup
signal minta_baca(isi: String)
signal minta_surat(siapa: String)

enum Hal { TAHU, HP, KERTAS, ORANG, TEMPAT }
const JUDUL := ["tas_tahu", "tas_hp", "tas_kertas", "tas_orang", "tas_catatan"]
const LEMBAR := Rect2(190, 158, 1540, 690)
const BARIS_KERTAS := 13

var hal: Hal = Hal.TAHU
var pilih := 0

var _umur := 0.0
var _kotak: Array = []                 # [Rect2, aksi: Callable] yang bisa diklik
var _gulir := 0
var _tampil := -1                      # balasan SMS yang masuk satu per satu: baris yang sudah tampak
var _tunggu_sms := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Settings.alat_masukan_berganti.connect(queue_redraw)


func buka(halaman: Hal = hal) -> void:
	if halaman != hal:
		pilih = 0
		_gulir = 0
	hal = halaman
	pilih = clampi(pilih, 0, maxi(_banyak() - 1, 0))
	_tampil = -1
	_umur = 0.0
	visible = true
	_dibuka()
	Bunyi.ui("kertas", -6.0, 0.9)
	queue_redraw()


func tutup() -> void:
	if not visible:
		return
	visible = false
	_selesaikan_sms()
	Bunyi.ui("kertas", -10.0, 1.2)
	ditutup.emit()


func _process(delta: float) -> void:
	if not visible:
		return
	_umur += delta
	if hal == Hal.HP and _tampil >= 0:
		_tunggu_sms -= delta
		if _tunggu_sms <= 0.0:
			_baris_berikutnya()


## Halaman HP dibuka: pesannya sudah dibaca.
func _dibuka() -> void:
	if hal != Hal.HP:
		return
	Jelajah.ini.data["hp_baru"] = false
	_selesaikan_sms()


# ===================== ISI =====================
func _kertas_ada() -> Array[String]:
	var a: Array[String] = []
	for k in Cerita.KERTAS:
		if Jelajah.ini.data["kertas"].has(k):
			a.append(k)
	return a


## Catatan yang masih terbuka lebih dulu, lalu yang sudah selesai.
func _catatan() -> Array:
	var buka_: Array = []
	var beres: Array = []
	var semua: Array = Jelajah.ini.data["amatan"].keys()
	semua.reverse()
	for k: String in semua:
		if not Cerita.AMATAN.has(k):
			continue
		if Jelajah.ini.amatan_selesai(k):
			beres.append([k, true])
		else:
			buka_.append([k, false])
	return buka_ + beres


func _banyak() -> int:
	match hal:
		Hal.HP:
			return _pilihan_sms().size()
		Hal.KERTAS:
			return _kertas_ada().size()
		Hal.ORANG:
			return 14
	return 0


static func _kenal(orang: String) -> bool:
	var d := Jelajah.ini.data
	return d["milik"].has(orang) or d["meja"].has(orang) or d["balasan"].has(orang)


# ===================== MASUKAN =====================
func _input(event: InputEvent) -> void:
	if not visible or _umur < 0.12:
		return
	var pakai := true
	if event.is_action_pressed("task_list") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		tutup()
	elif event.is_action_pressed("tool_prev") and event is InputEventKey or Settings.baru_ditekan(event, "move_left") or _bahu(event, JOY_BUTTON_LEFT_SHOULDER) \
			or Settings.baru_ditekan(event, "ui_left") and hal != Hal.ORANG:
		_ganti(-1)
	elif Settings.baru_ditekan(event, "move_right") or _bahu(event, JOY_BUTTON_RIGHT_SHOULDER) or Settings.baru_ditekan(event, "ui_right") and hal != Hal.ORANG:
		_ganti(1)
	elif Settings.baru_ditekan(event, "ui_left"):
		_geser(-1)
	elif Settings.baru_ditekan(event, "ui_right"):
		_geser(1)
	elif Settings.baru_ditekan(event, "move_forward") or Settings.baru_ditekan(event, "ui_up"):
		_geser(-7 if hal == Hal.ORANG else -1)
	elif Settings.baru_ditekan(event, "move_back") or Settings.baru_ditekan(event, "ui_down"):
		_geser(7 if hal == Hal.ORANG else 1)
	elif event.is_action_pressed("harvest") or event.is_action_pressed("ui_accept"):
		_pilih_ini()
	elif event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_klik(_ke_lokal((event as InputEventMouseButton).position))
	elif event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var naik: bool = (event as InputEventMouseButton).button_index == MOUSE_BUTTON_WHEEL_UP
		if hal == Hal.HP:
			_gulir = maxi(_gulir + (1 if naik else -1), 0)
			queue_redraw()
		else:
			_geser(-1 if naik else 1)
	else:
		pakai = false
	if pakai:
		get_viewport().set_input_as_handled()


static func _bahu(event: InputEvent, tombol: JoyButton) -> bool:
	return event is InputEventJoypadButton and event.is_pressed() and (event as InputEventJoypadButton).button_index == tombol


func _ke_lokal(p: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * p


func _ganti(n: int) -> void:
	_selesaikan_sms()
	hal = posmod(hal + n, JUDUL.size()) as Hal
	pilih = 0
	_gulir = 0
	_dibuka()
	Bunyi.ui("kertas", -9.0, 1.1)
	queue_redraw()


func _geser(n: int) -> void:
	var m := _banyak()
	if hal == Hal.TEMPAT or hal == Hal.HP and m == 0:
		_gulir = maxi(_gulir + (n if hal == Hal.TEMPAT else -n), 0)
	if m > 0:
		pilih = clampi(pilih + n, 0, m - 1)
	queue_redraw()


func _pilih_ini() -> void:
	match hal:
		Hal.HP:
			_balas(pilih)
		Hal.KERTAS:
			var a := _kertas_ada()
			if pilih < a.size():
				minta_baca.emit(a[pilih])
		Hal.ORANG:
			if Jelajah.ini.data["balasan"].has(Cerita.ORANG[pilih]):
				minta_surat.emit(Cerita.ORANG[pilih])


func _klik(p: Vector2) -> void:
	for k: Array in _kotak:
		if (k[0] as Rect2).has_point(p):
			(k[1] as Callable).call()
			return


# ===================== GAMBAR =====================
func _draw() -> void:
	_kotak.clear()
	draw_rect(Rect2(Vector2.ZERO, size), Cetak.tinta(0.93))
	var geser := Vector2((size.x - 1920.0) * 0.5, (size.y - 1080.0) * 0.5)
	draw_set_transform(geser)
	var x := LEMBAR.position.x
	for i in JUDUL.size():
		var teks := Cerita.t(JUDUL[i])
		var w := Cetak.lebar_teks(Cetak.TEBAL, teks, 42) + 48.0
		var r := Rect2(x, 78, w, 66)
		if i == hal:
			Cetak.papan(self, Rect2(r.position, r.size + Vector2(0, 26)), Cetak.kertas(), 21 + i, 2.4, 0.0)
		Cetak.tulis(self, Cetak.TEBAL, Vector2(x + 24.0, 126), teks, 42, Cetak.tinta() if i == hal else Cetak.terang(0.62))
		if i == Hal.HP and i != hal and Jelajah.ini.data["hp_baru"]:
			_ketupat(Vector2(x + w - 12.0, 98.0), 9.0, Cetak.MERAH)
		_kotak.append([Rect2(r.position + geser, r.size), func() -> void: _ganti(i - hal)])
		x += w + 14.0
	Cetak.lembar(self, LEMBAR, Cetak.kertas(), 40, Vector2(8, 10))
	match hal:
		Hal.TAHU:
			_gambar_tahu()
		Hal.HP:
			_gambar_hp(geser)
		Hal.KERTAS:
			_gambar_kertas(geser)
		Hal.ORANG:
			_gambar_orang(geser)
		Hal.TEMPAT:
			_gambar_tempat()
	_gambar_alat()
	_tombol(Vector2(1730, 126), Settings.nama_tombol("task_list"), Cerita.t("tas_tutup"), true)
	var pindah := "LB / RB" if Settings.pakai_gamepad else "%s / %s" % [Settings.nama_tombol("move_left"), Settings.nama_tombol("move_right")]
	_tombol(Vector2(1730, 1024), pindah, Cerita.t("tas_pindah"), true)
	draw_set_transform(Vector2.ZERO)


## Nama tombol di atas kertas kecil, lalu keterangannya. kanan: rata kanan di p.
func _tombol(p: Vector2, kunci: String, teks: String, kanan: bool, gelap: bool = false) -> void:
	var wk := maxf(Cetak.lebar_teks(Cetak.TEBAL, kunci, 22) + 20.0, 38.0)
	var wt := Cetak.lebar_teks(Cetak.TEKS, teks, 26)
	var x := p.x - (wk + 14.0 + wt) if kanan else p.x
	Cetak.isi(self, Cetak.tepi(Rect2(x, p.y - 28.0, wk, 36), 7, 1.6), Cetak.tinta() if gelap else Cetak.kertas())
	Cetak.tulis(self, Cetak.TEBAL, Vector2(x, p.y - 2.0), kunci, 22, Cetak.kertas() if gelap else Cetak.tinta(), HORIZONTAL_ALIGNMENT_CENTER, wk)
	Cetak.tulis(self, Cetak.TEKS, Vector2(x + wk + 14.0, p.y), teks, 26, Cetak.tinta() if gelap else Cetak.terang(0.85))


func _ketupat(c: Vector2, t: float, warna: Color) -> void:
	Cetak.isi(self, PackedVector2Array([c + Vector2(0, -t), c + Vector2(t * 0.9, 0), c + Vector2(0, t), c + Vector2(-t * 0.9, 0)]), warna)


## Satu paragraf; mengembalikan tingginya.
func _alinea(p: Vector2, teks: String, u: int, lebar: float, warna: Color, huruf: Font = Cetak.TEKS) -> float:
	draw_multiline_string(huruf, p + Vector2(0, huruf.get_ascent(u)), teks, HORIZONTAL_ALIGNMENT_LEFT, lebar, u, -1, warna)
	return _tinggi(teks, u, lebar, huruf)


static func _tinggi(teks: String, u: int, lebar: float, huruf: Font = Cetak.TEKS) -> float:
	return huruf.get_multiline_string_size(teks, HORIZONTAL_ALIGNMENT_LEFT, lebar, u).y


# ===================== YANG KUTAHU =====================
## Tujuan sekarang di atas, lalu pertanyaan-pertanyaan pemain dan jawabannya sejauh ini, dua kolom.
func _gambar_tahu() -> void:
	var tinta := Cetak.tinta()
	var x := LEMBAR.position.x + 60.0
	var y := LEMBAR.position.y + 34.0
	var kini := Alur.kalimat(Alur.tujuan())
	if kini != "":
		Cetak.tulis(self, Cetak.TEBAL, Vector2(x, y + 24.0), Cerita.t("tas_sekarang"), 28, Cetak.MERAH)
		var kiri := maxf(Cetak.lebar_teks(Cetak.TEBAL, Cerita.t("tas_sekarang"), 28) + 28.0, 130.0)
		y += _alinea(Vector2(x + kiri, y - 6.0), kini, 32, 1420.0 - kiri, tinta) + 4.0
		if Jelajah.ini.punya("jam_tangan"):
			var acara: String = Jelajah.ini.mandor.acara()["id"]
			var kunci := "s_" + ("lampu" if acara == "gantung" else acara)
			if Cerita.T.has(kunci):
				y += _alinea(Vector2(x + kiri, y), Cerita.t("tas_jam") % Cerita.t(kunci), 26, 1420.0 - kiri, Color(tinta, 0.72)) + 6.0
		y += 12.0
		Cetak.gores(self, Vector2(x, y), Vector2(LEMBAR.end.x - 60.0, y + 2.0), 3.0, Color(tinta, 0.4))
		y += 22.0
	var semua := Alur.yang_kutahu()
	var ruang := LEMBAR.end.y - 30.0 - y
	var u := 28
	while u > 20 and not _muat(semua, u, ruang):
		u -= 1
	var kolom := 0
	var ty := y
	for q: Array in semua:
		var h := _tinggi_jawab(q, u)
		if ty > y and ty + h > y + ruang and kolom == 0:
			kolom = 1
			ty = y
		var kx := x + kolom * 730.0
		ty += _alinea(Vector2(kx, ty), q[0], u + 4, 690.0, tinta, Cetak.TEBAL) + 2.0
		ty += _alinea(Vector2(kx, ty), q[1], u, 690.0, Color(tinta, 0.86)) + 20.0


func _tinggi_jawab(q: Array, u: int) -> float:
	return _tinggi(q[0], u + 4, 690.0, Cetak.TEBAL) + _tinggi(q[1], u, 690.0) + 22.0


func _muat(semua: Array, u: int, ruang: float) -> bool:
	var kolom := 0
	var y := 0.0
	for q: Array in semua:
		var h := _tinggi_jawab(q, u)
		if y > 0.0 and y + h > ruang:
			kolom += 1
			y = 0.0
		y += h
	return kolom < 2


# ===================== HP =====================
## Semua yang tertulis di layar, dari atas ke bawah: ["nama", siapa] atau [pengirim, teks].
func _isi_sms() -> Array:
	var a := []
	var dari := ""
	for t: String in Hp.yang_ada():
		var judul := Hp.judul(t)
		if judul != dari:
			a.append(["nama", judul])
			dari = judul
		else:
			a.append(["jeda", ""])
		a.append_array(Hp.percakapan(t)["baris"])
	return a


func _tahap_terbuka() -> String:
	for t: String in Hp.yang_ada():
		if not Hp.selesai(t):
			return t
	return ""


func _pilihan_sms() -> Array:
	var t := _tahap_terbuka()
	return Hp.percakapan(t)["tanya"] if t != "" and _tampil < 0 and Hp.ada_sinyal() else []


func _balas(i: int) -> void:
	var semua := _pilihan_sms()
	if i >= semua.size():
		return
	_tampil = _isi_sms().size()
	Hp.jawab(_tahap_terbuka(), semua[i][2])
	_tunggu_sms = 0.05
	_gulir = 0
	pilih = 0


func _baris_berikutnya() -> void:
	var semua := _isi_sms()
	if _tampil >= semua.size():
		_selesaikan_sms()
		queue_redraw()
		return
	Bunyi.ui("tik_1" if semua[_tampil][0] == "a" else "sms", -10.0)
	_tampil += 1
	_tunggu_sms = 0.9
	if _tampil < semua.size():
		_tunggu_sms = 0.8 if semua[_tampil][0] == "a" else clampf(str(semua[_tampil][1]).length() * 0.022, 0.9, 2.6)
	queue_redraw()


## Kabar dari percakapan yang sudah selesai masuk ke catatan pemain.
func _selesaikan_sms() -> void:
	_tampil = -1
	if Hp.selesai("kenal"):
		Alur.catat("ratna")


func _gambar_hp(geser: Vector2) -> void:
	var tinta := Cetak.tinta()
	var semua := _isi_sms()
	if _tampil >= 0:
		semua = semua.slice(0, _tampil)
	var kiri := LEMBAR.position.x + 60.0
	var lebar := 980.0
	var atas := LEMBAR.position.y + 26.0
	var bawah := LEMBAR.end.y - 26.0
	_gambar_pesawat(Vector2(LEMBAR.end.x - 214.0, LEMBAR.position.y + 246.0))
	if semua.is_empty():
		_alinea(Vector2(kiri, atas + 10.0), Cerita.t("hp_kosong"), 30, lebar, Color(tinta, 0.6))
		return
	# pilihan jawabannya di bawah, rata kanan seperti pesan sendiri
	var pilihan := _pilihan_sms()
	for i in range(pilihan.size() - 1, -1, -1):
		var teks: String = pilihan[i][1 if Loc.lang == "id" else 0]
		var w := minf(Cetak.lebar_teks(Cetak.TEKS, teks, 27), 640.0) + 44.0
		var h := _tinggi(teks, 27, 642.0) + 20.0
		bawah -= h
		var r := Rect2(kiri + lebar - w, bawah, w, h)
		Cetak.papan(self, r, Cetak.MERAH if i == pilih else tinta.lerp(Cetak.kertas(), 0.72), 31 + i, 2.0, 0.0)
		_alinea(r.position + Vector2(22, 9), teks, 27, 642.0, Cetak.terang() if i == pilih else tinta)
		_kotak.append([Rect2(r.position + geser, r.size), func() -> void: _balas(i)])
		bawah -= 10.0
	if not pilihan.is_empty():
		Cetak.tulis(self, Cetak.TEKS, Vector2(kiri, bawah + 36.0), Cerita.t("hp_balas"), 26, Color(tinta, 0.62))
		bawah -= 10.0
	# dari pesan terakhir ke atas, sampai kertasnya penuh
	_gulir = clampi(_gulir, 0, maxi(semua.size() - 3, 0))
	var y := bawah
	var ukuran := []
	for i in range(semua.size() - 1 - _gulir, -1, -1):
		var h: float = {"nama": 56.0, "jeda": 14.0}.get(semua[i][0], _tinggi(semua[i][1], 27, 662.0) + 20.0)
		if y - h < atas:
			Cetak.panah(self, Vector2(kiri + lebar + 26.0, atas + 22.0), 26.0, 0.0, tinta)
			break
		y -= h
		ukuran.append([i, y, h])
		y -= 10.0
	if _gulir > 0:
		Cetak.panah(self, Vector2(kiri + lebar + 26.0, bawah - 18.0), 26.0, PI, tinta)
	var naik := maxf(y - atas, 0.0) + 10.0 if ukuran.size() == semua.size() else 0.0      # masih muat semua: mulai dari atas
	for d: Array in ukuran:
		var b: Array = semua[d[0]]
		var ty: float = d[1] - naik
		if b[0] == "nama":
			Cetak.tulis(self, Cetak.TEBAL, Vector2(kiri, ty + 40.0), b[1], 32, tinta)
			var w := Cetak.lebar_teks(Cetak.TEBAL, b[1], 32) + 20.0
			Cetak.gores(self, Vector2(kiri + w, ty + 31.0), Vector2(kiri + lebar, ty + 32.0), 2.6, Color(tinta, 0.3))
			continue
		if b[0] == "jeda":
			Cetak.gores(self, Vector2(kiri + 14.0, ty + 7.0), Vector2(kiri + lebar, ty + 8.0), 2.2, Color(tinta, 0.22))
			continue
		var saya: bool = b[0] == "a"
		var w := minf(Cetak.lebar_teks(Cetak.TEKS, b[1], 27), 660.0) + 44.0
		var r := Rect2(kiri + lebar - w if saya else kiri, ty, w, d[2])
		Cetak.papan(self, r, tinta.lerp(Cetak.kertas(), 0.80) if saya else tinta, 50 + int(d[0]), 2.0, 0.0)
		_alinea(r.position + Vector2(22, 9), b[1], 27, 662.0, tinta if saya else Cetak.terang())


## HP batangan di sebelah percakapannya: garis sinyalnya, dan di mana sinyal itu ada.
func _gambar_pesawat(c: Vector2) -> void:
	var tinta := Cetak.tinta()
	var kertas := Cetak.kertas()
	var sinyal := Hp.ada_sinyal()
	Cetak.papan(self, Rect2(c.x - 94, c.y - 206, 188, 412), tinta, 5, 3.0, 0.2)
	Cetak.isi(self, Cetak.tepi(Rect2(c.x + 54, c.y - 236, 18, 40), 3, 1.2), tinta)
	var layar := Rect2(c.x - 74, c.y - 162, 148, 132)
	Cetak.isi(self, Cetak.tepi(layar, 8, 1.4), Color("#a9bb8f").lerp(kertas, 0.25))
	for i in 4:
		var x := layar.position.x + 14.0 + i * 13.0
		var h := 8.0 + i * 7.0
		if sinyal:
			Cetak.isi(self, Cetak.tepi(Rect2(x, layar.position.y + 44.0 - h, 9, h), i, 0.6), tinta)
		else:
			Cetak.gores(self, Vector2(x + 1, layar.position.y + 43.0), Vector2(x + 8, layar.position.y + 43.0), 2.6, Color(tinta, 0.6))
	Cetak.isi(self, Cetak.tepi(Rect2(layar.end.x - 42, layar.position.y + 18, 26, 26), 9, 0.8), tinta)
	draw_multiline_string(Cetak.TEKS, layar.position + Vector2(8, 82), Cerita.t("hp_ada" if sinyal else "hp_tidak_ada"), HORIZONTAL_ALIGNMENT_CENTER, layar.size.x - 16.0, 22, -1, tinta)
	for b in 4:
		for k in 3:
			Cetak.isi(self, Cetak.tepi(Rect2(c.x - 70 + k * 50, c.y + 26 + b * 40, 40, 26), b * 3 + k, 1.4), tinta.lerp(kertas, 0.30))
	Cetak.isi(self, Cetak.tepi(Rect2(c.x - 30, c.y - 16, 60, 26), 44, 1.4), tinta.lerp(kertas, 0.42))
	if not sinyal and _tahap_terbuka() != "" or Hp.yang_ada().is_empty():
		_alinea(Vector2(c.x - 180.0, c.y + 246.0), Cerita.t("hp_sinyal"), 25, 372.0, Color(tinta, 0.8))


# ===================== KERTAS =====================
func _gambar_kertas(geser: Vector2) -> void:
	var ada := _kertas_ada()
	var tinta := Cetak.tinta()
	_gulir = clampi(_gulir, maxi(pilih - BARIS_KERTAS + 1, 0), pilih)
	var y := LEMBAR.position.y + 42.0
	for i in range(_gulir, mini(_gulir + BARIS_KERTAS, ada.size())):
		var r := Rect2(LEMBAR.position.x + 40.0, y, 470, 43)
		if i == pilih:
			Cetak.papan(self, r, tinta, 60 + i, 2.0, 0.0)
		Cetak.tulis(self, Cetak.TEKS, r.position + Vector2(18, 31), Cerita.t("j_" + ada[i]), 28, Cetak.kertas() if i == pilih else tinta)
		_kotak.append([Rect2(r.position + geser, r.size), func() -> void:
			if pilih == i:
				_pilih_ini()
			pilih = i
			queue_redraw()])
		y += 45.0
	if _gulir > 0:
		Cetak.panah(self, Vector2(LEMBAR.position.x + 275.0, LEMBAR.position.y + 24.0), 24.0, 0.0, tinta)
	if _gulir + BARIS_KERTAS < ada.size():
		Cetak.panah(self, Vector2(LEMBAR.position.x + 275.0, LEMBAR.end.y - 30.0), 24.0, PI, tinta)
	Cetak.gores(self, Vector2(LEMBAR.position.x + 546, LEMBAR.position.y + 36), Vector2(LEMBAR.position.x + 542, LEMBAR.end.y - 40), 3.0, Color(tinta, 0.4))
	if ada.is_empty():
		return
	var teks := Cerita.isi(ada[clampi(pilih, 0, ada.size() - 1)]).replace("\n~\n", "\n")
	var u := 28
	while u > 18 and _tinggi(teks, u, 900.0) > LEMBAR.size.y - 84.0:
		u -= 1
	_alinea(LEMBAR.position + Vector2(590, 44), teks, u, 900.0, tinta)


# ===================== REGU MALAM =====================
func _gambar_orang(geser: Vector2) -> void:
	var tinta := Cetak.tinta()
	var data := Jelajah.ini.data
	for i in 14:
		var orang := Cerita.ORANG[i]
		var kenal := _kenal(orang)
		var r := Rect2(LEMBAR.position.x + 44.0 + (i % 7) * 209.0, LEMBAR.position.y + 34.0 + (i / 7) * 130.0, 196, 116)
		if i == pilih:
			Cetak.papan(self, r.grow(6.0), Cetak.MERAH, 80 + i, 2.4, 0.0)
		Cetak.papan(self, r, tinta if kenal else tinta.lerp(Cetak.kertas(), 0.72), 81 + i, 2.4, 0.0)
		var c := r.position + Vector2(98, 52)
		if kenal:
			# pelita yang menyala untuk setiap orang yang sudah dikenal
			Cetak.sinar(self, c + Vector2(0, -20), 12.0, 32.0, 14, Cetak.KUNING, i + 3)
			Cetak.isi(self, PackedVector2Array([c + Vector2(0, -34), c + Vector2(6, -18), c + Vector2(0, -10), c + Vector2(-6, -18)]), Cetak.terang())
			Cetak.isi(self, PackedVector2Array([c + Vector2(-11, -7), c + Vector2(11, -7), c + Vector2(14, 10), c + Vector2(-14, 10)]), Cetak.terang(0.8))
			Cetak.tulis(self, Cetak.TEBAL, Vector2(r.position.x, r.end.y - 16.0), Cerita.t("n_" + orang), 32, Cetak.terang(), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
		else:
			Cetak.isi(self, PackedVector2Array([c + Vector2(-11, -7), c + Vector2(11, -7), c + Vector2(14, 10), c + Vector2(-14, 10)]), Color(tinta, 0.42))
		_kotak.append([Rect2(r.position + geser, r.size), func() -> void:
			if pilih == i:
				_pilih_ini()
			pilih = i
			queue_redraw()])
	var o := Cerita.ORANG[pilih]
	var x := LEMBAR.position.x + 60.0
	var y := LEMBAR.position.y + 318.0
	if not _kenal(o):
		_alinea(Vector2(x, y), Cerita.t("tas_belum"), 30, 1400.0, Color(tinta, 0.55))
		return
	# kiri: barangnya. kanan: yang diceritakan mandor waktu makan, dan surat dari rumahnya.
	Cetak.tulis(self, Cetak.TEBAL, Vector2(x, y + 30.0), Cerita.t("n_" + o), 44, tinta)
	y += 58.0
	var ky := y
	if data["milik"].has(o):
		Cetak.tulis(self, Cetak.TEBAL, Vector2(x, y + 22.0), Cerita.besar(Cerita.t("b_" + o)), 27, Color(tinta, 0.62))
		_alinea(Vector2(x, y + 34.0), Cerita.isi("m_" + o), 28, 660.0, tinta)
	var kx := x + (730.0 if data["milik"].has(o) else 0.0)
	if data["meja"].has(o):
		Cetak.tulis(self, Cetak.TEBAL, Vector2(kx, ky + 22.0), Cerita.t("tas_meja"), 27, Color(tinta, 0.62))
		var kata := PackedStringArray()
		for b: Array in Naskah.GUMAM["makan_" + o]:
			kata.append(Naskah.kalimat(b))
		var teks := "\u201c%s\u201d" % " ".join(kata)
		var u := 27
		while u > 20 and _tinggi(teks, u, 690.0) > LEMBAR.end.y - 72.0 - ky - 34.0:
			u -= 1
		_alinea(Vector2(kx, ky + 34.0), teks, u, 690.0, tinta)
	if data["balasan"].has(o):
		_tombol(Vector2(x, LEMBAR.end.y - 34.0), Settings.nama_tombol("harvest"), Cerita.t("tas_surat"), false, true)


# ===================== PETA DAN CATATAN TEMPAT =====================
func _gambar_tempat() -> void:
	var tinta := Cetak.tinta()
	var b := Halaman.BATAS
	var skala := (LEMBAR.size.y - 44.0) / b.size.y
	var asal := LEMBAR.position + Vector2(22.0, 22.0)
	_gambar_peta(asal, skala)
	var x := asal.x + b.size.x * skala + 44.0
	var lebar := LEMBAR.end.x - 40.0 - x
	var semua := _catatan()
	var y := LEMBAR.position.y + 34.0
	if semua.is_empty():
		_alinea(Vector2(x, y), Cerita.t("tas_kosong"), 29, lebar, Color(tinta, 0.6))
	_gulir = clampi(_gulir, 0, maxi(semua.size() - 5, 0))
	if _gulir > 0:
		Cetak.panah(self, Vector2(LEMBAR.end.x - 26.0, LEMBAR.position.y + 26.0), 24.0, 0.0, tinta)
	for i in range(_gulir, semua.size()):
		var beres: bool = semua[i][1]
		var teks := Cerita.amatan(semua[i][0])
		var h := _tinggi(teks, 27, lebar - 44.0)
		if y + h > LEMBAR.end.y - 26.0:
			Cetak.panah(self, Vector2(LEMBAR.end.x - 26.0, LEMBAR.end.y - 30.0), 24.0, PI, tinta)
			break
		var warna := Color(tinta, 0.42 if beres else 1.0)
		var c := Vector2(x + 14.0, y + 19.0)
		if beres:
			Cetak.gores(self, c + Vector2(-11, 0), c + Vector2(-3, 10), 5.5, warna)
			Cetak.gores(self, c + Vector2(-4, 10), c + Vector2(13, -12), 5.5, warna)
		else:
			_ketupat(c, 9.0, Cetak.MERAH)
		_alinea(Vector2(x + 44.0, y), teks, 27, lebar - 44.0, warna)
		y += h + 17.0


## Lereng, kali, dan jalannya selalu ada; bangunan muncul setelah didatangi, atau semuanya setelah
## dilihat dari menara air.
func _gambar_peta(asal: Vector2, skala: float) -> void:
	var tinta := Cetak.tinta()
	var kertas := Cetak.kertas()
	var data: Dictionary = Jelajah.ini.data["peta"]
	var semua: bool = data.has("semua")
	var b := Halaman.BATAS
	var ke := func(p: Vector2) -> Vector2: return asal + (p - b.position) * skala
	var kotak := Rect2(asal, b.size * skala)
	Cetak.isi(self, Cetak.tepi(kotak, 9, 2.2), tinta.lerp(kertas, 0.84))
	Cetak.mulai(self)
	# lereng: guratan searah turunnya, makin terjal makin panjang
	var lereng := Color(tinta, 0.26)
	var z := b.position.y + 3.0
	var baris := 0
	while z < b.end.y - 2.0:
		var x := b.position.x + 3.0 + (1.8 if baris % 2 else 0.0)
		while x < b.end.x - 2.0:
			var turun := Vector2(Medan.tinggi(x - 1.0, z) - Medan.tinggi(x + 1.0, z), Medan.tinggi(x, z - 1.0) - Medan.tinggi(x, z + 1.0)) * 0.5
			var t := minf(turun.length(), 0.62)
			if t > 0.09:
				var q: Vector2 = ke.call(Vector2(x, z))
				var d := turun.normalized() * (3.0 + t * 13.0)
				Cetak.gores(self, q - d * 0.5, q + d * 0.5, 1.6 + t * 3.0, lereng)
			x += 3.6
		z += 3.6
		baris += 1
	# kali dan kolam
	var air := kertas.lerp(tinta.lerp(Color("#3d6672"), 0.7), 0.8)
	var kali := PackedVector2Array()
	for i in Medan.KALI.size() - 1:
		for q in _di_dalam(Medan.KALI[i], Medan.KALI[i + 1], b.grow(-1.0)):
			kali.append(ke.call(q))
	_pita(kali, 13.0, air)
	for k: Vector3 in Medan.KOLAM:
		var bulat := PackedVector2Array()
		for i in 12:
			bulat.append((ke.call(Vector2(k.x, k.y)) as Vector2) + Vector2.from_angle(TAU * i / 12.0) * k.z * skala)
		Cetak.isi(self, bulat, air)
	# jalan besar, jalan naik, rel, dan setapaknya
	var tanah := tinta.lerp(kertas, 0.42)
	_pita(PackedVector2Array([ke.call(Vector2(b.position.x + 0.6, Medan.JALAN_BESAR)), ke.call(Vector2(b.end.x - 0.6, Medan.JALAN_BESAR))]), 24.0, tanah, false)
	var jalan := Halaman.setapak()
	for n in range(jalan.size() - 1, -1, -1):
		if n > 0 and not semua:
			continue
		var g := PackedVector2Array()
		for q: Vector2 in jalan[n][0]:
			g.append(ke.call(q))
		_pita(g, 15.0 if n == 0 else 5.0, tanah)
	if semua or data.has("pabrik"):
		for s: float in [-0.7, 0.7]:
			_pita(PackedVector2Array([ke.call(Vector2(Medan.REL_ATAS.x + s, Medan.REL_ATAS.z)), ke.call(Vector2(Medan.REL_BAWAH.x + s, Medan.REL_BAWAH.z))]), 1.8, tinta, false)
	Cetak.selesai()
	for t: String in Halaman.TEMPAT:
		if not data.has(t) and not semua:
			continue
		var u: Vector2 = Halaman.UKURAN_PETA[t]
		u = u.max(Vector2(4.6, 4.6)) * skala
		var c: Vector2 = ke.call(Halaman.TEMPAT[t])
		var lapang: bool = t in ["lapangan", "garapan", "makam"]
		Cetak.isi(self, Cetak.tepi(Rect2(c - u * 0.5, u), hash(t) % 90, 1.6), Cetak.MERAH.darkened(0.25) if t == "rumah" else (tinta.lerp(kertas, 0.62) if lapang else tinta))
		var nama := Cerita.t("l_" + t)
		var w := Cetak.lebar_teks(Cetak.TEKS, nama, 21)
		var sinyal: bool = t in Hp.BERSINYAL and not Hp.yang_ada().is_empty()
		var wl := w + (26.0 if sinyal else 0.0)
		var px := clampf(c.x - wl * 0.5, kotak.position.x + 8.0, kotak.end.x - wl - 8.0)
		var py := c.y + u.y * 0.5 + 24.0
		if lapang:
			py = c.y + 7.0
		elif py > kotak.end.y - 8.0:
			py = c.y - u.y * 0.5 - 9.0
		Cetak.isi(self, Cetak.tepi(Rect2(px - 6.0, py - 19.0, wl + 12.0, 26.0), 4, 1.2), Color(kertas, 0.94))
		Cetak.tulis(self, Cetak.TEKS, Vector2(px, py), nama, 21, tinta)
		if sinyal:
			for i in 3:
				var h := 5.0 + i * 5.0
				draw_rect(Rect2(px + w + 8.0 + i * 6.0, py - h, 4, h), Cetak.MERAH)
	# pemain, utara di atas
	var p := Jelajah.ini.badan.global_position
	var m: Vector2 = ke.call(Vector2(p.x, p.z).clamp(b.position, b.end))
	Cetak.panah(self, m, 40.0, -Jelajah.ini.pemain.yaw, kertas)
	Cetak.panah(self, m, 30.0, -Jelajah.ini.pemain.yaw, Cetak.MERAH)
	var utara := kotak.position + Vector2(24.0, 30.0)
	Cetak.panah(self, utara, 24.0, 0.0, tinta)
	Cetak.tulis(self, Cetak.TEBAL, utara + Vector2(16.0, 10.0), "U" if Loc.lang == "id" else "N", 26, tinta)
	if not semua:
		var teks := Cerita.t("tas_peta_belum")
		var h := _tinggi(teks, 20, kotak.size.x - 40.0)
		Cetak.isi(self, Cetak.tepi(Rect2(kotak.position.x + 12.0, kotak.end.y - h - 18.0, kotak.size.x - 24.0, h + 10.0), 6, 1.2), Color(kertas, 0.94))
		_alinea(Vector2(kotak.position.x + 20.0, kotak.end.y - h - 14.0), teks, 20, kotak.size.x - 40.0, Color(tinta, 0.8))


## Garis selebar w yang sambungannya bulat.
func _pita(g: PackedVector2Array, w: float, warna: Color, bulat: bool = true) -> void:
	for i in g.size():
		if i > 0 and g[i].distance_to(g[i - 1]) > 0.1:
			var s := (g[i] - g[i - 1]).normalized().orthogonal() * w * 0.5
			Cetak.isi(self, PackedVector2Array([g[i - 1] + s, g[i] + s, g[i] - s, g[i - 1] - s]), warna)
		if bulat:
			var t := PackedVector2Array()
			for k in 10:
				t.append(g[i] + Vector2.from_angle(TAU * k / 10.0) * w * 0.5)
			Cetak.isi(self, t, warna)


## Bagian ruas p0..p1 yang ada di dalam kotak, atau kosong.
static func _di_dalam(p0: Vector2, p1: Vector2, k: Rect2) -> PackedVector2Array:
	var a := 0.0
	var z := 1.0
	var d := p1 - p0
	for s: Array in [[-d.x, p0.x - k.position.x], [d.x, k.end.x - p0.x], [-d.y, p0.y - k.position.y], [d.y, k.end.y - p0.y]]:
		if is_zero_approx(s[0]):
			if s[1] < 0.0:
				return PackedVector2Array()
			continue
		var t: float = s[1] / s[0]
		if s[0] < 0.0:
			a = maxf(a, t)
		else:
			z = minf(z, t)
	return PackedVector2Array([p0 + d * a, p0 + d * z]) if a < z else PackedVector2Array()


# ===================== ISI TAS =====================
func _gambar_alat() -> void:
	var x := LEMBAR.position.x
	var y := 896.0
	Cetak.tulis(self, Cetak.TEKS, Vector2(x, y + 2.0), Cerita.t("tas_alat"), 26, Cetak.terang(0.7))
	var ada: Array[String] = []
	for a in Cerita.ALAT:
		if Jelajah.ini.punya(a):
			ada.append(a)
	var jarak := minf(150.0, 1240.0 / maxi(ada.size(), 1))
	var i := 0
	for a in ada:
		var r := Rect2(x + i * jarak, y + 18.0, 76, 76)
		var dasar := Cetak.tinta().lerp(Cetak.kertas(), 0.16)
		Cetak.papan(self, r, dasar, 90 + i, 2.2, 0.0)
		AlatJelajah.ikon(self, a, r.get_center(), 58.0, Cetak.terang(), dasar)
		var nama := Cerita.t("alat_" + a)
		var u := 20
		while u > 13 and Cetak.lebar_teks(Cetak.TEKS, nama, u) > jarak - 10.0:
			u -= 1
		Cetak.tulis(self, Cetak.TEKS, Vector2(r.get_center().x - jarak * 0.5, r.end.y + 28.0), nama, u, Cetak.terang(0.85), HORIZONTAL_ALIGNMENT_CENTER, jarak)
		i += 1
