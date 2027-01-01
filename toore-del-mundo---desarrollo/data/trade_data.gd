class_name TradeData
extends Resource

@export var result: ItemData
@export var result_amount: int = 1
@export var costs: Array[ItemCost] = []
@export var min_world_level: int = 1


func is_unlocked() -> bool:
	return GameState.world_level >= min_world_level


func can_afford(inventory: Inventario) -> bool:
	for cost in costs:
		if not inventory.has(cost.item, cost.amount):
			return false
	return true
	
func is_owned_weapon() -> bool:
	return result is WeaponData and GameState.owns_weapon(result)
	
func execute(inventory: Inventario) -> bool:
	if result == null or is_owned_weapon() or not is_unlocked() or not can_afford(inventory):
		return false
	for cost in costs:
		inventory.remove(cost.item, cost.amount)
	inventory.add(result, result_amount)
	return true
