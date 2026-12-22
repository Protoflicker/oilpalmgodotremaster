extends SceneTree
## Menulis Art/tema.tres. Jalankan: godot --headless --path <proyek> -s art_src/buat_tema.gd
func _init() -> void:
	var tebal: Font = load("res://Art/huruf/CukilTebal.ttf")
	var teks: Font = load("res://Art/huruf/CukilTeks.ttf")
	var t := Theme.new()
	t.default_font = teks
	t.default_font_size = 26
	var kosong := StyleBoxEmpty.new()
	kosong.content_margin_left = 24.0
	kosong.content_margin_right = 24.0
	kosong.content_margin_top = 8.0
	kosong.content_margin_bottom = 8.0
	for g in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		t.set_stylebox(g, "Button", kosong)
	t.set_font("font", "Button", tebal)
	t.set_font_size("font_size", "Button", 44)
	var tipis := StyleBoxEmpty.new()
	for g in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		t.set_stylebox(g, "CheckBox", tipis)
	var bening := _bening(38, 36)
	for i in ["checked", "unchecked", "checked_disabled", "unchecked_disabled"]:
		t.set_icon(i, "CheckBox", bening)
	t.set_constant("h_separation", "CheckBox", 12)
	t.set_font("font", "CheckBox", teks)
	t.set_font_size("font_size", "CheckBox", 26)
	for g in ["slider", "grabber_area", "grabber_area_highlight", "focus"]:
		t.set_stylebox(g, "HSlider", tipis)
	var pegangan := _bening(16, 34)
	for i in ["grabber", "grabber_highlight", "grabber_disabled"]:
		t.set_icon(i, "HSlider", pegangan)
	# batang gulir: satu garis sayatan
	var jalur := StyleBoxFlat.new()
	jalur.bg_color = Color(0, 0, 0, 0.10)
	jalur.content_margin_left = 5.0
	jalur.content_margin_right = 5.0
	var isi := StyleBoxFlat.new()
	isi.bg_color = Color(0, 0, 0, 0.55)
	t.set_stylebox("scroll", "VScrollBar", jalur)
	for g in ["grabber", "grabber_highlight", "grabber_pressed"]:
		t.set_stylebox(g, "VScrollBar", isi)
	t.set_stylebox("panel", "ScrollContainer", tipis)
	t.set_font("font", "Label", teks)
	t.set_font_size("font_size", "Label", 26)
	# judul balok: Label dengan theme_type_variation = "Judul"
	t.add_type("Judul")
	t.set_type_variation("Judul", "Label")
	t.set_font("font", "Judul", tebal)
	t.set_font_size("font_size", "Judul", 96)
	print("SAVE ", ResourceSaver.save(t, "res://Art/tema.tres"))
	quit()

## Tekstur bening sebagai pengganjal: gambarnya sendiri dibuat oleh skrip di Script/ui/.
func _bening(w: int, h: int) -> Texture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0)])
	var tx := GradientTexture2D.new()
	tx.gradient = g
	tx.width = w
	tx.height = h
	return tx
