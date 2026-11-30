## Cómo jugar

1. Abrir `juego.nlogo` en NetLogo 6.x (o subirlo a NetLogo Web: *File → Upload*).
2. Elegir un **arquetipo** en el selector `arquetipo` y pulsar **NUEVA PARTIDA (setup)**.
3. Jugar con los botones (los atajos de teclado son opcionales, los botones bastan). **No hay botón `go` en modo continuo:** el juego es por turnos; el botón *Esperar* (procedimiento `go`) pasa un turno.

### Controles

| Botón | Tecla | Acción |
|---|---|---|
| Arriba / Abajo / Izq. / Der. | W / S / A / D | Moverse (si hay un enemigo en la casilla, lo ataca) |
| Atacar | F | Ataca con el arma equipada al enemigo más cercano al alcance |
| Habilidad | R | Habilidad mágica del arquetipo (consume maná) |
| Interactuar | E | Abre cofres, puertas selladas (con llave), habla con el mercader, usa portales |
| Cambiar arma | C | Cambia al siguiente arma que poseas |
| Poción vida / Poción maná | H / M | Usa una poción |
| Esperar | Q | Pasa el turno |
| **< Objeto** / **Objeto >** | Z / X | Recorre **solo los objetos que llevas** en el inventario (el monitor *Objeto elegido del inventario* muestra sus estadísticas, la cantidad y `[E]` si está equipado) |
| **Usar / Equipar** | U | Usa el objeto elegido (consumible) o lo equipa (arma, escudo, armadura, amuleto) |
| **Lista** | | Muestra en el registro todo lo que llevas ([E] = equipado) |
| **< Tienda** / **Tienda >** | | Recorre los objetos que vende el mercader (según el nivel); el monitor *Objeto de la tienda* muestra estadísticas y precio |
| **Comprar** | | Compra el objeto de la tienda elegido (debes estar junto al mercader) |
| **Animación ambiental (ON/OFF)** | N | Botón *forever* opcional: añade movimiento (partículas, lava, agua, antorchas) sin gastar turnos |
| NUEVA PARTIDA (setup) | | Inicia o reinicia la partida |

### Reglas del turno

Cada movimiento, ataque, uso de objeto o espera es **un turno** y después actúan todos los enemigos. Excepciones: abrir tiendas/consultar inventario no consume turno, y el **Cazador** se mueve libre (los enemigos no reaccionan) una de cada tres casillas.

### Cómo se gana y cómo se pierde

- **Se gana** derrotando al **Devoraluz** en el nivel 5: aparece el mensaje de victoria y los cinco sellos quedan restaurados.
- **Se pierde** cuando la vida llega a 0: se detiene la partida y aparece el mensaje de derrota. Se reinicia con `setup`.

## Sistema de combate

- **Armas cuerpo a cuerpo:** alcance corto (1.5 casillas, la espada rúnica 2). 
- **A distancia:** alcance 6–8, requieren línea de visión. **Mágicas:** alcance 5–6, gastan maná por ataque.
- Daño = ataque base del personaje + daño del arma + variación (0–2). Se resta la defensa del enemigo. Los jefes se pueden golpear desde un poco más lejos porque son grandes.
- La defensa del jugador reduce el daño recibido con la fórmula `daño × 10 / (10 + defensa)`.
- **Efectos de arma:** crítico, barrido, aturdir, robo de vida, perforar, daño de área, hielo y vacío.
- **Estados:** veneno, ralentización, debilidad (−30% de daño), antorcha. Se muestran en el monitor *Estado*.
- **Habilidades de arquetipo:** Guardián *Golpe sísmico* (6 maná, daño y aturde a todos los cercanos), Cazador *Disparo certero* (6 maná, gran daño a distancia que ignora 50% de defensa), Arcanista *Nova arcana* (8 maná, daño mágico a todos los visibles a ≤4).
- Las **trampas** hacen daño (4 + 3×nivel) cuando están activas: las rojas están activas, las amarillas se activan en el siguiente turno, las oscuras están inactivas. Algunas son periódicas y otras permanentes. Se pueden desarmar con el *Kit de desarme*.

### Arquetipos

| Arquetipo | Vida | Maná | Ataque | Mágico | Defensa | Equipo inicial | Estilo |
|---|---|---|---|---|---|---|---|
| Guardián | 80 | 12 | 5 | 1 | 3 | Espada oxidada, Escudo de hierro | Tanque cuerpo a cuerpo, mucha vida y defensa |
| Cazador | 58 | 22 | 4 | 2 | 1 | Arco de cazador, Daga de asesino | Movilidad (movimiento libre 1 de cada 3) y ataque a distancia (+3 de daño) |
| Arcanista | 46 | 45 | 2 | 6 | 0 | Báculo arcano, Amuleto protector | Magia: más maná, recupera maná cada turno, +2 daño mágico |

Todos empiezan con 30 de oro, 2 pociones de vida y 2 de maná. Al subir de nivel mejoran vida, maná, ataque, daño mágico y defensa según el arquetipo (Guardián: +12 vida y +1 defensa por nivel; Cazador: +9 vida, +3 maná; Arcanista: +6 maná, +3 daño mágico) y recuperas parte de vida y maná. Estadísticas visibles: vida, maná, daño físico/mágico, defensa, alcance (por arma), experiencia, nivel, oro y pociones.

## Sistema de objetos y equipamiento

Hay 4 ranuras de equipo: **arma, escudo, armadura y amuleto**. Equipar actualiza vida/maná máximos y defensa al instante. Rarezas: **común, raro y épico** (los raros y épicos tienen mejores estadísticas o efectos especiales). Los objetos se ven en el mapa (pociones, armas, armaduras, pergaminos, llaves y monedas, con el color según rareza) y se recogen al pisarlos. Los cofres dan oro y objetos que dependen del nivel actual; el cofre de la sala del tesoro da recompensas mejores.