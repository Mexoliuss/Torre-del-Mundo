class_name Weapon
extends Node2D

@export var attack_type: String = "Attack"
@export var hit_start_frame: int = 2
@export var hit_end_frame: int = 4

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hit_pivot: Node2D = get_node_or_null("PuntoDeAtaque")
@onready var hitbox: HitBox = get_node_or_null("PuntoDeAtaque/HitBox")

var data: WeaponData


func setup(weapon_data: WeaponData) -> void:
	data = weapon_data
	if hitbox:
		hitbox.damage = weapon_data.base_damage
		hitbox.set_deferred("monitoring", false)


# El jugador llama a esto cada vez que cambia su animación o su cuadro.
func sync(anim: StringName, frame: int) -> void:
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim):
		sprite.visible = true
		if sprite.animation != anim:
			sprite.animation = anim
		sprite.frame = frame
	else:
		sprite.visible = false

	_process_attack(anim, frame, anim.begins_with(attack_type))


# Comportamiento por defecto (cuerpo a cuerpo). Las armas a distancia lo reemplazan.
func _process_attack(anim: StringName, frame: int, attacking: bool) -> void:
	if hit_pivot:
		hit_pivot.scale.x = -1.0 if anim.ends_with("_left") else 1.0
	if hitbox == null:
		return
	var active := attacking and frame >= hit_start_frame and frame <= hit_end_frame
	hitbox.set_deferred("monitoring", active)
