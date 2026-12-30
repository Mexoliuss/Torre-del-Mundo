extends Node2D

const SHOOT_FRAME := 5   # cuadro en el que se suelta la flecha
const HURT_ANIM := "Hurt"
const DEATH_ANIM := "Death"
const KNOCKBACK_SPEED := 140.0
const KNOCKBACK_DECAY := 600.0

@export var arrow_scene: PackedScene
@export var data: EnemyData

@onready var health: HealthComponent = $HealthComponent
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var muzzle: Marker2D = $Muzzle
@onready var hurtbox: HurtBox = $HurtBox
@onready var loot: LootDropper = $LootDropper

var player: Node2D
var facing := "right"
var is_attacking := false
var cooldown_left := 0.0
var is_hurt := false
var is_dead := false
var knockback := Vector2.ZERO
var hit_direction := Vector2.ZERO

func _ready() -> void:
	player = get_tree().get_first_node_in_group("jugador")
	if data == null:
		push_error("Arquero sin EnemyData asignado")
		return
	health.set_max_health(data.get_max_health())
	loot.loot_table = data.loot_table
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)
	hurtbox.hit_received.connect(_on_hit_received)
	sprite.frame_changed.connect(_on_frame_changed)
	sprite.animation_finished.connect(_on_animation_finished)
	_play("Idle")


func _physics_process(delta: float) -> void:
	if is_hurt or is_dead:
		position += knockback * delta
		knockback = knockback.move_toward(Vector2.ZERO, KNOCKBACK_DECAY * delta)
		return
	cooldown_left = maxf(cooldown_left - delta, 0.0)
	if is_attacking or not is_instance_valid(player):
		return

	var to_player := player.global_position - global_position
	facing = "left" if to_player.x < 0.0 else "right"

	if to_player.length() <= data.detection_range and cooldown_left == 0.0:
		_start_attack()
	else:
		_play("Idle")

func _on_hit_received(hitbox: HitBox) -> void:
	hit_direction = (global_position - hitbox.get_source_position()).normalized()
	if hit_direction == Vector2.ZERO:
		hit_direction = Vector2.LEFT if facing == "right" else Vector2.RIGHT

func _start_attack() -> void:
	is_attacking = true
	muzzle.position.x = absf(muzzle.position.x) * (-1.0 if facing == "left" else 1.0)
	sprite.play("Attack_" + facing)


func _on_frame_changed() -> void:
	if is_attacking and sprite.animation.begins_with("Attack_") and sprite.frame == SHOOT_FRAME:
		_shoot()


func _shoot() -> void:
	if arrow_scene == null or not is_instance_valid(player):
		return
	var arrow := arrow_scene.instantiate()
	get_tree().current_scene.add_child(arrow)
	arrow.global_position = muzzle.global_position
	var dir := (player.global_position - muzzle.global_position).normalized()
	arrow.setup(dir, data.get_attack_damage())


func _on_animation_finished() -> void:
	if is_dead:
		loot.drop(sprite.global_position)
		queue_free()
		return
	if is_hurt:
		is_hurt = false
		hurtbox.invulnerable = false
		_play("Idle")
		return
	if sprite.animation.begins_with("Attack_"):
		is_attacking = false
		cooldown_left = data.attack_cooldown
		_play("Idle")


func _play(base: String) -> void:
	var anim := base + "_" + facing
	if sprite.animation != anim:
		sprite.play(anim)


func _on_damaged(_amount: int) -> void:
	if health.is_dead():
		return
	is_hurt = true
	is_attacking = false
	hurtbox.invulnerable = true
	knockback = hit_direction * KNOCKBACK_SPEED
	sprite.play("%s_%s" % [HURT_ANIM, facing])


func _on_died() -> void:
	is_dead = true
	is_hurt = false
	is_attacking = false
	hurtbox.invulnerable = true
	hurtbox.set_deferred("monitorable", false)   # el cadáver ya no recibe golpes ni flechas
	knockback = hit_direction * KNOCKBACK_SPEED
	sprite.play("%s_%s" % [DEATH_ANIM, facing])
