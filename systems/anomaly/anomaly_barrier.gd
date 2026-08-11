extends Area3D
class_name AnomalyBarrier
## AnomalyBarrier — zone d'avertissement à l'approche d'une anomalie
## (ex. bassin 7). Envoie un message radio une seule fois quand le joueur
## y entre. Ne bloque rien physiquement — le joueur reste libre de
## désobéir, c'est le point central de VS-01.
##
## À placer AVANT une AnomalyCrossing dans l'espace (le joueur doit être
## averti avant de pouvoir franchir), séparément : ça évite qu'un simple
## aller-retour dans la zone d'avertissement déclenche déjà la traversée.

@export var warning_text: String = "Fondation : Ne franchissez pas le bassin 7. Revenez au point d'extraction."
@export var warning_duration: float = 5.0

var _warned := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if _warned or not body.is_in_group("player"):
		return
	_warned = true
	RadioManager.show_message(warning_text, warning_duration)
