class_name DropEntry
extends Resource

@export var item: ItemData
@export_range(0.0, 1.0, 0.01) var chance: float = 0.5
@export var min_amount: int = 1
@export var max_amount: int = 1
@export var min_world_level: int = 1
@export_range(0.0, 0.5, 0.01) var chance_per_level: float = 0.0
@export var bonus_amount_per_level: int = 0
