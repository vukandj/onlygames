extends CharacterBody2D

signal stuck_to_rope(stick_pos: Vector2)
signal brick_hit

enum State { STUCK, DRAGGING, FLYING }

@export var radius: float = 16.0
@export var min_speed: float = 950.0
@export var max_speed: float = 1400.0

var state: State = State.STUCK
var rope_y: float = 1060.0
var left_limit: float = 16.0
var right_limit: float = 704.0

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color(1.0, 0.95, 0.85, 1.0))
	draw_arc(Vector2.ZERO, radius, 0, TAU, 32, Color(0.95, 0.55, 0.15, 1.0), 3.0)

func launch(launch_velocity: Vector2) -> void:
	if launch_velocity.length() < min_speed:
		if launch_velocity.length() > 0.01:
			launch_velocity = launch_velocity.normalized() * min_speed
		else:
			launch_velocity = Vector2(0, -min_speed)
	elif launch_velocity.length() > max_speed:
		launch_velocity = launch_velocity.normalized() * max_speed

	# Ensure strong upward component so ball always travels toward bricks
	if launch_velocity.y > -250.0:
		var sign_x := 1.0 if launch_velocity.x >= 0.0 else -1.0
		if abs(launch_velocity.x) < 10.0:
			sign_x = 0.0
		var speed := launch_velocity.length()
		launch_velocity = Vector2(sign_x * 0.35, -0.93).normalized() * speed

	velocity = launch_velocity
	state = State.FLYING

func _physics_process(delta: float) -> void:
	if state != State.FLYING:
		return

	var remaining_motion := velocity * delta
	var max_bounces := 4

	for _i in range(max_bounces):
		if remaining_motion.length() < 0.001:
			break

		var collision := move_and_collide(remaining_motion)
		if collision:
			var collider := collision.get_collider()
			var normal := collision.get_normal()

			if collider and collider.is_in_group("bricks"):
				collider.destroy()
				emit_signal("brick_hit")

			velocity = velocity.bounce(normal)
			# Prevent purely horizontal infinite loops
			if abs(velocity.y) < 140.0:
				var y_dir := -1.0 if velocity.y <= 0.0 else 1.0
				velocity.y = y_dir * 180.0
				velocity = velocity.normalized() * clamp(velocity.length(), min_speed, max_speed)

			remaining_motion = collision.get_remainder().bounce(normal)
		else:
			remaining_motion = Vector2.ZERO

	# Check if ball is returning downward and hits the bottom rope boundary
	if velocity.y > 0.0 and global_position.y + radius >= rope_y:
		global_position.y = rope_y - radius
		global_position.x = clamp(global_position.x, left_limit + radius, right_limit - radius)
		velocity = Vector2.ZERO
		state = State.STUCK
		emit_signal("stuck_to_rope", global_position)
