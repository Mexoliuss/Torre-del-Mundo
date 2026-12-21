extends CharacterBody2D

@export var speed: float = 100.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var facing: String = "right"


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	move_and_slide()
	_update_animation(direction)


func _update_animation(direction: Vector2) -> void:
	var moving := direction != Vector2.ZERO

	if moving:
		if direction.x > 0.0:
			facing = "right" 
		else:
			if direction.x < 0.0:
				facing = "left"

	var prefix := "Walk_" if moving else "Idle_"
	_play(prefix + facing)


func _play(anim: String) -> void:
	if sprite.animation != anim:
		sprite.play(anim)
