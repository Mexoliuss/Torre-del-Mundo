extends Node2D

@export var speed: float = 180.0
@export var lifetime: float = 2.5
@export var rotate_impact: bool = true   # false: el destello queda siempre derecho (radial)
@export var keep_upright: bool = true    # evita que el sprite quede de cabeza al ir hacia la izquierda

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: HitBox = $HitBox

var direction := Vector2.RIGHT
var age := 0.0
var exploding := false


func _ready() -> void:
	hitbox.area_entered.connect(_on_hit)
	hitbox.body_entered.connect(_on_hit)
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.play("travel")


func setup(dir: Vector2, damage: int) -> void:
	direction = dir
	rotation = dir.angle()
	hitbox.damage = damage
	if keep_upright and dir.x < 0.0:
		sprite.flip_v = true


func _physics_process(delta: float) -> void:
	if exploding:
		return
	position += direction * speed * delta
	age += delta
	if age >= lifetime:
		_explode()


func _on_hit(_other: Node) -> void:
	_explode()


func _explode() -> void:
	if exploding:
		return
	exploding = true
	hitbox.set_deferred("monitoring", false)   # un solo golpe, aunque el destello dure
	if not rotate_impact:
		sprite.global_rotation = 0.0
	sprite.play("impact")


func _on_animation_finished() -> void:
	if sprite.animation == "impact":
		queue_free()
