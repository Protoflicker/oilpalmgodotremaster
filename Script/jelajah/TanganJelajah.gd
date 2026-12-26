class_name TanganJelajah
extends Node3D
## Satu tombol untuk semua benda di rumah mandor. Tiap benda (grup "benda") menjawab sendiri apa yang
## bisa dilakukan dengannya; di sini hanya dicari mana yang sedang ditatap.

const SEGARKAN := 0.15
const DEKAT := 4.6
const LUAS := deg_to_rad(8.0)          # toleransi di luar tepi benda
const SEMAK_JAUH := 2.6

var camera: Camera3D = null
var maju := 0.0                        # kemajuan pekerjaan yang tombolnya ditahan, 0..1
var benda: Node3D = null
var _dekat: Array[Node3D] = []
var _waktu_cari := 0.0
var _tahan_untuk: Node3D = null        # benda yang tombolnya sedang ditahan
var _tunggu_lepas := false             # habis bekerja: tombol harus dilepas dulu


func _process(delta: float) -> void:
	var j := Jelajah.ini
	if j == null or j.hud == null or j.pemain == null or camera == null:
		return
	var p := j.pemain
	if p.input_locked or p.sedang_lewat() or j.hud.menutupi():
		_kosongkan(j)
		return
	if not _ditekan(p):
		_tunggu_lepas = false
	if p.semak != null:
		_kosongkan(j)
		if p.bersembunyi():
			j.hud.ajak(Cerita.t("keluar"), _tombol(), false, false)
			if _baru(p):
				_tunggu_lepas = true
				p.keluar_semak()
		return
	_waktu_cari -= delta
	if _waktu_cari <= 0.0:
		_waktu_cari = SEGARKAN
		_kumpulkan()
	benda = _yang_ditatap(p, p.bawaan != null)
	if p.bawaan != null and benda == null:
		_membawa(j, p)
		return
	if p.is_ketapel_active() and Input.is_action_just_pressed("shoot"):
		p.shoot_ketapel()
	if benda == null:
		_kosongkan(j)
		return
	_pakai(j, p, delta)


func _tombol() -> String:
	return Settings.nama_tombol("harvest")


## Klik kiri ikut berlaku selama tangan kosong dan ketapel tidak dipegang.
func _ditekan(p: PemainJelajah) -> bool:
	return Input.is_action_pressed("harvest") or (Input.is_action_pressed("shoot") and p.bawaan == null and not p.is_ketapel_active())


func _baru(p: PemainJelajah) -> bool:
	return Input.is_action_just_pressed("harvest") or (Input.is_action_just_pressed("shoot") and p.bawaan == null and not p.is_ketapel_active())


func _kosongkan(j: Jelajah) -> void:
	benda = null
	maju = 0.0
	_tahan_untuk = null
	j.pemain.kerjakan("", 0.0)
	j.hud.hapus_ajakan()
	j.hud.hapus_tanda()


# ===================== TANGAN PENUH =====================
func _membawa(j: Jelajah, p: PemainJelajah) -> void:
	maju = 0.0
	_tahan_untuk = null
	j.hud.hapus_tanda()
	var bisa := p.bisa_taruh()
	j.hud.ajak(Cerita.t("taruh" if bisa else "taruh_tidak"), _tombol(), false, not bisa)
	j.hud.ajak_kedua(Cerita.t("lempar"), Settings.nama_tombol("shoot"))
	if Input.is_action_just_pressed("harvest") and not _tunggu_lepas:
		if p.taruh():
			_tunggu_lepas = true
		else:
			j.hud.tolak_ajakan()
	elif Input.is_action_just_pressed("shoot"):
		p.lempar()


# ===================== MENCARI =====================
func _kumpulkan() -> void:
	_dekat.clear()
	var asal := camera.global_position
	if Jelajah.kenangan != "":             # dalam kenangan hanya yang perlu untuk ceritanya
		for b in get_tree().get_nodes_in_group("kenangan"):
			if (b as Node3D).global_position.distance_squared_to(asal) < DEKAT * DEKAT:
				_dekat.append(b)
		return
	for b in get_tree().get_nodes_in_group("benda"):
		var n := b as Node3D
		if n.global_position.distance_squared_to(asal) < DEKAT * DEKAT or n is Lewat:
			_dekat.append(n)
	for b in get_tree().get_nodes_in_group("hiding_bush"):
		if (b as Node3D).global_position.distance_squared_to(asal) < 12.0:
			_dekat.append(b)


func _titik(b: Node3D) -> Vector3:
	return b.global_position + Vector3.UP * 0.9 if b is HidingBush else b.call("titik")


func _yang_ditatap(p: PemainJelajah, hanya_pintu: bool) -> Node3D:
	var asal := camera.global_position
	var arah := -camera.global_basis.z
	var calon: Array = []
	for b in _dekat:
		if not is_instance_valid(b) or not b.is_inside_tree():
			continue
		if hanya_pintu and not b is Pintu:
			continue
		var semak: bool = b is HidingBush
		if not semak and not b.call("bisa", p):
			continue
		var t := _titik(b)
		var ke := t - asal
		var d := ke.length()
		if d > (SEMAK_JAUH if semak else float(b.call("jauh"))):
			continue
		var jari_: float = 0.8 if semak else float(b.call("jari"))
		var luar := maxf(arah.angle_to(ke) - atan(jari_ / maxf(d, 0.15)), 0.0) if d > 0.05 else 0.0
		if luar > LUAS * (1.6 if b == benda else 1.0) * (1.4 if d < 1.0 else 1.0):
			continue
		# yang kecil dan tepat di tengah menang atas yang besar di belakangnya
		var nilai := luar * 3.0 + arah.angle_to(ke) * 0.55 + d * 0.05 + jari_ * 0.18 + (0.25 if semak else 0.0)
		if b == benda:
			nilai *= 0.72
		calon.append([nilai, b, t, d])
	calon.sort_custom(func(a: Array, c: Array) -> bool: return a[0] < c[0])
	for c: Array in calon:
		if _kelihatan(p, asal, c[2], c[1]):
			return c[1]
	return null


## Tidak terhalang dinding. Menabrak bendanya sendiri tidak dihitung.
func _kelihatan(p: PemainJelajah, asal: Vector3, t: Vector3, b: Node3D) -> bool:
	if b is HidingBush or b is Lewat or b is Jebakan:
		return true
	var q := PhysicsRayQueryParameters3D.create(asal, t, Benda.LAPIS_DUNIA, [p.player_body.get_rid()])
	var k := get_world_3d().direct_space_state.intersect_ray(q)
	if not k:
		return true
	var badan := k["collider"] as Node
	if badan and (b.is_ancestor_of(badan) or badan.is_ancestor_of(b)):
		return true
	# kolong tertutup badan ranjangnya sendiri
	if b is Sembunyi and (b as Sembunyi).kolong and badan is Node3D and (badan as Node3D).global_position.distance_to(b.global_position) < 0.2:
		return true
	return (k["position"] as Vector3).distance_to(t) < 0.32


# ===================== MEMAKAI =====================
func _pakai(j: Jelajah, p: PemainJelajah, delta: float) -> void:
	if benda is HidingBush:
		p.kerjakan("", 0.0)
		j.hud.hapus_tanda()
		j.hud.ajak(Cerita.t("semak"), _tombol(), false, false)
		if _baru(p):
			_tunggu_lepas = true
			p.masuk_semak(benda)
		return
	var lama: float = benda.call("tahan", p)
	var kata: String = benda.call("ajakan", p)
	if kata == "" or (lama < 0.0 and j.babak.bergumam()):
		_kosongkan(j)
		return
	j.hud.ajak(kata, _tombol(), lama > 0.0, lama < 0.0)
	if lama > 0.0:
		if _baru(p):
			_tahan_untuk = benda
			maju = 0.0
		if _tahan_untuk == benda and _ditekan(p) and not _tunggu_lepas:
			maju = minf(maju + delta / lama, 1.0)
			if benda.has_method("sedang_ditahan"):
				benda.call("sedang_ditahan", delta)
			p.kerjakan(_alat_untuk(benda), maju)
			if maju >= 1.0:
				maju = 0.0
				_tahan_untuk = null
				_tunggu_lepas = true
				p.kerjakan("", 0.0)
				benda.call("pakai", p)
				return
		else:
			maju = maxf(maju - delta * 3.0, 0.0)
			_tahan_untuk = null
			p.kerjakan("", 0.0)
	else:
		maju = 0.0
		p.kerjakan("", 0.0)
		if _baru(p) and not _tunggu_lepas:
			_tunggu_lepas = true
			if lama < 0.0:
				j.hud.tolak_ajakan()
			benda.call("pakai", p)
			return
	if is_instance_valid(benda) and benda.is_inside_tree():
		j.hud.tandai(_titik(benda), clampf(float(benda.call("jari")), 0.10, 0.34), maju, lama >= 0.0)


## Alat yang tampak di tangan selama pekerjaan ini.
func _alat_untuk(b: Node3D) -> String:
	var j := Jelajah.ini
	if b is Lewat:
		return (b as Lewat).perlu
	if b is Jendela:
		return "tojok"
	if b is Pintu:
		return "gunting" if (b as Pintu).kunci in ["rantai", "gembok"] else ""
	if b is PintuBesi:
		return {"rantai": "gunting", "engkol": "engkol"}.get((b as PintuBesi).bagian_sekarang(), "")
	if b is Perangkat:
		return (b as Perangkat).j_alat if j.punya((b as Perangkat).j_alat) else ""
	return ""
