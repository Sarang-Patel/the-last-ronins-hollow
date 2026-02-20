extends State

const SPEED = 80.0

func enter():
	enemy.animation.play("walk")

func physics_update(delta):
	enemy.velocity.x = enemy.direction * SPEED

	if not enemy.floorRay.is_colliding():
		enemy.direction *= -1

	if enemy.player_in_area and enemy.player_in_sight:
		state_machine.change_state(state_machine.get_node("ChaseState"))
