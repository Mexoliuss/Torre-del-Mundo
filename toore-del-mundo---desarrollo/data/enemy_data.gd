class_name EnemyData
extends Resource

@export var id: StringName
@export var display_name: String

@export_group("Stats base")
@export var max_health: int = 30
@export var attack_damage: int = 8
@export var move_speed: float = 0.0   # lo usarán los enemigos que se desplazan

@export_group("Comportamiento")
@export var detection_range: float = 200.0
@export var attack_cooldown: float = 1.5
@export var attack_range: float = 28.0

@export_group("Botín")
@export var loot_table: LootTable


# Valores ya escalados por el nivel de mundo.
func get_max_health() -> int:
	return roundi(GameState.scale_stat(max_health))


func get_attack_damage() -> int:
	return roundi(GameState.scale_stat(attack_damage))
