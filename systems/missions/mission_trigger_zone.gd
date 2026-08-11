extends Area3D
class_name MissionTriggerZone
## MissionTriggerZone — zone invisible qui valide une étape de mission
## quand le joueur y pénètre. Usage : marquer l'entrée d'un secteur
## ("Atteindre le secteur des piscines"), une transition de zone, etc.
##
## Placer sur un Area3D. collision_layer = 0 (personne n'a besoin de
## rentrer EN collision avec elle), collision_mask = 4 (couche "Player")
## pour détecter uniquement le joueur, pas les objets physiques.
##
## Ne connaît jamais le joueur directement au-delà du groupe "player" —
## voir player_controller.gd. Prévient uniquement MissionManager.

@export var step_id: String = ""
@export var one_shot: bool = true

var _triggered := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if _triggered and one_shot:
		return
	if not body.is_in_group("player"):
		return
	_triggered = true
	MissionManager.complete_step(step_id)
