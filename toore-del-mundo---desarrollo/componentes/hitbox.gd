class_name HitBox
extends Area2D

@export var damage: int = 10

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	##print("HitBox, lista!")

func _on_area_entered(area: Area2D) -> void:
	##print("2. toqué: ", area.name, " | es Hurtbox: ", area is HurtBox)
	if area is HurtBox:
		area.receive_hit(self)
