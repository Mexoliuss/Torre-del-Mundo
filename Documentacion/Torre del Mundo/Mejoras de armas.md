Las armas suben de nivel pagando materiales al [[Aldeanos|reforjador]]. Cada nivel aumenta el daño. Este documento define el **Criterio de niveles** y cómo está implementado.

**Criterio de niveles**
1. **Nivel inicial: 1**. El nivel máximo sale de la cantidad de pasos de mejora cargados en el arma: N pasos = nivel máximo N+1.
2. **Daño por nivel**: *daño = base x (1 + (nivel - 1) x damage_per_level)*, redondeado. *damage_per_level* es 0.25 por defecto y se ajusta por arma.
3. **Costo por paso**: cada arma tiene su propia tabla. El paso 1 -> 2 puede pedir una cosa y el 3 -> 4 otra, así los niveles altos pueden exigir materiales de más islas.
4. **El nivel pertenece al tipo de arma**, no a una copia. Hay un solo arco y una sola espada, cada uno con su nivel. No se pierde al cambiar el arma. Por eso las armas solo se compran una vez [[Tienda]].
5. **El nivel de arma no depende del nivel de mundo** (por ahora). Simplifica el balance, aunque habrá que revisarlo cuando existan más pisos de la torre. [[Escalado de mundo]].
	[!warning] Cada arma necesita un *id* único. Los niveles se guardan en un diccionario *id -> nivel*. Con un *id* vacío o repetido, varias armas compartirían nivel.

**Daño de ejemplo (base 10, 0.25 por nivel)**

| **Nivel** | **Multiplicador** | **Daño** |
| :-------- | ----------------- | -------- |
| 1         | x1.00             | 10       |
| 2         | x1.25             | 13       |
| 3         | x1.50             | 15       |
| 4         | x1.75             | 18       |
| 5         | x2.00             | 20       |

**Datos**

| **Resource** | **Archivo**                | **Rol**                                   |
| :----------- | -------------------------- | ----------------------------------------- |
| UpgradeStep  | res://data/upgrade_step.gd | Un paso de mejora: lista de ItemCost      |
| WeaponData   | res://data/weapon_data.gd  | Suma *damage_per_level* y *upgrade_steps* |

**Campos nuevos de *WeaponData***

| **Campo/función**          | **Descripción**                                        |
| :------------------------- | ------------------------------------------------------ |
| *damage_per_level*         | Fracción del daño base que suma cada nivel (0.25)      |
| *upgrade_steps*            | Lista de *UpgradeStep*. El elemento 0 es el paso 1-> 2 |
| *max_level( )*             | *upgrade_steps.size( ) + 1*                            |
| *get_damage(level)*        | Daño del arma en ese nivel                             |
| *get_upgrade_costs(level)* | Costos para pasar de ese nivel al siguiente            |
Con *Upgrade Steps* vacío, el arma queda en nivel máximo 1 y no se puede mejorar.

**Tabla de prueba (cargada en espada y arco)**

| **Paso** | **Costo**       |
| :------- | --------------- |
| 1 -> 2   | 3 de A          |
| 2 -> 3   | 5 de A          |
| 3 -> 4   | 4 de A + 3 de B |
| 4 -> 5   | 6 de A + 5 de B |
*Valores provisorios para pruebas, a balancear con los materiales reales de cada lista*

**GameState**
Ver también [[GameState e inventario]].

| **Elemento**                             | **Descripción**                                      |
| :--------------------------------------- | ---------------------------------------------------- |
| *weapon_levels*                          | Diccionario *id -> nivel* (por defecto 1)            |
| Señal *weapon_upgraded(data, new_level)* | Se emite al mejorar                                  |
| *get_weapon_level(data)*                 | Nivel actual de un arma                              |
| *is_equipped(data)*                      | true si es el arma equipada                          |
| *get_owned_weapons()*                    | Armas del jugador: la equipada más las de la mochila |
| *owns_weapon(data)*                      | true si la tiene en cualquier lado                   |
| *can_upgrade_weapon(data)*               | true si no está al máximo y alcanzan los materiables |
| *upgrade_weapon(data)*                   | Verifica todo, cobra y sube el nivel                 |

**Efecto en combate**
* *Weapon.get_damage()* devuelve el daño del nivel actual. Tanto la hitbox de la espada como la flecha del arco [[Arco]] lo usan.
* Cada arma escucha *weapon_upgraded* y actualiza su hitbox, así que **mejorar el arma equipada surte efecto al instante**, sin cambiar el arma.
* El tooltip del inventario muestra nivel y daño actual: *Espada (Nv 2) / Daño: 13*

**Interfaz del reforjador**
escenas: res://ui_ux/mejoras/mejoras_ui.tscn y upgrade_row.tscn. Se crearon **duplicando** las de la [[Tienda]].

| **Elemento** | **Valor**                                           |
| :----------- | --------------------------------------------------- |
| Nodo raíz    | *CanvasLayer*, Layer 12, Process Mode **Always**    |
| Grupo        | *mejoras_ui* (el reforjador la encuentra por grupo) |
| Contenido    | Una *UpgradeRow* por cada arma que el jugador tiene |

Cada fila muestra.
* Nombre, y la marca **(equipada)** si corresponde.
* *Nv 1 -> 2 . Daño 10 -> 13*.
* Costos con color: verde si alcanza, rojo si falta.
* Botón **mejorar**, deshabilitado si falta algún material.
* Al llegar al tope: *Nv 5 (máximo)* y botón **Máximo** deshabilitado.
Se refresca sola al cambiar el inventario o al mejorar un arma. Pausa el juego: **Escape** o *cerrar* la cierran.

```mermaid
flowchart LR
    A[E cerca del reforjador] --> B[UpgradeUI.open]
    B --> C[Una fila por arma poseída]
    C --> D[Clic en Mejorar]
    D --> E[GameState.upgrade_weapon]
    E --> F[Descuenta materiales y sube el nivel]
    F --> G[weapon_upgraded]
    G --> H[El arma actualiza su daño]
    G --> I[Las filas se refrescan]
```

**Problemas conocidos y soluciones**

| **Síntoma**                               | **Causa probable**                                                                       |
| :---------------------------------------- | ---------------------------------------------------------------------------------------- |
| Todas las armas suben juntas de nivel     | Dos *WeaponData* con el mismo *id* o *id* vacio                                          |
| La lista de mejoras sale vacía            | No hay armas en el inventario ni equipadas (revisar *starting_weapon* y *starter_items*) |
| El botón dice "Máximo" desde el principio | *Upgrade Steps* vacío en el .tres                                                        |
| *Node not found* con *%*                  | Falta el nombre único en las escenas duplicadas                                          |
| El daño no cambia al mejorar              | *weapon.gd* sin los cambios, o *ranged_weapon.gd* sigue usando *data.base_damage*        |
| Se pueden comprar armas repetidas         | Falta el control en *trade_data.gd* o el estado *Comprado* en *trade_row.gd*             |
| Error por *UpgradeRow* o *UpgradeUI*      | *class_name* mal escrito, o la escena duplicada conserva el script viejo                 |

**Decisiones**
* Los pasos de mejora son **datos por arma**, no una formula global de costos: permite diseñar la economía material por material.
* Se reutilizan *ItemCost* y la lógica "verificar primero, cobrar después" de la tienda.
* Mejorar no consume el arma ni la saca de la mochila: solo suben el nivel y el daño.

**Pendiente**
 - [ ] Balancear costos con los materiales reales de cada isla.
 - [x] Decidir si el nivel de arma interactúa con el nivel de mundo.
 - [ ] Guardar *weapon_levels* y *equipped_weapon* en el guardado de partida.
 - [ ] Efecto visual o sonoro al mejorar.
 - [ ] Cambios visuales por nivel (color del arma) en vez de sprites nuevos.

**Relacionado**
* [[Armas]].
* [[Arco]].
* [[Tienda]].
* [[Aldeanos]].
* [[Items]].
* [[Escalado de mundo]].
* [[GameState e inventario]].

## Cambios
* UpgradeStep tiene min_world_level, y WeaponData la función get_ipgrade_min_world_level. 
* is_upgrade_unlocked es la función de GameState para ver si se desbloquean las armas o no.
