**Torre del Mundo**
*Resumen (pitch)*
RPG 2D de exploración y combate en tiempo real. El protagonista vive en una isla central dominada por una gran torre. Desde allí viaja a cuatro islas elementales a derrotar monstruos y conseguir materiales, los intercambia con aldeanos por equipo mejor y se enfrenta a los pisos de la torre.
Cada piso superado *sube el nivel del mundo*, haciendo más fuertes a los monstruos pero también mejorando sus drops y el equipo disponible.

**Pilares de diseño:**
* **Ciclo claro y repetible:** farmear -> mejorar -> desafiar la torre -> el mundo escala -> volver a farmear.
* **Progreso por decisión del jugador:** pasar de piso es posible, pero la dificultad obliga a volver a farmear.
* **Escalado simple y modular:** el nivel del mundo es el único parámetro que escala el contenido.
* **Contenido temático:** cada isla tiene identidad propia (elemento, enemigos, materiales).

**Género y perspectiva**
* RPG de acción 2D, vista top-down.
* Combate en **tiempo real**.
* exploración por islas con estructura hub + satélites.

**Loop principal**
```mermaid
flowchart LR
    A[Isla central] --> B[Portal a isla elemental]
    B --> C[Farmeo: monstruos y materiales]
    C --> D[Volver a la isla central]
    D --> E[Aldeanos: comprar, mejorar, reforjar]
    E --> F[Torre: piso con 5 oleadas]
    F --> G[Sube el nivel del mundo]
    G --> B
```

1. El jugador sale de la isla central por un portal.
2. Derrota monstruos y recolecta materiales.
3. Vuelve al hub y usa los materiales con los aldeanos.
4. Con mejor equipo, intenta un piso de la torre.
5. Al completarlo, sube el nivel del mundo y todo escala.

**Estructura del mundo**
*Isla central (hub)*
* Zona segura donde se camina libremente.
* Contiene la **torre** y los **aldeanos**.
* En el borde hay **4 portales**, uno por isla elemental.
* Detalles.
