extends Area3D
class_name PickupItem
## PickupItem — objet ramassable minimal pour le prototype.
##
## Placer ce script sur un Area3D (pas de collision physique solide :
## un objet à ramasser ne doit pas bloquer le passage). Doit être dans
## le groupe "interactable".
##
## Version Phase 1 uniquement : émet un signal et se détruit. La vraie
## logique d'inventaire (Couche 1 — InventoryManager) sera branchée en
## Phase 3 ; ce script n'a pas à la connaître, EventBus suffit.

@export var item_name: String = "Objet"

func _ready() -> void:
	add_to_group("interactable")

func get_interaction_prompt() -> String:
	return "Ramasser : %s" % item_name

func interact(_player: Node = null) -> void:
	EventBus.item_picked_up.emit(item_name)
	queue_free()
