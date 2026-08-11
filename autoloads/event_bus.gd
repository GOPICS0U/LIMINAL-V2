extends Node
## EventBus — autoload (Singleton)
##
## Point de passage unique pour tous les signaux inter-systèmes.
## Aucun système ne doit connaître directement un autre système :
## il émet un signal ici, et quiconque est intéressé s'y abonne.
##
## Exemple d'utilisation :
##   EventBus.interaction_target_changed.emit("Ouvrir")
##   EventBus.interaction_target_changed.connect(_on_target_changed)

# NOTE SUR LES WARNINGS "unused_signal" :
# Le linter GDScript vérifie si un signal est émis/connecté DANS LE MÊME FICHIER.
# Pour un hub de signaux comme EventBus, c'est par nature toujours faux :
# les signaux sont émis depuis d'autres scripts (door.gd, player, etc.) et
# écoutés depuis d'autres scripts (hud.gd). @warning_ignore documente que
# c'est volontaire, plutôt que de laisser un warning qu'on finit par ignorer
# par habitude et qui masquerait un vrai problème ailleurs.

# --- Interaction ---
## Émis en continu par le joueur quand la cible visée par le raycast change.
## prompt_text est vide ("") quand aucune cible n'est visée.
@warning_ignore("unused_signal")
signal interaction_target_changed(prompt_text: String)

## Émis quand le joueur interagit effectivement avec un objet.
@warning_ignore("unused_signal")
signal interaction_performed(target: Node)

# --- Portes / objets du monde ---
@warning_ignore("unused_signal")
signal door_toggled(door: Node, is_open: bool)

# --- Équipement ---
@warning_ignore("unused_signal")
signal flashlight_toggled(is_on: bool)

# --- Objets ramassables (prototype minimal, sera étendu en Phase 3) ---
@warning_ignore("unused_signal")
signal item_picked_up(item_name: String)

# --- Cycle de partie (posé ici pour Phase 1, utilisé pleinement plus tard) ---
@warning_ignore("unused_signal")
signal game_state_changed(new_state: int)

# --- Mission (Phase 2) ---
## Émis à chaque changement d'objectif courant (texte déjà formaté pour l'UI).
@warning_ignore("unused_signal")
signal mission_updated(objective_text: String)

## Émis quand une étape est marquée terminée (pour du debug/logging surtout ;
## l'UI se base sur mission_updated).
@warning_ignore("unused_signal")
signal mission_step_completed(step_id: String)

## Émis une fois quand la dernière étape de la mission est validée.
@warning_ignore("unused_signal")
signal mission_finished

# --- Radio / communications Fondation (Phase 2) ---
## Sous-titre à afficher pendant `duration` secondes.
@warning_ignore("unused_signal")
signal radio_message(text: String, duration: float)

# --- Anomalie (Phase 2, comportement observable seulement — voir notes VS-01) ---
@warning_ignore("unused_signal")
signal anomaly_state_changed(is_active: bool)
