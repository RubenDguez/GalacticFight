class_name Asteroid extends Area2D

@onready var POWER_UP = preload("res://PowerUp/power_up.tscn")
@onready var GAME = $".."

var rotation_speed: float = 0.5
var rotation_direction: float = 0.0
var health: int = 10

const SPEED: float = 20
const MARGIN: float = 200

func spawn_power_up():
	var power_up: PowerUp = POWER_UP.instantiate()
	power_up.position = Vector2(position)
	power_up.rotation_direction = rotation_direction
	GAME.add_child(power_up)

func remove():
	set_process(false)
	queue_free()

func _ready() -> void:
	rotation_direction = float(randi_range(0, 1))
	if rotation_direction == 0:
		rotation_direction = -1

func _process(delta: float) -> void:
	rotate(delta * rotation_speed * rotation_direction)
	position.x += SPEED * delta * rotation
	position.y += SPEED * 4 * delta

	if position.x > get_viewport_rect().end.x + MARGIN or \
		position.y > get_viewport_rect().end.y + MARGIN or \
		position.x < -MARGIN or position.y < -MARGIN or \
		health <= 0:
			remove()

func _on_area_entered(area: Area2D) -> void:
	if area is Misile or area is Rocket:
		health -= 2

	if area is Enemy:
		health -= 5
		
	if area is Misile and health <= 0:
		spawn_power_up()
