class_name RangedEnemy
extends Enemy

@export var projectile_scene: PackedScene
@export var shoot_frame: int = 3   # cuadro en el que sale el proyectil

@onready var muzzle: Marker2D = $Muzzle

var _fired := false


func _start_attack() -> void:
	super()
	_fired = false
	muzzle.position.x = absf(muzzle.position.x) * (-1.0 if facing == "left" else 1.0)


func _on_attack_frame(frame: int) -> void:
	if frame == shoot_frame and not _fired:
		_fired = true
		_shoot()


func _shoot() -> void:
	var target := _get_player()
	if projectile_scene == null or target == null:
		return
	var arrow := projectile_scene.instantiate()
	get_tree().current_scene.add_child(arrow)
	arrow.global_position = muzzle.global_position
	var dir := (target.global_position - muzzle.global_position).normalized()
	arrow.setup(dir, data.get_attack_damage())
