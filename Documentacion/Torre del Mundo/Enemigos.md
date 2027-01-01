---
tipo: sistema
sistema: enemigos
estado: funcional
tags: [enemigos, ia, combate, godot, tecnico]
---

# Enemigos

Todos los enemigos comparten una **clase base** (`Enemy`) que resuelve persecución, daño, empuje, muerte, botín y efectos de estado. Cada tipo solo define **cómo ataca**. Los números de cada monstruo viven en un Resource (`EnemyData`), no en el código.

## Clases

```mermaid
flowchart TD
    A[Enemy: CharacterBody2D, IA, daño, muerte, botín] --> B[MeleeEnemy: hitbox por cuadros de animación]
    A --> C[RangedEnemy: dispara un proyectil en un cuadro]
    B --> D[Lancero]
    B --> E[Sapo]
    C --> F[Arquero]
```

| Clase | Archivo | Rol |
|---|---|---|
| `EnemyData` | `res://data/enemy_data.gd` | Resource con los stats y el botín de un monstruo |
| `Enemy` | `res://entidades/enemigos/enemy.gd` | Base. Persigue, ataca, recibe daño y muere |
| `MeleeEnemy` | `res://entidades/enemigos/melee_enemy.gd` | Ataque cuerpo a cuerpo con hitbox rotable |
| `RangedEnemy` | `res://entidades/enemigos/ranged_enemy.gd` | Ataque a distancia con proyectil |

## `EnemyData`

Archivos `.tres` en `res://data/enemies/`.

| Campo | Descripción |
|---|---|
| `id`, `display_name` | Identificador y nombre |
| `max_health` | Vida base |
| `attack_damage` | Daño base del ataque |
| `move_speed` | Velocidad de persecución (0 = no se desplaza) |
| `detection_range` | Distancia a la que detecta al jugador |
| `attack_range` | Distancia a la que se detiene y ataca |
| `attack_cooldown` | Segundos entre ataques |
| `loot_table` | Tabla de botín ([[Drops de enemigos]]) |
| `get_max_health()`, `get_attack_damage()` | Valores **ya escalados** por el nivel de mundo ([[Progresión por nivel de mundo]]) |

## Comportamiento de la base

```mermaid
flowchart TD
    A{¿Jugador dentro del rango de detección?} -- No --> B[Idle]
    A -- Sí --> C{¿A distancia de ataque?}
    C -- No --> D[Camina hacia el jugador]
    C -- Sí --> E{¿Sin enfriamiento?}
    E -- Sí --> F[Ataca]
    E -- No --> B
```

- **Histéresis:** una vez que persigue, solo pierde al jugador a **1.5×** el rango de detección. Así no titubea en el borde.
- **Estados:** herido y muerto siguen el mismo esquema que el jugador ([[Daño y muerte]]): animación, empuje, inmunidad y botín al terminar la animación de muerte.
- **Un golpe interrumpe un ataque en curso.**
- **Escalado:** al nacer, calcula su vida con el nivel de mundo actual. Los enemigos ya existentes **conservan** sus stats si el mundo sube.
- **Ganchos para las subclases:** `_start_attack()`, `_on_attack_frame(frame)` y `_cancel_attack()`.
- Un enemigo con `move_speed` en 0 no reproduce caminata, solo idle.

## Estructura de la escena

```
Enemigo (CharacterBody2D)        ← script de la subclase
├── AnimatedSprite2D
├── CollisionShape2D             ← chica, en los pies
├── HealthComponent
├── StatusComponent              ← Health: el HealthComponent
├── LootDropper
├── Hurtbox                      ← Status: el StatusComponent
│   └── CollisionShape2D
├── Muzzle (Marker2D)            ← solo RangedEnemy
└── PuntoDeAtaque (Node2D)       ← solo MeleeEnemy
    └── HitBox (Area2D)
        └── CollisionShape2D     ← dibujado hacia la DERECHA, desplazado del pivote
```

> [!warning] Los nodos se buscan por nombre
> La base espera exactamente `AnimatedSprite2D`, `HealthComponent`, `Hurtbox`, `StatusComponent` y `LootDropper`. Con otro nombre, falla al iniciar.

### Capas de colisión

Capa nueva: **6 = `cuerpo_enemigo`**.

| Nodo | Layer | Mask | Otros |
|---|---|---|---|
| Cuerpo del enemigo | 6 | 1 | Choca con paredes, no con el jugador ni con las armas |
| `Hurtbox` | 3 | ninguna | Monitoring desactivado |
| `HitBox` | 5 | 2 | Monitoring y Monitorable desactivados |

### Animaciones

| Animación | Lados | Loop |
|---|---|---|
| `idle_`, `walk_` | `left`, `right` | Sí |
| `hurt_`, `death_` | `left`, `right` | **No** |
| `attack_` | `left`, `right` (y 8 direcciones en `MeleeEnemy` si `eight_directions` está activo) | **No** |

Direcciones de ataque, en sentido horario desde la derecha: `right`, `down_right`, `down`, `down_left`, `left`, `up_left`, `up`, `up_right`.

## `MeleeEnemy`

- La hitbox se activa solo entre `hit_start_frame` y `hit_end_frame`, igual que las armas del jugador.
- Al empezar el ataque, **rota el `PuntoDeAtaque`** en pasos de 45° hacia el jugador y reproduce la animación de esa dirección. La dirección queda **fija** durante el golpe: si el jugador se mueve, no lo sigue, lo que permite esquivar.
- Si la animación diagonal no existe, usa la de izquierda o derecha.
- Con `eight_directions` en `false`, solo distingue izquierda y derecha.
- La hitbox se dibuja siempre apuntando a la derecha y **desplazada** del pivote, para que al rotar barra como un brazo.

## `RangedEnemy`

- Dispara `projectile_scene` en `shoot_frame`, hacia la posición del jugador en ese momento (no lo persigue).
- El `Muzzle` se espeja solo según el lado.
- Para que dispare apenas detecta al jugador: `move_speed` 0 y `attack_range` igual a `detection_range`.

## Enemigos existentes

| Enemigo | Clase | Ataque | Particularidad |
|---|---|---|---|
| Arquero | `RangedEnemy` | Flecha hacia el jugador | Quieto (`move_speed` 0), dispara desde su rango |
| Lancero | `MeleeEnemy` | Estocada en 8 direcciones | Hitbox rotable, persigue |
| Sapo | `MeleeEnemy` | Lengua en horizontal (`eight_directions` desactivado) | Aplica **veneno** ([[Efectos de estado]]) |

### Valores de partida de cada `EnemyData`

| Campo | Arquero | Lancero | Sapo |
|---|---|---|---|
| `max_health` | _(el del arquero)_ | 40 | 25 |
| `attack_damage` | 8 | 10 | 4 |
| `move_speed` | 0 | 60 | 45 |
| `detection_range` | 200 | 160 | 150 |
| `attack_range` | 200 | 28 _(subir a ~40 si la lanza es larga)_ | 56 |
| `attack_cooldown` | 1.5 | 1.2 | 2.0 |
| `loot_table` | `loot_arquero.tres` | _(la del arquero, provisoria)_ | `loot_sapo.tres` |

_Valores provisorios: ajustar jugando. Los tres que más cambian la sensación son `detection_range`, `attack_range` y `move_speed`._

### Parámetros por escena (Inspector)

| Parámetro | Clase | Qué hace |
|---|---|---|
| `data` | todas | `EnemyData` que usa |
| `hit_start_frame`, `hit_end_frame` | `MeleeEnemy` | Cuadros con la hitbox activa |
| `eight_directions` | `MeleeEnemy` | Ataque en 8 direcciones o solo izquierda y derecha |
| `projectile_scene` | `RangedEnemy` | Proyectil que dispara |
| `shoot_frame` | `RangedEnemy` | Cuadro en el que sale el proyectil |
| Forma de la `HitBox` | `MeleeEnemy` | Alcance real del golpe. Debe coincidir con `attack_range` |

### Constantes de la base (`enemy.gd`)

| Constante | Valor | Qué hace |
|---|---|---|
| `KNOCKBACK_SPEED` | 140 | Velocidad inicial del empuje |
| `KNOCKBACK_DECAY` | 600 | Frenado del empuje |
| `LOSE_RANGE_FACTOR` | 1.5 | Multiplicador del rango para perder al jugador |

## Crear un enemigo nuevo

- [ ] Crear su `EnemyData` (`data/enemies/`) y su tabla de botín
- [ ] Duplicar la escena de un enemigo similar y cambiar el sprite
- [ ] Raíz `CharacterBody2D` con el script de la subclase, y **Data** asignado
- [ ] Nombres de nodos exactos (ver arriba) y capas: cuerpo 6/1, Hurtbox 3, HitBox 5/2
- [ ] `HealthComponent` ← `StatusComponent.Health`; `StatusComponent` ← `Hurtbox.Status`
- [ ] Animaciones con los nombres y loops correctos
- [ ] Forma de la hitbox acorde a `attack_range`
- [ ] Si aplica un efecto: cargarlo en el campo **Effect** de la `HitBox`

## Problemas conocidos y soluciones

| Síntoma | Causa probable |
|---|---|
| Error "sin EnemyData asignado" | Falta arrastrar el `.tres` al campo **Data** |
| No persigue | El jugador no está en el grupo `jugador`, o `move_speed` está en 0 |
| Atraviesa paredes | La máscara del cuerpo no incluye la capa 1 |
| Se queda inmóvil mirando | `attack_range` mayor que `detection_range`, o cooldown muy alto |
| Pega sin acercarse o queda corto | La forma de la hitbox no coincide con `attack_range` |
| El espadazo no daña | Capas de la `HitBox` mal (5 / 2), o el Hurtbox del jugador sin *Monitorable* |
| Siempre ataca de costado | Las animaciones diagonales no existen con esos nombres (usa el respaldo) |
| La hitbox apunta a un lado y la animación a otro | Nombres de animación que no corresponden a su dirección |
| El rectángulo gira sobre su centro | La `CollisionShape2D` quedó en (0, 0): desplazarla hacia la derecha del pivote |
| Queda trabado en daño o ataque | Loop activado en `hurt_`, `attack_` o `death_`, o nombre de animación distinto |
| El arquero no dispara | `Projectile Scene` vacía, o `attack_range` menor que la distancia |
| Se atasca en una pared al perseguir | Esperable con IA simple; se resuelve con navegación más adelante |

## Pendiente

- [ ] Animaciones diagonales (arriba, abajo) para todas las entidades
- [ ] Que el sapo se alinee antes de atacar, o resolverlo con las diagonales
- [ ] Navegación (`NavigationAgent2D`) para esquivar obstáculos
- [ ] Más tipos de monstruo por isla y tablas de botín propias
- [ ] Sonidos de ataque, daño y muerte
- [ ] Spawner y oleadas

## Relacionado

- [[Daño y muerte]]
- [[Efectos de estado]]
- [[Drops de enemigos]]
- [[Progresión por nivel de mundo]]
- [[Sistema de combate]]
- [[Flecha (proyectiles)]]
