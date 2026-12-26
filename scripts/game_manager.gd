extends Node
@onready var player = get_node("../Player")
@onready var enemy = get_node("../Enemy")
@onready var status_label: Label = get_node("../CanvasLayer/StatusLabel")

func _ready() -> void:
	status_label.text = ""
	if player:
		player.died.connect(_on_player_died)
	if enemy:
		enemy.enemy_died.connect(_on_enemy_died)

func _on_player_died() -> void:
	status_label.text = "YOU DIED!"
	get_tree().paused = true

func _on_enemy_died() -> void:
	status_label.text = "YOU WIN!"
	get_tree().paused = true
