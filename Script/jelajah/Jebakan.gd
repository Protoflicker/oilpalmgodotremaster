class_name Jebakan
extends Area3D
## Yang dipasang Mandor di jalan yang sering dilewati pemain: jerat tali di tanah dan kaleng yang
## direntang setinggi betis. Keduanya kelihatan kalau diperhatikan, dan bisa dilucuti sambil jongkok.

var jenis: String = "jerat"            # "jerat" atau "kaleng"
var id: String = ""
var aktif: bool = true
var _model: Node3D

static func buat(j: String) -> Jebakan:
	var a := Jebakan.new()
	a.jenis = j
	a.collision_layer = 0
	a.collision_mask = 2
	a._model = Aset.buat("Jerat" if j == "jerat" else "Kaleng")
	a.add_child(a._model)
	if j == "kaleng":
		a._model.position.y = 0.42
		for x: float in [-0.75, 0.75]:
			Rakit.tabung(a, 0.022, 0.5, Vector3(x, 0.25, 0), Color("#5e4532"))
	var u := Vector3(0.55, 0.5, 0.55) if j == "jerat" else Vector3(1.45, 0.4, 0.14)
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = u
	cs.shape = b
	cs.position.y = u.y * 0.5
	a.add_child(cs)
	return a

func _ready() -> void:
	add_to_group("benda")
	add_to_group("jebakan")
	body_entered.connect(_masuk)

func _masuk(badan: Node3D) -> void:
	if not aktif or not badan is PemainBadan:
		return
	var p := Jelajah.ini.pemain
	# merangkak pelan di atas tali kaleng tidak menggoyangkannya
	if jenis == "kaleng" and p.is_crouching() and not p.is_sprinting():
		return
	aktif = false
	if jenis == "jerat":
		Bunyi.di(global_position, "jerat", 0.0, 40.0)
		NoiseManager.emit_noise(global_position, 16.0, "jerat")
		var t := Aset.bagian(_model, "Tongkat")
		if t:
			create_tween().tween_property(t, "rotation:z", deg_to_rad(38.0), 0.12)
		p.terjerat(global_position)
	else:
		Bunyi.di(global_position, "kaleng", 2.0, 60.0)
		NoiseManager.emit_noise(global_position, 44.0, "kaleng")
		create_tween().tween_property(_model, "position:y", 0.12, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

# seperti Benda
func bisa(p: PemainJelajah) -> bool:
	return aktif and p.is_crouching()

func titik() -> Vector3:
	return global_position + Vector3.UP * (0.08 if jenis == "jerat" else 0.38)

func ajakan(_p: PemainJelajah) -> String:
	return Cerita.t("lucuti_" + jenis)

func tahan(_p: PemainJelajah) -> float:
	return 1.0

func jauh() -> float:
	return 2.0

func jari() -> float:
	return 0.3

func pakai(_p: PemainJelajah) -> void:
	aktif = false
	Bunyi.di(global_position, "ambil", -6.0, 12.0)
	Jelajah.ini.lucuti(self)
