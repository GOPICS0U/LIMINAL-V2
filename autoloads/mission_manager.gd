extends Node
## MissionManager — autoload (Singleton)
##
## Version Phase 2 : suit UNE mission codée en dur (VS-01 — "Évaluation de
## site"). Volontairement simple — pas de ressources .tres, pas de système
## multi-missions : on calibre le Vertical Slice, la vraie généralisation
## (plusieurs missions, sélection de zone, etc.) viendra en Phase 3 quand
## on en aura un besoin réel. Anticiper cette abstraction maintenant
## ajouterait de la complexité sans bénéfice concret aujourd'hui.
##
## Chaque étape est un Dictionary :
##   id       : identifiant stable, utilisé par les triggers/objets du monde
##   text     : texte affiché à l'écran (peut contenir "%d/%d" pour une progression)
##   done     : bool
##   progress / target : permet une étape qui demande plusieurs actions
##                        (ex: 3 relevés) sans créer 3 étapes séparées.
##
## Les objets du monde ne connaissent jamais cette liste : ils appellent
## juste complete_step("mon_id") et ignorent où on en est.

var _steps: Array[Dictionary] = [
	{"id": "enter_complex", "text": "Entrer dans le complexe", "done": false, "progress": 0, "target": 1},
	{"id": "reach_pool_sector", "text": "Atteindre le secteur des piscines", "done": false, "progress": 0, "target": 1},
	{"id": "install_device", "text": "Installer le dispositif de relevé", "done": false, "progress": 0, "target": 1},
	{"id": "perform_surveys", "text": "Effectuer les relevés (%d/%d)", "done": false, "progress": 0, "target": 3},
	{"id": "confirm_anomaly", "text": "Transmettre les résultats à la Fondation", "done": false, "progress": 0, "target": 1},
	{"id": "reach_extraction", "text": "Rejoindre le point d'extraction", "done": false, "progress": 0, "target": 1},
]

var _current_index := 0

func _ready() -> void:
	_announce_current_objective()

## Point d'entrée unique utilisé par tout objet du monde (trigger, porte,
## objet interactif...). Ignore silencieusement un id qui ne correspond pas
## à l'étape courante : impossible de "sauter" une étape par erreur de scène.
func complete_step(step_id: String) -> void:
	if is_mission_finished():
		return

	var step: Dictionary = _steps[_current_index]
	if step.id != step_id or step.done:
		return

	step.progress += 1
	if step.progress < step.target:
		_announce_current_objective()
		return

	step.done = true
	EventBus.mission_step_completed.emit(step_id)
	_current_index += 1

	if is_mission_finished():
		EventBus.mission_finished.emit()
		return

	_announce_current_objective()
	_maybe_auto_advance()

func get_current_step_id() -> String:
	if is_mission_finished():
		return ""
	return _steps[_current_index].id

func is_mission_finished() -> bool:
	return _current_index >= _steps.size()

func _announce_current_objective() -> void:
	var step: Dictionary = _steps[_current_index]
	var text: String = step.text
	if text.contains("%d"):
		text = text % [step.progress, step.target]
	EventBus.mission_updated.emit(text)

## Certaines étapes n'ont pas d'action joueur : elles se valident toutes
## seules dès qu'on les atteint, en général pour déclencher un message radio
## (ex: la Fondation confirme réception des relevés). On les distingue des
## étapes manuelles par leur position dans le scénario plutôt que par un
## champ générique "auto", pour garder VS-01 lisible d'un bloc.
func _maybe_auto_advance() -> void:
	var step: Dictionary = _steps[_current_index]
	if step.id == "confirm_anomaly":
		RadioManager.show_message(
			"Fondation : Les données sont suffisantes. Revenez immédiatement au point d'extraction.",
			5.0
		)
		complete_step("confirm_anomaly")
