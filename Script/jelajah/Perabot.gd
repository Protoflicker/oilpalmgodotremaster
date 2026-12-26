class_name Perabot
extends RefCounted
## Apa yang berdiri di mana. Satu baris satu benda: [model, x, z, putaran (derajat), opsi].
## Koordinatnya milik bangunannya, y menurut lantai kelompoknya. Opsi:
##   jenis     "padat" (biasa), "hias" (tanpa tabrakan), "angkat" (bisa dibawa dan dilempar),
##             "sembunyi" (bisa dimasuki), "kertas", "milik", "alat" (diambil; isi = namanya)
##   y         tinggi di atas lantai
##   th        hanya di tahun itu: 2009, atau 1998 (kenangan)
##   tinggi    tinggi tabrakan kalau modelnya lebih tinggi dari badannya

const H := "hias"


static func rumah() -> Dictionary:
	var tamu := [
		["Karpet", -4.9, 2.9, 0, {"jenis": H}], ["Meja_Tamu", -4.9, 2.9, 0, {"tinggi": 0.42}], ["Kursi_Rotan", -6.5, 2.9, 90], ["Kursi_Rotan", -4.9, 4.55, 180],
		["Jam_Berdiri", -3.7, 0.3, 0, {"nama": "jam"}], ["Guci", -7.0, 0.55, 0, {"jenis": "guci"}], ["Rak_Buku", -7.22, 4.5, 90],
		["Foto_Regu", -5.6, 0.1, 0, {"jenis": "foto_regu", "y": 1.65}], ["Peti", -2.75, 0.5, 12, {"jenis": "angkat"}],
	]
	var kerja := [
		["Meja_Kerja", -4.9, -4.98, 0], ["Mesin_Tik", -4.9, -4.95, 0, {"jenis": H, "y": 0.76, "nama": "mesin_tik"}], ["Kursi", -4.9, -4.25, 180, {"jenis": H}], ["Rak_Buku", -7.22, -1.0, 90], ["Rak_Buku", -5.2, -0.27, 180],
		["Buku", -7.2, -4.6, 20, {"jenis": "milik", "isi": "usman", "y": 0.0}], ["Kertas", -4.62, -4.72, 14, {"jenis": "kertas", "isi": "daftar_anak", "y": 0.77}],
		["Kunci_Kecil", -5.5, -4.8, 60, {"jenis": "alat", "isi": "kunci_surat", "y": 0.77}], ["Resi", -5.35, -5.05, 8, {"jenis": "kertas", "isi": "resi", "y": 0.77}],
		["Telepon_Engkol", -4.35, -5.12, -14, {"jenis": "telepon", "isi": "kerja", "y": 0.76}],
		["Papan_Gambar", -7.41, -2.8, 90, {"jenis": H, "y": 1.45}], ["Kardus", -3.0, -5.0, 10, {"jenis": "angkat"}],
	]
	var mandi := [["Bak_Mandi", -1.45, -4.85, 0], ["Ember", -0.25, -5.0, 30, {"jenis": "angkat"}]]
	var gudang_dapur := [
		["Rak_Dapur", 0.69, -3.45, 90], ["Karung", 1.25, -2.98, 0, {"tinggi": 0.24}], ["Botol", 0.75, -4.9, 0, {"jenis": "angkat"}], ["Botol", 0.75, -4.7, 0, {"jenis": "angkat"}],
	]
	var dapur := [
		["Kompor", 6.35, -5.08, 0], ["Panci", 6.1, -5.08, 0, {"jenis": "angkat", "y": 0.79}], ["Meja_Dapur", 3.3, -5.08, 0, {"tinggi": 0.86}], ["Rak_Dapur", 7.2, -1.9, -90],
		["Kertas", 2.31, -2.95, 90, {"jenis": "kertas", "isi": "jadwal", "tegak": true, "y": 1.5}], ["Ember", 5.3, -5.1, 0, {"jenis": "angkat"}], ["Panci", 3.6, -5.05, 40, {"jenis": "angkat", "y": 0.86}],
		["Peti", 3.0, -1.55, 5, {"jenis": "angkat"}],
	]
	var makan := [["Meja_Makan", 4.9, 2.55, 90]]
	for i in 7:
		var z := 0.95 + i * 0.535
		for s: float in [-1.0, 1.0]:
			makan.append(["Piring_Set", 4.9 + s * 0.31, z, 90.0 * s, {"jenis": H, "y": 0.76}])
			makan.append(["Kursi", 4.9 + s * 0.78, z, -90.0 * s, {"jenis": "angkat"}])
	makan.append_array([["Kursi", 4.9, 0.15, 0, {"jenis": H}], ["Piring_Set", 4.9, 0.77, 0, {"jenis": H, "y": 0.76}], ["Lemari", 7.12, 4.75, -90, {"jenis": "sembunyi"}],
		["Papan_Nama", 7.38, 0.6, -90, {"jenis": H, "y": 1.6}]])
	var aula := [
		["Karpet", -0.5, 3.4, 90, {"jenis": H}], ["Meja_Timbang", -1.75, 1.3, 90], ["Foto_Anak", -2.09, 1.3, 90, {"jenis": "kertas", "isi": "foto_anak", "y": 1.6}],
		["Pelita", -1.75, 1.0, 0, {"jenis": H, "y": 0.76}], ["Sepatu", 1.75, 5.1, 150, {"jenis": H}],
	]
	var atas := [["Kursi_Rotan", -1.6, 0.6, 90], ["Meja_Timbang", -1.75, 4.6, 90], ["Guci", -1.75, 4.75, 0, {"jenis": "angkat", "y": 0.76}], ["Kardus", -1.75, -0.35, 8, {"jenis": "angkat"}]]
	var tidur := [
		["Ranjang", 6.72, -0.02, 0, {"tinggi": 0.55, "bawah": true}], ["Kursi", 5.75, -0.75, 0, {"jenis": H}], ["Lemari", 3.55, 5.02, 180, {"jenis": "sembunyi"}], ["Rak_Buku", 7.22, 3.6, -90],
		["Kursi_Goyang", 5.9, 4.3, 200, {"jenis": "padat"}], ["Buku_Terbuka", 5.75, -0.72, 0, {"jenis": "kertas", "isi": "buku_harian", "y": 0.46}], ["Karpet", 4.7, 1.6, 0, {"jenis": H}],
		["Foto_Kecil", 7.38, 0.6, -90, {"jenis": H, "y": 1.6}], ["Peti", 2.75, 2.2, 0, {"jenis": "angkat"}],
	]
	var kosong := [
		["Ranjang", 2.86, -4.42, 0, {"tinggi": 0.55, "bawah": true}], ["Lemari", 6.8, -5.12, 0, {"jenis": "sembunyi"}], ["Karpet", 4.8, -3.3, 0, {"jenis": H}],
		["Meja_Timbang", 5.9, -1.58, 180], ["Cermin", 5.9, -1.26, 180, {"jenis": H, "y": 1.5}], ["Kursi", 5.9, -2.2, 0, {"jenis": "angkat"}],
		["Kotak_Surat", 5.6, -1.52, 172, {"jenis": "kertas", "isi": "surat_endang", "y": 0.76}], ["Foto_Kecil", 6.25, -1.5, 160, {"jenis": H, "y": 0.77}],
		["Baju_Batik", 4.7, -1.29, 180, {"jenis": H, "y": 1.95}],
	]
	# bingkisan yang tidak pernah dikirim: sepuluh untuk pemain di dua meja, sisanya untuk anak-anak lain
	var barang := [["Lemari", -5.0, -0.42, 180, {"jenis": "sembunyi"}], ["Meja_Timbang", -6.75, -5.12, 0], ["Meja_Timbang", -3.25, -5.12, 0]]
	for i in 10:
		barang.append(["Bingkisan_" + "ABC"[(i * 2) % 3], (-7.12 if i < 5 else -3.62) + (i % 5) * 0.19 + 0.10 * (i % 2), -5.24 + 0.27 * (i % 2), 12.0 * sin(i * 2.3), {"jenis": "hadiah", "isi": "h_%d" % (1999 + i), "y": 0.76}])
	for i in 46:
		var tumpuk := i / 3
		var bx := -7.05 + (tumpuk % 4) * 0.5 if tumpuk < 8 else -3.95 + (tumpuk % 4) * 0.46
		var bz := (-1.75 + 0.55 * (tumpuk / 4)) if tumpuk < 8 else (-0.92 + 0.42 * ((tumpuk - 8) / 4))
		barang.append(["Bingkisan_" + "BAC"[i % 3], bx + 0.03 * sin(i * 5.1), bz + 0.03 * cos(i * 3.7), 14.0 * sin(i * 1.7), {"jenis": H, "y": [0.0, 0.25, 0.38][i % 3]}])
	barang.append_array([["Bingkisan_B", -6.3, -2.15, 12, {"jenis": "hadiah_orang", "y": 0.0}], ["Kardus", -2.75, -3.6, 0, {"jenis": "angkat"}], ["Peti", -2.85, -2.7, 0, {"jenis": "angkat"}]])
	var surat := [
		["Meja_Kerja", -4.9, 5.05, 180], ["Mesin_Tik", -5.35, 5.05, 180, {"jenis": H, "y": 0.76}], ["Kursi", -5.35, 4.3, 0, {"jenis": H}], ["Papan_Gambar", -7.41, 2.6, 90, {"jenis": H, "y": 1.5}],
		["Papan_Gambar", -4.9, 0.09, 0, {"jenis": H, "y": 1.5}], ["Kertas", -4.5, 5.0, 170, {"jenis": "kertas", "isi": "contoh_tulisan", "y": 0.77}], ["Rak_Buku", -2.5, 0.9, -90],
		["Kertas", -5.35, 5.13, 180, {"jenis": "kertas", "isi": "ketikan", "tegak": true, "y": 1.02, "nama": "ketikan"}], ["Lemari", -6.85, 0.42, 0, {"jenis": "sembunyi"}],
		["Meja_Timbang", -3.65, 0.42, 0], ["Kotak_Surat", -4.02, 0.42, 5, {"jenis": H, "y": 0.76}], ["Kotak_Surat", -4.02, 0.42, -4, {"jenis": H, "y": 0.96}],
		["Kotak_Surat", -3.58, 0.46, 0, {"jenis": "kertas", "isi": "kotak_sarman", "y": 0.76, "nama": "kotak_sarman"}], ["Kotak_Surat", -3.18, 0.42, -8, {"jenis": H, "y": 0.76}],
	]
	for i in 14:
		surat.append(["Amplop", -6.05 + (i % 7) * 0.33 if i < 7 else -3.95 + (i % 7) * 0.0, 5.18 if i < 7 else 4.86 - 0.0, 180, {"jenis": H, "y": 0.765 + 0.012 * maxi(i - 7, 0)}])
	for i in 5:
		surat.append(["Kertas", -7.36, 1.9 + i * 0.34, 90, {"jenis": H, "tegak": true, "y": 1.5 + 0.16 * (i % 2)}])
		surat.append(["Kertas", -5.6 + i * 0.36, 0.13, 0, {"jenis": H, "tegak": true, "y": 1.5 + 0.16 * (i % 2)}])
	var gudang_atas := [["Rak_Dapur", 1.95, -4.5, -90], ["Kardus", -1.7, -5.0, 14, {"jenis": "angkat"}], ["Peti", -1.75, -3.2, 0, {"jenis": "angkat"}]]
	var loteng := [
		["Koper", -5.2, 2.7, 160, {"jenis": H}], ["Kardus", -4.6, 2.8, 20, {"jenis": "angkat"}], ["Kardus", 5.6, -2.7, 40, {"jenis": "angkat"}], ["Peti", 4.4, 2.6, 10, {"jenis": "angkat"}],
		["Lentera", 3.4, 2.7, 0, {"jenis": H}], ["Guci", 6.6, 1.5, 0, {"jenis": "angkat"}], ["Kursi", -6.4, -1.2, 60, {"jenis": "angkat"}],
		["Papan_Nama", -3.2, 2.9, 170, {"jenis": H, "y": 0.1}],
	]
	var bawah := [["Meja_Kerja", -2.7, 0.0, 0], ["Kursi", -2.7, 0.72, 180, {"jenis": H}], ["Buku_Terbuka", -2.95, 0.0, 0, {"jenis": "kertas", "isi": "buku_besar", "y": 0.77}], ["Kertas", -2.42, 0.06, -12, {"jenis": "kertas", "isi": "surat_perusahaan", "y": 0.77}], ["Lentera", -2.15, -0.02, 0, {"jenis": "lilin", "y": 0.76}],
		["Karpet", -2.7, 2.6, 0, {"jenis": H}], ["Kursi", -2.7, 4.6, 180, {"jenis": H}]]
	for i in 14:
		# tujuh foto di dinding barat, tujuh di selatan: di bawah tiap foto sekotak surat dan sebatang lilin
		var barat := i < 7
		var s := (0.55 + i * 0.68) if barat else (-5.7 + (i - 7) * 0.86)
		var px := -6.40 if barat else s
		var pz := s if barat else 5.30
		var putar := 90 if barat else 180
		bawah.append(["Foto_Kecil", px, pz, putar, {"jenis": H, "y": 1.55}])
		bawah.append(["Papan_Nama", px, pz, putar, {"jenis": H, "y": 1.26, "kecil": 0.62}])
		bawah.append(["Kotak_Surat", px + (0.22 if barat else -0.12), pz - (0.0 if barat else 0.22), putar, {"jenis": "balasan", "isi": Cerita.ORANG[i], "y": 0.86}])
		bawah.append(["Pelita", px + (0.24 if barat else 0.2), pz + (0.24 if barat else -0.24), 0, {"jenis": "lilin", "y": 0.86}])
	var beranda := [["Kursi_Goyang", -4.6, 6.6, 20, {"jenis": "hias", "nama": "kursi_goyang"}], ["Peti", -5.5, 6.2, 0, {"jenis": "hias"}], ["Radio", -5.5, 6.2, 20, {"jenis": "milik", "isi": "giran", "y": 0.6, "nama": "radio"}],
		["Ember", 5.2, 6.0, 0, {"jenis": "angkat"}], ["Peti", 6.6, 6.2, 8, {"jenis": "angkat"}], ["Sandal", 1.0, 5.95, 30, {"jenis": "milik", "isi": "bakri", "y": 0.0}]]
	return {
		Denah.L1: tamu + kerja + mandi + gudang_dapur + dapur + makan + aula + beranda,
		Denah.L2: atas + tidur + kosong + barang + surat + gudang_atas + [["Ember", 5.6, 6.6, 0, {"jenis": "angkat"}]],
		Denah.L3: loteng,
		Denah.L0: bawah,
		0.0: [["Drum", -10.6, 5.9, 0], ["Kayu_Bakar", -7.95, 3.0, 90], ["Kayu_Bakar", -7.95, 5.3, 90], ["Peti", -9.2, 2.1, 0, {"jenis": "angkat"}], ["Peti", 9.3, 1.0, 20, {"jenis": "angkat"}],
			["Kandang_Ayam", 13.0, 7.0, -90, {"jenis": "kandang"}], ["Sumur", 10.5, -8.5, 0, {"tinggi": 0.8}], ["Jemuran", 13.5, 0.5, 90, {"jenis": H}], ["Botol", -5.4, -3.2, 0, {"jenis": "angkat"}],
			["Kertas", 3.4, 2.2, 40, {"jenis": "kertas", "isi": "draf", "y": 0.0}]],
	}


## Kamar-kamar barak, menurut Denah.KAMAR. Letaknya dihitung dari sudut dinding belakang sebelah
## barat: x menyusur dinding belakang, z ke arah pintunya. Pintunya di x 0.75, jendelanya di x 2.05.
const ISI_KAMAR := {
	"giran": [["Kaset", 0.35, 0.45, 80, {"y": 0.6}], ["Peti", 0.4, 0.42, 0], ["Botol", 0.2, 1.3, 0, {"jenis": "angkat"}], ["Botol", 0.32, 1.42, 0, {"jenis": "angkat"}], ["Kursi", 1.3, 0.5, 20, {"jenis": "angkat"}]],
	"bakri": [["Sajadah", 0.95, 1.05, 12], ["Peti", 0.4, 0.42, 4], ["Pipa", 0.2, 1.9, 0, {"y": 0.05, "kecil": 0.5}], ["Buku", 0.4, 0.42, 30, {"y": 0.6}]],
	"ngatijo": [["Peti", 0.42, 0.5, 0], ["Kompor_Minyak", 0.42, 0.5, 0, {"y": 0.6}], ["Panci", 0.42, 1.0, 0, {"jenis": "angkat"}], ["Kursi", 1.2, 0.55, 150, {"jenis": "angkat"}], ["Kursi", 0.5, 1.6, 70, {"jenis": "angkat"}]],
	"dulah": [["Truk_Mainan", 0.32, 0.4, 20], ["Truk_Mainan", 0.62, 0.36, -14], ["Peti", 0.4, 1.0, 0, {"jenis": "angkat"}], ["Sepatu", 1.4, 2.62, 200, {"jenis": "milik", "isi": "dulah"}]],
	"sarman": [["Peti", 0.42, 0.5, 0], ["Raut_Bambu", 0.9, 1.1, 24], ["Layangan", 1.18, 0.1, 0, {"jenis": "milik", "isi": "sarman", "y": 1.5}], ["Kertas", 0.42, 0.5, 14, {"jenis": "kertas", "isi": "surat_asli", "y": 0.61}],
		["Kursi", 1.3, 0.45, 160, {"jenis": "angkat"}]],
	"parlin": [["Peti", 0.42, 0.46, 0], ["Sepatu_Merah", 0.42, 0.46, 12, {"jenis": "milik", "isi": "parlin", "y": 0.6}], ["Tas", 0.35, 1.25, 80]],
	"usman": [["Kursi", 0.95, 0.75, 180, {"jenis": "angkat"}], ["Peti", 0.95, 0.42, 0], ["Kertas", 0.6, 0.1, 0, {"tegak": true, "y": 1.35}], ["Kertas", 0.9, 0.1, 0, {"tegak": true, "y": 1.42}], ["Kertas", 1.2, 0.1, 0, {"tegak": true, "y": 1.33}],
		["Kertas", 0.1, 0.6, 90, {"tegak": true, "y": 1.38}], ["Buku", 0.95, 0.4, 8, {"y": 0.6}]],
	"marsan": [["Bola", 0.35, 0.4, 0, {"jenis": "angkat"}], ["Peti", 0.42, 1.0, 0], ["Sepatu", 0.42, 1.0, 40, {"y": 0.6}]],
	"tumino": [["Sangkar", 1.0, 0.8, 0, {"y": 1.95}], ["Peti", 0.42, 0.46, 0], ["Botol", 0.42, 0.46, 0, {"jenis": "angkat", "y": 0.6}]],
	"jumadi": [["Cermin", 0.09, 0.75, 90, {"y": 1.5}], ["Peti", 0.42, 0.75, 0], ["Botol", 0.3, 0.6, 0, {"y": 0.6, "kecil": 0.6}], ["Koper", 0.4, 0.2, 0]],
	"rusli": [["Topi_Jaga", 0.42, 0.5, 30, {"y": 0.6}], ["Peti", 0.42, 0.5, 0], ["Kursi", 0.5, 1.25, 80, {"jenis": "angkat"}]],
	"hotman": [["Gitar", 0.3, 0.32, 40], ["Kursi", 1.1, 0.7, 200, {"jenis": "angkat"}], ["Kardus", 0.4, 1.1, 10, {"jenis": "angkat"}]],
	"paimin": [["Koper", 1.42, 2.62, 90, {"jenis": "milik", "isi": "paimin"}], ["Peti", 0.42, 0.46, 0]],
	"sahrul": [["Komik", 0.42, 0.5, 20, {"y": 0.6}], ["Komik", 0.55, 0.38, -30, {"y": 0.6}], ["Peti", 0.42, 0.46, 0], ["Tas", 2.28, 1.4, 200, {"jenis": "milik", "isi": "sahrul", "y": 0.5}]],
}


## Baris perabot kamar ke-n, dipindah ke koordinat barak.
static func kamar(n: int) -> Array:
	var k := Denah.letak_kamar(n)
	var nama: String = Denah.KAMAR[n - 1]
	var isi := [["Ranjang_Barak", 2.28, 1.06, 0, {"jenis": "padat", "tinggi": 0.5, "bawah": n in [1, 3, 5, 8, 10, 12, 14]}], ["Peti", 2.36, 2.6, 0], ["Kalender", 0.09, 1.75, 90, {"y": 1.5}],
		["Baju_Putih" if nama == "jumadi" else ["Baju_Gantung", "Baju_Kerja", "Baju_Batik"][n % 3], 1.62, 0.09, 0, {"y": 1.95}]]
	isi.append_array(ISI_KAMAR[nama])
	var hasil := []
	for b: Array in isi:
		var o: Dictionary = (b[4] as Dictionary).duplicate() if b.size() > 4 else {}
		if not o.has("jenis"):
			o["jenis"] = "padat" if b[0] == "Peti" and not o.has("y") else H
		var z: float = b[2]
		hasil.append([b[0], k.position.x + float(b[1]), z if n <= 7 else -z, float(b[3]) if n <= 7 else 180.0 - float(b[3]), o])
	return hasil


## Letak lampu minyak di kamar ke-n: di atas peti di bawah jendelanya.
static func lampu_kamar(n: int) -> Vector3:
	return Vector3(Denah.letak_kamar(n).position.x + 2.36, Denah.LANTAI_BARAK + 0.6, 2.6 if n <= 7 else -2.6)


static func barak() -> Dictionary:
	var d := []
	for n in range(1, 15):
		d.append_array(kamar(n))
	d.append_array([
		["Loker", 10.15, -2.66, 0], ["Loker", 10.6, -2.66, 0], ["Loker", 11.05, -2.66, 0, {"jenis": "loker"}], ["Loker", 11.5, -2.66, 0, {"jenis": "sembunyi"}], ["Loker", 11.95, -2.66, 0],
		["Rak_Gudang", 11.4, 2.52, 180], ["Tojok", 10.05, 0.4, 0, {"jenis": "alat", "isi": "tojok", "y": 0.9}], ["Peti", 10.3, 1.2, 0, {"jenis": "angkat"}], ["Peti", 12.5, -1.9, 10, {"jenis": "angkat"}],
		["Ember", 10.3, -1.4, 0, {"jenis": "angkat"}], ["Karung", 12.4, 1.5, 80, {"jenis": H}],
		# beranda
		["Kursi", -8.4, 3.75, 170, {"jenis": "angkat"}], ["Peti", -2.0, 3.6, 8], ["Ember", 6.6, -3.7, 0, {"jenis": "angkat"}], ["Drum", 13.9, 3.6, 0], ["Kursi", 7.4, 3.8, 195, {"jenis": "angkat"}],
		["Kertas", -2.0, 3.6, 30, {"jenis": "kertas", "isi": "koran", "y": 0.6}],
	])
	return {Denah.LANTAI_BARAK: d}


static func gudang() -> Dictionary:
	return {0.12: [
		["Rak_Gudang", 2.2, -3.55, 0], ["Rak_Gudang", 5.55, 1.6, -90], ["Palet_Pupuk", -4.2, 1.35, 0], ["Palet_Rendah", -5.2, 2.7, 6], ["Palet_Pupuk", 2.6, 0.3, 90], ["Palet_Rendah", 0.9, -1.2, 0],
		["Peti", -3.0, 2.9, 0, {"jenis": "angkat"}], ["Peti", 4.6, -0.8, 20, {"jenis": "angkat"}], ["Gerobak", 3.9, 3.0, 30], ["Karung", 1.6, 2.9, 10, {"jenis": H}],
		["Egrek", 5.75, -2.3, 0, {"jenis": "alat", "isi": "egrek", "y": 0.1}], ["Drum", -5.5, 3.5, 0],
		["Gunting_Besi", -4.9, -2.6, 25, {"jenis": "alat", "isi": "gunting", "y": 2.61}], ["Foto_Lepas", -5.4, -1.0, 40, {"jenis": "milik", "isi": "jumadi", "y": 2.61}], ["Kardus", -3.6, -3.4, 0, {"jenis": "angkat", "y": 2.61}],
	], 0.0: [["Gerobak", 6.9, 2.0, 100], ["Palet_Rendah", -7.2, -2.0, 90], ["Peti", 7.0, -2.6, 0, {"jenis": "angkat"}]]}


static func pabrik() -> Dictionary:
	return {0.10: [
		["Ketel", -4.0, 0.2, 180, {"th": 2009}], ["Ketel_Utuh", -4.0, 0.2, 180, {"th": 1998, "nama": "ketel"}], ["Tabung_Rebus", -7.7, -4.6, 0], ["Tabung_Rebus", 0.2, -4.7, 0], ["Lori", 1.2, 0.6, 0], ["Rel", 1.2, 0.6, 0, {"jenis": H}], ["Rel", 1.2, 2.6, 0, {"jenis": H}],
		["Rel", 1.2, 4.6, 0, {"jenis": H}], ["Konveyor", 6.0, 1.6, 0], ["Konveyor", 6.0, -0.4, 0], ["Pipa", -4.0, -4.2, 90, {"jenis": H, "y": 0.13}], ["Pipa", -6.6, 3.8, 40, {"jenis": H, "y": 0.13, "nama": "pipa"}],
		["Drum", 8.3, -4.9, 0], ["Drum", 7.6, -5.3, 0], ["Peti", 5.2, -4.8, 0, {"jenis": "angkat"}], ["Rak_Helm", 5.2, -2.4, 0, {"jenis": H, "y": 1.6}],
		["Helm", -5.9, 3.0, 40, {"jenis": "milik", "isi": "marsan", "y": 0.32, "th": 2009}], ["Karung", 3.4, -5.2, 0, {"jenis": H}],
	], 3.0: [
		["Panel_Kontrol", 5.0, -5.6, 0, {"tinggi": 0.98}], ["Meja_Timbang", 8.4, -5.5, 0], ["Kursi", 6.6, -4.6, 200, {"jenis": "angkat"}], ["Jam_Dinding", 6.9, -5.9, 0, {"jenis": "jam_mati", "y": 1.9, "nama": "jam"}],
		["Engkol_Lepas", 8.3, -5.45, 30, {"jenis": "alat", "isi": "engkol", "y": 0.77}], ["Buku_Terbuka", 5.0, -5.55, 0, {"jenis": "kertas", "isi": "log_ketel", "y": 1.0}],
		["Rantang", 8.55, 0.3, 0, {"jenis": "milik", "isi": "ngatijo", "y": 0.0, "th": 2009}], ["Telepon_Engkol", 8.4, -5.42, 0, {"jenis": H, "y": 0.77, "th": 1998, "nama": "telepon"}],
	], 0.0: [["Cerobong", -11.5, -3.0, 0], ["Rel", 1.2, 6.9, 0, {"jenis": H}], ["Rel", 1.2, 8.9, 0, {"jenis": H}], ["Rel", 1.2, 10.9, 0, {"jenis": H}], ["Drum", 10.2, 5.4, 0]]}


static func kantor() -> Dictionary:
	return {0.15: [
		["Meja_Timbang", 0.75, 1.05, 180], ["Kursi", 0.75, 0.35, 0, {"jenis": "angkat"}], ["Rak_Buku", -1.3, -1.45, 0], ["Papan_Kunci", 0.6, -1.61, 0, {"jenis": "papan_kunci", "y": 1.5}],
		["Buku_Terbuka", 0.85, 1.08, 180, {"jenis": "kertas", "isi": "buku_jaga", "y": 0.77}], ["Termos", 0.35, 1.2, 160, {"jenis": "milik", "isi": "rusli", "y": 0.76}],
		["Ketapel", 1.55, -1.1, 30, {"jenis": "alat", "isi": "ketapel", "y": 0.62}], ["Peti", 1.55, -1.1, 0],
		["Kertas", -1.91, 0.3, 90, {"jenis": "kertas", "isi": "daftar_kamar", "tegak": true, "y": 1.5}], ["Telepon_Engkol", 1.2, 1.12, 200, {"jenis": "telepon", "isi": "kantor", "y": 0.76}],
	], 0.0: [["Timbangan", 2.9, 1.6, 0, {"tinggi": 0.2}], ["Drum", -2.7, -0.8, 0], ["Peti", -2.9, 1.2, 8, {"jenis": "angkat"}]]}


static func genset() -> Dictionary:
	return {0.12: [["Drum", 1.25, 1.1, 0], ["Kardus", -1.25, 1.15, 0, {"jenis": "angkat"}], ["Buku", 1.25, 1.1, 30, {"jenis": "milik", "isi": "hotman", "y": 0.9}], ["Kaleng", 0.0, -1.48, 0, {"jenis": H, "y": 2.0}]]}


static func surau() -> Dictionary:
	return {0.55: [
		["Bedug", 1.86, -1.25, 0, {"jenis": "bedug"}], ["Sajadah", -1.35, 0.35, -90, {"jenis": H}], ["Tikar", 0.1, 0.1, 90, {"jenis": H}], ["Peti", -1.85, -1.6, 0], ["Buku", -1.85, -1.6, 20, {"jenis": H, "y": 0.6}],
		["Sandal", 2.2, 1.6, 190, {"jenis": H}],
	]}
