extends CharacterBody3D
signal defeated
const G = preload("res://scripts/geometry.gd")
var player: CharacterBody3D
var profile: Dictionary
var spawn_point: Vector3
var phase_two := false
var clock := 0.0
var locomotion := 0.0
var warning: MeshInstance3D
var limbs: Array[Node3D] = []
signal phase_changed
var boss := false
var variant := 0
var level := 0
var hp := 60.0
var max_hp := 60.0
var cooldown := 0.0
var windup := 0.0
var stunned := 0.0
var active := true
var body_visual: Node3D
var title_label: Label3D

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1 | 2 | 4
	add_to_group("foes")
	rofile = ENEMY_PROFILES[clampi(level,0,11)][2 if boss else clampi(variant,0,1)]
	max_hp = float(profile.max_hp)*Campaign.difficulty_multiplier()
	hp = max_hp
	var size_mul := float(profile.scale)
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.40*size_mul
	capsule.height = 1.75*size_mul
	collider.shape = capsule
	collider.position.y = capsule.height/2
	add_child(collider)
	body_visual = Node3D.new()
	add_child(body_visual)
	body_visual.scale = Vector3.ONE*size_mul
	var shell := G.material(Color(profile.shell),0.45)
	shell.metallic = float(profile.metallic)
	var glow := G.material(Color(profile.eye),0.25,2.0)
	G.box(body_visual,Vector3(0,1.1,0),Vector3(0.64,0.65,0.43),shell)
	G.box(body_visual,Vector3(0,1.64,0),Vector3(0.42,0.38,0.42),shell)
	G.box(body_visual,Vector3(0,1.65,-0.22),Vector3(float(profile.visor_width),0.07,0.04),glow)
	for side in [-1,1]:
	var limb := Node3D.new()
	body_visual.add_child(limb)
	limb.position = Vector3(side*0.42,1.40,0)
	G.box(limb,Vector3(0,-0.34,0),G.vec3(profile.arm_size),shell)
	limbs.append(limb)
	G.box(body_visual,Vector3(side*0.18,0.35,0),Vector3(0.25,0.70,0.32),shell)
	G.box(body_visual,Vector3(side*0.34,1.40,0),Vector3(0.28,0.18,0.38),glow)
	G.box(body_visual,Vector3(0,0.91,-0.24),Vector3(0.43,0.13,0.08),G.material(Color(profile.armor_color),0.45))
	warning = G.ring(self,Vector3(0,0.05,0),float(profile.reach),0.06,G.material(Color(profile.telegraph_color),0.3,2.0))
	warning.hide()
	call_deferred("_record_spawn")
	title_label = G.label(self,Vector3(0,2.0*size_mul+0.2,0),"",Color("#ffb2a4"))
	_update_label()
																		
func _update_label() -> void:
	var name_value: String = profile.short_name + (" / OVERDRIVE" if phase_two else "")
	title_label.text = "%s  %d%%" % [name_value,int(ceil(hp/max_hp*100))]
	title_label.visible = bool(Campaign.settings.show_enemy_labels)
																						
func _physics_process(delta: float) -> void:
	if not active or not is_instance_valid(player) or player.locked:
		return
	clock += delta
	cooldown = maxf(cooldown-delta,0)
	stunned = maxf(stunned-delta,0)
	var offset := player.global_position-global_position
	offset.y = 0
	var distance := offset.length()
	var reach := float(profile.reach)
	if distance > 0.05:
		body_visual.rotation.y = atan2(-offset.x,-offset.z)
	if not is_on_floor():
		velocity.y -= float(profile.gravity)*delta
	else:
		velocity.y = -0.1
	if stunned > 0:
		velocity.x = 0
		velocity.z = 0
	elif windup > 0:
		windup -= delta
		velocity.x = 0
		velocity.z = 0
		if windup <= 0:
			if distance < reach+float(profile.attack_arc):
				player.hurt(float(profile.damage)*Campaign.difficulty_multiplier()*(float(profile.enrage_damage) if phase_two else 1.0))
			cooldown = float(profile.cooldown)
		elif distance <= reach and cooldown <= 0:
			windup = float(profile.attack_windup)*(float(profile.enrage_windup) if phase_two else 1.0)
			velocity.x = 0
			velocity.z = 0
		elif distance < float(profile.aggro) and distance > reach:
			var speed := float(profile.speed)*(float(profile.enrage_speed) if phase_two else 1.0)
			velocity.x = offset.normalized().x*speed
			velocity.z = offset.normalized().z*speed
		else:
			velocity.x = 0
			velocity.z = 0
			if distance >= float(profile.aggro):
				_patrol()
		body_visual.scale.y = float(profile.scale)*(1.10 if windup > 0 else 1.0)
		warning.visible = windup > 0
		move_and_slide()
		_animate_limbs(delta)
																																																																			
func take_damage(amount: float) -> void:
	if not active:
		return
	hp = maxf(0,hp-amount)
	stunned = float(profile.stun)
	windup = 0.0
	if not phase_two and hp > 0 and hp/max_hp <= float(profile.enrage_at):
		phase_two = true
		cooldown = float(profile.recovery)
		phase_changed.emit()
	_update_label()
	if hp <= 0:
		active = false
		defeated.emit()
		queue_free()
																																																																																												
func _record_spawn() -> void:
	spawn_point = global_position
																																																																																														
func _patrol() -> void:
	var offset := spawn_point+Vector3(sin(clock*.35),0,cos(clock*.35))*float(profile.patrol_radius)-global_position
	offset.y = 0
	if offset.length()>0.25:
		var direction := offset.normalized()
		velocity.x = direction.x*float(profile.patrol_speed)
		velocity.z = direction.z*float(profile.patrol_speed)
		body_visual.rotation.y = atan2(-direction.x,-direction.z)
																																																																																																											
func _animate_limbs(delta: float) -> void:
	locomotion += delta*6.0
	var movement := Vector2(velocity.x,velocity.z).length()
	for index in range(limbs.size()):
		var side := -1.0 if index==0 else 1.0
		var target := -1.35 if windup>0 else sin(locomotion)*minf(1,movement*.3)*side
		limbs[index].rotation.x = lerpf(limbs[index].rotation.x,target,minf(1,delta*12))
																																																																																																																						
const ENEMY_PROFILES = [
	[
		{
			"name": "Sentinel / Rainline Station",
			"short_name": "SENTINEL",
			"level": 0,
			"max_hp": 44,
			"damage": 6.0,
			"speed": 2.0,
			"reach": 1.55,
			"attack_windup": 0.46,
			"cooldown": 1.3,
			"aggro": 19,
			"stun": 0.22,
			"gravity": 18.0,
			"scale": 1.0,
			"shell": "#53697a",
			"eye": "#ed647b",
			"metallic": 0.35,
			"arm_size": [
				0.24,
				0.7,
				0.28
			],
			"visor_width": 0.31,
			"enrage_at": 0.25,
			"enrage_speed": 1.07,
			"enrage_damage": 1.0,
			"enrage_windup": 0.95,
			"patrol_radius": 1.7,
			"patrol_speed": 0.7,
			"recovery": 0.8,
			"telegraph_color": "#ffcf82",
			"armor_color": "#354650",
			"attack_arc": 0.75
		},
		{
			"name": "Striker / Rainline Station",
			"short_name": "STRIKER",
			"level": 0,
			"max_hp": 53,
			"damage": 6.6,
			"speed": 2.4,
			"reach": 1.63,
			"attack_windup": 0.39,
			"cooldown": 1.2,
			"aggro": 19,
			"stun": 0.22,
			"gravity": 18.0,
			"scale": 1.0,
			"shell": "#53697a",
			"eye": "#ed647b",
			"metallic": 0.35,
			"arm_size": [
				0.275,
				0.7,
				0.28
			],
			"visor_width": 0.345,
			"enrage_at": 0.25,
			"enrage_speed": 1.07,
			"enrage_damage": 1.0,
			"enrage_windup": 0.95,
			"patrol_radius": 2.2,
			"patrol_speed": 0.84,
			"recovery": 0.9,
			"telegraph_color": "#ffcf82",
			"armor_color": "#354650",
			"attack_arc": 0.75
		},
		{
			"name": "Warden / Rainline Station",
			"short_name": "WARDEN",
			"level": 0,
			"max_hp": 150,
			"damage": 16.0,
			"speed": 2.8,
			"reach": 2.1,
			"attack_windup": 0.72,
			"cooldown": 1.65,
			"aggro": 19,
			"stun": 0.18,
			"gravity": 18.0,
			"scale": 1.5,
			"shell": "#53697a",
			"eye": "#ff934e",
			"metallic": 0.58,
			"arm_size": [
				0.31,
				0.7,
				0.28
			],
			"visor_width": 0.38,
			"enrage_at": 0.48,
			"enrage_speed": 1.25,
			"enrage_damage": 1.25,
			"enrage_windup": 0.8,
			"patrol_radius": 2.7,
			"patrol_speed": 0.98,
			"recovery": 1.0,
			"telegraph_color": "#ffcf82",
			"armor_color": "#354650",
			"attack_arc": 1.0
		}
	],
	[
		{
			"name": "Sentinel / Glassmarket",
			"short_name": "SENTINEL",
			"level": 1,
			"max_hp": 49,
			"damage": 6.5,
			"speed": 2.025,
			"reach": 1.55,
			"attack_windup": 0.46,
			"cooldown": 1.3,
			"aggro": 19,
			"stun": 0.22,
			"gravity": 18.0,
			"scale": 1.0,
			"shell": "#947452",
			"eye": "#ed647b",
			"metallic": 0.35,
			"arm_size": [
				0.275,
				0.7,
				0.28
			],
			"visor_width": 0.345,
			"enrage_at": 0.25,
			"enrage_speed": 1.07,
			"enrage_damage": 1.0,
			"enrag e_windup": 0.95,
			"patrol_radius": 2.2,
			"patrol_speed": 0.84,
			"recovery":  0.9,
			"telegraph_color": "#ffcf82",
			"armor_color": "#354650",
			"attack_arc": 0.75
		},
		{
			"name": "Warden / Glassmarket",
			"short_name": "WARDEN",
			"level": 1,
			"max_hp": 164,
			"damage": 16.8,
			"speed": 2.825,
			"reach": 2.1,
			"attack_windup": 0.72,
			"cooldown":1.65,
			"stun": 0.18,
			"gravity": 18.0,
			"scale": 1.5,
			"shell": "#947452",
			"eye": "#ff934e",
			"metallic": 0.58,
			"arm_size": [
				0.31,
				0.7,
				0.28
			],
			"visor_width": 0.38,
			"enrage_at": 0.48,
			"enrage_speed": 1.25,
			"enrage_damage": 1.25,
			"enrage_windup": 0.8,
			"patrol_radius": 2.7,
			"patrol_speed": 0.98,
			"recovery": 1.0,
			"telegraph_color": "#ffcf82",
			"armor_color": "#354650",
			"attack_arc": 1.0
		}
	],
	[
		{
			"name": "Sentinel / Floodgate Works",
			"short_name": "SENTINEL",
			"level": 2,
			"max_hp": 54,
			"damage": 7.0,
			"speed": 2.05,
			"reach": 1.55,
			"attack_windup": 0.46,
			"cooldown": 1.3,
			"aggro": 19,
			"stun": 0.22,
			"gravity": 18.0,
			"scale": 1.0,
			"shell": "#427879",
			"eye": "#ed647b",
			"metallic": 0.35,
			"arm_size": [
				0.24,
				0.7,
				0.28
		],
			"visor_width": 0.31,
			"enrage_at": 0.25,
			"enrage_speed": 1.07,
			"enrage_damage": 1.0,
			"enrage_windup": 0.95,
			"patrol_radius": 1.7,
			"patrol_speed": 0.7,
			"recovery": 0.8,
			"telegraph_color": "#ffcf82",
			"armor_color": "#354650",
			"attack_arc": 0.75
		},
		{
			"name": "Striker / Floodgate Works",
			"short_name": "STRIKER",
			"level": 2,
			"max_hp": 63,
			"damage": 7.6,
			"speed": 2.45,
			"reach": 1.63,
			"attack_windup": 0.39,
			"cooldown": 1.2,
			"aggro": 19,
			"stun": 0.22,
			"gravity": 18.0,
			"scale": 1.0,
			"shell": "#427879",
			"eye": "#ed647b",
			"metallic": 0.35,
			"arm_size": [
				0.275,
				0.7,
				0.28
			],
			"visor_width": 0.345,
			"enrage_at": 0.25,
			"enrage_speed": 1.07,
			"enrage_damage": 1.0,
			"enrage_windup": 0.95,
			"patrol_radius": 2.2,
			"patrol_speed": 0.84,
			"recovery": 0.9,
			"telegraph_color": "#ffcf82",
			"armor_color": "#354650",
			"attack_arc": 0.75
		},
		{
			"name": "Warden / Floodgate Works",
			"short_name": "WARDEN",
			"level": 2,
			"max_hp": 178,
			"damage": 17.6,
			"speed": 2.85,
			"reach": 2.1,
			"attack_windup": 0.72,
			"cooldown": 1.65,
			"aggro": 19,
			"stun": 0.18,
			"gravity": 18.0,
			"scale": 1.5,
			"shell": "#427879",
			"eye": "#ff934e",
			"metallic": 0.58,
			"arm_size": [
				0.31,
				0.7,
				0.28
			],
				"visor_width": 0.38,
				"enrage_at": 0.48,
				"enrage_speed": 1.25,
				"enrage_damage": 1.25,
				"enrage_windup": 0.8,
				"patrol_radius": 2.7,
				"patrol_speed": 0.98,
				"recovery": 1.0,
				"telegraph_color": "#ffcf82",
				"armor_color": "#354650",
				"attack_arc": 1.0
			}
		],
		[
			{
				"name": "Sentinel / Civic Archive",
				"short_name": "SENTINEL",
				"level": 3,
				"max_hp": 59,
				"damage": 7.5,
				"speed": 2.075,
				"reach": 1.55,
				"attack_windup": 0.46,
				"cooldown": 1.3,
				"aggro": 20,
				"stun": 0.22,
				"gravity": 18.0,
				"scale": 1.0,
				"shell": "#7f6c58",
				"eye": "#ed647b",
				"metallic": 0.35,
				"arm_size": [
					0.24,
					0.7,
					0.28
					],
					"visor_width": 0.31,
					"enrage_at": 0.25,
					"enrage_speed": 1.07,
					"enrage_damage": 1.0,
					"enrage_windup": 0.95,
					"patrol_radius": 1.7,
					"patrol_speed": 0.7,
					"recovery": 0.8,
					"telegraph_color": "#ffcf82",
					"armor_color": "#354650",
					"attack_arc": 0.75
					},
					{
						"name": "Striker / Civic Archive",
						"short_name": "STRIKER",
						"level": 3,
						"max_hp": 68,
						"damage": 8.1,
						"speed": 2.475,
						"attack_windup": 0.39,
						"cooldown": 1.2,
						"aggro": 20,
						"stun": 0.22,
						"gravity": 18.0,
						"scale": 1.0,
						"shell": "#7f6c58",
						"eye": "#ed647b",
						"metallic": 0.35,
						"arm_size": [
							0.275,
							0.7,
							0.28
							],
							"visor_width": 0.345,
							"enrage_at": 0.25,
							"enrage_speed": 1.07,
							"enrage_damage": 1.0,
							"enrage_windup": 0.95,
							"patrol_radius": 2.2,
							"patrol_speed": 0.84,
							"recovery": 0.9,
							"telegraph_color": "#ffcf82",
							"armor_color": "#354650",
							"attack_arc": 0.75
							},
							{
								"name": "Warden / Civic Archive",
								"short_name": "WARDEN",
								"level": 3,
								"max_hp": 192,
								"damage": 18.4,
								"speed": 2.875,
								"reach": 2.1,
								"attack_windup": 0.72,
								"cooldown": 1.65,
								"aggro": 20,
								"stun": 0.18,
								"gravity": 18.0,
								"scale": 1.5,
								"shell": "#7f6c58",
								"eye": "#ff934e",
								"metallic": 0.58,
								"arm_size": [
									0.31,
									0.7,
									0.28
									],
									"visor_width": 0.38,
									"enrage_at": 0.48,
									"enrage_speed": 1.25,
									"enrage_damage": 1.25,
									"enrage_windup": 0.8,
									"patrol_radius": 2.7,
									"patrol_speed": 0.98,
									"recovery": 1.0,
									"telegraph_color": "#ffcf82",
									"armor_color": "#354650",
									"attack_arc": 1.0
									}
									],
									[
										{
											"name": "Sentinel / Spire Rooftops",
											"short_name": "SENTINEL",
											"level": 4,
											"max_hp": 64,
											"damage": 8.0,
											"speed": 2.1,
											"reach": 1.55,
											"attack_windup": 0.46,
											"cooldown": 1.3,
											"aggro": 20,
											"stun": 0.22,
											"gravity": 18.0,
											"scale": 1.0,
											"shell": "#6a7392",
											"eye": "#ed647b",
											"metallic": 0.35,
											"arm_size": [
												0.24,
												0.7,
												0.28
												],
												"visor_width": 0.31,
												"enrage_at": 0.25,
												"enrage_speed": 1.07,
												"enrage_damage": 1.0,
												"enrage_windup": 0.95,
												"patrol_radius": 1.7,
												"patrol_speed": 0.7,
												"recovery": 0.8,
												"telegraph_color": "#ffcf82",
												"armor_color": "#354650",
												"attack_arc": 0.75
												},
												{
													"name": "Striker / Spire Rooftops",
													"short_name": "STRIKER",
													"level": 4,
													"max_hp": 73,
													"damage": 8.6,
													"speed": 2.5,
													"reach": 1.63,
													"attack_windup": 0.39,
													"cooldown": 1.2,
													"aggro": 20,
													"stun": 0.22,
													"gravity": 18.0,
													"scale": 1.0,
													"shell": "#6a7392",
													"eye": "#ed647b",
													"metallic": 0.35,
													"arm_size": [
														0.275,
														0.7,
														0.28
														],
														"visor_width": 0.345,
														"enrage_at": 0.25,
														"enrage_speed": 1.07,
														"enrage_damage": 1.0,
														"enrage_windup": 0.95,
														"patrol_radius": 2.2,
														"patrol_speed": 0.84,
														"recovery": 0.9,
														"telegraph_color": "#ffcf82",
														"armor_color": "#354650",
														"attack_arc": 0.75
														},
														{
															"name": "Warden / Spire Rooftops",
															"short_name": "WARDEN",
															"level": 4,
															"max_hp": 206,
															"damage": 19.2,
															"speed": 2.9,
															"reach": 2.1,
															"attack_windup": 0.72,
															"cooldown": 1.65,
															"aggro": 20,
															"stun": 0.18,
															"gravity": 18.0,
															"scale": 1.5,
															"shell": "#6a7392",
															"eye": "#ff934e",
															"metallic": 0.58,
															"arm_size": [
																0.31,
																0.7,
																0.28
																],
																"visor_width": 0.38,
																"enrage_at": 0.48,
																"enrage_speed": 1.25,
																"enrage_damage": 1.25,
																"enrage_windup": 0.8,
																"patrol_radius": 2.7,
																"patrol_speed": 0.98,
																"recovery": 1.0,
																"telegraph_color": "#ffcf82",
																"armor_color": "#354650",
																"attack_arc": 1.0
																}
																],
																[
																	{
																		"name": "Sentinel / Old Ironworks",
																		"short_name": "SENTINEL",
																		"level": 5,
																		"max_hp": 69,
																		"damage": 8.5,
																		"speed": 2.125,
																		"reach": 1.55,
																		"attack_windup": 0.46,
																		"cooldown": 1.3,
																		"aggro": 20,
																		"stun": 0.22,
																		"gravity": 18.0,
																		"scale": 1.0,
																		"shell": "#9a5b47",
																		"eye": "#ed647b",
																		"metallic": 0.35,
																		"arm_size": [
																			0.24,
																			0.7,
																			0.28
																			],
																			"visor_width": 0.31,
																			"enrage_at": 0.25,
																			"enrage_speed": 1.07,
																			"enrage_damage": 1.0,
																			"enrage_windup": 0.95,
																			"patrol_radius": 1.7,
																			"patrol_speed": 0.7,
																			"recovery": 0.8,
																			"telegraph_color": "#ffcf82",
																			"armor_color": "#354650",
																			"attack_arc": 0.75
																			},
																			{
																				"name": "Striker / Old Ironworks",
																				"short_name": "STRIKER",
																				"level": 5,
																				"max_hp": 78,
																				"damage": 9.1,
																				"speed": 2.525,
																				"reach": 1.63,
																				"attack_windup": 0.39,
																				"cooldown": 1.2,
																				"aggro": 20,
																				"stun": 0.22,
																				"gravity": 18.0,
																				"scale": 1.0,
																				"shell": "#9a5b47",
																				"eye": "#ed647b",
																				"metallic": 0.35,
																				"arm_size": [
																					0.275,
																					0.7,
																					0.28
																					],
																					"visor_width": 0.345,
																					"enrage_at": 0.25,
																					"enrage_speed": 1.07,
																					"enrage_damage": 1.0,
																					"enrage_windup": 0.95,
																					"patrol_radius": 2.2,
																					"patrol_speed": 0.84,
																					"recovery": 0.9,
																					"telegraph_color": "#ffcf82",
																					"armor_color": "#354650",
																					"attack_arc": 0.75
																					},
																					{
																						"name": "Warden / Old Ironworks",
																						"short_name": "WARDEN",
																						"level": 5,
																						"max_hp": 220,
																						"damage": 20.0,
																						"speed": 2.925,
																						"reach": 2.1,
																						"attack_windup": 0.72,
																						"cooldown": 1.65,
																						"aggro": 20,
																						"stun": 0.18,
																						"gravity": 18.0,
																						"scale": 1.5,
																						"shell": "#9a5b47",
																						"eye": "#ff934e",
																						"metallic": 0.58,
																						"arm_size": [
																							0.31,
																							0.7,
																							0.28
																							],
																							"visor_width": 0.38,
																							"enrage_at": 0.48,
																							"enrage_speed": 1.25,
																							"enrage_damage": 1.25,
																							"enrage_windup": 0.8,
																							"patrol_radius": 2.7,
																							"patrol_speed": 0.98,
																							"recovery": 1.0,
																							"telegraph_color": "#ffcf82",
																							"armor_color": "#354650",
																							"attack_arc": 1.0
																							}
																							],
																							[
																								{
																									"name": "Sentinel / Transit Labyrinth",
																									"short_name": "SENTINEL",
																									"level": 6,
																									"max_hp": 74,
																									"damage": 9.0,
																									"speed": 2.15,
																									"reach": 1.55,
																									"attack_windup": 0.46,
																									"cooldown": 1.3,
																									"aggro": 21,
																									"stun": 0.22,
																									"gravity": 18.0,
																									"scale": 1.0,
																									"shell": "#6e6689",
																									"eye": "#ed647b",
																									"metallic": 0.35,
																									"arm_size": [
																										0.24,
																										0.7,
																										0.28
																										],
																										"visor_width": 0.31,
																										"enrage_at": 0.25,
																										"enrage_speed": 1.07,
																										"enrage_damage": 1.0,
																										"enrage_windup": 0.95,
																										"patrol_radius": 1.7,
																										"patrol_speed": 0.7,
																										"recovery": 0.8,
																										"telegraph_color": "#ffcf82",
																										"armor_color": "#354650",
																										"attack_arc": 0.75
																										},
																										{
																											"name": "Striker / Transit Labyrinth",
																											"short_name": "STRIKER",
																											"level": 6,
																											"max_hp": 83,
																											"damage": 9.6,
																											"speed": 2.55,
																											"reach": 1.63,
																											"attack_windup": 0.39,
																											"cooldown": 1.2,
																											"aggro": 21,
																											"stun": 0.22,
																											"gravity": 18.0,
																											"scale": 1.0,
																											"shell": "#6e6689",
																											"eye": "#ed647b",
																											"metallic": 0.35,
																											"arm_size": [
																												0.275,
																												0.7,
																												0.28
																												],
																												"visor_width": 0.345,
																												"enrage_at": 0.25,
																												"enrage_speed": 1.07,
																												"enrage_damage": 1.0,
																												"enrage_windup": 0.95,
																												"patrol_radius": 2.2,
																												"patrol_speed": 0.84,
																												"recovery": 0.9,
																												"telegraph_color": "#ffcf82",
																												"armor_color": "#354650",
																												"attack_arc": 0.75
																												},
																												{
																													"name": "Warden / Transit Labyrinth",
																													"short_name": "WARDEN",
																													"level": 6,
																													"max_hp": 234,
																													"damage": 20.8,
																													"speed": 2.95,
																													"reach": 2.1,
																													"attack_windup": 0.72,
																													"cooldown": 1.65,
																													"aggro": 21,
																													"stun": 0.18,
																													"gravity": 18.0,
																													"scale": 1.5,
																													"shell": "#6e6689",
																													"eye": "#ff934e",
																													"metallic": 0.58,
																													"arm_size": [
																														0.31,
																														0.7,
																														0.28
																														],
																														"visor_width": 0.38,
																														"enrage_at": 0.48,
																														"enrage_speed": 1.25,
																														"enrage_damage": 1.25,
																														"enrage_windup": 0.8,
																														"patrol_radius": 2.7,
																														"patrol_speed": 0.98,
																														"recovery": 1.0,
																														"telegraph_color": "#ffcf82",
																														"armor_color": "#354650",
																														"attack_arc": 1.0
																														}
																														],
																														[
																															{
																																"name": "Sentinel / Saltwater Pier",
																																"short_name": "SENTINEL",
																																"level": 7,
																																"max_hp": 79,
																																"damage": 9.5,
																																"speed": 2.175,
																																"reach": 1.55,
																																"attack_windup": 0.46,
																																"cooldown": 1.3,
																																"aggro": 21,
																																"stun": 0.22,
																																"gravity": 18.0,
																																"scale": 1.0,
																																"shell": "#50777f",
																																"eye": "#ed647b",
																																"metallic": 0.35,
																																"arm_size": [
																																	0.24,
																																	0.7,
																																	0.28
																																	],
																																	"visor_width": 0.31,
																																	"enrage_at": 0.25,
																																	"enrage_speed": 1.07,
																																	"enrage_damage": 1.0,
																																	"enrage_windup": 0.95,
																																	"patrol_radius": 1.7,
																																	"patrol_speed": 0.7,
																																	"recovery": 0.8,
																																	"telegraph_color": "#ffcf82",
																																	"armor_color": "#354650",
																																	"attack_arc": 0.75
																																	},
																																	{
																																		"name": "Striker / Saltwater Pier",
																																		"short_name": "STRIKER",
																																		"level": 7,
																																		"max_hp": 88,
																																		"damage": 10.1,
																																		"speed": 2.575,
																																		"reach": 1.63,
																																		"attack_windup": 0.39,
																																		"cooldown": 1.2,
																																		"aggro": 21,
																																		"stun": 0.22,
																																		"gravity": 18.0,
																																		"scale": 1.0,
																																		"shell": "#50777f",
																																		"eye": "#ed647b",
																																		"metallic": 0.35,
																																		"arm_size": [
																																			0.275,
																																			0.7,
																																			0.28
																																			],
																																			"visor_width": 0.345,
																																			"enrage_at": 0.25,
																																			"enrage_speed": 1.07,
																																			"enrage_damage": 1.0,
																																			"enrage_windup": 0.95,
																																			"patrol_radius": 2.2,
																																			"patrol_speed": 0.84,
																																			"recovery": 0.9,
																																			"telegraph_color": "#ffcf82",
																																			"armor_color": "#354650",
																																			"attack_arc": 0.75
																																			},
																																			{
																																				"name": "Warden / Saltwater Pier",
																																				"short_name": "WARDEN",
																																				"level": 7,
																																				"max_hp": 248,
																																				"damage": 21.6,
																																				"speed": 2.975,
																																				"reach": 2.1,
																																				"attack_windup": 0.72,
																																				"cooldown": 1.65,
																																				"aggro": 21,
																																				"stun": 0.18,
																																				"gravity": 18.0,
																																				"scale": 1.5,
																																				"shell": "#50777f",
																																				"eye": "#ff934e",
																																				"metallic": 0.58,
																																				"arm_size": [
																																					0.31,
																																					0.7,
																																					0.28
																																					],
																																					"visor_width": 0.38,
																																					"enrage_at": 0.48,
																																					"enrage_speed": 1.25,
																																					"enrage_damage": 1.25,
																																					"enrage_windup": 0.8,
																																					"patrol_radius": 2.7,
																																					"patrol_speed": 0.98,
																																					"recovery": 1.0,
																																					"telegraph_color": "#ffcf82",
																																					"armor_color": "#354650",
																																					"attack_arc": 1.0
																																					}
																																					],
																																					[
																																						{
																																							"name": "Sentinel / Weather Observatory",
																																							"short_name": "SENTINEL",
																																							"level": 8,
																																							"max_hp": 84,
																																							"damage": 10.0,
																																							"speed": 2.2,
																																							"reach": 1.55,
																																							"attack_windup": 0.46,
																																							"cooldown": 1.3,
																																							"aggro": 21,
																																							"stun": 0.22,
																																							"gravity": 18.0,
																																							"scale": 1.0,
																																							"shell": "#62929a",
																																							"eye": "#ed647b",
																																							"metallic": 0.35,
																																							"arm_size": [
																																								0.24,
																																								0.7,
																																								0.28
																																								],
																																								"visor_width": 0.31,
																																								"enrage_at": 0.25,
																																								"enrage_speed": 1.07,
																																								"enrage_damage": 1.0,
																																								"enrage_windup": 0.95,
																																								"patrol_radius": 1.7,
																																								"patrol_speed": 0.7,
																																								"recovery": 0.8,
																																								"telegraph_color": "#ffcf82",
																																								"armor_color": "#354650",
																																								"attack_arc": 0.75
																																								},
																																								{
																																									"name": "Striker / Weather Observatory",
																																									"short_name": "STRIKER",
																																									"level": 8,
																																									"max_hp": 93,
																																									"damage": 10.6,
																																									"speed": 2.6,
																																									"reach": 1.63,
																																									"attack_windup": 0.39,
																																									"cooldown": 1.2,
																																									"aggro": 21,
																																									"stun": 0.22,
																																									"gravity": 18.0,
																																									"scale": 1.0,
																																									"shell": "#62929a",
																																									"eye": "#ed647b",
																																									"metallic": 0.35,
																																									"arm_size": [
																																										0.275,
																																										0.7,
																																										0.28
																																										],
																																										"visor_width": 0.345,
																																										"enrage_at": 0.25,
																																										"enrage_speed": 1.07,
																																										"enrage_damage": 1.0,
																																										"enrage_windup": 0.95,
																																										"patrol_radius": 2.2,
																																										"patrol_speed": 0.84,
																																										"recovery": 0.9,
																																										"telegraph_color": "#ffcf82",
																																										"armor_color": "#354650",
																																										"attack_arc": 0.75
																																										},
																																										{
																																											"name": "Warden / Weather Observatory",
																																											"short_name": "WARDEN",
																																											"level": 8,
																																											"max_hp": 262,
																																											"damage": 22.4,
																																											"speed": 3.0,
																																											"reach": 2.1,
																																											"attack_windup": 0.72,
																																											"cooldown": 1.65,
																																											"aggro": 21,
																																											"stun": 0.18,
																																											"gravity": 18.0,
																																											"scale": 1.5,
																																											"shell": "#62929a",
																																											"eye": "#ff934e",
																																											"metallic": 0.58,
																																											"arm_size": [
																																												0.31,
																																												0.7,
																																												0.28
																																												],
																																												"visor_width": 0.38,
																																												"enrage_at": 0.48,
																																												"enrage_speed": 1.25,
																																												"enrage_damage": 1.25,
																																												"enrage_windup": 0.8,
																																												"patrol_radius": 2.7,
																																												"patrol_speed": 0.98,
																																												"recovery": 1.0,
																																												"telegraph_color": "#ffcf82",
																																												"armor_color": "#354650",
																																												"attack_arc": 1.0
																																												}
																																												],
																																												[
																																													{
																																														"name": "Sentinel / Directorate Tower",
																																														"short_name": "SENTINEL",
																																														"level": 9,
																																														"max_hp": 89,
																																														"damage": 10.5,
																																														"speed": 2.225,
																																														"reach": 1.55,
																																														"attack_windup": 0.46,
																																														"cooldown": 1.3,
																																														"aggro": 22,
																																														"stun": 0.22,
																																														"gravity": 18.0,
																																														"scale": 1.0,
																																														"shell": "#835c82",
																																														"eye": "#ed647b",
																																														"metallic": 0.35,
																																														"arm_size": [
																																															0.24,
																																															0.7,
																																															0.28
																																															],
																																															"visor_width": 0.31,
																																															"enrage_at": 0.25,
																																															"enrage_speed": 1.07,
																																															"enrage_damage": 1.0,
																																															"enrage_windup": 0.95,
																																															"patrol_radius": 1.7,
																																															"patrol_speed": 0.7,
																																															"recovery": 0.8,
																																															"telegraph_color": "#ffcf82",
																																															"armor_color": "#354650",
																																															"attack_arc": 0.75
																																															},
																																															{
																																																"name": "Striker / Directorate Tower",
																																																"short_name": "STRIKER",
																																																"level": 9,
																																																"max_hp": 98,
																																																"damage": 11.1,
																																																"speed": 2.625,
																																																"reach": 1.63,
																																																"attack_windup": 0.39,
																																																"cooldown": 1.2,
																																																"aggro": 22,
																																																"stun": 0.22,
																																																"gravity": 18.0,
																																																"scale": 1.0,
																																																"shell": "#835c82",
																																																"eye": "#ed647b",
																																																"metallic": 0.35,
																																																"arm_size": [
																																																	0.275,
																																																	0.7,
																																																	0.28
																																																	],
																																																	"visor_width": 0.345,
																																																	"enrage_at": 0.25,
																																																	"enrage_speed": 1.07,
																																																	"enrage_damage": 1.0,
																																																	"enrage_windup": 0.95,
																																																	"patrol_radius": 2.2,
																																																	"patrol_speed": 0.84,
																																																	"recovery": 0.9,
																																																	"telegraph_color": "#ffcf82",
																																																	"armor_color": "#354650",
																																																	"attack_arc": 0.75
																																																	},
																																																	{
																																																		"name": "Warden / Directorate Tower",
																																																		"short_name": "WARDEN",
																																																		"level": 9,
																																																		"max_hp": 276,
																																																		"damage": 23.2,
																																																		"speed": 3.025,
																																																		"reach": 2.1,
																																																		"attack_windup": 0.72,
																																																		"cooldown": 1.65,
																																																		"aggro": 22,
																																																		"stun": 0.18,
																																																		"gravity": 18.0,
																																																		"scale": 1.5,
																																																		"shell": "#835c82",
																																																		"eye": "#ff934e",
																																																		"metallic": 0.58,
																																																		"arm_size": [
																																																			0.31,
																																																			0.7,
																																																			0.28
																																																			],
																																																			"visor_width": 0.38,
																																																			"enrage_at": 0.48,
																																																			"enrage_speed": 1.25,
																																																			"enrage_damage": 1.25,
																																																			"enrage_windup": 0.8,
																																																			"patrol_radius": 2.7,
																																																			"patrol_speed": 0.98,
																																																			"recovery": 1.0,
																																																			"telegraph_color": "#ffcf82",
																																																			"armor_color": "#354650",
																																																			"attack_arc": 1.0
																																																			}
																																																			],
																																																			[
																																																				{
																																																					"name": "Sentinel / Mountain Vault",
																																																					"short_name": "SENTINEL",
																																																					"level": 10,
																																																					"max_hp": 94,
																																																					"damage": 11.0,
																																																					"speed": 2.25,
																																																					"reach": 1.55,
																																																					"attack_windup": 0.46,
																																																					"cooldown": 1.3,
																																																					"aggro": 22,
																																																					"stun": 0.22,
																																																					"gravity": 18.0,
																																																					"scale": 1.0,
																																																					"shell": "#66816d",
																																																					"eye": "#ed647b",
																																																					"metallic": 0.35,
																																																					"arm_size": [
																																																						0.24,
																																																						0.7,
																																																						0.28
																																																						],
																																																						"visor_width": 0.31,
																																																						"enrage_at": 0.25,
																																																						"enrage_speed": 1.07,
																																																						"enrage_damage": 1.0,
																																																						"enrage_windup": 0.95,
																																																						"patrol_radius": 1.7,
																																																						"patrol_speed": 0.7,
																																																						"recovery": 0.8,
																																																						"telegraph_color": "#ffcf82",
																																																						"armor_color": "#354650",
																																																						"attack_arc": 0.75
																																																						},
																																																						{
																																																							"name": "Striker / Mountain Vault",
																																																							"short_name": "STRIKER",
																																																							"level": 10,
																																																							"max_hp": 103,
																																																							"damage": 11.6,
																																																							"speed": 2.65,
																																																							"reach": 1.63,
																																																							"attack_windup": 0.39,
																																																							"cooldown": 1.2,
																																																							"aggro": 22,
																																																							"stun": 0.22,
																																																							"gravity": 18.0,
																																																							"scale": 1.0,
																																																							"shell": "#66816d",
																																																							"eye": "#ed647b",
																																																							"metallic": 0.35,
																																																							"arm_size": [
																																																								0.275,
																																																								0.7,
																																																								0.28
																																																								],
																																																								"visor_width": 0.345,
																																																								"enrage_at": 0.25,
																																																								"enrage_speed": 1.07,
																																																								"enrage_damage": 1.0,
																																																								"enrage_windup": 0.95,
																																																								"patrol_radius": 2.2,
																																																								"patrol_speed": 0.84,
																																																								"recovery": 0.9,
																																																								"telegraph_color": "#ffcf82",
																																																								"armor_color": "#354650",
																																																								"attack_arc": 0.75
																																																								},
																																																								{
																																																									"name": "Warden / Mountain Vault",
																																																									"short_name": "WARDEN",
																																																									"level": 10,
																																																									"max_hp": 290,
																																																									"damage": 24.0,
																																																									"speed": 3.05,
																																																									"reach": 2.1,
																																																									"attack_windup": 0.72,
																																																									"cooldown": 1.65,
																																																									"aggro": 22,
																																																									"stun": 0.18,
																																																									"gravity": 18.0,
																																																									"scale": 1.5,
																																																									"shell": "#66816d",
																																																									"eye": "#ff934e",
																																																									"metallic": 0.58,
																																																									"arm_size": [
																																																										0.31,
																																																										0.7,
																																																										0.28
																																																										],
																																																										"visor_width": 0.38,
																																																										"enrage_at": 0.48,
																																																										"enrage_speed": 1.25,
																																																										"enrage_damage": 1.25,
																																																										"enrage_windup": 0.8,
																																																										"patrol_radius": 2.7,
																																																										"patrol_speed": 0.98,
																																																										"recovery": 1.0,
																																																										"telegraph_color": "#ffcf82",
																																																										"armor_color": "#354650",
																																																										"attack_arc": 1.0
																																																										}
																																																										],
																																																										[
																																																											{
																																																												"name": "Sentinel / The Resonance Chamber",
																																																												"short_name": "SENTINEL",
																																																												"level": 11,
																																																												"max_hp": 99,
																																																												"damage": 11.5,
																																																												"speed": 2.275,
																																																												"reach": 1.55,
																																																												"attack_windup": 0.46,
																																																												"cooldown": 1.3,
																																																												"aggro": 22,
																																																												"stun": 0.22,
																																																												"gravity": 18.0,
																																																												"scale": 1.0,
																																																												"shell": "#a88762",
																																																												"eye": "#ed647b",
																																																												"metallic": 0.35,
																																																												"arm_size": [
																																																													0.24,
																																																													0.7,
																																																													0.28
																																																													],
																																																													"visor_width": 0.31,
																																																													"enrage_at": 0.25,
																																																													"enrage_speed": 1.07,
																																																													"enrage_damage": 1.0,
																																																													"enrage_windup": 0.95,
																																																													"patrol_radius": 1.7,
																																																													"patrol_speed": 0.7,
																																																													"recovery": 0.8,
																																																													"telegraph_color": "#ffcf82",
																																																													"armor_color": "#354650",
																																																													"attack_arc": 0.75
																																																													},
																																																													{
																																																														"name": "Striker / The Resonance Chamber",
																																																														"short_name": "STRIKER",
																																																														"level": 11,
																																																														"max_hp": 108,
																																																														"damage": 12.1,
																																																														"speed": 2.675,
																																																														"reach": 1.63,
																																																														"attack_windup": 0.39,
																																																														"cooldown": 1.2,
																																																														"aggro": 22,
																																																														"stun": 0.22,
																																																														"gravity": 18.0,
																																																														"scale": 1.0,
																																																														"shell": "#a88762",
																																																														"eye": "#ed647b",
																																																														"metallic": 0.35,
																																																														"arm_size": [
																																																															0.275,
																																																															0.7,
																																																															0.28
																																																															],
																																																															"visor_width": 0.345,
																																																															"enrage_at": 0.25,
																																																															"enrage_speed": 1.07,
																																																															"enrage_damage": 1.0,
																																																															"enrage_windup": 0.95,
																																																															"patrol_radius": 2.2,
																																																															"patrol_speed": 0.84,
																																																															"recovery": 0.9,
																																																															"telegraph_color": "#ffcf82",
																																																															"armor_color": "#354650",
																																																															"attack_arc": 0.75
																																																															},
																																																															{
																																																																"name": "Warden / The Resonance Chamber",
																																																																"short_name": "WARDEN",
																																																																"level": 11,
																																																																"max_hp": 304,
																																																																"damage": 24.8,
																																																																"speed": 3.075,
																																																																"reach": 2.1,
																																																																"attack_windup": 0.72,
																																																																"cooldown": 1.65,
																																																																"aggro": 22,
																																																																"stun": 0.18,
																																																																"gravity": 18.0,
																																																																"scale": 1.5,
																																																																"shell": "#a88762",
																																																																"eye": "#ff934e",
																																																																"metallic": 0.58,
																																																																"arm_size": [
																																																																	0.31,
																																																																	0.7,
																																																																	0.28
																																																																	],
																																																																	"visor_width": 0.38,
																																																																	"enrage_at": 0.48,
																																																																	"enrage_speed": 1.25,
																																																																	"enrage_damage": 1.25,
																																																																	"enrage_windup": 0.8,
																																																																	"patrol_radius": 2.7,
																																																																	"patrol_speed": 0.98,
																																																																	"recovery": 1.0,
																																																																	"telegraph_color": "#ffcf82",
																																																																	"armor_color": "#354650",
																																																																	"attack_arc": 1.0
																																																																	}
																																																																]
																																																															]
																																																															
