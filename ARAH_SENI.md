# Arah seni Plantation

Seluruh game ini digambar sebagai cukil kayu. Kayu yang belum disayat berwarna hitam, dan cahaya adalah bagian yang sudah disayat. Cocok untuk ceritanya: malam di kebun sawit memang gelap dulu, lalu senter, bulan, atau lampu truk membuka sedikit demi sedikit apa yang ada di sana.

Dokumen ini untuk siapa pun yang mau menambah model, layar, atau level tanpa merusak gayanya. Isi permainan rumah mandor ada di [RUMAH_MANDOR.md](RUMAH_MANDOR.md).

## Aturan gambar

1. **Mulai dari hitam.** Jangan menerangi ruangan lalu menggelapkannya. Sisakan hitam, lalu sayat yang perlu terlihat.
2. **Garis mengikuti bentuk.** Tiap muka model menyimpan arah sayatannya sendiri di UV1. Batang disayat melingkar, pelepah disayat searah daun, tanah disayat searah jalan.
3. **Satu level, satu cetakan.** Semua warna malam ada di `Script/Cukil.gd`, di kamus `WAKTU`. Tidak ada tempat lain yang boleh menentukan warna langit, kabut, atau tinta.
4. **Oranye panas hanya untuk buah matang.** Pengecualiannya harimau, karena ia juga hal pertama yang harus terlihat.
5. **Setiap lampu melempar sinar sayatan.** Pakai `Cukil.sinar()`. Bintang senter penghuni kebun hanya terbuka kalau senternya mengarah ke pemain, jadi pemain bisa membaca bahaya dari jauh.
6. **Takut berarti cetakannya rusak.** Tinta merapat dari tepi, pelat merah bergeser mengikuti detak jantung. Saat tertangkap, layar jadi cetakan tiga tinta berisi wajah penangkapnya.
7. **Bentuk bersudut.** Model dibuat dari bidang datar yang kelihatan dipotong tangan. Jangan memakai tekstur foto, gradasi halus, atau kilau.

## Rumah, empat cetakan, dan satu sampul

| Layar | Kunci di `Cukil.gd` | Suasana | Kertas nota |
|---|---|---|---|
| Menu utama | `menu` | Bulan besar di belakang rumah mandor, tinta biru gelap | Putih, lembar asli |
| Rumah mandor | `rumah` | Biru malam yang sama tiap kali. Jendela yang terang adalah satu-satunya warna hangat | Putih |
| Level 1, sore | `sore` | Matahari tenggelam, merah bata dan kuning | Kuning |
| Level 2, malam | `malam` | Hujan, biru | Biru abu |
| Level 3, tengah malam | `tengah_malam` | Hijau botol, bulan hampir hilang | Hijau |
| Level 4, dini hari | `dini_hari` | Ungu dan merah muda sebelum matahari terbit | Merah muda |

Warna kertasnya meniru nota rangkap karbon: tiap level mendapat satu lembar.

**Di dalam rumah.** Cahaya langit tidak sampai ke sana, jadi benda di dalam memakai bahan `cukil_dalam` dan hanya kelihatan kalau ada lampu, senter, atau bulan dari jendela. Tiap ruangan punya cat sendiri di `GAYA` (`Script/jelajah/Tukang.gd`): papan bawah berwarna tua, dinding atas pucat, supaya pemain tahu ia di ruang mana sebelum melihat perabotnya.

## Antarmuka

Ada dua bahan, papan tinta dan kertas nota. Papan hitam dipakai untuk hal yang bergerak dan mendesak (jam, bunyi, ajakan tombol). Kertas dipakai untuk catatan (timbangan, pengaturan, nota akhir).

- Huruf judul `CukilTebal`, huruf baca `CukilTeks`. Keduanya dibuat untuk game ini.
- Tombol hanya teks tercukil. Saat dipilih, sepotong papan muncul di belakangnya.
- Merah berarti cap atau bahaya. Kuning berarti ada yang curiga.
- Bunyi pemain digambar sebagai jejak seismograf. Mata topeng terbuka mengikuti seberapa jelas pemain terlihat.
- Semua bentuk UI digambar lewat `Script/Cetak.gd`. Pakai fungsi di sana, jangan menggambar kotak polos.
- Setiap kalimat baru harus ada dalam dua bahasa: di `Script/Loc.gd`, atau di `Script/jelajah/Cerita.gd` untuk rumah mandor.
- Lembar tugas dibuka sebelum mulai dan dengan Tab. Kertasnya memakai warna level. Kejadian di tengah level diumumkan di papan sendiri: merah untuk masalah, kertas untuk yang menguntungkan.
- Layar kalah menampilkan wajah yang menangkap pemain, sebabnya, dan satu saran. Layar menang adalah nota timbang dengan nilai satu sampai tiga tandan.

## Letak berkas

| Yang dicari | Tempatnya |
|---|---|
| Shader sayatan | `Art/*.gdshader`, dasarnya di `cukil_dasar.gdshaderinc` dan `cukil_core.gdshaderinc` |
| Bahan yang dipakai semua model | `Art/bahan/` |
| Huruf jadi, tema UI | `Art/huruf/`, `Art/tema.tres` |
| Gambar pilih level | `Art/cetakan/` |
| Komponen HUD dan menu | `Script/ui/` |
| Isi tiap level: kuota, waktu, penjaga, tujuan, kejadian | `LEVEL_CONFIG` di `Script/GameState.gd` |
| Jalannya tujuan dan kejadian | `Script/Misi.gd` |
| Lembar tugas, toko alat, petunjuk level 1 | `Script/ui/LembarTugas.gd`, `TokoAlat.gd`, `KartuPetunjuk.gd` |
| Penata kebun: barisan sawit, jalan, parit, papan, pagar | `Script/Kebun.gd` |
| Rumah mandor: dunia, mandor, benda, cerita | `Script/jelajah/` |
| Adegan di balik menu | `Script/LatarMenu.gd` |
| Pergantian layar | `Script/Transisi.gd` |
| Sumber model Blender, huruf, dan ikon | `art_src/` (tidak dibaca Godot karena ada `.gdignore`) |

## Cara mengerjakan

**Mengubah model.** Model ditulis sebagai skrip Python supaya semuanya memakai palet dan sayatan yang sama (`art_src/blender/kit.py`). Berkas `.blend` hasilnya juga disimpan di `art_src/blender/blend/`, untuk dilihat atau dijadikan acuan.

```
blender -b --factory-startup --python art_src/blender/makhluk.py -- --only=harimau
```

| Skrip | Isinya |
|---|---|
| `palm.py`, `buah.py` | Pohon sawit dan tandan |
| `alat.py` | Egrek, tojok, ketapel, batu |
| `truk.py` | Truk, sopir, muatan |
| `makhluk.py` | Penghuni kebun, babi berjanggut, harimau, kobra |
| `kebun.py` | Pondok, jembatan, papan, pagar, semak, rumput |
| `rumah.py` | Pintu, jendela, peti, dan lampu rumah mandor |
| `perabot.py` | Perabot dan barang di semua bangunan, juga mesin pabrik, menara air, dan jebakan |
| `halaman.py` | Gardu, genset, ranjang barak, loker, pagar halaman, dan yang ditinggalkan mandor di gardu |
| `mandor.py` | Mandor, lentera, kunci, sandal, dan semua geraknya |

Bunyi dibuat dengan cara yang sama: `python art_src/bunyi.py` untuk kebun dan `python art_src/bunyi_rumah.py` untuk rumah.

Untuk model yang benar-benar baru, jalankan `python art_src/pasang_impor.py` sekali supaya bahannya tersambung ke `Art/bahan/`.

**Mengubah huruf.** Bentuk huruf ada di `art_src/huruf/tebal.py` dan `teks.py`. Jalankan `python art_src/huruf/buat.py`.

**Mengubah ikon.** `python art_src/ikon.py icon.svg`. Gambar pembuka `Art/pembuka.png` adalah ikon yang sama pada 512 piksel.

**Mengubah gambar pilih level.** Potret levelnya pada 1920×1080, lalu `python art_src/cetakan_level.py <folder potret> Art/cetakan`. Nama berkas dan potongannya tertulis di awal skrip.

## Jebakan

- Godot memutuskan impor ulang hanya dari teks `.gltf`. Kalau yang berubah cuma `.bin`, perubahannya tidak muncul. `kit.py` sudah menulis sidik jari `.bin` ke dalam `.gltf`, jadi selalu ekspor lewat `export()`.
- Di berkas `.tscn`, baris `script = ...` harus di atas nilai ekspornya. Kalau tidak, nilainya diabaikan tanpa pesan.
- Renderer yang dipakai adalah GL Compatibility. Warna dihitung langsung dalam sRGB, dan `varying` hanya boleh diisi di dalam `vertex()` atau `fragment()`.
- Kabut Godot dimatikan. Shader cukil punya kabut berlapis sendiri (`ck_haze`, `ck_haze_range`).

## Yang ikut berubah saat dimainkan

- Ada sekitar 1.000 batang sawit tambahan yang bisa ditabrak dan menghalangi pandangan musuh. Yang bisa dipanen tetap yang batangnya bercincin cat putih.
- Penghuni kebun menyusuri batang kalau menabraknya, dan tidak lagi "melihat" pemain yang sudah tertangkap.
- Peringatan ular dan kabar sopir kabur sekarang benar-benar muncul di layar. Dulu pesannya tidak pernah sampai.
- Di level 4 hanya satu dari tiga satwa yang harimau. Dua lainnya babi.
- Sungai memperlambat pemain di sepanjang alirannya.
- "Kembali ke awal" di Pengaturan ikut mengembalikan tombol kontrol.

## Acuan

- Cukil kayu: [Jurnal Brikolase, ISI Surakarta](https://jurnal.isi-ska.ac.id/index.php/brikolase/article/view/4354), [jurnal Insight, UNM](https://ojs.unm.ac.id/insight/article/view/81176), [woodcut di The Met](https://www.metmuseum.org/essays/the-printed-image-in-the-west-woodcut)
- Bentuk sawit: [arsitektur pohon sawit, OCL](https://www.ocl-journal.org/articles/ocl/full_html/2014/04/ocl140009/ocl140009.html), [alat egrek, IPB](https://repository.ipb.ac.id/handle/123456789/160455)
- Sayatan yang menempel di permukaan: [Dither3D, runevision](https://runevision.com/tech/dither3d), [catatan Aras Pranckevičius](https://aras-p.info/blog/2025/02/09/Surface-Stable-Fractal-Dither-on-Playdate/)
- Cahaya di game horor: [Bloody Disgusting](https://bloody-disgusting.com/news/3227846/horror-declassified-a-look-at-lighting-in-horror-games/)
- Shader Godot 4.6: [spatial](https://docs.godotengine.org/en/4.6/tutorials/shaders/shader_reference/spatial_shader.html), [sky](https://docs.godotengine.org/en/4.6/tutorials/shaders/shader_reference/sky_shader.html), [perbandingan renderer](https://docs.godotengine.org/en/4.6/tutorials/rendering/renderers.html)
