---
tipo: sistema
sistema: efectos-de-estado
estado: funcional
tags: [combate, efectos, veneno, godot, tecnico]
---

# Efectos de estado

Sistema mínimo de **daño en el tiempo**. Un golpe puede dejar un efecto sobre el objetivo (hoy, el **veneno** del [[Enemigos|sapo]]). Se diseñó para reutilizarse: la quemadura de la isla de fuego será el mismo mecanismo con otros valores.

## Piezas

| Pieza | Archivo | Rol |
|---|---|---|
| `StatusEffectData` | `res://data/status_effect_data.gd` | Resource que describe un efecto |
| `StatusComponent` | `res://componentes/status_component.gd` | Nodo que ejecuta los efectos activos |
| `Hit_box.effect` | `hit_box.gd` | Efecto que aplica un golpe (opcional) |
| `Hurtbox.status` | `hurtbox.gd` | Referencia al `StatusComponent` del dueño |
| `HealthComponent.take_damage(amount, silent)` | `health_component.gd` | Daño "silencioso" para efectos |

Los efectos son archivos `.tres` en `res://data/effects/`.

## `StatusEffectData`

| Campo | Valor del veneno | Descripción |
|---|---|---|
| `id` | `veneno` | Identificador. Dos efectos con el mismo `id` no se acumulan |
| `display_name` | Veneno | Nombre |
| `tint` | `#8fe08f` | Color con el que se tiñe el personaje |
| `damage_per_tick` | 1 | Daño en cada pulso |
| `tick_interval` | 1.0 s | Tiempo entre pulsos |
| `duration` | 4.0 s | Duración total |

Cantidad de pulsos: `total_ticks() = max(1, round(duration / tick_interval))`. El veneno hace **4 daños en total**. El efecto dura un número entero de pulsos, no un tiempo exacto, para que el último no se pierda por redondeo.

## Flujo

```mermaid
flowchart LR
    A[HitBox con Effect golpea] --> B[Hurtbox.receive_hit]
    B --> C[Aplica el daño del golpe]
    C --> D{¿El objetivo sigue vivo?}
    D -- Sí --> E[StatusComponent.apply]
    E --> F[effect_started: se tiñe]
    F --> G[Cada tick_interval: daño silencioso]
    G --> H[Fin de los pulsos: effect_ended]
    D -- No --> X[No se aplica el efecto]
```

## Reglas de comportamiento

- **Daño silencioso:** el efecto baja la vida y actualiza el HUD, pero **no emite `damaged`**. Por eso no activa la animación de daño, ni el empuje ni la inmunidad. Si no, el jugador se tambalearía cada segundo.
- **Puede matar.** Para que deje al objetivo en 1 de vida, se cambia en `StatusComponent`.
- **Reaplicar refresca la duración**, no acumula: dos golpes seguidos no duplican el daño por segundo.
- **Solo se aplica si el golpe no mató.**
- **Se pausa con el juego**, por lo que no mata mientras se mira el inventario o una tienda.
- **Al morir el objetivo se limpian todos los efectos** (y se emite `effect_ended`).
- **Tinte:** `jugador.gd` y `enemy.gd` cambian su `modulate` al empezar y terminar un efecto. Con varios efectos activos, gana el último en empezar.
- Las hitboxes sin `effect` no cambian su comportamiento.

## Conectar el efecto a un personaje

1. Agregar un nodo `StatusComponent` y asignar su campo **Health** (el `HealthComponent`).
2. Asignar el `StatusComponent` al campo **Status** del `Hurtbox`.
3. Conectar `effect_started` y `effect_ended` para el tinte (ya hecho en el jugador y en `Enemy`).

Para que un ataque aplique un efecto: arrastrar el `.tres` al campo **Effect** de su `HitBox`.

## Parámetros ajustables

| Parámetro | Valor actual | Dónde se cambia | Qué hace |
|---|---|---|---|
| `damage_per_tick` | 1 | `veneno.tres` | Daño por pulso |
| `tick_interval` | 1.0 s | `veneno.tres` | Separación entre pulsos |
| `duration` | 4.0 s | `veneno.tres` | Duración total del efecto |
| `tint` | `#8fe08f` | `veneno.tres` | Color del personaje afectado |
| `effect` de la hitbox | `veneno.tres` (sapo) | Inspector de la `HitBox` | Qué efecto aplica el golpe |

## Prueba rápida

En `test_world` hay un atajo **temporal**: la tecla **F3** aplica el veneno al jugador a través de `test_poison`. Se puede borrar cuando ya no haga falta.

## Problemas conocidos y soluciones

| Síntoma | Causa probable |
|---|---|
| No aplica el efecto | **Effect** vacío en la `HitBox`, o el `Hurtbox` sin su campo **Status** |
| Error por `health` en null | El `StatusComponent` sin su campo **Health** |
| El veneno hace la animación de daño | `StatusComponent` llamando a `take_damage` sin `silent = true` |
| No se tiñe | Falta conectar `effect_started` |
| Queda teñido al terminar | Falta conectar `effect_ended` |
| El efecto sigue tras la muerte | `StatusComponent` sin la limpieza al morir |

## Pendiente

- [ ] Quemadura para la isla de fuego (mismo mecanismo)
- [ ] Efectos que no son daño: ralentización, aturdimiento, buffs
- [ ] Acumulación (stacks) o resistencias por elemento
- [ ] Ícono del efecto en el [[HUD]]
- [ ] Efectos aplicados por armas del jugador o habilidades

## Relacionado

- [[Enemigos]]
- [[Daño y muerte]]
- [[Sistema de combate]]
- [[Jugador]]
