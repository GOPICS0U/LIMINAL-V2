extends AnimatableBody3D
class_name Door
## Door — porte interactive à charnière.
##
## Placer ce script sur un AnimatableBody3D (pas un StaticBody3D) :
## AnimatableBody3D est le type de corps physique prévu par Godot pour un
## objet solide qu'on anime par code tout en gardant une physique correcte
## (le joueur ne le traverse pas et n'est pas "poussé" bizarrement quand
## la porte tourne).
##
## Positionnement important : l'origine de ce node doit être placée sur la
## charnière (le bord de la porte), pas au centre. Le mesh et la collision
## doivent être décalés du côté opposé à la charnière. Ainsi, faire tourner
## le node lui-même pivote naturellement la porte autour de son bord.
##
## Ce node doit être dans le groupe "interactable".

@export var open_angle_degrees: float = 90.0
@export var open_duration: float = 0.6
@export var prompt_open: String = "Ouvrir"
@export var prompt_close: String = "Fermer"

var is_open: bool = false
var _tween: Tween

func _ready() -> void:
	add_to_group("interactable")

func get_interaction_prompt() -> String:
	return prompt_close if is_open else prompt_open

func interact(_player: Node = null) -> void:
	if _tween != null and _tween.is_running():
		return

	is_open = not is_open
	var target_rotation_y := deg_to_rad(open_angle_degrees) if is_open else 0.0

	_tween = create_tween()
	_tween.tween_property(self, "rotation:y", target_rotation_y, open_duration)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	EventBus.door_toggled.emit(self, is_open)
