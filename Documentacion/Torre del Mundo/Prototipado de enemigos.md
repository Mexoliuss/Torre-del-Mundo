El enemigo *Dummy* fue armado para probar el sistema de combate. Pero en base a como se armo, se detalla un paso a paso de como armar y conectar el resto de enemigos básicos.

**Camino rápido: duplicar el muñeco**
1. En el panel de archivos, copiar la carpeta del enemigo *Dummy* y renombrarla (el: *slime_agua*), con sus archivos dentro.
2. Renombrar *dummy.tscn* y *dummy.gd* con el nombre nuevo.
3. Abrir la escena nueva y comprobar que el script adjunto sea el nuevo, no el del muñeco, o los dos enemigos compartirían un código.
4. Cambiar el sprite, ajustar la forma de colisión del HurtBox y la vida en el HealthComponent.
5. Revisar la lista de conexiones de abajo, porque al duplicar a veces se rompe alguna referencia.

**Camino desde cero: estructura y conexiones**

	SlimeAgua (Node2D o CharacterBody2D)     ← script slime_agua.gd
	├── Sprite2D / AnimatedSprite2D
	├── HealthComponent
	├── Hurtbox                              ← recibe daño
	│   └── CollisionShape2D
	└── (más adelante) CollisionShape2D propio + Hitbox ofensiva

Usar Node2D mientras el enemigo esté quieto. Cuando tenga IA y se mueva, la raíz pasa a CharacterBody2D, igual que el jugador.

**Checklist de conexiones**
**En el inspector, nodo por nodo**

| **Nodo**                     | **Qué configurar**                                                 |
| :--------------------------- | ------------------------------------------------------------------ |
| Raíz                         | Script del enemigo **adjunto al nodo raíz**                        |
| HealthComponent              | *Max_health* mayor que 0                                           |
| HurtBox                      | **Health** -> arrastrar el *HealthComponent* de este mismo enemigo |
| HurtBox                      | **Layer**: 3 (*hurtbox_enemigo*). **Mask**: Ninguna                |
| HurtBox                      | **Monitoring**: desactivado                                        |
| CollisionShape2D del HurtBox | **Shape** asignada y con tamaño que cubra al sprite                |

**En el script del enemigo**, el mínimo:

```
extends Node2D

@onready var health: HealthComponent = $HealthComponent


func _ready() -> void:
	health.set_max_health(int(GameState.scale_stat(health.max_health)))
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)


func _on_damaged(_amount: int) -> void:
	pass   # acá irá la animación de daño


func _on_died() -> void:
	queue_free()   # acá irán la animación de muerte y los drops
```

La línea de *set_max_health* aplica el [[Escalado de mundo]], así que el enemigo ya nace con la vida ajustada. Si se quiere vida fija, se puede quitarla.

**En la escena de prueba**: instanciar el enemigo y probar pegarle.

**Para que el enemigo también ataque**
Se agrega un *PuntoDeAtaque* con una *HitBox* hija, configurada al revés que la del jugador:

| **Nodo**           | **Layer**          | **Mask**            |
| :----------------- | ------------------ | ------------------- |
| HitBox del enemigo | 5 (hitbox_enemigo) | 2 (hurtbox_jugador) |
Esto requiere que el jugador tenga su propio *HurtBox* (capa 2) y su *HealthComponent*, que todavía no se armo.

**Si algo no responde**
Revisar en este orden: script adjunto a la raíz, campo Health del HurtBox, *max_health* distinto de 0, *Shape* de colisión asignada y capas correctas. Son las cuatro causas que aparecieron hasta ahora.