class_name Rocket extends Area2D

signal rocket_destroyed
signal rocket_hit_target

const SPEED = 200

func remove():
	set_process(false)
	queue_free()

func _process(delta: float) -> void:
	position.y += delta * SPEED
	if position.y >= get_viewport_rect().end.y:
		remove()

func _on_area_entered(area: Area2D) -> void:
	if area is Misile or area is SpaceShip or area is Asteroid:
		remove()

	if area is Misile:
		rocket_destroyed.emit()

	if area is SpaceShip:
		rocket_hit_target.emit()
