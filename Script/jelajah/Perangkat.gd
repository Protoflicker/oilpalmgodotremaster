class_name Perangkat
extends Benda
## Benda yang hanya ada satu: pintu besi, genset, papan yang bisa dicungkil, guci, papan foto, dan
## seterusnya. Sikapnya diberikan sebagai fungsi, supaya tidak perlu satu kelas untuk tiap benda.

var f_ajakan := Callable()             # func(p) -> String
var f_tahan := Callable()              # func(p) -> float
var f_pakai := Callable()              # func(p)
var f_bisa := Callable()               # func(p) -> bool
var j_jari := 0.2
var j_jauh := 2.3
var j_alat := ""                       # alat yang tampak di tangan selama ditahan

static func baru(induk: Node3D, titik_: Vector3, ajak: Callable, pakai_: Callable, tahan_: Callable = Callable(), bisa_: Callable = Callable()) -> Perangkat:
	var p := Perangkat.new()
	p.f_ajakan = ajak
	p.f_pakai = pakai_
	p.f_tahan = tahan_
	p.f_bisa = bisa_
	induk.add_child(p)
	p.position = titik_
	return p

func bisa(p: PemainJelajah) -> bool:
	return not f_bisa.is_valid() or bool(f_bisa.call(p))

func ajakan(p: PemainJelajah) -> String:
	return str(f_ajakan.call(p))

func tahan(p: PemainJelajah) -> float:
	return float(f_tahan.call(p)) if f_tahan.is_valid() else 0.0

func pakai(p: PemainJelajah) -> void:
	f_pakai.call(p)

func jari() -> float:
	return j_jari

func jauh() -> float:
	return j_jauh
