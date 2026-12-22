**GameState (autoload)**
Script: res://autoload/game_state.gd. Registrado como autoload con el nombre GameState (Project Settings -> Globals)

**Estado que guarda**

| Variable         | Descripcion                          |
| :--------------- | ------------------------------------ |
| world_level      | Nivel de mundo actual (empieza en 1) |
| floors_completed | Pisos de la torre completados        |
| inventario       | Instancia de Inventario del jugador  |

**Señales**
* world_level_changed(new_level): se emite cuando sube el nivel del mundo.

**Funciones**
* complete_floor(): suma un piso completado, sube el nivel de mundo y emite la señal.
* scale_stat(base_value): aplica la fórmula de [[Escalado de mundo]]

**Inventario**
Script: res://data/inventario.gd. Clase liviana (refCounted), no es un nodo. Guarda cuántas unidades hay de cada [[Items]].

**API**

| Función | Qué hace |
| :--- | ---: |
| add(item, amount) | suma unidades |
| remove(item, amount) | resta unidades. Devuelve false y no toca nada si no alcanza |
| count(item) | Cantidad actual del item |
| has(item, amount) | true si hay al menos esa cantidad |
| get_all() | Diccionario completo item -> cantidad |

**Señales**
* changed(item, new_amount): se emite en cada cambio, La futura interfaz se conecta acá para actualizarse sola.

**Decisiones**
* Los datos van en Resources y no en el código, para balancear sin tocar scripts.
* remove devuelve un booleano para que los trueques puedan **verificar primero y cobrar después**.
* La fórmula de escalado está en un solo lugar, para que cambair el balance sea tocar una constante.

**Prueba realizada**
Escena test/test_world.tscn con script temporal que agrega y gasta items, completa un piso e imprime la vida escalada. Resultado esperado: cantidades correctas, true en el gasto válido, false en el inválido, y 115.0 como vida escalada (base 100, nivel 2).

**Pendiente**
- [ ] Guardado y carga (ver si GameState se serializa a archivo).
- [ ] Equipo del jugador (arma equipada).
- [ ] Límite de espacio en el inventario, si hace falta.
- [ ] Interfaz del inventario.

**Relacionado**
* [[Concepto]]
* [[Items]]
* [[Escalado de mundo]]
