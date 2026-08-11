extends Area3D
class_name AnomalyCrossing
## AnomalyCrossing — matérialise la rupture de continuité spatiale de
## l'anomalie : franchir cette zone téléporte instantanément le joueur vers
## un autre point de la scène (target_marker_path), comme si le couloir/le
## bassin ramenait à un endroit qui ne devrait pas être connecté.
##
## Comportement observable uniquement pour l'instant — ce que l'anomalie
## EST réellement reste indéterminé, conformément à la décision prise pour
## VS-01. Pas de fondu/transition d'écran ici : ce sera ajouté en Phase 7
## (polish) une fois qu'on aura décidé si la brutalité du cut est voulue
## ou si un fondu sert mieux l'horreur.
##
## target_marker : Marker3D où le joueur doit réapparaître (position ET
## orientation — la rotation Y du marker devient celle du joueur).
##
## Référence de nœud typée (plutôt qu'un NodePath brut) : Godot valide le
## type dans l'Inspecteur et affiche un avertissement de configuration si
## la référence est manquante ou cassée, au lieu d'échouer silencieusement
## au runtime après un renommage/déplacement de nœud dans la scène.

@export var target_marker: Marker3D
@export var one_shot: bool = true

var _triggered := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	update_configuration_warnings()

func _on_body_entered(body: Node3D) -> void:
	if _triggered and one_shot:
		return
	if not body.is_in_group("player"):
		return
	if target_marker == null:
		push_warning("AnomalyCrossing '%s' : aucun target_marker assigné." % get_path())
		return

	_triggered = true
	EventBus.anomaly_state_changed.emit(true)

	body.global_position = target_marker.global_position
	# Ne réoriente que l'axe horizontal (yaw) : on ne veut pas basculer le
	# pitch de la caméra du joueur, seulement sa direction de marche.
	body.rotation.y = target_marker.rotation.y

func _get_configuration_warnings() -> PackedStringArray:
	if target_marker == null:
		return ["target_marker n'est pas assigné : cette traversée ne fera rien en jeu."]
	return []
