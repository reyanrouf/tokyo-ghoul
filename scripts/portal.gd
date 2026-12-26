extenextends Area3D

@export_file("*.tscn") var next_level_path: String = "res://scenes/arenas/Level_02.tscn"
@export var wait_time: float = 1.5

var _is_active: bool = false
var _player_inside: bool = false
var _timer: float = 0.0

func _ready() -> void:
	visible = false
	monitoring = false
	body_entered.con
