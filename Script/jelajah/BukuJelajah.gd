class_name BukuJelajah
extends Control
## Tas pemain (Tab): catatannya sendiri, kertas yang ditemukan, empat belas orang regu malam, dan
## peta yang terisi oleh tempat yang sudah didatangi. Tidak ada daftar tugas: catatan hanya berisi
## yang pernah dilihat pemain dan belum bisa dibuka.

signal ditutup
signal minta_baca(isi: String)
signal minta_milik(isi: String)

enum Hal { CATATAN, KERTAS, ORANG, PETA }
const JUDUL := ["tas_catatan", "tas_kertas", "tas_orang", "tas_peta"]
const LEMBAR := Rect2(190, 158, 1540, 690)

var hal: Hal = Hal.CATATAN
var pilih := 0

var _umur := 0.0
var _kotak: Array = []                 # [Rect2, aksi: Callable] yang bisa diklik
var _gulir := 0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)


func buka(halaman: Hal = hal) -> void:
	hal = halaman
	pilih = clampi(pilih, 0, maxi(_banyak() - 1, 0))
	_umur = 0.0
	visible = true
	Bunyi.ui("kertas", -6.0, 0.9)
	queue_redraw()


func tutup() -> void:
	if not visible:
		return
	visible = false
	Bunyi.ui("kertas", -10.0, 1.2)
	ditutup.emit()


func _process(delta: float) -> void:
	if visible:
		_umur += delta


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
		Hal.KERTAS:
			return _kertas_ada().size()
		Hal.ORANG:
			return 14
	return 0


# ===================== MASUKAN =====================
func _input(event: InputEvent) -> void:
	if not visible or _umur < 0.12:
		return
	var pakai := true
	if event.is_action_pressed("task_list") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		tutup()
	elif event.is_action_pressed("tool_prev") and event is InputEventKey or event.is_action_pressed("move_left") or event.is_action_pressed("ui_left") and hal != Hal.ORANG:
		_ganti(-1)
	elif event.is_action_pressed("move_right") or event.is_action_pressed("ui_right") and hal != Hal.ORANG:
		_ganti(1)
	elif event.is_action_pressed("ui_left"):
		_geser(-1)
	elif event.is_action_pressed("ui_right"):
		_geser(1)
	elif event.is_action_pressed("move_forward") or event.is_action_pressed("ui_up"):
		_geser(-7 if hal == Hal.ORANG else -1)
	elif event.is_action_pressed("move_back") or event.is_action_pressed("ui_down"):
		_geser(7 if hal == Hal.ORANG else 1)
	elif event.is_action_pressed("harvest") or event.is_action_pressed("ui_accept"):
		_pilih_ini()
	elif event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_klik(_ke_lokal((event as InputEventMouseButton).position))
	elif event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_geser(-1 if (event as InputEventMouseButton).button_index == MOUSE_BUTTON_WHEEL_UP else 1)
	else:
		pakai = false
	if pakai:
		get_viewport().set_input_as_handled()


func _ke_lokal(p: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * p


func _ganti(n: int) -> void:
	hal = posmod(hal + n, 4) as Hal
	pilih = 0
	_gulir = 0
	Bunyi.ui("kertas", -9.0, 1.1)
	queue_redraw()


func _geser(n: int) -> void:
	if hal == Hal.CATATAN:
		_gulir = maxi(_gulir + n, 0)
	var m := _banyak()
	if m > 0:
		pilih = clampi(pilih + n, 0, m - 1)
	queue_redraw()


func _pilih_ini() -> void:
	match hal:
		Hal.KERTAS:
			var a := _kertas_ada()
			if pilih < a.size():
				minta_baca.emit(a[pilih])
		Hal.ORANG:
			if Jelajah.ini.data["milik"].has(Cerita.ORANG[pilih]):
				minta_milik.emit(Cerita.ORANG[pilih])


func _klik(p: Vector2) -> void:
	for k: Array in _kotak:
		if (k[0] as Rect2).has_point(p):
			(k[1] as Callable).call()
			return


# ===================== GAMBAR =====================
func _draw() -> void:
	_kotak.clear()
	draw_rect(Rect2(Vector2.ZERO, size), Cetak.tinta(0.93))
	draw_set_transform(Vector2((size.x - 1920.0) * 0.5, (size.y - 1080.0) * 0.5))
	var geser := Vector2((size.x - 1920.0) * 0.5, (size.y - 1080.0) * 0.5)
	# empat halaman
	var x := LEMBAR.position.x
	for i in 4:
		var teks := Cerita.t(JUDUL[i])
		var w := Cetak.lebar_teks(Cetak.TEBAL, teks, 44) + 48.0
		var r := Rect2(x, 78, w, 66)
		if i == hal:
			Cetak.papan(self, Rect2(r.position, r.size + Vector2(0, 26)), Cetak.kertas(), 21 + i, 2.4, 0.0)
		Cetak.tulis(self, Cetak.TEBAL, Vector2(x + 24.0, 126), teks, 44, Cetak.tinta() if i == hal else Cetak.terang(0.62))
		_kotak.append([Rect2(r.position + geser, r.size), func() -> void: _ganti(i - hal)])
		x += w + 14.0
	Cetak.lembar(self, LEMBAR, Cetak.kertas(), 40, Vector2(8, 10))
	match hal:
		Hal.CATATAN:
			_gambar_catatan()
		Hal.KERTAS:
			_gambar_kertas(geser)
		Hal.ORANG:
			_gambar_orang(geser)
		Hal.PETA:
			_gambar_peta()
	_gambar_alat()
	_tombol(Vector2(1730, 126), Settings.nama_tombol("task_list"), Cerita.t("tas_tutup"), true)
	_tombol(Vector2(1730, 1024), "%s / %s" % [Settings.nama_tombol("move_left"), Settings.nama_tombol("move_right")], Cerita.t("tas_pindah"), true)
	draw_set_transform(Vector2.ZERO)


## Nama tombol di atas kertas kecil, lalu keterangannya. kanan: rata kanan di p.
func _tombol(p: Vector2, kunci: String, teks: String, kanan: bool) -> void:
	var wk := maxf(Cetak.lebar_teks(Cetak.TEBAL, kunci, 22) + 20.0, 38.0)
	var wt := Cetak.lebar_teks(Cetak.TEKS, teks, 26)
	var x := p.x - (wk + 14.0 + wt) if kanan else p.x
	Cetak.isi(self, Cetak.tepi(Rect2(x, p.y - 28.0, wk, 36), 7, 1.6), Cetak.kertas())
	Cetak.tulis(self, Cetak.TEBAL, Vector2(x, p.y - 2.0), kunci, 22, Cetak.tinta(), HORIZONTAL_ALIGNMENT_CENTER, wk)
	Cetak.tulis(self, Cetak.TEKS, Vector2(x + wk + 14.0, p.y), teks, 26, Cetak.terang(0.85))


func _gambar_catatan() -> void:
	var semua := _catatan()
	var tinta := Cetak.tinta()
	if semua.is_empty():
		Cetak.tulis(self, Cetak.TEKS, LEMBAR.position + Vector2(64, 96), Cerita.t("tas_kosong"), 32, Color(tinta, 0.6))
		return
	_gulir = clampi(_gulir, 0, maxi(semua.size() - 6, 0))
	var y := LEMBAR.position.y + 44.0
	for i in range(_gulir, semua.size()):
		var k: String = semua[i][0]
		var beres: bool = semua[i][1]
		var teks := Cerita.amatan(k)
		var h := Cetak.TEKS.get_multiline_string_size(teks, HORIZONTAL_ALIGNMENT_LEFT, 1340.0, 30).y
		if y + h > LEMBAR.end.y - 34.0:
			Cetak.panah(self, Vector2(LEMBAR.end.x - 48.0, LEMBAR.end.y - 40.0), 26.0, PI, tinta)
			break
		var warna := Color(tinta, 0.42 if beres else 1.0)
		var c := Vector2(LEMBAR.position.x + 74.0, y + h * 0.5 if h < 50.0 else y + 21.0)
		if beres:
			Cetak.gores(self, c + Vector2(-12, 0), c + Vector2(-3, 11), 6.0, warna)
			Cetak.gores(self, c + Vector2(-4, 11), c + Vector2(15, -13), 6.0, warna)
		else:
			Cetak.isi(self, PackedVector2Array([c + Vector2(0, -9), c + Vector2(8, 0), c + Vector2(0, 9), c + Vector2(-8, 0)]), Cetak.MERAH)
		draw_multiline_string(Cetak.TEKS, Vector2(LEMBAR.position.x + 116.0, y + Cetak.TEKS.get_ascent(30)), teks, HORIZONTAL_ALIGNMENT_LEFT, 1340.0, 30, -1, warna)
		y += h + 22.0


func _gambar_kertas(geser: Vector2) -> void:
	var ada := _kertas_ada()
	var tinta := Cetak.tinta()
	var y := LEMBAR.position.y + 36.0
	for i in ada.size():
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
	Cetak.gores(self, Vector2(LEMBAR.position.x + 546, LEMBAR.position.y + 36), Vector2(LEMBAR.position.x + 542, LEMBAR.end.y - 40), 3.0, Color(tinta, 0.4))
	if ada.is_empty():
		return
	var teks := Cerita.isi(ada[clampi(pilih, 0, ada.size() - 1)]).replace("\n~\n", "\n")
	var u := 28
	while u > 20 and Cetak.TEKS.get_multiline_string_size(teks, HORIZONTAL_ALIGNMENT_LEFT, 900.0, u).y > LEMBAR.size.y - 84.0:
		u -= 1
	draw_multiline_string(Cetak.TEKS, LEMBAR.position + Vector2(590, 44.0 + Cetak.TEKS.get_ascent(u)), teks, HORIZONTAL_ALIGNMENT_LEFT, 900.0, u, -1, tinta)


func _gambar_orang(geser: Vector2) -> void:
	var tinta := Cetak.tinta()
	var milik: Dictionary = Jelajah.ini.data["milik"]
	for i in 14:
		var orang := Cerita.ORANG[i]
		var kenal: bool = milik.has(orang)
		var r := Rect2(LEMBAR.position.x + 44.0 + (i % 7) * 209.0, LEMBAR.position.y + 38.0 + (i / 7) * 204.0, 196, 186)
		if i == pilih:
			Cetak.papan(self, r.grow(7.0), Cetak.MERAH, 80 + i, 2.4, 0.0)
		Cetak.papan(self, r, tinta if kenal else tinta.lerp(Cetak.kertas(), 0.72), 81 + i, 2.4, 0.0)
		var c := r.get_center()
		if kenal:
			# pelita yang menyala untuk setiap orang yang sudah dikenal
			Cetak.sinar(self, c + Vector2(0, -34), 15.0, 42.0, 14, Cetak.KUNING, i + 3)
			Cetak.isi(self, PackedVector2Array([c + Vector2(0, -52), c + Vector2(7, -32), c + Vector2(0, -22), c + Vector2(-7, -32)]), Cetak.terang())
			Cetak.isi(self, PackedVector2Array([c + Vector2(-13, -18), c + Vector2(13, -18), c + Vector2(17, 2), c + Vector2(-17, 2)]), Cetak.terang(0.8))
			var nama := Cerita.t("n_" + orang)
			Cetak.tulis(self, Cetak.TEBAL, Vector2(r.position.x, r.position.y + 138), nama, 34, Cetak.terang(), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
			var b := Cerita.t("b_" + orang)
			var u := 20 if Cetak.lebar_teks(Cetak.TEKS, b, 20) < r.size.x - 14.0 else 16
			if Cetak.lebar_teks(Cetak.TEKS, b, u) > r.size.x - 10.0:
				u = 13
			Cetak.tulis(self, Cetak.TEKS, Vector2(r.position.x, r.position.y + 168), b, u, Cetak.terang(0.75), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
		else:
			Cetak.isi(self, PackedVector2Array([c + Vector2(-13, -18), c + Vector2(13, -18), c + Vector2(17, 2), c + Vector2(-17, 2)]), Color(tinta, 0.42))
		_kotak.append([Rect2(r.position + geser, r.size), func() -> void:
			if pilih == i:
				_pilih_ini()
			pilih = i
			queue_redraw()])
	var o := Cerita.ORANG[pilih]
	var teks := Cerita.isi("m_" + o) if milik.has(o) else Cerita.t("tas_belum")
	draw_multiline_string(Cetak.TEKS, Vector2(LEMBAR.position.x + 60.0, LEMBAR.position.y + 490.0), teks, HORIZONTAL_ALIGNMENT_LEFT, 1400.0, 30, -1, Color(tinta, 1.0 if milik.has(o) else 0.55))
	Cetak.tulis(self, Cetak.TEBAL, Vector2(LEMBAR.position.x, LEMBAR.end.y - 34.0), "%d / 14" % milik.size(), 40, Color(tinta, 0.7), HORIZONTAL_ALIGNMENT_RIGHT, LEMBAR.size.x - 46.0)


# ===================== PETA =====================
func _gambar_peta() -> void:
	var tinta := Cetak.tinta()
	var data: Dictionary = Jelajah.ini.data["peta"]
	var semua: bool = data.has("semua")
	var b := Halaman.BATAS
	var skala := (LEMBAR.size.y - 56.0) / b.size.y
	var asal := LEMBAR.position + Vector2(56.0, 28.0)
	var ke := func(p: Vector2) -> Vector2: return asal + (p - b.position) * skala
	var kotak := Rect2(asal, b.size * skala)
	Cetak.isi(self, Cetak.tepi(kotak, 9, 2.2), tinta.lerp(Cetak.kertas(), 0.80))
	# barisan sawit, dengan tempat terbuka di antaranya
	Cetak.mulai(self)
	var titik := Color(tinta, 0.30)
	var z := b.position.y + 5.0
	var baris := 0
	while z < b.end.y - 3.0:
		var x := b.position.x + 5.0 + (3.4 if baris % 2 else 0.0)
		while x < b.end.x - 3.0:
			var terbuka := absf(x + 2.0) < 4.0 or absf(z - 26.0) < 4.0
			for h in Halaman.HALAMAN:
				if h.grow(1.0).has_point(Vector2(x, z)):
					terbuka = true
			if not terbuka:
				var q: Vector2 = ke.call(Vector2(x, z))
				Cetak.gores(self, q + Vector2(-4, 1), q + Vector2(4, -1), 2.6, titik)
				Cetak.gores(self, q + Vector2(0, -4), q + Vector2(1, 4), 2.6, titik)
			x += 6.8
		z += 5.9
		baris += 1
	# jalan besar dan setapak
	Cetak.gores(self, ke.call(Vector2(b.position.x + 2, 26)), ke.call(Vector2(b.end.x - 2, 26)), 15.0, Color(tinta, 0.42))
	Cetak.gores(self, ke.call(Vector2(-2, 26)), ke.call(Vector2(-2, -31)), 13.0, Color(tinta, 0.42))
	if semua:
		for s: Array in Halaman.setapak():
			var g: PackedVector2Array = s[0]
			for i in g.size() - 1:
				Cetak.gores(self, ke.call(g[i]), ke.call(g[i + 1]), 5.0, Color(tinta, 0.45))
	Cetak.selesai()
	var kenal := 0
	for t: String in Halaman.TEMPAT:
		var pernah: bool = data.has(t)
		if pernah:
			kenal += 1
		if not pernah and not semua:
			continue
		var u: Vector2 = Halaman.UKURAN_PETA[t]
		u = u.max(Vector2(4.6, 4.6)) * skala
		var c: Vector2 = ke.call(Halaman.TEMPAT[t])
		Cetak.isi(self, Cetak.tepi(Rect2(c - u * 0.5, u), hash(t) % 90, 1.6), Cetak.MERAH.darkened(0.25) if t == "rumah" else tinta)
		var nama := Cerita.t("l_" + t)
		var w := Cetak.lebar_teks(Cetak.TEKS, nama, 22)
		var px := clampf(c.x - w * 0.5, kotak.position.x + 6.0, kotak.end.x - w - 6.0)
		var py := c.y + u.y * 0.5 + 25.0
		if py > kotak.end.y - 8.0:
			py = c.y - u.y * 0.5 - 9.0
		Cetak.isi(self, Cetak.tepi(Rect2(px - 6.0, py - 20.0, w + 12.0, 27.0), 4, 1.2), Color(Cetak.kertas(), 0.94))
		Cetak.tulis(self, Cetak.TEKS, Vector2(px, py), nama, 22, tinta)
	# pemain
	var p := Jelajah.ini.badan.global_position
	var m: Vector2 = ke.call(Vector2(p.x, p.z))
	Cetak.panah(self, m, 40.0, -Jelajah.ini.pemain.yaw, tinta)
	Cetak.panah(self, m, 28.0, -Jelajah.ini.pemain.yaw, Cetak.MERAH)
	# keterangan di sampingnya
	var kx := kotak.end.x + 60.0
	var ky := LEMBAR.position.y + 78.0
	Cetak.panah(self, Vector2(kx + 14.0, ky - 10.0), 30.0, 0.0, Cetak.MERAH)
	Cetak.tulis(self, Cetak.TEKS, Vector2(kx + 46.0, ky), Cerita.t("l_saya"), 30, tinta)
	Cetak.panah(self, Vector2(kx + 14.0, ky + 46.0), 24.0, 0.0, tinta)
	Cetak.tulis(self, Cetak.TEBAL, Vector2(kx + 46.0, ky + 56.0), "U" if Loc.lang == "id" else "N", 32, tinta)
	if not semua and kenal < 7:
		draw_multiline_string(Cetak.TEKS, Vector2(kx, ky + 130.0), Cerita.t("tas_peta_belum"), HORIZONTAL_ALIGNMENT_LEFT, 720.0, 30, -1, Color(tinta, 0.66))


func _gambar_alat() -> void:
	var x := LEMBAR.position.x
	var y := 896.0
	Cetak.tulis(self, Cetak.TEKS, Vector2(x, y + 2.0), Cerita.t("tas_alat"), 26, Cetak.terang(0.7))
	var ada: Array[String] = []
	for a in Cerita.ALAT:
		if Jelajah.ini.punya(a):
			ada.append(a)
	var i := 0
	for a in ada:
		var r := Rect2(x + i * 150.0, y + 18.0, 76, 76)
		var dasar := Cetak.tinta().lerp(Cetak.kertas(), 0.16)
		Cetak.papan(self, r, dasar, 90 + i, 2.2, 0.0)
		AlatJelajah.ikon(self, a, r.get_center(), 58.0, Cetak.terang(), dasar)
		var nama := Cerita.t("alat_" + a)
		Cetak.tulis(self, Cetak.TEKS, Vector2(r.position.x - 32.0, r.end.y + 28.0), nama, 20 if Cetak.lebar_teks(Cetak.TEKS, nama, 20) < 138.0 else 17, Cetak.terang(0.85), HORIZONTAL_ALIGNMENT_CENTER, r.size.x + 64.0)
		i += 1
