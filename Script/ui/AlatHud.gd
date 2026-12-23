@tool
class_name AlatHud
extends Control
## Kiri bawah: tiga alat (1, 2, 3) sebagai papan cukil kecil; yang dipegang dicetak terbalik.
## Di atas ketapel ada sisa batu, yang juga dipakai untuk melempar. Di sampingnya tenaga dan baterai
## senter sebagai deretan sayatan yang berkurang.

const SISI := 84.0
const JARAK := 96.0
const N_BARIS := 20

var alat: int = 0
var tenaga: float = 1.0
var habis: bool = false
var baterai: float = 1.0
var senter: bool = false
var batu: int = 3
var kantong: int = 3
var _naik := [1.0, 0.0, 0.0]

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func atur(a: int, t: float, h: bool, b: float, s: bool, n_batu: int, n_kantong: int) -> void:
	var berubah := a != alat or h != habis or s != senter or n_batu != batu or n_kantong != kantong
	if absf(t - tenaga) > 0.012 or absf(b - baterai) > 0.012:
		berubah = true
	if not berubah:
		return
	alat = a
	tenaga = t
	habis = h
	baterai = b
	senter = s
	batu = n_batu
	kantong = n_kantong
	queue_redraw()

func _process(delta: float) -> void:
	for i in 3:
		var tuju := 1.0 if i == alat else 0.0
		if not is_equal_approx(_naik[i], tuju):
			_naik[i] = move_toward(_naik[i], tuju, delta * 7.0)
			queue_redraw()

func _draw() -> void:
	var tinta := Cetak.tinta()
	var terang := Cetak.terang()
	var kertas := Cetak.kertas()
	var dasar := size.y - SISI
	for i in 3:
		var aktif := i == alat
		var r := Rect2(i * JARAK, dasar - 12.0 * _naik[i], SISI, SISI)
		Cetak.papan(self, r, kertas if aktif else tinta, 51 + i, 2.8, 0.0 if aktif else 0.45)
		var warna := tinta if aktif else terang.lerp(tinta, 0.18)
		var c := r.get_center() + Vector2(5, 5)
		match i:
			0: Cetak.ikon_egrek(self, c, 62.0, warna)
			1: Cetak.ikon_tojok(self, c, 62.0, warna)
			2: Cetak.ikon_ketapel(self, c, 60.0, warna)
		Cetak.tulis(self, Cetak.TEKS, r.position + Vector2(9, 24), str(i + 1), 21, warna)
		if i == 2:
			_batu(Vector2(r.get_center().x, r.position.y - 17.0))

	var x := 3 * JARAK + 8.0
	Cetak.papan(self, Rect2(x, dasar, 286, SISI), tinta, 61, 3.0, 0.45)
	_baris(Vector2(x + 28, dasar + 25), tenaga, Cetak.MERAH if habis else terang, true)
	_baris(Vector2(x + 28, dasar + 60), baterai, Cetak.MERAH if baterai < 0.2 else (Cetak.KUNING if senter else terang), false)

## Kerikil yang tersisa; yang sudah dilempar tinggal bekasnya.
func _batu(p: Vector2) -> void:
	var jarak := 24.0 if kantong <= 3 else 15.0
	var alas := Rect2(p.x - jarak * kantong * 0.5 - 7.0, p.y - 13.0, jarak * kantong + 14.0, 26.0)
	Cetak.papan(self, alas, Cetak.tinta() if batu > 0 else Cetak.MERAH, 71, 2.0, 0.0)
	for i in kantong:
		var c := Vector2(p.x + (i - (kantong - 1) * 0.5) * jarak, p.y)
		var s := (8.0 if kantong <= 3 else 6.0) if i < batu else 2.6
		Cetak.isi(self, PackedVector2Array([c + Vector2(-s, 1), c + Vector2(-s * 0.4, -s * 0.8), c + Vector2(s * 0.7, -s * 0.7), c + Vector2(s, s * 0.3), c + Vector2(s * 0.2, s * 0.8)]), Cetak.terang())

func _baris(p: Vector2, isi: float, warna: Color, kaki: bool) -> void:
	if kaki:
		Cetak.ikon_bot(self, p, 30.0, warna)
	else:
		Cetak.ikon_senter(self, p, 32.0, warna)
	Cetak.mulai(self)
	for i in N_BARIS:
		var x := p.x + 32.0 + i * 11.0
		if (i + 0.5) / N_BARIS <= isi:
			Cetak.gores(self, Vector2(x + 4, p.y - 12), Vector2(x - 3, p.y + 12), 7.0, warna)
		else:
			Cetak.gores(self, Vector2(x + 1.5, p.y - 4), Vector2(x - 1.5, p.y + 4), 2.6, Color(Cetak.terang(), 0.35))
	Cetak.selesai()
