class_name Rakit
extends RefCounted
## Benda kecil yang dirakit dari bentuk dasar dengan bahan cukil: genset, kunci, palang, pita.

static func bahan(nama: String, warna: Color) -> ShaderMaterial:
	var m := (load("res://Art/bahan/%s.tres" % nama) as ShaderMaterial).duplicate() as ShaderMaterial
	m.set_shader_parameter("tint", warna)
	return m

static func pasang(induk: Node3D, mesh: Mesh, pos: Vector3, warna: Color, nama_bahan: String = "cukil", putar: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = bahan(nama_bahan, warna)
	mi.position = pos
	mi.rotation_degrees = putar
	induk.add_child(mi)
	return mi

static func kotak(induk: Node3D, ukuran: Vector3, pos: Vector3, warna: Color, nama_bahan: String = "cukil", putar: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = ukuran
	return pasang(induk, m, pos, warna, nama_bahan, putar)

static func tabung(induk: Node3D, jari: float, tinggi: float, pos: Vector3, warna: Color, nama_bahan: String = "cukil", putar: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = jari
	m.bottom_radius = jari
	m.height = tinggi
	m.radial_segments = 12
	m.rings = 1
	return pasang(induk, m, pos, warna, nama_bahan, putar)

static func badan(induk: Node3D, ukuran: Vector3, pos: Vector3) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = ukuran
	cs.shape = b
	cs.position = pos
	induk.add_child(cs)
	return cs
