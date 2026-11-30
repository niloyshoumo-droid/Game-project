extends Node2D
# 2D Penalty Shootout Game - Week 1 (basic playable scene)
# Features in this week:
#   - football field, goal, goalkeeper and ball (simple colored shapes)
#   - choose a direction: left, center or right
#   - shoot: the ball moves toward the chosen direction
#   - the game detects the result of the shot: GOAL, SAVED or MISS

const W := 1280
const H := 720
const GOAL := Rect2(440, 150, 400, 190)
const GOAL_LINE_Y := 340.0
const BALL_START := Vector2(640, 600)
const ZONE_X = [540.0, 640.0, 740.0]   # left, center, right
const SHOT_TIME := 0.7

var state := "aim"          # aim, shooting, result
var aim := 1                # 0 = left, 1 = center, 2 = right
var goals := 0
var saves := 0
var misses := 0
var shots := 0

var ball_pos := BALL_START
var ball_from := BALL_START
var ball_to := BALL_START
var shot_t := 0.0
var off_target := false     # true when the shot misses the goal

var keeper_x := 640.0
var keeper_from_x := 640.0
var keeper_dir := 1
var result_timer := 0.0

var info_label: Label
var msg_label: Label
var help_label: Label


func _ready() -> void:
	randomize()
	var ui := CanvasLayer.new()
	add_child(ui)
	info_label = make_label(ui, 32, Rect2(20, 15, 800, 50), HORIZONTAL_ALIGNMENT_LEFT)
	msg_label = make_label(ui, 96, Rect2(0, 380, W, 120), HORIZONTAL_ALIGNMENT_CENTER)
	help_label = make_label(ui, 24, Rect2(0, 670, W, 40), HORIZONTAL_ALIGNMENT_CENTER)
	help_label.text = "A / LEFT, S / DOWN, D / RIGHT = aim      SPACE = shoot"
	update_info()


func make_label(parent: Node, size: int, r: Rect2, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.position = r.position
	l.size = r.size
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 8)
	parent.add_child(l)
	return l


func update_info() -> void:
	info_label.text = "Goals: %d    Saves: %d    Misses: %d    Shots: %d" % [goals, saves, misses, shots]


# ---------- Input ----------

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_LEFT, KEY_A:
				if state == "aim":
					aim = 0
			KEY_DOWN, KEY_S:
				if state == "aim":
					aim = 1
			KEY_RIGHT, KEY_D:
				if state == "aim":
					aim = 2
			KEY_SPACE, KEY_ENTER:
				if state == "aim":
					shoot()


# ---------- Game logic ----------

func shoot() -> void:
	var tx: float = ZONE_X[aim]
	# Week 1: a shot sometimes goes off target (about 1 in 7), so MISS can be detected.
	off_target = randf() < 0.15
	if off_target:
		if aim == 0:
			ball_to = Vector2(380, 250)      # wide left
		elif aim == 2:
			ball_to = Vector2(900, 250)      # wide right
		else:
			ball_to = Vector2(640, 90)       # over the bar
	else:
		ball_to = Vector2(tx, 250)
	ball_from = BALL_START
	keeper_dir = randi() % 3                 # simple random keeper (improved in Week 2)
	keeper_from_x = keeper_x
	shot_t = 0.0
	state = "shooting"


func finish_shot() -> void:
	shots += 1
	if off_target:
		misses += 1
		msg_label.text = "MISS!"
		msg_label.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
	elif keeper_dir == aim:
		saves += 1
		msg_label.text = "SAVED!"
		msg_label.add_theme_color_override("font_color", Color(1.0, 0.5, 0.3))
	else:
		goals += 1
		msg_label.text = "GOAL!"
		msg_label.add_theme_color_override("font_color", Color(0.4, 1.0, 0.4))
	update_info()
	result_timer = 1.5
	state = "result"


func reset_round() -> void:
	ball_pos = BALL_START
	keeper_x = 640.0
	msg_label.text = ""
	state = "aim"


func _process(delta: float) -> void:
	match state:
		"shooting":
			shot_t += delta / SHOT_TIME
			var t: float = min(shot_t, 1.0)
			ball_pos = ball_from.lerp(ball_to, t)
			var kt: float = clamp(shot_t * 1.6, 0.0, 1.0)
			keeper_x = lerp(keeper_from_x, float(ZONE_X[keeper_dir]), kt)
			if shot_t >= 1.0:
				finish_shot()
		"result":
			result_timer -= delta
			if result_timer <= 0.0:
				reset_round()
	queue_redraw()


# ---------- Drawing (simple shapes) ----------

func _draw() -> void:
	# grass
	draw_rect(Rect2(0, 0, W, H), Color(0.12, 0.5, 0.2))
	# goal line and penalty spot
	draw_line(Vector2(0, GOAL_LINE_Y), Vector2(W, GOAL_LINE_Y), Color(1, 1, 1, 0.8), 4)
	draw_circle(BALL_START, 5, Color(1, 1, 1, 0.8))
	# goal: net and posts
	draw_rect(GOAL, Color(0.05, 0.1, 0.15, 0.55))
	draw_line(Vector2(GOAL.position.x, GOAL.end.y), Vector2(GOAL.position.x, GOAL.position.y), Color.WHITE, 8)
	draw_line(Vector2(GOAL.end.x, GOAL.end.y), Vector2(GOAL.end.x, GOAL.position.y), Color.WHITE, 8)
	draw_line(Vector2(GOAL.position.x - 4, GOAL.position.y), Vector2(GOAL.end.x + 4, GOAL.position.y), Color.WHITE, 8)
	# goalkeeper (body and head)
	draw_rect(Rect2(keeper_x - 30, 230, 60, 100), Color(1.0, 0.55, 0.1))
	draw_circle(Vector2(keeper_x, 212), 20, Color(0.95, 0.8, 0.65))
	# aim marker
	if state == "aim":
		var ap := Vector2(ZONE_X[aim], 250)
		draw_arc(ap, 38, 0, TAU, 32, Color(1, 0.9, 0.2), 4)
		draw_line(ap + Vector2(-50, 0), ap + Vector2(50, 0), Color(1, 0.9, 0.2), 3)
		draw_line(ap + Vector2(0, -50), ap + Vector2(0, 50), Color(1, 0.9, 0.2), 3)
	# ball
	draw_circle(ball_pos, 22, Color.WHITE)
	draw_arc(ball_pos, 22, 0, TAU, 24, Color.BLACK, 2)
