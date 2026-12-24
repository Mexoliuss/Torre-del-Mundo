class_name Weapon
extends Node2D

@export var attack_type: String = "Attack"   # prefijo de la animación del jugador
@export var hit_start_frame: int = 2
@export var hit_end_frame: int = 4

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hit_pivot: Node2D = $PuntoDeAtaque
@onready var hitbox: HitBox = $PuntoDeAtaque/HitBox

var data: WeaponData


func setup(weapon_data: WeaponData) -> void:
	data = weapon_data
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

	hit_pivot.scale.x = -1.0 if anim.ends_with("_left") else 1.0

	var attacking := anim.begins_with(attack_type)
	var active := attacking and frame >= hit_start_frame and frame <= hit_end_frame
	hitbox.set_deferred("monitoring", active)
