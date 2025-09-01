extends CharacterBody2D

class_name Player

@export var fell_off_y: float = 200.0
@export var lives: int = 3
@export var camera_min: Vector2 = Vector2(-10000, 10000)
@export var camera_max: Vector2 = Vector2(10000, -10000)



const JUMP = preload("res://assets/sound/jump.wav")
const DAMAGE = preload("res://assets/sound/damage.wav")


@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var debug_label: Label = $"Debug Label"
@onready var shooter: Shooter = $Shooter
@onready var sound: AudioStreamPlayer2D = $Sound
@onready var hurt_timer: Timer = $HurtTimer
@onready var player_cam: Camera2D = $PlayerCam


const GRAVITY: float = 690.0
const JUMP_V: float = -270.0
const RUN: float = 100.0
const MAX_FALL: float = 350.0
const  HURT_JUMP_VELOCITY: Vector2 =Vector2(0, -130.0)


var _is_hurt: bool = false
var _invicinble: bool = false

func _ready() -> void:
	print ("Player ready")
	set_camera_limit()
	call_deferred("late_init")

func set_camera_limit() -> void:
	player_cam.limit_bottom = camera_min.y
	player_cam.limit_left = camera_min.x
	player_cam.limit_top = camera_max.y
	player_cam.limit_right = camera_max.x



func late_init() -> void:
	SignalHub.emit_on_player_hit(lives, false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot") == true:
		var dir: Vector2 = Vector2.LEFT if sprite_2d.flip_h else Vector2.RIGHT
		shooter.shoot(dir)



func _enter_tree() -> void:
	add_to_group(Constants.PLAYER_GROUP)


func _physics_process(delta: float) -> void:
	velocity.y += GRAVITY * delta
	
	get_input()
	
	velocity.y = clampf(velocity.y, JUMP_V, MAX_FALL)
	
	move_and_slide()
	#update_debug_label()
	fallen_off()

func play_effect(effect: AudioStream) ->void:
	sound.stop()
	sound.stream = effect
	sound.play()


func get_input() ->void:
	if _is_hurt == true:
		return
	

	if is_on_floor() and Input.is_action_just_pressed("jump") == true:
		velocity.y = JUMP_V
		play_effect(JUMP)
	
	velocity.x = RUN * Input.get_axis("left", "right")
	if is_equal_approx(velocity.x, 0.0) == false:
		sprite_2d.flip_h = velocity.x < 0

#func update_debug_label() -> void:
	#var ds: String = ""
	#ds += "Floor: %s LV:%d\n" % [is_on_floor(), lives]
	#ds += "V:%.1f,%.1f\n" % [velocity.x, velocity.y]
	#ds += "P:%.1f,%.1f" % [global_position.x, global_position.y]
	#debug_label.text = ds



func fallen_off() -> void:
	if global_position.y < fell_off_y:
		return
	reduce_lives(lives)


func go_invincible() -> void:
	if _invicinble == true:
		return
	_invicinble = true
	var tween: Tween = create_tween()
	
	for i in range(3):
		tween.tween_property(sprite_2d, "modulate", Color("#ffffff", 0.0), 0.5)
		tween.tween_property(sprite_2d, "modulate", Color("#ffffff", 1.0), 0.5)
	tween.tween_property(self, "_invicinble", false, 0)

func reduce_lives(reduction: int) -> bool:
	lives -= reduction
	SignalHub.emit_on_player_hit(lives, true)
	if lives<= 0:
		set_physics_process(false)
		return false
	return true

func apply_hurt_jump() -> void:
	_is_hurt = true
	velocity = HURT_JUMP_VELOCITY
	hurt_timer.start()
	play_effect(DAMAGE)


func apply_hit() -> void:
	
	if _invicinble == true:
		return
	
	if reduce_lives(1) == false:
		return
	
	
	go_invincible()
	apply_hurt_jump()


func _on_hit_box_area_entered(area: Area2D) -> void:
	call_deferred("apply_hit")


func _on_hurt_timer_timeout() -> void:
	_is_hurt = false
