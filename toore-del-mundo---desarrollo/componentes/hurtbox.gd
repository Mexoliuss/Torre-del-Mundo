class_name HurtBox
extends Area2D

signal hit_received(hitbox: HitBox)

@export var health: HealthComponent
@export var status: StatusComponent

var invulnerable := false

func receive_hit(hitbox: HitBox) -> void:
	if invulnerable or (health and health.is_dead()):
		return
	hit_received.emit(hitbox)
	if health:
		health.take_damage(hitbox.damage)
	if status and hitbox.effect and not (health and health.is_dead()):
		status.apply(hitbox.effect)
	
