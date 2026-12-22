class_name Inventario
extends RefCounted

signal changed(item: ItemData, new_amount: int)

var _items: Dictionary[ItemData, int] = {}


func add(item: ItemData, amount: int = 1) -> void:
	_items[item] = count(item) + amount
	changed.emit(item, _items[item])
	
func remove(item: ItemData, amount: int = 1) -> bool:
	if not has(item, amount):
		return false
	var remaining := count(item) - amount
	if remaining > 0:
		_items[item] = remaining
	else:
		_items.erase(item)
	changed.emit(item, remaining)
	return true
	
func count(item: ItemData) -> int:
	return _items.get(item, 0)
	
func has(item: ItemData, amount: int = 1) -> bool:
	return count(item) >= amount
	
func get_all() -> Dictionary[ItemData, int]:
	return _items
	
