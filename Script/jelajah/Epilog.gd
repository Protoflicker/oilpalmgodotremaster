class_name Epilog
extends Control
## Penutup ceritanya, sesudah pilihan di halte. Satu halaman untuk tiap keluarga, dan di bawahnya barak
## yang jendelanya menyala satu per satu; kamar yang kotaknya hilang tetap gelap.

const UKURAN := 34
const KIRI := 420.0
const LEBAR := 1080.0
const LAMA := 3.0                      # detik satu halaman, ditambah HURUF untuk tiap hurufnya
const HURUF := 0.07
const BARAK := Rect2(276, 836, 1368, 92)

const JUDUL := {
	"bilang": ["We told them", "Kami bilang"],
	"tulis": ["The first of the month", "Tanggal satu"],
	"undang": ["The seventeenth of August", "Tujuh belas Agustus"],
}

## Tiap halaman: [siapa, Inggris, Indonesia]. Tanpa nama: pembuka dan penutupnya.
const BILANG := [
	["", "July to October 2009. Yanto took all his leave at once and did the driving. Pak Kardi sat behind him with the boxes on the next seat and a list of addresses he knew by heart. You went along to see that he ate something.",
		"Juli sampai Oktober 2009. Yanto mengambil semua cutinya sekaligus dan menyetir sendiri. Pak Kardi duduk di belakangnya, kotak-kotaknya di kursi sebelah, membawa daftar alamat yang sudah ia hafal. Kamu ikut supaya ada yang mengingatkan dia makan."],
	["ngatijo", "Mbok Sri had three plates of pecel on the table before he could open his mouth. He finished his, and then he told her. She sat there for a long time. After that she asked about the pan. He had it in his bag, wrapped in a towel.",
		"Belum sempat Pak Kardi buka mulut, di meja sudah ada tiga piring pecel. Punyanya ia habiskan dulu, baru ia bilang. Mbok Sri duduk diam lama sekali. Habis itu ia tanya wajannya. Ada di tas Pak Kardi, dibungkus handuk."],
	["dulah", "Rohim walked out in the middle of it. An hour later he came back and asked who had taught him to change gear on a hill, then. Pak Kardi had copied that page from a driving manual. \"You left out the clutch,\" said Rohim.",
		"Di tengah cerita Rohim keluar. Sejam kemudian ia balik dan tanya, jadi yang mengajari dia oper gigi di tanjakan itu siapa. Pak Kardi dulu menyalinnya dari buku panduan mengemudi. \"Koplingnya kelupaan,\" kata Rohim."],
	["parlin", "Ratna told her grandmother in Batak, in the kitchen, with the door shut. Afterwards the old lady took Pak Kardi's face in both hands and said something that Ratna wouldn't translate. In September Ratna started at the midwife school. The red shoes are on her desk with her pens in them.",
		"Ratna yang bilang ke opungnya, pakai bahasa Batak, di dapur, pintunya ditutup. Habis itu opungnya memegang muka Pak Kardi dengan dua tangan dan bilang sesuatu yang tidak mau diterjemahkan Ratna. Bulan September Ratna masuk sekolah bidan. Sepatu merahnya ada di meja belajarnya, jadi tempat pulpen."],
	["bakri", "The religious office wanted Aisyah's father there in person, or his death certificate, and the company had left that undone for eleven years. Pak Kardi went to the registry with her and gave them the day and the hour. The clerk typed with two fingers. Pak Kardi had to sit on his hands.",
		"KUA minta bapaknya Aisyah datang, atau surat kematiannya, dan surat itu sebelas tahun tidak diurus perusahaan. Pak Kardi ikut ke catatan sipil dan menyebutkan hari dan jamnya. Petugasnya mengetik pakai dua jari. Tangan Pak Kardi gatal melihatnya."],
	["tumino", "Agus listened to the end. Then he wanted to know about the letter in June, the one with the cough. \"Whose cough was it?\" \"Mine,\" said Pak Kardi. \"I didn't chew them.\"",
		"Agus mendengarkan sampai habis. Lalu ia tanya soal surat bulan Juni, yang katanya batuk. \"Itu batuknya siapa?\" \"Aku,\" kata Pak Kardi. \"Permennya tidak kukunyah.\""],
	["usman", "Halimah had two piles ready on the table. \"These are his,\" she said. \"I don't know who held the pen, but they're his. Those are yours.\" She kept both. Pak Kardi gave her the exercise book, and she read the last page out loud, by herself.",
		"Halimah sudah menyiapkan dua tumpukan di meja. \"Yang ini dari dia,\" katanya. \"Siapa yang pegang pulpennya aku tidak tahu, tapi ini dia. Yang itu dari Bapak.\" Dua-duanya ia simpan. Pak Kardi menyerahkan buku tulisnya, dan halaman terakhirnya ia baca keras-keras, sendiri."],
	["marsan", "Marsan's father wanted the real figure. It's written inside the helmet, seven in one match, so Pak Kardi had to tell him about the match too. The other side were children from the village, and Marsan let every third shot in to keep them playing. The old man laughed until he had to sit down.",
		"Bapaknya Marsan minta angka yang jujur. Angkanya tertulis di dalam helm, tujuh gol sekali main, jadi Pak Kardi harus menceritakan pertandingannya juga. Lawannya anak-anak kampung, dan tiap tendangan ketiga Marsan biarkan masuk supaya mereka mau main terus. Bapaknya tertawa sampai harus duduk."],
	["giran", "Lastri asked if the radio still worked. It was still on his station. They had tea in the kitchen until the programme was over, and Pak Kardi dried the cups. She does pumps for the whole lane now, five thousand each.",
		"Lastri tanya radionya masih bunyi apa tidak. Masih, gelombangnya juga belum dipindah. Mereka minum teh di dapur sampai siarannya habis, lalu Pak Kardi yang mengelap gelasnya. Sekarang Lastri terima pasang klep satu gang, lima ribu satu rumah."],
	["rusli", "The twins wanted examples, so he gave them a true one. Their father had the guard hut that night. He heard the bang from the gate, and he ran towards it. They made Pak Kardi tell it twice, and the second time they corrected him.",
		"Si kembar minta contoh, jadi Pak Kardi kasih satu yang betulan. Malam itu bapak mereka jaga di gardu. Ia dengar ledakannya dari gerbang, lalu lari ke sana. Pak Kardi disuruh cerita dua kali, dan yang kedua kali mereka yang membetulkan."],
	["paimin", "Giran had taped the party in 1998. Between two songs you can hear somebody ask, \"What am I supposed to say?\" Sari had told her class that her father had a deep voice. It's high, and he had a cold that day.",
		"Tahun 1998 Giran merekam pestanya di kaset. Di antara dua lagu kedengaran ada yang tanya, \"Aku disuruh ngomong apa?\" Di sekolah Sari menulis suara bapaknya berat. Ternyata cempreng, dan hari itu sedang pilek."],
	["hotman", "Tio had changed the second line of her father's song because it didn't fit. Pak Kardi put the songbook next to the copy he'd sent her. He had copied the line wrong. Hers was closer to what Hotman had written.",
		"Baris kedua lagu bapaknya diganti Tio karena tidak pas. Pak Kardi mencocokkan buku lagunya dengan salinan yang dulu ia kirim. Ternyata ia sendiri yang salah salin, dan punya Tio lebih dekat ke tulisan Hotman."],
	["jumadi", "Mak Ijah forgets. Pak Kardi told her three times in one afternoon, and three times it was news to her. He didn't tell her a fourth time. He still writes to her on the first of the month, and she still asks if he's eaten.",
		"Mak Ijah pelupa. Dalam satu sore Pak Kardi bilang tiga kali, dan tiga-tiganya Mak Ijah baru dengar. Yang keempat tidak jadi. Tiap tanggal satu ia masih kirim surat ke sana, dan Mak Ijah masih tanya sudah makan belum."],
	["sahrul", "Yanti had left Jalan Kenanga in 1997. The bus drivers asked for her from terminal to terminal until one of them knew the name. She'd been writing to her brother too, to the estate's post box, which the company gave up in 1999.",
		"Yanti pindah dari Jalan Kenanga tahun 1997. Sopir-sopir bus menanyakannya dari terminal ke terminal sampai ada yang kenal. Selama itu ia juga menulis ke adiknya, lewat kotak pos kebun, yang ditutup perusahaan tahun 1999."],
	["sarman", "Your mother had the coffee ready before the bus stopped. Pak Kardi took his hat off and asked her how she was. \"You see?\" she said to you. \"That's how I knew.\"",
		"Kopinya sudah siap sebelum busnya berhenti. Pak Kardi melepas topinya dan tanya Ibu apa kabar. \"Nah, kan,\" kata Ibu ke kamu. \"Dari situ Ibu tahunya.\""],
	["", "In November fourteen families took PT Mitra Ranggas Sawit to court. Pak Kardi was the first witness. When the judge thanked him he stayed in his seat, because he hadn't got to his own part yet.",
		"Bulan November empat belas keluarga menggugat PT Mitra Ranggas Sawit. Pak Kardi saksi pertama. Waktu hakim bilang terima kasih ia tetap duduk, soalnya bagiannya sendiri belum ia ceritakan."],
	["", "The hill is still there. Rahmat made the name boards and Usman's Giarto painted the letters, with the belly of the G on the left.\n\nIn December, on the night bus somewhere past Jambi, Pak Kardi opened the envelope from Semarang. \"There's a room for you here,\" it said. \"You don't have to explain anything. Tell me when.\" He rang her from your stall, and you didn't charge him.",
		"Bukitnya masih ada. Papan namanya Rahmat yang buat, hurufnya Giarto yang cat, anaknya Usman, dengan perut huruf G di kiri.\n\nBulan Desember, di bus malam lewat Jambi, Pak Kardi membuka amplop dari Semarang. \"Di sini ada kamar buat Bapak,\" tulis Endang. \"Tidak usah menjelaskan apa-apa, bilang saja kapan.\" Ia menelepon dari kiosmu. Tidak kamu tarik bayaran."],
]

const TULIS := [
	["", "August 2009. You do the typing now. For the first three months Pak Kardi dictates, in the back room of your stall. After that he reads your letters through and puts the commas back.",
		"Agustus 2009. Sekarang kamu yang mengetik. Tiga bulan pertama Pak Kardi mendikte di kamar belakang kiosmu. Sesudah itu ia cuma membaca ulang dan mengembalikan komanya."],
	["ngatijo", "You send the pan to Wonogiri by bus, with a letter in which Ngatijo is sorry it took so long. Mbok Sri answers the same week. Who has been scrubbing it, and what with?",
		"Wajannya kamu kirim ke Wonogiri naik bus, pakai surat: Ngatijo minta maaf baru sempat. Minggu itu juga Mbok Sri membalas. Yang menggosok wajannya siapa, dan digosok pakai apa?"],
	["dulah", "Rohim asks his father if he should borrow for a second truck. You're nineteen, and the biggest thing you've borrowed is a bicycle. You write that he should sleep on it for a month. Your mother says that about most things.",
		"Rohim tanya bapaknya, sebaiknya pinjam uang untuk truk kedua atau tidak. Umurmu sembilan belas, dan yang paling besar pernah kamu pinjam itu sepeda. Kamu tulis supaya dipikir dulu sebulan. Ibumu bilang begitu soal hampir semua hal."],
	["parlin", "Ratna writes to her grandmother as her own father. She does it at your counter, first on the back of a price list and then on the machine. Her spelling is too good, so you put in two mistakes for her.",
		"Ratna menulis untuk opungnya sebagai bapaknya sendiri. Ia mengerjakannya di mejamu, di balik daftar harga pulsa dulu, baru di mesin tik. Ejaannya terlalu rapi, jadi kamu tambahi dua salah ketik."],
	["bakri", "The letter for Aisyah's wedding has to be signed in front of a witness. It's the best signature Pak Kardi has ever done. The witness is Yanto, and for a week Yanto can't eat.",
		"Surat wali untuk nikahnya Aisyah harus ditandatangani di depan saksi. Itu tanda tangan Pak Kardi yang paling bagus. Saksinya Yanto, dan seminggu Yanto tidak enak makan."],
	["tumino", "Agus asks what the two of them caught in the river when he was six. You guess catfish. The next month there's no letter from him, and the month after that there isn't one either. In March he sends a card to say that the money has arrived, thank you.",
		"Agus tanya, waktu ia umur enam tahun mereka berdua dapat ikan apa di kali. Kamu tebak lele. Bulan depannya tidak ada surat dari dia, bulan berikutnya juga tidak. Bulan Maret datang kartu: uangnya sudah sampai, terima kasih."],
	["usman", "Halimah used to sign her letters \"your wife\". Now she signs with her full name, as you would for a parcel.",
		"Dulu Halimah menutup suratnya dengan \"istrimu\". Sekarang ia menulis nama lengkap, seperti orang mengambil paket."],
	["marsan", "Marsan's father wants to know what he thinks of the new coach. You've started reading the sports page.",
		"Bapaknya Marsan tanya pendapatnya soal pelatih yang baru. Sekarang kamu langganan halaman olahraga."],
	["giran", "Lastri sends a drawing of a neighbour's pump and asks Giran what the noise is. You take it to the workshop in Jalan Pasar. They charge you for the answer, and you type it up as his.",
		"Lastri kirim gambar pompa tetangganya dan tanya ke Giran, itu bunyi apa. Gambarnya kamu bawa ke bengkel di Jalan Pasar. Jawabannya kamu bayar, lalu kamu ketik sebagai jawaban Giran."],
	["rusli", "The twins still want examples. You make up a flood in which their father swims out to a goat. In the rains Husin swims out to a goat. Nur writes to ask what else he's been told.",
		"Si kembar masih minta contoh. Kamu karang cerita banjir, bapaknya berenang menolong kambing. Musim hujan itu Husin berenang menolong kambing. Nur menulis, anak-anak sudah diceritai apa saja."],
	["paimin", "Sari wants her cassette. Yanto reads the newspaper onto it in the deepest voice he has. Sari writes back that he sounds tired and ought to sleep more.",
		"Sari menagih kasetnya. Yanto membacakan koran ke kaset dengan suara paling berat yang ia punya. Sari membalas, suara Bapak kedengaran capek, tidurnya ditambah."],
	["hotman", "Tio sends a ticket for February, in the front row. You go. You stand at the back by the door, and all evening one seat in the front row is empty.",
		"Tio kirim karcis untuk bulan Februari, baris paling depan. Kamu yang berangkat. Kamu berdiri di belakang dekat pintu, dan semalaman satu kursi di baris depan kosong."],
	["jumadi", "Mak Ijah asks if he's eaten. You write down what you had yourself that day. It's the easiest of the fourteen, and you leave it for last.",
		"Mak Ijah tanya sudah makan belum. Kamu tulis saja yang kamu makan sendiri hari itu. Dari empat belas surat ini yang paling gampang, makanya kamu kerjakan terakhir."],
	["sahrul", "In May the bus drivers find Yanti. Her address is on a slip of paper next to the typewriter. Her little brother would be twenty-seven. You don't know what he'd write to her.",
		"Bulan Mei sopir-sopir bus menemukan Yanti. Alamatnya di secarik kertas di samping mesin tik. Adiknya mestinya sekarang dua puluh tujuh. Kamu tidak tahu ia bakal menulis apa."],
	["sarman", "Your mother doesn't get one. On the first of the month she comes over with dinner, sits down next to Pak Kardi, reads the other thirteen and crosses things out.",
		"Ibumu tidak kamu kirimi. Tiap tanggal satu ia datang bawa makan malam, duduk di samping Pak Kardi, membaca yang tiga belas lagi, dan mencoret-coret."],
	["", "The stall brings in more than the palms did, so the money goes out on time.\n\nPak Kardi dies in the rainy season of 2012, in the back room, after lunch. That month you type a fifteenth letter. It takes you four evenings. It goes to Semarang with the sealed envelope in it, and you sign it with your own name.",
		"Hasil kios lebih besar dari hasil sawit, jadi uangnya terkirim tepat waktu.\n\nPak Kardi meninggal musim hujan 2012, di kamar belakang, habis makan siang. Bulan itu kamu mengetik surat yang kelima belas. Empat malam baru jadi. Kamu kirim ke Semarang bersama amplop yang belum dibuka itu, dan kamu tanda tangani dengan namamu sendiri."],
]

const UNDANG := [
	["", "The contractor put a fence round the hill and planted up to it. The man on the excavator won't drive past it after dark. He says it's the slope.",
		"Kontraktornya memagari bukit itu dan menanam sampai ke pagarnya. Operator alat beratnya tidak mau lewat situ kalau sudah gelap. Katanya karena tanjakannya."],
	["", "The next year thirty-one people got off Yanto's bus on the seventeenth of August. The year after that he had to bring a second bus. Mbok Sri cooks on three stones by the fence and complains about it.",
		"Tujuh belas Agustus tahun berikutnya yang turun dari bus Yanto tiga puluh satu orang. Tahun berikutnya lagi ia harus bawa dua bus. Mbok Sri masak di tungku batu dekat pagar, sambil mengomel."],
	["", "Pak Kardi went to live in Semarang with Endang. He took Rusli's flask and one bag. On the first of the month he rings your stall to ask if there's any post, and you read it out to him.",
		"Pak Kardi ikut Endang ke Semarang. Yang ia bawa termos Rusli dan satu tas. Tiap tanggal satu ia menelepon kiosmu, tanya ada surat apa tidak, lalu kamu bacakan."],
]

## Ditambahkan ke halaman yang kotaknya hilang, bergiliran.
const HILANG := {
	"bilang": [
		["The box was gone by then. He wrote down what he still knew of the letters.", "Kotaknya sudah tidak ada. Isi suratnya yang masih ia ingat ia tulis ulang."],
		["He also had to say that the letters had been burnt.", "Ia juga harus bilang bahwa suratnya sudah dibakar."],
		["There was no box to hand over, and he said why.", "Tidak ada kotak yang bisa ia serahkan, dan ia bilang sebabnya."],
	],
	"tulis": [
		["The old letters are gone, so you have to guess.", "Surat lamanya sudah tidak ada, jadi kamu menebak-nebak."],
		["You can't look up what he wrote before, and Pak Kardi doesn't remember all of it.", "Yang dulu pernah ia tulis tidak bisa dicek lagi, dan Pak Kardi tidak ingat semuanya."],
		["The letters burnt in June. You answer as if you still had them.", "Surat-suratnya terbakar bulan Juni. Kamu membalas seolah-olah masih punya."],
	],
}
const HILANG_KHUSUS := {
	"bilang/sahrul": ["There was no box to give her. Pak Kardi told her about the comics and about Pak Jo's cooking.", "Kotaknya sudah tidak ada. Pak Kardi cerita soal komiknya, dan soal masakan Pak Jo."],
	"tulis/sahrul": ["The sixty that came back are gone too.", "Enam puluh surat yang dulu balik juga sudah tidak ada."],
	"tulis/sarman": ["She asked where her own letters went, and you told her.", "Ia tanya suratnya sendiri ke mana, dan kamu bilang apa adanya."],
}
## Hanya kalau kotaknya ada.
const SELAMAT_KHUSUS := {
	"bilang/sahrul": ["She opened the first letter on the bus, with the box on her lap.", "Surat pertama ia buka di bus, kotaknya di pangkuan."],
}
const BILANG_KOSONG := ["July to October 2009. Yanto took all his leave at once and did the driving. Pak Kardi sat behind him with the typewriter on his lap and a list of addresses he knew by heart. You went along to see that he ate something.",
	"Juli sampai Oktober 2009. Yanto mengambil semua cutinya sekaligus dan menyetir sendiri. Pak Kardi duduk di belakangnya, mesin tiknya di pangkuan, membawa daftar alamat yang sudah ia hafal. Kamu ikut supaya ada yang mengingatkan dia makan."]

var _akhir := ""
var _hangus: Array = []
var _halaman: Array = []               # [siapa, teks]
var _ke := -1
var _umur := 0.0
var _tampak := 0.0
var _pergi := false                    # halaman ini sedang memudar, sesudahnya yang berikut
var _nyala: Dictionary = {}            # nama -> 0..1
var _tamat := false
var _musik: AudioStreamPlayer


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS


func buka(akhir: String, hangus: Array) -> void:
	_akhir = akhir
	_hangus = hangus
	_susun()
	_senyapkan()
	_musik = AudioStreamPlayer.new()
	_musik.stream = load("res://soundeffect/penutup.ogg")
	_musik.bus = "Music"
	_musik.volume_db = -8.0
	_musik.finished.connect(_musik.play)
	add_child(_musik)
	_musik.play()
	_buka_halaman(0)


func _l() -> int:
	return 1 if Loc.lang == "id" else 0


func _susun() -> void:
	var naskah: Array = {"bilang": BILANG, "tulis": TULIS, "undang": UNDANG}[_akhir]
	var giliran := 0
	for b: Array in naskah:
		var teks: String = b[1 + _l()]
		var kunci := _akhir + "/" + str(b[0])
		if b[0] == "" and _halaman.is_empty() and _akhir == "bilang" and _hangus.size() >= Cerita.ORANG.size():
			teks = BILANG_KOSONG[_l()]
		if _hangus.has(b[0]):
			if HILANG_KHUSUS.has(kunci):
				teks += " " + str(HILANG_KHUSUS[kunci][_l()])
			else:
				teks += " " + str(HILANG[_akhir][giliran % 3][_l()])
				giliran += 1
		elif SELAMAT_KHUSUS.has(kunci):
			teks += " " + str(SELAMAT_KHUSUS[kunci][_l()])
		_halaman.append([b[0], teks])
	if _akhir == "undang":
		for n in Cerita.ORANG:
			_nyala[n] = 1.0


## Dunianya berhenti di balik layar: suaranya memudar dulu, lalu semuanya dijeda dan tidak digambar lagi.
func _senyapkan() -> void:
	var tw := create_tween().set_parallel(true)
	var j := Jelajah.ini
	j.suasana.set_process(false)
	for kelas: String in ["AudioStreamPlayer", "AudioStreamPlayer3D"]:
		for p in j.find_children("*", kelas, true, false):
			if p.playing:
				tw.tween_property(p, "volume_db", -60.0, 1.4)
	await get_tree().create_timer(1.5).timeout
	if is_inside_tree():
		get_tree().paused = true
		get_viewport().disable_3d = true


func _exit_tree() -> void:
	get_viewport().disable_3d = false


func _buka_halaman(i: int) -> void:
	_ke = i
	_umur = 0.0
	_tampak = 0.0
	_pergi = false
	if i >= _halaman.size():
		return
	var siapa: String = _halaman[i][0]
	if siapa != "" and not _hangus.has(siapa):
		_nyala[siapa] = maxf(float(_nyala.get(siapa, 0.0)), 0.001)
		Bunyi.ui("korek", -15.0)


func terakhir() -> bool:
	return _ke >= _halaman.size()


func _process(delta: float) -> void:
	if _ke < 0:
		return
	_umur += delta
	_tampak = move_toward(_tampak, 0.0 if _pergi else 1.0, delta * (3.2 if _pergi else 1.8))
	for n: String in _nyala:
		_nyala[n] = minf(float(_nyala[n]) + delta * 0.7, 1.0)
	if _pergi and _tampak <= 0.0:
		_buka_halaman(_ke + 1)
	elif not _pergi and not terakhir() and _umur > LAMA + str(_halaman[_ke][1]).length() * HURUF:
		_pergi = true
	queue_redraw()


func _input(event: InputEvent) -> void:
	if _ke < 0 or _umur < 0.45:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if not terakhir():
			for n in Cerita.ORANG:
				if not _hangus.has(n):
					_nyala[n] = 1.0
			_buka_halaman(_halaman.size())
		else:
			_ke_menu()
	elif event.is_action_pressed("harvest") or event.is_action_pressed("ui_accept") or Settings.baru_ditekan(event, "shoot") or event.is_action_pressed("jump"):
		get_viewport().set_input_as_handled()
		lanjutkan()


func lanjutkan() -> void:
	if terakhir():
		_ke_menu()
	elif not _pergi:
		_pergi = true


func _ke_menu() -> void:
	if _tamat:
		return
	_tamat = true
	create_tween().tween_property(_musik, "volume_db", -50.0, 0.5)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	Transisi.ganti("res://Scene/Menu.tscn")


# ===================== GAMBAR =====================
func _draw() -> void:
	if _ke < 0:
		return
	var geser := Vector2((size.x - 1920.0) * 0.5, size.y - 1080.0)
	draw_set_transform(geser)
	_gambar_barak(geser.x)
	var a := smoothstep(0.0, 1.0, _tampak)
	if terakhir():
		_gambar_akhir(a)
	else:
		var siapa: String = _halaman[_ke][0]
		var teks: String = _halaman[_ke][1]
		var y := 216.0
		if siapa != "":
			Cetak.tulis(self, Cetak.TEBAL, Vector2(KIRI, y + 52.0), Naskah.nama(siapa) if siapa != "sarman" else str(["Your father", "Bapakmu"][_l()]), 68, Cetak.terang(a))
			y += 104.0
		elif _ke == 0:
			Cetak.tulis(self, Cetak.TEBAL, Vector2(KIRI, y + 52.0), JUDUL[_akhir][_l()], 92, Cetak.KUNING.lerp(Cetak.terang(), 0.35) * Color(1, 1, 1, a))
			y += 118.0
		draw_multiline_string(Cetak.TEKS, Vector2(KIRI, y + Cetak.TEKS.get_ascent(UKURAN)), teks, HORIZONTAL_ALIGNMENT_LEFT, LEBAR, UKURAN, -1, Cetak.terang(0.88 * a))
	_gambar_tombol(smoothstep(0.8, 1.6, _umur) * a)
	draw_set_transform(Vector2.ZERO)


func _gambar_akhir(a: float) -> void:
	var tamat: Dictionary = Jelajah.ini.data["tamat"]
	var sisa := 3 - tamat.size()
	Cetak.tulis(self, Cetak.TEBAL, Vector2(KIRI, 268), JUDUL[_akhir][_l()], 92, Cetak.KUNING.lerp(Cetak.terang(), 0.35) * Color(1, 1, 1, a))
	var baris := PackedStringArray([["Boxes saved: %d of 14", "Kotak yang selamat: %d dari 14"][_l()] % (Cerita.ORANG.size() - _hangus.size()), ""])
	if sisa > 0:
		baris.append(str([["", ""], ["There is one other ending.", "Masih ada satu akhir lain."], ["There are two other endings.", "Masih ada dua akhir lain."]][sisa][_l()]))
		if not tamat.has("undang"):          # yang satu itu perlu keempat belas kotak
			baris[2] += str((["\nYou need all fourteen boxes for one of them.", "\nSalah satunya perlu keempat belas kotak."] if sisa > 1 else ["\nYou need all fourteen boxes for it.", "\nUntuk yang itu kotaknya harus lengkap."])[_l()])
		baris.append(str(["\"Continue\" in the menu plays the last night again.", "\"Lanjutkan\" di menu mengulang malam terakhir."][_l()]))
	draw_multiline_string(Cetak.TEKS, Vector2(KIRI, 330.0 + Cetak.TEKS.get_ascent(UKURAN)), "\n".join(baris), HORIZONTAL_ALIGNMENT_LEFT, LEBAR, UKURAN, -1, Cetak.terang(0.88 * a))


## Tombol lanjut di sudut kanan bawah layar, dengan kata "Menu" di halaman terakhir.
func _gambar_tombol(a: float) -> void:
	if a <= 0.0:
		return
	var kunci := Settings.nama_tombol("harvest")
	var w := maxf(Cetak.lebar_teks(Cetak.TEBAL, kunci, 22) + 20.0, 38.0)
	var p := Vector2(1800.0 - w, 1000.0)
	if terakhir():
		var kata := "Menu"
		var wk := Cetak.lebar_teks(Cetak.TEKS, kata, 28)
		Cetak.tulis(self, Cetak.TEKS, Vector2(p.x - wk - 14.0, p.y + 26.0), kata, 28, Cetak.terang(0.8 * a))
	Cetak.isi(self, Cetak.tepi(Rect2(p, Vector2(w, 36)), 7, 1.4), Cetak.terang(0.85 * a))
	Cetak.tulis(self, Cetak.TEBAL, Vector2(p.x, p.y + 26.0), kunci, 22, Cetak.tinta(a), HORIZONTAL_ALIGNMENT_CENTER, w)


## Tinta yang ditipiskan dengan warna kertas, tidak tembus pandang.
static func _abu(k: float) -> Color:
	return Cetak.tinta().lerp(Cetak.terang(), k)


## Barak dari samping: empat belas kamar, satu pintu dan satu jendela tiap kamar, bukit di belakangnya.
func _gambar_barak(lebih: float) -> void:
	var kiri := -lebih - 40.0
	var kanan := 1960.0 + lebih
	Cetak.isi(self, PackedVector2Array([Vector2(1010, 930), Vector2(1190, 856), Vector2(1360, 800), Vector2(1530, 772), Vector2(1690, 778), Vector2(1840, 816), Vector2(kanan, 872), Vector2(kanan, 930)]), _abu(0.055))
	for i in Cerita.ORANG.size():
		var x := 1330.0 + i * 37.0 + (12.0 if i % 2 == 0 else -6.0)
		var y := 772.0 + pow((x - 1580.0) / 290.0, 2.0) * 34.0 + (0.0 if i % 2 == 0 else 7.0)
		_gambar_sawit(Vector2(x, y), 46.0 + (i * 7) % 13, i)
	Cetak.isi(self, PackedVector2Array([Vector2(kiri, 926), Vector2(kanan, 926), Vector2(kanan, 1100), Vector2(kiri, 1100)]), _abu(0.03))
	var r := BARAK
	Cetak.isi(self, PackedVector2Array([r.position + Vector2(0, 12), Vector2(r.end.x, r.position.y + 12), r.end, Vector2(r.position.x, r.end.y)]), _abu(0.13))
	Cetak.isi(self, PackedVector2Array([Vector2(r.position.x - 26, r.position.y + 16), Vector2(r.position.x + 4, r.position.y - 40), Vector2(r.end.x - 4, r.position.y - 40), Vector2(r.end.x + 26, r.position.y + 16)]), _abu(0.22))
	for i in 70:
		var x := lerpf(r.position.x - 12.0, r.end.x + 12.0, i / 69.0)
		draw_line(Vector2(x, r.position.y - 36), Vector2(x + (x - 960.0) * 0.012, r.position.y + 13), Cetak.tinta(0.35), 2.0)
	var lebar := r.size.x / Denah.KAMAR.size()
	for i in Denah.KAMAR.size():
		_gambar_kamar(Denah.KAMAR[i], r.position.x + i * lebar, lebar)


func _gambar_kamar(nama: String, x: float, lebar: float) -> void:
	var k: float = smoothstep(0.0, 1.0, float(_nyala.get(nama, 0.0)))
	var bawah := BARAK.end.y
	var api := Cetak.KUNING.lerp(Cetak.terang(), 0.18)
	draw_line(Vector2(x, BARAK.position.y + 16), Vector2(x, bawah), Cetak.tinta(0.6), 3.0)
	var pintu := Rect2(x + 16, bawah - 60, 27, 58)
	var jendela := Rect2(x + 54, bawah - 56, 32, 28)
	Cetak.isi(self, Cetak.tepi(pintu, hash(nama) % 97, 1.0), Cetak.tinta(0.75))
	Cetak.isi(self, Cetak.tepi(jendela.grow(3.0), hash(nama) % 89, 1.0), Cetak.tinta(0.8))
	Cetak.isi(self, Cetak.tepi(jendela, hash(nama) % 83, 0.8), _abu(0.2).lerp(api, k))
	var t := jendela.get_center()
	draw_line(Vector2(t.x, jendela.position.y), Vector2(t.x, jendela.end.y), Cetak.tinta(0.75), 2.4)
	draw_line(Vector2(jendela.position.x, t.y), Vector2(jendela.end.x, t.y), Cetak.tinta(0.75), 2.4)
	if k <= 0.0:
		return
	# cahaya dari celah pintu dan di tanah di depannya
	draw_line(Vector2(pintu.end.x - 2.0, pintu.position.y + 3.0), Vector2(pintu.end.x - 2.0, pintu.end.y), Color(api, 0.8 * k), 2.4)
	for i in 3:
		var w := 40.0 - i * 9.0
		Cetak.gores(self, Vector2(t.x - w, bawah + 13.0 + i * 11.0), Vector2(t.x + w * 0.9, bawah + 12.0 + i * 11.0), 4.6 - i, Color(api, (0.42 - i * 0.11) * k))
	if _ke < _halaman.size() and _halaman[_ke][0] == nama:
		var kuat := (1.0 - smoothstep(1.2, 4.0, _umur)) * k
		if kuat > 0.01:
			Cetak.sinar(self, t, 26.0, 44.0, 12, Color(api, 0.7 * kuat), 5)


func _gambar_sawit(p: Vector2, t: float, i: int) -> void:
	var w := _abu(0.17)
	draw_line(p, p + Vector2(0, -t * 0.55), w, 4.0)
	var puncak := p + Vector2(0, -t * 0.55)
	for n in 7:
		var arah := lerpf(-2.95, -0.19, n / 6.0) + 0.05 * sin(i * 1.7 + n)
		var ujung := puncak + Vector2(cos(arah), sin(arah) * 0.72) * t * 0.62
		ujung.y += absf(cos(arah)) * t * 0.20
		Cetak.gores(self, puncak, ujung, 4.4, w, 0.45)
