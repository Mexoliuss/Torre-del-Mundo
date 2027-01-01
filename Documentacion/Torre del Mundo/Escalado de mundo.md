El **nivel de mundo** es el único parámetro que escala el contenido del juego (al menos por ahora). Sube en 1 cada vez que el jugador completa un piso de la [[Torre]].

**Qué escala**
* Stats de los monstruos (vida, daño, etc.).
* Calidad de los drops.
* Armas y objetos que se pueden conseguir.

**Fórmula**
	valor_escalado = base x (1 + (nivel_mundo - 1) x ESCALA_POR_NIVEL)
* ESCALA_POR_NIVEL = 0.15 (provisorio, se ajusta al balancear).
* Con nivel 1 el resultado es el valor base.
* Es un escalado **lineal**: cada nivel suma el mismo porcentaje del valor base.

**Ejemplo con vida base 100**

| Nivel de mundo | Multiplicador | Vida |
| :---- | :-----: | ----: |
| 1 | x1.00 | 100 |
| 2 | x1.15 | 115 |
| 3 | x1.30 | 130 |
| 4 | x1.45 | 145 |
| 5 | x1.60 | 160 |
| 6 | x1.75 | 175 |

**Implementación**
* Vive en un único lugar: GameState.scale_stat(base_value). Ver [[GameState e inventario]].
* Todo lo que dependa del nivel del mundo debe llamar a esa función, nunca repetir la fórmula.
* Para cambiar el balance global basta con tocar la constante SCALE_PER_LEVEL.

**Decisiones pendientes**
 - [x] ¿Escalado lineal o con curva?
 - [x] ¿Todos los stats escalan igual o cada uno con su propio factor?
 - [x] ¿Las armas del jugador escalan con la misma fórmula que los monstruos?
 - [ ] Nivel máximo de mundo.
 - [x] ¿La fórmula depende del nivel de mundo solo, o también del piso?

**Relacionado**
* [[Concepto]].
* [[Items]].
* [[Enemigos]].
* [[Progresión por nivel de mundo]].


