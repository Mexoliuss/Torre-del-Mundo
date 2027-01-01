Sistema de compra de armas con materiales. El [[Aldeanos]] abre una ventana con sus ofertas, y cada precio se colorea según lo que el jugador tenga. No hay monedas: **se paga con los materiales** que se farmean en las islas.

**Datos**

| **Resource** | **Archivo**              | **Rol**                                                            |
| :----------- | ------------------------ | ------------------------------------------------------------------ |
| *ItemCost*   | res://data/item_cost.gd  | Un costo: item + amount. También lo usan las [[Mejoras de armas]]. |
| *TradeData*  | res://data/trade_data.gd | Una oferta: qué se entrega y qué cuesta                            |
Las ofertas son archivos .tres en res://data/trades/. Se cargan en el campo **Trades** del vendedor.

*TradeData*

| **Campo/función**        | **Descripción**                                              |
| :----------------------- | ------------------------------------------------------------ |
| *result*                 | *ItemData* que se entrega                                    |
| *result_amount*          | Cantidad que se entrega                                      |
| *costs*                  | Lista de *ItemCost*                                          |
| *can_afford(inventario)* | true si el inventario cubre todos los costos                 |
| *is_owned_weapon( )*     | true si el resultado es un arma que el jugador ya tiene      |
| *execute(inventario)*    | Verifica todo, cobra y entrega. Devuelve false si no se pudo |
*execute* **verifica antes de cobrar**: nunca descuenta materiales si la compra no se puede completar.

**Crear una oferta**
1. Clic derecho en data/trades/ -> Crear Nuevo -> Recurso.. -> TradeData.
2. **Result**: el item a vender (ej.: *arco_basico.tres*).
3. **Costs**: agregar elementos con New ItemCost, eligiendo item y cantidad.
4. Arrastrarla al campo **Trades** del vendedor.

**Regla de compra única**
Las **armas solo se pueden comprar una vez**: si el jugador ya tiene el arma (equipada o en la mochila), el botón muestra *Comprado* y queda deshabilitado. El nivel pertenece al tipo de arma, por lo que una segunda copia no tendría sentido ([[Mejoras de armas]]).

**Interfaz**
Escenas: res://ui_ux/tienda/tienda_ui.tscn y trade_row.tscn

	TiendaUI (CanvasLayer)          ← tienda_ui.gd | Layer 11 | Process: Always | grupo tienda_ui
	└── Raiz (Control)              ← nombre único
	    └── Centrar (CenterContainer) ← Full Rect
	        └── Panel (PanelContainer)
	            └── Margin
	                └── VBox
	                    ├── Titulo (Label)
	                    ├── Scroll (ScrollContainer)
	                    │   └── Lista (VBoxContainer)   ← filas TradeRow
	                    └── Cerrar (Button)

	TradeRow (PanelContainer)       ← trade_row.gd
	└── HBox
	    ├── Icono (TextureRect)
	    ├── Info (VBoxContainer)    ← Expand + Fill
	    │   ├── Nombre (Label)
	    │   └── Costos (HFlowContainer)
	    └── Comprar (Button)
[!warning] Nombres únicos por escena *%Icono*, *%Nombre*, *%Costos* y *%Comprar* deben marcarse con *Acceder como Nombre Único* **dentro de *trade_row.tscn***. La marca es por escena: haberla puesto en *tienda_ui.tscn* no alcanza.

**Qué muestra**
* **Cada fila**: ícono, nombre de arma con su daño, costos y botón de compra.
* **Cada costo**: se lee como *Material tenido/pedido* (ej.: *Esencia de agua 2/3*), en **verde** si alcanza y en **rojo** si falta.
* El botón se deshabilita si falta algún material o si el arma ya se compró.
* Al pasar el mouse sobre la fila se ve la descripción del item.
* Las filas se refrescan solas cuando cambia el inventario.
* La ventana pausa el juego. **Escape** o *Cerrar* la cierran.

**Flujo**
```mermaid
flowchart LR
    A[E cerca del vendedor] --> B[ShopUI.open con las ofertas]
    B --> C[Una TradeRow por oferta]
    C --> D[Clic en Comprar]
    D --> E[TradeData.execute]
    E --> F[Descuenta materiales y entrega el item]
    F --> G[Señal changed del inventario]
    G --> H[Filas se recolorean]
```

**Cambio en el inventario**
*inventario_ui.gd* ignora la tecla de abrir si el jeugo ya está pausado por otra ventana. Así no se puede abrir el inventario con la tienda abierta, porque al cerrarlo se reanudaría el juego con la tienda a medias.

**Parámetros ajustables**

| **Parámetro**          | **Valor actual**  | **Dónde se cambia**         | **Qué hace**                                  |
| :--------------------- | ----------------- | --------------------------- | --------------------------------------------- |
| *COLOR_ENOUGH*         | `#6fd16f` (Verde) | Constante en *trade_row.gd* | Color del costo cuando alcanza                |
| *COLOR_MISSING*        | `#e0605e` (Rojo)  | Constante en *trade_row.gd* | Color del costo cuando falta                  |
| *Layer*                | 11                | Inspector (*TiendaUI*)      | Orden de dibujo sobre el juego                |
| *row_scene*            | *trade_row.tscn*  | Inspector (*TiendaUI*)      | Escena de cada fila                           |
| Tamaño del *Scroll*    | 560x280           | Inspector                   | Tamaño visible de la lista                    |
| Horizontal Scroll Mode | Disabled          | Inspector (*Scroll*)        | Evita que el contenido ancho esconda el botón |
| Costos de cada oferta  | (según la oferta) | .tres en data/trades/       | Qué materiales y cuántos pide                 |

**Problemas encontrados**

| **Síntoma**                                                             | **Causa probable**                                                                                                                                                         |
| :---------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| *Node not found: "%Icono"* (y los otros tres) y error *pressed* en null | Faltan los nombres únicos en *trade_row.tscn*                                                                                                                              |
| La tienda "se cierra al toque" al abrir                                 | Consecuencia del error anterior: cada fila falla en *_ready( )*                                                                                                            |
| No se ve el botón Comprar                                               | La fila es más ancha que el *Scroll* y el botón queda cortado. Solución: desactivar el scroll horizontal, usar *HFlowContainer* en *Costos* y dar un ancho mínimo al botón |
| Lista vacía                                                             | Falta cargar **Trades** en el vendedor, o hay una oferta sin *Result*                                                                                                      |
| Nada responde a los clics                                               | *Process Mode* de *TiendaUI* sin poner en **Always**                                                                                                                       |
| Panel corrido o con tamaño 0                                            | Falta el preset *Full Rect* en *Centrar* o la línea de *_ready( )* que lo aplica a *Raiz*                                                                                  |

**Pendiente**
- [ ] Feedback de compra (sonido o mensaje; hoy solo imprime en consola).
- [ ] Ofertas de materiales y consumibles, no solo armas.
- [ ] Oferta con varias unidades (*result_amount* mayor que 1) probada.
- [x] Ofertas que dependan del nivel de mundo.

**Relacionado**
* [[Aldeanos]].
* [[Mejoras de armas]].
* [[Items]].
* [[GameState e inventario]].
* [[Interfaz de inventario]].

## Cambios
* TradeData tiene min_world_level e is_unlocked().
* execute rechaza ofertas bloqueadas.
* Se suma el botón bloqueado para verificar compras no disponibles.