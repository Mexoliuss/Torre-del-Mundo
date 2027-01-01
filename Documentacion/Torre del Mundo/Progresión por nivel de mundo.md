---
tipo: sistema
sistema: progresion
estado: funcional
tags: [progresion, balance, nivel-de-mundo, godot, tecnico]
---

# Progresión por nivel de mundo

El **nivel de mundo** sube al completar cada piso de la torre y es lo que hace avanzar todo el juego. Esta nota reúne dónde influye. La fórmula base está en [[Escalado de mundo]].

## Qué depende del nivel de mundo

| Sistema | Cómo depende | Dónde se configura |
|---|---|---|
| Vida y daño de los enemigos | Se **escalan** con la fórmula de `scale_stat` | `EnemyData` ([[Enemigos]]) |
| Pasos de mejora de armas | Cada paso tiene un **nivel de mundo mínimo** | `UpgradeStep.min_world_level` |
| Ofertas de la tienda | Cada oferta tiene un **nivel de mundo mínimo** | `TradeData.min_world_level` |
| Drops | Cada entrada tiene un mínimo, y puede **mejorar su chance y cantidad** por nivel | `DropEntry` |

Con los valores por defecto (mínimo 1 y bonus 0) todo se comporta como antes: solo se activan cuando se cargan en el `.tres`.

## Enemigos

`EnemyData.get_max_health()` y `get_attack_damage()` aplican `GameState.scale_stat()`, que usa `base × (1 + (nivel − 1) × 0.15)`. Se calculan **al nacer** el enemigo: los que ya existen conservan sus stats si el mundo sube. Detalle en [[Escalado de mundo]].

## Mejoras de armas

- Cada `UpgradeStep` tiene `min_world_level`. Con el mundo por debajo, el paso está **bloqueado**.
- `WeaponData.get_upgrade_min_world_level(level)` devuelve el mínimo del paso actual.
- `GameState.is_upgrade_unlocked(data)` lo comprueba, y `can_upgrade_weapon` lo exige.
- En la interfaz del reforjador: texto rojo *"Requiere nivel de mundo N"* y botón **Bloqueado**.

Ejemplo de la tabla de prueba:

| Paso | Costo | Mundo mínimo |
|---|---|---|
| 1 → 2 | 3 de agua | 1 |
| 2 → 3 | 5 de agua | 1 |
| 3 → 4 | 4 de agua + 3 de fuego | **2** |
| 4 → 5 | 6 de agua + 5 de fuego | **3** |

Ver [[Mejoras de armas]].

## Tienda

- `TradeData.min_world_level` (por defecto 1) y `is_unlocked()`.
- `execute()` rechaza la compra si la oferta está bloqueada.
- En la interfaz: *"Requiere nivel de mundo N"* y botón **Bloqueado**.

Ejemplo: la lanza se vende desde el mundo 1 y el báculo desde el 2, así el báculo aparece como una oferta bloqueada hasta completar un piso ([[Lanza y báculo]], [[Tienda]]).

## Drops

Campos nuevos en `DropEntry`:

| Campo | Por defecto | Qué hace |
|---|---|---|
| `min_world_level` | 1 | El item solo aparece desde ese nivel de mundo |
| `chance_per_level` | 0.0 | Suma a la chance por cada nivel **por encima** del mínimo |
| `bonus_amount_per_level` | 0 | Suma al máximo de cantidad por cada nivel por encima del mínimo |

Fórmulas, con `pasos = nivel_de_mundo − min_world_level`:

```
chance  = clamp(chance + pasos × chance_per_level, 0, 1)
máximo  = max_amount + pasos × bonus_amount_per_level
cantidad = al azar entre min_amount y máximo
```

Un item que aparece desde el nivel 3 arranca con su chance base **justo en el nivel 3** y mejora desde ahí.

### Tabla de ejemplo (arquero)

| Item | Chance | Cantidad | Desde mundo | + chance por nivel | + cantidad por nivel |
|---|---|---|---|---|---|
| Esencia de agua | 0.9 | 1 a 3 | 1 | 0 | 1 |
| Escama de fuego | 0.5 | 1 a 2 | 1 | 0.05 | 0 |
| Material raro | 0.15 | 1 | 3 | 0.05 | 0 |

Ver [[Drops de enemigos]].

## Cómo probarlo

En `test_world` hay un atajo **temporal**: **F2** llama a `GameState.complete_floor()` y sube el nivel de mundo. Los enemigos existentes conservan sus stats, así que hay que recrearlos (o recargar la escena) para ver el escalado. Se borra cuando exista la torre.

## Parámetros ajustables

| Parámetro | Valor actual | Dónde se cambia |
|---|---|---|
| `SCALE_PER_LEVEL` | 0.15 | Constante en `game_state.gd` |
| `min_world_level` de cada paso de mejora | _(según arma)_ | `.tres` del arma (`Upgrade Steps`) |
| `min_world_level` de cada oferta | _(según oferta)_ | `.tres` en `data/trades/` |
| `min_world_level`, `chance_per_level`, `bonus_amount_per_level` | _(según entrada)_ | `.tres` de cada tabla de botín |

## Decisiones

- El **nivel de mundo es la única palanca** de progresión global: bloquea contenido, escala enemigos y mejora el botín.
- Lo bloqueado **se muestra** en la interfaz con su requisito, para que el jugador sepa qué lo espera.
- Los valores por defecto preservan el comportamiento anterior, así el contenido se puede ir migrando de a poco.

## Pendiente

- [ ] Decidir si la vida y el daño de los enemigos escalan igual o con factores distintos
- [ ] Mostrar el nivel de mundo en el [[HUD]]
- [ ] Que el nivel de mundo suba realmente al completar los pisos de la torre (hoy solo con F2)
- [ ] Nivel máximo de mundo y curva de dificultad
- [ ] Guardar el progreso ([[GameState e inventario]])

## Relacionado

- [[Escalado de mundo]]
- [[Enemigos]]
- [[Mejoras de armas]]
- [[Tienda]]
- [[Drops de enemigos]]
