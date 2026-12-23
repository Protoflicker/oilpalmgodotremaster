class_name CeritaKalah
extends RefCounted
## Menyusun kalimat layar kalah: apa yang terjadi, dan satu saran yang cocok dengan sebabnya.
## data diisi oleh yang menangkap (lihat HarvesterNPC._catat_sebab) dan GameModeManager._lose.

static func cerita(sebab: String, data: Dictionary) -> String:
	match sebab:
		"penjaga":
			var kalimat := ""
			var bunyi: String = data.get("bunyi", "")
			if bunyi != "":
				kalimat = Loc.t("why_heard_" + bunyi) + " "
			if data.has("semak"):
				return kalimat + Loc.t("why_bush")
			return kalimat + Loc.t("why_" + String(data.get("cara", "jalan"))) % int(data.get("jarak", 5))
		"harimau":
			return Loc.t("why_harimau") % int(data.get("bawa", 0))
		"waktu":
			var kurang := int(data["kuota"]) - int(data["kg"])
			return Loc.t("why_short") % kurang if kurang > 0 else Loc.t("why_late")
	return Loc.t("why_" + sebab)

static func saran(sebab: String, data: Dictionary) -> String:
	match sebab:
		"penjaga":
			if data.has("semak"):
				return Loc.t("tip_bush")
			if int(data.get("bawa", 0)) >= 40:
				return Loc.t("tip_heavy") % Settings.nama_tombol("drop_load")
			match String(data.get("cara", "jalan")):
				"senter":
					return Loc.t("tip_senter") % Settings.nama_tombol("flashlight")
				"lari":
					return Loc.t("tip_lari") % Settings.nama_tombol("crouch")
				"jongkok":
					return Loc.t("tip_jongkok") % Settings.nama_tombol("throw_stone")
			return Loc.t("tip_jalan") % Settings.nama_tombol("crouch")
		"ular":
			return Loc.t("tip_ular") % Settings.nama_tombol("harvest")
		"sopir":
			return Loc.t("tip_sopir") % Settings.nama_tombol("throw_stone")
		"waktu":
			return Loc.t("tip_short" if int(data["kg"]) < int(data["kuota"]) else "tip_late")
	return Loc.t("tip_" + sebab)
