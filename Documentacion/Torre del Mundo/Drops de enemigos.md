Al morir, los eemigos sueltan materiales. Cada item tiene su propia **probabilidad** y su propio **rango de cantidad**, definidos en una tabla de notín (un Resource). Los objetos salen despedidos desde el centro del enemigo, hacen un arco en el aire, caen al suelo y se recogen al pasar por encima. Son los materiales que después se gastan en la [[Tienda]] y en las [[Mejoras de armas]].

**Piezas**

| **Pieza**     | **Archivo**                         | **Rol**                                                   |
| :------------ | ----------------------------------- | --------------------------------------------------------- |
| *DropEntry*   | res://data/drop_entry.gd            | Una línea de la tabla: item, chance y cantidades          |
| *LootTable*   | res://data/loot_table.gd            | Lista de *DropEntry*. Su función *roll( )* tira los dados |
| *LootDropper* | res://componentes/loot_dropper.gd   | Componente (*Node*) que se agrega a cada enemigo          |
| *LootDrop*    | res://entidaddes/drops/loot_drop.gd | Objeto del suelo: vuela, aterriza y se recoge             |
Las tablas son archivos .tres en res://data/loot/

**Cómo se decide qué cae**

```mermaid
flowchart TD
    A[Muere el enemigo] --> B[EnemyData.loot_table]
    B --> C[LootTable.roll]
    C --> D{Por cada entrada: ¿sale el item? chance}
    D -- No --> E[Se salta]
    D -- Sí --> F[Cantidad al azar entre min y max]
    F --> G[Un LootDrop por tipo de item, con su cantidad]
    G --> H[Salta, hace arco y aterriza]
    H --> I[Monitoring se enciende]
    I --> J[El jugador pasa por encima: se suma al inventario]
```

* Cada entrada tira **su propio dado**. Un enemigo puede soltar varios items, uno, o ninguno.
* Sale **un objeto por tipo de item** con su cantidad (x3), no uno por unidad.
* Si no hay ítems que salgan en una tirada, simplemente no cae nada.

**Tabla de botín**
*DropEntry*

| **Campo**  | **Descripción**                 |
| :--------- | ------------------------------- |
| item       | *ItemData* que puede caer       |
| chance     | Probabilidad de 0.0 a 1.0       |
| min_amount | Cantidad mínima si el item sale |
| max_amount | Cantidad máxima si el item sale |
[[Progresión por nivel de mundo]].
**Crear una tabla**
1. Clic derecho en data/loot/ -> Crear Nuevo -> Recurso.. -> LootTable.
2. En **Entires**, agregar elementos con New DropEntry y completar item, chance y cantidades.
3. Asignarla al campo **Loot Table** del LootDropper del enemigo.

**Tabla de prueba (*loot_arquero.tres*)**

| **Item**      | **Chance** | **Cantidad** |
| :------------ | ---------- | ------------ |
| Gota de Agua  | 0.9        | 1 a 5        |
| Pequeña llama | 0.5        | 1 a 5        |
| Arco básico   | 0.2        | 1            |
*Chances altas a proposito, para probar. Los valores reales se balancean por isla.*

**El objeto del suelo (*LootDrop*)**

	LootDrop (Area2D)               ← loot_drop.gd
	├── Visual (Node2D)             ← lo que se dibuja y "salta"
	│   ├── Sprite2D
	│   └── Cantidad (Label)
	└── CollisionShape2D            ← CircleShape2D, radio ~8

| **Propiedad** | **Valor**                                  |
| :------------ | ------------------------------------------ |
| Layer         | ninguna                                    |
| Mask          | solo 2 (hurtbox_jugador)                   |
| Monitoring    | **desactivado** (se enciende al aterrizar) |
| Monitorable   | desactivado                                |
* **Arco en el aire**: un *Tween* mueve el objeto en línea recta hacia un punto aleatorio a su alrededor, y el nodo *Visual* sube y baja en parábola (-4 x altura x t x (1 - t), que vale 0 al empezar y terminar).
* **No se recoge en vuelo**: *Monitoring* recién se enciende al aterrizar.
* **Recolección**: el jugador se detecta por su *Hurtbox* (capa 2) y el grupo *jugador*, igual que los [[Aldeanos]]. El item se suma al inventario con una animación breve (sube y se desvanece) y el objeto se elimina.
* **Sin ícono todavía**: muestra el nombre escrito, para poder probar sin arte.

**Conectar a un enemigo**
1. Agregar un nodo hijo *LoopDropper* a la raíz del enemigo.
2. Asignar **Loot Table** y **Drop Scene** (*loot_drop.tscn*).
3. Llamar a *loot.drop(posicion*) al morir.

| **Enemigo** | **Cuándo suelta**                  | **Posición de origen** |
| :---------- | ---------------------------------- | ---------------------- |
| [[Arquero]] | Al terminar la animación de muerte | sprite.global_position |

Para que salgan apenas muere, se mueve la llamada a *_on_died( )* (sin el queue_free( )).
	[!note] Dos detalles de implementación
		* drop( ) usa *call_deferred*, porque puede llamarse desde un callback de física, donde no se pueden agregar áreas de colisión sin error.
		* Los drops se agregan a la **escena del mundo**, igual que las flechas: si colgaran del enemigo desaparecerían con él.

**Parámetros ajustables**

| **Parámetro**              | **Valor actual** | **Dónde se cambia**         | **Qué hace**                       |
| :------------------------- | ---------------- | --------------------------- | ---------------------------------- |
| *chance*                   | (según entrada)  | .tres de la tabla           | Probabilidad de que salga ese item |
| *min_amount*, *max_amount* | (según entrada)  | .tres de la tabla           | Rango de cantidad                  |
| *FLIGHT_TIME*              | 0.45 s           | Constante en *loot_drop.gd* | Duración del vuelo                 |
| *ARC_HEIGHT*               | 28               | Constante en *loot_drop.gd* | Altura máxima del arco             |
| *SCATTER_MIN*              | 18               | Constante en *loot_drop.gd* | Distancia mínima a la que cae      |
| *SCATTER_MAX*              | 44               | Constante en *loot_drop.gd* | Distancia máxima a la que cae      |
| *icon_size*                | 16               | Inspector (*LootDrop*)      | Tamaño en pantalla del ícono       |
| *loot_table*               | (según enemigo)  | Inspector (*LootDropper*)   | Tabla que usa el enemigo           |
| *drop_scene*               | *loot_drop.tscn* | Inspector (*LootDropper*)   | Escena del objeto del suelo        |

**Decisiones**
* El botín es **dato** (Resource), no código: cambiar qué suelta un enemigo es editar un .tres.
* Cada enemigo apunta a **su propia tabla**, lo que permite materiales temáticos por la isla ([[Concepto]]).
* El jugador recoge **pasando por encima**, sin botón.
* Los drops **no escalan** con el nivel de mundo todavía (ver pendiente).

**Problemas conocidos y soluciones**

| **Síntoma**                         | **Causa probable**                                                                    |
| :---------------------------------- | ------------------------------------------------------------------------------------- |
| No sale nada                        | *Loot Table* o *Drop Scene* sin asignar, o chances bajas (tirar varias veces)         |
| Error de colisión al matar al dummy | *Monitoring* activado en *loot_drop.tscn*, o el drop se agregó sin diferir            |
| Salen pero nadie los recoge         | *Mask* sin la capa 2, o el HurtBox del jugador sin *Monitorable* o fuera de la capa 2 |
| Se recogen en el aire               | *Monitoring* encendido en la escena en vez de apagado                                 |
| Se ve solo el texto                 | El item no tiene ícono: es lo esperado                                                |
| Ícono gigante o diminuto            | Ajustar icon_size                                                                     |
| Todos caen en el mismo punto        | Subir *SCATTER_MIN* y *SCATTER_MAX*                                                   |
| Se mueven pero no hacen arco        | Falta la línea de *visual.position.y*, o el nodo *Visual* no existe                   |
| *Invalid cast* en *LootDropper*     | *Drop Scene* no tiene *loot_drop.gd* en la raíz                                       |

**Pendiente**
- [ ] **Escalado con el nivel de mundo**. El concepto dice que los drops mejoran: decidir si suben la cantidad, la chance o los items posibles ([[Escalado de mundo]]).
- [ ] Tablas de botín por isla y por tipo de enemigo.
- [ ] Los objetos desaparecen con el tiempo (hoy quedan hasta recogerse).
- [ ] Efecto de imán al acercarse el jugador.
- [ ] Sonido de recolección.
- [ ] Rareza de los items y efecto visual acorde
- [ ] Qué pasa si el inventario se llena ([[Interfaz de inventario]]).

**Relacionado**
* [[Items]].
* [[Arquero]].
* [[Daño y muerte]].
* [[Tienda]].
* [[Mejoras de armas]].
* [[GameState e inventario]].
