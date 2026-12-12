extends StaticBody2D

@onready var color_rect: ColorRect = $ColorRect
@onready var border_rect: ColorRect = $BorderRect
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func setup(brick_size: Vector2, brick_color: Color) -> void:
	if border_rect:
		border_rect.size = brick_size
		border_rect.position = -brick_size / 2.0
		border_rect.color = brick_color.darkened(0.35)
	if color_rect:
		var inner_size = brick_size - Vector2(4, 4)
		color_rect.size = inner_size
		color_rect.position = -inner_size / 2.0
		color_rect.color = brick_color
	if collision_shape and collision_shape.shape is RectangleShape2D:
		var rect_shape := RectangleShape2D.new()
		rect_shape.size = brick_size
		collision_shape.shape = rect_shape

func destroy() -> void:
	queue_free()
