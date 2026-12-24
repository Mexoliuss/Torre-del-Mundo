class_name RangedWeapon
extends Weapon

@export var projectile_scene: PackedScene
@export var shoot_frame: int = 3   # cuadro en el que sale la flecha (desde 0)

@onready var muzzle: Marker2D = $Muzzle

var _fired := false


func _process_attack(anim: StringName, frame: int, attacking: bool) -> void:
	var facing_left := anim.ends_with("_left")
	muzzle.position.x = absf(muzzle.position.x) * (-1.0 if facing_left else 1.0)

	if not attacking or frame < shoot_frame:
		_fired = false
	elif frame == shoot_frame and not _fired:
		_fired = true
		_shoot(Vector2.LEFT if facing_left else Vector2.RIGHT)


func _shoot(direction: Vector2) -> void:
	if projectile_scene == null:
		return
	var arrow := projectile_scene.instantiate()
	get_tree().current_scene.add_child(arrow)
	arrow.global_position = muzzle.global_position
	arrow.setup(direction, data.base_damage)
