class_name ArahAncaman
extends Control
## Baji di sekeliling bidikan yang menunjuk ke penjaga atau satwa. Kuning dan terisi perlahan selama
## ia baru curiga, merah kalau ia sudah mengejar. Atas = di depan pemain, bawah = di belakang.

const JARI := 172.0

var ancaman: Array = []                # [sudut, isi 0..1, merah]
var _denyut := 0.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func atur(daftar: Array) -> void:
	if daftar.is_empty() and ancaman.is_empty():
		return
	ancaman = daftar
	queue_redraw()

func _process(delta: float) -> void:
	_denyut = fposmod(_denyut + delta * 3.2, 1.0)

func _draw() -> void:
	if ancaman.is_empty():
		return
	var c := size * 0.5
	var tinta := Cetak.tinta(0.9)
	Cetak.mulai(self)
	for a in ancaman:
		var arah := Vector2(sin(a[0]), -cos(a[0]))
		var samping := arah.orthogonal()
		var merah: bool = a[2]
		var dorong := 6.0 * sin(_denyut * TAU) if merah else 0.0
		var p := c + arah * (JARI + dorong)
		var warna := Cetak.MERAH if merah else Cetak.KUNING
		var l := 34.0
		# tepi terang tipis: tinta saja hilang di malam yang gelap
		Cetak.isi(self, PackedVector2Array([p + arah * 38.0, p + samping * (l + 11.0) - arah * 12.0, p - arah * 4.0, p - samping * (l + 11.0) - arah * 12.0]), Cetak.terang(0.45))
		Cetak.isi(self, PackedVector2Array([p + arah * 34.0, p + samping * (l + 5.0) - arah * 9.0, p - arah * 1.0, p - samping * (l + 5.0) - arah * 9.0]), tinta)
		var isi := 1.0 if merah else pow(clampf(float(a[1]), 0.08, 1.0), 0.6)
		Cetak.isi(self, PackedVector2Array([p + arah * (3.0 + 25.0 * isi), p + samping * l * isi - arah * (6.0 * isi - 1.0), p + arah * 2.0, p - samping * l * isi - arah * (6.0 * isi - 1.0)]), warna)
	Cetak.selesai()
