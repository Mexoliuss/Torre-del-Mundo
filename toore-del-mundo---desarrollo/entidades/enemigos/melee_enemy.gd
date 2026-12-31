class_name MeleeEnemy
extends Enemy

@export var hit_start_frame: int = 2   # primer cuadro con daño activo
@export var hit_end_frame: int = 4     # último cuadro con daño activo

@onready var attack_pivot: Node2D = $PuntoDeAtaque
@onready var hitbox: HitBox = $PuntoDeAtaque/HitBox


func _ready() -> void:
	super()
	if data == null:
		return
	hitbox.damage = data.get_attack_damage()
	hitbox.set_deferred("monitoring", false)


func _start_attack() -> void:
	super()
	attack_pivot.scale.x = -1.0 if facing == "left" else 1.0


func _on_attack_frame(frame: int) -> void:
	hitbox.set_deferred("monitoring", frame >= hit_start_frame and frame <= hit_end_frame)


func _cancel_attack() -> void:
	hitbox.set_deferred("monitoring", false)
