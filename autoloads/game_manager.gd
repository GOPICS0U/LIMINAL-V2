extends Node
## GameManager — autoload (Singleton)
##
## Détient l'état global du jeu. En Phase 1, il ne fait presque rien —
## c'est volontaire : on pose la structure, le contenu (missions, zones,
## progression) viendra en Phase 3. Ne pas ajouter de logique de contenu ici.

enum GameState {
	MENU,
	PLAYING,
	PAUSED,
}

var current_state: GameState = GameState.PLAYING
var current_zone_id: String = "_prototype_test"

func set_state(new_state: GameState) -> void:
	if new_state == current_state:
		return
	current_state = new_state
	EventBus.game_state_changed.emit(current_state)

func pause_game() -> void:
	set_state(GameState.PAUSED)
	get_tree().paused = true

func resume_game() -> void:
	set_state(GameState.PLAYING)
	get_tree().paused = false
