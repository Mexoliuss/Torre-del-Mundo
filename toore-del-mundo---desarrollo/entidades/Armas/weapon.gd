class_name Weapon
extends Node2D

@export var attack_type: String = "Attack"
@export var hit_start_frame: int = 2
@export var hit_end_frame: int = 4
@export var eight_directions: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hit_pivot: Node2D = get_node_or_null("PuntoDeAtaque")
@onready var hitbox: HitBox = get_node_or_null("PuntoDeAtaque/HitBox")

var data: WeaponData
var aim_position := Vector2.ZERO


func aim_at(world_position: Vector2) -> void:
	aim_position = world_position

func setup(weapon_data: WeaponData) -> void:
	data = weapon_data
	GameState.weapon_upgraded.connect(_on_weapon_upgraded)
	_apply_damage()
	if hitbox:
		hitbox.set_deferred("monitoring", false)

func get_damage() -> int:
	return data.get_damage(GameState.get_weapon_level(data))

func _apply_damage() -> void:
	if hitbox:
		hitbox.damage = get_damage()
		
func _on_weapon_upgraded(upgraded:WeaponData, _level: int) -> void:
	if upgraded == data:
		_apply_damage()

# El jugador llama a esto cada vez que cambia su animación o su cuadro.
func sync(anim: StringName, frame: int) -> void:
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim):
		sprite.visible = true
		if sprite.animation != anim:
			sprite.animation = anim
		sprite.frame = frame
	else:
		sprite.visible = false

	_process_attack(anim, frame, anim.begins_with(attack_type))


# Comportamiento por defecto (cuerpo a cuerpo). Las armas a distancia lo reemplazan.
func _process_attack(anim: StringName, frame: int, attacking: bool) -> void:
	if hit_pivot:
		var index := -1
		if eight_directions and attacking:
			index = Directions.NAMES.find(String(anim).trim_prefix(attack_type + "_"))
		if index >= 0:
			hit_pivot.scale.x = 1.0
			hit_pivot.rotation = index * PI / 4.0   # la hitbox apunta hacia donde se ataca
		else:
			hit_pivot.rotation = 0.0
			hit_pivot.scale.x = -1.0 if anim.ends_with("_left") else 1.0
	if hitbox == null:
		return
	var active := attacking and frame >= hit_start_frame and frame <= hit_end_frame
	hitbox.set_deferred("monitoring", active)

# Nombre de la animación de ataque hacia la posición apuntada.
func get_attack_animation(origin: Vector2) -> String:
	var index := Directions.index_from(aim_position - origin, eight_directions)
	return "%s_%s" % [attack_type, Directions.NAMES[index]]
