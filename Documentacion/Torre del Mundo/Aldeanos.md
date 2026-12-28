Personajes de la isla central con los que el jugador interactúa para **comprar** y **mejorar** armas. Todos comparten una clase base que resuelve la cercanía y el cartel de interacción; cada rol solo define qué pasa al interactuar.

Ubicación: res://entidades/npcs/

**Clases**

```mermaid
flowchart TD
    A[Villager: cercanía, cartel y tecla] --> B[Vendor: abre la tienda]
    A --> C[Reforger: abre las mejoras]
```

| **Clase**  |  **Archivo**  |                                                                    **Rol** |
| :--------- | :-----------: | -------------------------------------------------------------------------: |
| *Villager* | *villager.gd* | Base. detecta al jugador, muestra el cartel y escucha la acción *interact* |
| *Vendor*   |  *vendor.gd*  |                    Extiende *Villager*. Abre la [[Tienda]] con sus ofertas |
| *Reforger* | *reforger.gd* |              Extiende *Villager*. Abre la interfaz de [[Mejoras de armas]] |
Todos extienden *StaticBody2D*, para que el jugador no los atraviesa.

**Interacción**
1. El jugador entra en la *ZonaInteraccion* del aldeano.
2. Aparece el cartel **"Presiona [E] para interactuar"**.
3. Al apretar *interact*, se llama a *_interact( )*, que cada rol reemplaza.
4. Al salir de la zona, el cartel desaparece.
* La tecla del cartel se **lee del Input Map:** si cambiás la tecla de *interact*, el texto se corrige solo.
* El aldeano detecta al jugador por su *HurtBox* (capa 2), así que el jugador necesita estar en el grupo *jugador* y su HurtBox con *Monitoriable* activado.
* La interfaz se encuentra por **grupo** (*tienda_ui*, *mejoras_ui*), sin conexiones manuales. Cada interfaz se instancia una sola vez en la escena.

**Estructura de la escena**

	Aldeano (StaticBody2D)          ← vendor.gd o reforger.gd
	├── AnimatedSprite2D / Sprite2D
	├── CollisionShape2D            ← chica, en los pies
	├── ZonaInteraccion (Area2D)
		└── CollisionShape2D        ← CircleShape2D, radio ~48
	└── Aviso (Label)               ← sobre la cabeza

| **Nodo**          | **Configuración**                                                            |
| :---------------- | ---------------------------------------------------------------------------- |
| Raíz              | Layer 1, sin máscara                                                         |
| *ZonaInteraccion* | Layer ninguna, **Mask solo 2**, Monitoring activado, Monitorable desactivado |
| *Aviso*           | Fuente reducida para que no se vea enorme con el zoom de la cámara           |
El reforjador se creó **duplicando la escena del vendedor**, quitando el script de la raíz y adjuntando *reforger.gd*.

**Aldeanos existentes**

| **Aldeano** | **Script**    | **Qué ofrece**                                        | **Estado** |
| :---------- | ------------- | ----------------------------------------------------- | ---------- |
| Vendedor    | *vendor.gd*   | Venta de armas por materiales ([[Tienda]])            | Funcional  |
| Reforjador  | *reforger.gd* | Mejora de armas por materiales ([[Mejoras de armas]]) | Funcional  |

**Parámetros ajustables**

| **Parámetro**                | **Valor actual**           | **Dónde se cambia**         | **Qué hace**                      |
| :--------------------------- | -------------------------- | --------------------------- | --------------------------------- |
| *shop_title* (Vendor)        | *Tienda*                   | Inspector                   | Título de la ventana de la tienda |
| *trades* (Vendor)            | (ofertas cargadas) -> arco | Inspector                   | Lista de [[Tienda]] que vende     |
| *shop_title* (Reforger)      | *Herrería*                 | Inspector                   | Título de la ventana de mejoras   |
| Radio de *ZonaInteraccion*   | ~12px                      | Editor 2D                   | A qué distancia aparece el cartel |
| Acción *interact*            | E                          | Input Map                   | Tecla de interacción              |
| Tamaño y posición de *Aviso* | (ajustar)                  | Editor 2D / Theme Overrides | Cómo se ve el cartel              |

**Checklist para agregar un aldeano**
- [ ] Duplicar una escena de aldeano existente.
- [ ] Quitar el script de la raíz y adjuntar el del rol.
- [ ] *ZonaInteraccion*: máscara en la capa 2, Monitoring activado.
- [ ] El jugador está en el grupo *jugador* y su HurtBox tiene Monitorable.
- [ ] La interfaz correspondiente (*tienda_ui* o *mejoras_ui*) está instanciada en la escena.
- [ ] Vendedor: cargar sus ofertas en **Trades**.

**Problemas conocidos y soluciones**

| **Síntoma**                              | **Causa probable**                                                                     |
| :--------------------------------------- | -------------------------------------------------------------------------------------- |
| No aparece el cartel                     | Máscara de *ZonaInteraccion* sin la capa 2, o el HurtBox del jugador sin *Monitorable* |
| El cartel sale pero E no hace nada       | Falta la acción *interact*, o el script es *villager.gd* (su *_interact* está vacío)   |
| Abre pero la lista de ofertas está vacia | Falta cargar **Trades** en el vendedor                                                 |
| Se atraviesa el aldeano                  | Falta el *CollisionShape2D* de los pies, o la capa no es la 1                          |
| Nada pasa al tocar la ventana            | *Porcess Mode* de la interfaz sin poner en **Always**                                  |

**Pendiente**
- [ ] Sprites y animación de los aldeanos (hoy son placeholders).
- [ ] Diálogos o frases al interactuar.
- [ ] Más aldeanos con materiales de distintas islas (ver [[Concepto]]).
- [ ] Feedback de compra y mejora (sonido, mensaje).

**Relacionado**
* [[Tienda]].
* [[Mejoras de armas]].
* [[Interfaz de inventario]].
* [[Concepto]].
