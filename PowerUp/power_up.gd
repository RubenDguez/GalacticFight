class_name PowerUp extends Area2D

const SPEED: float = 160.0
const ROTATION_SPEED: int = 5

var rotation_direction: int = 1

func remove():
	set_process(false)
	queue_free()

func _process(delta: float) -> void:
	position.y += SPEED * delta
	rotate(ROTATION_SPEED * rotation_direction * delta)
	
	if position.y > get_viewport_rect().end.y:
		remove()

func _on_area_entered(area: Area2D) -> void:
	if area is SpaceShip:
		remove()
