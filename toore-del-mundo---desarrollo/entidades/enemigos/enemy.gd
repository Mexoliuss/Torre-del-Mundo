class_name Enemy
extends CharacterBody2D

# Prefijos de animación. Si tus animaciones llevan mayúscula, se cambia acá.
const ANIM_IDLE := "Idle"
const ANIM_WALK := "Walk"
const ANIM_ATTACK := "Attack"
const ANIM_HURT := "Hurt"
const ANIM_DEATH := "Death"
const KNOCKBACK_SPEED := 140.0
const KNOCKBACK_DECAY := 600.0
const LOSE_RANGE_FACTOR := 1.5   # una vez que te persigue, te pierde a 1.5x el rango
const DIR_NAMES: Array[String] = [
	"right", "down_right", "down", "down_left",
	"left", "up_left", "up", "up_right",
]

# Devuelve 0 a 7, en el sentido de las agujas del reloj desde la derecha.
func _direction_index(dir: Vector2, eight: bool) -> int:
	if not eight:
		return 4 if dir.x < 0.0 else 0
	return posmod(roundi(dir.angle() / (PI / 4.0)), 8)

@export var data: EnemyData

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health: HealthComponent = $HealthComponent
@onready var hurtbox: HurtBox = $HurtBox
@onready var status: StatusComponent = $StatusComponent
@onready var loot: LootDropper = $LootDropper

var player: Node2D
var facing := "right"
var is_chasing := false
var is_attacking := false
var is_hurt := false
var is_dead := false
var cooldown_left := 0.0
var knockback := Vector2.ZERO
var hit_direction := Vector2.ZERO


func _ready() -> void:
	if data == null:
		push_error("%s sin EnemyData asignado" % name)
		set_physics_process(false)
		return
	health.set_max_health(data.get_max_health())
	loot.loot_table = data.loot_table
	hurtbox.hit_received.connect(_on_hit_received)
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)
	sprite.frame_changed.connect(_on_frame_changed)
	sprite.animation_finished.connect(_on_animation_finished)
	status.effect_started.connect(func(effect): modulate = effect.tint)
	status.effect_ended.connect(func(_effect): modulate = Color.WHITE)
	_play(ANIM_IDLE)


func _physics_process(delta: float) -> void:
	cooldown_left = maxf(cooldown_left - delta, 0.0)

	if is_hurt or is_dead:
		velocity = knockback
		knockback = knockback.move_toward(Vector2.ZERO, KNOCKBACK_DECAY * delta)
		move_and_slide()
		return

	if is_attacking:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	_think()


# --- Comportamiento: perseguir y atacar -------------------------------------

func _think() -> void:
	var target := _get_player()
	if target == null or target.get("is_dead"):
		_stop()
		return

	var to_player := target.global_position - global_position
	var distance := to_player.length()
	var limit := data.detection_range * (LOSE_RANGE_FACTOR if is_chasing else 1.0)
	is_chasing = distance <= limit
	if not is_chasing:
		_stop()
		return

	if absf(to_player.x) > 2.0:
		facing = "left" if to_player.x < 0.0 else "right"

	if distance <= data.attack_range:
		velocity = Vector2.ZERO
		if cooldown_left == 0.0:
			_start_attack()
		else:
			_play(ANIM_IDLE)
	else:
		velocity = to_player.normalized() * data.move_speed
		_play(ANIM_WALK if data.move_speed > 0.0 else ANIM_IDLE)
	move_and_slide()


func _stop() -> void:
	velocity = Vector2.ZERO
	_play(ANIM_IDLE)
	move_and_slide()


func _get_player() -> Node2D:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("jugador")
	return player


# --- Para que cada monstruo reemplace ---------------------------------------

func _start_attack() -> void:
	is_attacking = true
	sprite.play("%s_%s" % [ANIM_ATTACK, facing])


func _on_attack_frame(_frame: int) -> void:
	pass


func _cancel_attack() -> void:
	pass


# --- Daño y muerte (mismo esquema que el jugador) ---------------------------

func _on_hit_received(hitbox: HitBox) -> void:
	hit_direction = (global_position - hitbox.get_source_position()).normalized()
	if hit_direction == Vector2.ZERO:
		hit_direction = Vector2.LEFT if facing == "right" else Vector2.RIGHT


func _on_damaged(_amount: int) -> void:
	if health.is_dead():
		return
	is_hurt = true
	is_attacking = false
	_cancel_attack()
	hurtbox.invulnerable = true
	knockback = hit_direction * KNOCKBACK_SPEED
	sprite.play("%s_%s" % [ANIM_HURT, facing])


func _on_died() -> void:
	is_dead = true
	is_hurt = false
	is_attacking = false
	_cancel_attack()
	hurtbox.invulnerable = true
	hurtbox.set_deferred("monitorable", false)
	knockback = hit_direction * KNOCKBACK_SPEED
	sprite.play("%s_%s" % [ANIM_DEATH, facing])


func _on_frame_changed() -> void:
	if is_attacking and sprite.animation.begins_with(ANIM_ATTACK):
		_on_attack_frame(sprite.frame)


func _on_animation_finished() -> void:
	if is_dead:
		loot.drop(sprite.global_position)
		queue_free()
		return
	if is_hurt:
		is_hurt = false
		hurtbox.invulnerable = false
		_play(ANIM_IDLE)
		return
	if is_attacking:
		is_attacking = false
		cooldown_left = data.attack_cooldown
		_cancel_attack()
		_play(ANIM_IDLE)


func _play(base: String) -> void:
	var anim := "%s_%s" % [base, facing]
	if not sprite.sprite_frames.has_animation(anim):
		anim = "%s_%s" % [ANIM_IDLE, facing]   # sin animación de caminata, usa idle
	if sprite.animation != anim:
		sprite.play(anim)
