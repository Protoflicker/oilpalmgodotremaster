class_name Lewat
extends Benda
## Tangga panjat, tangga loteng, dan palka: jalan sempit antara dua titik, dilewati dengan satu
## tombol. Sebagian harus dibuka dulu dengan alat, dan setelah itu tetap terbuka.

var id: String = ""
var bawah := Vector3.ZERO              # titik berdiri di kedua ujung (dunia)
var atas := Vector3.ZERO
var tengah := Vector3.INF              # titik yang dilewati di antaranya, kalau ada
var perlu: String = ""                 # alat untuk membukanya; kosong: sudah terbuka
var sisi_perlu: int = 0                # 0 dari mana saja, -1 hanya perlu alat dari bawah, 1 dari atas
var kunci_kalimat: String = "tangga"   # Cerita: <kunci>_alat, <kunci>_tidak
var bunyi_buka: String = "cungkil"
var keras_buka: float = 12.0
var saat_buka := Callable()
var pijakan: float = -1.0              # kaki setinggi ini di atas `bawah` sudah cukup tanpa alat
var terbuka: bool = false
var lama: float = 1.2
var daun: Node3D = null                # tutup yang terangkat sebentar saat dilewati

func _ready() -> void:
	super()
	add_to_group("lewat")
	terbuka = perlu == "" or Jelajah.ini.data["buka"].has(id)
	if terbuka and saat_buka.is_valid():
		saat_buka.call(false)

func _di_atas(p: PemainJelajah) -> bool:
	var y := p.player_body.global_position.y
	return absf(y - atas.y) < absf(y - bawah.y)

## Benda ini lebar secara tegak: titik yang ditatap mengikuti ujung yang dekat.
func titik() -> Vector3:
	var p := Jelajah.ini.pemain
	if p == null:
		return bawah
	var di_atas := _di_atas(p)
	return atas + Vector3.UP * 0.05 if di_atas else Vector3(global_position.x, clampf(p.camera_node.global_position.y + 0.35, bawah.y, atas.y), global_position.z)

func jari() -> float:
	return 0.3

func jauh() -> float:
	return 2.5

func _boleh(p: PemainJelajah) -> bool:
	if terbuka:
		return true
	if pijakan > 0.0 and p.player_body.global_position.y > bawah.y + pijakan:
		return true
	var di_atas := _di_atas(p)
	return (sisi_perlu < 0 and di_atas) or (sisi_perlu > 0 and not di_atas)

func ajakan(p: PemainJelajah) -> String:
	if not _boleh(p):
		return Cerita.t(kunci_kalimat + ("_alat" if Jelajah.ini.punya(perlu) else "_tidak"))
	return Cerita.t("turun" if _di_atas(p) else "naik")

func tahan(p: PemainJelajah) -> float:
	if _boleh(p):
		return 0.0
	return 1.4 if Jelajah.ini.punya(perlu) else -1.0

func pakai(p: PemainJelajah) -> void:
	if tahan(p) < 0.0:
		Jelajah.ini.amati("lewat_" + id)
		return
	if not _boleh(p):
		buka()
		return
	if not terbuka and pijakan <= 0.0:
		buka()
	var dari := p.player_body.global_position
	var di_atas := _di_atas(p)
	var ujung := bawah if di_atas else atas
	var titik_jalan: Array = [dari]
	if tengah != Vector3.INF:
		titik_jalan.append(tengah if di_atas else Vector3(tengah.x, lerpf(dari.y, tengah.y, 0.45), tengah.z))
		if not di_atas:
			titik_jalan.append(tengah)
		else:
			titik_jalan.append(Vector3(tengah.x, lerpf(tengah.y, ujung.y, 0.7), tengah.z))
	titik_jalan.append(ujung)
	Bunyi.di(titik(), "langkah_kayu", -10.0, 16.0, 0.8)
	NoiseManager.emit_noise(dari, 4.0, "tangga")
	if daun:
		var tw := create_tween()
		tw.tween_property(daun, "rotation:x", deg_to_rad(-104.0), 0.22)
		tw.tween_property(daun, "rotation:x", 0.0, 0.4).set_delay(maxf(lama - 0.1, 0.2))
	p.jalankan(titik_jalan, lama, 1.0)

func buka() -> void:
	terbuka = true
	Jelajah.ini.catat_buka(id)
	Bunyi.di(titik(), bunyi_buka, -1.0, 40.0)
	NoiseManager.emit_noise(titik(), keras_buka, "cungkil")
	if saat_buka.is_valid():
		saat_buka.call(true)
