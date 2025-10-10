class_name Game extends Node2D

# Scenarios
@onready var ENEMY = preload("res://Enemy/enemy.tscn")
@onready var ASTEROID = preload("res://Asteroid/asteroid.tscn")

# Characters
@onready var space_ship = $"SpaceShip"

# Timers
@onready var spawn_enemy_timer = $"SpawnEnemyTimer"
@onready var spawn_asteroid_timer = $"SpawnAsteroidTimer"

# Labels
@onready var game_over_label = $"Labels/GameOver"
@onready var health_label = $"Labels/Health"
@onready var best_score_label: Label = $Labels/BestScore
@onready var score_label = $"Labels/Score"
@onready var new_best_score_label: Label = $Labels/NewBestScore

# Audio
@onready var bg_audio = $"BGAudio"
@onready var explode_audio = $"ExpodeAudio"
@onready var enemy_exposion = $"EnemyExplosion"

const MARGIN: float = 50.0
const MAX_ASTEROIDS: int = 3
const BEST_SCORE_FILE_PATH: String = "res://Data/bestscore.txt"

var MAX_ENEMIES: int = 4
var score: int = 0
var best_score: int = 0

var SCORE_DATA: ScoreData = ScoreData.new()

#func read_best_score(path: String) -> String:
	#var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	#var content: String = file.get_as_text()
	#file.close()
	#return content
	#
#func write_best_score(path: String) -> void:
	#var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	#file.store_string(str(score))
	#file.close()

func update_stats():
	score_label.text = "Score: " + str(score)

func game_over():
	bg_audio.stop()
	explode_audio.play()
	spawn_enemy_timer.stop()
	spawn_asteroid_timer.stop()
	for child in get_children():
		if child is SpaceShip or \
			child is Enemy or \
			child is Misile or \
			child is Rocket or \
			child is Asteroid or \
			child is PowerUp:
				remove_child(child)
				
	game_over_label.visible = true
	
	if (score > best_score):
		new_best_score_label.text = "New Best Score: " + str(score)
		new_best_score_label.visible = true
		SCORE_DATA.write_best_score(score)

func calc_position(curr_positions: Array[int]) -> int:
	var pos_x: int = int(randf_range(1, 23)) * 100
	if curr_positions.is_empty() or pos_x not in curr_positions:
		return pos_x
		
	return calc_position(curr_positions)

func spawn_enemy():
	var current_positions: Array[int] = []
	for child in get_children():
		if child is Enemy:
			current_positions.append(child.pos)
	var pos_x = calc_position(current_positions)
	var enemy: Enemy = ENEMY.instantiate()
	enemy.pos = pos_x
	enemy.position.x = pos_x
	enemy.enemy_off_screen.connect(_on_enemy_off_screen)
	enemy.enemy_destroyed.connect(_on_enemy_destroyed)
	add_child(enemy)

func spawn_asteroid():
	var asteroid: Asteroid = ASTEROID.instantiate()
	var pos_x: float = clampf(randf_range(0.0, get_viewport_rect().end.x),MARGIN, get_viewport_rect().end.x - MARGIN)
	asteroid.position = Vector2(pos_x, -50)
	add_child(asteroid)

func enemy_count() -> int:
	var count: int = 0
	for child in get_children():
		if child is Enemy:
			count += 1
	return count

func asteroid_count() -> int:
	var count: int = 0
	for child in get_children():
		if child is Asteroid:
			count += 1
	return count

func rocket_connect() -> void:
	for child in get_children():
		if child is Rocket:
			if not child.rocket_destroyed.get_connections().size():
				child.rocket_destroyed.connect(_on_rocket_destroyed)

func update_score():
	score_label.text = "Score: " + str(score)
	if score > 0 and score % 2000 == 0:
		MAX_ENEMIES += 1

func update_health(health: int = space_ship.health):
	health_label.text = "Health: " + str(health)

func _ready() -> void:
	best_score = int(SCORE_DATA.read_best_score())
	game_over_label.text = "Game Over"
	best_score_label.text = "Best Score: " + str(best_score)
	update_score()
	update_health()
	spawn_enemy()

func _process(_delta: float) -> void:
	rocket_connect()
	update_stats()

func _on_spawn_enemy_timeout() -> void:
	if enemy_count() < MAX_ENEMIES:
		spawn_enemy()

func _on_spawn_asteroid_timer_timeout() -> void:
	if asteroid_count() < MAX_ASTEROIDS:
		spawn_asteroid()

func _on_rocket_destroyed() -> void:
	score += 10

func _on_enemy_destroyed() -> void:
	score += 100
	space_ship.SPEED += 5
	enemy_exposion.play()

func _on_enemy_off_screen() -> void:
	game_over()

func _on_space_ship_health_update(health) -> void:
	update_health(health)

func _on_space_ship_is_alive(isAlive) -> void:
	if not isAlive:
		game_over()
