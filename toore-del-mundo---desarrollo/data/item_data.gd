class_name ItemData
extends Resource

enum Type { MATERIAL, ARMA, CONSUMIBLE }
enum Element { NONE, WATER, EARTH, WIND, FIRE }

@export var id: StringName
@export var display_name: String
@export_multiline var descripcion: String
@export var icon: Texture2D
@export var type: Type = Type.MATERIAL
@export var element: Element = Element.NONE
