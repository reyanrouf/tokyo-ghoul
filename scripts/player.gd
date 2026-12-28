extends CharacterBody3D
signal hp_changed(current_hp: int, max_hp: int)
signal died

@export var max_hp: int = 100
@export var current_level: int = 1
@export var move_speed: float = 6.5
@export var jump_velocity: float = 6.0
@export var attack_damage: int = 20
@export var attack_duration: float = 0.22
@export var attack_cooldown: float = 0.45
@export var mouse_sensitivity: float = 0.003
@export var camera_pivot: Node3D
@export var first_person_camera: Camera3D
@export var third_person_camera: Camera3D
@export var start_in_third_person: bool = false
var hp: int
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _kagune_stage: int = 0
var _is_attacking: bool = false
var _cooldown_timer: float = 0.0
var _hit_targets: Array = []
var _is_third_person: bool = false
@onready var visual_pivot: Node3D = get_node_or_null("VisualPivot")
@onready var attack_hitbox: Area3D = get_node_or_null("VisualPivot/AttackHitbox")
@onready var stage_05: Node3D = get_node_or_null("VisualPivot/KaguneRig/Stage_05")
@onready var stage_08: Node3D = get_node_or_null("VisualPivot/KaguneRig/Stage_08")
@onready var stage_10: Node3D = get_node_or_null("VisualPivot/KaguneRig/Stage_10")

func _ready() -> void:
	add_to_group("player")
	hp = max_hp
	_apply_kagune_visibility()
	
	if camera_pivot == null:
		camera_pivot = get_node_or_null("CameraPivot")
		
		_is_third_person = start_in_third_person
		_update_camera()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		
		if attack_hitbox:
			attack_hitbox.monitoring = false
			if not attack_hitbox.area_entered.is_connected(_on_hitbox_area_entered):
				attack_hitbox.area_entered.connect(_on_hitbox_area_entered)
				if not attack_hitbox.body_entered.is_connected(_on_hitbox_body_entered):
					attack_hitbox.body_entered.connect(_on_hitbox_body_entered)
					
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and camera_pivot:
		camera_pivot.rotation.y -= event.relative.x * mouse_sensitivity
		camera_pivot.rotation.x = clamp(
			camera_pivot.rotation.x - event.relative.y * mouse_sensitivity,
			deg_to_rad(-70.0),
			deg_to_rad(60.0)
		)

	if InputMap.has_action("camera_toggle") and event.is_action_pressed("camera_toggle"):
		_is_third_person = not _is_third_person
		_update_camera()
											
func _physics_process(delta: float) -> void:
	if _cooldown_timer > 0.0:
		_cooldown_timer -= delta
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("ui_accept"):
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(input_dir.x, 0.0, input_dir.y).normalized()
	if camera_pivot:
		var yaw_basis := Basis(Vector3.UP, camera_pivot.rotation.y)
		direction = (yaw_basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()

	if direction != Vector3.ZERO:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		if visual_pivot and not _is_attacking:
			var target_pos := global_position - direction
			visual_pivot.look_at(target_pos, Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 8.0)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * delta * 8.0)

	if Input.is_action_just_pressed("kagune_toggle"):
		cycle_kagune_stage()

	if Input.is_action_just_pressed("attack"):
		try_attack()

	move_and_slide()
																					
func _update_camera() -> void:
	if _is_third_person and third_person_camera:
		third_person_camera.make_current()
	elif not _is_third_person and first_person_camera:
		first_person_camera.make_current()
																								
func cycle_kagune_stage() -> void:
	var unlocked_stage := 0
	if current_level >= 10:
		unlocked_stage = 10
	elif current_level >= 8:
		unlocked_stage = 8
	elif current_level >= 5:
		unlocked_stage = 5

	if unlocked_stage == 0:
		print("Kagune unlocks at Level 5!")
		return

	# Toggle your unlocked Kagune on or off
	if _kagune_stage == 0:
		_kagune_stage = unlocked_stage
	else:
		_kagune_stage = 0

	_apply_kagune_visibility()
																															
func _apply_kagune_visibility() -> void:
	if stage_05:
		stage_05.visible = (_kagune_stage == 5)
		if stage_08:
			stage_08.visible = (_kagune_stage == 8)
			if stage_10:
				stage_10.visible = (_kagune_stage == 10)
																																			
func try_attack() -> void:
	if _is_attacking or _cooldown_timer > 0.0:
			return
	_is_attacking = true
	_cooldown_timer = attack_cooldown
	_hit_targets.clear()
	print("Player attacked!")
																																					
	if attack_hitbox:
			attack_hitbox.monitoring = true
			await get_tree().physics_frame
			for body in attack_hitbox.get_overlapping_bodies():
				_damage_target(body)
				for area in attack_hitbox.get_overlapping_areas():
					_on_hitbox_area_entered(area)
																																								
					await get_tree().create_timer(attack_duration).timeout
																																								
					if attack_hitbox:
						attack_hitbox.monitoring = false
						_is_attacking = false
func _on_hitbox_area_entered(area: Area3D) -> void:
	var owner_node := area.get_parent()
	if owner_node and owner_node.get_parent() is CharacterBody3D:
		owner_node = owner_node.get_parent()
		_damage_target(owner_node)
																																											
func _on_hitbox_body_entered(body: Node) -> void:
	if body == self:
		return
	_damage_target(body)

func _damage_target(target: Node) -> void:
	if target == null or target == self or target in _hit_targets:
		return
	if target.has_method("take_damage"):
		_hit_targets.append(target)
		var dmg := attack_damage + (_kagune_stage * 2)
		target.take_damage(dmg)
																																																
func take_damage(amount: int) -> void:
	hp = max(hp - amount, 0)
	hp_changed.emit(hp, max_hp)
	if hp <= 0:
		died.emit()
