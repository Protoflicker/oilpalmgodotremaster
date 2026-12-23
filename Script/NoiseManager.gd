extends Node
## NoiseManager (Autoload)
## Semua bunyi yang bisa didengar musuh lewat sini: langkah, tandan yang jatuh, batu, muatan.
## Penghuni kebun, babi hutan, dan orang di pondok mendengarkan sinyalnya.

## position  : titik sumber suara di dunia
## loudness  : seberapa jauh terdengar, dalam meter
signal noise_emitted(position: Vector3, loudness: float)

const LOUDNESS_CROUCH_STEP: float = 1.5
const LOUDNESS_WALK_STEP: float = 6.0
const LOUDNESS_RUN_STEP: float = 15.0
const LOUDNESS_WADE: float = 14.0         # mengarungi sungai
const LOUDNESS_HARVEST: float = 11.0      # egrek menyentak tangkai
const LOUDNESS_FRUIT_LAND: float = 13.0   # tandan menghantam tanah
const LOUDNESS_LOAD: float = 9.0          # tandan dilempar ke bak truk
const LOUDNESS_STONE: float = 24.0        # batu dekoy mendarat

## Hujan deras meredam semuanya. 1 = malam biasa.
var redam: float = 1.0

# Jenis bunyi terakhir: "langkah", "lari", "air", "panen", "muat", "batu". Dipakai layar kalah untuk
# menceritakan apa yang memancing si penangkap.
var last_noise_kind: String = ""

# Untuk meter noise di HUD: nilai 0..1 yang meluruh seiring waktu.
var current_noise_level: float = 0.0
const NOISE_METER_DECAY: float = 1.2   # per detik
const NOISE_METER_REFERENCE: float = LOUDNESS_RUN_STEP

func _process(delta: float) -> void:
	if current_noise_level > 0.0:
		current_noise_level = maxf(0.0, current_noise_level - NOISE_METER_DECAY * delta)

## Pancarkan kebisingan ke seluruh pendengar.
func emit_noise(position: Vector3, loudness: float, jenis: String = "") -> void:
	loudness *= redam
	if loudness <= 0.0:
		return
	last_noise_kind = jenis
	current_noise_level = maxf(current_noise_level, clampf(loudness / NOISE_METER_REFERENCE, 0.0, 1.0))
	noise_emitted.emit(position, loudness)

## Level noise saat ini untuk HUD (0..1).
func get_noise_level() -> float:
	return current_noise_level
