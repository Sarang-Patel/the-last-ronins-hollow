extends CharacterBody2D

const SPEED = 80.0
const JUMP_VELOCITY = -400.0
enum States {IDLE, PATROL, CHASE, ATTACK, HURT, DIE}

@onready var animation: AnimatedSprite2D = $AnimatedSprite2D
@onready var floorRay: RayCast2D = $floorRay
@onready var LOS: RayCast2D = $LOSRay

var gravity: float = 900.0
var curr_state = States.PATROL
var direction: int = 1

var player_in_area = false
var player_in_sight = false

var health: int = 100
var can_take_damage = true


func _physics_process(delta: float) -> void:
	if player_in_area:
		is_player_visible()
	else:
		player_in_sight = false
	
	update_state()
	get_movement(delta)
	move_and_slide()
	update_floorRay()
	update_animation()

func get_movement(delta):
	apply_gravity(delta)
	if curr_state == States.HURT or curr_state == States.DIE:
		velocity.x = 0
		return
		
	var speed = SPEED
	match curr_state:
		States.PATROL:
			velocity.x = direction * speed
			turn()

		States.CHASE:
			var player = get_tree().get_first_node_in_group("player")
			if player:
				var target_direction = sign(player.global_position.x - global_position.x)
				if floorRay.is_colliding():
					direction = target_direction
					speed *= 1.6
					velocity.x = direction * speed
				else:
					velocity.x = 0
		States.ATTACK:
			velocity.x = 0

func update_floorRay():
	floorRay.scale.x = direction

func update_state():
	if curr_state == States.DIE:
		return
	
	if curr_state == States.HURT:
		return
	
	if player_in_area and player_in_sight:
		curr_state = States.CHASE
		return

	if not player_in_area:
		curr_state = States.PATROL
	if curr_state == States.CHASE:
		var player = get_tree().get_first_node_in_group("player")
		if global_position.distance_to(player.global_position) <= 1000.0:
			curr_state = States.ATTACK


func update_animation():
	if velocity.x != 0:
		animation.flip_h = velocity.x < 0
	match curr_state:
		States.IDLE:
			animation.play("idle")
		States.CHASE:
			animation.play("run")
		States.PATROL:
			animation.play("walk")
		States.ATTACK:
			animation.play("attack")
		States.HURT:
			animation.play("hurt")
		States.DIE:
			animation.play("die")

func turn():
	if not floorRay.is_colliding():
		direction *= -1

	if is_on_wall():
		var normal = get_wall_normal()
		if normal.x * direction < 0:
			direction *= -1

func apply_gravity(delta):
	if not is_on_floor():
		velocity.y += gravity * delta

func die():
	queue_free()

func is_player_visible():
	player_in_sight = false
	
	var player = get_tree().get_first_node_in_group("player")
	if player:
		LOS.target_position = player.global_position - global_position
		LOS.force_raycast_update()
		if LOS.get_collider() == player:
			player_in_sight = true

func take_damage(amount):
	if not can_take_damage or curr_state == States.DIE:
		return
		
	can_take_damage = false
	health -= amount

	if health <= 0:
		curr_state = States.DIE
		velocity = Vector2.ZERO
		return

	curr_state = States.HURT
	
	await get_tree().create_timer(0.3).timeout
	can_take_damage = true


func _on_tracking_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_area = true


func _on_tracking_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_area = false


func _on_animated_sprite_2d_animation_finished():
	if curr_state == States.DIE:
		queue_free()
	if curr_state == States.HURT:
		curr_state = States.IDLE


func _on_hurt_box_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_attack_area"):
		take_damage(25)
