# Arah seni Plantation

Game ini digambar sebagai cukil warna: satu papan kayu dicetak berkali-kali, dan tiap cetakan menambah satu warna rata. Yang terlihat terutama bidang-bidang tenang. Bekas pahatnya muncul di tempat terang bertemu gelap, lalu hilang bersama jarak.

Dokumen ini untuk siapa pun yang mau menambah model atau layar tanpa merusak gayanya. Isi permainannya ada di [RUMAH_MANDOR.md](RUMAH_MANDOR.md).

## Aturan gambar

1. **Enak dilihat lama-lama.** Tidak ada hitam pekat; bagian yang paling gelap adalah biru tua. Yang boleh terang cuma lampu, jendela, dan bulan.
2. **Bidang dulu, garis belakangan.** Tiap permukaan punya tiga atau empat warna rata. Sayatan cuma ada di peralihan terang ke gelap, terlihat penuh sampai tujuh meter dan hilang sesudah dua puluh enam meter. Di kedua ujung peralihan sayatannya memudar, supaya dinding yang redup tetap rata. Bidang yang diterangi matahari atau bulan sama rata dicetak polos, sayatannya tinggal di tepi bayangan.
3. **Garis mengikuti bentuk.** Tiap muka model menyimpan arah sayatannya di UV1. Batang disayat melingkar, pelepah searah daun, papan searah seratnya.
4. **Satu jam, satu cetakan.** Semua warna ada di `Script/Cukil.gd`, di kamus `WAKTU`. Jangan menentukan warna langit, kabut, atau tinta di tempat lain.
5. **Bentuk bersudut.** Model dibuat dari bidang datar yang kelihatan dipotong tangan. Jangan memakai tekstur foto, gradasi, atau kilau.
6. **Lampu berlingkar kecil.** Pakai `Cukil.sinar()`. Jendela yang terang harus terbaca dari jalan, karena dari sana pemain menebak Kardi sedang di mana.
7. **Takut itu pelan.** Tepi layar meredup kalau Kardi mendekat, dan memerah sedikit selama ia mengejar.

## Jam dan warnanya

| Kunci di `Cukil.gd` | Dipakai | Suasana |
|---|---|---|
| `menu` | Menu utama | Sesudah gelap, bulan besar di ujung jalan |
| `petang` | Awal tiap malam | Matahari baru tenggelam di balik pabrik |
| `rumah` | Sisa malamnya | Biru; jendela adalah warna hangatnya |
| `hujan` | Tiap malam keempat, dan Oktober 1998 | Abu kebiruan, bulannya tertutup |
| `dini_hari` | Akhir malam terakhir | Sebelum matahari terbit |
| `pagi` | Juli 1997, dan pagi 17 Agustus 2009 | Cerah, matahari rendah di timur |
| `pesta` | Sore 17 Agustus, 1998 dan 2009 | Keemasan, bayangan panjang |
| `giliran` | Pabrik, 18 Agustus 1998 | Tungku dan lampu kerja |

Peralihan dari petang ke malam diatur `Cukil.MALAM`.

**Di dalam rumah.** Cahaya langit tidak sampai ke sana, jadi benda di dalam memakai bahan `cukil_dalam` dan kelihatan kalau ada lampu, senter, atau bulan dari jendela. Tiap ruangan punya cat sendiri di `GAYA` (`Script/jelajah/Tukang.gd`): papan bawah berwarna tua, dinding atas pucat, supaya pemain tahu ia di ruang mana sebelum melihat perabotnya.

## Orang

Semua orang selain Kardi dibuat dari satu berkas, `Orang.gltf`. Rangka dan geraknya sama; kepala, kulit, dan pakaiannya ditampakkan menurut daftar di `Tokoh.gd`. Kardi punya model sendiri karena geraknya jauh lebih banyak.

Gerakannya kecil dan punya alasan: mengipas, menyeka dahi, membetulkan sarung. Orang yang sedang bicara menoleh ke lawan bicaranya.

## Antarmuka

Ada dua bahan, papan tinta dan kertas. Papan gelap dipakai untuk hal yang bergerak dan mendesak: tujuan, bunyi, ajakan tombol, pilihan jawaban. Kertas dipakai untuk yang dibaca: surat, percakapan, tas, pengaturan.

- Huruf judul `CukilTebal`, huruf baca `CukilTeks`. Keduanya dibuat untuk game ini.
- Tombol menu cuma teks. Waktu dipilih, sepotong papan muncul di belakangnya.
- Merah berarti bahaya atau stempel. Kuning berarti ada yang curiga.
- Bunyi pemain digambar sebagai jejak seismograf. Mata topeng terbuka mengikuti seberapa jelas pemain terlihat.
- Bentuk UI digambar lewat `Script/Cetak.gd`. Pakai fungsi di sana, jangan menggambar kotak polos.
- Layarnya kosong kalau tidak ada yang perlu disampaikan.

## Letak berkas

| Yang dicari | Tempatnya |
|---|---|
| Shader | `Art/*.gdshader`, dasarnya di `cukil_dasar.gdshaderinc` dan `cukil_core.gdshaderinc` |
| Bahan yang dipakai semua model | `Art/bahan/` |
| Huruf jadi, tema UI | `Art/huruf/`, `Art/tema.tres` |
| Komponen HUD dan menu | `Script/ui/` |
| Bentuk tanah | `Script/jelajah/Medan.gd` |
| Penata kebun: barisan sawit, parit, rumput, pagar | `Script/Kebun.gd` |
| Adegan di balik menu | `Script/LatarMenu.gd` |
| Pergantian layar | `Script/Transisi.gd` |
| Sumber model Blender, huruf, ikon, dan bunyi | `art_src/` (tidak dibaca Godot karena ada `.gdignore`) |

## Cara mengerjakan

**Mengubah model.** Model ditulis sebagai skrip Python supaya semuanya memakai palet dan sayatan yang sama (`art_src/blender/kit.py`). Berkas `.blend` hasilnya disimpan di `art_src/blender/blend/` untuk dilihat atau dijadikan acuan.

```
blender -b --factory-startup --python art_src/blender/perabot.py -- --only=Guci
```

| Skrip | Isinya |
|---|---|
| `palm.py` | Sawit yang berbaris di kebun, dekat dan jauh |
| `kebun.py` | Semak, pakis, rumput, papan blok, portal, pagar |
| `tempat.py` | Gapura, halte, bus, mobil dinas, panggung, beringin, rel lori, alat berat |
| `rumah.py` | Pintu, jendela, peti, dan lampu |
| `perabot.py` | Perabot dan barang di semua bangunan, mesin pabrik, menara air, jebakan |
| `kamar.py` | Barang empat belas kamar barak, bingkisan, HP, bedug |
| `halaman.py` | Gardu, genset, ranjang barak, loker, dan yang ditinggalkan Kardi di gardu |
| `mandor.py`, `orang.py` | Kardi, semua orang lain, dan geraknya |
| `alat.py` | Egrek, tojok, ketapel, batu |
| `truk.py` | Roda, kabin, dan bak truk yang dipakai `tempat.py` |

Untuk model yang baru, jalankan `python art_src/pasang_impor.py` sekali supaya bahannya tersambung ke `Art/bahan/`.

**Mengubah bunyi.** `python art_src/bunyi.py` untuk langkah, semak, dan kunci; `python art_src/bunyi_rumah.py` untuk sisanya.

**Mengubah huruf.** Bentuk huruf ada di `art_src/huruf/tebal.py` dan `teks.py`. Jalankan `python art_src/huruf/buat.py`.

**Mengubah ikon.** `python art_src/ikon.py icon.svg`. Gambar pembuka `Art/pembuka.png` adalah ikon yang sama pada 512 piksel.

## Jebakan

- Godot memutuskan impor ulang dari teks `.gltf`. Kalau yang berubah cuma `.bin`, perubahannya tidak muncul. `kit.py` menulis sidik jari `.bin` ke dalam `.gltf`, jadi selalu ekspor lewat `export()`.
- Di berkas `.tscn`, baris `script = ...` harus di atas nilai ekspornya. Kalau tidak, nilainya diabaikan tanpa pesan.
- Renderer yang dipakai adalah GL Compatibility: paling banyak delapan lampu untuk satu mesh, dan warna dihitung langsung dalam sRGB. `varying` diisi di dalam `vertex()` atau `fragment()`.
- Kabut Godot dimatikan. Shader cukil punya kabut sendiri (`ck_haze`, `ck_haze_range`), termasuk kabut lembah (`ck_valley`).

## Acuan

- Cukil kayu: [Jurnal Brikolase, ISI Surakarta](https://jurnal.isi-ska.ac.id/index.php/brikolase/article/view/4354), [jurnal Insight, UNM](https://ojs.unm.ac.id/insight/article/view/81176), [woodcut di The Met](https://www.metmuseum.org/essays/the-printed-image-in-the-west-woodcut)
- Bentuk sawit: [arsitektur pohon sawit, OCL](https://www.ocl-journal.org/articles/ocl/full_html/2014/04/ocl140009/ocl140009.html), [alat egrek, IPB](https://repository.ipb.ac.id/handle/123456789/160455)
- Sayatan yang menempel di permukaan: [Dither3D, runevision](https://runevision.com/tech/dither3d), [catatan Aras Pranckevičius](https://aras-p.info/blog/2025/02/09/Surface-Stable-Fractal-Dither-on-Playdate/)
- Shader Godot 4.6: [spatial](https://docs.godotengine.org/en/4.6/tutorials/shaders/shader_reference/spatial_shader.html), [sky](https://docs.godotengine.org/en/4.6/tutorials/shaders/shader_reference/sky_shader.html), [perbandingan renderer](https://docs.godotengine.org/en/4.6/tutorials/rendering/renderers.html)
