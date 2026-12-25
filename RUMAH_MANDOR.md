# Rumah mandor

Permainan utama Plantation. Pemain datang malam-malam mencari ayahnya di kebun yang sudah tutup, dan satu-satunya orang di sana, mandor tua bernama Kardi, terus mengantarnya kembali ke gardu. Tidak ada kuota, waktu, atau daftar tugas. Yang menarik pemain maju adalah rumah itu sendiri: lampu yang pindah kamar, pintu yang terkunci, jalan masuk yang belum dicoba.

Empat kebun berjatah yang lama tetap ada, di menu "Kerja malam". Gaya gambarnya ada di [ARAH_SENI.md](ARAH_SENI.md).

Dokumen ini membocorkan isi permainannya.

## Aturan yang dijaga

1. **Permainan tidak pernah menyuruh.** Tas hanya mencatat yang sudah dilihat pemain dan belum bisa dibuka. Tidak ada panah, penanda di peta, atau "tujuan berikutnya".
2. **Semua petunjuk ada di dunia.** Jendela yang terang menunjukkan di mana mandor berada. Jadwalnya tertempel di dinding dapur. Pintu besi memperlihatkan apa yang kurang.
3. **Yang terbuka tetap terbuka.** Alat, kunci, dan pintu yang sudah dibuka tidak hilang waktu tertangkap. Yang diambil kembali hanya kunci besar.
4. **Mandor bukan monster.** Ia tidak menyakiti siapa pun. Tertangkap berarti bangun di gardu, dan tiap malam ada satu benda lagi di samping bale: selimut, termos, makanan, ongkos bus.
5. **Selalu ada jalan kedua.** Tiap tempat penting punya paling sedikit dua cara masuk, dan salah satunya tidak perlu alat atau perlu alat yang lain.

## Tempat

| Tempat | Letak (x, z) | Yang ada di sana |
|---|---|---|
| Gardu | 5,5, 13 | Awal tiap malam. Mandor tidak masuk ke sini. Tidur di bale mengganti malam tanpa kehilangan apa-apa |
| Kantor timbang | 31, 15 | Kunci gudang, ketapel, buku jaga |
| Barak | -42, -20 | Tojok, loker ayah pemain |
| Gudang | 42, -34 | Egrek; gunting besi di loteng, dicapai dengan menumpuk peti |
| Pabrik | -38, -72 | Engkol di ruang kendali; masuk lewat gerbang yang dirantai atau corong ban berjalan |
| Genset | 17, -47 | Mematikan semua lampu. Mandor datang menghidupkannya lagi |
| Menara air | 10, -74 | Dari atas, petanya terisi |
| Rumah | -2, -42 | Ruang bawah tanah, dua lantai, loteng, dan kolong |

Ke dalam rumah: pintu depan (hanya tidak dipalang selama mandor di luar), jendela yang dicungkil atau dipecahkan, jendela dapur yang sudah rusak dari atas peti, kolong lalu palka ke gudang dapur, dan drum lalu atap samping lalu balkon.

## Malam mandor

Urutannya tetap. Satu putaran kira-kira sembilan menit.

| Yang dikerjakan | Di mana | Lama | Telinga |
|---|---|---|---|
| Duduk mendengarkan radio | Beranda | 50 detik | 0,75 |
| Memasak | Dapur | 30 detik | 0,85 |
| Makan, di meja dengan empat belas piring | Ruang makan | 30 detik | 1,0 |
| Ronde, tujuh titik | Sekeliling rumah | berjalan | 1,0 |
| Mengetik | Ruang kerja | 50 detik | 0,6 |
| Berdiri di depan pintu besi | Aula | 8 detik | 1,0 |
| Memanen, tempatnya berganti tiap malam | Kebun | 45 detik | 0,9 |
| Mandi, kunci besar di kait | Kamar mandi | 38 detik | 0,5 |
| Tidur, kunci besar di paku | Kamar atas | 90 detik | 0,42 |

Ia meninggalkan jadwalnya kalau mendengar, melihat, atau menemukan sesuatu: pintu yang tadi ia tutup, lampu yang mati, kunci yang hilang. Angka pandangan dan larinya ada di awal `Mandor.gd`.

**Yang ia pelajari.** Setelah malam pertama ia menambah satu hal, sesudahnya paling banyak dua, di jalan yang paling sering dipakai pemain:

| Yang dipakai pemain | Yang menunggu besok malam | Paling banyak |
|---|---|---|
| Jendela | Dipaku papan | 4 |
| Pintu rumah, dua kali atau lebih | Lonceng | 3 |
| Jalan yang sama di halaman | Jerat atau kaleng | 4 |
| Genset | Gembok di pintunya | 1 |
| Tempat sembunyi yang pernah ketahuan | Dibuka waktu ia mencari | |

Semuanya bisa dilawan: papan dicungkil, jerat dan kaleng dilepas sambil jongkok, gembok dipotong.

## Pintu besi dan akhir cerita

Pintu di bawah tangga ditahan rantai (gunting besi), engkol yang hilang (pabrik), dan kunci besar (ada pada mandor). Urutannya bebas. Mengengkolnya makan empat setengah detik dan terdengar ke seluruh rumah.

Di bawah ada buku yang terbuka dan mandor yang berdiri di kaki tangga. Akhirnya tiga, dipilih pemain. Yang ketiga baru bisa dipilih kalau keempat belas orang regu malam dan semua kertas sudah ditemukan. "Belum" juga jawaban: malamnya lanjut, dan sejak itu ia tidak lagi mengejar.

## Letak kode

Semuanya di `Script/jelajah/`.

| Yang dicari | Berkas |
|---|---|
| Aturan malam, simpanan, yang dipelajari mandor | `Jelajah.gd` |
| Seluruh dunia disusun di sini | `Halaman.gd` |
| Denah bangunan, dan yang membangunnya | `Denah.gd`, `Tukang.gd` |
| Perabot dan benda per ruangan | `Perabot.gd` |
| Mandor | `Mandor.gd` |
| Pemain: memanjat, membawa, bersembunyi | `PemainJelajah.gd`, `PemainBadan.gd` |
| Semua yang bisa dipakai dengan E | `Benda.gd` dan turunannya, `TanganJelajah.gd` |
| Semua kalimat, dua bahasa | `Cerita.gd` |
| HUD, tas, kertas, layar akhir | `HudJelajah.gd`, `BukuJelajah.gd`, `LembarBaca.gd`, `AkhirJelajah.gd` |

**Menambah kertas atau barang.** Tulis judul dan isinya di `Cerita.gd` (dua bahasa), lalu satu baris di `Perabot.gd`, misalnya `["Buku", 1.5, -2.0, 25, {"jenis": "kertas", "isi": "nama", "y": 0.76}]`.

**Menambah tempat sembunyi atau peti.** Cukup satu baris dengan `"jenis": "sembunyi"` atau `"angkat"`.

**Mengubah dinding.** Ubah `Denah.gd`. Dinding, tabrakan, dan peta jalan mandor dibuat dari angka yang sama saat permainan dimuat, jadi tidak ada yang perlu dibuat ulang di editor.

## Jebakan

- Anak tangga lebih sempit dari 30 cm terpotong dari peta jalan. Mandor lalu tidak bisa lewat, padahal pemain bisa.
- Tiap lampu berbayang menggambar ulang semua benda di sekitarnya. Jarak bayangannya diatur `LampuRumah.gd`; jangan menyalakan `shadow_enabled` sendiri.
- Tulang lentera mandor bernama `Lentera_2` di Godot, karena `Lentera` sudah dipakai mesh-nya. Pakai `Mandor.lentera_di()`.
- Simpanannya `user://jelajah.cfg`. Kunci baru harus ada di `data_kosong()` supaya simpanan lama tetap terbaca.
- Di Radeon RX 6700 XT kadang ada satu bingkai yang tertahan 0,1 sampai 0,2 detik di dekat lampu berbayang, kira-kira sekali dalam satu menit. Level lama dengan senter menyala juga begitu. Kelihatannya dari pengandar OpenGL kartunya; jalan keluarnya belum ketemu. Lewat Direct3D (`--rendering-driver opengl3_angle`) tidak pernah terjadi, tetapi gambarnya jadi hampir separuh lebih lambat.
