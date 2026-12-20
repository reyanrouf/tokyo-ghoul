extends Node
const SAVE_PATH = "user://veil_campaign.cfg"
var chapter: int = 0
var unlocked: int = 0
var completed: bool = false
var mobile_controls := false
var settings: Dictionary = DEFAULT_SETTINGS.duplicate(true)
var records: Dictionary = {}
var medals: Dictionary = {}
var lifetime_score := 0
signal progress_changed
signal settings_changed

func _ready() -> void:
	bind("move_forward", KEY_W)
	bind("move_back", KEY_S)
	bind("move_left", KEY_A)
	bind("move_right", KEY_D)
	bind("sprint", KEY_SHIFT)
	bind("jump", KEY_SPACE)
	bind("interact", KEY_E)
	bind("attack", KEY_F)
	bind("dodge", KEY_CTRL)
	bind("surge", KEY_Q)
	bind("pause", KEY_ESCAPE)
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("attack", mouse)
	mobile_controls = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	load_progress()
	
func bind(action: StringName, key: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
		var event := InputEventKey.new()
		event.physical_keycode = key 
		InputMap.action_add_event(action, event)
			
func load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		unlocked = clampi(int(config.get_value("campaign", "unlocked", 0)), 0, 11)
		chapter = clampi(int(config.get_value("campaign", "chapter", 0)), 0, unlocked)
		completed = bool(config.get_value("campaign", "completed", false))
		var saved_settings: Variant = config.get_value("preferences","values",{})
		if saved_settings is Dictionary:
			for key in DEFAULT_SETTINGS:
				if saved_settings.has(key) and typeof(saved_settings[key]) == typeof(DEFAULT_SETTINGS[key]):
					settings[key] = saved_settings[key]
					_sanitize_settings()
					var stored_records: Variant = config.get_value("records","chapters",{})
					if stored_records is Dictionary:
						records = stored_records
						var stored_medals: Variant = config.get_value("records","medals",{})
						if stored_medals is Dictionary:
							medals = stored_medals
							lifetime_score = maxi(0,int(config.get_value("records","score",0)))
							_apply_audio()
										
func save_progress() -> bool:
	var config := ConfigFile.new()
	config.set_value("campaign", "unlocked", unlocked)
	config.set_value("campaign", "chapter", chapter)
	config.set_value("campaign", "completed", completed)
	config.set_value("preferences","values",settings)
	config.set_value("records","chapters",records)
	config.set_value("records","medals",medals)
	config.set_value("records","score",lifetime_score)
	return config.save(SAVE_PATH) == OK
func start_chapter(index: int) -> void:
	chapter = clampi(index, 0, 11)
	save_progress()
	get_tree().paused = false
	_release_inputs()
	var err := get_tree().change_scene_to_file("res://scenes/chapters/chapter_%02d.tscn" % (chapter + 1))
	if err != OK:
		push_error("Chapter load failed: %s" % error_string(err))
													
func finish_chapter() -> void:
	if chapter == 11:
		completed = true
	else:
		unlocked = maxi(unlocked, chapter + 1)
		save_progress()
																
func menu() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_release_inputs()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
																	
																	# Persistent preferences and run results. The original save format remains readable.
func _sanitize_settings() -> void:
	settings.difficulty = clampi(int(settings.difficulty),0,2)
	settings.volume = clampf(float(settings.volume),0.0,1.0)
	settings.sensitivity = clampf(float(settings.sensitivity),0.4,2.0)
	settings.touch_scale = clampf(float(settings.touch_scale),0.75,1.2)
	settings.fov = clampf(float(settings.fov),58.0,88.0)
																		
func _apply_audio() -> void:
	var volume: float = settings.volume
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(volume,0.0001)))
	AudioServer.set_bus_mute(0,volume <= 0.0)
																			
func set_option(key: String, value: Variant) -> void:
	if not DEFAULT_SETTINGS.has(key):
		return
	if typeof(value) != typeof(DEFAULT_SETTINGS[key]):
		return
	settings[key] = value
	_sanitize_settings()
	_apply_audio()
	settings_changed.emit()
	save_progress()
																						
func difficulty_multiplier() -> float:
	return [0.75,1.0,1.22][int(settings.difficulty)]
																							
func _release_inputs() -> void:
	for action in ["move_forward","move_back","move_left","move_right","sprint","jump","interact","attack","dodge","surge","pause"]:
		Input.action_release(action)
																									
func result_for(index: int) -> Dictionary:
	var value: Variant = records.get(str(index),{})
	return value.duplicate(true) if value is Dictionary else {}
																										
func record_run(index: int, results: Dictionary) -> Array:
	var key := str(index)
	var previous := result_for(index)
	var earned: Array = []
	var duration: float = maxf(0,float(results.get("time",0)))
	var hp: float = clampf(float(results.get("health",0)),0,100)
	var best_time := duration
	if previous.has("best_time"):
		best_time = minf(best_time,float(previous.best_time))
		var bonus_awarded: bool = bool(previous.get("cache_awarded",false))
		if bool(results.get("cache",false)) and not bonus_awarded:
			lifetime_score += maxi(0,int(results.get("bonus",0)))
			bonus_awarded = true
			records[key] = {
				"cache_awarded":bonus_awarded,
				"attempts_completed":
			int(previous.get("attempts_completed",0))+1,
				"best_time": best_time,
				"best_health": maxf(hp,float(previous.get("best_health",0))),
				"best_combo":
			maxi(int(results.get("combo",0)),int(previous.get("best_combo",0))),
			"last": results.duplicate(true)
				}
			for award in ACHIEVEMENTS:
				if int(award.chapter) != index or medals.has(award.id):
					continue
					var metric: String = award.metric
					var value: float = float(results.get(metric,0))
					var won := value <= float(award.threshold) if metric == "time" else value >= float(award.threshold)
					if won:
						medals[award.id] = true
						lifetime_score += int(award.points)
						earned.append(award.duplicate(true))
					save_progress()
					progress_changed.emit()
					return earned
func awards_for(index: int) -> Array:
	var result: Array = []
	for award in ACHIEVEMENTS:
		if int(award.chapter)==index:
			var item: Dictionary = award.duplicate(true)
			item["earned"] = medals.has(award.id)
			result.append(item)
		return result
func reset_records() -> void:
	chapter = 0
	unlocked = 0
	completed = false
	records.clear()
	medals.clear()
	lifetime_score = 0
	save_progress()
	progress_changed.emit()
																																					
const DEFAULT_SETTINGS = {
		"difficulty": 1,
		"volume": 0.8,
		"sensitivity": 1.0,
		"touch_scale": 1.0,
		"left_handed": false,
		"high_contrast": false,
		"reduced_motion": false,
		"fov": 68.0,
		"show_enemy_labels": true,
		"show_tips": true,
		"auto_sprint": false,
		"invert_y": false
	}
																																						
const ACHIEVEMENTS = [
		{
			"id":"01_complete",
			"chapter": 0,
			"metric": "complete",
			"threshold": 1,
			"title": "District liberated",
			"detail": "Rainline Station cleared",
			"zone": "Rainline Station",
			"points": 100,
			"icon": "relay",
			"accent": "#426d91"
			},
			{
				"id":"01_time",
				"chapter": 0,
				"metric": "time",
				"threshold": 130.0,
				"title": "Fast response",
				"detail": "Clear the district within the displayed target time.",
				"zone": "Rainline Station",
				"points": 65,
				"icon": "clock",
				"accent": "#426d91"
				},
				{
					"id": "01_health",
					"chapter": 0,
					"metric": "health",
					"threshold": 80,
					"title": "Unbroken",
					"detail": "Finish with at least the target health.",
					"zone": "Rainline Station",
					"points": 70,
					"icon": "shield",
					"accent": "#426d91"
					},
					{
						"id": "01_items",
						"chapter": 0,
						"metric": "items",
						"threshold": 3,
						"title": "Evidence recovered",
						"detail": "Recover every required object.",
						"zone": "Rainline Station",
						"points": 30,
						"icon": "archive",
						"accent": "#426d91"
						},
						{
							"id": "01_foes",
							"chapter": 0,
							"metric": "foes",
							"threshold": 0,
							"title": "Route secured",
							"detail": "Clear all required guardians.",
							"zone": "Rainline Station",
							"points": 40,
							"icon": "guardian",
							"accent": "#426d91"
							},
							{
								"id": "02_complete",
								"chapter": 1,
								"metric": "complete",
								"threshold": 1,
								"title": "District liberated",
								"detail": "Glassmarket cleared",
								"zone": "Glassmarket",
								"points": 140,
								"icon": "relay",
								"accent": "#d88d50"
								},
								{
									"id": "02_time",
									"chapter": 1,
									"metric": "time",
									"threshold": 152.0,
									"title": "Fast response",
									"detail": "Clear the district within the displayed target time.",
									"zone": "Glassmarket",
									"points": 73,
									"icon": "clock",
									"accent": "#d88d50"
									},
									{
										"id": "02_health",
										"chapter": 1,
										"metric": "health",
										"threshold": 77,
										"title": "Unbroken",
										"detail": "Finish with at least the target health.",
										"zone": "Glassmarket",
										"points": 78,
										"icon": "shield",
										"accent": "#d88d50"
										},
										{
											"id": "02_items",
											"chapter": 1,
											"metric": "items",
											"threshold": 3,
											"title": "Evidence recovered",
											"detail": "Recover every required object.",
											"zone": "Glassmarket",
											"points": 35,
											"icon": "archive",
											"accent": "#d88d50"
											},
											{
												"id": "02_foes",
												"chapter": 1,
												"metric": "foes",
												"threshold": 2,
												"title":"Route secured",
												"detail": "Clear all required guardians.",
												"zone": "Glassmarket",
												"points": 45,
												"icon": "guardian",
												"accent": "#d88d50"
												},
												{
													"id": "03_complete",
													"chapter": 2,
													"metric": "complete",
													"threshold": 1,
													"title": "District liberated",
													"detail": "Floodgate Works cleared",
													"zone": "Floodgate Works",
													"points": 180,
													"icon": "relay",
													"accent": "#398c88"
													},
													{
														"id": "03_time",
														"chapter": 2,
														"metric": "time",
														"threshold": 174.0,
														"title": "Fast response",
														"detail": "Clear the district within the displayed target time.",
														"zone": "Floodgate Works",
														"points": 81,
														"icon": "clock",
														"accent": "#398c88"
														},
														{
															"id": "03_health",
															"chapter": 2,
															"metric": "health",
															"threshold": 74,
															"title": "Unbroken",
															"detail": "Finish with at least the target health.",
															"zone": "Floodgate Works",
															"points":86,
															"icon": "shield",
															"accent": "#398c88"
															},
															{
																"id": "03_items",
																"chapter": 2,
																"metric": "items",
																"threshold": 3,
																"title": "Evidence recovered",
																"detail": "Recover every required object.",
																"zone": "Floodgate Works",
																"points": 40,
																"icon": "archive",
																"accent": "#398c88"
																},
																{
																	"id": "03_foes",
																	"chapter": 2,
																	"metric":"foes",
																	"threshold": 3,
																	"title": "Route secured",
																	"detail": "Clear all required guardians.",
																	"zone": "Floodgate Works",
																	"points": 50,
																	"icon": "guardian",
																	"accent": "#398c88"
																	},
																	{
																		"id": "04_complete",
																		"chapter": 3,
																		"metric": "complete",
																		"threshold": 1,
																		"title": "District liberated",
																		"detail": "Civic Archive cleared",
																		"zone": "Civic Archive",
																		"points": 220,
																		"icon": "relay",
																		"accent": "#9a765a"
																		},
																		{
																			"id": "04_time",
																			"chapter": 3,
																			"metric": "time",
																			"threshold": 196.0,
																			"title": "Fast response",
																			"detail": "Clear the district within the displayed target time.",
																			"zone": "Civic Archive",
																			"points": 89,
																			"icon": "clock",
																			"accent": "#9a765a"
																			},
																			{
																				"id": "04_health",
																				"chapter": 3,
																				"metric": "health",
																				"threshold": 71,
																				"title": "Unbroken",
																				"detail": "Finish with at least the target health.",
																				"zone": "Civic Archive",
																				"points": 94,
																				"icon": "shield",
																				"accent": "#9a765a"
																				},
																				{
																					"id": "04_items",
																					"chapter": 3,
																					"metric": "items",
																					"threshold": 4,
																					"title": "Evidence recovered",
																					"detail": "Recover every required object.",
																					"zone": "Civic Archive",
																					"points": 45,
																					"icon": "archive",
																					"accent": "#9a765a"
																					},
																					{
																						"id": "04_foes",
																						"chapter": 3,
																						"metric": "foes",
																						"threshold": 4,
																						"title": "Route secured",
																						"detail": "Clear all required guardians.",
																						"zone": "Civic Archive",
																						"points": 55,
																						"icon": "guardian",
																						"accent": "#9a765a"
																						},
																						{
																							"id": "05_complete",
																							"chapter": 4,
																							"metric": "complete",
																							"threshold": 1,
																							"title": "District liberated",
																							"detail": "Spire Rooftops cleared",
																							"zone": "Spire Rooftops",
																							"points": 260,
																							"icon": "relay",
																							"accent": "#788ecb"
																							},
																							{
																								"id": "05_time",
																								"chapter": 4,
																								"metric": "time",
																								"threshold": 218.0,
																								"title": "Fast response",
																								"detail": "Clear the district within the displayed target time.",
																								"zone": "Spire Rooftops",
																								"points": 97,
																								"icon": "clock",
																								"accent": "#788ecb"
																								},
																								{
																									"id": "05_health",
																									"chapter": 4,
																									"metric": "health",
																									"threshold": 68,
																									"title": "Unbroken",
																									"detail": "Finish with at least the target health.",
																									"zone": "Spire Rooftops",
																									"points": 102,
																									"icon": "shield",
																									"accent": "#788ecb"
																									},
																									{
																										"id": "05_items",
																										"chapter": 4,
																										"metric": "items",
																										"threshold": 3,
																										"title": "Evidence recovered",
																										"detail": "Recover every required object.",
																										"zone": "Spire Rooftops",
																										"points": 50,
																										"icon": "archive",
																										"accent": "#788ecb"
																										},
																										{
																											"id": "05_foes",
																											"chapter": 4,
																											"metric": "foes",
																											"threshold": 4,
																											"title": "Route secured",
																											"detail": "Clear all required guardians.",
																											"zone": "Spire Rooftops",
																											"points": 60,
																											"icon": "guardian",
																											"accent": "#788ecb"
																											},
																											{
																												"id": "06_complete",
																												"chapter": 5,
																												"metric": "complete",
																												"threshold": 1,
																												"title": "District liberated",
																												"detail": "Old Ironworks cleared",
																												"zone": "Old Ironworks",
																												"points": 300,
																												"icon": "relay",
																												"accent": "#cf7254"
																												},
																												{
																													"id": "06_time",
																													"chapter": 5,
																													"metric": "time",
																													"threshold": 240.0,
																													"title": "Fast response",
																													"detail": "Clear the district within the displayed target time.",
																													"zone": "Old Ironworks",
																													"points": 105,
																													"icon": "clock",
																													"accent": "#cf7254"
																													},
																													{
																														"id": "06_health",
																														"chapter": 5,
																														"metric": "health",
																														"threshold": 65,
																														"title": "Unbroken",
																														"detail": "Finish with at least the target health.",
																														"zone": "Old Ironworks",
																														"points": 110,
																														"icon": "shield",
																														"accent": "#cf7254"
																														},
																														{
																															"id": "06_items",
																															"chapter": 5,
																															"metric": "items",
																															"threshold": 3,
																															"title": "Evidence recovered",
																															"detail": "Recover every required object.",
																															"zone": "Old Ironworks",
																															"points": 55,
																															"icon": "archive",
																															"accent": "#cf7254"
																															},
																															{
																																"id": "06_foes",
																																"chapter": 5,
																																"metric":"foes",
																																"threshold": 5,
																																"title": "Route secured",
																																"detail": "Clear all required guardians.",
																																"zone": "Old Ironworks",
																																"points": 65,
																																"icon": "guardian",
																																"accent": "#cf7254"
																																},
																																{
																																	"id": "07_complete",
																																	"chapter": 6,
																																	"metric": "complete",
																																	"threshold": 1,
																																	"title": "District liberated",
																																	"detail": "Transit Labyrinth cleared",
																																	"zone": "Transit Labyrinth",
																																	"points": 340,
																																	"icon": "relay",
																																	"accent": "#8274b9"
																																	},
																																	{
																																		"id": "07_time",
																																		"chapter": 6,
																																		"metric": "time",
																																		"threshold": 262.0,
																																		"title": "Fast response",
																																		"detail": "Clear the district within the displayed target time.",
																																		"zone": "Transit Labyrinth",
																																		"points": 113,
																																		"icon": "clock",
																																		"accent": "#8274b9"
																																		},
																																		{
																																			"id": "07_health",
																																			"chapter": 6,
																																			"metric": "health",
																																			"threshold": 62,
																																			"title": "Unbroken",
																																			"detail": "Finish with at least the target health.",
																																			"zone": "Transit Labyrinth",
																																			"points": 118,
																																			"icon": "shield",
																																			"accent": "#8274b9"
																																			},
																																			{
																																				"id": "07_items",
																																				"chapter": 6,
																																				"metric": "items",
																																				"threshold": 4,
																																				"title": "Evidence recovered",
																																				"detail": "Recover every required object.",
																																				"zone": "Transit Labyrinth",
																																				"points": 60,
																																				"icon": "archive",
																																				"accent": "#8274b9"
																																				},
																																				{
																																					"id": "07_foes",
																																					"chapter": 6,
																																					"metric": "foes",
																																					"threshold": 4,
																																					"title": "Route secured",
																																					"detail": "Clear all required guardians.",
																																					"zone": "Transit Labyrinth",
																																					"points": 70,
																																					"icon": "guardian",
																																					"accent": "#8274b9"
																																					},
																																					{
																																						"id": "08_complete",
																																						"chapter": 7,
																																						"metric": "complete",
																																						"threshold": 1,
																																						"title": "District liberated",
																																						"detail": "Saltwater Pier cleared",
																																						"zone": "Saltwater Pier",
																																						"points": 380,
																																						"icon": "relay",
																																						"accent": "#58a5bb"
																																						},
																																						{
																																							"id": "08_time",
																																							"chapter": 7,
																																							"metric": "time",
																																							"threshold": 284.0,
																																							"title": "Fast response",
																																							"detail": "Clear the district within the displayed target time.",
																																							"zone": "Saltwater Pier",
																																							"points": 121,
																																							"icon": "clock",
																																							"accent": "#58a5bb"
																																							},
																																							{
																																								"id": "08_health",
																																								"chapter": 7,
																																								"metric": "health",
																																								"threshold": 59,
																																								"title": "Unbroken",
																																								"detail": "Finish with at least the target health.",
																																								"zone": "Saltwater Pier",
																																								"points": 126,
																																								"icon": "shield",
																																								"accent": "#58a5bb"
																																								},
																																								{
																																									"id": "08_items",
																																									"chapter": 7,
																																									"metric": "items",
																																									"threshold": 3,
																																									"title": "Evidence recovered",
																																									"detail": "Recover every required object.",
																																									"zone": "Saltwater Pier",
																																									"points": 65,
																																									"icon": "archive",
																																									"accent": "#58a5bb"
																																									},
																																									{
																																										"id": "08_foes",
																																										"chapter": 7,
																																										"metric": "foes",
																																										"threshold": 5,
																																										"title": "Route secured",
																																										"detail": "Clear all required guardians.",
																																										"zone": "Saltwater Pier",
																																										"points": 75,
																																										"icon": "guardian",
																																										"accent": "#58a5bb"
																																										},
																																										{
																																											"id": "09_complete",
																																											"chapter": 8,
																																											"metric": "complete",
																																											"threshold": 1,
																																											"title": "District liberated",
																																											"detail": "Weather Observatory cleared",
																																											"zone": "Weather Observatory",
																																											"points": 420,
																																											"icon": "relay",
																																											"accent": "#97d4df"
																																											},
																																											{
																																												"id": "09_time",
																																												"chapter": 8,
																																												"metric": "time",
																																												"threshold": 306.0,
																																												"title": "Fast response",
																																												"detail": "Clear the district within the displayed target time.",
																																												"zone": "Weather Observatory",
																																												"points": 129,
																																												"icon": "clock",
																																												"accent": "#97d4df"
																																												},
																																												{
																																													"id": "09_health",
																																													"chapter": 8,
																																													"metric": "health",
																																													"threshold": 56,
																																													"title": "Unbroken",
																																													"detail": "Finish with at least the target health.",
																																													"zone": "Weather Observatory",
																																													"points": 134,
																																													"icon": "shield",
																																													"accent": "#97d4df"
																																													},
																																													{
																																														"id": "09_items",
																																														"chapter": 8,
																																														"metric": "items",
																																														"threshold": 4,
																																														"title": "Evidence recovered",
																																														"detail": "Recover every required object.",
																																														"zone": "Weather Observatory",
																																														"points": 70,
																																														"icon": "archive",
																																														"accent": "#97d4df"
																																														},
																																														{
																																															"id": "09_foes",
																																															"chapter": 8,
																																															"metric": "foes",
																																															"threshold": 6,
																																															"title": "Route secured",
																																															"detail": "Clear all required guardians.",
																																															"zone": "Weather Observatory",
																																															"points": 80,
																																															"icon": "guardian",
																																															"accent": "#97d4df"
																																															},
																																															{
																																																"id": "10_complete",
																																																"chapter": 9,
																																																"metric": "complete",
																																																"threshold": 1,
																																																"title": "District liberated",
																																																"detail": "Directorate Tower cleared",
																																																"zone": "Directorate Tower",
																																																"points": 460,
																																																"icon": "relay",
																																																"accent": "#bb659d"
																																																},
																																																{
																																																	"id": "10_time",
																																																	"chapter": 9,
																																																	"metric": "time",
																																																	"threshold": 328.0,
																																																	"title": "Fast response",
																																																	"detail": "Clear the district within the displayed target time.",
																																																	"zone": "Directorate Tower",
																																																	"points": 137,
																																																	"icon": "clock",
																																																	"accent": "#bb659d"
																																																	},
																																																	{
																																																		"id": "10_health",
																																																		"chapter": 9,
																																																		"metric": "health",
																																																		"threshold": 53,
																																																		"title": "Unbroken",
																																																		"detail": "Finish with at least the target health.",
																																																		"zone": "Directorate Tower",
																																																		"points": 142,
																																																		"icon": "shield",
																																																		"accent": "#bb659d"
																																																		},
																																																		{
																																																			"id": "10_items",
																																																			"chapter": 9,
																																																			"metric": "items",
																																																			"threshold": 4,
																																																			"title": "Evidence recovered",
																																																			"detail": "Recover every required object.",
																																																			"zone": "Directorate Tower",
																																																			"points": 75,
																																																			"icon": "archive",
																																																			"accent": "#bb659d"
																																																			},
																																																			{
																																																				"id": "10_foes",
																																																				"chapter": 9,
																																																				"metric": "foes",
																																																				"threshold": 6,
																																																				"title": "Route secured",
																																																				"detail": "Clear all required guardians.",
																																																				"zone": "Directorate Tower",
																																																				"points": 85,
																																																				"icon": "guardian",
																																																				"accent": "#bb659d"
																																																				},
																																																				{
																																																					"id": "11_complete",
																																																					"chapter": 10,
																																																					"metric": "complete",
																																																					"threshold": 1,
																																																					"title": "District liberated",
																																																					"detail": "Mountain Vault cleared",
																																																					"zone": "Mountain Vault",
																																																					"points": 500,
																																																					"icon": "relay",
																																																					"accent": "#7a9f83"
																																																					},
																																																					{
																																																						"id": "11_time",
																																																						"chapter": 10,
																																																						"metric": "time",
																																																						"threshold": 350.0,
																																																						"title": "Fast response",
																																																						"detail": "Clear the district within the displayed target time.",
																																																						"zone": "Mountain Vault",
																																																						"points": 145,
																																																						"icon": "clock",
																																																						"accent": "#7a9f83"
																																																						},
																																																						{
																																																							"id": "11_health",
																																																							"chapter": 10,
																																																							"metric": "health",
																																																							"threshold": 50,
																																																							"title": "Unbroken",
																																																							"detail": "Finish with at least the target health.",
																																																							"zone": "Mountain Vault",
																																																							"points": 150,
																																																							"icon": "shield",
																																																							"accent": "#7a9f83"
																																																							},
																																																							{
																																																								"id": "11_items",
																																																								"chapter": 10,
																																																								"metric": "items",
																																																								"threshold": 4,
																																																								"title": "Evidence recovered",
																																																								"detail": "Recover every required object.",
																																																								"zone": "Mountain Vault",
																																																								"points": 80,
																																																								"icon": "archive",
																																																								"accent": "#7a9f83"
																																																								},
																																																								{
																																																									"id": "11_foes",
																																																									"chapter": 10,
																																																									"metric": "foes",
																																																									"threshold": 7,
																																																									"title": "Route secured",
																																																									"detail": "Clear all required guardians.",
																																																									"zone": "Mountain Vault",
																																																									"points": 90,
																																																									"icon": "guardian",
																																																									"accent": "#7a9f83"
																																																									},
																																																									{
																																																										"id": "12_complete",
																																																										"chapter": 11,
																																																										"metric": "complete",
																																																										"threshold": 1,
																																																										"title": "District liberated",
																																																										"detail": "The Resonance Chamber cleared",
																																																										"zone": "The Resonance Chamber",
																																																										"points": 540,
																																																										"icon": "relay",
																																																										"accent": "#e9b782"
																																																										},
																																																										{
																																																											"id": "12_time",
																																																											"chapter": 11,
																																																											"metric": "time",
																																																											"threshold": 372.0,
																																																											"title": "Fast response",
																																																											"detail": "Clear the district within the displayed target time.",
																																																											"zone": "The Resonance Chamber",
																																																											"points": 153,
																																																											"icon": "clock",
																																																											"accent": "#e9b782"
																																																											},
																																																											{
																																																												"id": "12_health",
																																																												"chapter": 11,
																																																												"metric": "health",
																																																												"threshold": 47,
																																																												"title": "Unbroken",
																																																												"detail": "Finish with at least the target health.",
																																																												"zone": "The Resonance Chamber",
																																																												"points": 158,
																																																												"icon": "shield",
																																																												"accent": "#e9b782"
																																																												},
																																																												{
																																																													"id": "12_items",
																																																													"chapter": 11,
																																																													"metric": "items",
																																																													"threshold": 5,
																																																													"title": "Evidence recovered",
																																																													"detail": "Recover every required object.",
																																																													"zone": "The Resonance Chamber",
																																																													"points": 85,
																																																													"icon": "archive",
																																																													"accent": "#e9b782"
																																																													},
																																																													{
																																																														"id": "12_foes",
																																																														"chapter": 11,
																																																														"metric": "foes",
																																																														"threshold": 7,
																																																														"title": "Route secured",
																																																														"detail": "Clear all required guardians.",
																																																														"zone": "The Resonance Chamber",
																																																														"points": 95,
																																																														"icon": "guardian",
																																																														"accent": "#e9b782"
																																																														}
																																																														]
