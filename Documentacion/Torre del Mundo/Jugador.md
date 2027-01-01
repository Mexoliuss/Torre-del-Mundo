Personaje controlado por el jugador. Escena res://entidades/jugador/jugador.tscn.

**Estructura de la escena**

	Jugador (CharacterBody2D)       ← script jugador.gd
	├── AnimatedSprite2D
	├── CollisionShape2D            ← cubre solo los pies
	|_ slotArma
	└── Camera2D

**Movimiento**
* Vista top-down, movimiento libre en 8 direcciones.
* Velocidad configurable (speed), valor actual: 100 (ajustar).
* Se usa Input.get_vector, así que la diagonal no es más rápida.

**Inputs**

| Acción     | Teclas               |
| :--------- | -------------------- |
| move_left  | Flecha izquierda / A |
| move_right | Flecha derecha / D   |
| move_up    | Flecha arriba / W    |
| move_down  | Flecha abajo / S     |

**Animaciones**
* Solo hay animaciones **izquierda y derecha**. No existen versiones arriba/abajo.
* Al moverse en vertical, el personaje conserva el último lado hacia el que miraba.
* El personaje **nunca queda sin animación**: alterna entre Idle y Walk.

| Estado | Izquierda | Derecha    |
| :----- | --------- | ---------- |
| Idle   | Idle_left | Idle_right |
| Walk   | Walk_left | Walk_right |
**Decisiones**
* La colisión va en los pies para permitir pasar "por detrás" de árboles y paredes.
* El lado al que mira (facing) se guarda aparte del movimiento, para reutilizarlo en el combate (dirección de ataques).

**Pendiente**
- [ ] Stats base: vida, daño, defensa.
- [x] Ataque básico.
- [ ] Esquiva
- [x] Inventario ([[Items]]).
- [x] Animación de ataque y daño.

**Relacionado**
* [[Concepto]]
* [[Mecánicas]]
* [[Assets y licencias]]

## Cambios
Se agrega StatusComponent para daños por tiempo o buffos y debuffos