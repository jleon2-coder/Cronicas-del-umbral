## Niveles

Cada nivel tiene mapa, paleta, enemigos, peligro ambiental, jefe y recompensa propios. Los mapas se generan con habitaciones y pasillos, con puertas y una **sala del tesoro** cerrada que requiere una **Llave de mazmorra** (aparece en alguna sala del nivel o se compra). La sala 1 es un refugio sin enemigos con cofre y mercader. Hay niebla de guerra: solo ves lo que tu línea de visión alcanza.

### Nivel 1 — Catacumbas del Juramento
Mazmorra medieval abandonada: piedra gris, marrón y negro con tonos rojizos; pilares y cámaras funerarias. **Mecánica especial:** trampas de pinchos, unas siempre activas y otras que se activan periódicamente. Enemigos: esqueletos guerreros, murciélagos cavernarios, ratas de cripta (en grupo) y guardianes óseos. **Jefe:** El Guardián del Osario → primer fragmento.

<img width="825" height="625" alt="img-nivel1" src="https://github.com/user-attachments/assets/2c765cd9-ec71-4b4c-b2b9-cca409f25fb2" />

### Nivel 2 — Jardín Micelar
Caverna oval invadida por hongos y vegetación luminosa: verde oscuro, morado y azul brillante. **Mecánica especial:** zonas de esporas venenosas (veneno progresivo), raíces espinosas que ralentizan y rastros tóxicos de los slimes. Enemigos: slimes tóxicos, arácnidos de raíz, arqueros micelares y gusanos parasitarios. **Jefe:** La Matriarca de las Esporas → segundo fragmento.

<img width="823" height="623" alt="img-nivel2" src="https://github.com/user-attachments/assets/615cac0f-b3c5-4b4f-a644-effd819fe0bf" />

### Nivel 3 — Forja de los Titanes
Instalación industrial subterránea: rojo, naranja, negro y metal; salas grandes. **Mecánica especial:** ríos de lava que cruzan las salas (con un puente central), y chorros de vapor que cambian de estado cada turno. Enemigos: diablillos de brasas, golems de magma, centinelas de hierro y salamandras de fuego. **Jefe:** El Coloso Fundidor → tercer fragmento.

<img width="825" height="622" alt="img-nivel3" src="https://github.com/user-attachments/assets/b1b4ff00-5723-494c-bbdb-a1599edbc360" />

### Nivel 4 — Archivo Sumergido
Biblioteca inundada con estanterías: azul oscuro, turquesa y gris; salas anchas con estanterías. **Mecánica especial:** salas inundadas que ralentizan (te mueves a media velocidad) y corrientes de agua que te arrastran (flechas `>` `<`). Enemigos: escribas ahogados, libros malditos, espectros de tinta (atraviesan paredes) y sanguijuelas abisales. **Jefe:** El Bibliotecario Abismal → cuarto fragmento.

<img width="825" height="622" alt="img-nivel4" src="https://github.com/user-attachments/assets/3f0d0f89-5ff2-4f7b-9465-cbaf44fcadf3" />

### Nivel 5 — El Trono del Vacío
Lo más profundo de El Umbral: salas en forma de rombo de obsidiana, negro, violeta y azul eléctrico. **Mecánica especial:** grietas dimensionales (`@`) que te teletransportan y zonas de corrupción (`%`) que dañan y debilitan. Enemigos: sabuesos de sombra, caballeros del vacío, acólitos corruptos y espectros dimensionales (se teletransportan). **Jefe final:** El Devoraluz, Devorador de Mundos (dos fases) → se completa la historia.

<img width="828" height="623" alt="img-nivel5" src="https://github.com/user-attachments/assets/2ab06b68-174a-461a-b793-36ea25e224fb" />

### Enemigos

| Nivel | Enemigo | Comportamiento | Vida | Daño | Def. | Detección | Alcance | XP | Especial |
|---|---|---|---|---|---|---|---|---|---|
| 1 Catacumbas del Juramento | Esqueleto guerrero | cuerpo a cuerpo | 14 | 4 | 1 | 7 | 1.5 | 8 | - |
| 1 Catacumbas del Juramento | Murciélago cavernario | rápido | 7 | 3 | 0 | 9 | 1.5 | 6 | - |
| 1 Catacumbas del Juramento | Rata de cripta | cuerpo a cuerpo | 5 | 2 | 0 | 6 | 1.5 | 3 | - |
| 1 Catacumbas del Juramento | Guardián óseo | resistente | 30 | 5 | 3 | 5 | 1.5 | 18 | - |
| 2 Jardín Micelar | Slime tóxico | cuerpo a cuerpo | 16 | 4 | 0 | 6 | 1.5 | 12 | deja rastro tóxico y ralentiza |
| 2 Jardín Micelar | Arácnido de raíz | rápido | 11 | 5 | 1 | 9 | 1.5 | 12 | envenena |
| 2 Jardín Micelar | Arquero micelar | a distancia | 12 | 6 | 0 | 9 | 6 | 14 | - |
| 2 Jardín Micelar | Gusano parasitario | cuerpo a cuerpo | 20 | 4 | 1 | 5 | 1.5 | 14 | recupera vida cada turno |
| 3 Forja de los Titanes | Diablillo de brasas | rápido | 14 | 8 | 0 | 9 | 1.5 | 18 | quema (daño por turnos) |
| 3 Forja de los Titanes | Golem de magma | resistente | 50 | 11 | 4 | 5 | 1.5 | 30 | - |
| 3 Forja de los Titanes | Centinela de hierro | cuerpo a cuerpo | 36 | 9 | 6 | 7 | 1.5 | 24 | - |
| 3 Forja de los Titanes | Salamandra de fuego | a distancia | 24 | 10 | 1 | 9 | 5 | 26 | quema (daño por turnos) |
| 4 Archivo Sumergido | Escriba ahogado | cuerpo a cuerpo | 40 | 11 | 3 | 7 | 1.5 | 32 | - |
| 4 Archivo Sumergido | Libro maldito | a distancia | 22 | 11 | 1 | 9 | 5 | 28 | - |
| 4 Archivo Sumergido | Espectro de tinta | atraviesa paredes | 30 | 12 | 2 | 8 | 1.5 | 34 | - |
| 4 Archivo Sumergido | Sanguijuela abisal | cuerpo a cuerpo | 32 | 10 | 2 | 7 | 1.5 | 30 | recupera vida al atacar |
| 5 El Trono del Vacío | Sabueso de sombra | rápido | 38 | 14 | 2 | 10 | 1.5 | 44 | - |
| 5 El Trono del Vacío | Caballero del vacío | resistente | 80 | 17 | 8 | 6 | 1.5 | 60 | - |
| 5 El Trono del Vacío | Acólito corrupto | a distancia | 44 | 16 | 2 | 9 | 6 | 48 | debilita tu daño |
| 5 El Trono del Vacío | Espectro dimensional | atraviesa paredes | 50 | 15 | 3 | 9 | 1.5 | 56 | se teletransporta cerca de ti |

La dificultad aumenta con el nivel: más vida, más daño, nuevos comportamientos (rápidos, a distancia, que atraviesan paredes), más enemigos por sala (+1 desde el nivel 3), trampas más dañinas (4 + 3×nivel) y peligros ambientales más complejos. Los enemigos patrullan su sala hasta detectarte (necesitan línea de visión) y entonces te persiguen o atacan según su tipo. Pueden soltar oro, pociones y equipo.

### Jefes

| Nivel | Jefe | Vida | Daño | Def. | Habilidades | Recompensa al caer |
|---|---|---|---|---|---|---|
| 1 | El Guardián del Osario | 85 | 8 | 3 | Golpe pesado (x1.4 cada 2 turnos) e **invoca esqueletos** cada 4 turnos (3 en furia). | Fragmento del sello, oro, +50% vida/maná y: Hacha de guerra, Escudo de cripta, Gran poción de vida |
| 2 | La Matriarca de las Esporas | 130 | 10 | 3 | Ataque cuerpo a cuerpo, **nubes de esporas venenosas** (cada 3 turnos), **invoca arácnidos** (cada 5) y **se regenera** con sus raíces (cada 4). | Fragmento del sello, oro, +50% vida/maná y: Ballesta pesada, Grimorio de fuego, Manto encantado |
| 3 | El Coloso Fundidor | 210 | 15 | 6 | Golpes pesados y **Golpe contra el suelo** de área, telegrafiado un turno antes (casillas marcadas con `!`). En furia golpea el suelo cada 2 turnos. | Fragmento del sello, oro, +50% vida/maná y: Martillo de guerra, Armadura de la forja, Vara de hielo |
| 4 | El Bibliotecario Abismal | 260 | 17 | 4 | Mantiene la distancia, **proyectiles mágicos**, **ola de agua** (fila o columna telegrafiada que daña y ralentiza) e **invoca libros malditos**. | Fragmento del sello, oro, +50% vida/maná y: Espada rúnica, Arco de precisión, Orbe del vacío, Corazón de obsidiana |
| 5 | El Devoraluz, Devorador de Mundos | 460 | 21 | 7 | **Fase 1:** persecución y energía oscura a distancia. **Fase 2 (<50% de vida):** velocidad doble, más daño, **invoca criaturas** del Vacío y **ataques de área** telegrafiados. | Fragmento del sello, oro, +50% vida/maná y: Ninguna: completar la historia |

Cada jefe aparece en la cámara final de su mazmorra con una barra de vida en el monitor *Jefe*. **El portal permanece sellado hasta derrotarlo**; al caer, obtienes un fragmento del sello y el portal se abre. El progreso (estadísticas, equipo, oro e inventario) se conserva al cambiar de nivel; el mapa y los enemigos se generan de nuevo y recuperas 30% de vida y maná.

