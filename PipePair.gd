extends Node2D

@export var speed: float = -200.0
@export var despawn_x: float = -600.0

func _process(delta: float) -> void:
	# 确保速度值合理
	if speed >= 0:
		speed = -200.0
	
	position.x += speed * delta
	if position.x < despawn_x:
		queue_free()
