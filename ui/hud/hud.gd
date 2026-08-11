extends CanvasLayer
## HUD — affichage minimal.
##
## Ne contient aucune logique de jeu : il écoute EventBus et affiche.
## C'est l'exemple concret du principe couche 1 → UI qu'on a posé en
## Phase 0 : le HUD ne connaît ni le joueur, ni la porte, ni MissionManager
## directement — seulement des signaux.

@onready var prompt_label: Label = $InteractionPrompt
@onready var objective_label: Label = $ObjectiveLabel
@onready var radio_label: Label = $RadioSubtitle

## Compteur incrémenté à chaque nouveau message radio : permet à un message
## plus long d'annuler le timer de masquage d'un message plus court arrivé
## juste avant, sans avoir à gérer une vraie file d'attente pour l'instant
## (VS-01 n'a jamais deux messages qui se chevauchent en pratique).
var _radio_token := 0

func _ready() -> void:
	prompt_label.text = ""
	objective_label.text = ""
	radio_label.text = ""
	radio_label.visible = false

	EventBus.interaction_target_changed.connect(_on_interaction_target_changed)
	EventBus.mission_updated.connect(_on_mission_updated)
	EventBus.radio_message.connect(_on_radio_message)

func _on_interaction_target_changed(prompt_text: String) -> void:
	prompt_label.text = prompt_text
	prompt_label.visible = prompt_text != ""

func _on_mission_updated(objective_text: String) -> void:
	objective_label.text = "OBJECTIF : %s" % objective_text

func _on_radio_message(text: String, duration: float) -> void:
	_radio_token += 1
	var token := _radio_token
	radio_label.text = text
	radio_label.visible = true
	get_tree().create_timer(duration).timeout.connect(
		func() -> void:
			if token == _radio_token:
				radio_label.visible = false
	)
