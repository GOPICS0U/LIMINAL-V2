extends Node
## AudioManager — autoload (Singleton)
##
## Version Phase 1 : juste de quoi jouer un son ponctuel positionné dans
## l'espace 3D (ouverture de porte, ramassage d'objet...), sans devoir
## placer un AudioStreamPlayer3D à la main partout dans les scènes.
## L'ambiance, la radio et la VHS seront ajoutées en Phase 3.

const POOL_SIZE := 8

var _pool: Array[AudioStreamPlayer3D] = []
var _next_index := 0

func _ready() -> void:
	for i in POOL_SIZE:
		var player := AudioStreamPlayer3D.new()
		player.name = "SFXPlayer%d" % i
		add_child(player)
		_pool.append(player)

## Joue un son ponctuel à une position donnée. Réutilise un lecteur du pool
## plutôt que d'en créer un nouveau à chaque appel (évite le coût d'instanciation
## répété pendant l'exploration).
func play_sfx_at(stream: AudioStream, world_position: Vector3, volume_db: float = 0.0) -> void:
	if stream == null:
		return
	var player := _pool[_next_index]
	_next_index = (_next_index + 1) % POOL_SIZE
	player.stream = stream
	player.global_position = world_position
	player.volume_db = volume_db
	player.play()
