Combate en tiempo real basado en **componentes reutilizables**. Jugador, enemigos y jefes usan las mismas piezas.

**Componentes**

| **Componente**  | **Nodo base** | **Rol**                                                       |
| :-------------- | ------------- | ------------------------------------------------------------- |
| HitBox          | Area2D        | Zone que **hace** daño (golpe, proyectil)                     |
| HurtBox         | Area2D        | Zona que **recibe** daño (cuerpo de quien puede ser golpeado) |
| HealthComponent | Node          | Guarda y gestiona la vida                                     |

Ubicación: res://componentes/

**Flujo de golpe**

```mermaid
flowchart LR
    A[Hitbox toca Hurtbox] --> B[Hurtbox.receive_hit]
    B --> C[HealthComponent.take_damage]
    C --> D[Señal damaged]
    C --> E[Señal died si vida llega a 0]
    B --> F[Señal hit_received]
```
1. La HitBox detecta un HurtBox con *area_entered*.
2. Llama a *receive_hit(self)* en el HurtBox.
3. El HurtBox le pasa el daño al *HealthComponent* asignado.
4. El *HealthComponent* emite *damaged*, *health_changed* y, si llega a 0, *died*.
5. El HurtBox emite *hit_received*, pensada para efectos (retroceso, parpadeo, sonido)

**API de los componentes**
**HealthComponent**

| **Elemento**             | **Descripción**                                                                   |
| :----------------------- | --------------------------------------------------------------------------------- |
| *max_health* (export)    | Vida máxima                                                                       |
| *current_health*         | Vida actual                                                                       |
| *take_damage (amount)*   | Resta vida. Ignora si ya está muerto                                              |
| *heal (amout)*           | Suma vida sin superar el máximo                                                   |
| *set_max_health (value)* | Fija vida máxima y llena la vida. Pensado para el escalado [[Escalado de mundo]]. |
| *is_dead()*              | true si la vida es 0                                                              |
| Señales                  | *health_changed(current, maximum)*, *damaged(amount)*, *died*                     |

**HitBox**
* *damage* (export): daño por golpe. Hoy es un valor fijo; más adelante lo definirá el arma equipada y el nivel del mundo.

**HurtBox**
* *health* (export): referencia al *HealthComponent* al que pasa el daño. **Hay que asignarlo a mano en el Inspector**.
* Señal *hit_received(hitbox)*.

**Capas de colisión (2D Physics)**

| **Capa** | **Nombre**      |
| :------- | --------------- |
| 1        | mundo           |
| 2        | hurtbox_jugador |
| 3        | hurtbox_enemigo |
| 4        | hitbox_jugador  |
| 5        | hitbox_enemigo  |
Regla: cada área vive en **su capa** y tiene como **máscara** la capa de lo que quiere detectar.

| **Nodo**            | **Layer** | **Mask** |
| :------------------ | --------- | -------- |
| HitBox del jugador  | 4         | 3        |
| Hurtbox del enemigo | 3         | ninguna  |
| Hitbox del enemigo  | 5         | 2        |
| Hurtbox del jugador | 2         | ninguna  |
Configuración de las hitboxes: *Monitoring* y *Monitorable* desactivados por defecto. Monitoring se activa solo durante el golpe. En las hurtboxes, *Monitoring* desactivado (solo necesitan ser detectadas).
