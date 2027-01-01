Cada arma es una **escena propia** que se acopla al jugador. El arma define cómo ataca (HitBox, cuadros de golpe, proyectiles) y el jugador solo ejecuta la animación. Así se pueden sumar armas con comportamientos distintos sin tocas el script del jugador.

**Arquitectura**

	Jugador (CharacterBody2D)
	├── AnimatedSprite2D            ← cuerpo, sin arma
	├── ...
	└── SlotArma (Node2D)           ← debajo del sprite del cuerpo, para dibujarse encima
	    └── [escena del arma equipada]
	        ├── AnimatedSprite2D    ← solo el arma
	        └── PuntoDeAtaque (Node2D)
	            └── HitBox (Area2D) ← hitbox propia del arma

| **Pieza**       | **Archivo**                              | **Rol**                                              |
| :-------------- | ---------------------------------------- | ---------------------------------------------------- |
| *WeaponData*    | res://data/weapon_data.gd                | Resource con los datos del arma. Extiende *ItemData* |
| *Weapon*        | res://entidades/armas/weapon.gd          | Script base de toda arma                             |
| Escena del arma | res://entidades/armas/"arma"/"arma".tscn | Sprite, hitbox y configuración                       |
| Datos del arma  | res://data/items/"arma".tres             | Instancia de *WeaponData*                            |
**Flujo**

```mermaid
flowchart LR
    A[Jugador reproduce animación] --> B[Señales animation_changed y frame_changed]
    B --> C[Weapon.sync anim, frame]
    C --> D[Sprite del arma copia animación y cuadro]
    C --> E{¿Es ataque y cuadro dentro del rango?}
    E -- Sí --> F[Hitbox activada]
    E -- No --> G[Hitbox apagada]

```
1. Al apretar *attack*, el jugador reproduce *<attack_type>_<_lado>*.
2. Cada vez que cambia su animación o cuadro, avisa al arma con *sync( )*.
3. El arma copia animación y cuadro, y enciende su hitbox solo entre *hit_start_frame* y *hit_end_frame*.

**Equipar un arma**
*jugador.equip(data: WeaponData):*
1. Borra el arma anterior, si hay.
2. Instancia *data.weapon_scene* dentro del *slotArma*.
3. Llama a *weapon.setup(data)*, que pasa el daño a la hitbox.

El jugador arranca con el arma asignada en **Starting Weapon** (Inspector).

**Regla de arte: sprites sincronizados**
El sprite del arma **no se reproduce solo**: copia animación y cuadro del jugador. Para eso.
	Cada animación del jugador debe tener en el arma una **con el mismo nombre, mayúsculas incluidas, y la misma cantidad de cuadros**.

| **Jugador**                | **Arma**                   |
| :------------------------- | -------------------------- |
| Idle_left / Idle_right     | Idle_left / Idle_right     |
| Walk_left / Walk_right     | Walk_left / Walk_right     |
| Attack_left / Attack_right | Attack_left / Attack_right |
* Si el arma no tiene una animación con ese nombre, su sprite **se oculta** y no da error. La hitbox funciona igual.
* FPS y loop del arma no importan, porque el jugador manda el cuadro.
* Dos opciones de diseño por arma: **siempre en mano** (idle, walk y attack) o **solo visible al atacar** (solo Attack_*).

**Parámetros ajustables**
**Por arma (Inspector de la escena del arma)**

| **Parámetro**               | **Valor actual** | **Qué hace**                                             |
| :-------------------------- | ---------------- | -------------------------------------------------------- |
| *attack_type*               | *Attack*         | Prefijo de la animación del jugador que dispara el golpe |
| *hit_start_frame*           | 2                | Primer cuadro con la hitbox activa                       |
| *hit_end_frame*             | 3                | Último cuadro con la hitbox activa                       |
| Forma de *CollisionShape2D* | círculo          | Alcance y forma del golpe. Dibujada hacia la derecha.    |

**Por datos (*WeaponData*, archivo *.tres*)**

| **Parámetro**                               | **Valor actual**    | **Qué hace**                       |
| :------------------------------------------ | ------------------- | ---------------------------------- |
| *id*, *display_name*, *description*, *icon* | (dependen del arma) | Heredados de *ItemData*            |
| *base_damage*                               | 10                  | daño base de la hitbox             |
| *weapon_scene*                              | *espada.tscn*       | Escena que se instancia al equipar |

**En el jugador**

| **Parámetro**        | **Valor actual**     | **Dónde se cambia**       | **Qué hace**                                 |
| :------------------- | -------------------- | ------------------------- | -------------------------------------------- |
| *starting_weapon*    | *espada_basica.tres* | Inspector (jugador)       | Arma con la que empeiza                      |
| *ATTACK_MOVE_FACTOR* | 0.0                  | Constante en *jugador.gd* | Fracción de velocidad al atacar (0 = quieto) |
| *speed*              | 100                  | Inspector (jugador)       | Velocidad de movimiento                      |

**Armas implementadas**

| **Arma**      | **Tipo de ataque** | **Estado** | **Notas**       |
| :------------ | ------------------ | ---------- | --------------- |
| Espada básica | Corte              | Funcional  | Sprites propios |
| Arco básico   | Disparo            | Funcional  | Sprites propios |
| Báculo básico | Lanzamiento        | Funcional  | Sprites propios |
| Lanza básica  | Estocada           | Funcional  | Sprites propios |

**Decisiones**
* La hitbox **vive en el arma**, no en el jugador. Cada arma puede tener varias hitboxes, proyectiles o efectos propios.
* Los datos (daño, nombre, nivel) viven en un Resource, para que el inventario y los trueques traten al arma como cualquier item ([[Items]]).
* Se usa una **animación del cuerpo por tipo de habilidad** (estocada, tajo, disparo...), compartida entre armas. Cada arma declara cúal usa en attack_type.
* Las mejoras de nivel de un arma deberían distinguirse con cambios de color o datos, no con sprites nuevos, para contener la carga de arte.

**Pendiente**
- [ ] **Segunda arma que ataque distinto** (a distancia o con otra animación), para validar la arquitectura.
- [ ] Proyectiles del jugador (capa 4, máscara 3, reutilizando el patrón de [[Flecha (proyectiles)]]).
- [ ] Tipos de animación del cuerpo por habilidad (tajo, disparo, hechizo...).
- [ ] Habilidades especiales con animación propia por arma.
- [ ] Niveles de mejora y daño escalado por nivel de arma ([[Escalado de mundo]]).
- [ ] Qué hacer cuando el arma debería dibujarse detrás del cuerpo (`z_index` por cuadro o sprite extra).
- [ ] Cambiar de arma desde el inventario y equipo equipado en `GameState`.

**Problemas conocidos y soluciones**

| **Síntoma**                                     | **Causa probable**                                                                                                            |
| :---------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| `Node not found` en `weapon.gd`                 | El árbol de la escena del arma no coincide con las rutas del script (nombres con otras mayúsculas, o `PuntoDeAtaque` ausente) |
| Invalid assignment of 'damage' on null instance | Consecuencia del anterior: la hitbox no se encontró                                                                           |
| `Node not found` en `jugador.gd`                | Quedaron variables viejas que apuntaban a `PuntoDeAtaque` colgando del jugador                                                |
| El arma no se ve en idle o walk                 | No tiene animaciones con esos nombres (comportamiento esperado)                                                               |
| No hace daño                                    | `Weapon Scene` sin asignar en el `.tres`, `Starting Weapon` vacío, o capas y _Monitoring_ de la hitbox del arma               |
| El arma no aparece o falla `sync`               | Nombre del nodo `SlotArma` distinto del que busca `jugador.gd`                                                                |

**Relacionado**
* [[Jugador]].
* [[Sistema de Combate]].
* [[Items]].
* [[Flecha (proyectiles)]].
* [[Escalado de mundo]].
