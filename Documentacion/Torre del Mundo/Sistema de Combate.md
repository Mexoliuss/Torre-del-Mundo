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

**Ataque del jugador**
* Acción de input: *attack*.
* El nodo *PuntoDeAtaque* (con la HitBox como hijo) se espeja según el lado al que mira el jugador, así el golpe sale hacia ese lado.
* La hitbox se activa 0.15 s durante el golpe, más 0.25 de enfriamiento antes de poder atacar de nuevo.
* Valores provisorios, a ajustar al sincronizar con la animación de ataque.

**Escena de prueba**
*dummy.tscn*: muñeco de práctica con *HealthComponent* (vida 50) y HurtBox. Es descartable; se reemplaza por enemigos reales.

**Trampas encontradas**
	[!warning] *class_name* que choca con clases del motor *Hitbox* ya existente como clase nativa de Godot (hereda de *Node*). Al usarlo como *class_name*. Godot le da prioridad a la nativa: el nodo se crea como *Node* genérico y las propiedades de *Area2D* no aparecen. Se resolvió renombrando la clase a HitBox. **Antes de elegir un *class_name*, buscar el nombre en el buscador de nodos de Godot para ver si ya existe**.
	Al renombrar una clase, hay que revisar todos los scripts que la usan como tipo.
	[!warning] Script sin adjuntar. Un script con la lógica correcta no hace nada si no está adjunto al nodo raíz de la escena. Se detectó con *dummy.gd*, que no estaba adjunto al *Dummy*.

**Pendiente**
- [ ] Animación de ataque sincronizada con la hitbox (en curso).
- [ ] Animación de daño en el enemigo (hit reaction).
- [ ] Retroceso al recibir un golpe.
- [ ] Daño del jugador definido por arma y nivel de mundo.
- [ ] HitBox y HurtBox del jugador (para que los enemigos le hagan daño).
- [ ] Invulnerabilidad breve tras recibir daño.
- [ ] Esquivar.

**Relacionado**
* [[Jugador]].
* [[Enemigos]].
* [[Escalado de mundo]].
* [[GameState e inventario]].
