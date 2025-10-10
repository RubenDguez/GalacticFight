class_name Enemy extends Area2D

signal enemy_off_screen
signal enemy_destroyed
signal enemy_hit_target

@onready var game = $".."

const ROCKET = preload("res://Rocket/rocket.tscn")
const SPEED = 70

var pos = 0

func remove():
	set_process(false)
	queue_free()

func _process(delta: float) -> void:
	position.y += delta * SPEED
	if position.y >= get_viewport_rect().end.y:
		enemy_off_screen.emit()
		remove()

func _on_shoot_rocket_timeout() -> void:
	var rocket: Rocket = ROCKET.instantiate()
	rocket.position = Vector2(position)
	game.add_child(rocket)

func _on_area_entered(area: Area2D) -> void:
	if area is Misile or area is SpaceShip or area is Asteroid:
		remove()

	if area is Misile:
		enemy_destroyed.emit()

	if area is SpaceShip:
		enemy_hit_target.emit()
