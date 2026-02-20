extends Camera2D

@export var player_path: NodePath
@export var follow_speed: float = 5.0

var player: Node2D

func _ready():
	if player_path:
		player = get_node(player_path)

func _process(delta):
	if player:
		global_position = player.global_position
