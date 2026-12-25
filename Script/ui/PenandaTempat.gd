class_name PenandaTempat
extends Control
## Penunjuk tempat di dunia: nama dan jaraknya di atas baji yang menunjuk ke bawah. Kalau tempatnya
## di luar pandangan, papannya menepi ke sisi layar yang harus dituju.

const TEPI := Vector2(150.0, 230.0)

var titik := Vector3.INF
var nama: String = ""                  # kunci teks di Loc
var _letak := Vector2.ZERO
var _luar := false
var _jarak := 0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func tunjuk(t: Vector3, kunci: String) -> void:
	titik = t
	nama = kunci
	visible = true

func hapus() -> void:
	titik = Vector3.INF
	visible = false

func _process(_delta: float) -> void:
	if titik == Vector3.INF:
		return
	var kamera := get_viewport().get_camera_3d()
	if kamera == null:
		return
	var lokal := kamera.global_transform.affine_inverse() * titik
	_jarak = roundi(Vector2(titik.x - kamera.global_position.x, titik.z - kamera.global_position.z).length())
	var p := kamera.unproject_position(titik) if lokal.z < -0.2 else Vector2(size.x if lokal.x > 0.0 else 0.0, size.y * 0.5)
	var dalam := Rect2(TEPI, size - TEPI * 2.0)
	_luar = lokal.z >= -0.2 or not dalam.has_point(p)
	_letak = p.clamp(dalam.position, dalam.end)
	queue_redraw()

func _draw() -> void:
	if titik == Vector3.INF or _jarak < 4:
		return
	var teks := "%s, %d m" % [Loc.t(nama), _jarak]
	var w := Cetak.lebar_teks(Cetak.TEKS, teks, 25) + 34.0
	var r := Rect2(_letak - Vector2(w * 0.5, 74.0), Vector2(w, 44.0))
	Cetak.papan(self, r, Cetak.kertas(), 19, 2.4, 0.0)
	Cetak.tulis(self, Cetak.TEKS, Vector2(r.position.x, r.position.y + 31), teks, 25, Cetak.tinta(), HORIZONTAL_ALIGNMENT_CENTER, w)
	if _luar:
		var kanan := _letak.x > size.x * 0.5
		var ujung := Vector2(r.end.x + 30.0, r.get_center().y) if kanan else Vector2(r.position.x - 30.0, r.get_center().y)
		Cetak.panah(self, ujung, 40.0, PI * 0.5 if kanan else -PI * 0.5, Cetak.kertas())
	else:
		Cetak.isi(self, PackedVector2Array([_letak + Vector2(-15, -28), _letak + Vector2(15, -29), _letak + Vector2(1, -4)]), Cetak.kertas())
