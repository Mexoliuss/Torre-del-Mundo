class_name HurtBox
extends Area2D

signal hit_received(hitbox: HitBox)

@export var health: HealthComponent

var invulnerable := false

func receive_hit(hitbox: HitBox) -> void:
	##print("3. hurtbox recibió, health asignado: ", health != null)
	if invulnerable or (health and health.is_dead()):
		return
	hit_received.emit(hitbox)
	if health:
		health.take_damage(hitbox.damage)
	
