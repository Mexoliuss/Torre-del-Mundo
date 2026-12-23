extends Node2D

@onready var health: HealthComponent = $HealthComponent

func _ready() -> void:
	##print("Dummy listo, health: ", health)
	health.damaged.connect(_on_damaged)
	health.died.connect(queue_free)
	
	
func _on_damaged(amount: int) -> void:
	print("Dummy recibió: ", amount, " | vida: ", health.current_health)
	
