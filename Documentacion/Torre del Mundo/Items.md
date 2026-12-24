Todo objeto del juego (materiales, armas, consumibles) se define como un Resource ItemData. Los datos viven en archivos .tres en res://data/items/, no en el código.

Script: res://data/item_data.gd

**Campos de ItemData**

| Campo        | Tipo         | Descripción                        |
| :----------- | ------------ | ---------------------------------- |
| id           | StringName   | Identificador único, en snake_case |
| display_name | String       | Nombre que ve el jugador           |
| descripcion  | String       | Texto descriptivo                  |
| icon         | Texture2D    | Ícono para inventario e interfaz   |
| type         | enum Type    | MATERIAL, ARMA, CONSUMIBLE         |
| element      | enum Element | NONE, WATER, EARTH, WIND, FIRE     |

**Tipos**
* **Material**: se obtiene de monstruos y se canjea con aldeanos.
* **Arma**: equipable y mejorable. Campos propios pendientes (daño base, nivel de mejora).
* **Consumibles**: de un solo uso. Pendiente de diseñar.

**Elementos**
Cada isla tiene un elemento y sus drops lo heredan:

| Elemento | Isla               |
| :------- | ------------------ |
| Agua     | [[Isla de agua]]   |
| Tierra   | [[Isla de tierra]] |
| Viento   | [[Isla de viento]] |
| Fuego    | [[Isla de fuego]]  |

**Plantilla para un item nuevo**
Copiar esto en una nota por cada item y luego crear el .tres correspondiente.

```
tipo: item
id: nombre_en_snake_case
item_type: material
element: water
origen: [[Isla de Agua]]
tags: [item]
---

# Nombre del item

Descripción breve.

## Obtención
- Dropea de: [[Enemigo]]
- Probabilidad: 

## Uso
- Se canjea con: [[Aldeano]]
- Receta o mejora:
```

**Lista de items**

| Item | Tipo | Elemento | Estado |
| :--- | ---- | -------- | ------ |
|      |      |          |        |
|      |      |          |        |
(vacía por ahora)

**Pendiente**
- [x] Campos específicos de armas (daño base, nivel de mejora, nivel máximo).
- [ ] Rareza.
- [ ] Apilado máximo por item.
- [ ] Valor de trueque.

**Relacionado**
* [[GameState e inventario]].
* [[Escalado de mundo]].
* [[Aldeanos]].

