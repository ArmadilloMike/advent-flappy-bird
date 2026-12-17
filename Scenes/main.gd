extends Node

@export var pipe_scene : PackedScene
var game_running : bool
var game_over : bool
var scroll
var score
const SCROLL_SPEED : int = 4
var screen_size : Vector2i
var ground_height : int
var pipes : Array
const PIPE_DELAY : int = 100
const PIPE_RANGE : int = 200
var bird_one_dead : bool = false
var bird_two_dead : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_window().size
	ground_height = $Ground.get_node("Sprite2D").texture.get_height()
	new_game()

func new_game():
	# reset vars
	game_running = false
	game_over = false
	score = 0
	scroll = 0
	$ScoreLabel.text = "SCORE: " + str(score)
	$GameOver.hide()
	get_tree().call_group("pipes", "queue_free")
	pipes.clear()
	generate_pipes()
	bird_one_dead = false
	bird_two_dead = false
	$Bird1.reset()
	$Bird2.reset()
	
func _input(event):
	if game_over == false:
		if game_running == false:
			if (event is InputEventMouseButton and event.pressed and (event.button_index == MOUSE_BUTTON_LEFT or event.button_index == MOUSE_BUTTON_RIGHT)) \
			or (event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_W or event.keycode == KEY_UP)):
				start_game()
		elif event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_W and $Bird1.flying and not bird_one_dead:
				$Bird1.flap()
				check_top($Bird1)
			elif event.keycode == KEY_UP and $Bird2.flying and not bird_two_dead:
				$Bird2.flap()
				check_top($Bird2)


func start_game():
	game_running = true
	$Bird1.flying = true
	$Bird2.flying = true
	$Bird1.flap()
	$Bird2.flap()
	$PipeTimer.start()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if game_running:
		scroll += SCROLL_SPEED
		# reset scroll
		if scroll >= screen_size.x:
			scroll = 0
		# move ground node
		$Ground.position.x = -scroll
		for pipe in pipes:
			pipe.position.x -= SCROLL_SPEED

func _on_pipe_timer_timeout() -> void:
	generate_pipes()
	
func generate_pipes():
	var pipe = pipe_scene.instantiate()
	pipe.position.x = screen_size.x + PIPE_DELAY
	pipe.position.y = (screen_size.y - ground_height) / 2 + randi_range(-PIPE_RANGE, PIPE_RANGE)
	# Pass the bird that hit the pipe into the signal callback
	pipe.hit.connect(bird_hit)
	pipe.scored.connect(scored)
	add_child(pipe)
	pipes.append(pipe)
	
func scored():
	score += 1
	$ScoreLabel.text = "SCORE: " + str(score)

func check_top(bird):
	if bird.position.y < 0:
		kill_bird(bird)

func kill_bird(bird):
	if bird == $Bird1 and not bird_one_dead:
		bird_one_dead = true
		$Bird1.falling = true
		$Bird1.flying = false
	elif bird == $Bird2 and not bird_two_dead:
		bird_two_dead = true
		$Bird2.falling = true
		$Bird2.flying = false
		
	check_game_over()

func check_game_over():
	if bird_one_dead and bird_two_dead:
		stop_game()
		
func stop_game():
	$PipeTimer.stop()
	$GameOver.show()
	$Bird1.flying = false
	$Bird2.flying = false
	game_running = false
	game_over = true

# Make sure your Pipe and Ground scripts emit the body/bird that collided!
func bird_hit(body):
	kill_bird(body)

func _on_ground_hit(body) -> void:
	if body == $Bird1:
		$Bird1.falling = false
		kill_bird($Bird1)
	elif body == $Bird2:
		$Bird2.falling = false
		kill_bird($Bird2)

func _on_game_over_restart() -> void:
	new_game()
