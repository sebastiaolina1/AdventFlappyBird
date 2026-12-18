extends Node

@export var pipe_scene : PackedScene
var game_running : bool
var game_over : bool
var scroll
var score
const SCROLL_SPEED : int = 4
var screen_size : Vector2i
var ground_heigh : int
var pipes : Array
const PIPE_DELAY : int = 100
const PIPE_RANGE : int = 170
var music_playing : bool = true

func _ready():
	$Music.play()
	screen_size = get_window().size
	ground_heigh = $Ground.get_node("Sprite2D").texture.get_height()
	new_game()
	$Ground.hit.connect(bird_hit)

func new_game():
	game_running = false
	game_over = false
	score = 0
	$ScoreLabel.text = "SCORE: " + str(score)
	$CanvasLayer.hide()
	scroll = 0

	for pipe in pipes:
		pipe.queue_free()
	pipes.clear()

	generate_pipes()
	$CharacterBody2D.reset()

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_0:
			music_playing = !music_playing
			$Music.stream_paused = !music_playing
	if game_over == false:
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				if game_running == false:
					start_game()
				else:
					if($CharacterBody2D.flying):
						$CharacterBody2D.flap()

func start_game():
	game_running = true
	$CharacterBody2D.flying = true
	$CharacterBody2D.flap()
	$PipeTimer.start()
	

func _process(_delta):
	if game_running:
		scroll += SCROLL_SPEED
		if(scroll >= screen_size.x):
			scroll = 0
		$Ground.position.x = -scroll

		if $CharacterBody2D.position.y < 0:
			$CharacterBody2D.falling = true
			stop_game()

	for pipe in pipes:
		if game_running:
			pipe.position.x -= SCROLL_SPEED

func _on_pipe_timer_timeout():
	generate_pipes()

func stop_game():
	$PipeTimer.stop()
	$CanvasLayer.show()
	$CharacterBody2D.flying = false
	game_running = false
	game_over = true

func generate_pipes():
	var pipe = pipe_scene.instantiate()
	pipe.position.x = screen_size.x*3 + PIPE_DELAY
	pipe.position.y = (screen_size.y - ground_heigh)/2 + randi_range(-PIPE_RANGE, PIPE_RANGE)
	pipe.hit.connect(bird_hit)
	pipe.scored.connect(scored)
	add_child(pipe)
	pipes.append(pipe)

func scored():
	score += 1
	$ScoreLabel.text = "SCORE: " + str(score)

func bird_hit():
	$CharacterBody2D.falling = true
	stop_game()

func _on_canvas_layer_restart():
	new_game()
