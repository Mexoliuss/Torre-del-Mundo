class_name WeaponData
extends ItemData

@export var weapon_scene: PackedScene
@export var base_damage: int = 10

func _init() -> void:
	type = Type.ARMA
