class_name Aset
extends RefCounted
## Mengambil model rumah dan halaman dari 3D Asset/Rumah, dan memberi tabrakan yang pas.
## Benda di dalam rumah memakai bahan "dalam", karena cahaya langit tidak sampai ke sana.

const FOLDER := "res://3D Asset/Rumah/"
const DALAM := "res://Art/bahan/cukil_dalam.tres"
const LUAR := "res://Art/bahan/cukil.tres"

## Lebar, tinggi, dalam. Dipakai untuk tabrakan, dan untuk balok pengganti kalau modelnya belum ada.
const UKURAN := {
	"Peti": Vector3(0.6, 0.6, 0.6), "Drum": Vector3(0.58, 0.9, 0.58), "Kursi": Vector3(0.42, 0.9, 0.44), "Kursi_Goyang": Vector3(0.65, 1.05, 0.9),
	"Kursi_Rotan": Vector3(0.72, 0.85, 0.72), "Meja_Tamu": Vector3(1.0, 0.42, 0.6), "Meja_Makan": Vector3(3.9, 0.76, 1.0), "Piring_Set": Vector3(0.36, 0.07, 0.3),
	"Meja_Kerja": Vector3(1.5, 0.76, 0.75), "Mesin_Tik": Vector3(0.38, 0.22, 0.34), "Rak_Buku": Vector3(1.2, 2.0, 0.34), "Lemari": Vector3(1.2, 2.0, 0.62),
	"Ranjang": Vector3(1.1, 0.55, 2.0), "Kompor": Vector3(1.0, 0.85, 0.6), "Meja_Dapur": Vector3(1.8, 0.86, 0.6), "Rak_Dapur": Vector3(1.3, 1.9, 0.38),
	"Bak_Mandi": Vector3(1.3, 0.85, 1.0), "Jam_Berdiri": Vector3(0.5, 2.05, 0.32), "Karpet": Vector3(2.2, 0.012, 1.5), "Guci": Vector3(0.45, 0.6, 0.45),
	"Kayu_Bakar": Vector3(2.2, 1.2, 0.5), "Radio": Vector3(0.42, 0.28, 0.18), "Ember": Vector3(0.3, 0.3, 0.3), "Botol": Vector3(0.08, 0.28, 0.08),
	"Panci": Vector3(0.32, 0.2, 0.32), "Kardus": Vector3(0.45, 0.35, 0.4), "Koper": Vector3(0.6, 0.42, 0.2), "Pelita": Vector3(0.09, 0.16, 0.09),
	"Lentera": Vector3(0.2, 0.36, 0.2), "Foto_Regu": Vector3(1.3, 0.85, 0.05), "Foto_Anak": Vector3(0.24, 0.3, 0.03), "Foto_Kecil": Vector3(0.2, 0.26, 0.03),
	"Papan_Nama": Vector3(0.52, 0.2, 0.03), "Kunci_Besar": Vector3(0.18, 0.03, 0.07), "Kunci_Kecil": Vector3(0.09, 0.02, 0.05), "Gunting_Besi": Vector3(0.72, 0.05, 0.2),
	"Engkol_Lepas": Vector3(0.42, 0.06, 0.2), "Kertas": Vector3(0.21, 0.02, 0.3), "Amplop": Vector3(0.24, 0.01, 0.12), "Buku": Vector3(0.24, 0.05, 0.34),
	"Buku_Terbuka": Vector3(0.5, 0.05, 0.34), "Resi": Vector3(0.2, 0.08, 0.12), "Foto_Lepas": Vector3(0.13, 0.01, 0.18), "Layangan": Vector3(0.6, 0.6, 0.02),
	"Sandal": Vector3(0.12, 0.05, 0.27), "Tangga_Loteng": Vector3(0.6, 3.05, 0.1), "Tangga_Panjat": Vector3(0.5, 1.0, 0.08),
	"Gardu": Vector3(3.0, 3.35, 3.0), "Papan_Gambar": Vector3(1.9, 1.15, 0.06), "Selimut": Vector3(1.7, 0.12, 0.8), "Termos": Vector3(0.3, 0.32, 0.2),
	"Rantang": Vector3(0.18, 0.36, 0.18), "Tas": Vector3(0.45, 0.35, 0.25), "Genset_Tua": Vector3(1.9, 1.25, 0.9), "Tiang_Lampu": Vector3(0.2, 3.2, 0.2),
	"Pagar_Halaman": Vector3(2.0, 1.15, 0.1), "Ranjang_Barak": Vector3(0.8, 0.46, 1.9), "Sepatu": Vector3(0.26, 0.34, 0.3), "Loker": Vector3(0.42, 1.75, 0.46),
	"Ketel": Vector3(5.5, 3.3, 2.6), "Ketel_Utuh": Vector3(4.3, 3.3, 2.6), "Tabung_Rebus": Vector3(1.6, 3.6, 1.6), "Lori": Vector3(1.2, 1.3, 2.0), "Rel": Vector3(0.9, 0.1, 2.0),
	"Konveyor": Vector3(0.9, 0.55, 2.0), "Panel_Kontrol": Vector3(1.6, 1.25, 0.6), "Jam_Dinding": Vector3(0.5, 0.5, 0.08), "Cerobong": Vector3(1.0, 9.5, 1.0),
	"Helm": Vector3(0.28, 0.17, 0.32), "Rak_Helm": Vector3(3.6, 0.12, 0.1), "Pipa": Vector3(0.2, 0.2, 2.0), "Menara_Air": Vector3(4.0, 9.6, 4.0),
	"Kandang_Ayam": Vector3(1.6, 1.3, 1.0), "Jemuran": Vector3(4.0, 1.95, 0.2), "Sumur": Vector3(1.5, 0.8, 1.5), "Sawit_Muda": Vector3(0.4, 1.8, 0.4),
	"Palet_Pupuk": Vector3(1.2, 0.9, 1.0), "Palet_Rendah": Vector3(1.2, 0.45, 1.0), "Rak_Gudang": Vector3(2.4, 2.6, 0.8), "Gerobak": Vector3(0.7, 0.7, 1.5),
	"Karung": Vector3(0.85, 0.24, 0.5), "Timbangan": Vector3(0.6, 1.15, 0.9), "Meja_Timbang": Vector3(1.2, 0.76, 0.65), "Papan_Kunci": Vector3(0.6, 0.4, 0.05),
	"Jerat": Vector3(0.7, 0.05, 0.7), "Kaleng": Vector3(1.4, 0.3, 0.1), "Lonceng": Vector3(0.1, 0.16, 0.1), "Gembok": Vector3(0.1, 0.14, 0.04),
	"Rantai_Gerbang": Vector3(1.1, 0.3, 0.1), "Papan_Tulis_Tangan": Vector3(0.9, 1.3, 0.08), "Lampu_Gantung": Vector3(0.36, 0.6, 0.36), "Lampu_Dinding": Vector3(0.2, 0.3, 0.3),
	"Pintu": Vector3(0.95, 2.1, 0.2), "Pintu_Papan": Vector3(0.95, 2.1, 0.2), "Pintu_Gudang": Vector3(2.6, 2.8, 0.2), "Pintu_Besi": Vector3(0.9, 1.85, 0.2),
	"Jendela": Vector3(1.0, 1.15, 0.22), "Palang": Vector3(1.3, 1.15, 0.06), "Palka": Vector3(0.9, 0.06, 0.9), "Mandor": Vector3(0.5, 1.76, 0.4), "Ayam": Vector3(0.2, 0.35, 0.3),
	"Kalender": Vector3(0.34, 0.5, 0.02), "Baju_Gantung": Vector3(0.56, 0.78, 0.14), "Truk_Mainan": Vector3(0.14, 0.14, 0.3), "Bola": Vector3(0.22, 0.22, 0.22),
	"Sajadah": Vector3(0.62, 0.015, 1.1), "Gitar": Vector3(0.38, 1.0, 0.14), "Kompor_Minyak": Vector3(0.28, 0.3, 0.28), "Cermin": Vector3(0.3, 0.42, 0.03),
	"Raut_Bambu": Vector3(0.8, 0.14, 0.6), "Sepatu_Merah": Vector3(0.3, 0.13, 0.2), "Sangkar": Vector3(0.3, 0.46, 0.3), "Topi_Jaga": Vector3(0.26, 0.14, 0.28),
	"Kaset": Vector3(0.3, 0.16, 0.2), "Komik": Vector3(0.16, 0.03, 0.22), "Baju_Kerja": Vector3(0.56, 0.78, 0.14), "Baju_Batik": Vector3(0.56, 0.78, 0.14), "Baju_Putih": Vector3(0.56, 0.78, 0.14),
	"Bingkisan_A": Vector3(0.35, 0.13, 0.27), "Bingkisan_B": Vector3(0.26, 0.25, 0.26), "Bingkisan_C": Vector3(0.47, 0.1, 0.23), "Bingkisan_Buka": Vector3(0.4, 0.05, 0.4),
	"Kotak_Surat": Vector3(0.36, 0.2, 0.25), "Gelang_Kunci": Vector3(0.2, 0.16, 0.03), "Jam_Tangan": Vector3(0.04, 0.02, 0.2), "Hp": Vector3(0.05, 0.11, 0.02),
	"Telepon_Engkol": Vector3(0.28, 0.2, 0.18), "Senter": Vector3(0.06, 0.06, 0.2), "Ganjal": Vector3(0.32, 0.2, 0.22), "Tikar": Vector3(1.8, 0.02, 1.24), "Bedug": Vector3(1.0, 1.35, 1.2),
}

static var _bahan_dalam: Material = null
static var _isi: Dictionary = {}


static func ada(nama: String) -> bool:
	return ResourceLoader.exists(FOLDER + nama + ".gltf")


## Model siap pasang. dalam: di dalam bangunan.
static func buat(nama: String, dalam: bool = false) -> Node3D:
	var n: Node3D
	if ada(nama):
		if not _isi.has(nama):
			_isi[nama] = load(FOLDER + nama + ".gltf")
		n = (_isi[nama] as PackedScene).instantiate() as Node3D
	else:
		n = _pengganti(nama)
	n.name = nama
	if dalam:
		ke_dalam(n)
	return n


static func ke_dalam(n: Node) -> void:
	if _bahan_dalam == null:
		_bahan_dalam = load(DALAM)
	var semua := n.find_children("*", "MeshInstance3D", true, false)
	if n is MeshInstance3D:
		semua.append(n)
	for m: MeshInstance3D in semua:
		if m.mesh == null:
			continue
		for i in m.mesh.get_surface_count():
			var b := m.get_active_material(i)
			if b and b.resource_path == LUAR:
				m.set_surface_override_material(i, _bahan_dalam)


static func _pengganti(nama: String) -> Node3D:
	var n := Node3D.new()
	var u: Vector3 = UKURAN.get(nama, Vector3(0.3, 0.3, 0.3))
	var mi := Rakit.kotak(n, u, Vector3(0, u.y * 0.5, 0), Color(0.55, 0.42, 0.55))
	mi.name = "Badan"
	return n


## Semua bagian yang kelihatan di bawah n dijadikan satu mesh, satu permukaan per bahan.
static func gabung(n: Node3D) -> ArrayMesh:
	var per: Dictionary = {}
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or not m.visible:
			continue
		var xf := m.transform
		var x := m.get_parent() as Node3D
		while x and x != n:
			xf = x.transform * xf
			x = x.get_parent() as Node3D
		for i in m.mesh.get_surface_count():
			var b := m.get_active_material(i)
			if not per.has(b):
				per[b] = SurfaceTool.new()
				(per[b] as SurfaceTool).begin(Mesh.PRIMITIVE_TRIANGLES)
			(per[b] as SurfaceTool).append_from(m.mesh, i, xf)
	var hasil := ArrayMesh.new()
	for b: Material in per:
		(per[b] as SurfaceTool).commit(hasil)
		hasil.surface_set_material(hasil.get_surface_count() - 1, b)
	return hasil


## Bagian bernama di dalam model, atau null.
static func bagian(n: Node, nama: String) -> Node3D:
	return n.find_child(nama, true, false) as Node3D


## Model yang badannya tidak di tengah.
const GESER := {"Ketel_Utuh": Vector3(-0.62, 0, 0)}

## Badan padat setinggi modelnya. tinggi < 0: seluruh tingginya.
static func padat(n: Node3D, nama: String, tinggi: float = -1.0) -> StaticBody3D:
	var u: Vector3 = UKURAN[nama]
	if tinggi > 0.0:
		u.y = tinggi
	var b := StaticBody3D.new()
	b.collision_layer = 1
	b.collision_mask = 0
	b.add_to_group("bangunan")
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = u
	cs.shape = s
	cs.position = Vector3(0, u.y * 0.5, 0) + (GESER.get(nama, Vector3.ZERO) as Vector3)
	b.add_child(cs)
	n.add_child(b)
	return b
