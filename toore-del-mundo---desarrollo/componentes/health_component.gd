class_name HealthComponent
extends Node

signal health_changed(current: int, maximum: int)
signal damaged(amount: int)
signal died

@export var max_health: int = 100

var current_health: int

func _ready() -> void:
	current_health = max_health
	
func set_max_health(value: int) -> void:
	max_health = value
	current_health = value
	health_changed.emit(current_health, max_health)
	
func take_damage(amount: int) -> void:
	##print("4. take_damage | daño: ", amount, " | vida: ", current_health, " | max: ", max_health)
	if is_dead():
		return
	
	current_health = maxi(current_health - amount, 0)
	damaged.emit(amount)
	health_changed.emit(current_health, max_health)
	if current_health == 0:
		died.emit()
		
func heal(amount: int) -> void:
	if is_dead():
		return
	current_health = mini(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)
	
func is_dead() -> bool:
	return current_health <= 0
