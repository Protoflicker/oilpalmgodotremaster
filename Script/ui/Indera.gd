@tool
class_name Indera
extends Control
## Dua hal yang menentukan hidup mati di kebun: seberapa berisik pemain, dan seberapa jelas ia
## terlihat. Suara digambar sebagai sayatan yang berjalan ke kiri seperti rekaman gempa. Mata
## topeng membuka mengikuti tingkat deteksi, dan topengnya memerah saat pemain ketahuan.

const N := 40
const LANGKAH := 1.0 / 14.0
const KERAS := 0.62                # di atas ini penghuni kebun yang jauh pun mendengar

var _catatan := PackedFloat32Array()
var _waktu := 0.0
var _puncak := 0.0
var _mata := 0.0
var deteksi: float = 0.0
var keadaan: String = "calm"
var ada_musuh: bool = true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_catatan.resize(N)
	if Engine.is_editor_hint():
		for i in N:
			_catatan[i] = absf(sin(i * 0.7)) * 0.6

func atur(d: float, k: String, musuh: bool) -> void:
	deteksi = d
	keadaan = k
	ada_musuh = musuh

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_puncak = maxf(_puncak, NoiseManager.get_noise_level())
	_waktu += delta
	if _waktu < LANGKAH:
		return
	_waktu = 0.0
	_catatan.remove_at(0)
	_catatan.append(_puncak)
	_puncak = 0.0
	_mata = lerpf(_mata, 1.0 if keadaan == "alerted" else deteksi, 0.45)
	queue_redraw()

func _tag(kunci: String) -> String:
	return kunci if Engine.is_editor_hint() else Loc.t(kunci)

func _draw() -> void:
	var tinta := Cetak.tinta()
	var terang := Cetak.terang()
	var kanan := size.x
	var lebar := 250.0
	var x0 := kanan - lebar - (118.0 if ada_musuh else 0.0)

	# rekaman suara
	var r := Rect2(x0, 6, lebar, 92)
	Cetak.papan(self, r, tinta, 31, 3.0, 0.5)
	var tengah := r.position.y + 57.0
	var jarak := (lebar - 28.0) / N
	Cetak.mulai(self)
	for i in N:
		var v := _catatan[i]
		var h := 2.0 + v * 30.0
		var x := r.position.x + 14.0 + (i + 0.5) * jarak
		var warna := Cetak.KUNING if v >= KERAS else Color(terang, 1.0)
		if v < 0.03:
			Cetak.isi(self, PackedVector2Array([Vector2(x, tengah - 1.4), Vector2(x + 1.4, tengah), Vector2(x, tengah + 1.4), Vector2(x - 1.4, tengah)]), Color(terang, 0.55))
		else:
			Cetak.gores(self, Vector2(x + 1.0, tengah - h), Vector2(x - 1.0, tengah + h), 3.0, warna)
	Cetak.selesai()
	Cetak.tulis(self, Cetak.TEKS, r.position + Vector2(14, 24), _tag("noise_tag"), 19, Color(terang, 0.8))

	if not ada_musuh:
		return
	# topeng
	var p := Rect2(kanan - 106, 0, 106, 126)
	var ketahuan := keadaan == "alerted"
	Cetak.papan(self, p, Cetak.MERAH if ketahuan else tinta, 37 + (int(Time.get_ticks_msec() / 90) % 5 if ketahuan else 0), 3.0, 0.5)
	var kayu := terang if ketahuan or keadaan == "suspicious" else terang.lerp(tinta, 0.5 - 0.5 * _mata)
	var mata := Cetak.MERAH if ketahuan else Cetak.KUNING
	Cetak.topeng(self, p.position + Vector2(53, 65), 104.0, kayu, Cetak.MERAH.darkened(0.55) if ketahuan else tinta, mata, _mata)
