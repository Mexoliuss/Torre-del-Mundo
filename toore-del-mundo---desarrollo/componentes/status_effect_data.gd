class_name StatusComponent
extends Node

signal effect_started(effect: StatusEffectData)
signal effect_ended(effect: StatusEffectData)

@export var health: HealthComponent

# id del efecto -> { "data", "tick_left", "ticks_left" }
var _active: Dictionary[StringName, Dictionary] = {}


func apply(effect: StatusEffectData) -> void:
	if effect == null or health == null or health.is_dead():
		return
	var is_new := not _active.has(effect.id)
	_active[effect.id] = {
		"data": effect,
		"tick_left": effect.tick_interval if is_new else _active[effect.id]["tick_left"],
		"ticks_left": effect.total_ticks(),
	}
	if is_new:
		effect_started.emit(effect)


func has_effect(id: StringName) -> bool:
	return _active.has(id)


func clear_all() -> void:
	for id in _active.keys():
		effect_ended.emit(_active[id]["data"])
	_active.clear()


func _physics_process(delta: float) -> void:
	if health == null or _active.is_empty():
		return
	if health.is_dead():
		clear_all()
		return
	for id in _active.keys():
		var state: Dictionary = _active[id]
		var data: StatusEffectData = state["data"]
		state["tick_left"] -= delta
		if state["tick_left"] <= 0.0:
			state["tick_left"] += data.tick_interval
			state["ticks_left"] -= 1
			health.take_damage(data.damage_per_tick, true)
			if health.is_dead():
				return   # el próximo cuadro limpia los efectos
		if state["ticks_left"] <= 0:
			_active.erase(id)
			effect_ended.emit(data)
