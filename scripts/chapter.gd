extends Node3D
const DATA = preload("res://scripts/chapter_data.gd")
const Builder = preload("res://scripts/world_builder.gd")
const Player = preload("res://scripts/player.gd")
const Enemy = preload("res://scripts/enemy.gd")
const Marker = preload("res://scripts/marker.gd")
const Mobile = preload("res://sripts/mobile_controls.gd")
const G = preload("res://scripts/geometry.gd")
const Sound = preload("res://scripts/soundscape.gd")
var sound: Node
var challenge: Dictionary
var optional_cache := false
var run_time := 0.0
var hit_count := 0
var last_hint_time := 0.0
var guidance: Label
var record_label: Label
var cache_label: Label
@export_range(0,11) var chapter_index := 0
var data: Dictionary
var player: CharacterBody3D
var markers: Array[Node3D] = []
var collected := 0
var defeated := 0
var briefing_done := false
var enemies_spawned := false
var finished := false
var dialogue_open := false
var overlay_open := false
var mission: Label
var prompt: Label
var location_label: Label
var hp_bar: ProgressBar
var energy_bar: ProgressBar
var strain_bar: ProgressBar
var indicator: Label
var dialogue_panel: PanelContainer
var dialogue_text: Label
var dialogue_title: Label
var dialogue_button: Button
var mobile: Control
var overlay: VBoxContainer
var overlay_title: Label
var overlay_detail: Label
var overlay_retry: Button
var continuation: Callable
var closest: Node3D
var hit_flash: float = 0
var combat_message := ""

func _ready() -> void:
	Campaign.chapter = chapter_index
	data = DATA.chapter(chapter_index)
	challenge = CHALLENGES[chapter_index]
	Builder.build(self,data,chapter_index)
	Builder.decorate(self,chapter_index)
	sound = Sound.new()
	sound.district = chapter_index
	add_child(sound)
	player = Player.new()
	player.name = "Ren"
	player.ability = data.ability
	player.chapter_index = chapter_index
	add_child(player)
	player.position = Vector3(0,0.15,25)
	player.attacked.connect(_on_attack)
	player.died.connect(_on_death)
	player.sound_requested.connect(sound.play)
	_spawn_marker("guide",data.guide,Vector3(0,0,20),Color("#67cddf"))
	for i in range(data.items):
		_spawn_marker("item","%s %d" % [data.item,i+1],DATA.item_position(chapter_index,i),Color(data.color),i)
		_spawn_marker("cache",str(challenge.cache.title),G.vec3(challenge.cache.position),Color(challenge.cache.tint))
		_spawn_marker("exit","Exit relay",Vector3(0,0,-25),Color("#ffd29d"))
		_build_ui()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Campaign.mobile_controls else Input.MOUSE_MODE_CAPTURED
		
func _spawn_marker(kind: String, caption: String, pos: Vector3, color: Color, item_index: int = 0) -> void:
	var node := Marker.new()
	node.kind = kind
	node.caption = caption
	node.tint = color
	node.district = chapter_index
	node.item_index = item_index
	add_child(node)
	node.position = posmarkers.append(node)
			
func _spawn_enemies() -> void:
	if enemies_spawned:
		return
		enemies_spawned = true
		for i in range(data.foes):
			_spawn_enemy(DATA.enemy_position(chapter_index,i),false,i%2)
			if data.boss:
				_spawn_enemy(Vector3(0,0,-21),true,0)
							
func _spawn_enemy(pos: Vector3, boss: bool, variant: int) -> void:
	var enemy := Enemy.new()
	enemy.player = player
	enemy.boss = boss
	enemy.variant = variant
	enemy.level = chapter_index
	add_child(enemy)
	enemy.position = pos+Vector3(0,0.1,0)
	enemy.defeated.connect(_enemy_down)
	enemy.phase_changed.connect(func():
		if boss:
			sound.play("phase")
			_notice(str(challenge.messages.boss))
			)
										
func _enemy_down() -> void:
	defeated += 1
	player.restore()
	combat_message = "Guardian defeated  energy restored"
	hit_flash = 2.0
											
func _on_attack(origin: Vector3, direction: Vector3, damage: float, radius: float) -> void:
	var hit := false
	for enemy in get_tree().get_nodes_in_group("foes"):
		if not is_instance_valid(enemy):
			continue
			var offset: Vector3 = enemy.global_position-origin
			offset.y = 0
			if not enemy.active:
				continue
				if offset.length() <= radius and (offset.length() < 1.0 or direction.dot(offset.normalized()) > -0.1):
					enemy.take_damage(damage)
					hit_count += 1
					hit = true
					if hit:
						sound.play("strike")
						combat_message = "Hit  +%d" % int(damage)
						hit_flash = 0.65
																	
func _process(delta: float) -> void:
	if not is_instance_valid(player):
		return
		if Input.is_action_just_pressed("pause"):
			if dialogue_open:
				_end_dialogue()
			elif not finished and player.health > 0:
				_pause(not overlay_open)
				if Input.is_action_just_pressed("interact") and not overlay_open:
					if dialogue_open:
						_end_dialogue()
					elif is_instance_valid(closest):
						_interact(closest)
						if not player.locked and not finished:
							run_time += delta
							hit_flash = maxf(0,hit_flash-delta)
							_update_hud()
							_update_navigation()
							if player.position.y < -5:
								player.position = Vector3(0,0.2,25)
																											
func _update_hud() -> void:
	hp_bar.value = player.health
	energy_bar.value = player.energy
	strain_bar.value = player.strain
	if finished:
		mission.text = "Chapter complete"
	elif not briefing_done:
		mission.text = "Meet %s  follow the cyan marker" % data.guide
	elif collected < data.items:
		mission.text = "Recover %s: %d / %d" % [data.item.to_lower(),collected,data.items]
	elif defeated < _total_foes():
		mission.text = "Clear guardians: %d / %d" % [defeated,_total_foes()]
	else:
		mission.text = "Reach the exit relay"
		indicator.text = "SURGE ACTIVE" if player.surge_time > 0 else ("SURGE READY [Q]" if player.ability>=2 and player.energy>=35 else ("DODGE [Ctrl]   ATTACK [F / LMB]" if player.ability>=1 else "Explore and interact"))
		closest = null
		var distance := 2.6
		for m in markers:
			if not is_instance_valid(m) or not m.active:
				continue
				var d := player.global_position.distance_to(m.global_position)
				if d < distance:
					closest = m
					distance = d
					if not dialogue_open and not overlay_open:
						prompt.text = ("USE" if Campaign.mobile_controls else "[E]") + "  " + closest.caption if is_instance_valid(closest) else (combat_message if hit_flash > 0 else "")
																																					
func _total_foes() -> int:
	return data.foes + (1 if data.boss else 0)
																																						
func _interact(m: Node3D) -> void:
	if dialogue_open or finished or not is_instance_valid(m) or not m.active:
		return
		match m.kind:
			"guide":
				if briefing_done:
					_notice(str(challenge.hud.search_hint))
					return
					_dialogue(data.guide,str(data.intro)+" "+str(data.briefing_lines[0].text),func():
						briefing_done = true
						_spawn_enemies()
						)
			"item":
				if not briefing_done:
						_notice("Speak to "+data.guide+" first.")
						returnm.active = false
						m.hide()
						collected += 1
						sound.play("pickup")
						player.restore()
						_notice(str(challenge.messages.collect))
			"cache":
					if optional_cache:
							return
							optional_cache = true
							m.active = false
							m.hide()
							player.health = minf(100,player.health+float(challenge.cache.reward_health))
							player.energy = minf(100,player.energy+float(challenge.cache.reward_energy))
							sound.play("pickup")
							_notice(str(challenge.messages.cache))
			"exit":
							if not briefing_done or collected < data.items or defeated < _total_foes():
								_notice(str(challenge.messages.exit_locked))
								return
								_dialogue("Ren Akamori",data.outro,_complete)
																																																		
func _notice(message: String) -> void:
	combat_message = message
	hit_flash = 2.0
																																																			
func _dialogue(speaker: String, line: String, callback: Callable) -> void:
	dialogue_open = true
	continuation = callback
	dialogue_title.text = speaker
	dialogue_text.text = line
	dialogue_panel.show()
	sound.play("dialogue")
	_lock(true)
																																																				
func _end_dialogue() -> void:
	if not dialogue_open:
		return
		dialogue_open = false
		dialogue_panel.hide()
		_lock(false)
		if continuation.is_valid():
			continuation.call()
			continuation = Callable()
																																																							
func _complete() -> void:
	finished = true
	Campaign.finish_chapter()
	var earned := Campaign.record_run(chapter_index,run_result())
	sound.play("unlock")
	overlay_title.text = "CAMPAIGN COMPLETE" if chapter_index == 11 else "CHAPTER COMPLETE"
	overlay_detail.text = "%s\n%s rank  %.1fs  %d new awards  Combo %d\n%s" % [data.title,run_rank(),run_time,earned.size(),player.best_combo,challenge.messages.record]
	overlay_retry.text = "Return to menu" if chapter_index == 11 else "Next chapter"
	_show_overlay()
																																																								
func _on_death() -> void:
	sound.play("hurt")
	overlay_title.text = "SIGNAL LOST"
	overlay_detail.text = "Restart this chapter from the beginning."
	overlay_retry.text = "Restart chapter"
	_show_overlay()
																																																									
func _lock(value: bool) -> void:
	player.locked = valuemobile.reset()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value or Campaign.mobile_controls else Input.MOUSE_MODE_CAPTURED
	mobile.visible = Campaign.mobile_controls and not value
func _show_overlay() -> void:
	overlay_open = true
	overlay.show()
	_lock(true)
																																																											
func _pause(value: bool) -> void:
	overlay_open = value
	overlay.visible = value
	if value:
		overlay_title.text = "PAUSED"
		overlay_detail.text = "Esc to resume"
		overlay_retry.text = "Resume"
		_lock(value)
																																																													
func _overlay_action() -> void:
	if finished:
		if chapter_index == 11:
			Campaign.menu()
		else:
			Campaign.start_chapter(chapter_index+1)
	elif player.health <= 0:
		Campaign.start_chapter(chapter_index)
	else:
		_pause(false)
																																																																			
func _build_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var root := Control.new()
	canvas.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top := VBoxContainer.new()
	root.add_child(top)
	top.position = Vector2(24,16)
	location_label = Label.new()
	location_label.text = "CH %02d  /  %s" % [chapter_index+1,data.zone.to_upper()]
	location_label.add_theme_color_override("font_color",Color("#93cfdc"))
	top.add_child(location_label)
	mission = Label.new()
	mission.add_theme_font_size_override("font_size",22)
	top.add_child(mission)
	hp_bar = _bar(top,"HEALTH",Color("#dc7377"))
	energy_bar = _bar(top,"ENERGY",Color("#63cdda"))
	strain_bar = _bar(top,"STRAIN",Color("#ae8bdf"))
	indicator = Label.new()
	top.add_child(indicator)
	guidance = Label.new()
	guidance.add_theme_color_override("font_color",Color("#c8eaf0"))
	top.add_child(guidance)
	cache_label = Label.new()
	top.add_child(cache_label)
	record_label = Label.new()
	record_label.add_theme_font_size_override("font_size",14)
	top.add_child(record_label)
	prompt = Label.new()
	root.add_child(prompt)
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.offset_left = -350
	prompt.offset_right = 350
	prompt.offset_top = -235 if Campaign.mobile_controls else -100
	prompt.offset_bottom = -195 if Campaign.mobile_controls else -65
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size",22)
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pause_button := Button.new()
	root.add_child(pause_button)
	pause_button.text = "II"
	pause_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pause_button.offset_left = -80
	pause_button.offset_right = -20
	pause_button.offset_top = 20
	pause_button.offset_bottom = 64
	pause_button.pressed.connect(func():
		if not dialogue_open and not finished and player.health>0:
			_pause(not overlay_open)
	)
	mobile = Mobile.new()
	mobile.player = playerroot.add_child(mobile)
	mobile.visible = Campaign.mobile_controls
	dialogue_panel = PanelContainer.new()
	root.add_child(dialogue_panel)
	dialogue_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	dialogue_panel.offset_left = -440
	dialogue_panel.offset_right = 440
	dialogue_panel.offset_top = -240
	dialogue_panel.offset_bottom = -25
	var stack := VBoxContainer.new()
	dialogue_panel.add_child(stack)
	dialogue_title = Label.new()
	dialogue_title.add_theme_font_size_override("font_size",24)
	stack.add_child(dialogue_title)
	dialogue_text = Label.new()
	dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_text.custom_minimum_size = Vector2(820,95)
	dialogue_text.add_theme_font_size_override("font_size",20)
	stack.add_child(dialogue_text)
	dialogue_button = Button.new()
	dialogue_button.text = "Continue   [E]"
	dialogue_button.pressed.connect(_end_dialogue)
	stack.add_child(dialogue_button)
	dialogue_panel.hide()
	overlay = VBoxContainer.new()
	root.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	overlay.offset_left = -250
	overlay.offset_right = 250
	overlay.offset_top = -150
	overlay.offset_bottom = 150
	overlay.add_theme_constant_override("separation",16)
	overlay_title = Label.new()
	overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_title.add_theme_font_size_override("font_size",32)
	overlay.add_child(overlay_title)
	overlay_detail = Label.new()
	overlay_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay.add_child(overlay_detail)
	overlay_retry = Button.new()
	overlay_retry.custom_minimum_size.y = 52
	overlay_retry.pressed.connect(_overlay_action)
	overlay.add_child(overlay_retry)
	var menu_button := Button.new()
	menu_button.text = "Main menu"
	menu_button.custom_minimum_size.y = 52
	menu_button.pressed.connect(Campaign.menu)
	overlay.add_child(menu_button)
	overlay.hide()
																																																																						
func _bar(parent: VBoxContainer, label_value: String, tint: Color) -> ProgressBar:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var label := Label.new()
	label.text = label_value
	label.custom_minimum_size.x = 72
	row.add_child(label)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(160,13)
	bar.show_percentage = false
	bar.value = 100
	var style := StyleBoxFlat.new()
	style.bg_color = tintbar.add_theme_stylebox_override("fill",style)
	row.add_child(bar)
	return bar
																																																																							# The closest required objective is displayed as a relative camera bearing.
func _objective_target() -> Node3D:
	var selected: Node3D
	var distance := INF
	var needed := "guide" if not briefing_done else ("item" if collected<data.items else ("enemy" if defeated<_total_foes() else "exit"))
	if needed=="enemy":
		for enemy in get_tree().get_nodes_in_group("foes"):
			if is_instance_valid(enemy) and enemy.active:
				var d: float = player.global_position.distance_to(enemy.global_position)
				if d < distance:
					distance = d
					selected = enemy
				else:
					for marker in markers:
						if is_instance_valid(marker) and marker.active and marker.kind==needed:
							var d: float = player.global_position.distance_to(marker.global_position)
							if d < distance:
								distance = d
								selected = marker
								return selected
																																																																																
func _update_navigation() -> void:
	if not is_instance_valid(guidance):
		return
		cache_label.text = "Optional cache: recovered" if optional_cache else "Optional cache: not yet recovered"
		var seconds := int(run_time)
		record_label.text = "Time %02d:%02d    combo %d    best %d" % [seconds/60,seconds%60,player.combo,player.best_combo]
		var target := _objective_target()
		var text_value := ""
		if is_instance_valid(target) and not finished:
			var relative: Vector3 = target.global_position-player.global_position
			relative.y = 0
			var distance := relative.length()
			var local := relative.rotated(Vector3.UP,-player.yaw)
			var bearing: String = challenge.navigation.ahead
			if distance < float(challenge.navigation.near_distance):
				bearing = str(challenge.navigation.arrival)
			elif local.z > 0 and absf(local.z)>absf(local.x):
				bearing = str(challenge.navigation.behind)
			elif absf(local.x)>absf(local.z)*float(challenge.navigation.bearing_threshold):
				bearing = str(challenge.navigation.right if local.x>0 else challenge.navigation.left)
				text_value = "%s  %.0f m" % [bearing,distance]
				guidance.text = text_value if Campaign.settings.show_tips else ""
				for marker in markers:
					if is_instance_valid(marker):
						marker.set_highlighted(marker == closest)
						if Campaign.settings.show_tips and not player.locked and run_time-last_hint_time>float(challenge.timers.hint_interval):
							last_hint_time = run_time
							_notice(str(challenge.hud.search_hint if collected<data.items else challenge.hud.exit_hint))
																																																																																									
func run_result() -> Dictionary:
	return {
		"complete":1,
		"time":run_time,
		"health":player.health,
		"items":collected,
		"foes":defeated,
		"combo":player.best_combo,
		"hits":hit_count,
		"cache":optional_cache,
		"bonus":int(challenge.cache.bonus_score) if optional_cache else 0,
		"rank":run_rank()
		}
																																																																																											
	const CHALLENGES = [
		{
			"cache": {
				"title": "Rainline Station field cache",
				"position": [
					9.0,
					0.0,
					16.0
					],
					"tint": "#426d91",
					"reward_health": 12.0,
					"reward_energy": 30.0,
					"bonus_score": 50,
					"clue": "The signal cabinet shows a pulse at 03 seconds per cycle"
					},
					"hud": {
						"title": "Investigate the vanished night train",
						"intro_hint": "I followed the sound through the old service tunnels.",
						"search_hint": "The fragments are part of a network. Keep them together.",
						"exit_hint": "We can learn what this power wants without giving in to it.",
						"danger": 1,
						"timer_target": 130.0,
						"health_target": 80,
						"briefing": "Meet your contact",
						"recover": "Recover objective objects",
						"clear": "Clear guardians",
						"exit": "Use the exit relay"
						},
						"messages": {
							"collect": "Signal fragment recovered",
							"locked": "Speak with Mina Vale before recovery",
							"cache": "Rainline Station cache secured",
							"boss": "Rainline Station warden entered overdrive",
							"exit_locked": "Complete the required objectives. The optional cache is not mandatory.",
							"finish": "Rainline Station cleared",
							"record": "Run record and awards saved"
							},
							"timers": {
								"hint_interval": 18.0,
								"notice_duration": 2.1,
								"hit_duration": 0.65,
								"cache_duration": 3.4
								},
								"rank": {
									"target_time": 130.0,
									"target_health": 80,
									"target_combo": 2,
									"base_reward": 100,
									"perfect_bonus": 125
									},
									"navigation": {
										"bearing_threshold": 0.24,
										"vertical_offset": 2.0,
										"near_distance": 3.0,
										"far_distance": 22.0,
										"arrival": "Close to objective",
										"ahead": "Ahead",
										"left": "Left",
										"right": "Right",
										"behind": "Behind"
										}
										},
										{
											"cache": {
												"title": "Glassmarket field cache",
												"position": [
													-9.0,
													0.0,
													.0
													],
													"tint": "#d88d50",
													"reward_health": 12.0,
													"reward_energy": 30.0,
													"bonus_score": 60,
													"clue": "The missing deliveries were redirected by the Directorate"
													},
													"hud": {
														"title": "Recover supplies without losing the courier",
														"intro_hint": "The market needs a safe route more than another fight.",
														"search_hint": "Look for the seals on the supply cases.",
														"exit_hint": "Take the cargo route once the guardians are gone.",
														"danger": 1,
														"timer_target": 152.0,
														"health_target": 77,
														"briefing": "Meet your contact",
														"recover": "Recover objective objects",
														"clear": "Clear guardians",
														"exit": "Use the exit relay"
														},
														"messages": {
															"collect": "Supply case recovered",
															"locked": "Speak with Ivo Strand before recovery",
															"cache": "Glassmarket cache secured",
															"boss": "Glassmarket warden entered overdrive",
															"exit_locked": "Complete the required objectives. The optional cache is not mandatory.",
															"finish": "Glassmarket cleared",
															"record": "Run record and awards saved"
															},
															"timers": {
																"hint_interval": 18.5,
																"notice_duration": 2.1,
																"hit_duration": 0.65,
																"cache_duration": 3.4
																},
																"rank": {
																	"target_time": 152.0,
																	"target_health": 77,
																	"target_combo": 3,
																	"base_reward": 140,
																	"perfect_bonus": 137
																	},
																	"navigation": {
																		"bearing_threshold": 0.24,
																		"vertical_offset": 2.0,
																		"near_distance": 3.0,
																		"far_distance": 22.0,
																		"arrival": "Close to objective",
																		"ahead": "Ahead",
																		"left": "Left",
																		"right": "Right",
																		"behind": "Behind"
																		}
																		},
																		{
																			"cache": {
																				"title": "Floodgate Works field cache",
																				"position": [
																					9.0,
																					0.0,
																					.0
																					],
																					"tint": "#398c88",
																					"reward_health": 12.0,
																					"reward_energy": 30.0,
																					"bonus_score": 70,
																					"clue": "The pressure sensors reveal an artificial interference"
																					},
																					"hud": {
																						"title": "Restore the flood controls",
																						"intro_hint": "Keep clear of the outer conduits while the pressure rises.",
																						"search_hint": "Each recovered cell gives the control system a stable reading.",
																						"exit_hint": "The water needs time to settle after the pumps restart.",
																						"danger": 1,
																						"timer_target": 174.0,
																						"health_target": 74,
																						"briefing": "Meet your contact",
																						"recover": "Recover objective objects",
																						"clear": "Clear guardians",
																						"exit": "Use the exit relay"
																						},
																						"messages": {
																							"collect": "Control cell recovered",
																							"locked": "Speak with Mina Vale before recovery",
																							"cache": "Floodgate Works cache secured",
																							"boss": "Floodgate Works warden entered overdrive",
																							"exit_locked": "Complete the required objectives. The optional cache is not mandatory.",
																							"finish": "Floodgate Works cleared",
																							"record": "Run record and awards saved"
																							},
																							"timers": {
																								"hint_interval": 19.0,
																								"notice_duration": 2.1,
																								"hit_duration": 0.65,
																								"cache_duration": 3.4
																								},
																								"rank": {
																									"target_time": 174.0,
																									"target_health": 74,
																									"target_combo": 3,
																									"base_reward": 180,
																									"perfect_bonus": 149
																									},
																									"navigation": {
																										"bearing_threshold": 0.24,
																										"vertical_offset": 2.0,
																										"near_distance": 3.0,
																										"far_distance": 22.0,
																										"arrival": "Close to objective",
																										"ahead": "Ahead",
																										"left": "Left",
																										"right": "Right",
																										"behind": "Behind"
																										}
																										},
																										{
																											"cache": {
																												"title": "Civic Archive field cache",
																												"position": [
																													-9.0,
																													0.0,
																													.0
																													],
																													"tint": "#9a765a",
																													"reward_health": 12.0,
																													"reward_energy": 30.0,
																													"bonus_score": 80,
																													"clue": "Three researchers signed the original containment plan"
																													},
																													"hud": {
																														"title": "Expose the origin of the signal",
																														"intro_hint": "I catalogued these records before the Directorate locked the building.",
																														"search_hint": "The drives are the only complete copies.",
																														"exit_hint": "The first guardian knows how to read the resonance.",
																														"danger": 2,
																														"timer_target": 196.0,
																														"health_target": 71,
																														"briefing": "Meet your contact",
																														"recover": "Recover objective objects",
																														"clear": "Clear guardians",
																														"exit": "Use the exit relay"
																														},
																														"messages": {
																															"collect": "Archive drive recovered",
																															"locked": "Speak with Dr. Sorin Voss before recovery",
																															"cache": "Civic Archive cache secured",
																															"boss": "Civic Archive warden entered overdrive",
																															"exit_locked": "Complete the required objectives. The optional cache is not mandatory.",
																															"finish": "Civic Archive cleared",
																															"record": "Run record and awards saved"
																															},
																															"timers": {
																																"hint_interval": 19.5,
																																"notice_duration": 2.1,
																																"hit_duration": 0.65,
																																"cache_duration": 3.4
																																},
																																"rank": {
																																	"target_time": 196.0,
																																	"target_health": 71,
																																	"target_combo": 4,
																																	"base_reward": 220,
																																	"perfect_bonus": 161
																																	},
																																	"navigation": {
																																		"bearing_threshold": 0.24,
																																		"vertical_offset": 2.0,
																																		"near_distance": 3.0,
																																		"far_distance": 22.0,
																																		"arrival": "Close to objective",
																																		"ahead": "Ahead",
																																		"left": "Left",
																																		"right": "Right",
																																		"behind": "Behind"
																																		}
																																		},
																																		{
																																			"cache": {
																																				"title": "Spire Rooftops field cache",
																																				"position": [
																																					9.0,
																																					0.0,
																																					.0
																																					],
																																					"tint": "#788ecb",
																																					"reward_health": 12.0,
																																					"reward_energy": 30.0,
																																					"bonus_score": 90,
																																					"clue": "The relays can feed the city's emergency network"
																																					},
																																					"hud": {
																																						"title": "Disable the false broadcasts",
																																						"intro_hint": "The antenna lights are cycling out of sequence.",
																																						"search_hint": "Recover the keys before disabling the patrol.",
																																						"exit_hint": "We must return emergency broadcasts to the public.",
																																						"danger": 2,
																																						"timer_target": 218.0,
																																						"health_target": 68,
																																						"briefing": "Meet your contact",
																																						"recover": "Recover objective objects",
																																						"clear": "Clear guardians",
																																						"exit":"Use the exit relay"
																																						},
																																						"messages":{
																																						"collect": "Relay key recovered",
																																						"locked": "Speak with Ivo Strand before recovery",
																																						"cache": "Spire Rooftops cache secured",
																																						"boss": "Spire Rooftops warden entered overdrive",
																																						"exit_locked": "Complete the required objectives. The optional cache is not mandatory.",
																																						"finish": "Spire Rooftops cleared",
																																						"record": "Run record and awards saved"
																																						},
																																						"timers": {
																																							"hint_interval": 20.0,
																																							"notice_duration": 2.1,
																																							"hit_duration": 0.65,
																																							"cache_duration": 3.4
																																							},
																																							"rank": {
																																								"target_time": 218.0,
																																								"target_health": 68,
																																								"target_combo": 4,
																																								"base_reward": 260,
																																								"perfect_bonus": 173
																																								},
																																								"navigation": {
																																									"bearing_threshold": 0.24,
																																									"vertical_offset": 2.0,
																																									"near_distance": 3.0,
																																									"far_distance": 22.0,
																																									"arrival": "Close to objective",
																																									"ahead": "Ahead",
																																									"left": "Left",
																																									"right": "Right",
																																									"behind": "Behind"
																																									}
																																									},
																																									{
																																										"cache": {
																																											"title": "Old Ironworks field cache",
																																											"position": [
																																												-9.0,
																																												0.0,
																																												12.0
																																												],
																																												"tint": "#cf7254",
																																												"reward_health": 12.0,
																																												"reward_energy": 30.0,
																																												"bonus_score": 100,
																																												"clue": "Cooling controls prevent resonance overload"
																																												},
																																												"hud": {
																																													"title": "Stop the synthetic guardians",
																																													"intro_hint": "Those machines respond to living energy.",
																																													"search_hint": "Regulators are designed to prevent a runaway core.",
																																													"exit_hint": "The prototype cannot be allowed to cross the service gate.",
																																													"danger": 2,
																																													"timer_target": 240.0,
																																													"health_target": 65,
																																													"briefing": "Meet your contact",
																																													"recover": "Recover objective objects",
																																													"clear": "Clear guardians",
																																													"exit": "Use the exit relay"
																																													},
																																													"messages": {
																																														"collect": "Regulator core recovered",
																																														"locked": "Speak with Mina Vale before recovery",
																																														"cache": "Old Ironworks cache secured",
																																														"boss": "Old Ironworks warden entered overdrive",
																																														"exit_locked": "Complete the required objectives. The optional cache is not mandatory.",
																																														"finish": "Old Ironworks cleared",
																																														"record": "Run record and awards saved"
																																														},
																																														"timers": {
																																															"hint_interval": 20.5,
																																															"notice_duration": 2.1,
																																															"hit_duration": 0.65,
																																															"cache_duration": 3.4
																																															},
																																															"rank":{       
																																																"target_time": 240.0,
																																																"target_health": 65,
																																																"target_combo": 4,
																																																"base_reward": 300,
																																																"perfect_bonus": 185
																																																},
																																																"navigation": {
																																																"bearing_threshold": 0.24,
																																																"vertical_offset": 2.0,
																																																"near_distance": 3.0,
																																																"far_distance": 22.0,
																																																"arrival": "Close to objective",
																																																"ahead": "Ahead",
																																																"left": "Left",
																																																"right": "Right",
																																																"behind": "Behind"
																																																},
																																																"cache": {
																																																	"title": "Transit Labyrinth field cache",
																																																	"position": [
																																																		9.0,.0,
																																																		16.0
																																																		],
																																																		"tint": "#8274b9",
																																																		"reward_health": 12.0,
																																																		"reward_energy": 30.0,
																																																		"bonus_s core": 110,
																																																		"clue": "The beacons project a reliable route"
																																																		},
																																																		"hud": {
																																																			"title": "Find a safe route through distortion",
																																																			"intro_hint": "Ignore any voice that a22s22ks you to abandon the beacons.",
																																																			"search_hint": "Th22e recovery network will bring you back to a stable reading.",
																																																			"exit_hint": "Control the echo rather than fighting your own thoughts.",
																																																			"danger": 3,
																																																			"timer_target": 262.0,
																																																			"health_target": 62,
																																																			"briefing": "Meet your contact",
																																																			"recover": "Recover objective objects",
																																																			"clear": "Clear guardians",
																																																			"exit": "Use the exit relay"
																																																			},
																																																			"messages": {
																																																				"collect": "Recovery beacon recovered",
																																																				"locked": "Speak with Dr. Sorin Voss before recovery",
																																																				"cache": "Transit Labyrinth cache secured",
																																																				"boss": "Transit Labyrinth warden entered overdrive",
																																																				"exit_locked": "Complete the required objectives. The optional cache is not mandatory.",
																																																				"finish": "Transit Labyrinth cleared",
																																																				"record": "Run record and awards saved"
																																																				},
																																																				"times":{
																																																				"hint_interval": 21.0,
																																																				"notice_duration": 2.1,
																																																				"hit_duration": 0.65,
																																																				"cache_duration": 3.4
																																																				},
																																																				"rank": {
																																																					"target_time": 262.0,
																																																					"target_health": 62,
																																																					"target_combo": 5,
																																																					"base_reward": 340,
																																																					"perfect_bonus": 197
																																																					},
																																																					"navigation": {
																																																						"bearing_threshold": 0.24,
																																																						"vertical_offset": 2.0,
																																																						"near_distance": 3.0,
																																																						"far_distance": 22.0,
																																																						"arrival": "Close to objective",
																																																						"ahead": "Ahead",
																																																						"left": "Left",
																																																						"right": "Right",
																																																						"behind": "Behind"
																																																								}
																																																								},
																																																								{
																																																									"cache": {
																																																										"title": "Saltwater Pier field cache",
																																																										"position": [
																																																											-9.0,
																																																											0.0,
																																																											14.0
																																																											],
																																																											"tint": "#58a5bb",
																																																											"reward_health": 12.0,
																																																											"reward_energy": 30.0,
																																																											"bonus_score": 120,
																																																											"clue": "The flares signal a vessel outside the breakwater"
																																																											},
																																																											"hud": {
																																																												"title": "Make the rescue route safe",
																																																												"intro_hint": "The rescue crew can see the lighthouse from offshore.",
																																																												"search_hint": "Each flare marks a clearance lane.",
																																																												"exit_hint": "The cargo route must be clear before the rescue can proceed.",
																																																												"danger": 3,
																																																												"timer_target": 284.0,
																																																												"health_target": 59,
																																																												"briefing": "Meet your contact",
																																																												"recover": "Recover objective objects",
																																																												"clear": "Clear guardians",
																																																												"exit": "Use the exit relay"
																																																												},
																																																												"messages": {
																																																													"collect": "Emergency flare recovered",
																																																													"locked": "Speak with Ivo Strand before recovery",
																																																													"cache": "Saltwater Pier cache secured",
																																																													"boss": "Saltwater Pier warden entered overdrive",
																																																													"exit_locked": "Complete the required objectives. The optional cache is not mandatory.",
																																																													"finish": "Saltwater Pier cleared",
																																																													"record": "Run record and awards saved"
																																																													},
																																																													"timers": {
																																																														"hint_interval": 21.5,
																																																														"notice_duration": 2.1,
																																																														"hit_duration": 0.65,
																																																														"cache_duration": 3.4
																																																														},
																																																														"rank": {
																																																															"target_time": 284.0,
																																																															"target_health": 59,
																																																															"target_combo": 5,
																																																															"base_reward": 380,
																																																															"perfect_bonus": 209
																																																															},
																																																															"navigation": {
																																																																"bearing_threshold": 0.24,
																																																																"vertical_offset": 2.0,
																																																																"near_distance": 3.0,
																																																																"far_distance": 22.0,
																																																																"arrival": "Close to objective",
																																																																"ahead": "Ahead",
																																																																"left": "Left",
																																																																"right": "Right",
																																																																"behind": "Behind"
																																																																}
																																																																},
																																																																{
																																																																	"cache": {
																																																																		"title": "Weather Observatory field cache",
																																																																		"position": [
																																																																			9.0,
																																																																			0.0,
																																																																			12.0
																																																																			],
																																																																			"tint": "#97d4df",
																																																																			"reward_health": 12.0,
																																																																			"reward_energy": 30.0,
																																																																			"bonus_score": 130,
																																																																			"clue": "The lenses filter interference from the lower atmosphere"
																																																																			},
																																																																			"hud": {
																																																																				"title": "Locate the source of the echo",
																																																																				"intro_hint": "Calibration lenses separate a true signal from reflections.",
																																																																				"search_hint": "My instruments point beyond the city.",
																																																																				"exit_hint": "A warden is guarding the last working receiver.",
																																																																				"danger": 3,
																																																																				"timer_target": 306.0,
																																																																				"health_target": 56,
																																																																				"briefing": "Meet your contact",
																																																																				"recover": "Recover objective objects",
																																																																				"clear": "Clear guardians",
																																																																				"exit": "Use the exit relay"
																																																																				},
																																																																				"messages": {
																																																																					"collect": "Calibration lens recovered",
																																																																					"locked": "Speak with Celeste Ray before recovery",
																																																																					"cache": "Weather Observatory cache secured",
																																																																					"boss": "Weather Observatory warden entered overdrive",
																																																																					"exit_locked": "Complete the required objectives. The optional cache is not mandatory.",
																																																																					"finish": "Weather Observatory cleared",
																																																																					"record": "Run record and awards saved"
																																																																					},
																																																																					"timers": {
																																																																						"hint_interval": 22.0,
																																																																						"notice_duration": 2.1,
																																																																						"hit_duration": 0.65,
																																																																						"cache_duration": 3.4
																																																																						},
																																																																						"rank": {
																																																																							"target_time": 306.0,
																																																																							"target_health": 56,
																																																																							"target_combo": 5,
																																																																							"base_reward": 420,
																																																																							"perfect_bonus": 221
																																																																							},
																																																																							"navigation": {
																																																																								"bearing_threshold": 0.24,
																																																																								"vertical_offset": 2.0,
																																																																								"near_distance": 3.0,
																																																																								"far_distance": 22.0,
																																																																								"arrival": "Close to objective",
																																																																								"ahead": "Ahead",
																																																																								"left": "Left",
																																																																								"right": "Right",
																																																																								"behind": "Behind"
																																																																								}
																																																																								},
																																																																								{
																																																																									"cache": {
																																																																										"title": "Directorate Tower field cache",
																																																																										"position": [
																																																																											-9.0,
																																																																											0.0,
																																																																											16.0
																																																																											],
																																																																											"tint": "#bb659d",
																																																																											"reward_health": 12.0,
																																																																											"reward_energy": 30.0,
																																																																											"bonus_score": 140,
																																																																											"clue": "The tower broadcasts to an underground relay"
																																																																											},
																																																																											"hud": {
																																																																												"title": "Reclaim the city grid",
																																																																												"intro_hint": "The emergency grid is being held behind access locks.",
																																																																												"search_hint": "The access tokens can restore the local controls.",
																																																																												"exit_hint": "Do not let the command guardian reach the relay.",
																																																																												"danger": 4,
																																																																												"timer_target": 328.0,
																																																																												"health_trget": 53,
																																																																												"briefing": "Meet your contact",
																																																																												"recover": "Recover objective objects",
																																																																												"clear": "Clear guardians",
																																																																												"exit": "Use the exit relay"
																																																																												},
																																																																												"messages": {
																																																																													"collect": "Access token recovered",
																																																																													"locked": "Speak with Celeste Ray before recovery",
																																																																													"cache": "Directorate Tower cache secured",
																																																																													"boss": "Directorate Tower warden entered overdrive",
																																																																													"exit_locked": "Complete the required objectives. The optional cache is not mandatory.",
																																																																													"finish": "Directorate Tower cleared",
																																																																													"record": "Run record and awards saved"
																																																																													},
																																																																													"timers": {
																																																																														"hint_interval": 22.5,
																																																																														"notice_duration": 2.1,
																																																																														"hit_duration": 0.65,
																																																																														"cache_duration": 3.4
																																																																														},
																																																																														"rank": {
																																																																															"target_time": 328.0,
																																																																															"target_health": 53,
																																																																															"target_combo": 6,
																																																																															"base_reward": 460,
																																																																															"perfect_bonus": 233
																																																																															},
																																																																															"navigation": {
																																																																																"bearing_threshold": 0.24,
																																																																																"vertical_offset": 2.0,
																																																																																"near_distance": 3.0,
																																																																																"far_distance": 22.0,
																																																																																"arrival": "Close to objective",
																																																																																"ahead": "Ahead",
																																																																																"left": "Left",
																																																																																"right": "Right",
																																																																																"behind": "Behind"
																																																																																}
																																																																																},
																																																																																{
																																																																																	"cache": {
																																																																																		"title": "Mountain Vault field cache",
																																																																																		"position": [
																																																																																			9.0,
																																																																																			0.0,
																																																																																			14.0
																																																																																			],
																																																																																			"tint": "#7a9f83",
																																																																																			"reward_health": 12.0,
																																																																																			"reward_energy": 30.0,
																																																																																			"bonus_score": 150,
																																																																																			"clue": "every seal closes a different resonance channel"
																																																																																			},
																																																																																			"hud": {
																																																																																				"title": "Stabilize the containment vault",
																																																																																				"intro_hint": "The vault seals hold the resonance inside separate channels.",
																																																																																				"search_hint": "Recover all seals before reaching the gate.",
																																																																																				"exit_hint": "Containment is still possible.",
																																																																																				"danger": 4,
																																																																																				"timer_target": 350.0,
																																																																																				"health_target": 50,
																																																																																				"briefing": "Meet your contact",
																																																																																				"recover": "Recover objective objects",
																																																																																				"clear": "Clear guardians",
																																																																																				"exit": "Use the exit relay"
																																																																																				},
																																																																																				"messages": {
																																																																																					"collect": "Containment seal recovered",
																																																																																					"locked": "Speak with Dr. Sorin Voss before recovery",
																																																																																					"cache": "Mountain Vault cache secured",
																																																																																					"boss": "Mountain Vault warden entered overdrive",
																																																																																					"exit_locked": "Complete the required objectives. The optional cache is not mandatory.",
																																																																																					"finish": "Mountain Vault cleared",
																																																																																					"record": "Run record and awards saved"
																																																																																					},
																																																																																					"tiimers": {
																																																																																						"hint_interval": 23.0,
																																																																																						"notice_duration": 2.1,
																																																																																						"hit_duration": 0.65,
																																																																																						"cache_duration": 3.4
																																																																																						},
																																																																																						"rank": {
																																																																																							"target_time": 350.0,
																																																																																							"target_health": 50,
																																																																																							"target_combo": 6,
																																																																																							"base_reward": 500,
																																																																																							"perfect_bonus": 245
																																																																																							},
																																																																																							"navigation": {
																																																																																								"bearing_threshold": 0.24,
																																																																																								"vertical_offset": 2.0,
																																																																																								"near_distance": 3.0,
																																																																																								"far_distance": 22.0,
																																																																																								"arrival": "Close to objective",
																																																																																								"ahead": "Ahead",
																																																																																								"left": "Left",
																																																																																								"right": "Right",
																																																																																								"behind": "Behind"
																																																																																								}
																																																																																								},{
																																																																																									"cache": {
																																																																																										"title": "The Resonance Chamber field cache",
																																																																																										"position": [
																																																																																											-9.0,
																																																																																											0.0,
																																																																																											12.0
																																																																																											],
																																																																																											"tint": "#e9b782",
																																																																																											"reward_health": 12.0,
																																																																																											"reward_energy": 30.0,
																																																																																											"bonus_score": 160,
																																																																																											"clue": "The final anchor closes the last active channel"
																																																																																											},
																																																																																											"hud": {
																																																																																												"title": "Contain the resonance permanently",
																																																																																												"intro_hint": "The anchors can close the transmitter without destroying the tower.",
																																																																																												"search_hint": "Keep your own thoughts separate from the network.",
																																																																																												"exit_hint": "Once the guardian falls, use the final relay.",
																																																																																												"danger": 4,
																																																																																												"timer_target": 372.0,
																																																																																												"health_target": 47,
																																																																																												"briefing": "Meet your contact",
																																																																																												"recover": "Recover objective objects",
																																																																																												"clear": "Clear guardians",
																																																																																												"exit": "Use the exit relay"
																																																																																												},
																																																																																												"messages": {
																																																																																													"colect": "Resonance anchor recovered",
																																																																																													"locked": "Speak with Mina Vale before recovery",
																																																																																													"cache": "The Resonance Chamber cache secured",
																																																																																													"boss": "The Resonance Chamber warden entered overdrive",
																																																																																													"exit_locked": "Complete the required objectives. The optional cache is not mandatory.",
																																																																																													"finish": "The Resonance Chamber cleared",
																																																																																													"record": "Run record and awards saved"
																																																																																													},
																																																																																													"timers": {
																																																																																														"hint_interval": 23.5,
																																																																																														"notice_duration": 2.1,
																																																																																														"hit_duration": 0.65,
																																																																																														"cache_duration": 3.4
																																																																																														},
																																																																																														"rank": {
																																																																																															"target_time": 372.0,
																																																																																															"target_health": 47,
																																																																																															"target_combo": 6,
																																																																																															"base_reward": 540,
																																																																																															"perfect_bonus": 257
																																																																																															},
																																																																																															"navigation": {
																																																																																																"bearing_threshold": 0.24,
																																																																																																"vertical_offset": 2.0,
																																																																																																"near_distance": 3.0,
																																																																																																"far_distance": 22.0,
																																																																																																"arrival": "Close to objective",
																																																																																																"ahead": "Ahead",
																																																																																																"left": "Left",
																																																																																																"right": "Right",
																																																																																																"behind": "Behind"
																																																																																																}
																																																																																																}
																																																																																																]
																																																																																																
func run_rank() -> String:
	var checks := 0
	if run_time <= float(challenge.rank.target_time):
		checks += 1
		if player.health >= float(challenge.rank.target_health):
			checks += 1
			if player.best_combo >= int(challenge.rank.target_combo) or data.foes==0:
				checks += 1
				if optional_cache:
					checks += 1
					return ["C","B","A","A+","S"][checks]
