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
