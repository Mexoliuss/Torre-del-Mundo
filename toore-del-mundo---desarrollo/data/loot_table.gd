class_name LootTable
extends Resource

@export var entries: Array[DropEntry] = []


func roll() -> Dictionary[ItemData, int]:
	var result: Dictionary[ItemData, int] = {}
	var world_level := GameState.world_level
	for entry in entries:
		if entry.item == null or world_level < entry.min_world_level:
			continue
		var steps := world_level - entry.min_world_level
		var chance := clampf(entry.chance + steps * entry.chance_per_level, 0.0, 1.0)
		if randf() >= chance:
			continue
		var max_amount := entry.max_amount + steps * entry.bonus_amount_per_level
		var amount := randi_range(entry.min_amount, maxi(entry.min_amount, max_amount))
		if amount > 0:
			result[entry.item] = result.get(entry.item, 0) + amount
	return result
