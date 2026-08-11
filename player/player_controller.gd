extends CharacterBody3D
## Player — contrôleur FPS de base.
##
## Placer ce script sur le CharacterBody3D racine de player.tscn.
## Gère : déplacement, regard souris, gravité. Rien de plus pour l'instant —
## le sprint, l'accroupissement, le bruit de pas etc. viendront quand le
## game design en aura défini les règles précises (Phase 2/3).

@export var move_speed: float = 3.2
@export var mouse_sensitivity: float = 0.0025
@export var look_pitch_limit_degrees: float = 85.0

## Son de pas — assigne un AudioStream (.wav/.ogg) dans l'inspecteur.
## Laissé vide pour l'instant : AudioManager ignore silencieusement un
## stream null (voir audio_manager.gd), donc rien ne casse en attendant
## le vrai sound design en Phase 3/7.
@export var footstep_sfx: AudioStream
@export var footstep_interval: float = 0.45
## En dessous de cette vitesse horizontale (m/s), on considère le joueur
## à l'arrêt et on ne déclenche pas de pas.
@export var footstep_min_speed: float = 0.3

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var flashlight: SpotLight3D = $Head/Camera3D/Flashlight

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _footstep_timer: float = 0.0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	flashlight.visible = false
	# Groupe utilisé par tous les triggers du monde (MissionTriggerZone,
	# AnomalyBarrier, AnomalyCrossing...) pour reconnaître le joueur sans
	# avoir à connaître ce script directement.
	add_to_group("player")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clamp(
			head.rotation.x,
			deg_to_rad(-look_pitch_limit_degrees),
			deg_to_rad(look_pitch_limit_degrees)
		)

	# Échap pour relâcher la souris pendant les tests — pratique pour déboguer,
	# à retirer/remplacer par un vrai menu pause en Phase 3.
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = (
			Input.MOUSE_MODE_VISIBLE
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
			else Input.MOUSE_MODE_CAPTURED
		)

	if event.is_action_pressed("flashlight_toggle"):
		flashlight.visible = not flashlight.visible
		EventBus.flashlight_toggled.emit(flashlight.visible)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var move_direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	velocity.x = move_direction.x * move_speed
	velocity.z = move_direction.z * move_speed

	move_and_slide()

	_process_footsteps(delta)

func _process_footsteps(delta: float) -> void:
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()

	if is_on_floor() and horizontal_speed > footstep_min_speed:
		_footstep_timer -= delta
		if _footstep_timer <= 0.0:
			AudioManager.play_sfx_at(footstep_sfx, global_position)
			_footstep_timer = footstep_interval
	else:
		# Repart de zéro à l'arrêt : évite un pas "en retard" collé au
		# redémarrage de la marche.
		_footstep_timer = 0.0
