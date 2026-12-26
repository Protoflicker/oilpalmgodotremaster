class_name Alur
extends RefCounted
## Sampai mana ceritanya. Semuanya berasal dari satu daftar fakta, data["tahu"], jadi urutan pemain
## menemukannya bebas. Dari situ dihitung babnya, tujuan yang tertulis di layar, dan halaman
## "Yang kutahu" di tas.
##
## Fakta: bus (turun di halte), pintu (mandor bilang Bapak dipindah), piring (ia bicara dengan piring
## Bapak), surat (ia yang mengetik), nomor (kamar Bapak nomor lima), kamar (surat di kamar Bapak),
## kamar_dengar, log, gerbang (ia bercerita dari luar gerbang pabrik), perusahaan, ibu, tangga, slip,
## endang, ratna, yanto, dan kenangan yang sudah dijalani: k97, k98, kg, ks.

const JUDUL_BAB := [
	["Sei Ranggas Estate", "Kebun Sei Ranggas"], ["Who is Ratna?", "Siapa Ratna?"], ["Room five", "Kamar nomor lima"],
	["2:17 a.m.", "Pukul 02.17"], ["The iron door", "Pintu besi"], ["The last night", "Malam terakhir"],
]

## Satu kalimat di kiri atas layar. Urutannya diatur tujuan().
const TUJUAN := {
	"t_mandor": ["Find somebody to ask. Someone is lighting lamps in the barracks, over on the left.", "Cari orang yang bisa ditanya. Di barak sebelah kiri ada yang sedang menyalakan lampu."],
	"t_lampu": ["He still has lamps to light. After that he'll go home and cook. Follow him, but not too close.", "Lampunya belum menyala semua. Habis itu ia pulang dan masak. Ikuti dari jauh."],
	"t_piring": ["Find out who he's cooking for. The dining room windows are to the right of the front steps.", "Cari tahu ia masak buat siapa. Jendela ruang makannya di sebelah kanan tangga depan."],
	"t_kerja": ["Find where he writes the letters. One room on the ground floor is locked.", "Cari di mana ia menulis surat-surat itu. Satu kamar di lantai bawah terkunci."],
	"t_kerja_buka": ["Look around the study.", "Periksa ruang kerjanya."],
	"t_naik": ["The small key must fit something upstairs.", "Kunci kecil itu pasti untuk salah satu pintu di atas."],
	"t_ketik": ["Look at the sheet in the typewriter.", "Lihat kertas yang masih terpasang di mesin tik."],
	"t_ngumpet": ["He's coming up. Hide, and listen to what he types.", "Ia naik. Sembunyi, lalu dengarkan apa yang ia ketik."],
	"t_kotak": ["There's a box in the letter room with Father's name on it. Open it.", "Di kamar surat ada kotak dengan nama Bapak. Buka."],
	"t_nomor": ["Find out which barracks room was Father's. The weigh office must have had a list.", "Cari tahu kamar Bapak di barak nomor berapa. Kantor timbang pasti punya daftarnya."],
	"t_kunci_barak": ["Get into room 5. The ring of room keys hangs in his hall once he's done with the lamps.", "Masuk ke kamar nomor 5. Habis menyalakan lampu, seikat kuncinya ia gantung di aula."],
	"t_kamar": ["Search Father's room.", "Periksa kamar Bapak."],
	"t_kamar_dengar": ["At nightfall, once the lamps are lit, he sits in room 5 and talks. Be in there before he is, or listen at the window.", "Awal malam, habis menyalakan lampu, ia duduk di kamar nomor 5 dan bicara sendiri. Masuk sebelum ia datang, atau dengarkan dari jendela."],
	"t_kamar_besok": ["He's done with the lamps for tonight. Sleep in the guard hut and be at room 5 tomorrow at nightfall.", "Malam ini lampunya sudah menyala semua. Tidur dulu di gardu, besok awal malam sudah harus di kamar nomor 5."],
	"t_layangan": ["Father's kite is still hanging in room 5. Take it down.", "Layangan Bapak masih tergantung di kamar nomor 5. Turunkan."],
	"t_pabrik": ["Find a way into the mill.", "Cari jalan masuk ke pabrik."],
	"t_log": ["Find the control room in the mill, up the iron stairs.", "Cari ruang kendali pabrik, di atas tangga besi."],
	"t_gerbang": ["He's outside the gate, calling you. Listen to him.", "Ia di luar gerbang, memanggilmu. Dengarkan."],
	"t_jam": ["The clock in the control room stopped at 2:17. Look at it.", "Jam di ruang kendali berhenti di 02.17. Lihat."],
	"t_besi_rantai": ["Open the iron door in his hall. First the chain: you need a bolt cutter.", "Buka pintu besi di aulanya. Rantainya dulu: perlu gunting besi."],
	"t_besi_engkol": ["The iron door needs a crank. The mill used them.", "Pintu besinya perlu engkol. Di pabrik pasti ada."],
	"t_besi_kunci": ["Now his big key. He takes it off to wash and to sleep.", "Tinggal kunci besarnya. Ia melepasnya waktu mandi dan waktu tidur."],
	"t_besi_buka": ["You have everything. Open the iron door.", "Semuanya sudah ada. Buka pintu besinya."],
	"t_bawah": ["Go down and look at the boxes.", "Turun, lihat kotak-kotaknya."],
	"t_bicara": ["He's at the foot of the stairs. Talk to him.", "Ia di kaki tangga. Ajak bicara."],
}

## Yang dibacakan di kartu malam: sejauh ini ceritanya.
const REKAP := {
	"r_datang": ["Father's letter this month was written to somebody called Ratna. You've come to ask him about it.", "Surat Bapak bulan ini ditulis untuk orang bernama Ratna. Kamu datang untuk menanyakannya langsung."],
	"r_pintu": ["The foreman says Father was moved to Kalimantan years ago. He was lying, and not very well.", "Kata mandornya, Bapak sudah lama dipindah ke Kalimantan. Ia bohong, dan tidak pintar bohong."],
	"r_piring": ["The foreman lays a plate for Father every evening and talks to it. He knows the letters went into the wrong envelopes.", "Tiap malam mandornya menyiapkan piring buat Bapak dan mengajaknya bicara. Ia tahu suratnya ketukar amplop."],
	"r_surat": ["Pak Kardi types Father's letters, and thirteen others, every month. Father used to live in the barracks. Nobody has told you where he is now.", "Surat-surat Bapak diketik Pak Kardi, bersama tiga belas surat lain, tiap bulan. Dulu Bapak tinggal di barak. Sekarang di mana, belum ada yang bilang."],
	"r_dengar": ["Father died eleven years ago. You heard Pak Kardi say so to the empty bed in room 5.", "Bapak sudah meninggal sebelas tahun yang lalu. Kamu dengar sendiri waktu Pak Kardi bicara ke ranjang kosong di kamar nomor 5."],
	"r_kamar": ["Father died here eleven years ago, the night after the Independence Day party. It happened in the mill.", "Bapak meninggal di sini sebelas tahun yang lalu, malam sesudah pesta tujuh belasan. Kejadiannya di pabrik."],
	"r_gerbang": ["The boiler blew up while Pak Kardi was on the phone, asking for permission to stop it. He told you that himself. About the iron door in his hall he won't say a word.", "Ketelnya meledak waktu Pak Kardi sedang menelepon minta izin mematikannya. Itu ia ceritakan sendiri. Soal pintu besi di aulanya, ia tidak mau bilang apa-apa."],
	"r_akhir": ["Tomorrow the machines come in. The men from the office come tonight, to burn whatever has a name on it.", "Besok alat beratnya masuk. Malam ini orang kantor datang, mau membakar semua yang ada namanya."],
}

## [pertanyaan, [[fakta, jawaban Inggris, Indonesia], ...]]: jawaban terakhir yang faktanya sudah
## diketahui yang ditulis. Pertanyaan tanpa jawaban yang berlaku belum ditulis.
const TANYA := [
	["Where is Father?", "Bapak di mana?", [
		["", "He must be here somewhere. The money comes from here every month.", "Pasti di sekitar sini. Tiap bulan uangnya dikirim dari sini."],
		["pintu", "The foreman says he was moved to Kalimantan. But the letters are postmarked here.", "Kata Pak Mandor sudah dipindah ke Kalimantan. Padahal cap pos suratnya dari sini."],
		["piring", "The foreman lays a plate for him and talks to it as if he were sitting there.", "Pak Mandor menyiapkan piring buat Bapak, lalu mengajaknya bicara seolah orangnya duduk di situ."],
		["kamar", "His room looks as if he only went out for the evening. The calendar says August 1998.", "Kamarnya seperti baru ditinggal sebentar. Kalendernya Agustus 1998."],
		["kamar_dengar", "He's dead. He died here eleven years ago.", "Bapak sudah meninggal. Di sini, sebelas tahun yang lalu."],
		["gerbang", "He died in the mill on 18 August 1998, at 2:17 in the morning, with thirteen others. The fourteen palms behind the house are their graves.", "Bapak meninggal di pabrik, 18 Agustus 1998, pukul 02.17, bersama tiga belas temannya. Empat belas sawit muda di belakang rumah itu kuburan mereka."],
	]],
	["Who is Ratna?", "Ratna itu siapa?", [
		["", "The name in Father's letter this month. It isn't mine.", "Nama di surat Bapak bulan ini. Bukan namaku."],
		["ratna", "Parlin's daughter. Parlin was on the same shift as Father. Her letter came to me and mine went to her.", "Anaknya Parlin, teman satu regu Bapak. Suratnya nyasar ke aku, suratku nyasar ke dia."],
		["yanto", "Parlin's daughter. Yanto swapped our two letters so that somebody would finally ask.", "Anaknya Parlin. Yanto yang menukar surat kami berdua, supaya akhirnya ada yang bertanya."],
	]],
	["Who writes Father's letters?", "Siapa yang menulis surat Bapak?", [
		["piring", "Probably the foreman. He told Father's plate that the letters had gone into the wrong envelopes.", "Kayaknya Pak Mandor. Ia bilang ke piring Bapak kalau suratnya ketukar amplop."],
		["surat", "The foreman, Pak Kardi. He types fourteen of them every month, one for each man's family.", "Pak Kardi, mandornya. Tiap bulan ia mengetik empat belas surat, satu untuk tiap keluarga."],
	]],
	["What happened that night?", "Apa yang terjadi malam itu?", [
		["koran", "The paper says a boiler broke down and nobody was in the building.", "Kata koran, ketelnya rusak dan pabriknya sedang kosong."],
		["log", "The boiler exploded. They had reported it twice, and twice Pak Kardi told them to finish the load first.", "Ketelnya meledak. Sudah dua kali dilaporkan, dan dua kali Pak Kardi menyuruh menghabiskan muatannya dulu."],
		["gerbang", "Twice they asked to shut the boiler down, and twice Pak Kardi said finish the load. When it blew he was on the phone, asking head office for permission.", "Dua kali mereka minta ketelnya dimatikan, dua kali Pak Kardi bilang habiskan dulu. Waktu meledak ia sedang menelepon kantor pusat, minta izin."],
	]],
	["Why was Father there?", "Kenapa Bapak ada di sana?", [
		["slip", "It wasn't his shift. A slip in his locker says he swapped with somebody called Yanto.", "Itu bukan gilirannya. Di lokernya ada surat tukar giliran dengan orang bernama Yanto."],
		["k98", "He took the shift for Yanto, whose wife was having a baby that night.", "Ia menggantikan Yanto, yang istrinya mau melahirkan malam itu."],
	]],
	["Why did nobody tell us?", "Kenapa kami tidak diberi tahu?", [
		["perusahaan", "The company paid Pak Kardi to write in the men's names, so that no family would come looking. After three months they stopped paying.", "Perusahaan membayar Pak Kardi untuk menulis atas nama mereka, supaya tidak ada keluarga yang datang mencari. Baru tiga bulan, bayarannya berhenti."],
		["tangga", "The company only wanted three months of letters. He went on for eleven years, because every letter got an answer and he couldn't stop.", "Perusahaan cuma minta tiga bulan. Ia meneruskannya sebelas tahun, karena tiap surat ada yang membalas dan ia tidak sanggup berhenti."],
	]],
	["Did Mother know?", "Ibu tahu?", [
		["ibu", "Since the second letter. She and Pak Kardi wrote to each other about it for years.", "Tahu, sejak surat kedua. Bertahun-tahun ia surat-suratan dengan Pak Kardi soal itu."],
	]],
	["What happens on the first of July?", "Tanggal satu Juli ada apa?", [
		["kamar_dengar", "The machines come in and flatten the barracks, and then the hill behind the house.", "Alat berat masuk. Barak diratakan, habis itu bukit di belakang rumah."],
		["tangga", "The machines come in. The night before, the men from the office come to get rid of every paper that has a name on it.", "Alat berat masuk. Malam sebelumnya orang kantor datang membereskan semua kertas yang ada namanya."],
	]],
]


static func tahu(fakta: String) -> bool:
	if fakta == "":
		return true
	var d := Jelajah.ini.data
	return (d["tahu"] as Dictionary).has(fakta) or (fakta == "koran" and (d["kertas"] as Dictionary).has("koran"))


## Fakta baru. Mengembalikan false kalau sudah pernah.
static func catat(fakta: String) -> bool:
	if (Jelajah.ini.data["tahu"] as Dictionary).has(fakta):
		return false
	Jelajah.ini.data["tahu"][fakta] = true
	Jelajah.ini.fakta_baru(fakta)
	return true


static func bab() -> int:
	if tahu("ks"):
		return 5
	if not (tahu("pintu") and tahu("piring")):
		return 0
	if not (tahu("surat") and tahu("k97")):
		return 1
	if not (tahu("kamar") and tahu("kamar_dengar") and tahu("k98")):
		return 2
	if not (tahu("gerbang") and tahu("kg")):
		return 3
	return 4


static func judul_bab() -> String:
	return _l(JUDUL_BAB[bab()])


static func rekap() -> String:
	match bab():
		0:
			return _l(REKAP["r_pintu" if tahu("pintu") else "r_datang"])
		1:
			return _l(REKAP["r_piring"])
		2:
			return _l(REKAP["r_dengar" if tahu("kamar_dengar") else "r_surat"])
		3:
			return _l(REKAP["r_kamar"])
		4:
			return _l(REKAP["r_gerbang"])
	return _l(REKAP["r_akhir"])


static func _l(b: Array) -> String:
	return str(b[1 if Loc.lang == "id" else 0])


## Kunci di TUJUAN, atau "" kalau tidak ada yang perlu ditulis.
static func tujuan() -> String:
	var j := Jelajah.ini
	var d := j.data
	var buka: Dictionary = d["buka"]
	var di: Dictionary = j.ruang_di(j.badan.global_position)
	var ruang: String = di.get("nama", "")
	var adegan := j.babak.sedang
	if adegan in ["bus", "temu", "kenangan"]:
		return ""
	match bab():
		0:
			if not tahu("pintu"):
				return "t_mandor"
			return "t_lampu" if j.mandor.keliling_lampu() else "t_piring"
		1:
			if adegan == "ketik":
				return "t_ngumpet"
			if tahu("surat"):
				return "t_kotak"
			if buka.has("surat"):
				return "t_ketik"
			if j.punya("kunci_surat"):
				return "t_naik"
			return "t_kerja_buka" if buka.has("kerja") else "t_kerja"
		2:
			if not tahu("kamar"):
				if not tahu("nomor"):
					return "t_nomor"
				return "t_kamar" if ruang == "kamar_5" else "t_kunci_barak"
			if not tahu("kamar_dengar"):
				return "t_kamar_dengar" if j.mandor.keliling_lampu() else "t_kamar_besok"
			return "t_layangan"
		3:
			if adegan == "gerbang":
				return "t_gerbang"
			if tahu("gerbang"):
				return "t_jam"
			if tahu("log"):
				return ""
			return "t_log" if buka.has("pabrik") or buka.has("corong") else "t_pabrik"
		4:
			var besi: Dictionary = d["besi"]
			if not besi.has("buka"):
				if not besi.has("rantai") and not j.punya("gunting"):
					return "t_besi_rantai"
				if not besi.has("engkol") and not j.punya("engkol"):
					return "t_besi_engkol"
				if not besi.has("kunci") and not j.punya("kunci_besar"):
					return "t_besi_kunci"
				return "t_besi_buka"
			return "t_bicara" if tahu("ibu") and tahu("perusahaan") else "t_bawah"
	return j.akhir.tujuan() if j.akhir != null else ""


static func kalimat(k: String) -> String:
	if k.begins_with("a_"):
		return Jelajah.ini.akhir.kalimat_tujuan(k)
	return _l(TUJUAN[k]) if TUJUAN.has(k) else ""


## Halaman "Yang kutahu": [[pertanyaan, jawaban], ...].
static func yang_kutahu() -> Array:
	var hasil := []
	var l := 1 if Loc.lang == "id" else 0
	for q: Array in TANYA:
		var jawab := ""
		for a: Array in q[2]:
			if tahu(a[0]):
				jawab = a[1 + l]
		if jawab != "":
			hasil.append([q[l], jawab])
	return hasil
