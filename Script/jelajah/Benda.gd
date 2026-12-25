class_name Benda
extends Node3D
## Sesuatu yang bisa dipakai dengan satu tombol. TanganJelajah mencari yang sedang ditatap, lalu
## menanyakan lima hal di bawah ini. Benda yang bukan turunan kelas ini (peti, misalnya) cukup punya
## fungsi yang sama dan masuk grup "benda".

const LAPIS_DUNIA := 1
const LAPIS_BENDA := 16                # daun pintu dan peti: menahan pemain, tidak menahan Mandor
const LAPIS_KACA := 32                 # kaca jendela: Mandor melihat menembusnya
const LAPIS_PADAT := LAPIS_DUNIA | LAPIS_BENDA | LAPIS_KACA

var titik_lokal := Vector3.ZERO

func _ready() -> void:
	add_to_group("benda")

## Masih ada gunanya untuk ditatap.
func bisa(_p: PemainJelajah) -> bool:
	return true

func titik() -> Vector3:
	return to_global(titik_lokal)

## Kalimat di bawah bidikan. Kosong: tidak ada apa-apa.
func ajakan(_p: PemainJelajah) -> String:
	return ""

## Berapa detik tombolnya ditahan. Nol: cukup ditekan. Negatif: tidak bisa sekarang.
func tahan(_p: PemainJelajah) -> float:
	return 0.0

func pakai(_p: PemainJelajah) -> void:
	pass

## Dipanggil tiap frame selama tombolnya ditahan.
func sedang_ditahan(_delta: float) -> void:
	pass

func jauh() -> float:
	return 2.3

func jari() -> float:
	return 0.16


## Badan padat yang memberi tahu pemiliknya kalau kena batu atau kena lempar.
class Kena extends StaticBody3D:
	signal kena(keras: float)
	func kena_lempar(keras: float) -> void:
		kena.emit(keras)


static func badan_kena(induk: Node3D, ukuran: Vector3, pos: Vector3, lapis: int = LAPIS_BENDA) -> Kena:
	var b := Kena.new()
	b.collision_layer = lapis
	b.collision_mask = 0
	Rakit.badan(b, ukuran, pos)
	induk.add_child(b)
	return b


static func nyalakan_badan(b: CollisionObject3D, hidup: bool) -> void:
	for c in b.get_children():
		if c is CollisionShape3D:
			(c as CollisionShape3D).set_deferred("disabled", not hidup)


## Putaran sebuah bukaan: +z modelnya menghadap ke sisi luar.
static func putaran(d: Dictionary) -> float:
	if d["mx"]:
		return 0.0 if float(d["hadap"]) > 0.0 else PI
	return PI * 0.5 if float(d["hadap"]) > 0.0 else -PI * 0.5


static func letak(d: Dictionary, tambah: float = 0.0) -> Vector3:
	var y: float = float(d["y"]) + tambah
	return Vector3(d["s"], y, d["c"]) if d["mx"] else Vector3(d["c"], y, d["s"])
