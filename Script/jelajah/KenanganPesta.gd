class_name KenanganPesta
extends Node
## 17 Agustus 1998, sore. Pemain adalah Sarman dan bebas berkeliling; tiap teman bisa diajak bicara.
## Sesudah pidato mandor, Yanto minta tukar giliran. Jam sepuluh regu malam berangkat ke pabrik.

const CUKUP := 6                       # sesudah sebanyak ini obrolan, pidatonya boleh dimulai
const SEMUA := 13
const SABAR := 40.0                    # detik tanpa mengobrol sebelum pidatonya dimulai
const BOLA := Vector2(-31.5, 5.0)
const GAWANG_X := -23.8
## Regu malam: semua kecuali Rusli, yang jaga gerbang. Yang ke-13 pemainnya sendiri.
const REGU: Array[String] = ["bakri", "giran", "hotman", "tumino", "usman", "dulah", "jumadi", "parlin", "marsan", "paimin", "ngatijo", "sahrul"]
const RUTE := [Vector2(-40.6, -5.4), Vector2(-41.4, -13.2), Vector2(-27.2, -15.6), Vector2(-26.0, -26.6), Vector2(-39.6, -28.8), Vector2(-39.4, -46.0)]
const OCEHAN := [
	["paimin", "One more night. Then I'm never smelling this place again.", "Semalam lagi. Habis itu aku tidak mau cium bau pabrik lagi."],
	["hotman", "You said that last year.", "Tahun lalu kamu juga bilang begitu."],
	["marsan", "Who's got the coffee?", "Kopinya siapa yang bawa?"],
	["ngatijo", "I have. Nobody touches it until midnight.", "Aku. Sebelum jam dua belas jangan ada yang pegang."],
]

var k: Kenangan
var j: Jelajah
var kiper := "marsan"
var gesit := 1.3               # meter per detik: tendangan ke tengah selalu tertangkap, ke pojok masuk
var _fase := ""                        # "", "pesta", "pidato", "yanto", "malam"
var _waktu := 0.0
var _sejak := 0.0                      # detik sejak obrolan terakhir
var _sudah: Dictionary = {}            # yang sudah diajak bicara
var _langit := 0.0                     # 0 sore .. 1 senja
var _musik: AudioStreamPlayer3D
var _lampu: Array[OmniLight3D] = []
var _hiasan: Array[Node3D] = []        # yang hanya ada selama pestanya
var _bola: Node3D
var _laju_bola := Vector3.ZERO
var _bola_jalan := false
var _bola_pulang := 0.0
var _gol := 0


func siapkan() -> void:
	k.suara("bird.ogg", -20.0)
	_panggung()
	_meja()
	_teman()
	_penendang()
	k.pindahkan(Medan.di(-40.5, -8.6, 0.05), PI, -0.02)


# ===================== TEMPATNYA =====================
func _hias(nama: String, p: Vector3, putar: float = 0.0, induk: Node3D = null) -> Node3D:
	var n := Tempat._taruh(induk if induk else j, nama, p, putar, 70.0)
	_hiasan.append(n)
	return n


func _panggung() -> void:
	var p := j.get_node("Panggung") as Node3D
	_musik = k.suara_di(p, Vector3(0, 2.4, 0.6), "pesta", 0.0, 9.0, 120.0)
	_musik.bus = "Music"
	var peti := _hias("Peti", Medan.di(-44.0, -2.4), 14.0)
	_hias("Radio", Vector3(0, 0.6, 0), 0.0, peti)
	Aset.padat(peti, "Peti")
	_hias("Drum", Medan.di(-44.0, -3.9), 0.0)
	var duduk := _hias("Peti", Vector3(0.75, 0.82, -0.1), 8.0, p)
	duduk.scale = Vector3(1.0, 0.78, 1.0)
	_hias("Kursi", Medan.di(-51.0, -0.6), 42.0)
	_lampu_hias(p)


## Lampu warna-warni dari atap panggung ke tiang di tengah lapangan, lalu ke umbul-umbul di selatan.
func _lampu_hias(p: Node3D) -> void:
	var tiang := Medan.di(-40.6, 5.2)
	_hiasan.append(Rakit.tabung(j, 0.05, 3.9, tiang + Vector3.UP * 1.95, Color("#8c7354"), "cukil"))
	var puncak := tiang + Vector3.UP * 3.75
	var kiri := p.to_global(Vector3(-2.6, 3.2, 1.3))
	var kanan := p.to_global(Vector3(2.6, 3.2, 1.3))
	for d: Array in [[kanan, kanan.lerp(puncak, 0.5)], [kanan.lerp(puncak, 0.5), puncak], [kiri, kiri.lerp(puncak, 0.5)], [kiri.lerp(puncak, 0.5), puncak],
			[puncak, Medan.di(-38.6, 9.8, 3.1)], [Medan.di(-38.6, 9.8, 3.1), Medan.di(-37.0, 14.5, 2.7)], [puncak, Medan.di(-42.0, 10.0, 3.1)], [Medan.di(-42.0, 10.0, 3.1), Medan.di(-43.2, 14.6, 2.7)]]:
		_hiasan.append(Tempat.bentang(j, "Lampu_Pesta", d[0], d[1]))
	for d: Array in [[p.to_global(Vector3(0, 2.7, 1.0)), 10.0], [puncak + Vector3.DOWN * 0.5, 9.0], [Medan.di(-37.6, 11.6, 2.6), 8.0]]:
		_lampu.append(k.lampu(j, d[0], 0.0, d[1], Color("#ffb45e")))


func _meja() -> void:
	for d: Array in [[-37.8, 11.5], [-35.9, 11.45]]:
		var m := _hias("Meja_Dapur", Medan.di(d[0], d[1]), 0.0)
		Aset.padat(m, "Meja_Dapur")
		for i in 3:
			_hias("Piring_Set", Vector3(-0.6 + i * 0.58, 0.95, -0.02), 20.0 * i, m)
	var p := Medan.di(-37.8, 11.5, 0.95)
	_hias("Panci", p + Vector3(-0.72, 0, -0.1))
	_hias("Panci", p + Vector3(2.55, 0, 0.02), 40.0)
	_hias("Termos", p + Vector3(1.15, 0, 0.0), 30.0)
	_hias("Kompor_Minyak", Medan.di(-38.9, 12.5), 0.0)
	_hias("Rantang", p + Vector3(1.35, 0, -0.05), 60.0)


func _teman() -> void:
	var p := j.get_node("Panggung") as Node3D
	var arah := p.rotation.y
	_teman_satu("hotman", p.to_global(Vector3(0.75, 0.82, 0.12)), arah, "Gitar")
	var gitar := Aset.buat("Gitar")
	k.orang["hotman"].add_child(gitar)
	gitar.position = Vector3(-0.344, 0.739, 0.17)
	gitar.rotation_degrees = Vector3(0, 0, -62)
	_teman_satu("giran", Medan.di(-43.0, -2.0), deg_to_rad(-140.0), "Diam")
	_teman_satu("paimin", Medan.di(-46.4, 1.7), arah + PI, "Joget")
	_teman_satu("ngatijo", Medan.di(-37.4, 12.25), PI, "Diam")
	_teman_satu("rusli", Medan.di(-33.8, 13.25, 0.0), PI - deg_to_rad(7.0), "Duduk")
	_teman_satu("marsan", Medan.di(-25.0, 5.0), -PI * 0.5, "Kiper")
	_teman_satu("dulah", Medan.di(-40.2, 13.45, 0.0), PI + deg_to_rad(4.0), "Duduk")
	_teman_satu("usman", Medan.di(-46.3, 13.05, 0.0), PI + deg_to_rad(12.0), "Duduk")
	_teman_satu("bakri", Medan.di(-33.0, -5.2), deg_to_rad(-60.0), "Diam")
	_teman_satu("tumino", Medan.di(-34.7, -1.9), deg_to_rad(-20.0), "Diam")
	_teman_satu("jumadi", Medan.di(-38.0, -7.0), deg_to_rad(30.0), "Diam")
	_teman_satu("parlin", Medan.di(-45.0, 8.4), deg_to_rad(70.0), "Diam")
	_teman_satu("sahrul", Medan.di(-31.3, 8.4), deg_to_rad(20.0), "Diam")
	for t: Array in [[-39.72, 13.4, 14.0], [-39.45, 13.44, -8.0]]:
		_hias("Truk_Mainan", Medan.di(t[0], t[1], 0.47), t[2])
	_hias("Buku_Terbuka", Medan.di(-45.75, 13.02, 0.47), 190.0)
	# perkutut Tumino di tiangnya
	var tiang := Medan.di(-35.5, -2.4)
	_hiasan.append(Rakit.tabung(j, 0.035, 2.3, tiang + Vector3.UP * 1.15, Color("#8c7354"), "cukil"))
	_hias("Sangkar", tiang + Vector3(0.0, 2.28, 0.0))
	var kotak := _hias("Peti", Medan.di(-44.3, 8.75), 70.0)
	Aset.padat(kotak, "Peti")
	_hias("Sepatu_Merah", Vector3(0, 0.6, 0), 200.0, kotak)
	k.kardi(Medan.di(-51.0, -0.6), deg_to_rad(42.0), "Duduk")


func _teman_satu(nama: String, p: Vector3, putar: float, gerak: String) -> void:
	var t := k.hadirkan(nama, p, putar, gerak)
	if gerak != "Duduk" and gerak != "Gitar":
		t.padatkan()
	if gerak == "Diam":
		t.perhatikan(true)
	k.ajak(t, func() -> bool: return _fase == "pesta" and not _sudah.has(nama), func() -> void: _ngobrol(nama))


func _ngobrol(nama: String) -> void:
	_sudah[nama] = true
	await k.bicara("k98_" + nama)


# ===================== TENDANGAN =====================
func _penendang() -> void:
	_bola = _hias("Bola", Medan.di(BOLA.x, BOLA.y))
	k.tombol(_bola, Vector3(0, 0.15, 0), "tendang", func() -> bool: return _fase == "pesta" and not _bola_jalan, _tendang).j_jari = 0.3


func _tendang() -> void:
	# matanya menunduk ke bola, jadi yang dipakai hanya arah hadapnya; lambungnya cukup untuk sampai ke gawang
	var arah := -j.pemain.camera_node.global_basis.z
	arah.y = 0.0
	_laju_bola = arah.normalized() * 12.5 + Vector3.UP * 5.4
	_bola_jalan = true
	_bola_pulang = 3.2
	Bunyi.di(_bola.global_position, "bola", 0.0, 40.0)


func _jalankan_bola(delta: float) -> void:
	if not _bola_jalan:
		return
	var p := _bola.global_position
	_laju_bola.y -= 14.0 * delta
	p += _laju_bola * delta
	var tanah := Medan.tinggi(p.x, p.z)
	if p.y < tanah:
		p.y = tanah
		if _laju_bola.y < -1.0:
			_laju_bola = Vector3(_laju_bola.x * 0.8, -_laju_bola.y * 0.45, _laju_bola.z * 0.8)
		else:
			var gelinding := Vector2(_laju_bola.x, _laju_bola.z).move_toward(Vector2.ZERO, delta * 4.0)
			_laju_bola = Vector3(gelinding.x, 0.0, gelinding.y)
	_bola.rotate_x(_laju_bola.length() * delta * 2.0)
	var m := k.orang[kiper] as Tokoh
	var garis := GAWANG_X - 1.1
	if _laju_bola.x > 1.0 and p.x < garis:
		# kipernya bergeser ke arah bolanya, tapi tidak secepat bolanya
		var tuju := clampf(p.z + _laju_bola.z * (garis - p.x) / _laju_bola.x, 3.1, 6.9)
		m.position.z = move_toward(m.position.z, tuju, delta * gesit)
	if _bola.global_position.x < garis and p.x >= garis and _gol >= 0:
		if absf(p.z - m.position.z) < 0.5 and p.y - tanah < 1.9:
			_laju_bola = Vector3(-_laju_bola.x * 0.35, 2.0, _laju_bola.z + signf(p.z - m.position.z + 0.01) * 3.0)
			p.x = garis - 0.05
			Bunyi.di(p, "bola", -2.0, 40.0, 0.85)
			_gol = -1
	if _bola.global_position.x < GAWANG_X and p.x >= GAWANG_X:
		if p.z > 2.85 and p.z < 7.15 and p.y - tanah < 2.1:
			_gol = 1
			_laju_bola *= 0.18                 # masuk jaring
			Bunyi.di(p, "sorak", -6.0, 60.0)
	_bola.global_position = p
	_bola_pulang -= delta
	if _bola_pulang <= 0.0:
		_bola_jalan = false
		var masuk := _gol == 1
		_gol = 0
		_kembalikan(masuk)


func _kembalikan(masuk: bool) -> void:
	var m := k.orang[kiper] as Tokoh
	var tw := create_tween()
	var asal := _bola.global_position
	var tuju := Medan.di(BOLA.x, BOLA.y)
	tw.tween_method(func(t: float) -> void: _bola.global_position = asal.lerp(tuju, t) + Vector3.UP * sin(t * PI) * 1.6, 0.0, 1.0, 1.1)
	tw.parallel().tween_property(m, "position:z", 5.0, 1.1)
	await tw.finished
	if is_inside_tree() and masuk and _fase == "pesta" and not j.hud.cakap.berjalan:
		_sesudah_gol()


func _sesudah_gol() -> void:
	if not _sudah.has("marsan_lagi"):
		_sudah["marsan_lagi"] = true
		await k.bicara("k98_marsan_lagi")


# ===================== JALANNYA =====================
func jalankan() -> void:
	j.pemain.lock_input(false)
	k.tujuan = "pesta"
	_fase = "pesta"


func _process(delta: float) -> void:
	_jalankan_bola(delta)
	if _fase in ["pesta", "pidato", "yanto"]:
		var mau := clampf(float(_sudah.size()) / SEMUA, 0.0, 1.0) if _fase == "pesta" else 1.0
		var lalu := _langit
		_langit = move_toward(_langit, mau, delta * 0.03)
		if _langit != lalu or _waktu == 0.0:
			Cukil.geser(Cukil.campur(Cukil.WAKTU["pesta"], Cukil.WAKTU["petang"], _langit), j.bulan)
			for l in _lampu:
				l.light_energy = lerpf(0.25, 1.5, _langit)
	if _fase != "pesta":
		return
	_waktu += delta
	var n := _sudah.size() - int(_sudah.has("marsan_lagi"))
	_sejak = 0.0 if j.hud.cakap.berjalan or _bola_jalan else _sejak + delta
	if _sejak > 1.5 and (n >= SEMUA or (n >= CUKUP and _sejak > SABAR) or _waktu > 480.0):
		_pidato()


func _pidato() -> void:
	_fase = "pidato"
	k.tujuan = "panggung"
	k.pudar(_musik, -40.0, 2.0)
	var p := j.get_node("Panggung") as Node3D
	var m := j.mandor
	(k.orang["hotman"] as Tokoh).main("Duduk")
	(k.orang["paimin"] as Tokoh).main("Diam")
	for n: String in ["giran", "paimin", "bakri", "tumino", "jumadi", "parlin", "sahrul", "ngatijo", "marsan"]:
		var t := k.orang[n] as Tokoh
		t.perhatikan(false)
		t.main("Diam")
		t.hadap_ke(p.global_position)
	m.gaya("Diam")
	m.pergi(p.to_global(Vector3(-1.8, 0, 2.9)), 1.5, false)
	await m.sampai
	if not is_inside_tree() or k.berakhir:
		return
	m.pergi(p.to_global(Vector3(-0.9, 0.82, 0.7)), 1.2, false)
	await m.sampai
	if not is_inside_tree() or k.berakhir:
		return
	m.taruh_di(p.to_global(Vector3(-0.9, 0.82, 0.7)), p.rotation.y, "Bicara")
	await k.dengarkan(Naskah.CAKAP["k98_pidato"], 0.35)
	if not is_inside_tree() or k.berakhir:
		return
	m.gaya("Diam")
	Bunyi.di(p.global_position + Vector3.UP, "sorak", 2.0, 90.0)
	for n: String in ["giran", "paimin", "bakri", "tumino", "jumadi", "parlin", "sahrul", "ngatijo", "marsan"]:
		(k.orang[n] as Tokoh).main("Tepuk")
	_musik.volume_db = -40.0
	k.pudar(_musik, -6.0, 5.0)
	await k.tunggu(3.0)
	if is_inside_tree() and not k.berakhir:
		_yanto()


func _yanto() -> void:
	_fase = "yanto"
	k.tujuan = "dipanggil"
	for n: String in ["giran", "bakri", "tumino", "jumadi", "parlin", "sahrul", "ngatijo"]:
		(k.orang[n] as Tokoh).main("Diam")
	(k.orang["paimin"] as Tokoh).main("Joget")
	(k.orang["hotman"] as Tokoh).main("Gitar")
	# ia datang dari belakang pemain, dari arah gerbang
	var kaki := j.badan.global_position
	var belakang := Basis(Vector3.UP, j.pemain.yaw) * Vector3(0, 0, 13.0)
	var dari := kaki + belakang
	dari.x = clampf(dari.x, -56.0, -24.0)
	dari.z = clampf(dari.z, -6.0, 15.0)
	var y := k.hadirkan("yanto", Medan.di(dari.x, dari.z), 0.0)
	j.hud.gumam(Naskah.kalimat(["yanto", "Man! Man!", "Man! Man!"]), 2.4)
	Bunyi.di(y.mulut(), "gumam", 0.0, 60.0, Percakapan.nada("yanto"))
	while y.global_position.distance_to(j.badan.global_position) > 2.0:
		y.pergi(j.badan.global_position, 4.4)
		await k.tunggu(0.2)
		if not is_inside_tree() or k.berakhir:
			return
	y.berhenti()
	y.hadap_ke(j.badan.global_position)
	await k.bicara("k98_yanto", {"kunci": false})
	if not is_inside_tree() or k.berakhir:
		return
	_jam_sepuluh()


# ===================== BERANGKAT =====================
func _jam_sepuluh() -> void:
	k.tujuan = ""
	_fase = "malam"
	var l := 1 if Loc.lang == "id" else 0
	await j.hud.tutup_kartu("", ["Nearly ten o'clock.", "Hampir jam sepuluh."][l], 1.2)
	if not is_inside_tree() or k.berakhir:
		return
	_musik.stop()
	for n: String in k.orang.keys():
		k.pulangkan(n)
	j.mandor.visible = false
	for n in _hiasan:
		if is_instance_valid(n):
			n.queue_free()
	for q in _lampu:
		q.queue_free()
	_lampu.clear()
	Cukil.geser(Cukil.WAKTU["rumah"], j.bulan)
	k.suara("night.ogg", -14.0)
	for i in REGU.size():
		_senter_regu(i)
	k.pindahkan(Medan.di(-41.6, 1.2, 0.05), 0.12, 0.0)
	if not j.pemain.flashlight_on:
		j.pemain.toggle_flashlight()
	await k.tunggu(2.2)
	if not is_inside_tree() or k.berakhir:
		return
	await j.hud.buka_kartu(1.4)
	if not is_inside_tree() or k.berakhir:
		return
	j.hud._main.visible = true
	j.pemain.lock_input(false)
	k.tujuan = "berangkat"
	for i in REGU.size():
		_berjalan(i)
	_iringi()


## Satu orang regu malam dengan senternya. Hanya tiga yang senternya sungguh menerangi jalan.
func _senter_regu(i: int) -> void:
	var t := k.hadirkan(REGU[i], Medan.di(-40.4 + (i % 3 - 1) * 1.0, -2.2 - (i / 3) * 1.25), PI, "Diam", "kerja")
	var s := Aset.buat("Senter")
	t.pegang(s, Vector3(0, 0.06, 0), Vector3(90, 0, 0))
	if i in [0, 5, 10]:
		var l := SpotLight3D.new()
		l.light_color = Color(1.0, 0.93, 0.76)
		l.light_energy = 3.2
		l.spot_range = 13.0
		l.spot_angle = 27.0
		t.add_child(l)
		l.position = Vector3(0.24, 1.05, 0.3)
		l.rotation_degrees = Vector3(-17, 180, 0)


func _berjalan(i: int) -> void:
	var t := k.orang[REGU[i]] as Tokoh
	await k.tunggu(0.4 + (i / 3) * 0.95 + (i % 3) * 0.22)
	var geser := Vector2((i % 3 - 1) * 0.62, 0.0)
	for q: Vector2 in RUTE:
		if not is_inside_tree() or k.berakhir or not is_instance_valid(t):
			return
		# yang di belakang menunggu kalau pemainnya ketinggalan jauh
		while is_inside_tree() and t.global_position.distance_to(j.badan.global_position) > 17.0 and t.global_position.z < j.badan.global_position.z:
			t.main("Diam")
			await k.tunggu(0.5)
		if not is_inside_tree() or not is_instance_valid(t):
			return
		t.pergi(Medan.di(q.x + geser.x, q.y + geser.y), 1.75, "Jalan_Senter")
		await t.sampai


func _iringi() -> void:
	await k.tunggu(4.0)
	_mengobrol_di_jalan()
	var t := 0.0
	while is_inside_tree() and not k.berakhir:
		await k.tunggu(0.25)
		t += 0.25
		var p := j.badan.global_position
		if (p.z < -30.0 and p.x < -36.0) or t > 150.0:
			k.tutup(2.0)
			return


func _mengobrol_di_jalan() -> void:
	for b: Array in OCEHAN:
		await k.dengarkan([b], 0.5)
		if not is_inside_tree() or k.berakhir:
			return
