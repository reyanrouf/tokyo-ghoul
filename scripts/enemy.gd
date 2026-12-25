extends CharacterBody3D

signal enemy_died

@export var move_speed: float = 3.5
@export var damage_per_hit: int = 10   # 10 hits x 10 dmg = 100 Player HP
@export var hits_to_die: int = 8       # Dies in 8 hits from player
@export var attack_cooldown: float = 1.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
vr player: Node3D = null
var player_in_range: bool = false
var _attack_timer: float = 0.0

@onready var attack_range: Area3D = $AttackRange

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	attack_range.body_entered.connect(_on_attack_range_body_entered)
	attack_range.body_exited.connect(_on_attack_range_body_exited)
	
	func _physics_process(delta: float) -> void:
		if not is_on_floor():
			velocity.y -= gravity * delta
			if _attack_timer > 0.0:
				_attack_timer -= delta
				if player:
					if player_in_range:
						# Stop moving and hit the player when cooldown is ready
						velocity.x = 0.0
						velocity.z = 0.0
						if _attack_timer <= 0.0:
							_attack_player()
							else:
								# Chase the player
								var direction := (player.global_position - global_position)
								direction.y = 0.0
								direction = direction.normalized()
								velocity.x = direction.x * move_speed
								velocity.z = direction.z * move_speed
								
								move_and_slide()
								
								func _attack_player() -> void:
									_attack_timer = attack_cooldown
									if player and player.has_method("take_damage"):
										player.take_damage(damage_per_hit)
										print("Enemy hit player! Player HP: ", player.hp)
										
										func take_damage(_amount: int) -> void:
											hits_to_die -= 1
											print("Enemy hit! Hits left: ", hits_to_die)
											if hits_to_die <= 0:
												enemy_died.emit()
												queue_free()
												
												func _on_attack_range_body_entered(body: Node3D) -> void:
													if body == player:
														player_in_range = true
														
														func _on_attack_range_body_exited(body: Node3D) -> void:
															if body == player:
																player_in_range = fal
