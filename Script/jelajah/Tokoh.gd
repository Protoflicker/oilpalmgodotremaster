class_name Tokoh
extends Node3D
## Seseorang selain Mandor. Semua orang dibuat dari satu berkas (Orang.gltf): rangka dan geraknya
## sama, yang berbeda hanya kepala, warna kulit, dan pakaian yang ditampakkan.

const MODEL := "Orang"
## nama -> [kulit, kepala, atas, bawah, kaki]. Tanpa bawah: atasnya baju terusan.
const RUPA := {
	"sarman": [1, "Sarman", "Merah", "Celana", "Sandal"], "dulah": [2, "Dulah", "Biru", "Coklat", "Sandal"], "ngatijo": [2, "Ngatijo", "Putih", "Sarung", "Sandal"],
	"parlin": [1, "Parlin", "Hijau", "Celana", "Sepatu"], "bakri": [1, "Bakri", "Putih", "Sarung", "Sandal"], "tumino": [2, "Tumino", "Batik", "Celana", "Sandal"],
	"usman": [2, "Usman", "Biru", "Celana", "Sandal"], "marsan": [3, "Marsan", "Hijau", "Pendek", "Sepatu"], "giran": [1, "Giran", "Kerja", "Celana", "Bot"],
	"rusli": [2, "Rusli", "Safari", "Coklat", "Sepatu"], "paimin": [3, "Paimin", "Merah", "Celana", "Sepatu"], "hotman": [1, "Hotman", "Batik2", "Celana", "Sepatu"],
	"jumadi": [3, "Jumadi", "Kemeja", "Celana", "Sepatu"], "sahrul": [2, "Sahrul", "Merah", "Pendek", "Sandal"],
	"yanto": [1, "Yanto", "Biru", "Celana", "Sandal"], "yanto_tua": [1, "Yanto_Tua", "Supir", "Celana", "Sandal"], "supir": [1, "Yanto_Tua", "Supir", "Celana", "Sandal"],
	"gunadi": [3, "Gunadi", "Safari", "Celana", "Sepatu"], "rendi": [3, "Rendi", "Jaket", "Celana", "Sepatu"],
	"ibu": [1, "Ibu", "Daster", "", "Sandal"], "ibu_tua": [1, "Ibu_Tua", "Daster2", "", "Sandal"], "ratna": [3, "Ratna", "Blus", "Jin", "Sepatu"],
	# keluarga yang datang pada 17 Agustus 2009
	"sri": [2, "Sri", "Kebaya", "", "Sandal"], "rohim": [2, "Rohim", "Kotak", "Jin", "Sepatu"], "rahmat": [2, "Rahmat", "Hijau", "Jin", "Sandal"],
	"opung": [1, "Opung", "Kebaya3", "", "Sandal"], "aisyah": [1, "Aisyah", "Gamis2", "", "Sandal"], "agus": [2, "Agus", "Kemeja", "Coklat", "Sepatu"],
	"halimah": [2, "Halimah", "Gamis", "", "Sandal"], "giarto": [2, "Giarto", "Putih", "Jin", "Sandal"], "bapak_marsan": [3, "Bapak_Marsan", "Hijau", "Pendek", "Sepatu"],
	"lastri": [1, "Lastri", "Lurik", "Rok2", "Sandal"], "nur": [2, "Nur", "Daster3", "", "Sandal"], "hasan": [2, "Kembar", "Merah", "Pendek", "Sandal"],
	"husin": [2, "Kembar", "Biru", "Pendek", "Sandal"], "sari": [3, "Sari", "Blus2", "Rok", "Sepatu"], "tio": [1, "Tio", "Blus4", "Rok", "Sepatu"],
	"mak_ijah": [3, "Mak_Ijah", "Kebaya2", "", "Sandal"], "bagus": [1, "Bagus", "Biru", "Pendek", "Sepatu"], "endang": [1, "Endang", "Blus3", "Rok", "Sepatu"],
	"dewi": [1, "Dewi", "Blus4", "Rok", "Sepatu"],
}
## Yang tidak setinggi orang dewasa kebanyakan.
const UKURAN := {
	"hasan": 0.8, "husin": 0.8, "bagus": 0.75, "sari": 0.88, "dewi": 0.7, "opung": 0.9, "mak_ijah": 0.92, "sri": 0.94, "halimah": 0.95, "nur": 0.95,
	"aisyah": 0.95, "lastri": 0.94, "ratna": 0.95, "tio": 0.95, "endang": 0.96, "ibu": 0.95, "ibu_tua": 0.94,
}
const SEKALI: Array[String] = []

var siapa := ""
var laju := 1.5
var _anim: AnimationPlayer
var _gerak := ""
var _tuju := Vector3.INF
var _hadap := Vector3.INF
var _lihat_pemain := false             # menoleh ke pemain kalau ia dekat
var _dasar := 0.0
var _siklus := 0.0
var _sunyi := false
var _y_lantai := NAN
signal sampai


## seragam: "" pakaian sehari-hari, "kerja" baju kerja pabrik dan sepatu bot. t: dari kelas turunannya.
static func buat(nama: String, seragam: String = "", t: Tokoh = null) -> Tokoh:
	if t == null:
		t = Tokoh.new()
	t.siapa = nama
	t.name = nama.capitalize().replace(" ", "")
	var m := Aset.buat(MODEL)
	t.add_child(m)
	m.scale = Vector3.ONE * t.tinggi()
	var r: Array = RUPA[nama]
	var pakai := {"Kulit_%d" % r[0]: true, "Kepala_" + str(r[1]): true}
	if r[3] == "":
		pakai["Badan_" + str(r[2])] = true
	else:
		pakai["Atas_" + (str(r[2]) if seragam != "kerja" else "Kerja")] = true
		pakai["Bawah_" + (str(r[3]) if seragam != "kerja" else ("Coklat" if nama in ["dulah", "parlin", "jumadi", "usman"] else "Celana"))] = true
	pakai["Kaki_" + (str(r[4]) if seragam != "kerja" else "Bot")] = true
	for g: Node in m.find_children("*", "MeshInstance3D", true, false):
		if not pakai.has(str(g.name)):
			g.get_parent().remove_child(g)
			g.free()
	t._anim = m.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if t._anim:
		t._anim.playback_default_blend_time = 0.25
		for n in t._anim.get_animation_list():
			t._anim.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	return t


## Tinggi badannya, 1 untuk orang dewasa.
func tinggi() -> float:
	return UKURAN.get(siapa, 1.0)


func _ready() -> void:
	add_to_group("tokoh")
	if _gerak == "":
		main("Diam")


# ===================== GERAK =====================
func main(gerak: String, cepat: float = 1.0) -> void:
	if _anim == null or not _anim.has_animation(gerak):
		return
	_anim.speed_scale = cepat
	if _gerak == gerak and _anim.is_playing():
		return
	_gerak = gerak
	_anim.play(gerak)
	# orang yang bergerak sama tidak boleh serempak
	_anim.seek(fposmod(hash(siapa) * 0.137, maxf(_anim.current_animation_length, 0.1)), true)


func gerak() -> String:
	return _gerak


## Pindah seketika. putar dalam radian; 0 menghadap +z.
func taruh(t: Vector3, putar: float, gerak_: String = "Diam") -> void:
	position = t
	rotation.y = putar
	_dasar = putar
	_tuju = Vector3.INF
	_hadap = Vector3.INF
	main(gerak_)
	if is_inside_tree():
		reset_physics_interpolation()


## Berjalan lurus ke t, lalu memancarkan "sampai". Rutenya disusun oleh yang memanggil.
func pergi(t: Vector3, laju_: float = 1.5, gerak_: String = "") -> void:
	_tuju = t
	laju = laju_
	_hadap = Vector3.INF
	main(gerak_ if gerak_ != "" else ("Lari" if laju_ > 3.2 else "Jalan"), laju_ / (4.4 if laju_ > 3.2 else 1.25))


## Beberapa titik berurutan. Bisa ditunggu.
func susuri(titik: Array, laju_: float = 1.5, gerak_: String = "") -> void:
	for t: Vector3 in titik:
		if not is_inside_tree():
			return
		pergi(t, laju_, gerak_)
		await sampai


func berhenti(gerak_: String = "Diam") -> void:
	_tuju = Vector3.INF
	main(gerak_)


func hadap_ke(t: Vector3) -> void:
	_hadap = t


## Menoleh ke pemain selama ia di dekatnya.
func perhatikan(ya: bool = true) -> void:
	_lihat_pemain = ya


func _physics_process(delta: float) -> void:
	if _tuju != Vector3.INF:
		var ke := _tuju - position
		ke.y = 0.0
		var d := ke.length()
		if d < laju * delta + 0.02:
			position = Vector3(_tuju.x, position.y, _tuju.z)
			_tuju = Vector3.INF
			_dasar = rotation.y
			main("Diam")
			sampai.emit()
		else:
			position += ke / d * laju * delta
			rotation.y = rotate_toward(rotation.y, atan2(ke.x, ke.z), 7.0 * delta)
			_langkah(delta)
		_ikuti_lantai(delta)
		return
	if _lihat_pemain and Jelajah.ini and Jelajah.ini.badan:
		var p := Jelajah.ini.badan.global_position
		_hadap = p if p.distance_to(global_position) < 3.4 else Vector3.INF
	if _hadap != Vector3.INF:
		var ke := _hadap - global_position
		rotation.y = rotate_toward(rotation.y, atan2(ke.x, ke.z), 4.0 * delta)
	elif _lihat_pemain:
		rotation.y = rotate_toward(rotation.y, _dasar, 2.0 * delta)


func _ikuti_lantai(delta: float) -> void:
	var p := global_position
	var kecuali: Array[RID] = []
	if Jelajah.ini and Jelajah.ini.badan:
		kecuali.append(Jelajah.ini.badan.get_rid())
	var k := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.8, p + Vector3.DOWN * 2.0, Benda.LAPIS_DUNIA, kecuali))
	if k:
		global_position.y = lerpf(p.y, (k["position"] as Vector3).y, 1.0 - exp(-delta * 14.0))


func _langkah(delta: float) -> void:
	if _sunyi:
		return
	_siklus += delta
	var tempo := 0.52 if laju < 3.2 else 0.3
	if _siklus > tempo:
		_siklus -= tempo
		Bunyi.di(global_position, "langkah", -11.0 if laju < 3.2 else -5.0, 24.0, 0.95 + (hash(siapa) % 9) * 0.015)


# ===================== DIAJAK BICARA =====================
## Pasang ajakan "Bicara dengan ..." di badannya. pakai: func(). bisa: func() -> bool.
func ajak_bicara(pakai_: Callable, bisa_: Callable = Callable()) -> Perangkat:
	var p := Perangkat.baru(self, Vector3(0, 1.25 * tinggi(), 0.1), func(_p: PemainJelajah) -> String: return Cerita.t("bicara") % Naskah.nama(siapa),
		func(_p: PemainJelajah) -> void: pakai_.call(), Callable(), func(_p: PemainJelajah) -> bool: return not bisa_.is_valid() or bool(bisa_.call()))
	p.j_jari = 0.42
	p.j_jauh = 3.0
	return p


## Badan padat supaya pemain tidak berjalan menembusnya.
func padatkan(tinggi: float = 1.7) -> Tokoh:
	var b := StaticBody3D.new()
	b.collision_layer = Benda.LAPIS_BENDA
	b.collision_mask = 0
	var cs := CollisionShape3D.new()
	var s := CylinderShape3D.new()
	s.radius = 0.26
	s.height = tinggi
	cs.shape = s
	cs.position.y = tinggi * 0.5
	b.add_child(cs)
	add_child(b)
	return self


func mulut() -> Vector3:
	return global_position + Vector3.UP * tinggi() * (1.1 if _gerak in ["Duduk", "Sila", "Duduk_Tangga", "Makan", "Gitar", "Nyetir"] else 1.62)


## Sesuatu di tangan kirinya (tulang "Lentera"): senter, mikrofon, gelas.
## Tulang tangannya menunjuk ke bawah: putar (180, 0, 0) membuat bendanya tegak, dan y positif berarti turun.
func pegang(n: Node3D, geser: Vector3 = Vector3.ZERO, putar: Vector3 = Vector3.ZERO) -> void:
	for r in find_children("*", "Skeleton3D", true, false):
		var rangka := r as Skeleton3D
		for i in rangka.get_bone_count():
			if rangka.get_bone_name(i).begins_with("Lentera"):
				var tulang := BoneAttachment3D.new()
				rangka.add_child(tulang)
				tulang.bone_name = rangka.get_bone_name(i)
				tulang.add_child(n)
				n.position = geser
				n.rotation_degrees = putar
				return
	add_child(n)
	n.position = Vector3(0.3, 1.0, 0.2)
