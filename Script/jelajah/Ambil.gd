class_name Ambil
extends Benda
## Yang ditemukan: alat dan kunci (dibawa pergi), barang milik satu orang (dilihat, lalu tercatat),
## dan kertas (dibaca, tetap di tempatnya).

var jenis: String = "kertas"
var isi: String = ""
var _nyala: OmniLight3D = null

func _ready() -> void:
	super()
	add_to_group("temuan")

func bisa(_p: PemainJelajah) -> bool:
	return visible

func titik() -> Vector3:
	return to_global(titik_lokal)

func ajakan(_p: PemainJelajah) -> String:
	match jenis:
		"alat":
			return Cerita.t("ambil") % Cerita.t("alat_" + isi)
		"milik":
			return Cerita.t("layangan_turun" if isi == "sarman" and Jelajah.ini.babak.siap_k98() else "lihat")
	return Cerita.t("baca")

func jari() -> float:
	return 0.13

func pakai(p: PemainJelajah) -> void:
	match jenis:
		"alat":
			Jelajah.ini.ambil_alat(isi)
			Bunyi.ui("kunci_gemerincing" if isi.begins_with("kunci") else "ambil", -5.0)
			visible = false
			p.hentak_tusuk()
		"milik":
			Bunyi.ui("ambil", -8.0)
			Jelajah.ini.lihat_milik(isi)
		_:
			Bunyi.ui("kertas", -6.0)
			Jelajah.ini.baca(isi)
