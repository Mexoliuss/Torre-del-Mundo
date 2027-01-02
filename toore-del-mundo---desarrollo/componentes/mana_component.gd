class_name ManaComponent
extends Node

signal mana_changed(current: float, maximum: float)
signal spend_failed

@export var max_mana: float = 50.0
@export var regen_per_second: float = 5.0
@export var regen_delay: float = 1.0   # segundos de espera tras gastar antes de regenerar

var current_mana: float
var _delay_left := 0.0


func _ready() -> void:
	current_mana = max_mana


func can_spend(amount: float) -> bool:
	return current_mana >= amount


# Devuelve false (y avisa) si no alcanza. Con costo 0 siempre devuelve true.
func spend(amount: float) -> bool:
	if amount <= 0.0:
		return true
	if not can_spend(amount):
		spend_failed.emit()
		return false
	current_mana -= amount
	_delay_left = regen_delay
	mana_changed.emit(current_mana, max_mana)
	return true


func restore(amount: float) -> void:
	current_mana = minf(current_mana + amount, max_mana)
	mana_changed.emit(current_mana, max_mana)


func set_max_mana(value: float) -> void:
	max_mana = value
	current_mana = value
	mana_changed.emit(current_mana, max_mana)


func _process(delta: float) -> void:
	if current_mana >= max_mana:
		return
	if _delay_left > 0.0:
		_delay_left -= delta
		return
	current_mana = minf(current_mana + regen_per_second * delta, max_mana)
	mana_changed.emit(current_mana, max_mana)
