extends Area3D
class_name DeliveryZone
## Truk pickup dan sopirnya: menerima muatan, menunggu, cemas, pindah tempat, dan pergi.
## Muatan di bak bertambah terlihat tiap seperempat kuota.

@export var lod_models_high: Array[PackedScene] = []
@export var lod_models_low: Array[PackedScene] = []
@export var weight_threshold_per_model: int = 250

const JANGKAUAN := 2.7                 # meter dari badan truk
const BADAN := Rect2(-2.9, -1.08, 5.0, 2.16)      # tampak atas, koordinat truk (x, z)
const JARAK_CEMAS := 13.0              # penjaga sedekat ini membuat sopir cemas
const LAMA_CEMAS := 12.0               # lalu ia pergi setelah selama ini
const JARAK_RINCI := 12.0

## Sisa detik sebelum sopir kabur; -1 berarti sudah tenang lagi.
signal sopir_cemas(sisa: float)
signal sopir_kabur()
signal pemain_naik()
signal sudah_pindah()

var aktif: bool = false                # diisi GameModeManager selama ronde berjalan
var kuota_cukup: bool = false
var gerbang_terkunci: bool = false
var sedang_pindah: bool = false
var current_weight: int = 0

var _cemas := 0.0
var _detik_lalu := -1
var _tangga: Array[Node3D] = []        # model muatan, makin banyak makin tinggi
var _rinci := true
var _waktu := 0.0
var _lampu_kabin: OmniLight3D = null
var _lampu_depan: Array[Node3D] = []
var _mesin: AudioStreamPlayer3D = null
var _pemain: Node3D = null

@onready var _truk: Node3D = $StaticBody3D

func _ready() -> void:
	add_to_group("delivery_zone")
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF     # digerakkan tween, bukan fisika
	_pasang_muatan(true)
	_lampu_kabin = OmniLight3D.new()
	_lampu_kabin.light_color = Color(1.0, 0.78, 0.46)
	_lampu_kabin.light_energy = 1.5
	_lampu_kabin.omni_range = 2.4
	_lampu_kabin.position = Vector3(1.2, 0.82, 0.1)
	add_child(_lampu_kabin)
	_lampu_kabin.add_child(Cukil.sinar(Color(1.0, 0.80, 0.48), 0.45))
	_mesin = AudioStreamPlayer3D.new()
	_mesin.stream = Bunyi.ambil("mesin").duplicate()
	(_mesin.stream as AudioStreamMP3).loop = true
	_mesin.bus = "SFX"
	_mesin.unit_size = 5.0
	_mesin.max_distance = 45.0
	_mesin.volume_db = 8.0
	add_child(_mesin)

# ===================== JANGKAUAN DAN TITIK =====================
func jarak_ke(titik: Vector3) -> float:
	var p := _truk.global_transform.affine_inverse() * titik
	var dekat := Vector2(clampf(p.x, BADAN.position.x, BADAN.end.x), clampf(p.z, BADAN.position.y, BADAN.end.y))
	return dekat.distance_to(Vector2(p.x, p.z))

func bisa_dijangkau(titik: Vector3) -> bool:
	return not sedang_pindah and jarak_ke(titik) <= JANGKAUAN

func titik_bak() -> Vector3:
	return _truk.global_transform * Vector3(-1.4, 0.55, 0.0)

func titik_kabin() -> Vector3:
	return _truk.global_transform * Vector3(1.15, 0.75, 0.0)

func boleh_naik() -> bool:
	return kuota_cukup and not gerbang_terkunci

## Kenapa truk belum bisa berangkat, untuk ajakan di layar.
func keterangan() -> String:
	if gerbang_terkunci:
		return Loc.t("p_gate_locked")
	return Loc.t("p_need_more") % maxi(GameState.get_quota() - current_weight, 0)

# ===================== MUATAN =====================
## Satu tandan dilempar ke bak: terbang sebentar, lalu tumpukannya naik.
func terima(berat: int, dari: Vector3) -> void:
	current_weight += berat
	var tandan := Fruit.MASAK_JAUH.instantiate() as Node3D
	tandan.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(tandan)
	var awal := dari + Vector3.DOWN * 0.45
	var akhir := titik_bak() + Vector3(randf_range(-0.9, 0.6), 0.0, randf_range(-0.4, 0.4))
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void:
		tandan.global_position = awal.lerp(akhir, t) + Vector3.UP * sin(t * PI) * 0.9
		tandan.rotation = Vector3(t * 4.0, t * 2.0, 0.0), 0.0, 1.0, 0.34)
	tw.tween_callback(func() -> void:
		tandan.queue_free()
		_atur_muatan()
		Bunyi.di(akhir, "muat", 0.0, 30.0))
	var inv := get_tree().get_first_node_in_group("inventory_system") as InventorySystem
	if inv:
		inv.add_delivered_ripe_kg(berat)

func _pasang_muatan(rinci: bool) -> void:
	for m in _tangga:
		m.queue_free()
	_tangga.clear()
	_rinci = rinci
	for adegan in (lod_models_high if rinci else lod_models_low):
		if adegan == null:
			continue
		var m := adegan.instantiate() as Node3D
		_truk.add_child(m)
		_tangga.append(m)
	_atur_muatan()

func _atur_muatan() -> void:
	var tampak := 0
	if current_weight > 0:
		tampak = mini(1 + current_weight / maxi(weight_threshold_per_model, 1), _tangga.size())
	for i in _tangga.size():
		_tangga[i].visible = i < tampak

# ===================== SOPIR =====================
func _process(delta: float) -> void:
	_waktu += delta
	if _waktu > 0.3:
		_waktu = 0.0
		if _pemain == null:
			_pemain = get_tree().get_first_node_in_group("player") as Node3D
		elif (global_position.distance_to(_pemain.global_position) < JARAK_RINCI) != _rinci:
			_pasang_muatan(not _rinci)
	if aktif and not sedang_pindah:
		_awasi_penjaga(delta)

## Penjaga yang mendekat tidak langsung mengakhiri permainan: sopir menghitung mundur dulu, dan
## tenang lagi kalau penjaganya dipancing pergi.
func _awasi_penjaga(delta: float) -> void:
	var dekat := false
	for e in get_tree().get_nodes_in_group("harvester_npc"):
		if e.has_method("mengancam") and not e.mengancam():
			continue
		if jarak_ke((e as Node3D).global_position) < JARAK_CEMAS:
			dekat = true
			break
	if dekat:
		_cemas += delta
		var sisa := ceili(LAMA_CEMAS - _cemas)
		if sisa != _detik_lalu:
			if _detik_lalu < 0:
				Bunyi.di(titik_kabin(), "klakson", 2.0, 90.0)
			_detik_lalu = sisa
			sopir_cemas.emit(maxf(sisa, 0.0))
		if _cemas >= LAMA_CEMAS:
			aktif = false
			sopir_kabur.emit()
	elif _cemas > 0.0:
		_cemas = maxf(_cemas - delta * 1.5, 0.0)
		if _detik_lalu >= 0:
			_detik_lalu = -1
			sopir_cemas.emit(-1.0)

## Mesin menyala dan lampu depan membuka: truk siap berangkat.
func siap_berangkat() -> void:
	if not _mesin.playing:
		_mesin.play()
	_nyalakan_lampu()

func _nyalakan_lampu() -> void:
	if not _lampu_depan.is_empty():
		return
	for sisi: float in [-1.0, 1.0]:
		var depan := SpotLight3D.new()
		depan.light_color = Color(1.0, 0.92, 0.74)
		depan.light_energy = 3.4
		depan.spot_range = 20.0
		depan.spot_angle = 24.0
		depan.position = Vector3(2.12, -0.32, 0.72 * sisi)
		depan.rotation_degrees = Vector3(-5.0, -90.0, 0.0)
		_truk.add_child(depan)
		depan.add_child(Cukil.sinar(Color(1.0, 0.92, 0.74), 0.8, true))
		var belakang := OmniLight3D.new()
		belakang.light_color = Color(1.0, 0.20, 0.10)
		belakang.light_energy = 1.6
		belakang.omni_range = 4.2
		belakang.position = Vector3(-2.95, -0.36, 0.78 * sisi)
		_truk.add_child(belakang)
		belakang.add_child(Cukil.sinar(Color(0.93, 0.20, 0.11), 0.62))
		_lampu_depan.append(depan)
		_lampu_depan.append(belakang)

func klakson() -> void:
	Bunyi.di(titik_kabin(), "klakson", 4.0, 130.0)

## Pindah menyusuri jalan ke tempat jemput berikutnya (level 3).
func pindah_ke(x: float) -> void:
	sedang_pindah = true
	siap_berangkat()
	var badan := $StaticBody3D/CollisionShape3D as CollisionShape3D
	badan.set_deferred("disabled", true)          # tidak menggilas pemain yang berdiri di depannya
	var lama := absf(x - global_position.x) / 8.0
	var tw := create_tween()
	tw.tween_property(self, "global_position:x", x, maxf(lama, 3.0)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func() -> void:
		badan.disabled = false
		sedang_pindah = false
		_mesin.stop()
		sudah_pindah.emit())

func naik() -> void:
	if boleh_naik():
		pemain_naik.emit()

## Truk pergi menyusuri jalan, dilihat dari belakang. Dipakai saat lolos dan saat pemain ditinggal.
## Permainan sudah dijeda waktu ini dipanggil, jadi animasinya berjalan sendiri.
func pergi(cepat: bool = false) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	siap_berangkat()
	var kamera := Camera3D.new()
	kamera.process_mode = Node.PROCESS_MODE_ALWAYS
	kamera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	kamera.fov = 52.0
	kamera.far = 600.0
	get_tree().current_scene.add_child(kamera)
	kamera.global_position = global_position + Vector3(-8.6, -0.28, 2.1)
	kamera.look_at(global_position + Vector3(6.0, -0.1, -2.2))
	kamera.current = true
	var tw := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(self, "global_position:x", global_position.x + 62.0, 8.0 if cepat else 11.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(0.25)
