class_name HurtBox
extends Area2D

signal hit_received(hitbox: HitBox)

@export var health: HealthComponent

func receive_hit(hitbox: HitBox) -> void:
	##print("3. hurtbox recibió, health asignado: ", health != null)
	if health:
		health.take_damage(hitbox.damage)
	hit_received.emit(hitbox)
