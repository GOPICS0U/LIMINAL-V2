extends Area3D
class_name MissionStepObject
## MissionStepObject — objet interactif générique qui valide une étape (ou
## un cran de progression) de mission à l'interaction. Un seul script pour
## le dispositif de relevé ET les points de relevé de VS-01 : seuls le
## step_id et le prompt changent selon l'instance, dans l'inspecteur.
##
## Groupe "interactable" : contrat get_interaction_prompt() / interact()
## (voir interaction_component.gd). À usage unique par défaut.

@export var step_id: String = ""
@export var prompt: String = "Interagir"
@export var single_use: bool = true

var _used := false

func _ready() -> void:
	add_to_group("interactable")

func get_interaction_prompt() -> String:
	return "" if _used else prompt

func interact(_player: Node = null) -> void:
	if _used and single_use:
		return
	_used = true
	MissionManager.complete_step(step_id)

	# Repère visuel simple : l'objet passe au vert une fois utilisé.
	# Sera remplacé par un vrai effet (VFX/anim) en Phase 7.
	if has_node("MeshInstance3D"):
		var mesh_instance: MeshInstance3D = $MeshInstance3D
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.25, 0.9, 0.35)
		mat.emission_enabled = true
		mat.emission = Color(0.25, 0.9, 0.35)
		mat.emission_energy_multiplier = 0.6
		mesh_instance.material_override = mat
