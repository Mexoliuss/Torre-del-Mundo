extends Node2D

const SHOOT_FRAME := 5   # cuadro en el que se suelta la flecha

@export var arrow_scene: PackedScene
@export var detection_range: float = 200.0
@export var attack_cooldown: float = 1.5
@export var arrow_damage: int = 8

@onready var health: HealthComponent = $HealthComponent
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var muzzle: Marker2D = $Muzzle

var player: Node2D
var facing := "right"
var is_attacking := false
var cooldown_left := 0.0


func _ready() -> void:
	player = get_tree().get_first_node_in_group("jugador")
	health.set_max_health(int(GameState.scale_stat(health.max_health)))
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)
	sprite.frame_changed.connect(_on_frame_changed)
	sprite.animation_finished.connect(_on_animation_finished)
	_play("Idle")


func _physics_process(delta: float) -> void:
	cooldown_left = maxf(cooldown_left - delta, 0.0)
	if is_attacking or not is_instance_valid(player):
		return

	var to_player := player.global_position - global_position
	facing = "left" if to_player.x < 0.0 else "right"

	if to_player.length() <= detection_range and cooldown_left == 0.0:
		_start_attack()
	else:
		_play("Idle")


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
	arrow.setup(dir, int(GameState.scale_stat(arrow_damage)))


func _on_animation_finished() -> void:
	if sprite.animation.begins_with("Attack_"):
		is_attacking = false
		cooldown_left = attack_cooldown
		_play("Idle")


func _play(base: String) -> void:
	var anim := base + "_" + facing
	if sprite.animation != anim:
		sprite.play(anim)


func _on_damaged(_amount: int) -> void:
	print("Archer recibió: ", _amount, " | vida: ", health.current_health)


func _on_died() -> void:
	queue_free()   # acá irán la animación de muerte y los drops
