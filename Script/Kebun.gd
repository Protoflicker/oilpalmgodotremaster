class_name Kebun
extends Node3D
## Kebun sawit di sekeliling tempat-tempat yang bisa didatangi: tanahnya sendiri, barisan sawit di
## lereng, piringan di pangkal pohon, tumpukan pelepah, rumput, kali, dan pagar batas.
##
## Bentuk tanahnya dari Medan.gd. Sawitnya ditanam segitiga seperti di kebun sungguhan, dan setiap
## dua baris ada pasar pikul, jalan sempit untuk memanggul buah. Semua digambar dengan MultiMesh per
## petak supaya ringan; tabrakan batang memakai satu StaticBody3D per petak.
##
## Cara pakai: siapkan() lalu bangun(). Lihat Halaman.gd dan LatarMenu.gd.

const ASET := "res://3D Asset/"

const TANAM_X := 9.4                  # jarak sawit dalam satu baris (m)
const TANAM_Z := 8.2                  # jarak antarbaris
const PETAK := 20.0                   # ukuran petak MultiMesh (m)
const JARAK_DEKAT := 34.0             # di dalam jarak ini dipakai model rinci

const PETA_ASAL := Vector2(-256.0, -128.0)
const PETA_UKURAN := Vector2(512.0, 200.0)
const PETA_SKALA := 4.0               # piksel per meter
const LANTAI_PABRIK := Rect2(-51.4, -78.4, 18.8, 12.8)   # selagi pabriknya bekerja tidak ada rumput di dalamnya
const LAPANGAN := Rect2(-57.0, -9.0, 35.0, 23.5)          # rumputnya dipotong untuk 17 Agustus 1998

# Isi peta tanah (dibaca Art/cukil_tanah.gdshader): merah = tanah terbuka, hijau = bekas roda,
# biru = air, alfa = goresan searah utara-selatan.
const TANAH := Color(1, 0, 0, 0)
const TANAH_US := Color(1, 0, 0, 1)
const RODA := Color(1, 1, 0, 0)
const RODA_US := Color(1, 1, 0, 1)
const AIR := Color(0, 0, 1, 0)
const HIJAU := Color(0, 0, 0, 0)

var jarak_kabut: float = 90.0         # setelah jarak ini semuanya sudah larut dalam kabut
var batas := Rect2(-64, -94, 128, 145)

var _acak := RandomNumberGenerator.new()
var _pohon: Array[Dictionary] = []         # {pos, luar}
var _sela: Array[Vector2] = []             # titik kosong di antara empat sawit
var _kosong: Array[Vector3] = []           # x, z, jari-jari yang harus dibiarkan terbuka
var _lapang: Array[Rect2] = []             # tanpa sawit: halaman, lapangan, bangunan
var _halaman: Array[Rect2] = []            # tanah gundul di sekitar bangunan
var _setapak: Array = []                   # jalan setapak: [titik-titik Vector2, lebarnya]
var _lubang := Rect2()                     # lubang di permukaan tanah untuk ruang bawah tanah
var _peta: Image


## opsi: jarak_kabut, benih, batas (Rect2 x, z), kosong (Array[Vector3] x, z, jari-jari),
## lapang dan halaman (Array[Rect2]), setapak, lubang (Rect2).
func siapkan(opsi: Dictionary) -> void:
	Medan.siapkan()
	jarak_kabut = opsi.get("jarak_kabut", 90.0)
	batas = opsi.get("batas", batas)
	_acak.seed = int(opsi.get("benih", 1998))
	_kosong.assign(opsi.get("kosong", []))
	_lapang.assign(opsi.get("lapang", []))
	_halaman.assign(opsi.get("halaman", []))
	_setapak = opsi.get("setapak", [])
	_lubang = opsi.get("lubang", Rect2())
	_tanam()


func _tanam() -> void:
	_pohon.clear()
	_sela.clear()
	for i in range(-24, 23):
		var z := -8.0 + TANAM_Z * i
		for k in range(-21, 22):
			var x := TANAM_X * k + (TANAM_X * 0.5 if i % 2 else 0.0) + 1.5
			var p := Vector2(x, z)
			var tepi := maxf(maxf(batas.position.x - x, x - batas.end.x), maxf(batas.position.y - z, z - batas.end.y))
			if tepi > 78.0 or (tepi > 40.0 and _acak.randf() < 0.45) or _di_hutan(x, z, tepi):
				continue
			if tepi < -6.0 and boleh(p + Vector2(TANAM_X * 0.5, TANAM_Z * 0.33), 2.0):
				_sela.append(p + Vector2(TANAM_X * 0.5, TANAM_Z * 0.33))
			if absf(tepi) < 1.8 or not boleh(p, 1.4) or Medan.terjal(x, z) > 0.62:
				continue
			_pohon.append({"pos": Medan.di(x, z, -0.05), "luar": tepi > 0.0})


## Tidak menutupi apa pun yang dilewati atau dipakai orang.
func boleh(p: Vector2, tambahan: float) -> bool:
	if absf(p.y - Medan.JALAN_BESAR) < 8.6 + tambahan * 0.5 or Medan.jarak_kali(p.x, p.y) < 4.2 + tambahan:
		return false
	for k in _kosong:
		if Vector2(p.x - k.x, p.y - k.y).length() < k.z + tambahan:
			return false
	for h in _lapang:
		if h.grow(tambahan).has_point(p):
			return false
	for h in _halaman:
		if h.grow(tambahan).has_point(p):
			return false
	return jarak_setapak(p) > tambahan


## Dari titik ini ke tepi jalan terdekat; nol atau kurang berarti di atas jalannya.
func jarak_setapak(p: Vector2) -> float:
	var hasil := 99.0
	for j: Array in _setapak:
		var titik: PackedVector2Array = j[0]
		for i in titik.size() - 1:
			hasil = minf(hasil, Geometry2D.get_closest_point_to_segment(p, titik[i], titik[i + 1]).distance_to(p) - float(j[1]) * 0.5)
	return hasil


## Gambar semuanya. Dipanggil sekali.
func bangun() -> void:
	var mulai := Time.get_ticks_msec()
	_lukis_peta()
	_tanah()
	_air()
	_barisan()
	_hutan()
	_tumpukan_dan_tumbang()
	_rumput()
	_batas_dan_papan()
	print("Kebun: ", _pohon.size(), " sawit, ", get_child_count(), " node, ", Time.get_ticks_msec() - mulai, " ms")


# ===================== PETA TANAH =====================
func _kotak(x0: float, z0: float, x1: float, z1: float, warna: Color) -> void:
	var a := (Vector2(x0, z0) - PETA_ASAL) * PETA_SKALA
	var b := (Vector2(x1, z1) - PETA_ASAL) * PETA_SKALA
	_peta.fill_rect(Rect2i(Vector2i(a.round()), Vector2i((b - a).round())), warna)


func _cap_bulat(jari: float) -> Image:
	var s := int(ceil(jari * PETA_SKALA)) * 2 + 1
	var im := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var c := Vector2(s, s) * 0.5
	for y in s:
		for x in s:
			if (Vector2(x + 0.5, y + 0.5) - c).length() <= jari * PETA_SKALA:
				im.set_pixel(x, y, Color.WHITE)
	return im


func _warna_cap(cap: Image, warna: Color) -> Image:
	var w := Image.create(cap.get_width(), cap.get_height(), false, Image.FORMAT_RGBA8)
	w.fill(warna)
	return w


func _bulat(cap: Image, warna: Image, p: Vector2) -> void:
	var q := Vector2i(((p - PETA_ASAL) * PETA_SKALA).round()) - cap.get_size() / 2
	_peta.blit_rect_mask(warna, cap, Rect2i(Vector2i.ZERO, cap.get_size()), q)


## Pita sepanjang garis patah; geser: sekian meter ke kanan arah jalannya.
func _pita(titik: PackedVector2Array, lebar: float, warna: Color, geser: float = 0.0, kasar: float = 0.12) -> void:
	var cap := _cap_bulat(lebar * 0.5)
	var w := _warna_cap(cap, warna)
	for i in titik.size() - 1:
		var arah := (titik[i + 1] - titik[i]).normalized()
		var samping := Vector2(-arah.y, arah.x) * geser
		var n := maxi(int(titik[i].distance_to(titik[i + 1]) / 0.3), 1)
		for k in n + 1:
			_bulat(cap, w, titik[i].lerp(titik[i + 1], float(k) / n) + samping + Vector2(_acak.randf_range(-kasar, kasar), _acak.randf_range(-kasar, kasar)))


func _lukis_peta() -> void:
	var u := Vector2i(PETA_UKURAN * PETA_SKALA)
	_peta = Image.create(u.x, u.y, false, Image.FORMAT_RGBA8)
	_peta.fill(HIJAU)
	# pasar pikul di antara setiap dua baris
	for i in range(-12, 8, 2):
		var z := -8.0 + TANAM_Z * (i + 0.5)
		var x := batas.position.x + 4.0
		while x < batas.end.x - 4.0:
			if boleh(Vector2(x, z), 1.0) and Medan.terjal(x, z) < 0.5:
				_kotak(x, z - 0.5, x + 1.0, z + 0.5, TANAH)
			x += 1.0
	# piringan: setiap pohon berdiri di lingkaran yang bersih dari rumput
	var cap := _cap_bulat(1.5)
	var w := _warna_cap(cap, TANAH)
	for d in _pohon:
		_bulat(cap, w, Vector2(d["pos"].x, d["pos"].z))

	# jalan besar, paritnya, dan bekas rodanya
	var kiri := PETA_ASAL.x
	var kanan := PETA_ASAL.x + PETA_UKURAN.x
	var s := Medan.JALAN_BESAR
	for sisi: float in [-1.0, 1.0]:
		_kotak(kiri, s + sisi * 6.5 - 0.42, kanan, s + sisi * 6.5 + 0.42, AIR)
	_kotak(kiri, s - 3.6, kanan, s + 3.6, TANAH)
	_kotak(-7.0, s - 8.0, 5.0, s + 3.0, TANAH)               # gorong-gorong menutup parit di pertigaan
	_kotak(8.0, s - 8.0, 17.0, s - 3.0, TANAH)               # dan di depan halte
	_kotak(26.0, s - 8.0, 35.0, s - 3.0, TANAH)              # dan di depan kantor timbang
	_kotak(-17.6, s - 8.0, -10.4, s - 3.0, TANAH)            # dan di depan warung
	for o: float in [-1.75, -0.75, 0.55, 1.6]:
		_kotak(kiri, s + o - 0.22, kanan, s + o + 0.22, RODA)
	# halaman gundul, tepinya tidak rata
	for h in _halaman:
		var z := h.position.y
		while z < h.end.y:
			var p := minf(_acak.randf_range(0.7, 2.0), h.end.y - z)
			_kotak(h.position.x - _acak.randf_range(-0.7, 0.8), z, h.end.x + _acak.randf_range(-0.7, 0.8), z + p, TANAH)
			z += p
	for j: Array in _setapak:
		_pita(j[0], j[1], TANAH_US)
	# jalan naik: bekas roda truk dari zaman pabriknya masih jalan
	var naik := PackedVector2Array()
	for p: Vector3 in Medan.JALAN_NAIK:
		naik.append(Vector2(p.x, p.z))
	for o: float in ([-0.95, 0.85] if not _setapak.is_empty() else []):
		_pita(naik, 0.5, RODA_US, o, 0.04)
	# tepi kali dan kolam: lumpur
	for j in Medan.BARIS:
		for i in Medan.KOLOM:
			var x := Medan.ASAL.x + i
			var z := Medan.ASAL.y + j
			if Medan.jarak_kali(x, z) < 2.6:
				_kotak(x - 0.5, z - 0.5, x + 0.5, z + 0.5, TANAH)


# ===================== TANAH DAN AIR =====================
func _tanah() -> void:
	var gambar := _peta.duplicate() as Image
	gambar.generate_mipmaps()
	var m := (load("res://Art/bahan/cukil_tanah.tres") as ShaderMaterial).duplicate() as ShaderMaterial
	m.set_shader_parameter("denah", ImageTexture.create_from_image(gambar))
	m.set_shader_parameter("denah_area", Vector4(PETA_ASAL.x, PETA_ASAL.y, 1.0 / PETA_UKURAN.x, 1.0 / PETA_UKURAN.y))
	m.set_shader_parameter("rain", Cukil.aktif.get("hujan", 0.0))
	# Petaknya kecil karena satu mesh hanya boleh terkena delapan lampu.
	var badan := StaticBody3D.new()
	badan.name = "BadanTanah"
	badan.collision_layer = 1
	badan.collision_mask = 0
	badan.add_to_group("bangunan")
	badan.add_to_group("tanah")
	add_child(badan)
	var n := Vector2i(int((Medan.KOLOM - 1) / PETAK), int((Medan.BARIS - 1) / PETAK))
	for i in n.x:
		for j in n.y:
			var r := Rect2(Medan.ASAL + Vector2(i, j) * PETAK, Vector2(PETAK, PETAK))
			var c := Vector3(r.get_center().x, 0.0, r.get_center().y)
			var mesh := Medan.mesh_petak(r, c, _lubang)
			_bidang_tanah(mesh, m, c)
			if r.intersects(batas.grow(2.0)):
				var cs := CollisionShape3D.new()
				cs.shape = mesh.create_trimesh_shape()
				cs.position = c
				badan.add_child(cs)
	var besar := Vector2(100.0, 160.0)     # kelipatan sel Medan, supaya titiknya jatuh di kisi yang sama
	for i in 6:
		for j in 4:
			var r := Rect2(Medan.LUAR.position + Vector2(i, j) * besar, besar)
			var c := Vector3(r.get_center().x, 0.0, r.get_center().y)
			var mesh := Medan.mesh_luar(r, c)
			if mesh:
				_bidang_tanah(mesh, m, c)


func _bidang_tanah(mesh: Mesh, bahan: Material, pusat: Vector3) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "Tanah"
	mi.mesh = mesh
	mi.material_override = bahan
	mi.position = pusat
	add_child(mi, true)


## Kali dan kolam limbah. Di dalamnya langkah jadi berat dan berbunyi.
func _air() -> void:
	var daftar := [[Medan.mesh_air(), Vector4(0.10, 0.17, 0.22, 0.35)]]
	for c: Vector3 in Medan.KOLAM:
		daftar.append([Medan.mesh_kolam(c), Vector4(0.33, 0.31, 0.16, 0.9)])
	for d: Array in daftar:
		var m := (load("res://Art/bahan/cukil_air.tres") as ShaderMaterial).duplicate() as ShaderMaterial
		m.set_shader_parameter("keruh", d[1])
		m.set_shader_parameter("rain", Cukil.aktif.get("hujan", 0.0))
		var mi := MeshInstance3D.new()
		mi.name = "Air"
		mi.mesh = d[0]
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi, true)


# ===================== PENEMPATAN =====================
static func ambil_mesh(nama: String) -> Mesh:
	var ps := load(ASET + nama) as PackedScene
	var n := ps.instantiate()
	var mi := n.find_children("*", "MeshInstance3D", true, false)
	var hasil: Mesh = (mi[0] as MeshInstance3D).mesh if mi.size() > 0 else null
	n.free()
	return hasil


func _petak_dari(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / PETAK), floori(p.z / PETAK))


func _pusat(k: Vector2i) -> Vector3:
	return Vector3((k.x + 0.5) * PETAK, 0.0, (k.y + 0.5) * PETAK)


## Kelompokkan daftar Transform3D (koordinat dunia) per petak, satu MultiMesh untuk tiap petak.
func sebar(nama: String, mesh: Mesh, daftar: Array[Transform3D], dari: float, sampai: float, bayangan: bool) -> void:
	var petak := {}
	for t in daftar:
		var k := _petak_dari(t.origin)
		if not petak.has(k):
			petak[k] = []
		petak[k].append(t)
	for k: Vector2i in petak:
		var c := _pusat(k)
		var isi := PackedFloat32Array()
		for t: Transform3D in petak[k]:
			var b := t.basis
			isi.append_array(PackedFloat32Array([
				b.x.x, b.y.x, b.z.x, t.origin.x - c.x,
				b.x.y, b.y.y, b.z.y, t.origin.y - c.y,
				b.x.z, b.y.z, b.z.z, t.origin.z - c.z]))
		_petak_mesh(nama, mesh, isi, c, dari, sampai, bayangan)


func _petak_mesh(nama: String, mesh: Mesh, isi: PackedFloat32Array, pusat: Vector3, dari: float, sampai: float, bayangan: bool) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = isi.size() / 12
	mm.buffer = isi
	var mi := MultiMeshInstance3D.new()
	mi.name = nama
	mi.multimesh = mm
	mi.position = pusat
	mi.visibility_range_begin = dari
	mi.visibility_range_end = sampai
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bayangan else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi, true)


func _barisan() -> void:
	var semua: Array[Transform3D] = []
	var badan := {}
	var batang := CylinderShape3D.new()
	batang.radius = 0.55
	batang.height = 5.0
	for d in _pohon:
		var p: Vector3 = d["pos"] + Vector3(_acak.randf_range(-0.3, 0.3), 0.0, _acak.randf_range(-0.3, 0.3))
		var b := Basis(Vector3.UP, _acak.randf() * TAU) * Basis(Vector3.RIGHT, _acak.randf_range(-0.07, 0.07))
		semua.append(Transform3D(b.scaled(Vector3(1, _acak.randf_range(0.92, 1.12), 1) * _acak.randf_range(0.86, 1.14)), p))
		if d["luar"]:
			continue
		var k := _petak_dari(p)
		if not badan.has(k):
			var sb := StaticBody3D.new()
			sb.name = "Batang"
			sb.add_to_group("batang")          # pemain menyisir batang, tidak berhenti di depannya
			sb.collision_layer = 1
			sb.collision_mask = 0
			sb.position = _pusat(k)
			badan[k] = sb
		var sb2: StaticBody3D = badan[k]
		var pemilik := sb2.create_shape_owner(sb2)
		sb2.shape_owner_set_transform(pemilik, Transform3D(Basis(), p - sb2.position + Vector3(0, 2.0, 0)))
		sb2.shape_owner_add_shape(pemilik, batang)
	for k: Vector2i in badan:
		add_child(badan[k], true)
	sebar("SawitDekat", ambil_mesh("Sawit_Baris.gltf"), semua, 0.0, JARAK_DEKAT, true)
	sebar("SawitJauh", ambil_mesh("Sawit_Baris_Jauh.gltf"), semua, JARAK_DEKAT, jarak_kabut * 1.05 + 14.0, true)


## Di punggung bukit utara dan di sisi luar yang curam sawitnya berhenti dan hutan dimulai.
func _di_hutan(x: float, z: float, tepi: float) -> bool:
	return tepi > 0.0 and absf(z - Medan.JALAN_BESAR) > 26.0 and (z < batas.position.y - 3.0 or tepi > 26.0 + 9.0 * sin(x * 0.07 + z * 0.05))


func _hutan() -> void:
	var per: Array = [[], [], []]
	var z := batas.position.y - 86.0
	while z < batas.end.y + 80.0:
		var x := batas.position.x - 86.0
		while x < batas.end.x + 86.0:
			var p := Vector2(x + _acak.randf_range(-2.6, 2.6), z + _acak.randf_range(-2.6, 2.6))
			var tepi := maxf(maxf(batas.position.x - p.x, p.x - batas.end.x), maxf(batas.position.y - p.y, p.y - batas.end.y))
			if _di_hutan(p.x, p.y, tepi) and tepi < 84.0 and Medan.jarak_kali(p.x, p.y) > 4.0:
				var s := _acak.randf_range(0.8, 1.35)
				(per[_acak.randi() % 3] as Array).append(Transform3D(Basis(Vector3.UP, _acak.randf() * TAU).scaled(Vector3(s, s * _acak.randf_range(0.9, 1.15), s)), Medan.di(p.x, p.y, -0.2)))
			x += 7.4
		z += 7.0
	for i in 3:
		var daftar: Array[Transform3D] = []
		daftar.assign(per[i])
		sebar("Hutan", ambil_mesh("Rumah/Pohon_Hutan_%s.gltf" % "ABC"[i]), daftar, 0.0, jarak_kabut * 1.05 + 30.0, false)


func _tumpukan_dan_tumbang() -> void:
	var tumpuk: Array[Transform3D] = []
	for i in range(-11, 7, 2):
		var z := -8.0 + TANAM_Z * (i + 0.5)
		var x := batas.position.x + 6.0
		while x < batas.end.x - 6.0:
			var p := Vector2(x + _acak.randf_range(-0.8, 0.8), z + _acak.randf_range(-0.5, 0.5))
			if boleh(p, 3.0) and _acak.randf() < 0.75 and Medan.terjal(p.x, p.y) < 0.45:
				var t := Medan.membentang(p - Vector2(1.6, 0.0), p + Vector2(1.6, 0.0))
				tumpuk.append(Transform3D(t.basis * Basis(Vector3.UP, _acak.randf_range(-0.14, 0.14) + (PI if _acak.randf() < 0.5 else 0.0)), t.origin))
			x += TANAM_X if _acak.randf() < 0.7 else 5.6
	sebar("Tumpukan", ambil_mesh("Tumpukan_Pelepah.gltf"), tumpuk, 0.0, 75.0, true)

	# beberapa sawit tumbang yang dibiarkan, menghalangi jalur
	var tumbang: Array[Transform3D] = []
	var calon := _sela.duplicate()
	var bentuk := BoxShape3D.new()
	bentuk.size = Vector3(6.3, 0.75, 0.8)
	for n in 8:
		if calon.is_empty():
			break
		var p: Vector2 = calon.pop_at(_acak.randi() % calon.size())
		if not boleh(p, 4.0):
			continue
		var arah := Vector2.from_angle(_acak.randf_range(-0.6, 0.6)) * 2.6
		var t := Medan.membentang(p - arah, p + arah)
		tumbang.append(t)
		var sb := StaticBody3D.new()
		sb.name = "Tumbang"
		sb.collision_layer = 1
		sb.collision_mask = 0
		sb.add_to_group("bangunan")
		sb.transform = t
		var cs := CollisionShape3D.new()
		cs.shape = bentuk
		cs.position = Vector3(0, 0.37, 0)
		sb.add_child(cs)
		add_child(sb, true)
	sebar("SawitTumbang", ambil_mesh("Sawit_Tumbang.gltf"), tumbang, 0.0, 75.0, true)


func _rumput() -> void:
	var mesh := {"Rumput": ambil_mesh("Rumput.gltf"), "Pakis": ambil_mesh("Pakis.gltf"), "Ilalang": ambil_mesh("Ilalang.gltf")}
	var per_petak := int(PETAK * PETAK * 0.60)
	for kx in range(floori(batas.position.x / PETAK) - 1, ceili(batas.end.x / PETAK) + 1):
		for kz in range(floori((batas.position.y - 14.0) / PETAK), ceili((batas.end.y + 12.0) / PETAK)):
			var c := _pusat(Vector2i(kx, kz))
			var rumput := PackedFloat32Array()
			var pakis := PackedFloat32Array()
			var ilalang := PackedFloat32Array()
			for n in per_petak:
				var lx := _acak.randf_range(-PETAK * 0.5, PETAK * 0.5)
				var lz := _acak.randf_range(-PETAK * 0.5, PETAK * 0.5)
				var wx := c.x + lx
				var wz := c.z + lz
				var px := Vector2i((Vector2(wx, wz) - PETA_ASAL) * PETA_SKALA)
				if px.x < 5 or px.y < 5 or px.x >= _peta.get_width() - 5 or px.y >= _peta.get_height() - 5:
					continue
				var w := _peta.get_pixelv(px)
				if w.r > 0.4 or w.b > 0.4 or _lubang.has_point(Vector2(wx, wz)):
					continue
				if Halaman.tahun == 1998 and LANTAI_PABRIK.has_point(Vector2(wx, wz)):
					continue
				# tepi parit dan kali ditumbuhi ilalang
				var kali := Medan.jarak_kali(wx, wz)
				var basah := kali < 6.0 or _peta.get_pixel(px.x, px.y + 4).b > 0.4 or _peta.get_pixel(px.x, px.y - 4).b > 0.4
				var terjal := Medan.terjal(wx, wz)
				if terjal > 0.8:
					continue
				var r := _acak.randf()
				var a := _acak.randf() * TAU
				var s := _acak.randf_range(0.8, 1.35)
				var cs := cos(a) * s
				var sn := sin(a) * s
				if Halaman.tahun == 1998 and LAPANGAN.has_point(Vector2(wx, wz)):
					if r < 0.5:
						rumput.append_array(PackedFloat32Array([cs * 0.6, 0.0, sn * 0.6, lx, 0.0, s * 0.42, 0.0, Medan.tinggi(wx, wz) - 0.02, -sn * 0.6, 0.0, cs * 0.6, lz]))
					continue
				var satu := PackedFloat32Array([cs, 0.0, sn, lx, 0.0, s, 0.0, Medan.tinggi(wx, wz) - 0.02, -sn, 0.0, cs, lz])
				if (basah and r < 0.6) or (not basah and r > 0.785 and r <= 0.81):
					ilalang.append_array(satu)
				elif basah or r > 0.81 or terjal > 0.45:
					pakis.append_array(satu)
				else:
					rumput.append_array(satu)
			for d: Array in [["Rumput", rumput, 40.0], ["Pakis", pakis, 40.0], ["Ilalang", ilalang, 52.0]]:
				if (d[1] as PackedFloat32Array).size() > 0:
					_petak_mesh(d[0], mesh[d[0]], d[1], c, 0.0, d[2], false)


func _batas_dan_papan() -> void:
	var pagar: Array[Transform3D] = []
	var sudut := [batas.position, Vector2(batas.end.x, batas.position.y), batas.end, Vector2(batas.position.x, batas.end.y)]
	for i in 4:
		var a: Vector2 = sudut[i]
		var b: Vector2 = sudut[(i + 1) % 4]
		var arah := (b - a).normalized()
		var n := int(a.distance_to(b) / 5.0)
		for k in n:
			var p := a + arah * (k * 5.0)
			var q := p + arah * 5.0
			var tengah := (p + q) * 0.5
			if absf(tengah.y - Medan.JALAN_BESAR) < 6.0 or Medan.jarak_kali(tengah.x, tengah.y) < 4.0:
				continue
			pagar.append(Medan.membentang(p, q))
	sebar("Pagar", ambil_mesh("Pagar.gltf"), pagar, 0.0, 90.0, false)
	if Halaman.tahun == 1997:              # portal dan papan-papannya milik kebun
		return
	var putar := Basis(Vector3.UP, PI * 0.5)
	var portal: Array[Transform3D] = [
		Transform3D(putar, Vector3(batas.position.x, 0.0, Medan.JALAN_BESAR)), Transform3D(putar, Vector3(batas.end.x, 0.0, Medan.JALAN_BESAR))]
	sebar("Portal", ambil_mesh("Portal.gltf"), portal, 0.0, jarak_kabut, true)
	for d: Array in [["Papan_Blok_A1", 11.5, 4.5, 0.4], ["Papan_Blok_A2", 27.0, 5.0, -0.2], ["Papan_Blok_B1", -24.0, 35.0, PI], ["Papan_Blok_B2", 24.0, 35.2, PI], ["Papan_Larangan", -10.6, 17.6, 0.25],
			["Rumah_Burung_Hantu", -13.4, -20.5, 1.2], ["Rumah_Burung_Hantu", 38.0, -8.0, -0.4], ["Rumah_Burung_Hantu", -58.0, 22.0 - 5.0, 0.5], ["Rumah_Burung_Hantu", 24.0, -84.0, -0.8]]:
		_taruh(str(d[0]) + ".gltf", Medan.di(d[1], d[2]), d[3], jarak_kabut)


func _taruh(nama: String, pos: Vector3, putar_y: float, jauh: float) -> void:
	var n := (load(ASET + nama) as PackedScene).instantiate() as Node3D
	add_child(n, true)
	n.position = pos
	n.rotation.y = putar_y
	for mi in n.find_children("*", "GeometryInstance3D", true, false):
		(mi as GeometryInstance3D).visibility_range_end = jauh
