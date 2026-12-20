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
	mouse.button_index = MOUSE_BUTTON_LEFTInputMap.action_add_event("attack", mouse)
	mobile_controls = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	load_progress()
	
	func bind(action: StringName, key: int) -> void:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var event := InputEventKey.new()
			event.physical_keycode = KEY_0InputMap.action_add_event(action, event)
			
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
										lifetime_score = maxi(0,int(config.get_value("records","score9
