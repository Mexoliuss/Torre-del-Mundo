---
tipo: arma
nombre: Lanza y báculo
estado: funcional
tags: [armas, combate, proyectiles, puntería, godot, tecnico]
---

# Lanza y báculo

Tercera y cuarta arma del jugador. La **lanza** es cuerpo a cuerpo con más alcance que la espada; el **báculo** es a distancia y dispara una **bola mágica**. En este paso también cambió la **puntería**: ahora los proyectiles van hacia el mouse.

## Puntería con el mouse

- La acción `attack` tiene **dos entradas**: la tecla original y el **clic izquierdo**.
- Al atacar, el jugador **mira hacia el lado del mouse** (izquierda o derecha, los únicos ejes con animaciones). Vale para todas las armas.
- Los **proyectiles salen hacia el mouse en cualquier ángulo** y se orientan con `rotation = dir.angle()`.
- La puntería se **fija al empezar el ataque**: si el mouse cruza de lado a mitad del disparo, el proyectil no sale hacia atrás.
- La dirección se calcula **desde el jugador** y no desde la boca del arma. Con el mouse muy cerca del personaje, calcularla desde el `Muzzle` podía mandar el proyectil hacia atrás. Si el mouse está a menos de 4 px, se usa como respaldo izquierda o derecha.
- El **cuerpo a cuerpo sigue siendo horizontal**. Rotar la hitbox hacia el mouse sin animaciones diagonales se vería mal; se hará cuando existan.

### Piezas

| Pieza | Cambio |
|---|---|
| `Weapon.aim_at(world_position)` | Guarda la posición del mouse en `aim_position` |
| `RangedWeapon._shoot(fallback)` | Calcula la dirección hacia `aim_position` y crea el proyectil |
| `jugador._attack()` | Define `facing` según el mouse, llama a `aim_at()` y reproduce la animación |

## Lanza

Escena: `res://entidades/armas/lanza/lanza.tscn`. Es una copia de la espada con otro alcance.

| Propiedad | Valor |
|---|---|
| Forma de la hitbox | Rectángulo largo y angosto, ~48×10, posición (34, 0) |
| `attack_type` | El mismo que la espada (estocada) |
| `hit_start_frame`, `hit_end_frame` | Cuadros con la punta extendida |
| `base_damage` (`lanza_basica.tres`) | 9 |
| `damage_per_level` | 0.25 |

Identidad: **alcance a cambio de menos daño**.

## Báculo y bola mágica

Escena del báculo: `res://entidades/armas/baculo/baculo.tscn`, un `RangedWeapon` igual que el [[Arco]].

```
Baculo (Node2D)                 ← ranged_weapon.gd
├── AnimatedSprite2D            ← puede quedar vacío
└── Muzzle (Marker2D)           ← del lado DERECHO, en la punta
```

La **bola mágica** (`bola_magica.tscn`) es una **escena heredada** de `flecha_jugador.tscn`: conserva el script y las capas (Layer 4, Mask 1 y 3) y cambia solo los parámetros.

| Parámetro | Flecha del jugador | Bola mágica |
|---|---|---|
| `speed` | 220 | 180 |
| `lifetime` | 3.0 | 2.5 |
| Forma de la hitbox | pequeña, en la punta | círculo algo más grande |

| Parámetro del báculo | Valor | Dónde |
|---|---|---|
| `projectile_scene` | `bola_magica.tscn` | Inspector de la raíz |
| `attack_type` | animación de lanzar hechizo (provisoriamente, la del arco) | Inspector de la raíz |
| `shoot_frame` | cuadro en que sale la bola | Inspector de la raíz |
| `base_damage` (`baculo_basico.tres`) | 7 | `.tres` |

## Armas implementadas

| Arma | Tipo | Clase | Estado |
|---|---|---|---|
| Espada básica | Estocada cuerpo a cuerpo | `Weapon` | Funcional |
| Arco básico | A distancia | `RangedWeapon` | Funcional |
| Lanza básica | Cuerpo a cuerpo, más alcance | `Weapon` | Funcional |
| Báculo básico | A distancia, magia | `RangedWeapon` | Funcional |

Todas se cambian desde el inventario sin tocar el script del jugador ([[Armas]]). Cada una necesita un `id` único.

## Disponibilidad

La tienda ofrece la lanza desde el **nivel de mundo 1** y el báculo desde el **2**, como ejemplo de cómo la torre abre armas nuevas ([[Progresión por nivel de mundo]]).

## Problemas conocidos y soluciones

| Síntoma | Causa probable |
|---|---|
| El clic no ataca | `attack` sin el botón del mouse, o **un `Control` a pantalla completa con Mouse Filter en Stop que se traga el clic** |
| Ataca con la tecla pero no con el clic | Ver el caso anterior |
| El proyectil sale siempre en horizontal | `ranged_weapon.gd` sin el `_shoot` nuevo, o `aim_at` sin llamarse |
| Sale hacia el lado contrario | El sprite del proyectil no está dibujado apuntando a la derecha |
| Nace en el lugar equivocado | `Muzzle` mal ubicado o a la izquierda |
| El personaje mira al lado equivocado al atacar | Falta asignar `facing` desde el mouse en `_attack()` |
| La lanza pega igual que la espada | Conserva la forma de hitbox de la espada |
| El báculo no hace nada | El jugador no tiene la animación del `attack_type` (la guarda corta el ataque en silencio) |
| Las armas suben juntas de nivel | `id` repetido entre `.tres` |

> [!warning] Lección: el `ColorRect` que tragaba los clics
> Un `ColorRect` de fondo en la escena de prueba (un `Control`) tenía *Mouse Filter* en **Stop** por defecto y absorbía los clics antes de que llegaran al jugador. Cualquier `Control` a pantalla completa que sea solo decorativo (fondos, contenedores del HUD) debe tener **Mouse Filter: Ignore**. Se detecta con un `print` en `_input` y otro en `_unhandled_input`: si el primero llega y el segundo no, un `Control` está consumiendo el evento.
>
> Además, la acción se había creado con otro nombre (`Attack_base`), que no era la causa, pero sí un error real: Godot distingue mayúsculas y minúsculas, y el código escucha `attack`.

## Pendiente

- [ ] Sprites propios de lanza, báculo y bola mágica
- [ ] Animación de lanzar hechizo específica del báculo
- [ ] Apuntar el cuerpo a cuerpo hacia el mouse, cuando existan animaciones diagonales
- [ ] Munición o maná para el arco y el báculo
- [ ] Balance de daño y alcance entre las cuatro armas

## Relacionado

- [[Armas]]
- [[Arco]]
- [[Flecha (proyectiles)]]
- [[Mejoras de armas]]
- [[Tienda]]
