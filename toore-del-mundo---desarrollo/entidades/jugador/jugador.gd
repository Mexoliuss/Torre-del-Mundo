extends CharacterBody2D

@export var speed: float = 100.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_pivot: Node2D = $PuntoDeAtaque
@onready var attack_hitbox: HitBox = $PuntoDeAtaque/HitBox

var facing: String = "right"
var is_attacking := false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Attack_base") and not is_attacking:
		_attack()
		
func _attack() -> void:
	##print("1. Ataque disparado")
	is_attacking = true
	attack_pivot.scale.x = 1.0 if facing == "left" else -1.0
	attack_hitbox.monitoring = true
	await get_tree().create_timer(0.15).timeout
	attack_hitbox.monitoring = false
	await get_tree().create_timer(0.25).timeout
	is_attacking = false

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
