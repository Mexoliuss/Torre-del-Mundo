Interfaz permanente en la esquina inferior izquierda. Hoy muestra solo la **bara de vida** del jugador; más adelante sumará maná y armadura.

Escena: res://ui_ux/hud/hud.tscn. Se instancia **una vez por escena del juego**

**Estructura**

	Hud (CanvasLayer)                  ← hud.gd | Layer 5
	└── Raiz (Control)                 ← nombre único | Mouse Filter: Ignore
	    └── Esquina (MarginContainer)  ← Bottom Left | Mouse Filter: Ignore
	        └── Filas (VBoxContainer)  ← cada dato nuevo es otra fila
	            └── BarraVida (ProgressBar)  ← nombre único
	                └── Texto (Label)        ← nombre único

**Funcionamiento**
* Busca al jugador por el grupo `jugador` y lee su variable `health` (`HealthComponent`).
- Escucha `health_changed(current, maximum)` y se actualiza sola.
- La barra se desliza con un `Tween` en lugar de saltar. El texto muestra `actual / máximo`.
- El color del relleno cambia según la proporción de vida: verde, amarillo o rojo.
- Los estilos de la barra se crean por código, sin tocar temas.
- Está por debajo del inventario (Layer 10) y de las ventanas de tienda y mejoras (11 y 12).

**Parámetros ajustables**

| Parámetro              | Valor actual | Dónde se cambia             | Qué hace                               |
| ---------------------- | ------------ | --------------------------- | -------------------------------------- |
| `COLOR_HIGH`           | `#6fd16f`    | Constante en `hud.gd`       | Color con más de la mitad de vida      |
| `COLOR_MID`            | `#e0c050`    | Constante en `hud.gd`       | Color entre un cuarto y la mitad       |
| `COLOR_LOW`            | `#e0605e`    | Constante en `hud.gd`       | Color con menos de un cuarto           |
| `MID_THRESHOLD`        | 0.5          | Constante en `hud.gd`       | Límite verde / amarillo                |
| `LOW_THRESHOLD`        | 0.25         | Constante en `hud.gd`       | Límite amarillo / rojo                 |
| `TWEEN_TIME`           | 0.2 s        | Constante en `hud.gd`       | Duración del deslizamiento de la barra |
| Tamaño de la barra     | 180×20       | Inspector (`BarraVida`)     | Custom Minimum Size                    |
| Márgenes de la esquina | 16 px        | Theme Overrides (`Esquina`) | Separación del borde de la pantalla    |
| `Layer`                | 5            | Inspector (`Hud`)           | Orden de dibujo                        |

**Problemas conocidos**

|Síntoma|Causa probable|
|---|---|
|No aparece nada|Falta instanciar `hud.tscn` en la escena|
|La barra no cambia|El jugador no está en el grupo `jugador`, o su variable no se llama `health`|
|`Node not found` con `%`|Falta el nombre único en algún nodo|
|La barra no está en la esquina|`Esquina` sin el preset _Bottom Left_, o falta el `Full Rect` de `Raiz` en `_ready()`|
|Bloquea clics del mouse|Falta _Mouse Filter: Ignore_ en `Raiz` o `Esquina`|

**Pendiente**

- [ ] Barra de maná (otra `ProgressBar` en `Filas`, con otro color)
- [ ] Indicador de armadura
- [ ] Mostrar el nivel de mundo
- [ ] Mostrar el arma equipada

**Relacionado**
- [[Jugador]].
- [[Sistema de combate]].
- [[Interfaz de inventario]].