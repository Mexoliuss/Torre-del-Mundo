Al recibir un golpe, el personaje entra en un **estado de daño**: reproduce su animación *Hurt*, es empujado hacia el lado contrario del golpe, y es **inmune** a golpes consecutivos hasta que termina la animación. Si el golpe lo mata, reproduce *Death* y queda inerte. Lo usan el [[Jugador]] y el [[Arquero]] por ahora.

**Flujo**

```mermaid
flowchart TD
    A[Hit_box toca Hurtbox] --> B{¿Hurtbox invulnerable o muerto?}
    B -- Sí --> X[Golpe ignorado]
    B -- No --> C[Hurtbox emite hit_received]
    C --> D[Dueño calcula la dirección del empuje]
    D --> E[HealthComponent.take_damage]
    E --> F{¿Murió?}
    F -- No --> G[Estado herido: Hurt + empuje + inmunidad]
    G --> H[Fin de animación: vuelve a la normalidad]
    F -- Sí --> I[Estado muerto: Death + empuje + inmunidad permanente]
```
El orden importa: *hit_received* se emite **antes** de aplicar el daño. Así el dueño ya conoce la dirección del golpe cuando llega la señal *damaged*

**Piezas**
*Hurtbox*
* Nueva variable *invulnerable*. Mientras sea true, *receive_hit( )* ignora el golpe.
* También ignora golpes si su *HealthComponent* ya está muerto.
* Se usa una variable y **no** se apaga *monitorable*, porque apagar y prender el área puede volver a disparar *area_entered* y hacer que el mismo golpe pegue dos veces.

*HitBox*
* Nueva función *get_source_position( )*: sube por los padres hasta encontrar un *CharacterBody2D* y devuelve su posición. Si no hay ninguno (por ejemplo una flecha), usa la posición de la propia hitbox.
* Se usa la posición del **atacante** y no la de la hitbox, porque la hitbox de la espada queda delante del jugador y su centro puede pasar el del enemigo, lo que empujaría hacia el lado equivocado.

**Estado en cada personaje**

| **Variable**    | **Descripción**                                          |
| :-------------- | -------------------------------------------------------- |
| *is_hurt*       | En animación de daño. Bloquea ataque y movimiento propio |
| *is_dead*       | Muerto. Bloquea todo                                     |
| *knockback*     | Velocidad de empuje actual, que decae con el tiempo      |
| *hit_direction* | Dirección desde el atacante hacia el personaje           |

**Jugador**
* Al ser herido: *is_attacking = false* (el golpe interrumpe un ataque en curso), inmunidad, empuje y animación *Hurt_lado*.
* Mientras *is_hurt* o *is_dead*, *_physics_process* solo aplica el empuje y *_unhandled_input* ignora el ataque.
* Al terminar *Hurt_* se levanta la inmunidad. Al terminar *Death_lado* se queda en el último cuadro.
* Al cambiar de animación, el arma apaga sola su hitbox y reinicia el disparo, porque *sync( )* ve que ya no es un ataque ([[Armas]]).

**Arquero**
* Misma lógica, pero como es *Node2D* el empuje mueve su *position* directamente. Cuando pase a *CharacterBody2D*, se cambia por *move_and_slice( )* (así respeta paredes).
* Al morir también apaga *monitorable* del HurtBox, para que el cadáver no reciba golpes ni flechas.
* Al terminar *Death_lado* se ejecuta el botín y se elimina ([[Drops de enemigos]]).
* No actualiza su orientación mientras está herido o muerto, así mantiene el lado de sus animaciones.

**Animaciones requeridas**

| **Personaje** | **Animaciones**                   | **Loop** |
| :------------ | --------------------------------- | -------- |
| Jugador       | Hurt_left/right, Death_left/right | No       |
| Arquero       | Hurt_left/right, Death_left/right | No       |
	[!note] Si el arma del jugador no tiene animaciones con el mismo nombre y cantidad de cuadros que *Hurt_lado* y *Death_lado*, se oculta mientras dura esa animación (ver [[Armas]]).

**Parámetros ajustables**

| **Parámetro**            | **Valor actual**                     | **Dónde se cambia**                    | **Qué hace**                                             |
| :----------------------- | ------------------------------------ | -------------------------------------- | -------------------------------------------------------- |
| *KNOCKBACK_SPEED*        | 140                                  | Constante (*jugador.gd*, *arquero.gd*) | Velocidad inicial del empuje                             |
| *KNOCKBACK_DECAY*        | 600                                  | Constante(*jugador.gd*, *arquero.gd*)  | Cuánto frena el empuje por segundo                       |
| *HURT_ANIM*              | *Hurt* (jugador), *Hurt* (arquero)   | Constante                              | Prefijo de la animación de daño. **Respetar mayúsculas** |
| *DEATH_ANIM*             | *Death* (jugador), *Death* (arquero) | Constante                              | Prefijo de la animación de muerte                        |
| Duración de la inmunidad | = duración de *Hurt_lado*            | Cuadros y FPS de la animación          | Una animación más larga da más tiempo de gracia          |
	[!tip] Cálculo del empuje con 140 de velocidad y 600 de frenado, el empuje recorre unos 16 px en cerca de 0.23 segundos. Más velocidad o menos frenado empuja más lejos.

**Decisiones**
* **El daño es un estado**, no un evento instantáneo: bloquea ataque y movimiento propio mientras dura.
* La **inmunidad dura lo que la animación**, sin temporizadores aparte.
* El empuje es en la **dirección real del atacante** (puede ser diagonal). Para forzar solo horizontal, anular *hit_direction.y* y renormalizar en *_on_hit_received*.
* El golpe **interrumpe** los ataques en curso, tanto del jugador como del enemigo.
* La animación de daño usa el lado al que mira el personaje, no el del golpe. Se puede cambiar para que se dé vuelta hacia quien lo golpeó.

**Problemas conocidos y soluciones**

| **Síntoma**                                  | **Causa probable**                                                                                                   |
| :------------------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| Personaje trabado en daño                    | El nombre de la animación no coincide (error en consola y *is_hurt* queda activo), o *Hurt_lado* tiene Loop activado |
| El empuje va hacia el atacante               | *get_source_position( )* no encontró el *CharacterBody2D*. Con enemigos *Node2D* usa la posición de la hitbox        |
| Los golpes seguidos pegan igual              | *hurtbox.gd* sin el cambio, o se revisa un *HurtBox* distinto del que recibe el golpe                                |
| Error por *get_source_position*              | Falta la función en *hit_box.gd*                                                                                     |
| El arquero cambia de animación solo al morir | *_on_died* no reemplazó al stub que hacía *queue_free( )*                                                            |
| El jugador muerto puede moverse              | Falta el *if is_hurt or is_dead* en *_physics_process*                                                               |
| El arma queda visible y estática             | El arma no tiene animaciones con ese nombre: se oculta sola                                                          |

**Pendiente**
- [ ] Qué pasa cuando muere el jugador (hoy queda en el último cuadro, sin derrota ni reinicio).
- [ ] Parpadeo o efecto visual durante la inmunidad.
- [ ] Hit stop (pausa de un par de cuadros al impactar) para dar peso a los golpes.
- [ ] Empuje con colisiones en el arquero (pasarlo a CharacterBody2D).
- [ ] Sonidos de daño y muerte.

**Relacionado**
* [[Sistema de Combate]].
* [[Jugador]].
* [[Arquero]].
* [[Armas]].
* [[Drops de enemigos]].
