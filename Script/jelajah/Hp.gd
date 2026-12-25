class_name Hp
extends RefCounted
## SMS di HP pemain, tahun 2009: sinyalnya cuma ada di beberapa tempat, dan pesannya masuk begitu ia
## sampai di sana. Isi percakapannya di Naskah.PESAN. Yang sudah masuk disimpan di data["pesan"]:
## tahap -> cabang yang dipilih pemain. Dibaca dan dibalas di BukuJelajah.gd.

## [tahap, fakta yang harus sudah diketahui, pengirimnya]. Tahap dari orang yang sama berurutan: yang
## berikutnya menunggu yang sebelumnya dijawab.
const TAHAP := [["ibu_1", "bus", "ibu"], ["kenal", "piring", "ratna"], ["cari", "surat", "ratna"], ["tanya", "gerbang", "ratna"], ["ibu_2", "ks", "ibu"]]
## Tempat bersinyal di peta: nama di Halaman.TEMPAT.
const BERSINYAL: Array[String] = ["gardu", "makam", "menara", "rumah"]


## Halte dan gardunya, bukit makam, loteng rumah, dan panggung menara air.
static func ada_sinyal() -> bool:
	var j := Jelajah.ini
	var p := j.badan.global_position
	var d := Vector2(p.x, p.z)
	if d.distance_to(Vector2(Babak.HALTE.x, Babak.HALTE.z)) < 12.0 or d.distance_to(Halaman.TEMPAT["makam"]) < 11.0:
		return true
	return p.y > Halaman.MENARA.y + 5.0 and d.distance_to(Halaman.TEMPAT["menara"]) < 5.0 or j.ruang_rumah(p) == "loteng"


static func pengirim(tahap: String) -> String:
	for t: Array in TAHAP:
		if t[0] == tahap:
			return t[2]
	return ""


## Nama yang tertulis di atas percakapannya. Nomor Ratna belum bernama sampai pemain menebaknya.
static func judul(tahap: String) -> String:
	if tahap == "kenal" and (Jelajah.ini.data["pesan"][tahap] as Array).is_empty():
		return Cerita.t("hp_nomor")
	return Naskah.nama(pengirim(tahap))


## {baris: [[siapa, teks], ...], tanya: pilihan yang belum dijawab}
static func percakapan(tahap: String) -> Dictionary:
	var cabang: Array = Jelajah.ini.data["pesan"].get(tahap, [])
	var l := 1 if Loc.lang == "id" else 0
	var baris := []
	var antre: Array = (Naskah.PESAN[tahap] as Array).duplicate()
	var ke := 0
	while not antre.is_empty():
		var b: Array = antre.pop_front()
		if b[0] != "?":
			baris.append([b[0], b[1 + l]])
			continue
		if ke >= cabang.size():
			return {"baris": baris, "tanya": (b[1] as Array).filter(_boleh)}
		for p: Array in b[1]:
			if p[2] == cabang[ke]:
				if not str(p[l]).begins_with("("):          # "(tidak dibalas)" bukan pesan
					baris.append(["a", p[l]])
				antre = Naskah.PESAN_CABANG[p[2]] + antre
		ke += 1
	return {"baris": baris, "tanya": []}


## Kolom keempat sebuah pilihan: yang harus sudah ditemukan pemain ("bagian:nama").
static func _boleh(p: Array) -> bool:
	return p.size() < 4 or (Jelajah.ini.data[str(p[3]).get_slice(":", 0)] as Dictionary).has(str(p[3]).get_slice(":", 1))


static func jawab(tahap: String, cabang: String) -> void:
	(Jelajah.ini.data["pesan"][tahap] as Array).append(cabang)
	Jelajah.ini._nanti_simpan()


static func selesai(tahap: String) -> bool:
	return Jelajah.ini.data["pesan"].has(tahap) and (percakapan(tahap)["tanya"] as Array).is_empty()


## Yang sudah masuk, menurut urutan masuknya.
static func yang_ada() -> Array:
	return Jelajah.ini.data["pesan"].keys()


## Pesan yang masuk sekarang, atau "" kalau tidak ada. Dipanggil Babak beberapa kali tiap detik.
static func masuk() -> String:
	if not ada_sinyal():
		return ""
	var pesan: Dictionary = Jelajah.ini.data["pesan"]
	var menunggu := {}
	for t: Array in TAHAP:
		if pesan.has(t[0]):
			if not selesai(t[0]):
				menunggu[t[2]] = true
		elif Alur.tahu(t[1]) and not menunggu.has(t[2]):
			pesan[t[0]] = []
			return t[0]
	return ""
