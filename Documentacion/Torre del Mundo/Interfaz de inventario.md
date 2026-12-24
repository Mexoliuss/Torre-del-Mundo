Panel que muestra el contenido del inventario y el arma equipada, y permite cambiar de arma con un clic. Lee todo de [[GameState e inventario]] y se actualiza solo por señales.

Escena: res://ui_ux/inventario/inventario_ui.tscn y inventory_slot.tscn

**Qué hace**
* Se abre y cierra con **I** o **Tab**.
* Pausa el juego mientras está abierto.
* Muestra el **arma equipada** en un slot aparte, a la izquierda.
* Muestra una cuadrícula de **10 casillas** (5x2) con todos los items de la mochila: materiales, recursos y armas, mezclados.
* Cada item muestra su ícono. Sin ícono, muestra el nombre escrito.
* Los items apilables muestran la cantidad (x3). Con una sola unidad no se muestra número.
* Al pasar el mouse se ve el nombre y la descripción.
* **Clic en un arma** de la cuadrícula: la equipa. La que estaba equipada vuelve a la cuadrícula.
* Clic en un material o en el slot del arma equipada: no hace nada.
* Se refresca solo cuando cambia el inventario o el arma equipada.

**Estructura**

	InventarioUI (CanvasLayer)       ← inventario_ui.gd | Layer 10 | Process: Always
	└── Raiz (Control)               ← nombre único (%Raiz)
	    └── Centrar (CenterContainer)← Full Rect
	        └── Panel (PanelContainer)
	            └── Margin (MarginContainer)
	                └── HBox (HBoxContainer)
	                    ├── ColEquipada (VBoxContainer)
	                    │   ├── Label "Arma equipada"
	                    │   └── EquippedSlot   ← instancia de inventory_slot, nombre único
	                    └── ColObjetos (VBoxContainer)
	                        ├── Label "Objetos"
	                        └── Grid (GridContainer) ← Columns 5, nombre único

	InventorySlot (Button)           ← inventory_slot.gd
	└── Cantidad (Label)             ← nombre único (%Cantidad)

**Flujo**

```mermaid
flowchart LR
    A[Cambia el inventario o el arma equipada] --> B[Señal changed / weapon_equipped]
    B --> C[_refresh]
    C --> D[Redibuja slot equipado y cuadrícula]
    E[Clic en un arma] --> F[GameState.equip_from_inventory]
    F --> G[Intercambia arma equipada y mochila]
    G --> B
    F --> H[Señal weapon_equipped]
    H --> I[Jugador.equip instancia el arma nueva]
```

**Parámetros ajustables**

| **Parámetro**             | **Valor actual**           | **Dónde se cambia**               | **Qué hace**                                      |
| :------------------------ | -------------------------- | --------------------------------- | ------------------------------------------------- |
| *SLOT_COUNT*              | 10                         | Constante en *inventario_ui.gd*   | Cantidad de casillas de la cuadrícula             |
| *Columns*                 | 5                          | Inspector(*Grid*)                 | Columnas de la cuadrícula. Con 10 casillas da 5x2 |
| *slot_scene*              | *inventory_slot.tscn*      | Inspector(raíz)                   | Escena que se instancia por cada casilla          |
| *Custom Minimum Size*     | 64x64                      | Inspector (*inventory_slot.tscn*) | Tamaño de cada casilla                            |
| *Layer*                   | 10                         | Inspector(*CanvasLayer*)          | Orden de dibujo sobre el juego                    |
| Acción *toggle_inventory* | I, Tab                     | InputMap                          | Teclas para abrir y cerrar                        |
| *starter_items*           | objetos de prueba + espada | Inspector(*test_world*)           | Items que se cargan al inicial, solo para pruebas |

**Cambios en otros sistemas**
*GameState* (ver [[GameState e inventario]]):
* Nueva variable *equipped_weapon: WeaponData*. Es la **fuente de verdad** del arma equipada.
* Nueva señal *weapon_equipped(data)*.
* Nueva función *equip_from_inventory(data)*: saca el arma de la mochila, equipa y devuelve la anterior a la mochila. Si el arma no está en el inventario, no hace nada.
* El arma equipada **no está** dentro de *Inventory*.

*jugador.gd* (ver [[Armas]]).
* *starting_weapon* es solo el valor inicial. Al arrancar se copia a *GameState.equipped_weapon*.
* Escucha *weapon_equipped* y llama a *equip()*. Al recargar la escena, vuelve a equipar lo que tenía.

**Decisiones**
* **Un solo tipo de slot** (*InventorySlot*) sirve para todas las casillas y para el slot equipado.
* El slot muestra el nombre si el item no tiene ícono, para poder probar la interfaz sin arte.
* El inventario **pausa el juego**, por eso el nodo tiene *Process Mode: Always*; si no, se pausaría a sí mismo y no se podría cerrar.
* La interfaz **no guarda datos**: siempre lee de *GameState*.

**Problemas encontrados**
	[!warning] Layout Mode deshabilitado bajo un *CanvasLayer*. Un *Control* que es hijo directo de un *CanvasLayer* tiene el Layout Mode desbloqueado en el inspector, por lo que anclajes y Grow Direction no se pueden configurar. Solución: intercalar un *Control* raíz (*Raiz*), llevarlo a pantalla completa por código en *_ready( )* con *set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT*), y centrar el panel con un *CenterContainer*.

| **Síntoma**                             | **Causa probable**                                                          |
| :-------------------------------------- | --------------------------------------------------------------------------- |
| Error por *slot_scene* nulo             | Dalta asignar *Slot Scene* en el Inspector                                  |
| *Node not found* con %                  | El nodo no tiene activado el nombre único                                   |
| El panel no se cierra                   | Falta *Process Mode: Always* en el *CanvasLayer*                            |
| El clic en un arma no hace nada         | El item no es *WeaponData*, o *weapon_scene* no está asignado en el *.tres* |
| El slot equipado aparece vació al abrir | *starting_weapon* sin asignar en el jugador                                 |
| Panel corrido o con tamaño 0            | Falta la línea de *Full Rect* en *_Ready( )* o el preset en *Centrar*       |

**Limitaciones actuales**
* La cuadrícula muestra solo los **primeros 10 tipos de item**. Los demás existen en el inventario pero no tienen casilla.
* El orden sigue el de entrada al inventario. Al equipar un arma, su casilla se elimina y la anterior aparece al final.
* Equipar una arma idéntica a la ya equipada no produce ningún cambio visible.

**Pendiente**
- [ ] Decidir qué pasa con más de 10 tipos de items (tope, paginación o grilla más grande).
- [ ] Ordenar o agrupar items por tipo.
- [ ] Íconos para los items.
- [ ] Probar el cambio de arma con una segunda arma distinta.

**Relacionado**
* [[GameState e inventario]].
* [[Items]].
* [[Armas]].
* [[Jugador]].

