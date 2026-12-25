class_name KenanganSurat
extends Node
## Oktober 1998, malam hujan. Pemain adalah Kardi di depan mesin tik, dengan orang perusahaan di
## sampingnya. Kalimat yang benar dicoret satu per satu, sampai yang tersisa "Bapak sehat". Sesudah itu
## surat-surat berikutnya lewat cepat, sampai Juni 2009.

const RUMAH := Vector3(-2, 7.0, -42)
const MEJA := Vector3(-4.9, 1.30 + 0.76, -4.95)      # titik tengah mesin tiknya
const ROL := Vector3(0.0, 0.205, -0.118)             # dari situ kertasnya keluar
const LEBAR := 0.21
const TINGGI := 0.27
const GUNADI := Vector3(-3.62, 1.30, -4.62)
const LAJU := 24.0                     # huruf per detik selama tombolnya ditahan
const DIAM := 9.0                      # sesudah selama ini tanpa tombol, mesinnya jalan sendiri

const T := {
	"tanggal": ["Sei Ranggas, 5 October 1998", "Sei Ranggas, 5 Oktober 1998"],
	"anakku": ["My child,", "Anakku,"],
	"saya": ["I am Kardi, the foreman at your father's work.", "Saya Kardi, mandor di tempat Bapakmu bekerja."],
	"kecelakaan": ["There was an accident at the mill.", "Ada kecelakaan di pabrik."],
	"layangan": ["Your father had made you a new kite.", "Bapakmu sudah membuatkan layangan baru."],
	"layangan_b": ["I have made you a new kite.", "Bapak sudah buatkan layangan baru."],
	"sehat": ["Father is well.", "Bapak sehat."],
	"cuaca": ["It's hot here and the road is all dust.", "Di sini panas, jalannya debu semua."],
	"salam": ["Give my regards to your grandmother.", "Salam buat Nenek."],
	"nama": ["Father", "Bapak"],
}
## Surat-surat sesudahnya: [tanggal, isi, detik].
const LANJUTAN := [
	[["1 November 1998", "1 November 1998"], ["I hurt my hand at work, so this is typed. Otherwise I'm well.", "Tangan Bapak kena mesin, jadi suratnya diketik. Selain itu sehat."], 1.7],
	[["1 February 1999", "1 Februari 1999"], ["The left one.", "Tangan kiri."], 1.4],
	[["1 July 2001", "1 Juli 2001"], ["Third place is VERY good. I told the whole barracks.", "Juara tiga itu bagus SEKALI. Satu barak sudah Bapak kasih tahu."], 1.8],
	[["1 October 2004", "1 Oktober 2004"], ["I can't get away this month. After Lebaran.", "Bulan ini belum bisa pulang. Habis Lebaran, ya."], 1.4],
	[["1 October 2005", "1 Oktober 2005"], ["After Lebaran.", "Habis Lebaran."], 0.7],
	[["1 October 2006", "1 Oktober 2006"], ["After Lebaran.", "Habis Lebaran."], 0.5],
	[["1 October 2007", "1 Oktober 2007"], ["After Lebaran.", "Habis Lebaran."], 0.8],
	[["1 June 2009", "1 Juni 2009"], ["My child Ratna,", "Anakku Ratna,"], 2.2],
]

var k: Kenangan
var j: Jelajah
var _kamera: Camera3D
var _tuju := Transform3D()
var _fov := 58.0
var _waktu := 0.0
var _lembar: Lembar
var _viewport: SubViewport
var _petunjuk: Ajakan
var _g: Tokoh
var _mengetik := false
var _jatah := 0.0
var _sepi := 0.0                       # detik sejak tombol terakhir
var _sudah_menekan := false
var _otomatis := 0.0                   # huruf per detik yang jalan sendiri
var _getar := 0.0


static func _t(kunci: String) -> String:
	return str(T[kunci][1 if Loc.lang == "id" else 0])


func siapkan() -> void:
	k.pindahkan(RUMAH + Vector3(-4.9, 1.36, -3.3), 0.0)
	j.badan.tangan.set_process(false)
	for l: LampuRumah in j.lampu["kerja"]:
		l.atur(true)
	k.suara("hujanpetir.ogg", -13.0)
	k.suara_di(j.bangunan["rumah"], Vector3(-3.7, 2.7, 0.5), "jam_dinding", -8.0, 2.4, 16.0)
	_g = k.hadirkan("gunadi", RUMAH + GUNADI, deg_to_rad(-72.0))
	var koper := Aset.buat("Koper", true)
	j.add_child(koper)
	koper.position = RUMAH + GUNADI + Vector3(0.42, 0, 0.35)
	koper.rotation.y = 0.5
	Aset.bagian((j.bangunan["rumah"] as Node3D).get_node("mesin_tik"), "Kertas").visible = false
	_buat_kertas()
	_kamera = Camera3D.new()
	_kamera.near = 0.05
	_kamera.far = 200.0
	_kamera.fov = _fov
	add_child(_kamera)
	_pandang("meja")
	_kamera.global_transform = _tuju
	_kamera.make_current()
	_petunjuk = Ajakan.new()
	HudJelajah._taruh(_petunjuk, j.hud._akar, Control.PRESET_CENTER_BOTTOM, Rect2(-400, -110, 800, 66))
	_petunjuk.visible = false


## Suratnya digambar di viewport kecil, lalu ditempel di kertas yang keluar dari rolnya.
func _buat_kertas() -> void:
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(1176, 1512)
	_viewport.size_2d_override = Vector2i(840, 1080)
	_viewport.size_2d_override_stretch = true
	_viewport.transparent_bg = true
	_viewport.disable_3d = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_viewport)
	_lembar = Lembar.new()
	_lembar.size = Vector2(840, 1080)
	_lembar.berubah.connect(func() -> void: _viewport.render_target_update_mode = SubViewport.UPDATE_ONCE)
	_viewport.add_child(_lembar)
	_lembar.kepala = _t("tanggal")
	var q := QuadMesh.new()
	q.size = Vector2(LEBAR, TINGGI)
	q.center_offset = Vector3(0, TINGGI * 0.5, 0)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = _viewport.get_texture()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	j.add_child(mi)
	mi.position = RUMAH + MEJA + ROL + Vector3(0, 0, 0.004)
	mi.rotation.x = -atan2(0.06, 0.18)


## "meja": duduk biasa. "kertas": condong ke mesin tiknya. "gunadi": menoleh ke orang di samping.
func _pandang(ke: String) -> void:
	var duduk := RUMAH + Vector3(-4.9, 2.52, -3.98)
	match ke:
		"kertas":
			var miring := atan2(0.06, 0.18)
			var normal := Vector3(0, sin(miring), cos(miring))
			var tengah := RUMAH + MEJA + ROL + Vector3(0, cos(miring), -sin(miring)) * TINGGI * 0.40
			_tuju = Transform3D(Basis(), tengah + normal * 0.40).looking_at(tengah, Vector3.UP)
			_fov = 42.0
		"gunadi":
			_tuju = Transform3D(Basis(), duduk + Vector3(-0.1, 0.04, 0.05)).looking_at(RUMAH + GUNADI + Vector3(-0.32, 1.38, 0), Vector3.UP)
			_fov = 50.0
		_:
			_tuju = Transform3D(Basis(), duduk).looking_at(RUMAH + MEJA + Vector3(0.05, 0.26, 0), Vector3.UP)
			_fov = 58.0


# ===================== JALANNYA =====================
func jalankan() -> void:
	_pandang("gunadi")
	await _cakap("ks_awal")
	if not _masih():
		return
	await _ketik(_t("anakku"))
	var sisa := ["saya", "kecelakaan", "layangan"]
	while not sisa.is_empty() and _masih():
		var pilih := await _pilih(sisa)
		if not _masih():
			return
		sisa.erase(pilih)
		await _ketik(_t(pilih))
		if not _masih():
			return
		await k.tunggu(0.5)
		_pandang("gunadi")
		await _cakap("ks_" + pilih)
		if not _masih():
			return
		await _coret()
		if pilih == "layangan" and _masih():
			await _ketik(_t("layangan_b"))
	if not _masih():
		return
	_pandang("gunadi")
	await _cakap("ks_dikte")
	for kata: String in ["sehat", "cuaca", "salam"]:
		if not _masih():
			return
		if kata != "sehat":
			_pandang("gunadi")
			await _cakap("ks_" + kata)
			if not _masih():
				return
		await _ketik(_t(kata))
	if not _masih():
		return
	await k.tunggu(0.4)
	_pandang("gunadi")
	await _cakap("ks_akhir", 0, 2)
	if not _masih():
		return
	_pandang("kertas")
	await k.tunggu(0.9)
	Bunyi.ui("catat", -4.0, 0.8)
	await _lembar.tanda_tangan(_t("nama"))
	if not _masih():
		return
	await k.tunggu(0.7)
	_pandang("gunadi")
	await _cakap("ks_akhir", 2)
	if _masih():
		_tahun_tahun()


func _masih() -> bool:
	return is_inside_tree() and not k.berakhir


## Sebuah percakapan, atau hanya baris ke-dari sampai sebelum baris ke-sampai.
func _cakap(kunci: String, dari: int = 0, sampai: int = 1000) -> void:
	var naskah: Array = Naskah.CAKAP[kunci]
	await j.hud.cakap.mainkan(naskah.slice(dari, sampai), k.orang, {"bebas": true, "kunci": false})
	if is_inside_tree():
		j.hud._main.visible = false


func _pilih(sisa: Array) -> String:
	_pandang("meja")
	var isi: Array = []
	for s: String in sisa:
		isi.append([T[s][0], T[s][1], s])
	await j.hud.cakap.mainkan([["?", isi, "sekali"]], k.orang, {"bebas": true, "kunci": false})
	if not is_inside_tree():
		return ""
	j.hud._main.visible = false
	return j.hud.cakap.diambil[0] if not j.hud.cakap.diambil.is_empty() else str(sisa[0])


# ===================== MENGETIK =====================
func _ketik(teks: String) -> void:
	_lembar.baris_baru(teks)
	await _jalankan_mesin()


## x di atas seluruh kalimat yang terakhir.
func _coret() -> void:
	_lembar.mulai_mencoret()
	await _jalankan_mesin()


func _jalankan_mesin() -> void:
	_pandang("kertas")
	_mengetik = true
	_jatah = 0.0
	_sepi = 0.0
	while _masih() and _lembar.sisa() > 0:
		await get_tree().process_frame
	_mengetik = false
	if not _masih():
		return
	_petunjuk.visible = false
	await k.tunggu(0.35)
	if _masih():
		Bunyi.ui("tik_geser", -8.0)
		_lembar.naik()
		await k.tunggu(0.45)


func _input(event: InputEvent) -> void:
	if not _mengetik or get_tree().paused:
		return
	var tekan := false
	if event is InputEventKey:
		tekan = event.is_pressed() and not event.is_echo() and not Settings.minta_jeda(event) and (event as InputEventKey).keycode not in [KEY_ALT, KEY_META, KEY_CTRL]
	elif event is InputEventMouseButton:
		tekan = event.is_pressed() and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventJoypadButton:
		tekan = event.is_pressed()
	if tekan:
		_jatah = minf(_jatah + 2.0, 6.0)
		_sepi = 0.0
		_sudah_menekan = true


func _process(delta: float) -> void:
	_waktu += delta
	_getar = maxf(_getar - delta * 9.0, 0.0)
	var h := 1.0 - exp(-delta * 4.2)
	var napas := Vector3(sin(_waktu * 0.7) * 0.004, sin(_waktu * 1.1) * 0.005 - _getar * 0.0012, 0)
	_kamera.global_transform = Transform3D(_kamera.global_basis.slerp(_tuju.basis, h), _kamera.global_position.lerp(_tuju.origin + _tuju.basis * napas, h))
	_kamera.fov = lerpf(_kamera.fov, _fov, h)
	if not _mengetik:
		return
	_sepi += delta
	if Input.is_action_pressed("harvest") or Input.is_action_pressed("shoot"):
		_jatah += delta * LAJU
		_sepi = 0.0
		_sudah_menekan = true
	elif _otomatis > 0.0:
		_jatah += delta * _otomatis
	elif _sepi > DIAM:
		_jatah += delta * 14.0
	_petunjuk.visible = _otomatis == 0.0 and (not _sudah_menekan or _sepi > 2.5) and not j.hud.menutupi()
	if _petunjuk.visible:
		_petunjuk.atur(Cerita.t("ketik_huruf"), "")
	while _jatah >= 1.0 and _lembar.sisa() > 0:
		_jatah -= 1.0
		_lembar.maju()
		_getar = 1.0
		Bunyi.ui("tik", -13.0, randf_range(0.93, 1.08))


# ===================== SAMPAI JUNI 2009 =====================
func _tahun_tahun() -> void:
	_pandang("kertas")
	k.suara("kenangan.ogg", -17.0, "Music")
	await k.tunggu(1.0)
	k.pulangkan("gunadi")
	var l := 1 if Loc.lang == "id" else 0
	_otomatis = 46.0
	for i in LANJUTAN.size():
		if not _masih():
			return
		var d: Array = LANJUTAN[i]
		Bunyi.ui("kertas", -9.0, randf_range(0.95, 1.1))
		await _lembar.ganti("Sei Ranggas, " + str(d[0][l]))
		if not _masih():
			return
		if i == LANJUTAN.size() - 1:
			_otomatis = 11.0
			await k.tunggu(0.4)
		_lembar.baris_baru(str(d[1][l]))
		_mengetik = true
		while _masih() and _lembar.sisa() > 0:
			await get_tree().process_frame
		_mengetik = false
		await k.tunggu(float(d[2]))
	if _masih():
		k.tutup(1.8)


# ===================== KERTASNYA =====================
## Selembar surat yang sedang diketik. Baris yang terakhir selalu berada di atas rolnya, jadi kertasnya
## naik sedikit demi sedikit. Ditulis dengan huruf yang sama dengan semua surat lain di permainan ini.
class Lembar extends Control:
	signal berubah

	const U := 38
	const BARIS := 54.0
	const KIRI := 92.0
	const KANAN := 770.0
	const BAWAH := 66.0

	var kepala := ""
	var _isi: Array = []                   # {baris: PackedStringArray, huruf: int, coret: int, mencoret: bool}
	var _naik := 0.0                       # tinggi isi yang sudah tampak, menyusul yang seharusnya
	var _nama := ""
	var _nama_maju := 0.0
	var _keluar := 0.0                     # 0 di tempatnya .. 1 sudah ditarik ke luar
	var _benih := 41

	func _ready() -> void:
		_naik = _tinggi()

	func _huruf(d: Dictionary) -> int:
		var n := 0
		for b: String in d["baris"]:
			n += b.length()
		return n

	func baris_baru(teks: String) -> void:
		var hasil := PackedStringArray()
		var kini := ""
		for kata in teks.split(" "):
			var coba := kata if kini == "" else kini + " " + kata
			if _lebar(coba) > KANAN - KIRI and kini != "":
				hasil.append(kini)
				kini = kata
			else:
				kini = coba
		hasil.append(kini)
		_isi.append({"baris": hasil, "huruf": 0, "coret": 0, "mencoret": false})
		_segarkan()

	func mulai_mencoret() -> void:
		(_isi[-1] as Dictionary)["mencoret"] = true

	func sisa() -> int:
		if _isi.is_empty():
			return 0
		var d: Dictionary = _isi[-1]
		return _huruf(d) - (int(d["coret"]) if d["mencoret"] else int(d["huruf"]))

	func maju() -> void:
		var d: Dictionary = _isi[-1]
		var apa := "coret" if d["mencoret"] else "huruf"
		d[apa] = int(d[apa]) + 1
		_segarkan()

	## Rolnya diputar: tempat untuk baris berikutnya.
	func naik() -> void:
		_segarkan()

	func ganti(kepala_: String) -> void:
		var tw := create_tween()
		tw.tween_method(func(t: float) -> void: _keluar = t; _segarkan(), 0.0, 1.0, 0.16)
		await tw.finished
		if not is_inside_tree():
			return
		_isi.clear()
		_nama = ""
		_nama_maju = 0.0
		kepala = kepala_
		_benih += 3
		_naik = _tinggi()
		_keluar = 0.0
		_segarkan()

	func tanda_tangan(nama: String) -> void:
		_nama = nama
		var tw := create_tween()
		tw.tween_method(func(t: float) -> void: _nama_maju = t; _segarkan(), 0.0, 1.0, 1.1)
		await tw.finished

	func _segarkan() -> void:
		queue_redraw()
		berubah.emit()

	func _lebar(s: String) -> float:
		return Cetak.TEKS.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, U).x

	## Dari tepi atas kertas sampai ke rolnya.
	func _tinggi() -> float:
		var n := 0
		for d: Dictionary in _isi:
			n += (d["baris"] as PackedStringArray).size()
		return 86.0 + BARIS * 1.7 + n * BARIS + _isi.size() * 14.0 + (110.0 if _nama != "" else 0.0) + BAWAH

	func _process(delta: float) -> void:
		var mau := _tinggi()
		if absf(_naik - mau) > 0.5:
			_naik = lerpf(_naik, mau, 1.0 - exp(-delta * 12.0))
			if absf(_naik - mau) <= 0.5:
				_naik = mau
			_segarkan()

	func _draw() -> void:
		var atas := size.y - _naik - _keluar * size.y
		var tinta := Color("#2b2a33")
		var kertas := Color("#ece4d2")
		var r := Rect2(16, atas, size.x - 32, size.y * 1.4)
		Cetak.isi(self, Cetak.tepi(r, _benih, 2.0), kertas)
		if _keluar >= 1.0:
			return
		Cetak.serpihan(self, r.grow(-22.0), Color(tinta, 0.08), _benih + 5, 7.0, 0.14)
		var y := atas + 86.0
		Cetak.tulis(self, Cetak.TEKS, Vector2(KIRI, y), kepala, 32, Color(tinta, 0.86))
		y += BARIS * 1.7
		for d: Dictionary in _isi:
			var boleh: int = d["huruf"]
			var coret: int = d["coret"]
			for b: String in d["baris"]:
				_baris(b.substr(0, boleh), y, tinta)
				if coret > 0:
					_silang(b, mini(coret, b.length()), y, tinta)
				boleh = maxi(boleh - b.length(), 0)
				coret = maxi(coret - b.length(), 0)
				y += BARIS
			y += 14.0
		if _nama != "":
			_tulis_nama(Vector2(KIRI + 380.0, y + 44.0))

	## Huruf mesin tik tidak pernah rata: tiap huruf sedikit naik turun dan tebalnya berbeda.
	func _baris(s: String, y: float, tinta: Color) -> void:
		var x := KIRI
		for i in s.length():
			var a := (hash(s.substr(0, i + 1)) >> 4) % 7
			draw_string(Cetak.TEKS, Vector2(x, y + (a - 3) * 0.35), s[i], HORIZONTAL_ALIGNMENT_LEFT, -1, U, Color(tinta, 0.82 + 0.03 * a))
			x += _lebar(s.substr(0, i + 1)) - _lebar(s.substr(0, i))

	func _silang(s: String, n: int, y: float, tinta: Color) -> void:
		var akhir := KIRI + _lebar(s.substr(0, n))
		var w := _lebar("x") * 0.94
		var x := KIRI
		var i := 0
		while x < akhir - w * 0.4:
			for g in 2:
				draw_string(Cetak.TEKS, Vector2(x + g * 1.6, y + sin(i * 2.3) * 0.9 - g * 1.2), "x", HORIZONTAL_ALIGNMENT_LEFT, -1, U, Color(tinta, 0.95))
			x += w
			i += 1

	## Nama di bawah surat ditulis dengan pulpen, ekornya kepanjangan.
	func _tulis_nama(p: Vector2) -> void:
		var biru := Color("#28407e")
		var w := Cetak.TEKS.get_string_size(_nama, HORIZONTAL_ALIGNMENT_LEFT, -1, 60).x
		draw_set_transform(p, -0.07, Vector2(1.0, 1.0))
		var n := int(ceil(_nama.length() * clampf(_nama_maju / 0.72, 0.0, 1.0)))
		draw_string(Cetak.TEKS, Vector2.ZERO, _nama.substr(0, n), HORIZONTAL_ALIGNMENT_LEFT, -1, 60, biru)
		var ekor := clampf((_nama_maju - 0.72) / 0.28, 0.0, 1.0)
		if ekor > 0.0:
			var titik := PackedVector2Array()
			for i in 25:
				var u := i / 24.0 * ekor
				titik.append(Vector2(w - 8.0 + sin(u * 3.9) * 58.0 - u * w * 0.9, 2.0 + sin(u * PI) * 34.0 + u * 6.0))
			draw_polyline(titik, biru, 3.4, true)
		draw_set_transform(Vector2.ZERO)
