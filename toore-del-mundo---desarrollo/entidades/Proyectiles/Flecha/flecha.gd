extends Node2D

@export var speed: float = 220.0
@export var lifetime: float = 3.0

@onready var hitbox: HitBox = $HitBox

var direction := Vector2.RIGHT
var age := 0.0


func _ready() -> void:
	hitbox.area_entered.connect(_on_hit)
	hitbox.body_entered.connect(_on_hit)


func setup(dir: Vector2, damage: int) -> void:
	direction = dir
	rotation = dir.angle()
	hitbox.damage = damage


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	age += delta
	if age >= lifetime:
		queue_free()


func _on_hit(_other: Node) -> void:
	queue_free()
