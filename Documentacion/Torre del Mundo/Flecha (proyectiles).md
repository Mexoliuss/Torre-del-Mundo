Proyectil disparado por el [[Arquero]]. Sirve como patrón para cualquier proyectil futuro: bolas de fuego, ráfagas de viento, flechas del jugador, etc.

Escena: res://entidades/proyectiles/flecha/flecha.tscn

**Principios**
1. **Quien dispara solo la crea**. La instancia, la ubica y le pasa dirección y daño. Después la flecha vive sola.
2. **Se agrega a la escena del mundo**, no como hija del arquero. Si fuera hija, se movería con él y desaparecería si muere con la flecha en el aire.
3. **Se destruye** al chocar con algo o al cumplirse su tiempo de vida.

**Estructura de la escena**

	Flecha (Node2D)                 ← flecha.gd
	├── Sprite2D                    ← dibujada apuntando a la DERECHA
	└── Hit_box (Area2D)
	    └── CollisionShape2D        ← chica, en la punta

**Configuración de la HitBox**

| **Propiedad** | **Valor**                             |
| :------------ | ------------------------------------- |
| Layer         | 5 (hitbox_enemigo)                    |
| Mask          | 1 (mundo) y 2(hurtbox_jugador)        |
| Monitoring    | **Activado** (detecta desde que nace) |
| Monitorable   | Desactivado                           |
	[!note] Diferencian con el golpe cuerpo a cuerpo. La hitbox del ataque del jugador está apagada y se enciende por cuadros de animación. La de una flecha está **siempre encendida**, porque la flecha existe solo mientras vuela.

**Cómo se usa**

```
var arrow := arrow_scene.instantiate()
get_tree().current_scene.add_child(arrow)   # primero al árbol
arrow.global_position = muzzle.global_position
arrow.setup(direction, damage)               # después la configuración
```
El orden importa: *setup()* necesita que el nodo ya esté en el árbol para acceder a *hitbox*

**Parámetros ajustables**

| **Parámetro**     | **Valor actual**          | **Dónde cambia**                | **Qué hace**                                                 |
| :---------------- | ------------------------- | ------------------------------- | ------------------------------------------------------------ |
| *speed*           | 220                       | Inspector (*flecha.tscn*)       | Velocidad de vuelo en píxeles por segundo.                   |
| *lifetime*        | 3.0                       | Inspector (*flecha.tscn*)       | Segundos antes de desaparecer si no choca con nada.          |
| Daño              | *lo define quién dispara* | *arrow_damage* del [[Arquero]]. | Se asigna en *setup( )*, ya escalado por el nivel del mundo. |
| Layer / Mask      | 5 / 1 y 2                 | Inspector (HitBox)              | Qué detecta y en qué capa vive.                              |
| Forma de colisión | (circulo)                 | Editor2D                        | Tamaño del área de impacto.                                  |
	[!tip] *speed* y *lifetime* juntos definen el  **alcance máximo** de la flecha ( *speed x lifetime*, hoy 660 px). Conviene que sea mayor que el *detection_range* del arquero, apra que las flechas no se apaguen antes de llegar.

**Comportamiento al chocar**
* Con el **jugador**: la *HitBox* entrega el daño a su *HurtBox* y la flecha se destruye.
* Con el **mundo** (paredes): se destruye sin daño.
* Al cumplirse *lifetime*: se destruye.

**Problemas conocidos y soluciones**

| **Síntoma**            | **Causa probable**                                                                                        |
| :--------------------- | --------------------------------------------------------------------------------------------------------- |
| Atraviesa al jugador   | *Monitoring* apagado, máscara sin la capa 2, o el *HurtBox* del jugador sin *Monitorable* o en otra capa. |
| Desaparece al instante | Su *HitBox* está tocando algo de la capa 1 en el punto de aparicion.                                      |
| Sale rotada            | El sprite no está dibujado apuntando a la derecha.                                                        |

**Pendiente**
- [ ] Efecto o sonido de impacto.
- [ ] Variantes elementales (daño y efectos por isla).
- [ ] Reutilizar la escena para proyectiles del jugador (capas como parámetros).
- [ ] Proyectiles que atraviesan o rebotan.

**Relacionado**
* [[Arquero]].
* [[Sistema de Combate]].

