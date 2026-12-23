class_name PenandaSasaran
extends Control
## Empat sayatan di sekeliling benda yang akan dikerjakan, supaya selalu jelas tandan mana yang
## dipotong. Selama tombol ditahan, sayatan melingkar terisi sampai pekerjaannya selesai.

const N := 20

var titik := Vector3.INF
var jari: float = 0.34                 # meter
var maju: float = 0.0
var masak: bool = true

var _tampil := 0.0
var _pusat := Vector2.ZERO
var _r := 40.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func tandai(t: Vector3, j: float, m: float, matang: bool) -> void:
	if titik == Vector3.INF or titik.distance_to(t) > 0.5:
		_tampil = 0.0
	titik = t
	jari = j
	maju = m
	masak = matang
	visible = true

func hapus() -> void:
	titik = Vector3.INF
	visible = false

func _process(delta: float) -> void:
	if titik == Vector3.INF:
		return
	var kamera := get_viewport().get_camera_3d()
	if kamera == null or kamera.is_position_behind(titik):
		_r = 0.0
		queue_redraw()
		return
	_tampil = move_toward(_tampil, 1.0, delta * 9.0)
	_pusat = kamera.unproject_position(titik)
	var jauh := maxf(kamera.global_position.distance_to(titik), 0.4)
	var fokus := size.y * 0.5 / tan(deg_to_rad(kamera.fov) * 0.5)
	_r = clampf(jari / jauh * fokus * 1.15, 26.0, 190.0)
	queue_redraw()

func _draw() -> void:
	if _r <= 0.0 or titik == Vector3.INF:
		return
	var tinta := Cetak.tinta(0.9)
	var warna := (Cetak.terang() if masak else Cetak.MERAH)
	var r := _r * (1.5 - 0.5 * smoothstep(0.0, 1.0, _tampil))
	var tebal := clampf(r * 0.16, 7.0, 13.0)
	Cetak.mulai(self)
	for i in 4:
		var a := PI * 0.25 + i * PI * 0.5
		var dari := _pusat + Vector2.from_angle(a - 0.30) * r
		var ke := _pusat + Vector2.from_angle(a + 0.30) * r
		Cetak.gores(self, dari, ke, tebal + 5.0, tinta)
		Cetak.gores(self, dari.lerp(ke, 0.06), ke.lerp(dari, 0.06), tebal, warna)
	if maju > 0.01:
		for i in N:
			var a := -PI * 0.5 + (i + 0.5) * TAU / N
			var d := Vector2.from_angle(a)
			var penuh := (i + 0.5) / N <= maju
			Cetak.gores(self, _pusat + d * (r + tebal * 0.9), _pusat + d * (r + tebal * 0.9 + 25.0), 13.0, tinta)
			if penuh:
				Cetak.gores(self, _pusat + d * (r + tebal * 0.9 + 2.0), _pusat + d * (r + tebal * 0.9 + 23.0), 8.5, warna)
	Cetak.selesai()
