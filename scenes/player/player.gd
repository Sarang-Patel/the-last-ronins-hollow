extends CharacterBody2D


const SPEED = 200.0
const jump = -350.0
const gravity = 900
@onready var animation : AnimatedSprite2D = $AnimatedSprite2D
@onready var attackArea : CollisionShape2D = $AttackArea/CollisionShape2D

@export var coyote_time := 0.1
var coyote_timer := 0.0

@export var jump_buffer_time := 0.1
var jump_buffer_timer := 0.0

enum State {IDLE, RUN, ATTACK, JUMP, FALL, HURT, DIE}

var curr_state = State.IDLE
var direction: float = 1.0

var sprint_pressed := false
var attack_pressed := false

func read_input():
	direction = Input.get_axis("left", "right")
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	sprint_pressed = Input.is_action_pressed("sprint")
	attack_pressed = Input.is_action_just_pressed("attack")


func _physics_process(delta: float) -> void:
	read_input()
	if curr_state != State.ATTACK:
		get_movement(delta)
	move_and_slide()
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta
	jump_buffer_timer -= delta
	
	update_state()
	update_animation()

func update_animation():
	if velocity.x != 0:
		animation.flip_h = velocity.x < 0
	match curr_state:
		State.IDLE:
			animation.play("idle")
		State.RUN:
			animation.play("run")
		State.JUMP:
			animation.play("jump")
		State.FALL:
			animation.play("fall")
		State.ATTACK:
			animation.play("attack1")
		State.HURT:
			animation.play("hurt")
		State.DIE:
			animation.play("die")

func apply_gravity(delta):
	if not is_on_floor():
		velocity.y += gravity * delta

func update_state():
	if curr_state == State.DIE:
		return
	
	if curr_state == State.ATTACK:
		return

	if attack_pressed and is_on_floor():
		curr_state = State.ATTACK
		attackArea.disabled = false
		return

	if not is_on_floor():
		if velocity.y < 0:
			curr_state = State.JUMP
		else:
			curr_state = State.FALL
		return

	if velocity.x == 0:
		curr_state = State.IDLE
	else:
		curr_state = State.RUN

func get_movement(delta):
	apply_gravity(delta)

	var current_speed = SPEED
	if sprint_pressed:
		current_speed *= 1.4

	velocity.x = current_speed * direction
	
	if jump_buffer_timer > 0 and coyote_timer > 0:
		velocity.y = jump
		jump_buffer_timer = 0
		coyote_timer = 0


func idle():
	pass

func run():
	pass

func attack():
	pass
	
func hurt():
	pass

func die():
	queue_free()

func _on_killzone_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		curr_state = State.DIE

func _on_animated_sprite_2d_animation_finished():
	if curr_state == State.ATTACK:
		attackArea.disabled = true
		curr_state = State.IDLE


func _on_attack_area_body_entered(body: Node2D) -> void:
	pass # Replace with function body.
