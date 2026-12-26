# Rumah mandor

Isi permainan Plantation, untuk siapa pun yang mau menambah atau mengubahnya. Gaya gambarnya ada di [ARAH_SENI.md](ARAH_SENI.md).

Dokumen ini membocorkan seluruh ceritanya.

## Ceritanya

Akhir Juni 2009. Pemain berumur sembilan belas dan menjaga kios pulsa. Sejak 1998 bapaknya, Sarman, mengirim surat dan Rp300.000 setiap tanggal satu. Surat bulan ini dimulai dengan nama lain: Ratna. Pemain naik bus ke Kebun Sei Ranggas untuk menanyakannya.

Kebunnya sudah sebelas tahun tutup. Pada 17 Agustus 1998 para pekerja berpesta di lapangan. Malamnya, pukul 02.17, ketel pabrik meledak dan empat belas orang regu malam meninggal. Dua kali mereka minta ketelnya dimatikan, dan dua kali Mandor Kardi menyuruh menghabiskan muatannya dulu. Waktu ketelnya meledak ia sedang menelepon kantor pusat, minta izin.

Perusahaan membayar Kardi untuk menulis surat atas nama mereka, supaya tidak ada keluarga yang datang mencari. Bayarannya berhenti sesudah tiga bulan. Kardi meneruskan surat-surat itu sebelas tahun, dengan uang dari buah yang ia panen sendiri, karena tiap surat ada yang membalas.

Dua amplop bulan Juni ditukar Yanto, sopir bus. Dialah yang malam itu bertukar giliran dengan Sarman. Tanggal satu Juli alat berat masuk, dan ia mau ada yang bertanya sebelum semuanya diratakan.

Ibu pemain sudah tahu sejak surat kedua. Ia minta Kardi jangan berhenti dulu, sampai anaknya cukup besar.

## Bab

Pemain boleh menemukan semuanya dengan urutan bebas. Yang disimpan hanya daftar fakta di `data["tahu"]`; babnya dihitung dari situ oleh `Alur.gd`.

| Bab | Yang dilakukan pemain | Selesai sesudah fakta |
|---|---|---|
| Kebun Sei Ranggas | Turun dari bus, bertanya ke Kardi di barak, mengintip ia makan malam di depan empat belas piring | `pintu`, `piring` |
| Siapa Ratna? | Kunci di guci ruang tamu, ruang kerja, kunci kecil, kamar surat. Bersembunyi waktu Kardi naik mengetik, lalu membuka kotak Sarman | `surat`, `k97` |
| Kamar nomor lima | Nomor kamarnya dari kantor timbang, seikat kuncinya dari aula. Mendengarkan Kardi bicara ke ranjang kosong, lalu menurunkan layangan | `kamar`, `kamar_dengar`, `k98` |
| Pukul 02.17 | Masuk pabrik lewat gerbang yang didobrak lori, atau lewat ban berjalan. Kardi menyusul sampai gerbang dan bercerita dari luar | `gerbang`, `kg` |
| Pintu besi | Rantai, engkol, dan kunci besar. Empat belas kotak surat balasan, lalu bicara di kaki tangga | `ks` |
| Malam terakhir | Lihat di bawah | |

**Kenangan.** Empat di antaranya dimulai dari benda yang disentuh pemain. Di dalamnya pemain tidak bisa gagal, dan tidak bisa mencegah apa pun.

| Kunci | Waktu | Jadi siapa | Berkas |
|---|---|---|---|
| `k97` | Juli 1997 | Anak tujuh tahun yang lari di belakang bus dengan layangan | `KenanganLayang.gd` |
| `k98` | 17 Agustus 1998, sore | Sarman di pesta | `KenanganPesta.gd` |
| `kg` | 18 Agustus 1998, 01.40 | Sarman di pabrik | `KenanganGiliran.gd` |
| `ks` | Oktober 1998 | Kardi, dengan orang perusahaan di sampingnya | `KenanganSurat.gd` |
| `k09` | 17 Agustus 2009 | Pemain sendiri, sesudah memilih "undang" | `KenanganAgustus.gd` |

**Malam terakhir.** Kardi demam, jadi pemain yang menyalakan lampu keempat belas kamar. Sesudah itu Gunadi dan Rendi datang dari kantor untuk membakar semua yang ada namanya. Kotak-kotak di ruang bawah tanah harus sampai di gerobak sebelum mereka menemukannya; Gunadi mengangkut satu kotak tiap dua belas detik begitu ia sampai di bawah. Tertangkap Rendi berarti dikurung di gudang dan kehilangan waktu. Menjelang pagi gerobaknya didorong ke halte.

Di halte pemain memilih: beri tahu keluarganya, terus menulis, atau undang mereka semua. Penutupnya satu halaman untuk tiap keluarga, dan kamar yang kotaknya terbakar tetap gelap.

## Aturan yang dijaga

1. **Pemain tahu ia sedang mencari apa.** Satu kalimat di kiri atas menyebut langkah berikutnya, dan halaman "Yang kutahu" di tas menjawab pertanyaannya dengan kalimat biasa. Caranya terserah pemain.
2. **Adegan tidak bisa terlewat.** Percakapan yang belum terdengar diulang Kardi malam berikutnya.
3. **Yang terbuka tetap terbuka.** Alat, kunci, dan pintu yang sudah dibuka tidak hilang waktu tertangkap. Yang diambil kembali cuma kunci besar.
4. **Kardi tidak menyakiti siapa pun.** Tertangkap berarti bangun di gardu, dan tiap malam ada satu benda lagi di samping bale: selimut, termos, makanan, ongkos bus.
5. **Selalu ada jalan kedua.** Tiap tempat penting punya paling sedikit dua cara masuk, dan salah satunya tidak perlu alat atau perlu alat yang lain.

## Tempat

Letaknya di `Halaman.TEMPAT`, bentuk tanahnya di `Medan.gd`.

| Tempat | Letak (x, z) | Yang ada di sana |
|---|---|---|
| Halte, gapura, warung | jalan besar, z 17 sampai 20 | Bus pukul 06.00 dan 18.00 |
| Gardu | 5,5, 13 | Awal tiap malam. Kardi tidak masuk ke sini. Tidur di bale mengganti malam |
| Kantor timbang | 31, 15 | Kunci gudang, ketapel, daftar kamar, buku jaga, telepon |
| Barak | -40, -20 | Empat belas kamar dengan barang pemiliknya; tojok di ruang alat |
| Lapangan | -39, 4,5 | Panggung, gawang, dan umbul-umbul dari 1998 |
| Surau | -18, -13 | Bedug |
| Rumah mandor | -2, -42 | Dua lantai, loteng, kolong, dan ruang bawah tanah |
| Bukit kecil di belakang rumah | 0,5, -60 | Empat belas sawit muda: kuburan mereka |
| Genset | 17, -47 | Mematikan semua lampu rumah |
| Menara air | 10, -74 | Keran, sinyal HP, dan peta yang terisi dari atas |
| Pabrik | -42, -72 | Engkol dan buku catatan ketel di ruang kendali |
| Gudang | 42, -34 | Egrek; gunting besi di loteng, dicapai dengan menumpuk peti |
| Rumah lama, tanah garapan | 51, -13 dan 51, 6 | Alat berat kontraktor sudah menunggu |

Ke dalam rumah: pintu depan (tidak dipalang selama Kardi di luar), jendela yang dicungkil atau dipecahkan, jendela dapur yang sudah rusak dari atas peti, kolong lalu palka ke gudang dapur, dan drum lalu atap samping lalu balkon.

HP pemain dapat sinyal di halte, gardu, bukit kecil, panggung menara, dan loteng rumah.

## Malam Kardi

Awal malam ia menyalakan lampu keempat belas kamar barak, duduk sebentar di kamar nomor lima, lalu menggantung seikat kunci kamar di aula. Sesudah itu urutannya tetap, dan jadwalnya tertempel di dinding dapur.

| Yang dikerjakan | Di mana | Lama | Telinga |
|---|---|---|---|
| Mendengarkan radio | Beranda | 50 detik | 0,75 |
| Memasak | Dapur | 30 detik | 0,85 |
| Makan, dan bercerita ke salah satu kursi | Ruang makan | 26 detik | 0,9 |
| Ronde, tujuh titik | Sekeliling rumah | berjalan | 1,0 |
| Mengetik | Ruang kerja, lalu kamar surat sesudah kamarnya terbuka | 50 detik | 0,6 |
| Berdiri di depan pintu besi | Aula | 8 detik | 1,0 |
| Memanen, tempatnya berganti tiap malam | Kebun | 45 detik | 0,9 |
| Mandi, kunci besar di kait | Kamar mandi | 38 detik | 0,5 |
| Tidur, kunci besar di paku | Kamar atas | 90 detik | 0,42 |

Ia meninggalkan urutan itu kalau mendengar, melihat, atau menemukan sesuatu: pintu yang tadi ia tutup, lampu yang mati, kunci yang hilang. Angka pandangan dan larinya ada di awal `Mandor.gd`.

Selama percakapan atau pikiran pemain ada di layar, ia tidak melihat, mendengar, atau menangkap siapa pun. Sesudah percakapan pertama ia membiarkan pemain pergi, paling sedikit 8 detik dan paling lama 26 detik. Pemain yang masih berdiri di depannya sesudah itu ia tegur sekali, lalu ia kejar. Kalau pemain menghalangi jalannya, ia menyamping.

**Yang bisa memanggilnya pergi.** Bedug di surau, telepon engkol, keran menara, genset, ayam, lampu barak yang ditiup, dan kerikil. Lori di atas rel cuma bisa dilepas sekali.

**Yang ia pelajari.** Sesudah malam pertama ia menambah satu hal, lalu paling banyak dua tiap malam, di jalan yang paling sering dipakai pemain:

| Yang dipakai pemain | Yang menunggu besok malam | Paling banyak |
|---|---|---|
| Jendela | Dipaku papan | 4 |
| Pintu rumah, dua kali atau lebih | Lonceng; pintu depan bisa sampai digembok | 3 |
| Jalan yang sama di halaman | Jerat atau kaleng | 4 |
| Genset | Gembok di pintunya | 1 |
| Bedug, telepon, atau keran, dua kali semalam | Alatnya ia ambil | |
| Tempat sembunyi yang pernah ketahuan | Dibuka waktu ia mencari | |

Semuanya bisa dilawan: papan dicungkil, jerat dan kaleng dilepas sambil jongkok, gembok dipotong. Pada malam terakhir semua itu sudah ia lepas.

## Letak kode

Semuanya di `Script/jelajah/`.

| Yang dicari | Berkas |
|---|---|
| Aturan malam, simpanan, yang dipelajari Kardi | `Jelajah.gd` |
| Sampai mana ceritanya, kalimat tujuan, "Yang kutahu" | `Alur.gd` |
| Adegan di malam biasa | `Babak.gd` |
| Malam terakhir, dan orang kantornya | `MalamAkhir.gd`, `Tamu.gd` |
| Kenangan | `Kenangan.gd` dan turunannya |
| Penutup | `Epilog.gd` |
| Seluruh dunia disusun di sini | `Halaman.gd`, `Tempat.gd`, `Medan.gd` |
| Denah bangunan, dan yang membangunnya | `Denah.gd`, `Tukang.gd` |
| Perabot dan benda per ruangan | `Perabot.gd` |
| Kardi, dan orang lain | `Mandor.gd`, `Tokoh.gd` |
| Pemain: memanjat, membawa, bersembunyi | `PemainJelajah.gd`, `PemainBadan.gd` |
| Yang bisa dipakai dengan E | `Benda.gd` dan turunannya, `TanganJelajah.gd` |
| Yang diucapkan orang | `Naskah.gd`, ditampilkan `Percakapan.gd` |
| Kertas, barang, ajakan, dan kabar | `Cerita.gd` |
| HUD, tas, HP, kertas | `HudJelajah.gd`, `BukuJelajah.gd`, `Hp.gd`, `LembarBaca.gd` |

**Menambah kertas atau barang.** Tulis judul dan isinya di `Cerita.gd`, lalu satu baris di `Perabot.gd`, misalnya `["Buku", 1.5, -2.0, 25, {"jenis": "kertas", "isi": "nama", "y": 0.76}]`.

**Menambah percakapan.** Tulis barisnya di `Naskah.CAKAP`, lalu panggil `await j.hud.cakap.mainkan(Naskah.CAKAP["nama"], {"kardi": j.mandor})`.

**Mengubah dinding.** Ubah `Denah.gd`. Dinding, tabrakan, dan peta jalan Kardi dibuat dari angka yang sama waktu permainan dimuat, jadi tidak ada yang perlu dibuat ulang di editor.

## Menulis kalimatnya

- Tiap kalimat ditulis dalam dua bahasa, masing-masing dari awal. Jangan diterjemahkan kata per kata.
- Orangnya bicara seperti orang: Kardi orang Jawa yang sudah tua, surat perusahaannya kaku, SMS-nya gaya 2009.
- Buang kata yang tidak menambah apa-apa ("sebenarnya", "benar-benar", "really", "just").
- Jangan menutup kertas dengan kalimat yang minta dikutip.

## Jebakan

- Skrip baru dengan `class_name` belum dikenal sampai proyeknya dibuka sekali di editor.
- Anak tangga yang lebih sempit dari 30 cm terpotong dari peta jalan. Kardi lalu tidak bisa lewat, padahal pemain bisa.
- Tiap lampu berbayang menggambar ulang semua benda di sekitarnya. Jarak bayangannya diatur `LampuRumah.gd`; jangan menyalakan `shadow_enabled` sendiri.
- Simpanannya `user://jelajah.cfg`. Kunci baru harus ada di `data_kosong()` supaya simpanan lama tetap terbaca. Di dalam kenangan tidak ada yang tersimpan sampai kenangannya selesai.
- Di Radeon RX 6700 XT kadang satu bingkai tertahan 0,1 sampai 0,2 detik di dekat lampu berbayang, kira-kira sekali dalam satu menit. Lewat Direct3D (`--rendering-driver opengl3_angle`) tidak pernah terjadi, tetapi gambarnya jadi hampir separuh lebih lambat.
