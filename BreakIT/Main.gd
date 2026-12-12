extends Node2D

@onready var ball: CharacterBody2D = $Ball
@onready var rope_line: Line2D = $RopeLine
@onready var aim_line: Line2D = $AimLine
@onready var bricks_container: Node2D = $BricksContainer
@onready var status_label: Label = $UI/StatusLabel

@export var json_config_url: String = "https://og.ex.in.rs/res/"

# Fallback pairs if images.json fails to load
var fallback_image_pairs: Array = [
  [
	"https://og.ex.in.rs/res/10445139_026_e344.jpg",
    "https://og.ex.in.rs/res/10445139_097_1f9b.jpg"
  ],
  [
	"https://og.ex.in.rs/res/11972125_138_d78c.jpg",
	"https://og.ex.in.rs/res/11972125_117_eb55.jpg"
  ],
  [
	"https://og.ex.in.rs/res/12241352_094_1656.jpg",
    "https://og.ex.in.rs/res/12241352_108_6df5.jpg"
  ],
  [
	"https://og.ex.in.rs/res/13163683_003_a681.jpg",
    "https://og.ex.in.rs/res/13163683_074_4a5a.jpg"
  ],
  [
	"https://og.ex.in.rs/res/14212944_001_5e34.jpg",
    "https://og.ex.in.rs/res/14212944_013_556a.jpg"
  ],
  [
	"https://og.ex.in.rs/res/14350532_001_3b5e.jpg",
    "https://og.ex.in.rs/res/14350532_014_b618.jpg"
  ],
  [
	"https://og.ex.in.rs/res/16166826_080_d24e.jpg",
    "https://og.ex.in.rs/res/16166826_093_c8a8.jpg"
  ],
  [
	"https://og.ex.in.rs/res/16614654_002_2ddc.jpg",
    "https://og.ex.in.rs/res/16614654_003_8cf2.jpg"
  ],
  [
	"https://og.ex.in.rs/res/16891912_015_424f.jpg",
    "https://og.ex.in.rs/res/16891912_016_1f35.jpg"
  ],
  [
	"https://og.ex.in.rs/res/18053941_010_2582.jpg",
    "https://og.ex.in.rs/res/18053941_013_c7e9.jpg"
  ],
  [
	"https://og.ex.in.rs/res/18301267_008_bc47.jpg",
    "https://og.ex.in.rs/res/18301267_013_8988.jpg"
  ],
  [
	"https://og.ex.in.rs/res/18527340_001_9733.jpg",
    "https://og.ex.in.rs/res/18527340_011_c14f.jpg"
  ],
  [
	"https://og.ex.in.rs/res/18677201_003_5e24.jpg",
    "https://og.ex.in.rs/res/18677201_006_5b9d.jpg"
  ],
  [
	"https://og.ex.in.rs/res/18889940_005_b5d9.jpg",
    "https://og.ex.in.rs/res/18889940_042_32e2.jpg"
  ],
  [
	"https://og.ex.in.rs/res/18909303_001_6030.jpg",
    "https://og.ex.in.rs/res/18909303_013_2aca.jpg"
  ],
  [
	"https://og.ex.in.rs/res/19561438_003_114c.jpg",
    "https://og.ex.in.rs/res/19561438_033_210a.jpg"
  ],
  [
	"https://og.ex.in.rs/res/19625410_030_fd60.jpg",
    "https://og.ex.in.rs/res/19625410_081_e7fe.jpg"
  ],
  [
	"https://og.ex.in.rs/res/20276607_001_51dc.jpg",
    "https://og.ex.in.rs/res/20276607_015_70d3.jpg"
  ],
  [
	"https://og.ex.in.rs/res/20344565_007_5112.jpg",
    "https://og.ex.in.rs/res/20344565_017_b617.jpg"
  ],
  [
	"https://og.ex.in.rs/res/20349380_002_5186.jpg",
    "https://og.ex.in.rs/res/20349380_082_02d8.jpg"
  ],
  [
	"https://og.ex.in.rs/res/34870855_004_51e4.jpg",
    "https://og.ex.in.rs/res/34870855_031_ea29.jpg"
  ],
  [
	"https://og.ex.in.rs/res/60441708_001_cd8d.jpg",
    "https://og.ex.in.rs/res/60441708_035_436c.jpg"
  ],
  [
	"https://og.ex.in.rs/res/62867161_001_6047.jpg",
    "https://og.ex.in.rs/res/62867161_053_2ce9.jpg"
  ],
  [
	"https://og.ex.in.rs/res/69919149_007_c30b.jpg",
	"https://og.ex.in.rs/res/69919149_025_f4d0.jpg",
    "https://og.ex.in.rs/res/69919149_050_08cf.jpg"
  ],
  [
	"https://og.ex.in.rs/res/73269088_068_c610.jpg",
    "https://og.ex.in.rs/res/73269088_114_8704.jpg"
  ]
]

@export var brick_scene: PackedScene = preload("res://Brick.tscn")
@export var rows: int = 8
@export var cols: int = 8
@export var top_margin: float = 70.0
@export var brick_area_height: float = 820.0
@export var rope_y: float = 1060.0
@export var max_pull_down: float = 170.0
@export var launch_multiplier: float = 8.5

var screen_width: float = 720.0
var anchor_pos: Vector2 = Vector2(360.0, 1060.0)
var drag_start_mouse: Vector2 = Vector2.ZERO

var image_pairs: Array = []
var current_pair_index: int = 0
var showing_second_image: bool = false

var background_rect: TextureRect
var json_request: HTTPRequest
var image_request: HTTPRequest
var next_button: Button

func _ready() -> void:
	screen_width = get_viewport_rect().size.x
	setup_background()
	setup_network_and_ui()

	ball.rope_y = rope_y
	ball.left_limit = 0.0
	ball.right_limit = screen_width
	ball.stuck_to_rope.connect(_on_ball_stuck_to_rope)
	ball.brick_hit.connect(_on_brick_hit)

	fetch_image_list()

func setup_background() -> void:
	for child in get_children():
		if child is TextureRect or child is Sprite2D:
			child.visible = false

	background_rect = TextureRect.new()
	background_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background_rect.size = get_viewport_rect().size
	background_rect.position = Vector2.ZERO
	background_rect.z_index = -1
	add_child(background_rect)

func setup_network_and_ui() -> void:
	json_request = HTTPRequest.new()
	add_child(json_request)
	json_request.request_completed.connect(_on_json_downloaded)

	image_request = HTTPRequest.new()
	add_child(image_request)
	image_request.request_completed.connect(_on_image_downloaded)

	next_button = Button.new()
	next_button.text = "Sledeće"
	next_button.visible = false
	next_button.custom_minimum_size = Vector2(260, 75)
	next_button.add_theme_font_size_override("font_size", 32)
	next_button.position = Vector2((screen_width - 260.0) * 0.5, rope_y - 160.0)
	next_button.z_index = 20
	next_button.pressed.connect(_on_next_button_pressed)

	if has_node("UI"):
		$UI.add_child(next_button)
	else:
		add_child(next_button)

func fetch_image_list() -> void:
	status_label.text = "Loading images..."
	var target_url := json_config_url
	var separator := "&" if target_url.contains("?") else "?"
	target_url += separator + "t=" + str(Time.get_unix_time_from_system())

	var err := json_request.request(target_url)
	if err != OK:
		use_fallback_list()

func _on_json_downloaded(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		push_warning("Failed to download JSON file, I'm using fallback list.")
		use_fallback_list()
		return

	var json_text := body.get_string_from_utf8()
	var parsed = JSON.parse_string(json_text)

	image_pairs.clear()

	# Parse nested arrays: [["url1", "url2"], ["url3", "url4"]]
	if parsed is Array:
		for entry in parsed:
			if entry is Array and entry.size() >= 2:
				var img1 := str(entry[0]).strip_edges()
				var img2 := str(entry[1]).strip_edges()
				if img1 != "" and img2 != "":
					image_pairs.append([img1, img2])
			elif entry is String and entry.strip_edges() != "":
				# Fallback if a single string is provided
				image_pairs.append([entry.strip_edges(), entry.strip_edges()])

	if image_pairs.is_empty():
		use_fallback_list()
	else:
		current_pair_index = 0
		load_current_level()

func use_fallback_list() -> void:
	image_pairs = fallback_image_pairs.duplicate(true)
	current_pair_index = 0
	load_current_level()

func load_current_level() -> void:
	showing_second_image = false
	next_button.visible = false
	background_rect.texture = null

	if image_pairs.size() > 0:
		var pair: Array = image_pairs[current_pair_index % image_pairs.size()]
		var first_url: String = pair[0]
		status_label.text = "Loading image (%d/%d)..." % [(current_pair_index % image_pairs.size()) + 1, image_pairs.size()]
		request_image(first_url)

	spawn_bricks()
	stick_ball_at(Vector2(screen_width * 0.5, rope_y - ball.radius))

func request_image(url: String) -> void:
	image_request.cancel_request()
	var err := image_request.request(url)
	if err != OK:
		status_label.text = "Error sending image request!"

func _on_image_downloaded(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		status_label.text = "Failed to load image (code: %d)" % response_code
		return

	var img := Image.new()
	var err := ERR_FILE_UNRECOGNIZED

	if body.size() >= 3 and body[0] == 0xFF and body[1] == 0xD8:
		err = img.load_jpg_from_buffer(body)
	elif body.size() >= 4 and body[0] == 0x89 and body[1] == 0x50:
		err = img.load_png_from_buffer(body)
	elif body.size() >= 12 and body.slice(0, 4).get_string_from_ascii() == "RIFF":
		err = img.load_webp_from_buffer(body)
	else:
		err = img.load_jpg_from_buffer(body)
		if err != OK:
			err = img.load_png_from_buffer(body)
		if err != OK:
			err = img.load_webp_from_buffer(body)

	if err == OK:
		background_rect.texture = ImageTexture.create_from_image(img)
		if not showing_second_image:
			update_status()
	else:
		status_label.text = "Unsupported image format from server!"

func spawn_bricks() -> void:
	for child in bricks_container.get_children():
		child.queue_free()

	var brick_w := screen_width / float(cols)
	var brick_h := brick_area_height / float(rows)
	var row_colors := [
		Color(0.92, 0.26, 0.35),
		Color(0.95, 0.48, 0.20),
		Color(0.96, 0.76, 0.22),
		Color(0.35, 0.80, 0.42),
		Color(0.22, 0.72, 0.88),
		Color(0.36, 0.48, 0.92),
		Color(0.66, 0.38, 0.88),
		Color(0.88, 0.34, 0.68)
	]

	for r in range(rows):
		var col_color: Color = row_colors[r % row_colors.size()]
		for c in range(cols):
			var brick := brick_scene.instantiate()
			bricks_container.add_child(brick)
			var pos_x := (c + 0.5) * brick_w
			var pos_y := top_margin + (r + 0.5) * brick_h
			brick.position = Vector2(pos_x, pos_y)
			brick.setup(Vector2(brick_w, brick_h), col_color)

	call_deferred("update_status")

func stick_ball_at(pos: Vector2) -> void:
	var clamped_x := clampf(pos.x, ball.radius + 8.0, screen_width - ball.radius - 8.0)
	anchor_pos = Vector2(clamped_x, rope_y)
	ball.global_position = Vector2(clamped_x, rope_y - ball.radius)
	ball.state = ball.State.STUCK
	aim_line.clear_points()
	update_rope_straight()

func update_rope_straight() -> void:
	rope_line.points = PackedVector2Array([
		Vector2(0.0, rope_y),
		Vector2(screen_width, rope_y)
	])

func update_rope_pulled(ball_pos: Vector2) -> void:
	var rope_contact := ball_pos + Vector2(0.0, ball.radius * 0.7)
	rope_line.points = PackedVector2Array([
		Vector2(0.0, rope_y),
		rope_contact,
		Vector2(screen_width, rope_y)
	])

func _input(event: InputEvent) -> void:
	if next_button.visible or showing_second_image:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if ball.state == ball.State.STUCK:
				var mouse_pos := get_global_mouse_position()
				if mouse_pos.distance_to(ball.global_position) <= 120.0 or mouse_pos.y >= rope_y - 80.0:
					ball.state = ball.State.DRAGGING
					drag_start_mouse = mouse_pos
		else:
			if ball.state == ball.State.DRAGGING:
				release_and_launch()

func _process(_delta: float) -> void:
	if ball.state == ball.State.DRAGGING:
		var mouse_pos := get_global_mouse_position()
		var pull_offset := mouse_pos - anchor_pos

		pull_offset.y = clampf(pull_offset.y, 20.0, max_pull_down)
		pull_offset.x = clampf(pull_offset.x, -max_pull_down, max_pull_down)

		var target_pos := anchor_pos + pull_offset
		target_pos.x = clampf(target_pos.x, ball.radius + 8.0, screen_width - ball.radius - 8.0)
		ball.global_position = target_pos

		update_rope_pulled(ball.global_position)

		var launch_dir := (anchor_pos - ball.global_position).normalized()
		aim_line.points = PackedVector2Array([
			ball.global_position,
			ball.global_position + launch_dir * 220.0
		])

func release_and_launch() -> void:
	var pull_vector := anchor_pos - ball.global_position
	aim_line.clear_points()
	update_rope_straight()

	if pull_vector.y > -20.0:
		pull_vector.y = -60.0

	var launch_vel := pull_vector * launch_multiplier
	ball.launch(launch_vel)

func _on_ball_stuck_to_rope(stick_pos: Vector2) -> void:
	stick_ball_at(stick_pos)

func _on_brick_hit() -> void:
	call_deferred("update_status")

func update_status() -> void:
	var remaining := 0
	for brick in bricks_container.get_children():
		if not brick.is_queued_for_deletion():
			remaining += 1

	if remaining == 0:
		if not showing_second_image:
			showing_second_image = true
			status_label.text = "Awesome job! Level completed!"
			next_button.visible = true
			stick_ball_at(Vector2(screen_width * 0.5, rope_y - ball.radius))

			# Load the second image (_2.jpg) from the current pair
			if image_pairs.size() > 0:
				var pair: Array = image_pairs[current_pair_index % image_pairs.size()]
				request_image(pair[1])
	else:
		status_label.text = "LVL %d/%d | LEFT: %d" % [(current_pair_index % max(1, image_pairs.size())) + 1, image_pairs.size(), remaining]

func _on_next_button_pressed() -> void:
	current_pair_index += 1
	load_current_level()
