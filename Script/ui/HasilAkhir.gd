class_name HasilAkhir
extends Control
## Sisi kanan layar menang: nilai satu sampai tiga tandan, syarat nilai berikutnya, tujuan tambahan
## yang tercapai, dan cap level yang baru terbuka.

var nilai: int = 1
var tujuan: Array = []                 # [kalimat, tercapai]
var terbuka: String = ""               # nama level yang baru terbuka
var rekor: bool = false
var _umur := 0.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func isi(n: int, t: Array, level_baru: String, r: bool) -> void:
	nilai = n
	tujuan = t
	terbuka = level_baru
	rekor = r
	_umur = 0.0
	queue_redraw()

func _process(delta: float) -> void:
	if _umur > 2.5 or not is_visible_in_tree():
		return
	for i in nilai:
		var saat := 0.5 + i * 0.32
		if _umur < saat and _umur + delta >= saat:
			Bunyi.ui("stempel", -3.0, 0.9 + 0.12 * i)
	_umur += delta
	queue_redraw()

func _draw() -> void:
	var terang := Cetak.terang()
	var tinta := Cetak.tinta()
	var y := 0.0
	if not tujuan.is_empty():
		for i in 3:
			var saat := 0.5 + i * 0.32
			var ada := i < nilai and _umur >= saat
			var skala := 1.0 + 0.9 * (1.0 - smoothstep(saat, saat + 0.16, _umur)) if ada else 1.0
			Cetak.tandan(self, Vector2(48 + i * 104.0, 52), 96.0 * skala, Cetak.PANAS if ada else tinta.lerp(terang, 0.26), tinta)
		var kalimat := Loc.t("grade_%d" % nilai)
		if nilai < 3:
			kalimat += " " + Loc.t("grade_next_%d" % nilai)
		draw_multiline_string(Cetak.TEKS, Vector2(336, 44), kalimat, HORIZONTAL_ALIGNMENT_LEFT, size.x - 336.0, 27, -1, terang)
		y = 152.0
		for t: Array in tujuan:
			_kotak(Vector2(20, y - 9), t[1])
			Cetak.tulis(self, Cetak.TEKS, Vector2(54, y), t[0], 28, terang if t[1] else Color(terang, 0.62))
			y += 42.0
	if terbuka != "" and _umur > 1.5:
		var s := 1.0 + 1.1 * (1.0 - smoothstep(1.5, 1.66, _umur))
		var cap := Loc.t("stamp_open") % terbuka
		# di sela antara judul dan nilai, rata kanan: judul "You got away" hampir selebar halaman
		var lebar := Cetak.lebar_teks(Cetak.TEBAL, cap, 32) + 29.0
		Cetak.stempel(self, Vector2(size.x - lebar * 0.5, -40.0), cap, 32, tinta, -0.05, 12, s)

## Kotak centang yang disayat.
func _kotak(c: Vector2, ya: bool) -> void:
	var terang := Cetak.terang()
	Cetak.isi(self, Cetak.tepi(Rect2(c - Vector2(14, 14), Vector2(28, 28)), 4, 1.4), Color(terang, 1.0) if ya else terang.lerp(Cetak.tinta(), 0.5))
	Cetak.isi(self, Cetak.tepi(Rect2(c - Vector2(10, 10), Vector2(20, 20)), 9, 1.2), Cetak.tinta())
	if ya:
		Cetak.gores(self, c + Vector2(-9, -1), c + Vector2(-1, 9), 7.0, terang)
		Cetak.gores(self, c + Vector2(-4, 9), c + Vector2(15, -17), 7.0, terang)
