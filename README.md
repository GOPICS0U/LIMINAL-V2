# LIMINAL — Avancement du projet

FPS d'exploration et d'horreur psychologique dans des zones liminales.
Godot 4.7.1 — Forward+ — Jolt Physics.

Dernière mise à jour : **Phase 2 — Vertical Slice**, premier jet jouable de VS-01.

---

## Où en est le projet

| Phase | Statut |
|---|---|
| 0 — Préproduction / Architecture | ✅ Validée |
| 1 — Prototype technique | ✅ Validée |
| 2 — Vertical Slice | 🔄 En cours — VS-01 "Évaluation de site" jouable de bout en bout |
| 3 — Production des systèmes | ⬜ Pas commencée |
| 4 à 8 | ⬜ Pas commencées |

---

## Ce qui existe et fonctionne (cumulé Phase 1 + 2)

**Hérité de la Phase 1** : déplacement FPS, lampe (F), interaction par raycast (E), porte animée, objet ramassable, HUD, pool audio SFX.

⚠️ À faire en reprenant la Phase 1 (noté, pas encore fait) : masquer le texte d'interaction par défaut différemment (retravailler l'affichage), et désactiver le crosshair par défaut avec un paramètre pour le réactiver.

**Nouveau en Phase 2** :

- **MissionManager** (autoload) : suit VS-01 étape par étape (`enter_complex` → `reach_pool_sector` → `install_device` → `perform_surveys` ×3 → `confirm_anomaly` → `reach_extraction`). Codé en dur pour l'instant, volontairement — la généralisation multi-missions attend un vrai besoin (Phase 3).
- **RadioManager** (autoload) : messages texte de la Fondation, affichés en sous-titre par le HUD.
- **MissionTriggerZone** : zone invisible qui valide une étape à la traversée (réutilisée pour "entrer dans le complexe" et "atteindre le secteur des piscines").
- **MissionStepObject** : objet interactif générique (un seul script pour le dispositif de relevé ET les 3 points de relevé — seul le `step_id`/`prompt` change par instance).
- **ExtractionPoint** : ne fonctionne que si l'étape courante est `reach_extraction` ; sinon renvoie un message radio informatif, sans bloquer physiquement le joueur.
- **AnomalyBarrier / AnomalyCrossing** : le bassin 7. La barrière avertit une fois par radio ; la traversée réelle, plus loin, téléporte le joueur (rupture de continuité spatiale, comportement observable seulement — la nature de l'anomalie reste indéterminée, comme décidé).
- **Zone `pool_complex`** : pour l'instant, juste un sol (deux dalles `CSGBox3D`, une pour le parcours principal, une pour la zone secrète) — pas de murs, pas de plafond, pas de bassins visuels. Les triggers et objets de mission sont aux mêmes positions que prévu ; l'art et le vrai level design viendront plus tard, une fois le game design figé.

## Déroulé actuel de VS-01

1. Spawn dans le vestibule → traverser vers le hall = `enter_complex`.
2. Avancer jusqu'au secteur des piscines = `reach_pool_sector`.
3. Interagir avec le dispositif (cylindre) = `install_device`.
4. Interagir avec les 3 points de relevé = `perform_surveys`.
5. La Fondation confirme automatiquement par radio et demande de revenir à l'extraction (`confirm_anomaly`, automatique).
6. Soit le joueur obéit → interagit avec le point d'extraction → fin de VS-01.
   Soit il désobéit → avertissement radio au bassin 7 → s'il franchit quand même, téléportation vers la zone secrète (trace d'ancienne équipe à ramasser) → boucle de retour vers le hall → extraction toujours possible ensuite.

## Ce qui n'existe PAS encore (normal à ce stade)

- Inventaire réel, menus, sauvegarde
- Sons (pas, ambiance, porte, radio) — toujours pas de fichiers assignés
- Vrai level design / art du complexe aquatique (c'est un blockout de test, pas la version finale — Phase 4)
- Fondu/transition à la téléportation de l'anomalie (Phase 7 — polish)

---

## Architecture en place

```
autoloads/     → EventBus, GameManager, AudioManager, MissionManager, RadioManager
player/        → contrôleur FPS + composant d'interaction (raycast)
systems/
  interaction/ → door.gd, pickup_item.gd
  missions/    → mission_trigger_zone.gd, mission_step_object.gd, extraction_point.gd (+ scènes)
  anomaly/     → anomaly_barrier.gd, anomaly_crossing.gd (+ scènes)
ui/            → hud/ : crosshair, prompt d'interaction, objectif de mission, sous-titre radio
zones/
  _prototype_test/ → salle de test Phase 1 (toujours disponible, plus la scène principale)
  pool_complex/     → Vertical Slice VS-01 (scène principale actuelle)
```

Principe respecté partout : aucun objet du monde ne connaît le joueur ou un autre système directement — tout passe par `EventBus`, ou par un appel simple à `MissionManager`/`RadioManager` (eux-mêmes autoloads, donc accessibles partout sans référence explicite).

---

## Notes techniques (pourquoi certains choix)

- **Blockout réduit au strict minimum** : pas de murs ni de plafond pour l'instant, uniquement deux dalles de sol (`CSGBox3D`, `use_collision = true`). Les triggers et objets de mission gardent leurs positions prévues — seule la géométrie autour a été retirée pour limiter les sources d'erreur pendant qu'on stabilise la logique. Murs, bassins et vrai level design reviendront une fois le game design des lieux figé (Phase 4).
- **`MissionStepObject` générique** plutôt qu'un script par type d'objet : le dispositif et les 3 relevés sont mécaniquement identiques (interagir → valider une étape), donc un seul script avec des champs exportés différents. Évite une prolifération de scripts quasi-identiques.
- **Téléportation de l'anomalie sans transition** : choix volontaire pour l'instant (on teste le *comportement*, pas encore le *ressenti*). Si le cut brutal ne fonctionne pas à l'usage, on ajoutera un fondu en Phase 7 — c'est un changement d'une ligne dans `anomaly_crossing.gd`, pas une refonte.
- **Chemins relatifs (`../../...`) pour les cibles de téléportation** : `AnomalyCrossing` a d'abord utilisé des noms uniques (`%NomDuMarker`), plus robustes en théorie aux déplacements de nœuds — mais ce mécanisme se résout par rapport à la scène *d'origine* du nœud, pas par rapport à `pool_complex.tscn` où il est instancié. Résultat : `target_marker_path introuvable` en jeu. Retour à un chemin relatif classique, correct ici vu que la hiérarchie de la zone est plate et stable. À revoir si la structure de zone se complexifie en Phase 3/4.
- **Warnings `"unused_signal"`** : toujours des faux positifs, voir Phase 1 — les nouveaux signaux (`mission_updated`, `radio_message`, etc.) ont la même annotation.

---

## Comment tester

1. Ouvrir le projet dans Godot 4.7.1.
2. F5 (scène principale maintenant sur `pool_complex.tscn`). Pour retester le prototype Phase 1, ouvrir `zones/_prototype_test/prototype_test.tscn` et lancer cette scène précisément (Ctrl+Shift+Échap... en pratique : clic droit sur le fichier dans le FileSystem → "Ouvrir", puis F6 ou le bouton "lancer la scène courante").
3. ZQSD/WASD, souris, F pour la lampe, E pour interagir. Suivre l'objectif affiché en haut de l'écran.
4. Pour tester l'anomalie : avancer jusqu'au bout du hall des piscines (au-delà des 3 relevés), lire l'avertissement radio, puis continuer tout droit dans le bassin 7 — la téléportation devrait se déclencher.

⚠️ **Non testé par mes soins** : Godot n'est pas disponible dans mon environnement, donc ce blockout n'a pas tourné en vrai. La logique et la syntaxe `.tscn` sont écrites en suivant exactement les conventions déjà validées en Phase 1, mais il faut t'attendre à corriger deux-trois détails (position d'un mur, taille d'un trigger) à la première ouverture dans l'éditeur. Dis-moi ce que tu observes et je corrige.

## Prochaine étape proposée

Ouvrir et tester VS-01 dans Godot, ajuster les proportions du blockout si besoin (tailles de pièces, position des triggers), puis décider ensemble : on enrichit encore ce Vertical Slice (ambiance sonore, lore visuel, communication radio d'ambiance) ou on considère qu'il valide déjà le concept et on avance vers la Phase 3.
