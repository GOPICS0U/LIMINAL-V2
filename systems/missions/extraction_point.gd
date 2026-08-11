extends Area3D
class_name ExtractionPoint
## ExtractionPoint — point d'extraction interactable.
##
## Ne se déclenche que si "reach_extraction" est l'étape courante de
## MissionManager. Avant ça, c'est un garde-fou informatif (message radio),
## pas un blocage physique : le joueur reste libre de se déplacer partout,
## conformément au principe d'exploration libre du jeu.

func _ready() -> void:
	add_to_group("interactable")

func get_interaction_prompt() -> String:
	if MissionManager.get_current_step_id() == "reach_extraction":
		return "Extraction"
	return "Point d'extraction (objectif non atteint)"

func interact(_player: Node = null) -> void:
	if MissionManager.get_current_step_id() == "reach_extraction":
		MissionManager.complete_step("reach_extraction")
		RadioManager.show_message("Fondation : Extraction confirmée. Fin de l'expédition.", 4.0)
	else:
		RadioManager.show_message("Fondation : Objectif non atteint. Poursuivez la mission.", 3.0)
