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
