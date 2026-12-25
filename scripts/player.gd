extends CharacterBody3D
signal hp_changed(current_hp: int, max_hp: int)
signal died

@export var max_hp: int = 100
@export var move_speed: float = 6.5
@export var jump_velocity: float = 6.0
@export var attack_damage: int = 20
@export var attack_duration: float = 0.22
@export var attack_cooldown: float = 0.45

var hp: intvar gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _kagune_stage: int = 0
var _is_attacking: bool = false
var _cooldown_timer: float = 0.0
var _hit_targets: Array = []

@onready var visual_pivot: Node3D = get_node_or_null("VisualPivot")
@onready var attack_hitbox: Area3D = get_node_or_null("VisualPivot/AttackHitbox")
@onready var stage_05: Node3D = get_node_or_null("VisualPivot/KaguneRig/Stage_05")
@onready var stage_08: Node3D = get_node_or_null("VisualPivot/KaguneRig/Stage_08")
@onready var stage_10: Node3D = get_node_or_null("VisualPivot/KaguneRig/Stage_10")

func _ready() -> void:
	add_to_group("player")
	hp = max_hp
	_apply_kagune_visibility()
	
	if attack_hitbox:
		attack_hitbox.monitoring = false
		if not attack_hitbox.area_entered.is_connected(_on_hitbox_area_entered):
			attack_hitbox.area_entered.connect(_on_hitbox_area_entered)
			if not attack_hitbox.body_entered.is_connected(_on_hitbox_body_entered):
				attack_hitbox.body_entered.connect(_on_hitbox_body_entered)
				
				func _physics_process(delta: float) -> void:
					if _cooldown_timer > 0.0:
						_cooldown_timer -= delta
						if not is_on_floor():
							velocity.y -= gravity * deltaelif Input.is_action_just_pressed("ui_accept"):
								velocity.y = jump_velocity
								
								var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
								if input_dir == Vector2.ZERO:
									input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
									
									var direction := Vector3(input_dir.x, 0.0, input_dir.y).normalized()
									if direction != Vector3.ZERO:
										velocity.x = direction.x * move_speed
										velocity.z = direction.z * move_speed
										if visual_pivot and not _is_attacking:
											var target_pos := global_position - directionvisual_pivot.look_at(target_pos, Vector3.UP)
											else:
												velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 8.0)
												velocity.z = move_toward(velocity.z, 0.0, move_speed * delta * 8.0)
												
												if Input.is_action_just_pressed("kagune_toggle"):
													cycle_kagune_stage()
													
													if Input.is_action_
