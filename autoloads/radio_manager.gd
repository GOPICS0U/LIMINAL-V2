extends Node
## RadioManager — autoload (Singleton)
##
## Version Phase 2 : affiche des messages texte (sous-titres) envoyés par la
## Fondation ou toute autre source. Pas de voix, pas de son radio pour
## l'instant — AudioManager reste responsable des SFX ponctuels, et le vrai
## sound design (grain radio, bruit de fond, voix) arrivera en Phase 3/7.
## Volontairement découplé : n'importe quel système peut appeler
## show_message() sans savoir comment/où c'est affiché (c'est le HUD qui
## écoute EventBus.radio_message).

func show_message(text: String, duration: float = 4.0) -> void:
	EventBus.radio_message.emit(text, duration)
