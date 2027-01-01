extends Node

signal world_level_changed(new_level: int)
signal weapon_equipped(data: WeaponData)
signal weapon_upgraded(data: WeaponData, new_level: int)

const SCALE_PER_LEVEL := 0.15

var world_level: int = 1
var floors_completed: int = 0
var inventory := Inventario.new()
var equipped_weapon: WeaponData
var weapon_levels: Dictionary[StringName, int] = {}

func complete_floor() -> void:
	floors_completed += 1
	world_level += 1
	world_level_changed.emit(world_level)
	
func scale_stat(base_value: float) -> float:
	return base_value * (1.0 + (world_level - 1) * SCALE_PER_LEVEL)

func equip_from_inventory(data: WeaponData) -> void:
	if not inventory.remove(data):
		return
	var previous := equipped_weapon
	equipped_weapon = data
	if previous:
		inventory.add(previous)
	weapon_equipped.emit(equipped_weapon)


func get_weapon_level(data: WeaponData) -> int:
	return weapon_levels.get(data.id, 1)


func is_equipped(data: WeaponData) -> bool:
	return equipped_weapon == data


func get_owned_weapons() -> Array[WeaponData]:
	var result: Array[WeaponData] = []
	if equipped_weapon:
		result.append(equipped_weapon)
	for item in inventory.get_all().keys():
		if item is WeaponData:
			result.append(item)
	return result


func owns_weapon(data: WeaponData) -> bool:
	return get_owned_weapons().has(data)


func can_upgrade_weapon(data: WeaponData) -> bool:
	var level := get_weapon_level(data)
	if level >= data.max_level():
		return false
	if not is_upgrade_unlocked(data):
		return false
	for cost in data.get_upgrade_costs(level):
		if not inventory.has(cost.item, cost.amount):
			return false
	return true


func upgrade_weapon(data: WeaponData) -> bool:
	if not can_upgrade_weapon(data):
		return false
	var level := get_weapon_level(data)
	for cost in data.get_upgrade_costs(level):
		inventory.remove(cost.item, cost.amount)
	weapon_levels[data.id] = level + 1
	weapon_upgraded.emit(data, level + 1)
	return true
	
func is_upgrade_unlocked(data: WeaponData) -> bool:
	return world_level >= data.get_upgrade_min_world_level(get_weapon_level(data))
