class_name Misile extends Area2D

const SPEED = 300

func remove():
	set_process(false)
	queue_free()

func _process(delta: float) -> void:
	position.y -= delta * SPEED

	if position.y <= -50:
		remove()

func _on_area_entered(area: Area2D) -> void:
	if area is Rocket or area is Enemy or area is Asteroid:
		remove()
