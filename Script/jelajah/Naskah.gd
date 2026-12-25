class_name Naskah
extends RefCounted
## Semua yang diucapkan orang, Inggris lalu Indonesia. Satu baris: [siapa, Inggris, Indonesia, opsi].
##   siapa  "kardi", "aku" (pemain), "pikir" (pikiran pemain, tanpa nama), atau nama orang lain
##   opsi   {"bunyi": suara, "gerak": animasi pembicara, "jeda": detik tambahan sesudahnya}
## Baris yang dimulai "?" adalah pilihan: ["?", [[Inggris, Indonesia, cabang], ...]]. Setelah
## cabangnya selesai, pilihan yang tersisa ditawarkan lagi sampai yang cabangnya kosong dipilih.

const NAMA := {
	"aku": ["You", "Kamu"], "kardi": ["Kardi", "Kardi"], "yanto": ["Yanto", "Yanto"], "sarman": ["Father", "Bapak"], "ibu": ["Mother", "Ibu"],
	"gunadi": ["Gunadi", "Gunadi"], "rendi": ["Rendi", "Rendi"], "ratna": ["Ratna", "Ratna"], "supir": ["Bus driver", "Sopir bus"], "mandor": ["Foreman", "Mandor"],
	"dulah": ["Dulah", "Dulah"], "ngatijo": ["Ngatijo", "Ngatijo"], "parlin": ["Parlin", "Parlin"], "bakri": ["Bakri", "Bakri"], "tumino": ["Tumino", "Tumino"],
	"usman": ["Usman", "Usman"], "marsan": ["Marsan", "Marsan"], "giran": ["Giran", "Giran"], "rusli": ["Rusli", "Rusli"], "paimin": ["Paimin", "Paimin"],
	"hotman": ["Hotman", "Hotman"], "jumadi": ["Jumadi", "Jumadi"], "sahrul": ["Sahrul", "Sahrul"],
	"sri": ["Mbok Sri", "Mbok Sri"], "rohim": ["Rohim", "Rohim"], "rahmat": ["Rahmat", "Rahmat"], "opung": ["Opung", "Opung"], "aisyah": ["Aisyah", "Aisyah"],
	"agus": ["Agus", "Agus"], "halimah": ["Halimah", "Halimah"], "giarto": ["Giarto", "Giarto"], "bapak_marsan": ["Marsan's father", "Bapaknya Marsan"],
	"lastri": ["Lastri", "Lastri"], "nur": ["Nur", "Nur"], "hasan": ["Hasan", "Hasan"], "husin": ["Husin", "Husin"], "sari": ["Sari", "Sari"], "tio": ["Tio", "Tio"],
	"mak_ijah": ["Mak Ijah", "Mak Ijah"], "ibu_tua": ["Ibu", "Ibu"], "bagus": ["Bagus", "Bagus"], "endang": ["Endang", "Endang"], "dewi": ["Dewi", "Dewi"], "yanto_tua": ["Yanto", "Yanto"],
}

# ===================== BERTATAP MUKA =====================
const CAKAP := {
	# --- turun dari bus ---
	"bus": [
		["supir", "Sei Ranggas! Anyone for Sei Ranggas!", "Sei Ranggas! Yang Sei Ranggas!"],
		["supir", "Just you, then. It's been a while since anybody got off here.", "Cuma kamu, ya. Lama juga tidak ada yang turun di sini."],
		["aku", "My father works here.", "Bapak saya kerja di sini."],
		["supir", "Here? What's his name?", "Di sini? Siapa namanya?"],
		["aku", "Sarman.", "Sarman."],
		["supir", "Oh.", "Oh.", {"jeda": 0.8}],
		["supir", "First bus tomorrow is at six. That's me again. If anything's wrong, wait here at the stop and don't go wandering.", "Bus pertama besok jam enam. Saya juga yang bawa. Kalau ada apa-apa tunggu di halte sini, jangan ke mana-mana."],
	],
	"bus_pergi": [
		["pikir", "He drove off in a hurry. He never asked for the fare.", "Ia langsung tancap gas. Ongkosnya belum ditagih."],
	],
	# --- bertemu mandor ---
	"temu_pintu": [
		["mandor", "Yes, coming. I'm coming.", "Ya, sebentar. Sebentar."],
		["mandor", "Who is it, at this hour?", "Siapa, ya? Malam-malam begini."],
	],
	"temu_luar": [
		["mandor", "Hey. Who's that?", "Hei. Siapa itu?"],
		["mandor", "Come into the light. Let me see your face.", "Sini, dekat lampu. Biar kelihatan mukanya."],
	],
	"temu_dalam": [
		["mandor", "What's this? How did you get in?", "Lho. Siapa ini? Kok sudah di dalam?"],
		["aku", "It wasn't locked. I did call out.", "Pintunya tidak dikunci. Saya sudah panggil-panggil."],
	],
	"temu": [
		["aku", "Sorry, sir. I'm looking for my father. He works on this estate.", "Maaf, Pak. Saya cari Bapak saya. Dia kerja di kebun ini."],
		["mandor", "This estate closed years ago, child. I just look after it. What's your father's name?", "Kebun ini sudah lama tutup, Nak. Tinggal saya yang jaga. Siapa nama bapakmu?"],
		["aku", "Sarman.", "Sarman."],
		["mandor", "Sarman.", "Sarman.", {"bunyi": "batuk", "gerak": "Batuk", "jeda": 1.0}],
		["mandor", "You're Sarman's kid. The one with the kites.", "Kamu anaknya Sarman. Yang suka layangan itu."],
		["aku", "So you know him?", "Pak Mandor kenal?"],
		["mandor", "Of course I do. They moved him. To Kalimantan. A good while back.", "Ya kenal. Dia sudah dipindah. Ke Kalimantan. Sudah lama."],
		["?", [
			["This month's letter still has the postmark from here.", "Suratnya bulan ini capnya masih dari sini.", "temu_cap"],
			["Who's Ratna?", "Ratna itu siapa?", "temu_ratna"],
			["If it's closed, why are all the lamps lit in the barracks?", "Kalau tutup, kenapa lampu barak menyala semua?", "temu_lampu"],
			["All right then.", "Ya sudah, Pak.", ""],
		]],
		["mandor", "The last bus is gone. Sleep in the guard hut by the gate, there's a bench in it. Go home in the morning.", "Bus terakhir sudah lewat. Tidur di gardu depan saja, ada dipannya. Besok pagi pulang."],
		["mandor", "And stay out of these buildings. The floors are rotten, and the mill is worse. Enough people have been hurt here.", "Jangan masuk-masuk ke sini, ya. Lantainya banyak yang lapuk, pabrik itu lebih parah. Sudah cukup orang celaka di sini."],
		["mandor", "I've got to get on, the rice isn't on yet. They'll be waiting.", "Saya terus dulu, nasinya belum dimasak. Nanti pada nunggu."],
		["pikir", "They? He just said he was here alone.", "Pada? Katanya tinggal dia sendiri yang jaga."],
	],
	"temu_cap": [
		["mandor", "He sends them here first. Then I post them on.", "Dititip. Suratnya dititip ke sini dulu, baru saya kirim."],
		["aku", "From Kalimantan, by way of here?", "Dari Kalimantan dititip ke sini?"],
		["mandor", "The stamps are cheaper.", "Perangkonya lebih murah."],
	],
	"temu_ratna": [
		["mandor", "Ratna?", "Ratna?"],
		["aku", "His letter starts with \"My child Ratna\". That isn't my name.", "Di suratnya Bapak menulis \"Anakku Ratna\". Nama saya bukan Ratna."],
		["mandor", "Oh, Lord. The envelopes.", "Ya ampun. Amplopnya.", {"bunyi": "batuk", "gerak": "Batuk"}],
		["aku", "What about the envelopes?", "Kenapa amplopnya?"],
		["mandor", "Nothing. I don't know, child. I'm not a clever man.", "Tidak apa-apa. Saya tidak tahu, Nak. Saya ini orang bodoh."],
	],
	"temu_lampu": [
		["mandor", "I light them. All fourteen. So it doesn't look empty from the road.", "Saya yang nyalakan. Empat belas. Biar dari jalan tidak kelihatan kosong."],
		["mandor", "Otherwise you get thieves.", "Nanti banyak maling."],
	],
	"temu_selesai": [
		["pikir", "He never asked which Sarman. And I hadn't said anything about kites.", "Ia tidak tanya Sarman yang mana. Dan aku tidak bilang apa-apa soal layangan."],
	],
	# --- ruang bawah tanah ---
	"kamar_sesudah": [
		["pikir", "Dead. He said it the way you'd mention a leaking tap.", "Meninggal. Ia bilangnya biasa saja, seperti bilang keran bocor."],
		["pikir", "Eleven years. So who was it that wrote to say my handwriting was getting better?", "Sebelas tahun. Jadi yang dulu menulis tulisanku sudah rapi itu siapa?"],
	],
	"gerbang_sesudah": [
		["pikir", "He told me all of it through a gate. He didn't come one step closer.", "Semuanya ia ceritakan dari balik gerbang. Selangkah pun ia tidak maju."],
	],
	"tangga_dulu": [
		["kardi", "Look at them first. Take your time.", "Lihat-lihat dulu. Pelan-pelan saja."],
	],
	"tangga": [
		["kardi", "Well. You got this far.", "Ya sudah. Sudah sampai sini juga."],
		["kardi", "Let me sit down a minute. It's my knees.", "Sebentar, aku duduk dulu. Lututku."],
		["kardi", "Go on and ask. You'll get straight answers tonight.", "Tanya saja. Malam ini kujawab yang benar."],
		["?", [
			["Why didn't you tell us he was dead?", "Kenapa tidak bilang kalau Bapak sudah meninggal?", "tangga_kenapa"],
			["Where did the money come from?", "Uangnya dari mana?", "tangga_uang"],
			["Does my mother know?", "Ibu saya tahu?", "tangga_ibu"],
			["Do any of the other families know?", "Keluarga yang lain ada yang tahu?", "tangga_lain"],
			["That's enough.", "Sudah cukup.", ""],
		]],
		["kardi", "The man from the office is coming tomorrow night. Gunadi, the same one as back then. He wants to tidy up the papers before the contractor takes the land.", "Besok malam orang kantor datang. Pak Gunadi, yang dulu itu. Mau beres-beres kertas sebelum tanahnya dipegang kontraktor."],
		["kardi", "If he burns these boxes, there's nothing left to show those men were ever here.", "Kalau kotak-kotak ini dibakar, tidak ada lagi yang bisa membuktikan mereka pernah kerja di sini."],
		["kardi", "Be as angry with me as you like, later. But tomorrow I could use a hand with the boxes. My back's gone.", "Kamu boleh marah sepuasnya sama aku, nanti. Tapi besok tolong bantu angkat kotak. Punggungku sudah tidak kuat."],
	],
	"tangga_kenapa": [
		["kardi", "At first I was told not to. A man from the office came with money and a sample letter. Three months, he said, until things calm down.", "Awalnya disuruh. Orang kantor datang bawa uang sama contoh surat. Tiga bulan saja, katanya, sampai suasananya tenang."],
		["kardi", "In January the money stopped. I thought, next month I'll tell them. And next month somebody wrote back that the little one had started school.", "Januari uangnya berhenti. Kupikir, bulan depan aku bilang. Eh, bulan depannya ada yang balas, katanya anaknya baru masuk sekolah."],
		["kardi", "What do you answer to that? \"Congratulations, and by the way he's dead\"?", "Masa kubalas, \"Selamat, omong-omong bapaknya sudah meninggal\"?"],
		["kardi", "You must have put off telling your mother something once. A bad mark, a broken plate. Every day it gets harder. Well, this is eleven years of that.", "Kamu pasti pernah menunda bilang sesuatu ke ibumu. Nilai jelek, piring pecah. Tiap hari makin susah. Nah, ini sebelas tahun."],
	],
	"tangga_uang": [
		["kardi", "The fruit. They walked away from this place, but the palms never stopped. I cut it myself and sell it to a dealer.", "Dari buah. Kebunnya ditinggal, tapi buahnya jalan terus. Kupanen sendiri, kujual ke pengepul."],
		["kardi", "Four million two hundred a month. When the price drops I sell something else. The goat. My watch. A gold tooth.", "Empat juta dua ratus sebulan. Kalau harganya jatuh, kujual yang lain. Kambing. Jam tangan. Gigi emas."],
		["aku", "A tooth?", "Gigi?"],
		["kardi", "I don't miss it. I live on rice porridge.", "Tidak kepakai juga. Aku makannya bubur."],
	],
	"tangga_ibu": [
		["kardi", "Your mother was the first to know. From the second letter on.", "Ibumu yang pertama tahu. Dari surat kedua."],
		["kardi", "She asked me to keep going until you were old enough. After that, every year the two of us agreed on next year.", "Dia minta aku terus menulis sampai kamu cukup besar. Habis itu tiap tahun kami sepakat, tahun depan saja."],
		["kardi", "Go easy on her. She and I are the same kind of coward.", "Jangan dimarahi, ya. Kami berdua sama penakutnya."],
	],
	"tangga_lain": [
		["kardi", "No. Thirteen families. Some of them may wonder, but nobody asks.", "Tidak. Tiga belas keluarga. Mungkin ada yang curiga, tapi tidak ada yang tanya."],
		["kardi", "Every month I open the post and hope it isn't this time.", "Tiap bulan aku buka surat balasan sambil berharap jangan yang kali ini."],
	],
	# --- kenangan: Juli 1997 ---
	"k97_awal": [
		["sarman", "There, done. It's a bit crooked, but it'll fly.", "Nah, jadi. Miring sedikit, tapi bisa terbang.", {"gerak": "Jongkok"}],
		["sarman", "Hold the string. When it pulls, let some out. When it goes slack, reel it in.", "Pegang talinya. Kalau kencang, diulur. Kalau kendor, ditarik.", {"gerak": "Jongkok"}],
		["aku", "When are you coming back?", "Bapak pulangnya kapan?"],
		["sarman", "When the bonus comes. After Lebaran at the latest.", "Kalau bonusnya sudah keluar. Paling lambat habis Lebaran.", {"gerak": "Jongkok"}],
		["ibu", "Pak, he's honked twice already.", "Pak, busnya sudah klakson dua kali.", {"bunyi": "klakson", "dari": "supir"}],
		["sarman", "All right, all right. Listen. You run behind the bus. If the kite goes up, I'll see it from the window.", "Iya, iya. Begini. Kamu lari di belakang busnya. Kalau layangannya naik, Bapak lihat dari jendela.", {"gerak": "Jongkok"}],
	],
	"k97_sesudah": [
		["pikir", "He didn't come home that Lebaran. The bonus was late, he wrote. That letter was still his own.", "Lebaran itu Bapak tidak jadi pulang. Bonusnya telat, katanya di surat. Surat yang itu masih tulisan Bapak sendiri."],
	],
	# --- kenangan: 17 Agustus 1998 ---
	"k98_ngatijo": [
		["ngatijo", "Man, have you eaten? No. I can tell from your face.", "Man, sudah makan? Belum. Kelihatan dari mukamu."],
		["ngatijo", "Here. That plate over there is Sahrul's, so keep your hands off it.", "Nih. Yang di piring itu punya Sahrul, jangan disentuh."],
	],
	"k98_marsan": [
		["marsan", "Man! One kick. If it goes in, the coffee's on me tonight.", "Man! Tendang satu. Kalau masuk, kopi nanti malam aku yang bayar."],
		["marsan", "The ball's right there. Come on, don't be shy.", "Bolanya di situ. Ayo, jangan malu-malu."],
	],
	"k98_marsan_lagi": [
		["marsan", "Again! That one didn't count, I wasn't looking.", "Lagi! Yang tadi tidak dihitung, aku belum siap."],
	],
	"k98_hotman": [
		["hotman", "Any requests, Man?", "Mau lagu apa, Man?"],
		["aku", "Something short.", "Yang pendek."],
		["hotman", "Everybody says that.", "Semua orang bilang begitu."],
	],
	"k98_giran": [
		["giran", "One more dangdut song and I'm pulling this cable out.", "Satu lagu dangdut lagi, kabel ini kucabut."],
		["aku", "People like it, Ran.", "Orang-orang suka, Ran."],
		["giran", "People like a lot of things.", "Orang-orang sukanya banyak."],
	],
	"k98_dulah": [
		["dulah", "I finished the trucks. Two of them. One for Rohim, one for Rahmat.", "Truknya sudah jadi, Man. Dua. Satu Rohim, satu Rahmat."],
		["dulah", "Last time I only made one. They didn't speak for a week.", "Dulu aku cuma bikin satu. Seminggu mereka tidak saling ngomong."],
	],
	"k98_usman": [
		["usman", "Man, the letter G. Does the belly go left or right?", "Man, huruf G itu perutnya ke kiri apa ke kanan?"],
		["aku", "Left. What's it for?", "Kiri. Buat apa?"],
		["usman", "My boy's name is Giarto. I should have called him Ali.", "Nama anakku Giarto. Harusnya dulu kunamai Ali saja."],
	],
	"k98_paimin": [
		["paimin", "The day after tomorrow I'm going home, Man. For good this time.", "Besok lusa aku pulang, Man. Pulang betul, tidak balik lagi."],
		["paimin", "I packed a week ago. Every night I take it all out again in case I forgot something.", "Kopernya sudah siap dari minggu lalu. Tiap malam kubongkar lagi, takut ada yang ketinggalan."],
	],
	"k98_bakri": [
		["bakri", "The boiler's been sounding odd since yesterday. I told Pak Kardi.", "Ketelnya dari kemarin bunyinya lain. Sudah kubilang ke Pak Kardi."],
		["bakri", "We'll have another look tonight. Go on, eat something.", "Nanti malam kita lihat lagi. Sudah, makan dulu sana."],
	],
	"k98_tumino": [
		["tumino", "Water's low. It's the dry season.", "Airnya turun. Musim kemarau."],
		["tumino", "My dove hasn't made a sound all day, either. Maybe it's the loudspeakers.", "Perkututku juga diam saja dari pagi. Mungkin karena pengeras suaranya."],
	],
	"k98_rusli": [
		["rusli", "I'm guarding the gate.", "Aku lagi jaga gerbang."],
		["aku", "The gate's over there.", "Gerbangnya di sana."],
		["rusli", "And I can see it perfectly well from here.", "Dari sini juga kelihatan jelas."],
	],
	"k98_jumadi": [
		["jumadi", "Man, how's the shirt? Two weeks from now I'm going to ask her father.", "Man, bagaimana kemejaku? Dua minggu lagi aku mau melamar."],
		["aku", "You've missed a button.", "Kancingnya salah satu."],
		["jumadi", "Since when?", "Dari tadi?"],
		["aku", "All evening.", "Dari tadi."],
	],
	"k98_sahrul": [
		["sahrul", "Pak Man, if anybody asks, I'm nineteen.", "Pak Man, kalau ada yang tanya, umurku sembilan belas, ya."],
		["aku", "Yesterday you were eighteen.", "Kemarin kamu bilang delapan belas."],
		["sahrul", "It was my birthday.", "Kan baru ulang tahun."],
	],
	"k98_parlin": [
		["parlin", "Look at these, Man. Size twenty-nine. She wanted red, so I went to three shops.", "Lihat ini, Man. Nomor dua sembilan. Dia minta merah, sampai kucari di tiga toko."],
		["parlin", "First year of school and she already knows what she wants. She gets that from her grandmother.", "Baru kelas satu sudah tahu maunya apa. Itu dari opungnya."],
	],
	"k98_pidato": [
		["kardi", "Right, everybody. Testing. Testing.", "Ya, saudara-saudara. Tes. Tes."],
		["kardi", "Thank you all for making a noise. Whoever won the pole climb, don't sell the prize to the coffee stall.", "Terima kasih sudah meramaikan. Yang menang panjat pinang, hadiahnya jangan dijual ke warung."],
		["kardi", "Now. The night shift still starts at ten. I know. I know. The tanks have to be empty before the trucks come at five.", "Nah. Regu malam tetap masuk jam sepuluh. Saya tahu. Saya tahu. Tangkinya harus kosong sebelum truk datang jam lima."],
		["kardi", "After that you can sleep till noon. I'll answer for it.", "Habis itu boleh tidur sampai siang. Saya yang tanggung."],
	],
	"k98_yanto": [
		["yanto", "Man. Man, wait. I've been looking all over for you.", "Man. Man, sebentar. Kamu kucari dari tadi."],
		["yanto", "Tini's been having pains since noon. The midwife says it's tonight. And I'm down for ten o'clock.", "Tini mules dari siang. Kata bidannya malam ini. Aku malah kebagian masuk jam sepuluh."],
		["?", [
			["Go on, then. I'll take your shift.", "Ya sudah, sana. Aku yang masuk.", ""],
			["I was going to finish the kite tonight.", "Malam ini aku mau menyelesaikan layangan.", "k98_yanto_b"],
		], "sekali"],
		["yanto", "Sign here first, so Pak Kardi doesn't shout at both of us.", "Tanda tangan dulu di sini, biar kita berdua tidak dimarahi Pak Kardi."],
		["aku", "If it's a boy, don't call him Sarman. One's trouble enough.", "Kalau laki-laki, jangan dinamai Sarman. Satu saja sudah repot."],
		["yanto", "I owe you one, Man.", "Utang satu aku, Man."],
	],
	"k98_yanto_b": [
		["yanto", "Just this once, Man. I'll do two of yours.", "Sekali ini saja, Man. Nanti kuganti dua kali."],
		["aku", "Fine, fine. Go home.", "Iya, iya. Pulang sana."],
	],
	"k98_sesudah": [
		["pikir", "It wasn't his shift. He took it so Yanto could be home for the baby.", "Harusnya bukan Bapak yang masuk. Ia menggantikan Yanto, yang istrinya mau melahirkan."],
	],
	# --- kenangan: 18 Agustus 1998 ---
	"kg_awal": [
		["bakri", "Man, look at the needle. It was three point four just now.", "Man, coba lihat jarumnya. Tadi tiga koma empat."],
	],
	"kg_jarum": [
		["aku", "Three point six.", "Tiga koma enam."],
		["bakri", "The valve should have opened long ago. It's stuck.", "Katupnya harusnya sudah buka dari tadi. Ini macet."],
		["bakri", "I've been up to the house twice. You ring him this time. He might listen to you.", "Aku sudah dua kali ke rumah. Kali ini kamu saja yang telepon, siapa tahu kalau kamu didengar."],
	],
	"kg_telepon": [
		["kardi", "Hello, yes?", "Ya, halo?"],
		["aku", "Pak, it's Sarman. The needle's at three point six and the valve won't open.", "Pak, ini Sarman. Jarumnya tiga koma enam, katupnya tidak mau buka."],
		["kardi", "How many lorries left?", "Tinggal berapa lori?"],
		["aku", "Two.", "Dua."],
		["kardi", "Wait. I'll ring head office first. Don't touch anything until I call you back.", "Tunggu. Aku telepon pusat dulu. Jangan diapa-apakan sebelum aku telepon balik."],
		["giran", "He said wait?", "Disuruh tunggu?"],
		["aku", "He said wait.", "Disuruh tunggu."],
		["giran", "Hm.", "Hm."],
	],
	"kg_ngatijo": [
		["ngatijo", "Rul, run over to the barracks and get my food tin. The one with the sambal.", "Rul, ambilkan rantangku di barak. Yang ada sambalnya."],
		["sahrul", "Now?", "Sekarang?"],
		["ngatijo", "Now. And take your time.", "Sekarang. Jalan saja, tidak usah lari."],
	],
	"kg_hotman": [
		["hotman", "If that thing blows up, I still owe the coffee stall for three weeks.", "Kalau ketel ini meledak, utangku di warung masih tiga minggu."],
		["usman", "Don't say things like that, Man.", "Jangan ngomong begitu, Man."],
	],
	"kg_dulah": [
		["dulah", "Two more lorries and then we sleep till noon. He said so.", "Dua lori lagi, habis itu tidur sampai siang. Pak Kardi sendiri yang janji."],
	],
	"kg_paimin": [
		["paimin", "My last night, Man, and they give me the press.", "Malam terakhirku, Man, malah dikasih mesin kempa."],
	],
	"kg_parlin": [
		["parlin", "I wrapped the shoes in newspaper. Do you think she'll mind that it isn't proper paper?", "Sepatunya kubungkus koran. Kira-kira dia kecewa tidak ya, bukan kertas kado?"],
	],
	"kg_marsan": [
		["marsan", "You still owe me a rematch.", "Kamu masih utang tendangan sama aku."],
	],
	"kg_tumino": [
		["tumino", "The tank's nearly dry. I told him at eleven.", "Tangkinya hampir kering. Jam sebelas sudah kubilang."],
	],
	"kg_jumadi": [
		["jumadi", "Is it always this hot in here?", "Memang biasa sepanas ini?"],
	],
	"kg_kembali": [
		["sahrul", "Here, Pak Jo. The rice is still warm.", "Ini, Pak Jo. Nasinya masih hangat."],
		["ngatijo", "I told you to take your time.", "Kubilang tidak usah lari."],
		["bakri", "Three point nine. And he hasn't called back.", "Tiga koma sembilan. Teleponnya belum bunyi juga."],
		["?", [
			["We'll shut it down ourselves. I'll square it with Pak Kardi.", "Kita matikan sendiri. Nanti aku yang bilang ke Pak Kardi.", ""],
			["Give him one more minute.", "Tunggu sebentar lagi.", "kg_tunggu"],
		], "sekali"],
		["bakri", "The wheel's jammed. It'll take all of us.", "Rodanya keras. Harus ramai-ramai."],
	],
	"kg_tunggu": [
		["bakri", "Man. Listen to it.", "Man. Dengar bunyinya."],
		["aku", "All right. We're doing it. I'll square it with Pak Kardi.", "Ya sudah. Kita matikan. Nanti aku yang bilang ke Pak Kardi."],
	],
	"kg_sesudah": [
		["pikir", "They were all pushing the same wheel. And the phone in the control room never rang.", "Mereka semua mendorong roda yang sama. Telepon di ruang kendali tidak pernah bunyi."],
	],
	# --- kenangan: Oktober 1998 ---
	"ks_awal": [
		["gunadi", "Whenever you're ready, Pak Kardi. Just one to start with, as a sample.", "Silakan, Pak Kardi. Satu saja dulu, untuk contoh."],
		["gunadi", "Sarman. A wife and one child. The child is eight.", "Sarman. Istri satu, anak satu. Anaknya delapan tahun."],
	],
	"ks_saya": [
		["gunadi", "The letter is from Pak Sarman, not from you.", "Ini surat dari Pak Sarman, Pak. Bukan dari Bapak."],
	],
	"ks_kecelakaan": [
		["gunadi", "There was no accident. There was a breakdown, and that's been dealt with.", "Tidak ada kecelakaan. Yang ada kerusakan mesin, dan itu sudah selesai."],
	],
	"ks_layangan": [
		["gunadi", "That's nice. But put 'I', Pak. 'I have made you a new kite.'", "Bagus itu. Tapi pakai 'Bapak', Pak. 'Bapak sudah buatkan layangan baru.'"],
	],
	"ks_dikte": [
		["gunadi", "Shall I read it out for you, Pak? 'Father is well.' That's all they want to know.", "Saya diktekan saja, ya? 'Bapak sehat.' Keluarga cuma mau tahu itu."],
	],
	"ks_cuaca": [
		["gunadi", "Add something about the weather. People like that.", "Tambahkan soal cuaca, Pak. Biar enak dibaca."],
	],
	"ks_salam": [
		["gunadi", "And regards to his mother. You can't go wrong with that.", "Terus titip salam buat ibunya. Itu pasti aman."],
	],
	"ks_akhir": [
		["kardi", "And the signature?", "Tanda tangannya?"],
		["gunadi", "\"Father\" will do. They all sign \"Father\".", "\"Bapak\" saja. Semua bapak tanda tangannya \"Bapak\"."],
		["gunadi", "There, one down. Thirteen to go.", "Nah, satu jadi. Tinggal tiga belas."],
		["kardi", "And after the three months?", "Habis tiga bulan bagaimana, Pak?"],
		["gunadi", "After three months we'll talk again.", "Habis tiga bulan ya kita bicarakan lagi."],
	],
	# --- malam terakhir ---
	"akhir_ranjang": [
		["kardi", "Is that you, child? What time is it?", "Kamu, Nak? Jam berapa ini?", {"bunyi": "batuk"}],
		["aku", "Past seven. The lamps in the barracks aren't lit.", "Lewat jam tujuh. Lampu barak belum menyala, Pak."],
		["kardi", "I know. My legs won't have it. I've been shivering since the afternoon.", "Aku tahu. Kakiku tidak mau diajak. Dari sore menggigil terus."],
		["kardi", "Would you do it for me? The keys are in the hall. It's only fourteen.", "Tolong kamu saja, ya. Kuncinya di aula. Cuma empat belas."],
		["kardi", "Say good evening when you go in. You don't have to. I always do.", "Kalau masuk, bilang permisi. Tidak wajib. Aku saja yang biasa begitu."],
	],
	"akhir_ranjang_lagi": [
		["kardi", "The keys are in the hall, on the hook.", "Kuncinya di aula, di gantungan."],
		["kardi", "Start wherever you like. I start with Giran.", "Mulai dari mana saja boleh. Aku biasanya dari Giran."],
	],
	"akhir_gerobak": [
		["kardi", "They're here. I saw the headlights. No, I'm up, I'm up. I've had worse.", "Mereka datang. Kelihatan lampu mobilnya. Aku bisa bangun kok. Pernah lebih parah dari ini.", {"bunyi": "batuk"}],
		["kardi", "Bring the boxes up to the kitchen door. I've put the handcart there. I'll stack them.", "Bawa kotaknya ke pintu dapur. Gerobaknya sudah kutaruh di situ. Aku yang menyusun."],
		["kardi", "They'll do the office first, then the barracks. Keep them busy if you can. You know how. You did it to me for a week.", "Mereka ke kantor dulu, baru ke barak. Kalau bisa bikin mereka repot. Kamu kan jago. Seminggu ini aku yang kamu kerjai."],
	],
	"akhir_lengkap": [
		["kardi", "That's the last of them. Now down to the bus stop, before it gets light.", "Sudah semua. Sekarang ke halte, sebelum terang."],
		["kardi", "I'll go in front with the lantern off. Push slowly on the way down, it runs away from you.", "Aku jalan di depan, lenteranya kumatikan. Di turunan dorongnya pelan-pelan, suka lari sendiri."],
	],
	# baris kedua disisipkan MalamAkhir: kotak siapa saja yang hilang
	"akhir_sebagian": [
		["kardi", "That's all, then. Which ones are missing?", "Berarti cuma ini. Yang tidak dapat punya siapa?"],
		["kardi", "I know their addresses by heart. I'll tell them myself that I lost them.", "Alamatnya aku hafal semua. Nanti aku sendiri yang bilang kalau hilang."],
		["kardi", "Down to the bus stop now, before it gets light.", "Sekarang ke halte, sebelum terang."],
		["kardi", "I'll go in front with the lantern off. Push slowly on the way down, it runs away from you.", "Aku jalan di depan, lenteranya kumatikan. Di turunan dorongnya pelan-pelan, suka lari sendiri."],
	],
	"akhir_kosong": [
		["kardi", "All of them?", "Semuanya?"],
		["aku", "All of them.", "Semuanya, Pak."],
		["kardi", "Well. I still know what was in them.", "Ya sudah. Isinya masih kuingat.", {"jeda": 0.8}],
		["kardi", "Take the typewriter, at least. Then the cart isn't for nothing.", "Bawa mesin tiknya saja. Biar gerobaknya tidak percuma."],
		["kardi", "Down to the bus stop now, before it gets light.", "Sekarang ke halte, sebelum terang."],
		["kardi", "I'll go in front with the lantern off. Push slowly on the way down, it runs away from you.", "Aku jalan di depan, lenteranya kumatikan. Di turunan dorongnya pelan-pelan, suka lari sendiri."],
	],
	"akhir_cukup": [
		["kardi", "There are more down there.", "Di bawah masih ada."],
		["?", [["I'm getting them.", "Kuambil dulu.", ""], ["We can't wait any longer. Let's go.", "Tidak bisa nunggu lagi, Pak. Ayo berangkat.", "akhir_pergi"]], "sekali"],
	],
	"akhir_pergi": [
		["kardi", "You're sure? Whatever we leave, they'll burn.", "Yakin? Yang ditinggal pasti mereka bakar."],
		["?", [["I'm sure.", "Yakin.", "akhir_yakin"], ["Wait. One more trip.", "Sebentar. Sekali lagi.", ""]], "sekali"],
	],
	"akhir_ampun": [
		["rendi", "Got you. Keep still, will you? I'm not going to hurt you.", "Nah, kena. Diam dulu, ya. Tidak diapa-apakan kok."],
		["rendi", "How old are you?", "Umurmu berapa?"],
		["aku", "Nineteen. My father worked here. There's a box downstairs with his name on it.", "Sembilan belas. Bapakku dulu kerja di sini. Di bawah ada kotak yang ada namanya."],
		["rendi", "He told me it was old invoices.", "Kata Pak Gunadi cuma kuitansi lama."],
		["aku", "It's letters.", "Itu surat."],
		["rendi", "Go on, then. I didn't see you. I can do that once.", "Ya sudah, sana. Aku tidak lihat kamu. Tapi sekali ini saja.", {"jeda": 0.5}],
	],
	"akhir_tangkap_lagi": [
		["rendi", "I told you, once.", "Kan sudah kubilang, sekali saja."],
		["aku", "There are only a few boxes left.", "Kotaknya tinggal sedikit."],
		["rendi", "He's counting them now. I'm sorry. Come on.", "Sekarang dia hitung. Maaf, ya. Ayo."],
	],
	"akhir_tangkap_dua": [
		["gunadi", "You again.", "Kamu lagi."],
		["gunadi", "Rendi, the warehouse. And shut the door properly this time.", "Rendi, ke gudang. Kali ini pintunya yang benar."],
		["rendi", "Yes, Pak.", "Iya, Pak."],
	],
	"akhir_tangkap_tiga": [
		["rendi", "You again. Look, I've got a family.", "Kamu lagi. Aku punya keluarga, lho."],
		["aku", "How many boxes has he got?", "Dia sudah dapat berapa kotak?"],
		["rendi", "Don't ask me that.", "Jangan tanya aku."],
	],
	"akhir_tangkap": [
		["gunadi", "And who are you supposed to be?", "Lho, kamu ini siapa?"],
		["aku", "Sarman's child.", "Anaknya Sarman."],
		["gunadi", "I don't know any Sarman. Rendi, put this one in the warehouse until we're done.", "Saya tidak kenal Sarman. Rendi, taruh di gudang dulu sampai kita selesai."],
		["rendi", "Sorry about this. It's only for a bit.", "Maaf, ya. Sebentar saja kok."],
	],
	"fajar_bangku": [
		["kardi", "So this is the bench. A hundred and twenty-nine times I've posted letters from here, and I never sat down.", "Ini dia bangkunya. Seratus dua puluh sembilan kali aku kirim surat dari sini, duduknya baru sekarang."],
		["kardi", "I found this in my jacket. It's from Endang, 2004.", "Ini ketemu di jaketku. Dari Endang, tahun 2004."],
		["aku", "You haven't opened it.", "Belum dibuka."],
		["kardi", "I wrote \"tomorrow\" on the back.", "Di belakangnya kutulis \"besok\"."],
		["aku", "That's five years ago.", "Itu lima tahun yang lalu, Pak."],
		["kardi", "I can count.", "Aku bisa ngitung.", {"jeda": 0.6}],
		["kardi", "There he is. On time, for once.", "Nah, itu busnya. Tumben tepat waktu."],
	],
	"fajar": [
		["yanto", "Sei Ranggas! Anyone for", "Sei Ranggas! Yang Sei"],
		["yanto", "Pak Kardi. You're outside the gate.", "Pak Kardi. Kok sampai di luar gerbang."],
		["kardi", "You swapped the envelopes, Yan.", "Amplopnya kamu yang tukar, Yan."],
		["yanto", "Yes.", "Iya."],
		["yanto", "I've been carrying those letters for nine years. Every first of the month I hold them, and I know Sarman was on that shift because of me.", "Sembilan tahun aku yang antar surat-surat itu. Tiap tanggal satu kupegang, dan aku tahu Sarman masuk malam itu gara-gara aku."],
		["yanto", "My Bagus turns eleven in August. He was born at ten to two. By the time I'd held him, all of you were gone.", "Bagus umurnya sebelas bulan Agustus nanti. Lahirnya jam dua kurang sepuluh. Baru kugendong sebentar, kalian semua sudah tidak ada."],
		["yanto", "They told me about the machines coming. I thought, if nobody says anything now, nobody ever will. So I opened two of them and swapped the letters. I'm sorry. I couldn't think of anything braver.", "Aku dengar alat beratnya mau masuk. Kupikir, kalau sekarang tidak ada yang bilang, ya selamanya tidak akan. Jadi dua amplop kubuka, isinya kutukar. Maaf. Aku tidak bisa mikir yang lebih berani dari itu."],
	],
	"fajar_ratna": [
		["ratna", "Are you the one with the phone stall?", "Kamu yang punya kios pulsa?"],
		["aku", "Ratna.", "Ratna."],
		["ratna", "Which one is he? The one who writes.", "Yang mana orangnya? Yang nulis surat."],
		["kardi", "That's me, child.", "Aku, Nak."],
		["ratna", "You promised me red shoes for eleven years.", "Bapak sebelas tahun janji sepatu merah terus."],
		["kardi", "Your father bought them. They're in his room. I never dared to send them.", "Yang beli bapakmu. Ada di kamarnya. Aku yang tidak berani kirim."],
	],
	"fajar_ratna_punya": [
		["ratna", "Are you the one with the phone stall?", "Kamu yang punya kios pulsa?"],
		["aku", "Ratna. These are yours. Size twenty-nine.", "Ratna. Ini punyamu. Nomor dua sembilan."],
		["ratna", "He really bought them.", "Ternyata betulan dibelikan."],
		["ratna", "Which one is he? The one who writes.", "Yang mana orangnya? Yang nulis surat."],
		["kardi", "That's me, child.", "Aku, Nak."],
	],
	"fajar_gunadi": [
		["gunadi", "Pak Kardi. Those boxes are company property.", "Pak Kardi. Kotak-kotak itu milik perusahaan."],
		["yanto", "They're on my bus, Pak. Freight's been paid.", "Sudah naik bus saya, Pak. Ongkosnya sudah lunas."],
		["gunadi", "It's only old paper.", "Itu cuma kertas lama."],
		["kardi", "Then you won't miss it.", "Kalau begitu Bapak tidak rugi apa-apa."],
	],
	"fajar_gunadi_kosong": [
		["gunadi", "Pak Kardi. You were supposed to be off the site by last night.", "Pak Kardi. Mestinya dari semalam Bapak sudah keluar dari lahan ini."],
		["kardi", "This is the bus stop, Pak. Public road.", "Ini halte, Pak. Jalan umum."],
		["gunadi", "And the papers?", "Kertas-kertas itu?"],
		["kardi", "You've burnt them. But I'm the one who typed them. I know what's in them.", "Sudah Bapak bakar. Tapi yang mengetik kan aku. Isinya aku hafal."],
	],
	"fajar_rendi": [
		["rendi", "I'll take the bus, Pak.", "Saya naik bus saja, Pak."],
		["gunadi", "You're my driver.", "Kamu kan sopir saya."],
		["rendi", "The key's in the car.", "Kuncinya di mobil."],
	],
	"fajar_tanya": [
		["kardi", "So. It's the first of July. By rights I should be posting fourteen letters today.", "Nah. Ini tanggal satu Juli. Mestinya hari ini aku mengirim empat belas surat."],
		["kardi", "I've decided these things on my own for eleven years, and look how that went. You say it.", "Sebelas tahun aku memutuskan sendiri terus, hasilnya begini. Sekarang kamu saja."],
	],
	"fajar_pilihan": [
		["?", [["We tell them. We go to their houses.", "Kita bilang. Kita datangi rumahnya satu-satu.", "pilih_bilang"], ["We keep writing.", "Kita terus menulis.", "pilih_tulis"],
			["We ask them all to come here.", "Kita undang semuanya ke sini.", "pilih_undang"]]],
	],
	"pilih_bilang": [
		["kardi", "Then Sri first. If I can look Sri in the face I can manage the others.", "Kalau begitu Sri dulu. Kalau aku berani ketemu Sri, yang lain juga bisa."],
		["yanto", "Wonogiri. That's two days and a ferry. I'll have to ring my boss.", "Wonogiri. Dua hari, pakai feri. Aku telepon bosku dulu."],
	],
	"pilih_tulis": [
		["ratna", "You can't be serious.", "Yang benar saja."],
		["aku", "Your grandmother's eighty-one. Do you want to be the one who tells her?", "Opungmu delapan puluh satu. Kamu mau yang bilang?"],
		["ratna", "No.", "Tidak.", {"jeda": 0.6}],
		["kardi", "You'll need the typewriter, then. The e sticks.", "Kalau begitu kamu perlu mesin tiknya. Huruf e-nya suka macet."],
	],
	# "pilih_undang" sengaja tidak ada: jawabannya tergantung kotaknya lengkap atau tidak
	"pilih_undang_tidak": [
		["kardi", "If I had all fourteen boxes I'd ask them to come and fetch them. But I can't let somebody travel two days and then show them an empty shelf.", "Kalau kotaknya lengkap, kuundang mereka ambil sendiri. Tapi masa orang sudah jalan dua hari, sampai sini kotaknya tidak ada."],
	],
	"pilih_undang_ya": [
		["kardi", "Here? All of them at once?", "Ke sini? Semuanya sekaligus?"],
		["ratna", "On the seventeenth of August. They'll know what day that was.", "Tanggal tujuh belas Agustus. Mereka pasti ingat itu hari apa."],
		["yanto", "I've got forty seats.", "Busku kursinya empat puluh."],
		["kardi", "The machines come in today.", "Hari ini alat beratnya masuk."],
		["yanto", "I know the man on the excavator. Tell him there are graves on that hill and he'll sit and smoke until somebody shows him a permit.", "Operatornya aku kenal. Bilang saja di bukit itu ada kuburan. Dia pasti duduk merokok sampai ada surat izinnya."],
	],
	# --- 17 Agustus 2009: di halte ---
	"k09_awal": [
		["ibu_tua", "So that's him. I thought he'd be taller.", "Jadi itu orangnya. Ibu kira lebih tinggi."],
		["aku", "Bu. He can hear you.", "Bu, kedengaran, lho."],
		["kardi", "Is this shirt all right?", "Bajuku begini pantas, tidak?"],
		["aku", "You've asked me that twice.", "Sudah dua kali Bapak tanya."],
		["ibu_tua", "You've done it up wrong, Pak. There's a button left over at the top.", "Kancingnya salah, Pak. Itu di atas lebih satu."],
		["kardi", "Oh. So there is.", "Oh. Iya."],
		["kardi", "I wrote fourteen letters in July and signed them with my own name. That took me three weeks. I used to do fourteen in an evening.", "Bulan Juli aku nulis empat belas surat pakai namaku sendiri. Tiga minggu baru jadi. Biasanya satu malam juga selesai."],
		["kardi", "What if nobody gets off?", "Kalau tidak ada yang turun, bagaimana?"],
		["ibu_tua", "Then there'll be rice left over.", "Ya nasinya sisa banyak."],
	],
	"k09_turun_sri": [
		["sri", "Which one of you is Kardi?", "Yang namanya Kardi yang mana?"],
		["kardi", "I am, Bu.", "Saya, Bu."],
		["sri", "Where's my pan?", "Wajan saya mana?"],
		["kardi", "In the kitchen. I've scrubbed it for you.", "Di dapur. Sudah saya gosok sampai bersih."],
		["sri", "Scrubbed it? It took Jo and me nine years to get it that black!", "Digosok? Sembilan tahun saya sama Jo bikin wajan itu hitam!"],
		["kardi", "I'm sorry, Bu.", "Maaf, Bu.", {"jeda": 0.8}],
		["sri", "Well, don't stand there. There's rice for forty in the back of this bus and my knees are bad.", "Ya sudah, jangan berdiri saja. Di bagasi ada nasi buat empat puluh orang, lutut saya sakit."],
	],
	"k09_turun": [
		["hasan", "First!", "Duluan!"],
		["husin", "You pushed me!", "Kamu dorong aku!"],
		["nur", "Hasan! Husin! Walk!", "Hasan! Husin! Jangan lari!"],
		["ratna", "Mind the step, Opung.", "Awas tangganya, Pung."],
		["bapak_marsan", "Is that the field? Who's been looking after that goal?", "Itu lapangannya? Gawangnya kok begitu."],
		["mak_ijah", "Have you eaten, child?", "Sudah makan, Nak?"],
	],
	# --- di bukit; yang k09_m_* terdengar sambil lewat ---
	"k09_bukit": [
		["kardi", "You go on up. They don't need me in the middle of it.", "Kamu saja yang naik. Jangan ada aku di tengah-tengah mereka."],
		["kardi", "Your mother's at the end on the left.", "Ibumu paling kiri."],
	],
	"k09_makam": [
		["ibu_tua", "He'd have made a joke by now.", "Kalau dia ada, dari tadi sudah bercanda."],
		["aku", "You've known since 2001.", "Ibu tahu dari tahun 2001."],
		["ibu_tua", "Before that. The first letter asked me how I was. Your father never asked. He'd come in, look at my face, and put the kettle on.", "Sebelum itu. Surat yang pertama tanya kabar Ibu. Bapakmu tidak pernah tanya. Dia masuk, lihat muka Ibu, terus masak air."],
		["aku", "Why didn't you tell me?", "Kenapa aku tidak dibilangi?"],
		["ibu_tua", "You were eight. You read them out to the neighbours. Then you were twelve, and then you had exams.", "Umurmu delapan. Suratnya kamu bacakan ke tetangga-tetangga. Terus umurmu dua belas, terus kamu ujian."],
		["ibu_tua", "I kept putting it off. I'm as bad as he is.", "Ibu tunda terus. Sama saja sama Pak Kardi."],
		["?", [["I'd have wanted to know, Bu.", "Aku lebih suka tahu, Bu.", "k09_makam_a"], ["I liked those letters.", "Aku suka surat-suratnya.", "k09_makam_b"]], "sekali"],
		["ibu_tua", "Now go and get that man. He's been standing down there for half an hour.", "Sana, panggil orang itu. Sudah setengah jam dia berdiri di bawah."],
	],
	"k09_makam_a": [
		["ibu_tua", "I know. I told you not to go, and you went. You've got that from him.", "Ibu tahu. Dilarang pergi, malah pergi. Itu turunan bapakmu."],
	],
	"k09_makam_b": [
		["ibu_tua", "So did I. I've kept them all. Don't tell him, he'll want to correct them.", "Ibu juga. Masih Ibu simpan semua. Jangan bilang dia, nanti mau dia betulkan."],
	],
	"k09_m_dulah": [
		["rahmat", "You first.", "Kamu duluan."],
		["rohim", "You've been talking since Palembang. Now say something.", "Dari Palembang kamu ngomong terus. Sekarang ngomong."],
		["rahmat", "Pak, the wooden truck's all right. I glued a wheel back on, that's all.", "Pak, truk kayunya tidak apa-apa. Rodanya satu kulem, itu saja."],
	],
	"k09_m_ngatijo": [
		["sri", "Look at that. Crooked. He can't even be a tree properly.", "Lihat itu, miring. Jadi pohon saja tidak bisa lurus."],
		["sri", "The roof's done, Mas. Parjo's boy did it.", "Atapnya sudah beres, Mas. Anaknya Parjo yang ngerjakan."],
	],
	"k09_m_parlin": [
		["opung", "Nunga ro hami, amang.", "Nunga ro hami, amang."],
		["ratna", "She's telling him we're here. Next comes the hen. It'll be a while.", "Opung bilang kami sudah datang. Habis ini soal ayam. Bakal lama."],
	],
	"k09_m_bakri": [
		["aisyah", "Assalamualaikum, Pak. It's Aisyah. Hasan isn't here, he missed the bus. He does that.", "Assalamualaikum, Pak. Ini Aisyah. Hasan tidak ikut, ketinggalan bus. Orangnya begitu."],
	],
	"k09_m_tumino": [
		["agus", "I've brought you another one, Pak. It hasn't sung yet. The man said to give it a week.", "Aku bawakan yang baru, Pak. Belum mau bunyi. Kata penjualnya tunggu seminggu."],
	],
	"k09_m_usman": [
		["halimah", "U, S, M, A, N. They've spelt it right.", "U, S, M, A, N. Betul tulisannya."],
		["giarto", "The S is falling over, Bu. I'll make him a better one.", "S-nya mau jatuh, Bu. Nanti kubikinkan yang lebih bagus."],
	],
	"k09_m_marsan": [
		["bapak_marsan", "I've got the whole season with me, San. Sit down, it's long.", "Bapak bawa hasil satu musim, San. Duduk dulu, panjang ini."],
	],
	"k09_m_giran": [
		["lastri", "The pump at number six still knocks, Bang. I've brought you a drawing.", "Pompa rumah nomor enam masih bunyi, Bang. Ini kubawakan gambarnya."],
	],
	"k09_m_rusli": [
		["husin", "Can he hear us?", "Bapak dengar, tidak?"],
		["nur", "If you speak up.", "Kalau ngomongnya keras."],
		["hasan", "PAK! HUSIN BROKE HIS ARM!", "PAK! TANGAN HUSIN PATAH!"],
		["husin", "You fell first!", "Kan kamu yang jatuh duluan!"],
	],
	"k09_m_paimin": [
		["sari", "Hello. I'm Sari.", "Halo, Pak. Aku Sari."],
		["sari", "I don't know what to say now.", "Terus aku ngomong apa, ya."],
	],
	"k09_m_hotman": [
		["tio", "That was the second line. Is it all right like that?", "Itu tadi baris keduanya. Begitu boleh, Pak?"],
	],
	"k09_m_jumadi": [
		["mak_ijah", "They told me he'd be up here.", "Katanya dia di atas sini."],
		["bagus", "This one, Mak. It's got his name on it.", "Yang ini, Mak. Ada namanya."],
		["mak_ijah", "It's only small. Tell them to water it.", "Kecil begini. Suruh mereka siram."],
	],
	"k09_m_sahrul": [
		["yanto_tua", "Nineteen terminals, Rul. I've found three Yantis. One of them sells tickets in Lampung, she's ringing on Thursday.", "Sembilan belas terminal, Rul. Yanti ketemu tiga. Yang satu jual tiket di Lampung, hari Kamis mau telepon."],
	],
	"k09_jemput": [
		["kardi", "Are they angry?", "Mereka marah?"],
		["aku", "Rohim is. The twins are shouting, but that's about an arm.", "Rohim marah. Si kembar teriak-teriak, tapi itu soal tangan patah."],
		["aku", "Ibu says you're to come up.", "Kata Ibu, Bapak disuruh naik."],
		["kardi", "All right. You go in front.", "Ya. Kamu di depan."],
	],
	"k09_rohim_bukit": [
		["rohim", "So it's you.", "Jadi Bapak orangnya."],
		["kardi", "Yes.", "Iya."],
		["rohim", "I told you about my first trip to Jambi. There are things in there my mother doesn't know.", "Soal pertama kali ke Jambi kuceritakan semua ke Bapak. Ada yang ibuku saja tidak tahu."],
		["kardi", "The fridge.", "Kulkasnya."],
		["rahmat", "What fridge?", "Kulkas apa?"],
		["rohim", "When I wanted to give up driving you wrote back, \"Sleep on it first, then decide.\" I tell that to the boys who ride with me. I tell them it's what my father says.", "Waktu aku mau berhenti nyetir, Bapak balas, \"Tidur dulu, baru putuskan.\" Kernet-kernetku kubilangi begitu. Kubilang itu kata bapakku."],
		["kardi", "It is. He said it about everything. I got it from him.", "Itu kata dia. Soal apa saja dia bilang begitu. Aku dapatnya dari dia."],
		["rohim", "Don't. Not now.", "Jangan. Jangan sekarang.", {"jeda": 0.7}],
	],
	"k09_rohim_pergi": [
		["rahmat", "He'll be all right, Pak. He's the one who booked our seats.", "Tidak apa-apa, Pak. Yang pesan kursi busnya dia, kok."],
		["sri", "Right. We haven't eaten since Jambi. Who's carrying the rice?", "Sudah, sudah. Dari Jambi kita belum makan. Nasinya siapa yang angkat?"],
	],
	# --- sore di lapangan ---
	"k09_kardi": [
		["kardi", "Nobody's hit me. I'd got myself ready for that.", "Tidak ada yang mukul aku. Padahal aku sudah siap-siap."],
		["aku", "Have you eaten?", "Bapak sudah makan?"],
		["kardi", "Sri put a plate in front of me and stood there until it was empty.", "Dikasih piring sama Sri. Ditunggui sampai habis."],
		["kardi", "Twelve of them have got their boxes. Dulah's is still here, and the boy's.", "Yang sudah diambil dua belas. Punya Dulah masih di sini, sama punya Sahrul."],
	],
	"k09_kardi_lagi": [
		["kardi", "They've all got their boxes now. Only the boy's is left.", "Sudah diambil semua sekarang. Tinggal punya Sahrul."],
		["kardi", "I'll take it with me. If that girl in Lampung is his sister, she'll want it.", "Kubawa saja. Kalau yang di Lampung itu betul kakaknya, pasti dia mau."],
	],
	"k09_sri": [
		["sri", "Here, hold this ladle. Don't stir. Hold it.", "Ini, pegang sendoknya. Jangan diaduk. Dipegang saja."],
		["sri", "He wrote me once that the food was good here. That was Jo's cooking! He praised my husband's cooking to me, in my husband's name.", "Pernah dia tulis di sini makanannya enak. Itu kan masakan Jo! Jadi dia memuji masakan suamiku, ke aku, pakai nama suamiku."],
		["aku", "Was it good?", "Memangnya enak, Bu?"],
		["sri", "Too much salt.", "Keasinan."],
		["sri", "Take this plate to the old lady on the bench. She's asked thirty people if they've eaten, and nobody's asked her.", "Ini antar ke ibu tua yang di bangku. Dari tadi dia tanya semua orang sudah makan belum. Dia sendiri belum ada yang tanya."],
	],
	"k09_mak_ijah_dulu": [
		["mak_ijah", "Have you eaten, child?", "Sudah makan, Nak?"],
		["aku", "Not yet, Mak. Have you?", "Belum, Mak. Mak sudah?"],
		["mak_ijah", "There's a woman cooking over there. She's got a very clean pan.", "Itu di sana ada yang masak. Wajannya bersih sekali."],
	],
	"k09_mak_ijah": [
		["mak_ijah", "Have you eaten, child?", "Sudah makan, Nak?"],
		["aku", "This one's for you, Mak.", "Ini buat Mak."],
		["mak_ijah", "So much! Di eats like this. He writes that he's eaten, so I know he's well.", "Banyak sekali! Di makannya segini. Di suratnya dia bilang sudah makan, jadi aku tahu dia sehat."],
		["mak_ijah", "Is he coming for his dinner?", "Dia ke sini makan, tidak?"],
		["?", [["He died, Mak. Eleven years ago, in the mill.", "Mas Jumadi sudah meninggal, Mak. Sebelas tahun lalu, di pabrik itu.", "k09_ijah_a"], ["He's on the night shift, Mak.", "Dia masuk malam, Mak.", "k09_ijah_b"]], "sekali"],
	],
	"k09_ijah_a": [
		["mak_ijah", "Yes. The girl next door read me that one.", "Iya. Sudah dibacakan anak sebelah.", {"jeda": 0.6}],
		["mak_ijah", "I had her read it twice. Sit down, child, this is too much for one.", "Kusuruh baca dua kali. Duduk sini, Nak, ini kebanyakan buat sendiri."],
	],
	"k09_ijah_b": [
		["mak_ijah", "Then keep some back for him. Put a plate on top, or the cats will have it.", "Kalau begitu sisakan. Ditutup piring, nanti dimakan kucing."],
	],
	"k09_rohim": [
		["rohim", "What?", "Apa?"],
		["aku", "Nothing. I'm Sarman's.", "Tidak apa-apa. Aku anaknya Sarman."],
		["rohim", "The one who found him out. Weren't you angry?", "Yang membongkar itu, ya. Kamu tidak marah?"],
		["?", [["I threw stones at him for a week.", "Seminggu dia kulempari batu.", "k09_rohim_a"], ["Some days I still am.", "Kadang masih.", "k09_rohim_b"]], "sekali"],
		["rohim", "He did answer, though. Mother read them out at dinner, and Rahmat wasn't allowed to chew.", "Tapi suratku dibalas terus. Ibu yang bacakan waktu makan malam. Rahmat sampai tidak boleh ngunyah."],
		["rohim", "Which box is ours?", "Kotak kami yang mana?"],
		["aku", "On the table, the left one. There's a truck drawn on it.", "Di meja, yang kiri. Ada gambar truknya."],
	],
	"k09_rohim_a": [
		["rohim", "Did you hit him?", "Kena?"],
		["aku", "Twice.", "Dua kali."],
	],
	"k09_rohim_b": [
		["rohim", "But you do up his buttons for him.", "Tapi kancing bajunya kalian yang betulkan."],
		["aku", "That was my mother.", "Itu ibuku."],
	],
	"k09_rohim_ambil": [
		["kardi", "Careful, it's heavy.", "Awas, berat."],
		["rohim", "I load cement, Pak.", "Aku biasa muat semen, Pak."],
	],
	"k09_rahmat": [
		["rahmat", "He kept every truck I ever drew. Look at this one, the wheels are square.", "Semua truk yang pernah kugambar dia simpan. Lihat, yang ini rodanya kotak."],
		["rahmat", "I dropped the wooden one once and said it had always been cracked. Rohim told on me in a letter. And back came the answer: \"That's how I remember it too.\"", "Yang kayu pernah kujatuhkan. Kubilang dari dulu memang retak. Rohim mengadu lewat surat. Eh, dibalas, \"Seingat Bapak juga begitu.\""],
		["aku", "He took your side.", "Kamu dibela."],
		["rahmat", "Best letter in the box.", "Itu surat paling bagus satu kotak."],
	],
	"k09_opung": [
		["opung", "Ise do on?", "Ise do on?"],
		["ratna", "She wants to know who you are. Sarman's, Opung. The one in the red shirt.", "Opung tanya kamu siapa. Anaknya Sarman, Pung. Yang baju merah di foto."],
		["opung", "Sarman! He owes my Parlin a packet of cigarettes.", "Sarman! Dia utang rokok sebungkus sama Parlin."],
		["aku", "I'll pay, Opung.", "Nanti kubayar, Pung."],
		["opung", "With interest. It's eleven years.", "Pakai bunga. Sebelas tahun itu."],
		["ratna", "She's enjoying this. Don't smile, or she'll put it up.", "Opung lagi senang. Jangan senyum, nanti bunganya dinaikkan."],
	],
	"k09_ratna": [
		["ratna", "I got three toes in. The left one.", "Yang kiri masuk tiga jari."],
		["aku", "The shoes?", "Sepatunya?"],
		["ratna", "They're a twenty-nine. I'm a thirty-nine. He only got one number wrong.", "Nomornya dua sembilan. Kakiku tiga sembilan. Salahnya cuma satu angka."],
		["ratna", "Listen, I wrote to his daughter in Semarang. Two pages and a map. Don't tell him.", "Eh, aku nulis ke anaknya di Semarang. Dua halaman sama peta. Jangan bilang dia."],
		["aku", "What did she say?", "Dibalas apa?"],
		["ratna", "Nothing yet.", "Belum dibalas."],
	],
	"k09_karet": [
		["aku", "Can I borrow your hair tie?", "Boleh pinjam ikat rambut?"],
		["ratna", "What for?", "Buat apa?"],
		["aku", "Giran's radio.", "Radionya Pak Giran."],
		["ratna", "I want it back. With no oil on it.", "Nanti balikin, ya. Jangan kena oli."],
	],
	"k09_aisyah": [
		["aisyah", "According to the religious office my father's still alive.", "Menurut KUA, bapakku masih hidup."],
		["aku", "How?", "Kok bisa?"],
		["aisyah", "The company never reported any of them. So I need his permission to get married, and he's up there.", "Perusahaan tidak pernah lapor. Jadi untuk nikah aku perlu izin dia, padahal dia di atas situ."],
		["aisyah", "Pak Kardi's coming to the registry with me on Wednesday. He wants to show them the boiler log.", "Rabu Pak Kardi ikut aku ke catatan sipil. Buku ketelnya mau dia tunjukkan."],
		["aisyah", "Father reported that valve at midnight, and again at one. It's all in there. His handwriting's better than mine.", "Soal katup itu Bapak lapor jam dua belas, jam satu lapor lagi. Ada semua di situ. Tulisannya lebih rapi dari tulisanku."],
	],
	"k09_agus": [
		["agus", "In his letters the dove went quiet, and then it got away. So I bought another one.", "Di suratnya perkutut itu diam, habis itu lepas. Jadi kubelikan lagi."],
		["agus", "I'd already paid when the other letter came. The one with your Pak Kardi's name on it.", "Sudah telanjur kubayar waktu surat yang satu lagi datang. Yang pakai nama Pak Kardi."],
		["aku", "And you still brought it.", "Tetap kamu bawa."],
		["agus", "I've got a cat at home.", "Di rumah ada kucing."],
		["agus", "Do you know where he used to hang the cage?", "Dulu sangkarnya digantung di mana, ya?"],
		["aku", "On that pole, next to the flag.", "Di tiang itu, sebelah bendera."],
	],
	"k09_halimah": [
		["halimah", "I learnt to read because of those letters. I wanted to know if Bu Nining was adding things.", "Aku belajar baca gara-gara surat itu. Mau tahu, Bu Nining bacanya ditambah-tambahi apa tidak."],
		["halimah", "It wasn't Bu Nining.", "Ternyata bukan Bu Nining yang nambah-nambahi."],
		["aku", "Are you angry with him?", "Ibu marah sama dia?"],
		["halimah", "I was for two weeks. I underlined things.", "Dua minggu. Sampai suratnya kugaris-garisi."],
		["halimah", "This morning on the bus the old lady asked who could read her one of Jumadi's. I put my hand up. Me!", "Tadi di bus Mak Ijah tanya siapa yang bisa bacakan surat Jumadi. Aku angkat tangan. Aku, lho!"],
	],
	"k09_giarto": [
		["giarto", "Careful, don't tread on Bakri. He's still wet.", "Awas, Bakri jangan diinjak. Belum kering."],
		["giarto", "I paint signs for food stalls. Fried rice, meatballs. I've never had to be this careful with a G.", "Aku biasanya bikin papan warung. Nasi goreng, bakso. Belum pernah ngecat huruf G sehati-hati ini."],
		["giarto", "Father once sent me a whole page of them, all with the belly on the wrong side.", "Dulu Bapak pernah kirim satu halaman penuh, perutnya di sebelah yang salah semua."],
		["giarto", "Your father's next. Do you want to do it yourself?", "Habis ini punya bapakmu. Mau kamu cat sendiri?"],
		["?", [["Give me the brush.", "Sini kuasnya.", "k09_cat"], ["You do it. I'd spill the paint.", "Kamu saja. Nanti catnya tumpah.", "k09_cat_dia"]], "sekali"],
	],
	"k09_cat": [
		["giarto", "Not too much paint, and don't hurry. Start with the S.", "Catnya jangan kebanyakan, jangan buru-buru. Mulai dari S."],
	],
	"k09_cat_dia": [
		["giarto", "All right. I'll give him a straight R.", "Ya sudah. R-nya kubikin tegak."],
	],
	"k09_papan_jadi": [
		["giarto", "The R's leaning.", "R-nya miring."],
		["aku", "Shall I do it again?", "Kuulang?"],
		["giarto", "No, leave it. You can tell it wasn't done in a shop.", "Tidak usah. Jadi kelihatan kalau bukan bikinan toko."],
	],
	"k09_bapak_marsan": [
		["bapak_marsan", "Seven! In one match! He told me two.", "Tujuh! Sekali main! Dia bilangnya dua."],
		["aku", "They were village kids. He let a few in so they'd go on playing.", "Lawannya anak kampung, Pak. Sebagian sengaja dia lepas, biar mereka main terus."],
		["bapak_marsan", "He would say that.", "Ya, dia pasti bilang begitu."],
		["bapak_marsan", "Well, shoot. Sixteen years I kept goal for the post office.", "Ayo tendang. Enam belas tahun aku kiper kantor pos."],
	],
	"k09_gol": [
		["bapak_marsan", "Offside!", "Offside!"],
		["aku", "There are only two of us, Pak.", "Kita cuma berdua, Pak."],
		["bapak_marsan", "And one of us was offside.", "Nah, yang satu offside."],
	],
	"k09_lastri": [
		["lastri", "It's the belt. It's gone soft. He's had this radio for eleven years and never took the back off.", "Karetnya lembek. Sebelas tahun radio ini dia yang pegang, tutup belakangnya tidak pernah dibuka."],
		["aku", "It says don't touch the dial.", "Kan ada tulisannya, gelombang jangan dipindah."],
		["lastri", "The dial. This is the belt.", "Itu gelombang. Ini karet."],
		["lastri", "There's a tape in it from the party in '98. I need something that stretches. A rubber band, a hair tie.", "Di dalamnya ada kaset pesta tahun 98. Aku perlu yang melar. Karet gelang, ikat rambut."],
	],
	"k09_radio": [
		["lastri", "That'll do. Hold this screw. Don't drop it, it's the only one.", "Nah, bisa ini. Pegang bautnya. Jangan sampai jatuh, cuma satu."],
		["lastri", "Right. Sari, press the red one. No, next to it.", "Sudah. Sari, pencet yang merah. Bukan, sebelahnya."],
	],
	"k09_kaset": [
		["giran", "Is it recording? The light's on.", "Sudah merekam belum? Lampunya nyala."],
		["hotman", "Say something for Sari, Min.", "Ngomong dong buat Sari, Min."],
		["paimin", "Like what? What am I supposed to say?", "Ngomong apa? Aku disuruh ngomong apa?"],
		["marsan", "Tell her you're coming home!", "Bilang saja mau pulang!"],
	],
	"k09_kaset_sesudah": [
		["sari", "Is that him? The squeaky one?", "Itu Bapak? Yang suaranya cempreng?"],
		["lastri", "I think he's got a cold.", "Lagi pilek, kayaknya."],
		["sari", "I wrote that it was deep. I got an eight for it.", "Padahal kutulis suaranya berat. Dapat delapan."],
		["sari", "Can we play it again?", "Boleh diulang, Bu?"],
		["lastri", "As often as you like. The cough at the beginning is Giran.", "Sesukamu. Yang batuk di awal itu Giran."],
	],
	"k09_sari": [
		["sari", "Bu Lastri says there's a tape in that radio, from the party.", "Kata Bu Lastri di radio itu ada kaset pesta dulu."],
		["sari", "I've never heard him. I wrote a page about his voice for school.", "Aku belum pernah dengar suara Bapak. Di sekolah pernah kutulis satu halaman soal suaranya."],
		["aku", "What did you write?", "Kamu tulis apa?"],
		["sari", "That it was deep.", "Kutulis suaranya berat."],
	],
	"k09_nur": [
		["husin", "Is it true he ran towards it?", "Benar, Bapak malah lari ke sana?"],
		["aku", "From the hut by the gate. He heard the bang and he ran.", "Dari gardu dekat gerbang itu. Dengar ledakannya, terus lari."],
		["hasan", "How far is that?", "Jauhnya berapa?"],
		["aku", "A hundred metres, and then the creek.", "Seratus meteran, habis itu nyeberang kali."],
		["husin", "I'd have been faster.", "Aku pasti lebih cepat."],
		["nur", "With that arm? Go on, then. Twice round the field.", "Pakai tangan begitu? Ya sudah, sana. Dua kali keliling lapangan."],
	],
	"k09_nur_sesudah": [
		["nur", "He had the gate that night. He could have stayed there.", "Malam itu dia jaga gerbang. Bisa saja dia tetap di situ."],
		["nur", "I was angry about that for five weeks. Then Husin jumped out of a tree to see how his brother had fallen, and I thought, well, there you are.", "Lima minggu aku marah soal itu. Terus kuingat Husin loncat dari pohon cuma mau lihat caranya Hasan jatuh. Ya sudah, turunan."],
	],
	"k09_tio": [
		["tio", "There's a line in this song that isn't his, and it isn't mine either.", "Di lagu ini ada satu baris yang bukan punya Bapak, bukan punyaku juga."],
		["tio", "Pak Kardi copied it out wrong. I sang his mistake on the radio.", "Pak Kardi salah salin. Yang kunyanyikan di radio itu salahnya dia."],
		["aku", "Which one are you singing tonight?", "Nanti malam yang mana yang kamu nyanyikan?"],
		["tio", "All three, one after the other.", "Tiga-tiganya, gantian."],
		["tio", "Father wrote at the top, \"for when it's dark\". So I'm waiting.", "Di atasnya Bapak tulis, \"dinyanyikan kalau sudah gelap\". Jadi aku nunggu."],
	],
	"k09_yanto_tua": [
		["yanto_tua", "Bagus is eleven tomorrow. He's been asking why I'm no fun on his birthday. I told him on the way here, all of it.", "Bagus besok sebelas tahun. Dari dulu dia tanya kenapa tiap ulang tahunnya aku murung. Tadi di jalan kuceritakan semuanya."],
		["aku", "What did he say?", "Terus dia bilang apa?"],
		["yanto_tua", "He asked if there'd still be a cake.", "Dia tanya, kuenya jadi apa tidak."],
		["bagus", "Will there?", "Jadi, kan?"],
		["yanto_tua", "There will.", "Jadi."],
	],
	"k09_ibu_tua": [
		["ibu_tua", "He asked if I'd been to the doctor in Jalan Pasar. That was in March! He says he's been worrying since March.", "Dia tanya Ibu sudah ke dokter yang di Jalan Pasar apa belum. Itu kan bulan Maret! Katanya dari Maret kepikiran terus."],
		["aku", "And have you?", "Memangnya sudah?"],
		["ibu_tua", "Don't you start.", "Kamu jangan ikut-ikutan."],
	],
	"k09_rendi": [
		["rendi", "I do the tickets for Mas Yanto now. The pay's worse.", "Sekarang aku kernetnya Mas Yanto. Gajinya lebih kecil."],
		["rendi", "Pak Gunadi still rings me. He can't find the jack.", "Pak Gunadi masih suka telepon. Dongkraknya tidak ketemu."],
		["aku", "Where is it?", "Memangnya di mana?"],
		["rendi", "Under the seat he's sitting on.", "Di bawah kursi yang dia duduki."],
	],
	"k09_daftar": [
		["kardi", "This is the shift list from that night. Would you hold the lantern for me? After sunset I can't read my own writing.", "Ini daftar regu malam yang dulu. Tolong pegangi lenteranya, ya. Habis magrib tulisanku sendiri tidak kelihatan."],
		["?", [["All right, Pak.", "Ya, Pak.", "k09_mulai"], ["In a minute. I haven't been round everybody.", "Sebentar, Pak. Aku belum selesai keliling.", ""]], "sekali"],
	],
	"k09_mulai": [
		["kardi", "Up here, next to me.", "Naik sini, di sebelahku."],
	],
	# --- absen di panggung; jawaban Sari dan nama yang terakhir disusun KenanganAgustus ---
	"k09_absen": [
		["kardi", "At ten o'clock I used to read this out, before the night shift went in. I'd like to read it once more, if you'll let me.", "Dulu tiap jam sepuluh, sebelum regu malam masuk, kubacakan ini. Kalau boleh, sekali lagi."],
		["sri", "Louder! We can't hear you at the back!", "Yang keras! Di belakang tidak dengar!"],
		["kardi", "Sarman.", "Sarman."],
		["?", [["Here.", "Hadir.", ""]]],
		["kardi", "Dulah.", "Dulah."],
		["rahmat", "Here.", "Hadir.", {"jeda": 0.7}],
		["rohim", "Here.", "Hadir.", {"jeda": 0.5}],
		["kardi", "Ngatijo.", "Ngatijo."],
		["sri", "Here.", "Hadir."],
		["kardi", "Parlin.", "Parlin."],
		["opung", "Adong.", "Adong."],
		["ratna", "That's Batak for here.", "Itu bahasa Batak, artinya ada."],
		["kardi", "Bakri.", "Bakri."],
		["aisyah", "Here.", "Hadir."],
		["kardi", "Tumino.", "Tumino."],
		["agus", "Here.", "Hadir.", {"bunyi": "perkutut", "dari": "sangkar"}],
		["agus", "Oh, now he sings!", "Lho, baru sekarang dia bunyi!"],
		["kardi", "Usman.", "Usman."],
		["halimah", "Here. With one S.", "Hadir. S-nya satu."],
		["kardi", "Marsan.", "Marsan."],
		["bapak_marsan", "Here! Goalkeeper!", "Hadir! Kiper!"],
		["kardi", "Giran.", "Giran."],
		["lastri", "Here.", "Hadir."],
		["kardi", "Rusli. He had the gate that night, so he isn't on the list. I've written him in.", "Rusli. Malam itu dia jaga gerbang, jadi di daftar tidak ada. Sudah kutambahkan."],
		["hasan", "HERE!", "HADIR!"],
		["husin", "I wanted to say it!", "Kan aku yang mau bilang!"],
		["kardi", "Paimin.", "Paimin."],
		["sari", "Here.", "Hadir."],
		["kardi", "Hotman.", "Hotman."],
		["tio", "Here.", "Hadir.", {"bunyi": "petikan"}],
		["kardi", "Jumadi.", "Jumadi."],
		["mak_ijah", "He's coming. He's washing his hands.", "Sebentar, dia masih cuci tangan.", {"jeda": 0.9}],
		["kardi", "Yes, Mak.", "Iya, Mak."],
		["kardi", "Sahrul.", "Sahrul.", {"jeda": 0.6}],
	],
	"k09_sari_pilek": [
		["sari", "Here. He's got a cold.", "Hadir. Lagi pilek."],
	],
	"k09_absen_rul": [
		["?", [["Here.", "Hadir.", "k09_rul_a"], ["(Say nothing.)", "(Diam.)", "k09_rul_b"]], "sekali"],
	],
	"k09_rul_a": [
		["kardi", "You've already been Sarman.", "Kamu tadi sudah jadi Sarman."],
		["sri", "Then put me down. That boy ate with my husband every night.", "Ya sudah, aku saja. Anak itu tiap malam makan sama suamiku."],
	],
	"k09_rul_sri": [
		["sri", "Here. That boy ate with my husband every night.", "Hadir. Anak itu tiap malam makan sama suamiku."],
	],
	"k09_absen_akhir": [
		["kardi", "Fourteen. That's all of them.", "Empat belas. Lengkap."],
		["kardi", "Nobody's going in tonight.", "Malam ini tidak ada yang masuk.", {"jeda": 1.0}],
		["sri", "I should think not. There's still rice.", "Ya jelas tidak. Nasinya masih banyak."],
	],
	# --- lampu di barak; k09_lampu_* terdengar waktu jendelanya menyala ---
	"k09_kamar": [
		["ibu_tua", "He wrote that he had a big room.", "Dia pernah tulis kamarnya besar."],
		["aku", "You can touch both walls.", "Direntangkan tangan sudah mentok, Bu."],
		["ibu_tua", "Go on, you light it. I'd only burn my fingers.", "Kamu yang nyalakan. Ibu nanti malah kena api."],
	],
	"k09_lampu_1": [["lastri", "Evening, Bang. It's me this time.", "Permisi, Bang. Sekarang aku yang nyalakan."]],
	"k09_lampu_2": [["aisyah", "Assalamualaikum.", "Assalamualaikum."]],
	"k09_lampu_3": [["sri", "Slippers in the middle of the floor. I knew it.", "Sandal di tengah jalan. Sudah kuduga."]],
	"k09_lampu_4": [["rohim", "You do it.", "Kamu saja."], ["rahmat", "You're the oldest.", "Kan kamu kakaknya."]],
	"k09_lampu_5": [["ibu_tua", "You hold a match the way he did.", "Cara pegang koreknya sama."]],
	"k09_lampu_6": [["opung", "It's tidy. My Parlin was never tidy.", "Rapi begini. Parlin mana pernah rapi."]],
	"k09_lampu_7": [["halimah", "Lower, Giarto. You'll singe your hair.", "Agak ke bawah, Giarto. Nanti rambutmu kena."]],
	"k09_lampu_8": [["bapak_marsan", "There you are, keeper.", "Nah, terang, kiper."]],
	"k09_lampu_9": [["agus", "Evening, Pak.", "Permisi, Pak."]],
	"k09_lampu_10": [["mak_ijah", "He's not back yet. Leave it on for him.", "Belum pulang dia. Biar nyala saja."]],
	"k09_lampu_11": [["husin", "Me! Let me!", "Aku! Aku saja!"], ["nur", "With the good arm.", "Pakai tangan yang sehat."]],
	"k09_lampu_13": [["sari", "It smells of mothballs.", "Bau kapur barus."]],
	"k09_kamar_akhir": [
		["kardi", "The boy's was always the last. He'd be reading comics under his blanket, and I'd pretend I hadn't seen.", "Punya Sahrul selalu paling akhir. Dia baca komik di bawah selimut, aku pura-pura tidak lihat."],
		["kardi", "You light it. I've never seen them come on from out here.", "Kamu yang nyalakan. Aku belum pernah lihat dari luar begini."],
	],
	"k09_endang": [
		["ratna", "They went past the stop. My map was wrong.", "Mereka kebablasan. Petaku salah."],
		["endang", "Pak.", "Pak."],
		["kardi", "You've cut your hair.", "Rambutmu dipotong.", {"jeda": 0.9}],
		["endang", "In 1997.", "Dari tahun 1997, Pak."],
		["dewi", "Bu, he's got my ears.", "Bu, kupingnya kayak kupingku."],
		["kardi", "There's a letter of yours I haven't opened. From 2004.", "Ada suratmu yang belum kubuka. Yang tahun 2004."],
		["endang", "It says there's a room for you. You only have to say when.", "Isinya, di rumah ada kamar buat Bapak. Tinggal bilang kapan."],
		["kardi", "Tomorrow.", "Besok.", {"jeda": 0.7}],
		["aku", "That's what it says on the envelope, Pak.", "Di amplopnya juga tulisannya begitu, Pak."],
		["kardi", "Yes, but tomorrow there's a bus.", "Iya, tapi besok ada bus."],
	],
	"k09_malam": [
		["yanto_tua", "Half past six, everybody! The bus doesn't wait!", "Setengah tujuh, ya! Busnya tidak nunggu!"],
		["rohim", "It does if I've got the key.", "Nunggu, kalau kuncinya di aku."],
		["dewi", "Grandpa, can you wiggle yours?", "Kek, kupingnya bisa goyang, tidak?"],
		["kardi", "Only the left one.", "Cuma yang kiri."],
		["sri", "Who's got my pan?", "Wajanku mana?"],
		["rahmat", "I'm washing it, Bu!", "Lagi kucuci, Bu!"],
		["sri", "DON'T WASH IT!", "JANGAN DICUCI!"],
	],
}

# ===================== YANG IA GUMAMKAN SENDIRI =====================
## Diucapkan Kardi sambil mengerjakan sesuatu; terdengar dari dekat saja. "makan_*" untuk satu kursi
## di meja makan, menurut urutan MEJA.
const MEJA: Array[String] = ["sarman", "parlin", "ngatijo", "giran", "dulah", "usman", "paimin", "marsan", "bakri", "hotman", "tumino", "rusli", "jumadi", "sahrul"]

## Sambil menyalakan lampu ia menyapa pemilik kamarnya.
const SALAM := {
	"giran": ["Evening, Ran.", "Permisi, Ran."],
	"bakri": ["Assalamualaikum, Kri.", "Assalamualaikum, Kri."],
	"ngatijo": ["Evening, Jo. It's only me.", "Permisi, Jo. Cuma aku."],
	"dulah": ["Evening, Lah.", "Permisi, Lah."],
	"sarman": ["Evening, Man.", "Permisi, Man."],
	"parlin": ["Evening, Lin. Mind the moths.", "Permisi, Lin. Banyak laron."],
	"usman": ["Evening, Usman.", "Permisi, Usman."],
	"marsan": ["Evening, keeper.", "Permisi, kiper."],
	"tumino": ["Evening, No. Still no dove.", "Permisi, No. Perkututnya belum pulang."],
	"jumadi": ["Evening, Di. Very smart.", "Permisi, Di. Ganteng."],
	"rusli": ["Evening, Rus. Gate's shut.", "Permisi, Rus. Gerbang sudah kututup."],
	"hotman": ["Evening, Hotman. Not too loud, eh.", "Permisi, Hotman. Jangan ribut, ya."],
	"paimin": ["Evening, Min.", "Permisi, Min."],
	"sahrul": ["Evening, Rul. Bed by ten.", "Permisi, Rul. Jangan begadang."],
}

const GUMAM := {
	"makan_sarman": [
		["Salt fish again. Sorry, all of you.", "Ikan asin lagi. Maaf, ya, semuanya."],
		["Man, your kid turned up.", "Man, anakmu datang."],
		["Grown now. Has your hair, too. You could comb it for a week.", "Sudah besar. Rambutnya persis kamu, disisir seminggu juga tetap berdiri."],
		["I said they'd moved you to Kalimantan. It was all I could think of.", "Kubilang kamu dipindah ke Kalimantan. Cuma itu yang kepikiran."],
		["Asked me who Ratna was. The letters went out in the wrong envelopes, Man. Eleven years and that never happened once.", "Dia tanya Ratna itu siapa. Suratnya ketukar amplop, Man. Sebelas tahun belum pernah begitu."],
		["Gone in the morning, I hope. Then we needn't talk about it any more.", "Mudah-mudahan besok pagi pulang. Habis itu kita tidak usah bahas lagi."],
		["Eat, Man. It's getting cold.", "Makan, Man. Nanti dingin."],
	],
	"makan_parlin": [
		["Lin, Ratna's letter went to Sarman's kid. So Sarman's must have gone to Ratna.", "Lin, surat untuk Ratna nyasar ke anaknya Sarman. Berarti yang punya Sarman nyasar ke Ratna."],
		["She'll be wondering why her father asks about a phone stall.", "Dia pasti bingung kok bapaknya tanya soal kios pulsa."],
		["She passed, Lin. She wants to be a midwife. Her grandmother killed a chicken for it.", "Dia lulus, Lin. Mau jadi bidan. Opungnya sampai potong ayam."],
		["I've worked out the fees. If the fruit keeps up until December, we can manage.", "Biayanya sudah kuhitung. Kalau buahnya bagus terus sampai Desember, cukup."],
		["Only we won't be here in December.", "Cuma Desember kita sudah tidak di sini, ya."],
	],
	"makan_ngatijo": [
		["Jo, Sri's written again. A long one. Half of it is about the neighbour's rooster.", "Jo, Sri nulis lagi. Panjang. Setengahnya soal ayam jago tetangga."],
		["Peanuts went up, so she put the pecel up. The customers grumble and come back the next day.", "Kacang naik, pecelnya ikut naik. Pelanggannya ngomel, besoknya datang lagi."],
		["She'd like to know when you're bringing back the pan you took in ninety-seven.", "Dia tanya wajan yang kamu bawa tahun sembilan tujuh kapan dikembalikan."],
		["I'm still cooking with it, Jo. What do I tell her?", "Wajannya masih kupakai, Jo. Aku harus jawab apa?"],
		["More rice?", "Tambah nasinya?"],
	],
	"makan_giran": [
		["Ran, the pump at your place is working again.", "Ran, pompa air di rumahmu sudah jalan."],
		["Three letters it took, Lastri and me. I know that manual by heart. It was only the valve.", "Tiga surat aku sama Lastri bahas pompa. Bukunya sampai kuhafal. Ternyata cuma klepnya."],
		["She wrote, \"You always were clever with machines.\" I wrote back, \"It was nothing.\"", "Dia nulis, \"Abang dari dulu memang pintar soal mesin.\" Kujawab, \"Ah, biasa saja.\""],
		["I put new batteries in your radio. And I haven't touched the station, so don't start.", "Batu radiomu baru kuganti. Gelombangnya tidak kupindah, jangan curiga dulu."],
	],
	"makan_dulah": [
		["Lah, Rohim has his own truck now. Jambi and back, twice a week.", "Lah, Rohim sekarang bawa truk sendiri. Jambi pulang pergi, seminggu dua kali."],
		["He bought his mother a fridge. They only get power at night, so she keeps her clothes in it.", "Ibunya dibelikan kulkas. Listriknya cuma nyala malam, jadi dipakai simpan baju."],
		["The little one wants to go to the technical school. I wrote that his father agrees.", "Yang kecil mau masuk STM. Kutulis bapaknya setuju."],
		["You do agree, don't you?", "Kamu setuju, kan?"],
		["Right. I'll take that as a yes.", "Ya sudah. Kuanggap setuju."],
	],
	"makan_usman": [
		["Man. Not you, Sarman. Usman.", "Man. Bukan kamu, Sarman. Usman."],
		["Halimah can read now. Fifty years old, and off to Bu Nining's every afternoon with her exercise book.", "Halimah sekarang bisa baca. Umur lima puluh, tiap sore ke rumah Bu Nining bawa buku tulis."],
		["She says she got tired of having her husband's letters read out by the neighbours.", "Katanya capek surat dari suami dibacakan tetangga terus."],
		["So I'll have to watch my spelling. She'll notice.", "Berarti ejaanku harus rapi. Dia bakal lihat."],
	],
	"makan_paimin": [
		["Min, Sari wants your phone number.", "Min, Sari minta nomor HP-mu."],
		["I told her there's no signal out here. Which is true, unless you climb the tower.", "Kujawab di sini tidak ada sinyal. Itu benar, asal tidak naik ke menara."],
		["So then she wrote, \"Send me your voice on a cassette.\"", "Terus dia nulis, \"Kalau begitu kirim suara Bapak di kaset.\""],
		["I haven't answered that one.", "Yang itu belum kubalas."],
		["She's thirteen, Min. She was two.", "Umurnya tiga belas, Min. Waktu itu baru dua."],
	],
	"makan_marsan": [
		["San, your father says hello. His team won again and he shouted until he lost his voice.", "San, bapakmu titip salam. Timnya menang lagi, dia teriak sampai suaranya habis."],
		["He asks if you still keep goal. I said you do.", "Dia tanya kamu masih jadi kiper apa tidak. Kujawab masih."],
		["Then he asked how many you've let in.", "Terus dia tanya kebobolan berapa."],
		["I put two. Don't look at me like that. If I'd said none he'd have known it wasn't you.", "Kutulis dua. Jangan melotot begitu. Kalau kutulis nol, dia pasti tahu itu bukan kamu."],
	],
	"makan_bakri": [
		["Kri, your sandals are still out front. I sweep around them.", "Kri, sandalmu masih di depan. Kalau nyapu kulewati."],
		["Siti teaches at the madrasah now. The second one is getting married after Lebaran.", "Siti sudah mengajar di madrasah. Yang nomor dua mau nikah habis Lebaran."],
		["The girl needs her father's word for it. She's asking for a letter from her guardian.", "Dia perlu izin bapaknya. Minta surat dari wali."],
		["I can write a lot of things, Kri. I can't write that one.", "Aku bisa nulis macam-macam, Kri. Yang itu tidak bisa."],
		["Two weeks I've been turning it over. Have you got any ideas?", "Sudah dua minggu kupikir. Kamu ada usul?"],
	],
	"makan_hotman": [
		["Hotman. Your girl was on the town radio on Sunday.", "Hotman. Anakmu masuk radio kota hari Minggu."],
		["Tio sang two songs. I listened on the porch and burnt the rice.", "Tio nyanyi dua lagu. Kudengarkan di teras, nasinya sampai gosong."],
		["She's good. That comes from her mother.", "Bagus suaranya. Itu turun dari ibunya."],
		["You know I'm right. You were always half a note under.", "Jangan protes. Kamu dari dulu fals setengah nada."],
	],
	"makan_tumino": [
		["No, a letter from Agus. You know how it is, he writes when he's short of money.", "No, Agus nulis. Kamu tahu sendiri, dia nulis kalau uangnya habis."],
		["This time he didn't want anything. He asked if his father's cough was any better.", "Kali ini tidak minta apa-apa. Dia tanya batuk bapaknya sudah sembuh belum."],
		["It was my cough. It got into your letter by accident.", "Itu batukku. Tidak sengaja kutulis di suratmu."],
		["Your dove never came back, you know. I looked for a week. I'm sorry about that.", "Perkututmu tidak pernah pulang, No. Seminggu kucari waktu itu. Maaf, ya."],
	],
	"makan_rusli": [
		["Rus, your twins had another fight. One broke his arm and the other one cried louder.", "Rus, kembarmu berantem lagi. Yang satu patah tangan, yang satu nangisnya lebih keras."],
		["They'll be eleven next month. Back then they couldn't even roll over.", "Bulan depan sebelas tahun. Waktu itu tengkurap saja belum bisa."],
		["You weren't on that night. All you had to do was stay in the hut.", "Malam itu kamu tidak masuk, Rus. Kamu tinggal duduk di gardu."],
		["I still think about it.", "Masih suka kupikirkan."],
		["There's coffee in your flask.", "Kopinya ada di termosmu."],
	],
	"makan_jumadi": [
		["Di, your mother gets muddled these days. She thinks you're still in primary school.", "Di, Mak Ijah sekarang suka bingung. Dikiranya kamu masih SD."],
		["She only asks one thing now. Have you eaten? A whole page of it.", "Suratnya cuma tanya kamu sudah makan apa belum. Satu halaman penuh."],
		["I write back yes, salt fish.", "Kujawab sudah, ikan asin."],
		["That one's always true.", "Kalau yang itu aku tidak pernah bohong."],
	],
	"makan_sahrul": [
		["Rul, it came back again. \"Not known at this address.\"", "Rul, suratnya balik lagi. \"Alamat tidak dikenal.\""],
		["Your sister moved five years ago and didn't tell a soul. I keep posting them. The postman might run into her.", "Sudah lima tahun kakakmu pindah tidak bilang-bilang. Tetap kukirim. Siapa tahu tukang posnya ketemu dia."],
		["Finish the tempeh. A growing boy, and you eat like a bird.", "Habiskan tempenya. Masih tumbuh kok makannya sedikit."],
		["Jo, tell him.", "Jo, kamu yang bilangin."],
	],
	"ketik": [
		["First of July. Sarman's kid first.", "Satu Juli. Anaknya Sarman dulu."],
		["My child. Father is well. It's hot here and the road is all dust.", "Anakku. Bapak sehat. Di sini panas, jalannya debu semua."],
		["Is the phone stall busy? Don't let your friends keep running up a tab.", "Kios pulsanya ramai? Jangan mau diutangi teman terus."],
		["Yesterday", "Kemarin"],
		["Yesterday you came here.", "Kemarin kamu ke sini."],
		["No. That won't do. I've been seen now, Man.", "Tidak bisa. Dia sudah lihat mukaku, Man."],
		["And you'd never write \"yesterday\" anyway. With you it was always \"the other day\".", "Lagi pula kamu tidak pernah nulis \"kemarin\". Selalu \"tempo hari\"."],
		["Tomorrow. I'll do it tomorrow.", "Besok saja. Besok."],
	],
	"kamar": [
		["Don't get up, Man. I'll just sit a minute.", "Permisi, Man. Numpang duduk sebentar."],
		["I've swept in here. I didn't touch the kite.", "Kamarmu sudah kusapu. Layangannya tidak kusentuh."],
		["That kid of yours is still around. I asked nicely, I brought a blanket, I made tea. No use.", "Anakmu belum pulang juga. Sudah kusuruh baik-baik, kuselimuti, kubuatkan teh. Percuma."],
		["Stubborn. Well, we know where that comes from.", "Keras kepala. Ya, kita tahu turunan siapa."],
		["What am I supposed to say? Your father died eleven years ago, sorry I'm late?", "Aku harus bilang apa? Bapakmu meninggal sebelas tahun yang lalu, maaf baru sempat?"],
		["The machines come in on the first. These rooms go down first, and then the hill.", "Tanggal satu alat beratnya masuk. Barak ini duluan, habis itu bukitnya."],
		["I asked them to leave the fourteen of you where you are. The man said, \"It's only some young palms, Pak.\"", "Aku sudah minta kalian jangan diganggu. Kata orangnya, \"Itu kan cuma sawit muda, Pak.\""],
		["Well. Get some rest, Man.", "Ya sudah. Istirahat, Man."],
	],
	"gerbang": [
		["Child! You're in there, aren't you?", "Nak! Kamu di dalam, kan?"],
		["I'm not coming in. I don't go in there any more. I'll tell you from here.", "Aku tidak masuk. Aku sudah tidak pernah masuk ke situ. Dari sini saja."],
		["You'll have seen the log upstairs. Those two signatures are mine.", "Buku di ruang atas pasti sudah kamu baca. Dua tanda tangan itu punyaku."],
		["Bakri came to the house at midnight to ask if he could shut the boiler down. At one he came again. Both times he took off his sandals at the door.", "Jam dua belas Bakri datang ke rumah, minta ketelnya dimatikan. Jam satu datang lagi. Dua-duanya sandalnya dilepas dulu di depan pintu."],
		["Both times I told him to finish the load. Two more lorries. The trucks were coming at five.", "Dua-duanya kubilang habiskan dulu. Tinggal dua lori. Truknya datang jam lima."],
		["Sometime after two I rang head office to ask for permission. They put me on hold. There was a tune.", "Lewat jam dua baru aku telepon kantor pusat, minta izin. Disuruh tunggu. Ada lagunya."],
		["I listened to that tune for eight minutes. Then all my windows came in.", "Delapan menit kudengarkan lagunya. Terus kaca rumahku pecah semua."],
		["I was the foreman. I could have said \"shut it down\" and that would have been that.", "Aku ini mandornya. Aku tinggal bilang \"matikan\", selesai."],
		["That's what you came to hear. Now come out, slowly. That floor won't hold.", "Itu yang kamu cari. Sudah. Keluar pelan-pelan, lantainya rapuh."],
		["And leave that iron door of mine alone. There's nothing behind it that would do you any good.", "Satu lagi. Pintu besi di aula jangan diutak-atik. Di baliknya tidak ada yang bagus buat kamu."],
	],
	# malam terakhir, di halaman kantor lalu di jalan ke halte
	"mobil": [
		["gunadi", "Start with the office. Weigh books, pay lists, anything with a name on it.", "Mulai dari kantor. Buku timbang, daftar gaji, semua yang ada namanya."],
		["rendi", "Are we burning all of it, Pak?", "Dibakar semua, Pak?"],
		["gunadi", "We're tidying up.", "Dirapikan."],
		["rendi", "Does somebody live here? Look at all those lamps.", "Di sini ada orangnya, Pak? Itu lampunya nyala semua."],
		["gunadi", "One caretaker. Old and ill. There's nothing to be afraid of.", "Cuma penjaganya. Sudah tua, sakit-sakitan. Tidak usah takut."],
		["rendi", "I'm not afraid. I was only asking.", "Saya tidak takut, Pak. Cuma tanya."],
	],
	"jalan": [
		["kardi", "We'll go round by the field. They can see the road from upstairs.", "Kita lewat lapangan saja. Dari atas sana jalannya kelihatan."],
		["kardi", "Keep left here. There's a hole I've been meaning to fill since 2003.", "Ambil kiri. Di situ ada lubang, dari 2003 mau kutimbun belum sempat."],
		["aku", "How's the fever?", "Demamnya gimana, Pak?"],
		["kardi", "Sweated it out. That's one good thing about running away.", "Sudah keluar keringat. Ada gunanya juga kabur malam-malam."],
		["aku", "What do you do on the thirtieth, other months?", "Biasanya tanggal tiga puluh Bapak ngapain?"],
		["kardi", "Stamps. I stick them on after dinner, all fourteen, and in the morning I walk them down to Yanto's bus.", "Perangko. Habis makan kutempel empat belas-empat belasnya, paginya kubawa turun ke bus Yanto."],
	],
	"jalan_barak": [
		["kardi", "Look over there for a second. You get the best view of it from here.", "Coba lihat ke sana sebentar. Dari sini paling kelihatan."],
		["aku", "It looks as if they're all at home.", "Kayak orangnya di rumah semua."],
		["kardi", "The first few years I used to stand here and wait to see if one of them would go out.", "Tahun-tahun pertama aku suka berdiri di sini, nunggu siapa tahu ada yang padam sendiri."],
		["kardi", "Come on. It'll be light soon.", "Ayo jalan. Sebentar lagi terang."],
	],
	"jalan_turun": [
		["kardi", "I've got Rusli's flask with me. He only lent it.", "Termos Rusli kubawa. Dia cuma meminjamkan."],
		["aku", "Have you got somewhere to go?", "Bapak nanti tinggal di mana?"],
		["kardi", "I've a daughter in Semarang. The bus stops two streets from her house. I looked it up in 2004.", "Ada anakku di Semarang. Bus berhenti dua gang dari rumahnya. Sudah kucari tahu dari 2004."],
	],
}

# ===================== MALAM TERAKHIR =====================
## Salam pemain di tiap kamar: tanpa kabar, dengan kabar dari surat balasannya, dan untuk Parlin satu
## lagi kalau Ratna sendiri yang memberi kabar.
const PERMISI := {
	"giran": [["Evening, Pak Giran.", "Permisi, Pak Giran."], ["The pump's running. Your wife put the valve in herself.", "Pompanya sudah jalan. Klepnya Bu Lastri pasang sendiri."]],
	"bakri": [["Assalamualaikum, Pak Bakri.", "Assalamualaikum, Pak Bakri."], ["Aisyah's getting married. He sells spare parts.", "Aisyah mau nikah. Calonnya jualan suku cadang."]],
	"ngatijo": [["Evening, Pak Ngatijo.", "Permisi, Pak Ngatijo."], ["Bu Sri would like her pan back.", "Kata Bu Sri, wajannya kapan dibawa pulang?"]],
	"dulah": [["Evening, Pak Dulah.", "Permisi, Pak Dulah."], ["Rohim's got his licence. He sleeps in the cab with his feet out of the window.", "Rohim sudah punya SIM. Tidurnya di kabin, kakinya keluar jendela."]],
	"sarman": [["Evening, Bapak. It's me.", "Permisi, Pak. Ini aku."], ["I'm doing the lamps tonight.", "Malam ini lampunya aku yang nyalakan."]],
	"parlin": [["Evening, Pak Parlin.", "Permisi, Pak Parlin."], ["Ratna passed. Her grandmother killed the brown hen.", "Ratna lulus. Opungnya potong ayam yang cokelat."],
		["Ratna passed. She takes a 39 now.", "Ratna lulus. Sepatunya sekarang nomor 39."]],
	"usman": [["Evening, Pak Usman.", "Permisi, Pak Usman."], ["Bu Halimah writes her own letters now.", "Bu Halimah sekarang nulis surat sendiri."]],
	"marsan": [["Evening, Marsan.", "Permisi, Mas Marsan."], ["Two one. Your father says it was offside.", "Dua satu. Kata bapaknya, offside."]],
	"tumino": [["Evening, Pak Tumino.", "Permisi, Pak Tumino."], ["Agus sent you lozenges. He says don't chew them.", "Agus kirim permen jahe. Katanya jangan dikunyah."]],
	"jumadi": [["Evening, Jumadi.", "Permisi, Mas Jumadi."], ["Your mother's asking if you've eaten.", "Mak Ijah tanya, sudah makan belum."]],
	"rusli": [["Evening, Pak Rusli.", "Permisi, Pak Rusli."], ["The twins fell out of the jackfruit tree. Both of them.", "Si kembar jatuh dari pohon nangka. Dua-duanya."]],
	"hotman": [["Evening, Pak Hotman.", "Permisi, Pak Hotman."], ["Tio sang on the radio. She's changed your second line.", "Tio nyanyi di radio. Baris keduanya dia ganti."]],
	"paimin": [["Evening, Paimin.", "Permisi, Mas Paimin."], ["Sari told her class you've got a deep voice.", "Kata Sari di kelas, suara bapaknya berat."]],
	"sahrul": [["Evening, Sahrul.", "Permisi, Rul."], ["I'm older than you now.", "Sekarang aku lebih tua dari kamu."]],
}

## Kata Kardi waktu sebuah kotak ditaruh di gerobak.
const KOTAK := {
	"sarman": ["Your mother's. She never wastes a page.", "Punya ibumu. Suratnya pendek-pendek, tapi kena semua."],
	"dulah": ["Dulah's. The boys draw trucks in the margins. The wheels got rounder with the years.", "Punya Dulah. Di pinggirnya banyak gambar truk. Rodanya makin lama makin bulat."],
	"ngatijo": ["Jo's. Careful, Sri packs peanuts in with the letters.", "Punya Jo. Hati-hati, di dalamnya ada kacang. Sri suka nyelipkan."],
	"parlin": ["Parlin's. The old lady writes in Batak when she's angry. I had to ask the fruit dealer to read those.", "Punya Parlin. Kalau marah ibunya nulis pakai bahasa Batak. Terpaksa kuminta dibacakan pengepul sawit."],
	"bakri": ["Bakri's. Three girls, three handwritings, and they all misspell \"receipt\".", "Punya Bakri. Anaknya tiga, tulisannya beda-beda, tapi \"kuitansi\" salah semua."],
	"tumino": ["Tumino's. The lightest one. Agus doesn't say much.", "Punya Tumino. Paling enteng. Agus memang irit ngomong."],
	"usman": ["Usman's. The old ones are in Bu Nining's hand. After that it's Halimah herself.", "Punya Usman. Yang lama tulisan Bu Nining. Sesudah itu Halimah sendiri."],
	"marsan": ["Marsan's. Match reports. Eleven seasons, and I still don't know what the team's called.", "Punya Marsan. Isinya laporan pertandingan. Sebelas musim, nama timnya aku masih tidak tahu."],
	"giran": ["Giran's. There are drawings of a pump in there. Leave them in, she might want them.", "Punya Giran. Ada gambar pompa di dalamnya. Biarkan, siapa tahu Lastri perlu."],
	"rusli": ["Rusli's. There are baby teeth in it, two boys' worth. Don't shake it.", "Punya Rusli. Ada gigi susu di dalamnya, punya dua anak. Jangan digoyang."],
	"paimin": ["Paimin's. Every birthday Sari traces her hand on the paper, so he can see how big it's got.", "Punya Paimin. Tiap ulang tahun Sari menjiplak tangannya di kertas, biar bapaknya lihat sudah sebesar apa."],
	"hotman": ["Hotman's. Tio sends songs. I can't read music, so I wrote back that they were lovely.", "Punya Hotman. Tio kirim lagu. Aku tidak bisa baca not, jadi kubalas bagus."],
	"jumadi": ["Jumadi's. A hundred and twenty-nine letters and one question.", "Punya Jumadi. Seratus dua puluh sembilan surat, pertanyaannya satu."],
	"sahrul": ["The boy's. They all came back. Nobody opened one.", "Punya Sahrul. Ini balik semua, tidak ada yang buka."],
}

## Yang terdengar dari Gunadi dan Rendi, dan bisikan Kardi dari dekat gerobak. Tiap kunci beberapa pilihan.
const TAMU := {
	"rendi_dengar": [["What was that?", "Apa itu?"], ["Pak? Did you hear that?", "Pak? Dengar tidak?"], ["Is somebody there?", "Ada orang, ya?"]],
	"rendi_telepon": [["There's a phone ringing. Who'd be ringing here?", "Ada telepon bunyi. Siapa yang nelepon ke sini?"]],
	"rendi_bedug": [["Somebody's drumming. You said this place was empty, Pak.", "Ada yang mukul bedug. Katanya kosong, Pak."]],
	"rendi_keran": [["There's water running somewhere.", "Kok ada suara air."]],
	"rendi_lori": [["Something's rolling down there.", "Ada yang menggelinding di bawah sana."]],
	"rendi_listrik": [["The lights have gone. I'll have a look.", "Lampunya mati. Aku lihat dulu."]],
	"rendi_kosong": [["Must have been a cat. Please let it be a cat.", "Paling kucing. Semoga kucing."], ["Nothing. I'm going back.", "Tidak ada apa-apa. Balik, ah."]],
	"rendi_lihat": [["Hey! Hey, stop!", "Hei! Hei, berhenti!"], ["Somebody's here! Hey!", "Ada orang! Hei!"]],
	"rendi_hilang": [["Where did you go? I only want to talk.", "Ke mana tadi? Aku cuma mau ngomong."]],
	"rendi_capek": [["I can't run any more. I'm a driver.", "Sudah, tidak kuat. Aku ini sopir."]],
	"rendi_batu": [["Ow! Who's throwing things?", "Aduh! Siapa yang lempar-lempar?"]],
	"rendi_halo": [["Hello? There's nobody there.", "Halo? Tidak ada orangnya."]],
	"rendi_lagi": [["That again. I'm not going.", "Itu lagi. Malas, ah."]],
	"rendi_kardi": [["Oh. Evening, Pak.", "Eh. Malam, Pak."]],
	"gunadi_lihat": [["Rendi! There's somebody in here!", "Rendi! Ada orang di sini!"]],
	"gunadi_barak": [["That's the office done. Where did they sleep?", "Kantor beres. Mereka tidurnya di mana?"]],
	"gunadi_kerja": [["Nothing but socks. Now the old man's house.", "Isinya kaus kaki semua. Sekarang rumah si Bapak."]],
	"gunadi_surat": [["Carbon copies. He kept the carbon copies. Look upstairs.", "Tembusan. Tembusannya dia simpan. Coba lihat di atas."]],
	"gunadi_bawah": [["This isn't all of it. There must be a cellar.", "Ini belum semua. Pasti ada ruang bawah tanah."]],
	"gunadi_karung": [["Good Lord. Rendi, bring the sacks.", "Astaga. Rendi, bawa karungnya ke sini."]],
	"gunadi_hilang": [["There was a box here a minute ago.", "Tadi di sini ada kotak."]],
	"kardi_barak": [["They're going over to the barracks. That gives us a few minutes.", "Mereka ke barak. Lumayan, ada beberapa menit."]],
	"kardi_kerja": [["They're coming up to the house. Careful in the hall.", "Mereka naik ke rumah. Hati-hati di aula."]],
}


# ===================== PESAN DI HP =====================
# ===================== PESAN DI HP =====================
## tahap -> baris: ["r", Inggris, Indonesia] dari Ratna, ["i", ...] dari Ibu, ["a", ...] dari pemain, atau pilihan
## ["?", [[Inggris, Indonesia, cabang], ...]]. Cabangnya di PESAN_CABANG.
const PESAN := {
	"ibu_1": [
		["i", "have you eaten?", "sudah makan?"],
		["i", "i'm not angry. let me know when you get there", "ibu gak marah. kabari kalau sudah sampai"],
		["a", "I'm there.", "Sudah sampai."],
		["i", "come home tomorrow ok. don't go asking people things", "besok pulang ya nak. jangan tanya macam2"],
	],
	"kenal": [
		["r", "hi, who's this? sorry to bother you", "halo, ini siapa ya? maaf ganggu"],
		["r", "i got a letter from my dad but it's weird. he asks if my phone-credit stall is busy. i don't have a stall", "aku dapat surat dari bapakku tapi isinya aneh. dia tanya kios pulsaku rame apa gak. aku gak punya kios pulsa"],
		["r", "and then he says he saved my new number, and it's this one", "terus katanya nomor baruku sudah dia simpan, eh nomornya nomor ini"],
		["?", [["The stall's mine. Are you Ratna?", "Kios pulsa itu punyaku. Kamu Ratna, ya?", "kenal_a"], ["Wrong number.", "Salah sambung.", "kenal_b"]]],
		["a", "Your letter came to me. Congratulations on passing.", "Suratmu nyasar ke aku. Selamat ya, sudah lulus."],
		["r", "hahaha thank you. so our dads work together?", "hahaha makasih. jadi bapak kita satu tempat kerja?"],
		["a", "Looks like it. I'm there now.", "Kayaknya iya. Aku lagi di tempatnya."],
		["r", "SERIOUSLY? mine is called Parlin, curly hair. tell him he's been promising me red shoes since first grade. i'm a size 39 now", "SERIUS? bapakku namanya Parlin, rambutnya keriting. bilangin dia janji sepatu merah dari aku kelas 1 SD. sekarang kakiku nomor 39"],
	],
	"cari": [
		["r", "have you found my dad yet?", "udah ketemu bapakku belum?"],
		["?", [["Not yet. I'm still looking.", "Belum. Masih kucari.", "cari_a"], ["I found the shoes. Red, size 29.", "Ketemu sepatunya. Merah, nomor 29.", "cari_b", "milik:parlin"]]],
	],
	"tanya": [
		["r", "hey", "eh"],
		["r", "i went to the internet cafe and typed in the name of the estate. there's something from 1998 about a boiler", "aku ke warnet, ngetik nama kebunnya. ada berita tahun 98 soal ketel rusak"],
		["r", "my dad worked at the boiler", "bapakku kerjanya di ketel"],
		["r", "where is he?", "bapakku di mana?"],
		["?", [["He died, Ratna. So did mine. The same night.", "Bapakmu meninggal, Rat. Bapakku juga. Malam yang sama.", "tanya_a"], ["I'll tell you face to face. Not like this.", "Nanti kuceritakan langsung. Jangan lewat SMS.", "tanya_b"], ["(don't answer)", "(tidak dibalas)", "tanya_c"]]],
	],
	"ibu_2": [
		["a", "You knew.", "Ibu tahu."],
		["i", "yes", "iya"],
		["i", "i wanted to tell you when you finished school. then after that. then there was always something", "ibu mau bilang waktu kamu lulus. terus habis itu. terus ada saja alasannya"],
		["i", "is pak kardi well? he had a cough in his last letter", "pak kardi sehat? di surat terakhirnya dia batuk"],
	],
}

const PESAN_CABANG := {
	"kenal_a": [["r", "HOW DO YOU KNOW MY NAME", "KOK TAU NAMAKU"]],
	"kenal_b": [["r", "liar. it took you ages to answer", "bohong. balasnya aja lama"], ["a", "Fine. The stall's mine. You're Ratna?", "Ya sudah. Kiosnya punyaku. Kamu Ratna?"], ["r", "HOW DO YOU KNOW MY NAME", "KOK TAU NAMAKU"]],
	"cari_a": [["r", "take a picture when you do. the only one i have, he's wearing a cap and you can't see his face", "kalo ketemu fotoin ya. aku cuma punya satu, dia pake topi, mukanya gak keliatan"]],
	"cari_b": [["r", "29??", "29??"], ["r", "that's what i wore in first grade", "itu ukuranku waktu kelas 1"], ["r", "why does he still have them", "kok masih disimpan"]],
	"tanya_a": [["r", "then who's been writing to me", "terus yang nulis surat siapa"], ["a", "The foreman. He's still here.", "Mandornya. Orangnya masih di sini."], ["r", "don't let him leave. i'm coming", "jangan sampai dia pergi. aku ke sana"]],
	"tanya_b": [["r", "so that's a yes", "berarti bener"], ["r", "i'm coming there", "aku ke sana"]],
	"tanya_c": [["r", "ok", "oke"], ["r", "i'll come and ask you myself then", "kalo gitu aku ke sana tanya sendiri"]],
}


static func _b(b: Array, dari: int) -> String:
	return str(b[dari + (1 if Loc.lang == "id" else 0)])


static func nama(siapa: String) -> String:
	return _b(NAMA[siapa], 0) if NAMA.has(siapa) else ""


## Nama-nama pemilik kotak dalam satu kalimat jawaban pemain: [Inggris, Indonesia].
static func sebut(siapa: Array[String]) -> Array:
	if siapa.size() > 5:
		return ["%d of them." % siapa.size(), "%d kotak, Pak." % siapa.size()]
	var en: Array[String] = []
	var id: Array[String] = []
	for n in siapa:
		en.append(NAMA[n][0] + "'s")
		id.append(NAMA[n][1])
	if siapa.size() == 1:
		return [en[0] + ".", "Punya " + id[0] + "."]
	var akhir_en: String = en.pop_back()
	var akhir_id: String = id.pop_back()
	return [", ".join(en) + " and " + akhir_en + ".", "Punya " + ", ".join(id) + (", sama " if id.size() > 1 else " sama ") + akhir_id + "."]


## Kalimat satu baris percakapan (kolom 1 dan 2) atau gumaman (kolom 0 dan 1).
static func kalimat(b: Array) -> String:
	return _b(b, 1) if b.size() > 2 and b[2] is String else _b(b, 0)


static func pilihan(p: Array) -> String:
	return _b(p, 0)
