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
	"akhir_gerobak": [
		["kardi", "They're here. I saw the headlights. No, I'm up, I'm up. I've had worse.", "Mereka datang. Kelihatan lampu mobilnya. Aku bisa bangun kok. Pernah lebih parah dari ini.", {"bunyi": "batuk"}],
		["kardi", "Bring the boxes up to the kitchen door. I've put the handcart there. I'll stack them.", "Bawa kotaknya ke pintu dapur. Gerobaknya sudah kutaruh di situ. Aku yang menyusun."],
		["kardi", "They'll do the office first, then the barracks. Keep them busy if you can. You know how. You did it to me for a week.", "Mereka ke kantor dulu, baru ke barak. Kalau bisa bikin mereka repot. Kamu kan jago. Seminggu ini aku yang kamu kerjai."],
	],
	"akhir_lengkap": [
		["kardi", "That's the last of them. Now down to the bus stop, before it gets light.", "Sudah semua. Sekarang ke halte, sebelum terang."],
		["kardi", "I'll go in front with the lantern off. Push slowly on the way down, it runs away from you.", "Aku jalan di depan, lenteranya kumatikan. Di turunan dorongnya pelan-pelan, suka lari sendiri."],
	],
	"akhir_tangkap": [
		["gunadi", "And who are you supposed to be?", "Lho, kamu ini siapa?"],
		["aku", "Sarman's child.", "Anaknya Sarman."],
		["gunadi", "I don't know any Sarman. Rendi, put this one in the warehouse until we're done.", "Saya tidak kenal Sarman. Rendi, taruh di gudang dulu sampai kita selesai."],
		["rendi", "Sorry about this. It's only for a bit.", "Maaf, ya. Sebentar saja kok."],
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
	"fajar_tanya": [
		["kardi", "So. It's the first of July. By rights I should be posting fourteen letters today.", "Nah. Ini tanggal satu Juli. Mestinya hari ini aku mengirim empat belas surat."],
		["kardi", "I've decided these things on my own for eleven years, and look how that went. You say it.", "Sebelas tahun aku memutuskan sendiri terus, hasilnya begini. Sekarang kamu saja."],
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
	# malam terakhir, di teras dan di halaman
	"teras": [
		["gunadi", "You look well, Pak Kardi.", "Pak Kardi kelihatan sehat."],
		["kardi", "I look like a corpse. Sit down, there's tea.", "Saya kelihatan seperti mayat. Duduk, ada teh."],
		["gunadi", "I'd rather get on. We only want to tidy up. It's better for everyone, and for you most of all.", "Kami mau langsung kerja saja. Cuma merapikan. Ini demi kebaikan semua, terutama Bapak."],
		["kardi", "You said that last time.", "Dulu Bapak juga bilang begitu."],
		["gunadi", "And have I been wrong? Eleven years and not one reporter.", "Dan betul, kan? Sebelas tahun tidak ada satu wartawan pun."],
		["kardi", "Eleven years, and not one of them has a father.", "Sebelas tahun, dan anak-anak itu tidak ada yang punya bapak."],
	],
	"mobil": [
		["gunadi", "Start with the office. Weigh books, pay lists, anything with a name on it.", "Mulai dari kantor. Buku timbang, daftar gaji, semua yang ada namanya."],
		["rendi", "Are we burning all of it, Pak?", "Dibakar semua, Pak?"],
		["gunadi", "We're tidying up.", "Dirapikan."],
		["rendi", "Does somebody live here? Look at all those lamps.", "Di sini ada orangnya, Pak? Itu lampunya nyala semua."],
		["gunadi", "One caretaker. Old and ill. There's nothing to be afraid of.", "Cuma penjaganya. Sudah tua, sakit-sakitan. Tidak usah takut."],
		["rendi", "I'm not afraid. I was only asking.", "Saya tidak takut, Pak. Cuma tanya."],
	],
}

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
		["?", [["Not yet. I'm still looking.", "Belum. Masih kucari.", "cari_a"], ["I found the shoes. Red, size 29.", "Ketemu sepatunya. Merah, nomor 29.", "cari_b"]]],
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


## Kalimat satu baris percakapan (kolom 1 dan 2) atau gumaman (kolom 0 dan 1).
static func kalimat(b: Array) -> String:
	return _b(b, 1) if b.size() > 2 and b[2] is String else _b(b, 0)


static func pilihan(p: Array) -> String:
	return _b(p, 0)
