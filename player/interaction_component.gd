extends RayCast3D
## InteractionComponent — placer sur le RayCast3D "InteractionRayCast",
## enfant de la caméra du joueur.
##
## Contrat d'interaction (duck-typing volontaire, pas d'héritage forcé) :
## tout objet interactif doit être dans le groupe "interactable" et
## implémenter deux méthodes :
##   - get_interaction_prompt() -> String   (texte affiché, ex: "Ouvrir")
##   - interact(player: Node) -> void        (effet de l'interaction)
##
## Ce composant ne fait QUE détecter et déclencher — il ne connaît jamais
## la logique interne d'une porte ou d'un objet. C'est ce découplage qui
## permettra d'ajouter des dizaines de types d'objets interactifs plus tard
## sans jamais toucher à ce script.

var _current_target: Node = null

func _ready() -> void:
	enabled = true
	collide_with_bodies = true
	collide_with_areas = true

func _physics_process(_delta: float) -> void:
	var target := get_collider() if is_colliding() else null

	if target != _current_target:
		_current_target = target
		var prompt := ""
		if target != null and target.is_in_group("interactable") and target.has_method("get_interaction_prompt"):
			prompt = target.get_interaction_prompt()
		EventBus.interaction_target_changed.emit(prompt)

	if _current_target != null and Input.is_action_just_pressed("interact"):
		if _current_target.is_in_group("interactable") and _current_target.has_method("interact"):
			# `owner` remonte à la racine de la scène instanciée (le Player),
			# quelle que soit la profondeur de ce composant dans sa hiérarchie —
			# plus fiable que de chaîner des get_parent().
			_current_target.interact(owner)
			EventBus.interaction_performed.emit(_current_target)
