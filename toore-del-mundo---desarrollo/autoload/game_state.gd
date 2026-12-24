extends Node

signal world_level_changed(new_level: int)
signal weapon_equipped(data: WeaponData)

const SCALE_PER_LEVEL := 0.15

var world_level: int = 1
var floors_completed: int = 0
var inventory := Inventario.new()
var equipped_weapon: WeaponData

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
