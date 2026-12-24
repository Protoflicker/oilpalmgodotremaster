extends StaticBody3D
class_name Pondok
## Pondok (rumah/gubuk) si penghuni kebun di tengah peta (GDD: pria gila tinggal di pondok).
## Rupanya dari 3D Asset/Pondok.gltf; tabrakan, lampu, dan titik patroli dibuat di sini.
## Dinding memblokir garis pandang & gerak, jadi player bisa bersembunyi di balik/di dalamnya.

const MODEL: PackedScene = preload("res://3D Asset/Pondok.gltf")
const TERANG := 2.6                    # tenaga lampu bohlam di dalam pondok
const TERANG_LUAR := 1.7               # bohlam di atas pintu
const TEPI := 3.5                      # setengah lebar dan setengah dalamnya
const LUANG := 0.6                     # jarak badan penjaga dari dindingnya
## Sudut-sudut untuk berjalan mengitarinya. Sisi kanan lebih jauh karena gensetnya di sana.
const SUDUT: Array[Vector2] = [Vector2(-4.7, 4.7), Vector2(-4.7, -4.7), Vector2(6.6, -4.7), Vector2(6.6, 4.7)]

var lampu: OmniLight3D = null
var luar: OmniLight3D = null
var _sinar: Array[MeshInstance3D] = []
var menyala: bool = true
var _waktu := 0.0

func _ready() -> void:
	add_to_group("madman_home")
	collision_layer = 1
	collision_mask = 0
	_build()

## Mati bersama gensetnya: halaman dan ruangannya gelap.
func padamkan() -> void:
	menyala = false
	lampu.visible = false
	luar.visible = false

## 0..1: seberapa terang lampu pondok mengenai sebuah titik di halaman atau di dalamnya.
func cahaya_di(titik: Vector3) -> float:
	if not menyala:
		return 0.0
	var ke := Vector2(titik.x - luar.global_position.x, titik.z - luar.global_position.z)
	var ke_dalam := Vector2(titik.x - global_position.x, titik.z - global_position.z)
	return clampf(1.25 - minf(ke.length() / 8.0, ke_dalam.length() / 5.0), 0.0, 1.0)

## Titik yang harus didatangi dulu dalam perjalanan dari satu tempat ke tempat lain. Dindingnya
## hanya tembus di pintu, jadi masuk dan keluar lewat sana, dan selebihnya memutar lewat sudutnya.
func jalan_ke(dari: Vector3, tujuan: Vector3) -> Vector3:
	var a3 := to_local(dari)
	var b3 := to_local(tujuan)
	var a := Vector2(a3.x, a3.z)
	var b := Vector2(b3.x, b3.z)
	var luar_pintu := Vector2(0.0, TEPI + 1.4)
	var dalam_pintu := Vector2(0.0, TEPI - 1.1)
	var segaris := absf(a.x) < 0.3
	# di ambang pintu masih dihitung di dalam sampai badannya lepas dari kusennya
	var aku_dalam := _di_dalam(a) or (absf(a.x) < 0.85 and a.y >= TEPI and a.y < TEPI + LUANG + 0.2 and not _di_dalam(b))
	if aku_dalam and _di_dalam(b):
		return tujuan
	var t: Vector2
	if aku_dalam:
		t = luar_pintu if segaris else dalam_pintu
	elif not _di_dalam(b):
		t = _memutar(a, b)
	elif segaris and a.y > TEPI:
		t = dalam_pintu
	else:
		t = _memutar(a, luar_pintu)
	return tujuan if t == b else to_global(Vector3(t.x, a3.y, t.y))

func _di_dalam(titik: Vector2) -> bool:
	return absf(titik.x) < TEPI and absf(titik.y) < TEPI

## Titik pertama di jalan terpendek dari a ke b yang tidak menembus pondok.
func _memutar(a: Vector2, b: Vector2) -> Vector2:
	if not _terhalang(a, b):
		return b
	var baik := b
	var pendek := INF
	for i in SUDUT.size():
		if _terhalang(a, SUDUT[i]):
			continue
		var sisa := INF
		if not _terhalang(SUDUT[i], b):
			sisa = SUDUT[i].distance_to(b)
		else:
			for j: int in [(i + 1) % 4, (i + 3) % 4]:
				if not _terhalang(SUDUT[j], b):
					sisa = minf(sisa, SUDUT[i].distance_to(SUDUT[j]) + SUDUT[j].distance_to(b))
		var panjang := a.distance_to(SUDUT[i]) + sisa
		if panjang < pendek:
			pendek = panjang
			baik = SUDUT[i]
	return baik

func _terhalang(a: Vector2, b: Vector2) -> bool:
	# ujung yang sudah menempel di dinding tidak dihitung, supaya ia bisa melepaskan diri
	var kotak := Rect2(-TEPI, -TEPI, TEPI * 2.0, TEPI * 2.0).grow(0.5)
	if kotak.has_point(a) or kotak.has_point(b):
		kotak = kotak.grow(-0.45)
	for i in 4:
		var s := [kotak.position, kotak.position + Vector2(kotak.size.x, 0.0), kotak.end, kotak.position + Vector2(0.0, kotak.size.y)]
		if Geometry2D.segment_intersects_segment(a, b, s[i], s[(i + 1) % 4]) != null:
			return true
	return false

func _process(delta: float) -> void:
	if not menyala:
		return
	# Listrik dari genset tua: bohlam berkedip kecil dan sesekali nyaris padam.
	_waktu += delta
	var kedip := 0.94 + 0.06 * sin(_waktu * 23.0) * sin(_waktu * 3.1)
	if fposmod(sin(floorf(_waktu * 9.0) * 12.9898) * 43758.5453, 1.0) < 0.035:
		kedip = 0.35
	lampu.light_energy = TERANG * kedip
	luar.light_energy = TERANG_LUAR * kedip
	for s in _sinar:
		(s.material_override as ShaderMaterial).set_shader_parameter("isi", kedip)

func _build() -> void:
	add_child(MODEL.instantiate())

	var w := 7.0
	var d := 7.0
	var h := 3.2
	var t := 0.25
	var door := 1.7

	# Lantai & atap
	_box(Vector3(w, t, d), Vector3(0, t * 0.5, 0))
	_box(Vector3(w + 0.8, t, d + 0.8), Vector3(0, h, 0))

	# Dinding belakang & samping
	_box(Vector3(w, h, t), Vector3(0, h * 0.5, -d * 0.5))
	_box(Vector3(t, h, d), Vector3(-w * 0.5, h * 0.5, 0))
	_box(Vector3(t, h, d), Vector3(w * 0.5, h * 0.5, 0))

	# Dinding depan dengan celah pintu di tengah
	var seg := (w - door) * 0.5
	_box(Vector3(seg, h, t), Vector3(-(door * 0.5 + seg * 0.5), h * 0.5, d * 0.5))
	_box(Vector3(seg, h, t), Vector3(door * 0.5 + seg * 0.5, h * 0.5, d * 0.5))
	# Ambang atas pintu. Di gambarnya 2,3 m; di sini lebih tinggi supaya kepala penjaga tidak tersangkut.
	var lintel := h - 2.6
	_box(Vector3(door, lintel, t), Vector3(0, h - lintel * 0.5, d * 0.5))

	# Lantainya setinggi satu undakan, terlalu tinggi bagi kaki penjaga: landaian di depan pintu.
	var landai := CollisionShape3D.new()
	var papan := BoxShape3D.new()
	papan.size = Vector3(door, 0.1, 1.05)
	landai.shape = papan
	landai.rotation.x = atan2(t, 1.0)
	landai.position = Vector3(0, t * 0.5 - 0.05, d * 0.5 + t * 0.5 + 0.5)
	add_child(landai)

	# Papan dinding tidak rapat, jadi cahaya lampu bocor keluar dan bergaris di halaman.
	lampu = OmniLight3D.new()
	lampu.light_color = Color(1.0, 0.60, 0.26)
	lampu.light_energy = TERANG
	lampu.omni_range = 13.0
	lampu.shadow_enabled = true
	lampu.position = Vector3(0, h - 0.72, 0)
	add_child(lampu)

	# Bohlam kedua di luar pintu: cahaya inilah yang terlihat dari jalan.
	luar = OmniLight3D.new()
	luar.light_color = lampu.light_color
	luar.light_energy = TERANG_LUAR
	luar.omni_range = 8.5
	luar.position = Vector3(1.28, 2.5, 4.06)
	add_child(luar)
	for pasangan in [[lampu, 0.8], [luar, 1.25]]:
		var s := Cukil.sinar(Color(1.0, 0.70, 0.34), pasangan[1])
		(pasangan[0] as Node3D).add_child(s)
		_sinar.append(s)

	# Marker patroli di depan pintu (penghuni kebun "menjaga" rumahnya).
	var m := Marker3D.new()
	m.add_to_group("patrol_point")
	m.position = Vector3(0, 0.5, d * 0.5 + 2.5)
	add_child(m)

func _box(size: Vector3, pos: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	cs.position = pos
	add_child(cs)
