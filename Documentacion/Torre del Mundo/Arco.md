Segunda arma del jugador y primera **a distancia**. Valida la arquitectura de [[Armas]]: se equipa desde el inventario sin tocar el script del jugador. En lugar de una HitBox propia, dispara un proyectil en un cuadro concreto de la animación.

Escena: res://entidades/armas/arco/arco.tscn

**Clases**
```mermaid
flowchart TD
    A[Weapon] --> B[Espada: usa hitbox en cuadros de golpe]
    A --> C[RangedWeapon]
    C --> D[Arco: dispara proyectil en un cuadro]
```

| **Clase**      | **Archivo**                            | **Rol**                                                         |
| :------------- | -------------------------------------- | --------------------------------------------------------------- |
| *Weapon*       | res://entidades/armas/weapon.gd        | Base de toda arma. La HitBox es **opcional**                    |
| *RangedWeapon* | res://entidades/armas/ranged_weapon.gd | Entiende *Weapon*. Reemplaza *_process_attack( )* para disparar |

**Estructura de la escena**

	Arco (Node2D)                  ← ranged_weapon.gd
	├── AnimatedSprite2D           ← puede quedar vacío si el arco ya viene dibujado en el sprite del jugador
	└── Muzzle (Marker2D)          ← del lado DERECHO
[!note] *Weapon* busca la hitbox con *get_node_or_null*, así que una escena sin *PuntoDeAtaque* no da error: simplemente no hace daño cuerpo a cuerpo.

**Flujo del disparo**

```mermaid
flowchart LR
    A[Jugador reproduce animación de disparo] --> B[sync anim, frame]
    B --> C{¿Es el cuadro de disparo y no disparó aún?}
    C -- Sí --> D[Instancia la flecha en la escena del mundo]
    D --> E[arrow.setup dirección, daño]
    C -- No --> F[Espera]
    B --> G[Cuadro anterior al disparo: rearma el seguro _fired]
```
* La animación decide **cuándo** sale la fecha, no un remporizador.
* La bandera *_fired* evita disparos dobles, porque *sync()* puede ejecutarse varias veces con el mismo cuadro.
* La flecha se agrega a la **escena del mundo**, no al arma, para que no se mueva con el jugador.
* Dirección: siempre **horizontal**, hacia el lado que mira el personaje. Solo hay animaciones izquierda y derecha.

**Flecha del jugador**
Escena heredada de [[Flecha (proyectiles)]]: res://entidades/proyectiles/flecha/flecha_jugador.tscn
Hereda script y comportamiento, solo cambian las cpas de su HitBox:

| **Propiedad** | **Flecha enemiga**                  | **Flecha del jugador**              |
| :------------ | ----------------------------------- | ----------------------------------- |
| Layer         | 5 (*hitbox_enemigo*)                | 4 (*hitbox_jugador*)                |
| Mask          | 1 (*mundo*) y 2 (*hurtbox_jugador*) | 1 (*mundo*) y 3 (*hurtbox_enemigo*) |

**Parámetros ajustables**
**En la escena del arco (Inspector de la raíz)**

| **Parámetro**                      | **Valor actual**    | **Qué hace**                                                                        |
| :--------------------------------- | ------------------- | ----------------------------------------------------------------------------------- |
| *attack_type*                      | Shoot_              | Prefijo de la animación del jugador que dispara el ataque. Respetar las mayúsculas. |
| *shoot_frame*                      | 5                   | Cuadro de la animación en el que sale la flecha (desde 0)                           |
| *projectile_scene*                 | flecha_jugador.tscn | Proyectil que dispara                                                               |
| Posición de *Muzzle*               | [,]                 | Dónde nace la flecha. Se espeja sola al mirar a la izquierda                        |
| *hit_start_frame*, *hit_end_frame* | sin uso             | Los hereda de *Weapon*, pero el arco no los usa.                                    |
**En los datos (*arco_basico.tres*)**

| **Parámetro**  | **Valor actual** | **Qué hace**                            |
| :------------- | ---------------- | --------------------------------------- |
| *base_damage*  | 8 de prueba      | Daño que recibe la flecha en *setup( )* |
| *weapon_scene* | *arco.tscn*      | Escena que se instancia al equipar      |
**En la flecha del jugador**

| **Parámetro** | **Valor actual** | **Qué hace**                                              |
| :------------ | ---------------- | --------------------------------------------------------- |
| *speed*       | 220              | Velocidad de vuelo (heredado de [[Flecha (proyectiles)]]) |
| *lifetime*    | 3.0              | Segundos antes de desaparecer (heredado)                  |
	[!tip] El daño de la flecha **todavía no se escala** con el nivel de mundo: el arma pasa *data.base_samage* directo. Queda pendiente decidir si se escala el daño del arma o el del jugador [[Escalado de mundo]].

**Animaciones del jugador requeridas**

| **Animación**               | **Loop** |
| :-------------------------- | -------- |
| *Shoot_left*, *Shoot_right* | No       |
el arma tiene sprite propio, necesita animaciones con los mismos nombres y la misma cantidad de cuadros que el jugador (ver [[Armas]]).

**Cambios necesarios en el jugador**
*_attack( )* ahora valida que la animación exista, para no quedar paralizado si un arma no la tiene:
```
func _attack() -> void:
	if weapon == null:
		return
	var anim := weapon.attack_type + "_" + facing
	if not sprite.sprite_frames.has_animation(anim):
		return
	is_attacking = true
	sprite.play(anim)
```
*_on_animation_finished( )* no debe filtrar por nombre de animación:
```
func _on_animation_finished() -> void:
	is_attacking = false
```

**Problemas encontrados**
	[!warning] Jugador onmóvil después de atacar si *_on_animation_finished( )* filtra con algo como *begins_with("Attack_")*, funciona con la espada pero no con el arco, cuya animación se llama distinto. *is_attacking* queda en true y, como el movimiento se multiplica por **ATTACK_MOVE_FACTOR** (0), el personaje no se mueve. Solución: no filtrar por nombre.

| **Síntoma**                            | **Causa probable**                                                                             |
| :------------------------------------- | ---------------------------------------------------------------------------------------------- |
| Jugador inmóvil tras atacar            | Filtro por nombre en *_on_animation_finished( )*, o animación de ataque con **Loop** activado. |
| Atacar con el arco no hace nada        | El jugador no tiene la animación del *attack_type* (la guarda corta el ataque en silencio)     |
| Animación sin flecha                   | *projectile_scene* vacía, o *shoot_frame* mayor que la cantidad de cuadros                     |
| Flecha del lado equivocado             | **Muzzle** dibujado a la izquierda                                                             |
| La flecha atraviesa al enemigo         | Capas de *flecha_jugador* sin invertir, o Hurtbox enemigo fuera de la capa 3                   |
| La flecha desaparece al nacer          | Su HitBox toca el mundo (capa 1) en el punto de aparición: mover el **Muzzle**                 |
| Dispara dos veces                      | Falta el control de *_fired*                                                                   |
| Error por *PuntoDeAtaque* en la espada | *weapon.gd* sin *get_node_or_null*, o nombres de la espada cambiados                           |
**Prueba de la arquitectura**
Cambiar de espada a arco desde el inventario ([[Interfaz de inventario]]) funciona sin modificar el jugador. Cada arma aporta su propio comportameinto de ataque.

**Pendiente**
- [ ] Sprites del arco (si no viene dibujado en el cuerpo).
- [ ] Escalado del daño por nivel de mundo.
- [ ] Apuntar en más direcciones (requiere más animaciones de disparo).
- [ ] Cadencia de disparo y cantidad de flechas (munición).
- [ ] Efecto y sonido de disparo.
- [ ] Habilidades especiales (ráfaga, flecha cargada).

**Relacionado**
* [[Armas]]
* [[Flecha (proyectiles)]]
* [[Jugador]]
* [[Items]]
* [[Interfaz de inventario]]

