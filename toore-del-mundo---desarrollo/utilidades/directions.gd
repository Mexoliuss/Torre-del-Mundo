class_name Directions
extends RefCounted

# En sentido horario desde la derecha (en Godot, Y crece hacia abajo).
const NAMES: Array[String] = [
	"right", "down_right", "down", "down_left",
	"left", "up_left", "up", "up_right",
]


# Devuelve 0 a 7. Con eight en false, solo distingue izquierda y derecha.
static func index_from(dir: Vector2, eight: bool) -> int:
	if not eight:
		return 4 if dir.x < 0.0 else 0
	return posmod(roundi(dir.angle() / (PI / 4.0)), 8)
