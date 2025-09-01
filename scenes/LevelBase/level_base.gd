extends Node2D

const ENEMY_BULLET = preload("res://scenes/BaseBullet/enemybullet/enemy_bullet.tscn")



func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("test") == true:
		var b = ENEMY_BULLET.instantiate()
		add_child(b)
		
	
	
func _ready() -> void:
	get_tree().paused = false
	
	
	
	
	
	
	
	
	
	
	
