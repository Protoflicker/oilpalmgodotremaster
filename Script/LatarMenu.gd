class_name LatarMenu
extends Node3D
## Adegan di balik menu utama: jalan naik ke rumah mandor, satu kamar masih terang, dan Mandor
## berdiri di tengah jalan dengan lenteranya. Tanah, kebun, dan rumahnya sama persis dengan yang
## dijelajahi pemain; hanya bangunan yang tidak kelihatan dari sini yang tidak ikut dibuat.

const NYALA := Color(1.0, 0.80, 0.42)
const TERANG := "tidur"                  # kamar yang lampunya menyala

@export var letak_kamera := Vector3(-3.4, 0.75, -2.0)       # y dihitung dari tanah
@export var arah_kamera := Vector3(7.0, 1.5, 0.0)          # derajat
@export var letak_mandor := Vector2(-7.0, -11.0)

var kamera: Camera3D
var lentera: OmniLight3D
var _titik := Vector3.ZERO
var _waktu := 0.0

func _ready() -> void:
	var dunia := WorldEnvironment.new()
	dunia.environment = Environment.new()
	add_child(dunia)
	var bulan := DirectionalLight3D.new()
	add_child(bulan)
	Cukil.pasang(Cukil.WAKTU["menu"], dunia.environment, bulan)

	var opsi := Halaman.opsi_kebun()
	opsi["jarak_kabut"] = Cukil.WAKTU["menu"]["haze_to"]
	opsi["lubang"] = Rect2()
	var kebun := Kebun.new()
	add_child(kebun)
	kebun.siapkan(opsi)
	kebun.bangun()
	Halaman.pagar(self)
	_rumah()
	_mandor()

	kamera = Camera3D.new()
	kamera.fov = 42.0
	kamera.far = 600.0
	add_child(kamera)
	kamera.current = true
	_titik = Medan.di(letak_kamera.x, letak_kamera.z, letak_kamera.y)
	_process(0.0)

## Hanya kulitnya: dinding, atap, beranda, pintu, dan jendela yang menghadap penonton.
func _rumah() -> void:
	var t := Tukang.new(self, "Rumah", Transform3D(Basis(), Halaman.LETAK["rumah"]), 11)
	Denah.rumah(t)
	t.selesai()
	t.badan.queue_free()
	var contoh := Aset.buat("Jendela")
	for n: String in ["Pecahan_Kiri", "Pecahan_Kanan", "Pecahan"]:
		var b := Aset.bagian(contoh, n)
		if b:
			b.visible = false
	var mesh_jendela := Aset.gabung(contoh)
	contoh.free()
	for d in t.lubang:
		if float(d["hadap"]) < 0.0 or absf(float(d["c"])) < 5.0:
			continue
		if d["jenis"] == "pintu":
			var p := Aset.buat("Pintu")
			t.akar.add_child(p)
			p.transform = Transform3D(Basis(Vector3.UP, Benda.putaran(d)), Benda.letak(d))
		elif d["jenis"] == "jendela":
			var w := MeshInstance3D.new()
			w.mesh = mesh_jendela
			t.akar.add_child(w)
			w.transform = Transform3D(Basis(Vector3.UP, Benda.putaran(d)), Benda.letak(d, d["bawah"]))
			var gorden := MeshInstance3D.new()
			gorden.mesh = Jendela.buat_gorden(true)
			w.add_child(gorden)
			if (d["id"] as String).begins_with(TERANG):
				gorden.material_override = Rakit.bahan("cukil_nyala", NYALA)

func _mandor() -> void:
	var m := Aset.buat("Mandor")
	add_child(m)
	m.position = Medan.di(letak_mandor.x, letak_mandor.y)
	m.rotation_degrees.y = 22.0
	var gerak := m.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if gerak and gerak.has_animation("Celingak"):
		gerak.get_animation("Celingak").loop_mode = Animation.LOOP_LINEAR
		gerak.play("Celingak", -1, 0.55)
	lentera = Mandor.lentera_di(m, 2.2, 1.0)

func _process(delta: float) -> void:
	_waktu += delta
	# kamera bernapas pelan; api lentera tidak pernah diam
	kamera.position = _titik + Vector3(sin(_waktu * 0.21) * 0.05, sin(_waktu * 0.33) * 0.03, 0.0)
	kamera.rotation_degrees = arah_kamera + Vector3(sin(_waktu * 0.27) * 0.25, sin(_waktu * 0.19) * 0.45, 0.0)
	lentera.light_energy = 2.2 + 0.22 * sin(_waktu * 7.3) * sin(_waktu * 3.1)
