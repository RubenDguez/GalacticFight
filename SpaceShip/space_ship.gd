class_name SpaceShip extends Area2D

signal _health_update
signal _is_alive

@onready var game = $".."
@onready var shoot_audio = $"ShootAudio"
@onready var power_up_audio = $"PowerUpAudio"

const MISILE = preload("res://Misile/misile.tscn")
const MARGIN: float = 50.0
const MAX_HEALTH: int = 10
const POWER_UP_VAL: int = 3
const ROCKET_DAMAGE: int = 2
const ENEMY_DAMAGE: int = 4
const ASTEROID_POWER: int = MAX_HEALTH

var SPEED: float = 600.0
var health = MAX_HEALTH
var max_misiles: int = 4

func misile_count() -> int:
	var count = 0
	for child in game.get_children():
		if child is Misile:
			count += 1
	return count

func _process(delta: float) -> void:
	if Input.is_action_pressed("move_left") and position.x > MARGIN:
		position.x -= SPEED * delta
		
	if Input.is_action_pressed("move_right") and position.x < (get_viewport_rect().end.x - MARGIN):
		position.x += SPEED * delta
		
	if Input.is_action_just_pressed("shoot") and misile_count() < max_misiles:
		var left_misile: Misile = MISILE.instantiate()
		var right_misile: Misile = MISILE.instantiate()
		left_misile.position = Vector2(position.x - 30, position.y)
		right_misile.position = Vector2(position.x + 30, position.y)
		game.add_child(left_misile)
		game.add_child(right_misile)
		shoot_audio.play()

func _on_area_entered(area: Area2D) -> void:
	if area is PowerUp:
		health += POWER_UP_VAL
		max_misiles += 2
		power_up_audio.play()
		if health > MAX_HEALTH:
			health = MAX_HEALTH
			
	if area is Rocket:
		health -= ROCKET_DAMAGE
		
	if area is Enemy:
		health -= ENEMY_DAMAGE
		
	if area is Asteroid:
		health -= ASTEROID_POWER
		
	if health <= 0:
		health = 0
		_is_alive.emit(false)
		
	_health_update.emit(health)
