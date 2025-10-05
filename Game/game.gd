class_name Game extends Node2D

@onready var ENEMY = preload("res://Enemy/enemy.tscn")
@onready var ASTEROID = preload("res://Asteroid/asteroid.tscn")
@onready var space_ship = $"SpaceShip"
@onready var spawn_enemy_timer = $"SpawnEnemyTimer"
@onready var spawn_asteroid_timer = $"SpawnAsteroidTimer"
@onready var game_over_label = $"Labels/GameOver"
@onready var health_label = $"Labels/Health"
@onready var score_label = $"Labels/Score"
@onready var bg_audio = $"BGAudio"
@onready var explode_audio = $"ExpodeAudio"
@onready var enemy_exposion = $"EnemyExplosion"

const MARGIN: float = 40.0
const MAX_ASTEROIDS: int = 3

var MAX_ENEMIES: int = 4
var score: int = 0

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

func spawn_enemy():
	var enemy: Enemy = ENEMY.instantiate()
	var pos_x: float = clampf(randf_range(0.0, get_viewport_rect().end.x),MARGIN, get_viewport_rect().end.x - MARGIN)
	enemy.position = Vector2(pos_x, 0)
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
	if score % 2000 == 0:
		MAX_ENEMIES += 1

func update_health(health: int = space_ship.health):
	health_label.text = "Health: " + str(health)

func _ready() -> void:
	game_over_label.text = "Game Over"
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
