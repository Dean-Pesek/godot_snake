extends Node

@export var snake_scene : PackedScene

# game vars
var score : int
var game_started : bool = false

# grid
var cells : int = 20
var cell_size : int = 50

# snake data
var prev_data : Array
var current_data : Array
var snake : Array[Node]

# food
var food_pos : Vector2
var regen_food : bool = true

# movement
var start_pos = Vector2(9,9)
var up = Vector2(0, -1)
var down = Vector2(0, 1)
var left = Vector2(-1, 0)
var right = Vector2(1, 0)
var current_direction : Vector2
var can_move: bool

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	new_game()


func new_game():
	get_tree().paused = false
	get_tree().call_group("segments", "queue_free")

	score = 0
	update_score_hud()

	$GameOverMenu.visible = false

	current_direction = up
	can_move = true

	generate_snake()
	move_food()


func end_game(has_won: bool):
	can_move = false
	game_started = false
	$MoveTimer.stop()
	$GameOverMenu.show()
	get_tree().paused = true
	
	var label = $GameOverMenu.get_node("GameOverLabel")
	if has_won:
		label.text = "CONGRATS!"
	else:
		label.text = "YOU LOSE, GET FUCKED"


func win():
	end_game(true)

func lose():
	end_game(false)


func  generate_snake():
	prev_data.clear()
	current_data.clear()
	snake.clear()
	
	# create segments vertically down
	for i in range(5):
		add_segment(start_pos + Vector2(0, i))


func add_segment(pos : Vector2):
	current_data.append(pos)
	var SnakeSegment = snake_scene.instantiate()
	SnakeSegment.position = (pos * cell_size) + Vector2(0, cell_size)
	add_child(SnakeSegment)
	snake.append(SnakeSegment)


func update_score_hud():
	$Hud.get_node("ScorePanel").get_node("ScoreLabel").text = "SCORE: " + str(score)


func move():
	if can_move:
		if Input.is_action_just_pressed("move_up") and current_direction != down:
			current_direction = up
			can_move = false
			if not game_started:
				start_game()
		if Input.is_action_just_pressed("move_down") and current_direction != up:
			current_direction = down
			can_move = false
			if not game_started:
				start_game()
		if Input.is_action_just_pressed("move_left") and current_direction != right:
			current_direction = left
			can_move = false
			if not game_started:
				start_game()
		if Input.is_action_just_pressed("move_right") and current_direction != left:
			current_direction = right
			can_move = false
			if not game_started:
				start_game()


func start_game():
	game_started = true
	$MoveTimer.start()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	move()


func _on_move_timer_timeout() -> void:
	can_move = true
	prev_data  = [] + current_data
	current_data[0] += current_direction
	for i in range(len(current_data)):
		# move each segment in current direction
		if i > 0: # don't apply to head
			current_data[i] = prev_data[i - 1]
		snake[i].position = (current_data[i] * cell_size) + Vector2(0, cell_size)
	
	check_out_of_bounds()
	check_ate_own_ass()
	check_ate_food()


func check_out_of_bounds():
	# get current head
	var x = current_data[0].x
	var y = current_data[0].y
	
	if x < 0 or x > cells - 1:
		lose()
	elif y < 0 or y > cells - 1:
		lose()


func check_ate_own_ass():
	var head_pos = current_data[0]
	
	# see if head collides with other body parts
	if head_pos in current_data.slice(1):
		lose()


func check_ate_food():
	var head_pos = current_data[0]
	
	if head_pos == food_pos:
		score += 1
		update_score_hud()
		# total grid size, minus starting count
		if score >= (cells * cells) - 3:
			win()
		add_segment(prev_data[len(prev_data) - 1])
		move_food()
	

func move_food():
	while regen_food:
		regen_food = false
		var x = randi_range(0, cells - 1)
		var y = randi_range(0, cells - 1)
		food_pos = Vector2(x, y)
		if food_pos in current_data:
			regen_food = true
		
	$Food.position = (food_pos * cell_size) + Vector2(0, cell_size)
	regen_food = true


func _on_game_over_menu_restart() -> void:
	prev_data.clear()
	current_data.clear()
	snake.clear()
	
	new_game()
