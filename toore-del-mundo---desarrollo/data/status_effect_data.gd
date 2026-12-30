class_name StatusEffectData
extends Resource

@export var id: StringName
@export var display_name: String
@export var tint: Color = Color("8fe08f")   # color con el que se tiñe el personaje
@export var damage_per_tick: int = 1
@export var tick_interval: float = 1.0      # segundos entre cada daño
@export var duration: float = 4.0           # segundos totales


func total_ticks() -> int:
	return maxi(1, roundi(duration / tick_interval))
