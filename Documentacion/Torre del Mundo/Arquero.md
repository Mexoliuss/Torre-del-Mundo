Primer enemigo con comportamiento propio. Dispara flechas al jugador cuando entra en su rango. Parte del [[Enemigos]] original, al que se le dio IA.

Escena: res://entidades/enemigos/arquero/arquero.tscn

**Estructura de la escena**

	Arquero (RangedEnemy - CharacterBody2D)                ← ranged_enemy.gd
	├── AnimatedSprite2D
	├── Marker2D "Muzzle"           ← punto donde nace la flecha
	├── HealthComponent
	└── Hurtbox
	    └── CollisionShape2D

[!note] La raíz es *Node2D* porque el arquero no se desplaza aún. Cuando lo haga, deberá pasar a *CharacterBody2D*.

**Comportamiento**
```mermaid
flowchart TD
    A[Idle mirando al jugador] --> B{¿Jugador en rango y sin enfriamiento?}
    B -- No --> A
    B -- Sí --> C[Animación de ataque]
    C --> D[Cuadro de disparo: instancia flecha]
    D --> E[Fin de animación: inicia enfriamiento]
    E --> A
```
* Se orienta siempre hacia el jugador (izquierda o derecha).
* Dispara en un **cuadro concreto de la animación**, no con un temporizador. Si se cambian los FPS, el disparo sigue coincidiendo con el arco.
* La flecha apunta a la posición del jugador **en el momento del disparo** (no lo persigue).
* Vida y daño de flecha se escalan con el nivel del mundo ([[Escalado de mundo]]).

**Parámetros ajustables**

| **Parámetro**         | **Valor actual** | **Dónde se cambia**           | **Qué hace**                                                                  |
| :-------------------- | ---------------- | ----------------------------- | ----------------------------------------------------------------------------- |
| *detection_range*     | 200              | Inspector (raíz)              | Distancia en píxeles a la que percibe al jugador y empieza a atacar.          |
| *attack_cooldown*     | 1.5              | Inspector (raíz)              | Segundos de espera entre un ataque y el siguiente.                            |
| *arrow_damage*        | 8                | Inspector (raíz)              | Daño base de la flecha (antes del escalado).                                  |
| *arrow_scene*         | *flecha.tscn*    | Inspector (raíz)              | Escena del proyectil que dispara                                              |
| *SHOOT_FRAME*         | 5                | Constante en *arquero.gd*     | Cuadro de la animación de ataque en el que sale la flecha (se cuenta desde 0) |
| *max_health*          | 100              | Inspector (*HealthComponent*) | Vida base, antes del escalado                                                 |
| Posición del *Muzzle* | []               | Editor 2D                     | Dónde nace la flecha. Se despeja solo al mirar a la izquierda.                |
| FPS de *attack_-*     | 10               | Panel SpriteFrame             | Velocidad de la animación de ataque.                                          |
	[!tip] *detection_range* y *attack_cooldown* son los dos que más cambian la dificultad. Conviene ajustarlos mirando el rango visual de la pantalla: si el arquero dispara fuera de lo que se ve, se siente injusto.

**Animaciones requeridas**

| **Animación**                 | **Loop**                                        |
| :---------------------------- | ----------------------------------------------- |
| *Idle_left*, *Idle_right*     | Si                                              |
| *Attack_left*, *Attack_right* | No (si queda activado, nunca termina el ataque) |

**Checklist para ponerlo en una escena**
- [ ] Script adjunto al **nodo raíz**.
- [ ] *Arrow Scene* asignada.
- [ ] *HealthComponent* con *max_health* mayor que 0.
- [ ] *Hurtbox*: capa 3, sin máscara, *Monitoring* desactivado, campo *Health* asignado.
- [ ] *CollisionShape2D* del HurtBox con forma asignada.
- [ ] El jugador está en el grupo *jugador*.
- [ ] *Muzzle* posicionado del lado derecho.

**Problemas conocidos y soluciones**

| **Síntoma**             | **Causa probable**                                                                     |
| :---------------------- | -------------------------------------------------------------------------------------- |
| No sale ninguna flecha  | *Arrow Scene* vacío, o *SHOOT_FRAME* mayor que la cantidad de cuadros.                 |
| No reacciona al jugador | El jugador no está en el grupo *jugador*                                               |
| Apunta a los pies       | El objetivo es el origen del jugador; sumar un desplazamiento al cálculo de dirección. |
| Sin efecto en general   | Script sin adjuntar al nodo raíz.                                                      |

**Pendiente**
- [x] Animación de daño (*hurt*).
- [x] Animación de muerte y drops.
- [x] Retroceso al ser golpeado.
- [x] Que retroceda si el jugador se acerca (pasar a *CharacterBody2D*)
- [x] Pasar vida, daño y rango a un Resource *EnemyData*.
- [ ] Variante elemental por isla.

**Relacionado**
* [[Flecha (proyectiles)]]
* [[Sistema de Combate]]
* [[Escalado de mundo]]
* [[Enemigos]]

