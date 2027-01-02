class_name WeaponData
extends ItemData

@export var weapon_scene: PackedScene
@export var base_damage: int = 10
@export var damage_per_level: float = 0.25
@export var upgrade_steps: Array[UpgradeStep] = []
@export var mana_cost: int = 0

func _init() -> void:
	type = Type.ARMA

func max_level() -> int:
	return upgrade_steps.size() + 1
	
func get_damage(level: int) -> int:
	return roundi(base_damage * (1.0 + (level - 1) * damage_per_level))
	
func get_upgrade_costs(level: int) -> Array[ItemCost]:
	if level < 1 or level > upgrade_steps.size():
		return []
	return upgrade_steps[level - 1].costs
	
func get_upgrade_min_world_level(level: int) -> int:
	if level < 1 or level > upgrade_steps.size():
		return 1
	return upgrade_steps[level - 1].min_world_level
