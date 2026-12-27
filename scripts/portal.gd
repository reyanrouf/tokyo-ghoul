extenextends Area3D

@export_file("*.tscn") var next_level_path: String = "res://scenes/arenas/Level_02.tscn"
@export var wait_time: float = 1.5

var _is_active: bool = false
var _player_inside: bool = false
var _timer: float = 0.0

func _ready() -> void:
	visible = false
	monitoring = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	func activate() -> void:
		_is_active = true
		visible = true
		monitoring = true
		
		func _process(delta: float) -> void:
			if not _is_active or not _player_inside:
				return
				
				_timer += deltaif _timer >= wait_time:
					_is_active = false
					get_tree().change_scene_to_file(next_level_path)
					
					func _on_body_entered(body: Node3D) -> void:
						if body.is_in_group("player"):
							_player_inside = true
							_timer = 0.0
							print("Stand still! Teleporting in ", wait_time, " seconds...")
							
							func _on_body_exited(body: Node3D) -> void:
								if body.is_in_group("player"):
									_player_inside = false
									_timer = 0.0
