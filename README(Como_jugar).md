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

| Objeto | Tipo | Rareza | Estadísticas | Efecto especial | Valor (oro) | Aparece desde nivel |
|---|---|---|---|---|---|---|
| Espada oxidada | Cuerpo a cuerpo | común | daño 4, alcance 1.5 | - | 10 | 1 |
| Daga de asesino | Cuerpo a cuerpo | común | daño 5, alcance 1.5 | 25% de golpe crítico (x2) | 25 | 1 |
| Hacha de guerra | Cuerpo a cuerpo | raro | daño 9, alcance 1.5 | golpea a todos los enemigos adyacentes (70%) | 60 | 2 |
| Martillo de guerra | Cuerpo a cuerpo | raro | daño 13, alcance 1.5 | 35% de aturdir 1 turno | 85 | 3 |
| Espada rúnica | Cuerpo a cuerpo | épico | daño 19, alcance 2 | roba 25% del daño como vida | 200 | 4 |
| Arco de cazador | A distancia | común | daño 5, alcance 6 | - | 20 | 1 |
| Ballesta pesada | A distancia | raro | daño 12, alcance 6 | ignora 50% de la defensa | 75 | 2 |
| Arco de precisión | A distancia | épico | daño 16, alcance 8 | 25% de golpe crítico (x2) | 190 | 4 |
| Báculo arcano | Mágica | común | daño 6, alcance 5, coste 2 maná | - | 25 | 1 |
| Grimorio de fuego | Mágica | raro | daño 10, alcance 5, coste 4 maná | daño de área (60%) alrededor del objetivo | 90 | 2 |
| Vara de hielo | Mágica | raro | daño 9, alcance 5, coste 3 maná | 50% de congelar/aturdir 1 turno | 90 | 3 |
| Orbe del vacío | Mágica | épico | daño 18, alcance 6, coste 6 maná | ignora toda la defensa | 220 | 4 |
| Escudo de hierro | Escudo | común | def +3 | - | 20 | 1 |
| Escudo de cripta | Escudo | raro | def +5 | devuelve daño a los atacantes cuerpo a cuerpo | 70 | 2 |
| Égida de obsidiana | Escudo | épico | def +9, vida máx +20 | devuelve daño a los atacantes cuerpo a cuerpo | 180 | 4 |
| Armadura antigua | Armadura | común | def +4, vida máx +10 | - | 35 | 1 |
| Manto encantado | Armadura | raro | def +2, maná máx +20 | +1 maná por turno | 80 | 2 |
| Armadura de la forja | Armadura | épico | def +9, vida máx +30 | reduce 60% el daño de lava | 200 | 3 |
| Amuleto protector | Amuleto | común | def +2, vida máx +10 | - | 30 | 1 |
| Amuleto del sello | Amuleto | raro | def +3, maná máx +15 | +1 maná por turno | 85 | 2 |
| Corazón de obsidiana | Amuleto | épico | def +4, vida máx +25 | +2 vida por turno | 210 | 4 |
| Poción de vida | Consumible | común | cura 35 PV | - | 15 | 1 |
| Poción de maná | Consumible | común | recupera 25 maná | - | 15 | 1 |
| Gran poción de vida | Consumible | raro | cura 80 PV | - | 45 | 3 |
| Antídoto | Consumible | común | - | elimina el veneno | 12 | 1 |
| Bomba explosiva | Consumible | común | daño 22, alcance 5 | explota (radio 1.5) a un enemigo visible | 25 | 1 |
| Pergamino arcano | Consumible | raro | daño 28 | daño mágico a todos los enemigos visibles a <=5 | 55 | 2 |
| Llave de mazmorra | Consumible | común | - | abre puertas selladas (Interactuar) | 30 | 1 |
| Antorcha | Consumible | común | - | +3 de visión durante 40 turnos | 8 | 1 |
| Kit de desarme | Consumible | común | - | desactiva las trampas adyacentes | 20 | 1 |
