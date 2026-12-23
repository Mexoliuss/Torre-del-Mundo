extends CharacterBody2D

@export var speed: float = 100.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_pivot: Node2D = $PuntoDeAtaque
@onready var attack_hitbox: HitBox = $PuntoDeAtaque/HitBox
@onready var health: HealthComponent = $HealthComponent

const HIT_START_FRAME := 2 #primer cuadro con daño activo
const HIT_END_FRAME := 3 # Ultimo cuadro con daño activo
const ATTACK_MOVE_FACTOR := 0.0 # 0 = quieto al atacar, 0.3 = se mueve lento

var facing: String = "right"
var is_attacking := false

func _ready() -> void:
	health.damaged.connect(func(amount): print("Jugador recibió ", amount, " | vida: ", health.current_health))
	health.died.connect(func(): print("Jugador muerto"))
	sprite.frame_changed.connect(_on_frame_changed)
	sprite.animation_finished.connect(_on_animation_finished)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Attack_base") and not is_attacking:
		_attack()
		
func _attack() -> void:
	##print("1. Ataque disparado")
	is_attacking = true
	var side := "left" if facing == "left" else "right"
	attack_pivot.scale.x = -1.0 if side == "left" else 1.0
	sprite.play("Attack_" + side)
	
func _on_frame_changed() -> void:
	if not is_attacking:
		return
	var active := sprite.frame >= HIT_START_FRAME and sprite.frame <= HIT_END_FRAME
	attack_hitbox.set_deferred("monitoring", active)

func _on_animation_finished() -> void:
	if sprite.animation.begins_with("Attack_"):
		attack_hitbox.set_deferred("monitoring", false)
		is_attacking = false

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var factor := ATTACK_MOVE_FACTOR if is_attacking else 1.0
	velocity = direction * speed * factor
	move_and_slide()
	
	if not is_attacking:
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
