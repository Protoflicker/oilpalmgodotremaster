class_name LampuMinyak
extends LampuRumah
## Lampu minyak di kamar barak. Tidak perlu genset. Mandor menyalakan keempat belasnya setiap awal
## malam, jadi dari jalan baraknya kelihatan seperti masih dihuni. Pemain boleh meniupnya: Mandor
## melihat jendela yang gelap dan datang menyalakannya lagi.

const LAPIS_BARAK := 16                # cahayanya hanya mengenai isi kamar, tidak menembus ke luar

var _pakai: Perangkat = null


## Supaya n ikut terkena cahaya lampu kamar barak.
static func sinari(n: Node) -> void:
	for g in ([n] if n is GeometryInstance3D else []) + n.find_children("*", "GeometryInstance3D", true, false):
		(g as GeometryInstance3D).layers |= LAPIS_BARAK


static func pasang(induk: Node3D, letak: Vector3, nama: String) -> LampuMinyak:
	var l := LampuMinyak.new()
	l.name = "Lampu_" + nama
	l.ruang = nama
	l.berbayang = false
	l.jangkau = 3.7
	l.tenaga = 1.5
	l.add_child(Aset.buat("Lentera", true))
	l.cahaya = OmniLight3D.new()
	l.cahaya.light_color = HANGAT
	l.cahaya.position = Vector3(0, 0.34, 0)
	l.cahaya.light_cull_mask = LAPIS_BARAK
	l.cahaya.distance_fade_enabled = true
	l.cahaya.distance_fade_begin = 13.0
	l.cahaya.distance_fade_length = 4.0
	l.add_child(l.cahaya)
	l._sinar = Cukil.sinar(HANGAT, 0.42)
	l._sinar.position = Vector3(0, 0.17, 0)
	l.add_child(l._sinar)
	induk.add_child(l)
	l.position = letak
	l._pakai = Perangkat.baru(l, Vector3(0, 0.18, 0), func(_p: PemainJelajah) -> String: return Cerita.t("lampu_tiup" if l.nyala else "lampu_sulut"),
		func(_p: PemainJelajah) -> void: l._oleh_pemain(), func(_p: PemainJelajah) -> float: return 0.0 if l.nyala else 0.7)
	return l


func _oleh_pemain() -> void:
	atur(not nyala)
	Bunyi.di(global_position, "tiup" if not nyala else "korek", -8.0, 12.0)
	Jelajah.ini.lampu_barak(self)


func atur_listrik(_ada: bool) -> void:
	pass


## Apinya bergoyang; tidak pernah berkedip seperti bohlam.
func _process(delta: float) -> void:
	_waktu += delta
	var k := 0.93 + 0.07 * sin(_waktu * 7.3 + position.x) * sin(_waktu * 3.1 + position.z)
	if _kedip > 0.0:
		_kedip -= delta
		k *= 1.0 - _kedip * 2.0
	cahaya.light_energy = tenaga * k
	(_sinar.material_override as ShaderMaterial).set_shader_parameter("isi", k)
