;; ============================================================
;;  CRÓNICAS DEL UMBRAL: EL CORAZÓN DE LAS CINCO MAZMORRAS
;;  RPG Dungeon Crawler por turnos para NetLogo 6.x / NetLogo Web
;;  Universidad Tecnológica de Pereira - Tecnología en Desarrollo de Software - Unidad III
;;
;;  Widgets de interfaz que este código espera (ver README / guía de interfaz):
;;    chooser  arquetipo : "Guardián" "Cazador" "Arcanista"
;;    monitores que muestran las variables hud-* (incluye hud-sel y hud-tienda)
;;    un widget Output (registro de mensajes)
;; ============================================================

breed [heroes hero]
breed [enemies enemy]
breed [chests chest]
breed [loots loot]
breed [portals portal]
breed [merchants merchant]
breed [fxs fxo]
breed [motes mote]

globals [
  items-db enemy-db boss-db level-db boss-rewards
  level game-over? pl
  rooms n-rooms boss-room-id has-treasure?
  boss-dead? portal-open?
  trap-period trap-on-turns
  p-class p-hp p-maxhp p-mp p-maxmp p-atk p-mag p-def p-xp p-xpnext p-lvl p-gold
  p-poison p-slow p-weak p-torch
  bag equipped seals kills move-count slow-toggle last-dmg
  anim-t sel-inv sel-shop vis-r hero-color
  hud-nivel hud-vida hud-mana hud-pj hud-xp hud-oro hud-arma hud-def
  hud-pociones hud-jefe hud-estado hud-sellos hud-equipo hud-sel hud-tienda
]

;; terr: 0 suelo | 1 pared | 2 puerta | 3 trampa | 4 peligro (ver hz) | 6 pilar/estantería
;;       7 puerta sellada (necesita llave) | 8 puerta abierta
;; hz  : 1 esporas | 2 lava | 4 agua | 5 corriente | 6 grieta dimensional | 7 corrupción
patches-own [
  terr hz seen? vis? trap-phase flow-x flow-y trail dmap room-id corr? warn?
]

enemies-own [
  e-name e-type e-hp e-maxhp e-dmg e-def e-detect e-range e-xp e-drop
  e-special e-speed e-stun e-boss? e-phase e-cd e-mv e-alert? e-bid e-warn e-color e-size
]
chests-own [ c-open? c-rich? ]
loots-own [ l-kind l-id l-qty ]
motes-own [ m-age ]

;; ------------------------------------------------------------
;;  SETUP / GO
;; ------------------------------------------------------------
to setup
  clear-all
  init-tables
  set game-over? false
  set level 1
  set kills 0
  set move-count 0
  set slow-toggle false
  set last-dmg 0
  set anim-t 0
  set sel-inv -1
  set sel-shop 21
  set vis-r 6
  set hero-color 95
  set boss-dead? false
  set portal-open? false
  set n-rooms 0
  set rooms []
  set boss-room-id 0
  set has-treasure? false
  set trap-period 4
  set trap-on-turns 2
  set hud-estado "Normal"
  reset-ticks
  setup-player
  setup-level
end

;; "go" = esperar un turno (botón normal, no es "forever")
to go
  if not playable? [ stop ]
  clear-fx
  log-msg "Esperas un turno y vigilas el entorno..."
  end-player-turn false
end

to-report playable?
  report ifelse-value (is-list? items-db) [ not game-over? ] [ false ]
end

;; ------------------------------------------------------------
;;  REGISTRO DE MENSAJES (widget Output)
;;  Cada mensaje lleva una marca de tipo, se parte en líneas cortas
;;  para que quepa en el widget y va seguido de una línea en blanco.
;;    [!] daño recibido   [>] tus ataques   [+] botín / XP / oro   [i] información
;; ------------------------------------------------------------
to log-msg [txt]
  let lines wrap-text (word (msg-prefix txt) txt) 32 "    "
  foreach lines [ lin -> output-print lin ]
  output-print ""
end

to-report has-text? [txt sub]
  report (position sub txt) != false
end

to-report msg-prefix [txt]
  if (position "===" txt) = 0 [ report "" ]
  if (position "***" txt) = 0 [ report "" ]
  if (position "¡¡" txt) = 0 [ report "" ]
  if has-text? txt " PV" [ report "[!] " ]
  if (position "Golpeas" txt) = 0 [ report "[>] " ]
  if has-text? txt "GOLPE" [ report "[>] " ]
  if has-text? txt "DISPARO" [ report "[>] " ]
  if has-text? txt "NOVA" [ report "[>] " ]
  if has-text? txt "crítico" [ report "[>] " ]
  if has-text? txt "explota" [ report "[>] " ]
  if has-text? txt "XP" [ report "[+] " ]
  if has-text? txt "oro" [ report "[+] " ]
  if has-text? txt "Recoges" [ report "[+] " ]
  if has-text? txt "Encuentras" [ report "[+] " ]
  if has-text? txt "Compras" [ report "[+] " ]
  report "[i] "
end

to-report split-words [s]
  let res []
  let rest-s s
  while [ length rest-s > 0 ] [
    let p position " " rest-s
    ifelse p = false [
      set res lput rest-s res
      set rest-s ""
    ] [
      if p > 0 [ set res lput (substring rest-s 0 p) res ]
      set rest-s substring rest-s (p + 1) (length rest-s)
    ]
  ]
  report res
end

to-report wrap-text [txt width indent]
  let res []
  let cur ""
  foreach split-words txt [ w ->
    ifelse cur = "" [
      set cur w
    ] [
      ifelse (length cur) + 1 + (length w) <= width [
        set cur (word cur " " w)
      ] [
        set res lput cur res
        set cur (word indent w)
      ]
    ]
  ]
  if cur != "" [ set res lput cur res ]
  report res
end

;; ------------------------------------------------------------
;;  PERSONAJE
;; ------------------------------------------------------------
to setup-player
  set p-class arquetipo
  let ci position p-class ["Guardián" "Cazador" "Arcanista"]
  if ci = false [ set ci 0 set p-class "Guardián" ]
  set p-lvl 1
  set p-xp 0
  set p-xpnext 30
  set p-gold 30
  set p-poison 0
  set p-slow 0
  set p-weak 0
  set p-torch 0
  set seals 0
  set p-maxhp item ci [80 58 46]
  set p-maxmp item ci [12 22 45]
  set p-atk item ci [5 4 2]
  set p-mag item ci [1 2 6]
  set p-def item ci [3 1 0]
  set bag n-values (length items-db) [ 0 ]
  set equipped (list -1 -1 -1 -1)
  if ci = 0 [ give-item 0 1 give-item 12 1 ]
  if ci = 1 [ give-item 5 1 give-item 1 1 ]
  if ci = 2 [ give-item 8 1 give-item 18 1 ]
  give-item 21 2
  give-item 22 2
  set p-hp maxhp-now
  set p-mp maxmp-now
  create-heroes 1 [
    set pl self
    set size 1.2
    set hero-color item ci [95 55 118]
    set color hero-color
    set shape item ci ["guardian" "hunter" "mage"]
    set label ""
  ]
end

to-report equip-sum [idx]
  report sum map [ i -> ifelse-value (i < 0) [ 0 ] [ item idx (item i items-db) ] ] (but-first equipped)
end
to-report defense-now
  report p-def + equip-sum 5
end
to-report maxhp-now
  report p-maxhp + equip-sum 6
end
to-report maxmp-now
  report p-maxmp + equip-sum 7
end
to-report weapon-id
  report item 0 equipped
end
to-report has-fx? [nm]
  report member? nm (map [ i -> ifelse-value (i < 0) [ "" ] [ item 8 (item i items-db) ] ] equipped)
end

to clamp-stats
  set p-hp min (list p-hp maxhp-now)
  set p-mp min (list p-mp maxmp-now)
end

to gain-xp [n]
  set p-xp p-xp + n
  while [ p-xp >= p-xpnext ] [
    set p-xp p-xp - p-xpnext
    set p-lvl p-lvl + 1
    set p-xpnext round (p-xpnext * 1.4 + 8)
    let ci position p-class ["Guardián" "Cazador" "Arcanista"]
    set p-maxhp p-maxhp + item ci [12 9 7]
    set p-maxmp p-maxmp + item ci [2 3 6]
    set p-atk p-atk + item ci [2 2 1]
    set p-mag p-mag + item ci [1 1 3]
    if (p-lvl mod 2 = 0) or ci = 0 [ set p-def p-def + 1 ]
    set p-hp min (list maxhp-now (p-hp + round (maxhp-now * 0.4)))
    set p-mp min (list maxmp-now (p-mp + round (maxmp-now * 0.4)))
    log-msg (word "*** ¡Subes al nivel " p-lvl "! Tus estadísticas mejoran. ***")
  ]
end

;; ------------------------------------------------------------
;;  OBJETOS: acceso a la tabla
;; ------------------------------------------------------------
to-report it-name [i]
  report item 0 (item i items-db)
end
to-report it-type [i]
  report item 1 (item i items-db)
end
to-report it-rar [i]
  report item 2 (item i items-db)
end
to-report it-dmg [i]
  report item 3 (item i items-db)
end
to-report it-rng [i]
  report item 4 (item i items-db)
end
to-report it-def [i]
  report item 5 (item i items-db)
end
to-report it-hp [i]
  report item 6 (item i items-db)
end
to-report it-mp [i]
  report item 7 (item i items-db)
end
to-report it-fx [i]
  report item 8 (item i items-db)
end
to-report it-val [i]
  report item 9 (item i items-db)
end
to-report it-min [i]
  report item 10 (item i items-db)
end

to-report item-id [nm]
  let pos position nm (map [ r -> item 0 r ] items-db)
  report ifelse-value (pos = false) [ -1 ] [ pos ]
end

to-report slot-of [id]
  let ty it-type id
  if ty = "shield" [ report 1 ]
  if ty = "body" [ report 2 ]
  if ty = "amulet" [ report 3 ]
  report 0
end

to-report rar-color [r]
  if r = "épico" [ report 125 ]
  if r = "raro" [ report 95 ]
  report 9.9
end

to-report loot-shape [id]
  if id = 27 [ report "key" ]
  let ty it-type id
  if ty = "cons" [ report ifelse-value (it-hp id > 0 or it-mp id > 0) [ "potion" ] [ "scroll" ] ]
  if ty = "shield" or ty = "body" or ty = "amulet" [ report "armor" ]
  report "weapon"
end

;; ------------------------------------------------------------
;;  INVENTARIO
;; ------------------------------------------------------------
to give-item [id qty]
  set bag replace-item id bag ((item id bag) + qty)
  if it-type id != "cons" [
    let slot slot-of id
    if item slot equipped < 0 [ set equipped replace-item slot equipped id ]
  ]
end

to equip-item [id]
  let slot slot-of id
  if item slot equipped = id [ log-msg (word (it-name id) " ya está equipado.") stop ]
  set equipped replace-item slot equipped id
  clamp-stats
  log-msg (word "Equipas: " (it-name id) " [" (it-rar id) "]")
  end-player-turn false
end

;; Botón "Cambiar arma": recorre las armas que posees
to equip-weapon
  if not playable? [ stop ]
  clear-fx
  let owned filter [ i -> (item i bag > 0) and (it-type i != "cons") and (slot-of i = 0) ] (range (length items-db))
  if length owned < 2 [ log-msg "Solo tienes un arma (o ninguna) para equipar." stop ]
  let pos position weapon-id owned
  if pos = false [ set pos -1 ]
  let nxt item ((pos + 1) mod (length owned)) owned
  set equipped replace-item 0 equipped nxt
  log-msg (word "Cambias de arma: " (it-name nxt) " [" (it-rar nxt) "]")
  end-player-turn false
end

;; Botón "Usar / Equipar" (usa el objeto elegido con "< Objeto" / "Objeto >")
to use-selected
  if not playable? [ stop ]
  clear-fx
  let id sel-inv
  if id < 0 [
    log-msg "Tu inventario está vacío."
    stop
  ]
  if item id bag <= 0 [
    log-msg (word "No tienes: " (it-name id))
    stop
  ]
  ifelse it-type id = "cons" [ use-consumable id ] [ equip-item id ]
end

;; ---- selección de objetos: solo se recorre lo que hay en el inventario ----
to-report owned-ids
  report filter [ i -> item i bag > 0 ] (range (length items-db))
end

to-report shop-ids
  report filter [ i -> it-min i <= level ] (range (length items-db))
end

to fix-selection
  let o owned-ids
  ifelse empty? o [
    set sel-inv -1
  ] [
    if not member? sel-inv o [ set sel-inv first o ]
  ]
  let sh shop-ids
  if not member? sel-shop sh [ set sel-shop first sh ]
end

to cycle-inv [dir]
  if not playable? [ stop ]
  fix-selection
  let o owned-ids
  if empty? o [ stop ]
  let pos position sel-inv o
  if pos = false [ set pos 0 ]
  set sel-inv item ((pos + dir + length o) mod (length o)) o
  update-hud
end

to cycle-shop [dir]
  if not playable? [ stop ]
  fix-selection
  let sh shop-ids
  let pos position sel-shop sh
  if pos = false [ set pos 0 ]
  set sel-shop item ((pos + dir + length sh) mod (length sh)) sh
  update-hud
end

to-report item-info [id]
  let ty it-type id
  let s (word (it-name id) " (" (it-rar id) ")")
  if it-dmg id > 0 [ set s (word s " daño " (it-dmg id)) ]
  if it-def id > 0 [ set s (word s " def +" (it-def id)) ]
  if ty != "cons" and it-hp id > 0 [ set s (word s " vida +" (it-hp id)) ]
  if ty = "cons" and it-hp id > 0 [ set s (word s " cura " (it-hp id)) ]
  if ty = "cons" and it-mp id > 0 [ set s (word s " maná +" (it-mp id)) ]
  if ty = "magic" [ set s (word s " coste " (it-mp id) " maná") ]
  if (ty = "body" or ty = "amulet") and it-mp id > 0 [ set s (word s " maná máx +" (it-mp id)) ]
  report s
end

to-report selection-text
  let o owned-ids
  if empty? o [ report "Inventario vacío" ]
  let pos position sel-inv o
  report (word (pos + 1) "/" (length o) " " (item-info sel-inv) " x" (item sel-inv bag) (ifelse-value (member? sel-inv equipped) [ " [E]" ] [ "" ]))
end

to-report shop-text
  let sh shop-ids
  let pos position sel-shop sh
  report (word (pos + 1) "/" (length sh) " " (item-info sel-shop) " - " (it-val sel-shop) " oro")
end

to use-potion [kind]
  if not playable? [ stop ]
  clear-fx
  let id 22
  if kind = "vida" [
    set id 21
    if item 21 bag <= 0 [ set id 23 ]
  ]
  if item id bag <= 0 [ log-msg "No te quedan pociones de ese tipo." stop ]
  use-consumable id
end

to use-consumable [id]
  let fxn it-fx id
  let done? false
  let used? false
  if (not done?) and it-hp id > 0 [
    set done? true
    ifelse p-hp >= maxhp-now [ log-msg "Tu vida ya está completa." ] [
      set p-hp min (list maxhp-now (p-hp + it-hp id))
      log-msg (word "Usas " (it-name id) ": recuperas vida.")
      set used? true
    ]
  ]
  if (not done?) and it-mp id > 0 [
    set done? true
    ifelse p-mp >= maxmp-now [ log-msg "Tu maná ya está completo." ] [
      set p-mp min (list maxmp-now (p-mp + it-mp id))
      log-msg (word "Usas " (it-name id) ": recuperas maná.")
      set used? true
    ]
  ]
  if (not done?) and fxn = "cura" [
    set done? true
    ifelse p-poison > 0 [
      set p-poison 0
      log-msg "El antídoto elimina el veneno."
      set used? true
    ] [ log-msg "No estás envenenado." ]
  ]
  if (not done?) and fxn = "antorcha" [
    set done? true
    set p-torch 40
    log-msg "Enciendes una antorcha: tu visión aumenta durante 40 turnos."
    set used? true
  ]
  if (not done?) and fxn = "desarme" [
    set done? true
    let me [patch-here] of pl
    let trs ([patches in-radius 1.5] of me) with [ terr = 3 ]
    ifelse any? trs [
      ask trs [ set terr 0 ]
      log-msg "Desactivas las trampas cercanas con el kit de desarme."
      set used? true
    ] [ log-msg "No hay trampas a tu alrededor." ]
  ]
  if (not done?) and fxn = "bomba" [
    set done? true
    let cands enemies with [ in-reach? "ranged" 6 ]
    ifelse any? cands [
      let tg min-one-of cands [ distance pl ]
      fx-line ([xcor] of pl) ([ycor] of pl) ([xcor] of tg) ([ycor] of tg) 25
      let victims enemies with [ distance tg <= 1.5 ]
      log-msg "¡La bomba explota!"
      foreach sort victims [ v -> attack-enemy v (it-dmg id + random 4) 0.5 ]
      set used? true
    ] [ log-msg "No hay enemigos visibles a menos de 6 casillas." ]
  ]
  if (not done?) and fxn = "pergamino" [
    set done? true
    let cands enemies with [ in-reach? "magic" 5 ]
    ifelse any? cands [
      log-msg "El pergamino arcano libera una descarga de energía."
      foreach sort cands [ v -> attack-enemy v (it-dmg id + p-mag) 1 ]
      set used? true
    ] [ log-msg "No hay enemigos visibles a menos de 5 casillas." ]
  ]
  if (not done?) and fxn = "llave" [
    set done? true
    log-msg "La llave se usa con 'Interactuar' junto a una puerta sellada."
  ]
  if used? [
    set bag replace-item id bag ((item id bag) - 1)
    end-player-turn false
  ]
end

;; ------------------------------------------------------------
;;  TABLAS DE DATOS
;; ------------------------------------------------------------
to init-tables
  ;; nombre tipo rareza daño alcance defensa vida maná(coste si es arma mágica) efecto valor nivel-mínimo
  set items-db (list
    (list "Espada oxidada" "melee" "común" 4 1.5 0 0 0 "ninguno" 10 1)
    (list "Daga de asesino" "melee" "común" 5 1.5 0 0 0 "critico" 25 1)
    (list "Hacha de guerra" "melee" "raro" 9 1.5 0 0 0 "barrido" 60 2)
    (list "Martillo de guerra" "melee" "raro" 13 1.5 0 0 0 "aturdir" 85 3)
    (list "Espada rúnica" "melee" "épico" 19 2 0 0 0 "robo" 200 4)
    (list "Arco de cazador" "ranged" "común" 5 6 0 0 0 "ninguno" 20 1)
    (list "Ballesta pesada" "ranged" "raro" 12 6 0 0 0 "perforar" 75 2)
    (list "Arco de precisión" "ranged" "épico" 16 8 0 0 0 "critico" 190 4)
    (list "Báculo arcano" "magic" "común" 6 5 0 0 2 "ninguno" 25 1)
    (list "Grimorio de fuego" "magic" "raro" 10 5 0 0 4 "area" 90 2)
    (list "Vara de hielo" "magic" "raro" 9 5 0 0 3 "hielo" 90 3)
    (list "Orbe del vacío" "magic" "épico" 18 6 0 0 6 "vacio" 220 4)
    (list "Escudo de hierro" "shield" "común" 0 0 3 0 0 "ninguno" 20 1)
    (list "Escudo de cripta" "shield" "raro" 0 0 5 0 0 "espinas" 70 2)
    (list "Égida de obsidiana" "shield" "épico" 0 0 9 20 0 "espinas" 180 4)
    (list "Armadura antigua" "body" "común" 0 0 4 10 0 "ninguno" 35 1)
    (list "Manto encantado" "body" "raro" 0 0 2 0 20 "flujo" 80 2)
    (list "Armadura de la forja" "body" "épico" 0 0 9 30 0 "ignifuga" 200 3)
    (list "Amuleto protector" "amulet" "común" 0 0 2 10 0 "ninguno" 30 1)
    (list "Amuleto del sello" "amulet" "raro" 0 0 3 0 15 "flujo" 85 2)
    (list "Corazón de obsidiana" "amulet" "épico" 0 0 4 25 0 "regen" 210 4)
    (list "Poción de vida" "cons" "común" 0 0 0 35 0 "ninguno" 15 1)
    (list "Poción de maná" "cons" "común" 0 0 0 0 25 "ninguno" 15 1)
    (list "Gran poción de vida" "cons" "raro" 0 0 0 80 0 "ninguno" 45 3)
    (list "Antídoto" "cons" "común" 0 0 0 0 0 "cura" 12 1)
    (list "Bomba explosiva" "cons" "común" 22 5 0 0 0 "bomba" 25 1)
    (list "Pergamino arcano" "cons" "raro" 28 0 0 0 0 "pergamino" 55 2)
    (list "Llave de mazmorra" "cons" "común" 0 0 0 0 0 "llave" 30 1)
    (list "Antorcha" "cons" "común" 0 0 0 0 0 "antorcha" 8 1)
    (list "Kit de desarme" "cons" "común" 0 0 0 0 0 "desarme" 20 1)
  )
  ;; nombre tipo vida daño defensa detección alcance xp %drop especial velocidad forma color tamaño
  set enemy-db (list
    (list "Esqueleto guerrero" "melee" 14 4 1 7 1.5 8 25 "ninguno" 1 "skull" 9.9 1)
    (list "Murciélago cavernario" "fast" 7 3 0 9 1.5 6 10 "ninguno" 2 "bat" 114 1)
    (list "Rata de cripta" "melee" 5 2 0 6 1.5 3 15 "ninguno" 1 "beast" 35 0.8)
    (list "Guardián óseo" "tank" 30 5 3 5 1.5 18 45 "ninguno" 0.5 "skull" 5 1.4)
    (list "Slime tóxico" "melee" 16 4 0 6 1.5 12 20 "trail+pegajoso" 1 "slime" 66 1)
    (list "Arácnido de raíz" "fast" 11 5 1 9 1.5 12 15 "veneno" 2 "spider" 53 1)
    (list "Arquero micelar" "ranged" 12 6 0 9 6 14 25 "ninguno" 1 "cultist" 45 1)
    (list "Gusano parasitario" "melee" 20 4 1 5 1.5 14 20 "regen" 1 "worm" 135 1)
    (list "Diablillo de brasas" "fast" 14 8 0 9 1.5 18 15 "quemar" 2 "imp" 15 1)
    (list "Golem de magma" "tank" 50 11 4 5 1.5 30 35 "ninguno" 0.5 "golem" 27 1.4)
    (list "Centinela de hierro" "melee" 36 9 6 7 1.5 24 30 "ninguno" 1 "golem" 6 1.2)
    (list "Salamandra de fuego" "ranged" 24 10 1 9 5 26 30 "quemar" 1 "beast" 17 1)
    (list "Escriba ahogado" "melee" 40 11 3 7 1.5 32 25 "ninguno" 1 "cultist" 85 1.1)
    (list "Libro maldito" "ranged" 22 11 1 9 5 28 30 "ninguno" 1 "book" 115 1)
    (list "Espectro de tinta" "phase" 30 12 2 8 1.5 34 25 "ninguno" 1 "ghost" 104 1)
    (list "Sanguijuela abisal" "melee" 32 10 2 7 1.5 30 25 "robo" 1 "worm" 13 1)
    (list "Sabueso de sombra" "fast" 38 14 2 10 1.5 44 15 "ninguno" 2 "beast" 4 1.1)
    (list "Caballero del vacío" "tank" 80 17 8 6 1.5 60 35 "ninguno" 1 "golem" 115 1.3)
    (list "Acólito corrupto" "ranged" 44 16 2 9 6 48 30 "debilitar" 1 "cultist" 125 1.1)
    (list "Espectro dimensional" "phase" 50 15 3 9 1.5 56 25 "teleport" 1 "ghost" 85 1.1)
  )
  ;; nombre vida daño defensa alcance xp velocidad forma color tamaño
  set boss-db (list
    (list "El Guardián del Osario" 85 8 3 2.5 120 1 "boss-osario" 9.9 3)
    (list "La Matriarca de las Esporas" 130 10 3 2.5 200 0.5 "boss-matriarca" 55 3)
    (list "El Coloso Fundidor" 210 15 6 2.5 320 0.75 "boss-coloso" 25 3)
    (list "El Bibliotecario Abismal" 260 17 4 7 440 1 "boss-biblio" 85 3)
    (list "El Devoraluz, Devorador de Mundos" 460 21 7 6.5 0 1 "boss-devoraluz" 115 3.5)
  )
  ;; objetos que suelta cada jefe (ids de items-db)
  set boss-rewards (list (list 2 13 23) (list 6 9 16) (list 3 17 10) (list 4 7 11 20) (list))
  ;; nombre intro fragmento | suelo(tono,sombraA,sombraB) | pared(tono,A,B) | tonoPuerta | tonoAcento | nombreTrampa periodo turnosActiva formaSalas
  set level-db (list
    (list "Catacumbas del Juramento"
      "Desciendes por la escalera rota hasta las Catacumbas del Juramento. Aquí reposan los caballeros que juraron custodiar El Umbral... y algo los ha despertado. El primer sello está en manos del Guardián del Osario."
      "Fragmento del Juramento" 5 3.4 2.9 35 2.6 2.1 35 15 "pinchos" 4 2 "rect")
    (list "Jardín Micelar"
      "Tras el sello de hueso, el aire se vuelve húmedo y dulce. El Jardín Micelar late con esporas luminosas y raíces hambrientas. La Matriarca de las Esporas guarda el segundo sello."
      "Fragmento de las Esporas" 55 2.7 2.3 115 3.0 2.4 45 65 "raíces espinosas" 5 2 "oval")
    (list "Forja de los Titanes"
      "El calor te golpea el rostro. En la Forja de los Titanes se fabricaron las armas que sellaron al Devoraluz; ahora sus hornos arden por voluntad de algo oscuro. El Coloso Fundidor vigila el tercer sello."
      "Fragmento de la Forja" 5 2.2 1.8 5 4.6 4.0 25 25 "chorros de vapor" 6 2 "rect")
    (list "Archivo Sumergido"
      "Las aguas subterráneas han inundado el Archivo Sumergido, donde se escribió la verdadera historia del Devoraluz. El Bibliotecario Abismal, su archivero, custodia el cuarto sello."
      "Fragmento del Archivo" 105 2.6 2.2 5 3.2 2.6 85 85 "descargas de tinta" 5 2 "rect")
    (list "El Trono del Vacío"
      "Cuatro sellos brillan en tu pecho. Estás en lo más hondo de El Umbral: obsidiana, grietas dimensionales y un silencio que devora la luz. Aquí espera el Devoraluz, Devorador de Mundos."
      "Fragmento del Vacío" 5 1.8 1.3 115 2.8 2.2 125 105 "runas del vacío" 4 2 "diamond")
  )
end

;; ------------------------------------------------------------
;;  NIVELES
;; ------------------------------------------------------------
to setup-level
  set boss-dead? false
  set portal-open? false
  let lvd item (level - 1) level-db
  set trap-period item 12 lvd
  set trap-on-turns item 13 lvd
  clear-fx
  generate-map
  set boss-room-id n-rooms - 1
  place-hazards
  place-traps
  let r0 item 0 rooms
  ask pl [ move-to patch (room-cx r0) (room-cy r0) ]
  spawn-npcs
  spawn-items
  spawn-enemies
  spawn-boss
  place-portal
  spawn-motes
  log-msg (word "=== NIVEL " level ": " (item 0 lvd) " ===")
  log-msg (item 1 lvd)
  refresh-view
  update-hud
  user-message (word
    (ifelse-value (level = 1) [ "Hace siglos, una antigua civilización construyó El Umbral y encerró en sus profundidades al Devoraluz con cinco sellos mágicos. Los sellos se deterioran y sus guardianes han sido corrompidos. Eres el último explorador de la antigua orden: recupera los cinco fragmentos y detén al Devoraluz.\n\n" ] [ "" ])
    "NIVEL " level " - " (item 0 lvd) "\n\n" (item 1 lvd))
end

to next-level
  set level level + 1
  ask (turtle-set enemies chests loots portals merchants fxs motes) [ die ]
  set p-hp min (list maxhp-now (p-hp + round (maxhp-now * 0.3)))
  set p-mp min (list maxmp-now (p-mp + round (maxmp-now * 0.3)))
  set p-poison 0
  set p-slow 0
  set p-weak 0
  setup-level
end

to check-level-completion
  if boss-dead? and not portal-open? [
    set portal-open? true
    ifelse level >= 5 [
      player-victory
    ] [
      ask portals [ set color 85 ]
      log-msg "¡El portal hacia el siguiente nivel se ha abierto! Acércate y usa Interactuar."
    ]
  ]
end

to player-defeat
  if game-over? [ stop ]
  set game-over? true
  set hud-estado "DERROTA"
  update-hud
  log-msg "*** HAS CAÍDO EN LAS PROFUNDIDADES. Pulsa setup para reiniciar. ***"
  user-message "DERROTA\n\nEl último explorador ha caído y el Devoraluz seguirá creciendo en la oscuridad...\n\nPulsa 'setup' para intentarlo de nuevo."
end

to player-victory
  set game-over? true
  set hud-estado "VICTORIA"
  update-hud
  log-msg "*** ¡VICTORIA! Los cinco sellos han sido restaurados. ***"
  user-message "¡VICTORIA!\n\nEl Devoraluz ha sido derrotado y los cinco sellos brillan de nuevo. El Umbral vuelve a dormir y el mundo está a salvo gracias al último explorador de la antigua orden.\n\nPulsa 'setup' para jugar otra vez."
end

;; ------------------------------------------------------------
;;  GENERACIÓN DE MAPA
;; ------------------------------------------------------------
to-report room-cx [r]
  report (item 0 r) + floor ((item 2 r) / 2)
end
to-report room-cy [r]
  report (item 1 r) + floor ((item 3 r) / 2)
end

to-report rooms-overlap? [r x1 y1 w h gap]
  let a item 0 r
  let b item 1 r
  let c item 2 r
  let d item 3 r
  report not ((x1 + w + gap - 1 < a) or (a + c + gap - 1 < x1) or (y1 + h + gap - 1 < b) or (b + d + gap - 1 < y1))
end

to generate-map
  let ok? false
  let attempts 0
  while [ (not ok?) and attempts < 15 ] [
    set attempts attempts + 1
    carve-dungeon
    decorate-rooms
    set ok? (n-rooms >= 6 and map-connected?)
  ]
  add-treasure-room
  mark-doors
end

to carve-dungeon
  ask patches [
    set terr 1
    set hz 0
    set seen? false
    set vis? false
    set trap-phase -1
    set flow-x 0
    set flow-y 0
    set trail 0
    set room-id -1
    set corr? false
    set warn? false
    set dmap 9999
    set pcolor black
    set plabel ""
  ]
  set rooms []
  set has-treasure? false
  let wmin item (level - 1) [4 5 6 7 6]
  let wrng item (level - 1) [5 5 6 6 5]
  let hmin item (level - 1) [4 5 5 5 6]
  let hrng item (level - 1) [4 4 4 3 4]
  let tries 0
  while [ length rooms < 9 and tries < 600 ] [
    set tries tries + 1
    let w wmin + random wrng
    let h hmin + random hrng
    let x1 (min-pxcor + 2) + random (world-width - w - 4)
    let y1 (min-pycor + 2) + random (world-height - h - 4)
    if empty? filter [ r -> rooms-overlap? r x1 y1 w h 1 ] rooms [
      set rooms lput (list x1 y1 w h) rooms
    ]
  ]
  set rooms sort-by [ [a b] -> (item 0 a) < (item 0 b) ] rooms
  set n-rooms length rooms
  let shp item 14 (item (level - 1) level-db)
  foreach (range n-rooms) [ i -> carve-room (item i rooms) i shp ]
  ;; corredores en cadena (garantizan que todo es alcanzable)
  foreach (range (n-rooms - 1)) [ i ->
    let ra item i rooms
    let rb item (i + 1) rooms
    carve-corridor (room-cx ra) (room-cy ra) (room-cx rb) (room-cy rb)
  ]
  ;; corredores extra (atajos y bucles)
  foreach (range (n-rooms - 2)) [ i ->
    if random 100 < 30 [
      let ra item i rooms
      let rb item (i + 2) rooms
      carve-corridor (room-cx ra) (room-cy ra) (room-cx rb) (room-cy rb)
    ]
  ]
end

to carve-room [r idx shp]
  let x1 item 0 r
  let y1 item 1 r
  let w item 2 r
  let h item 3 r
  let cx x1 + (w - 1) / 2
  let cy y1 + (h - 1) / 2
  ask patches with [ pxcor >= x1 and pxcor < x1 + w and pycor >= y1 and pycor < y1 + h ] [
    let inside? true
    if shp = "oval" [
      set inside? ((((pxcor - cx) / (w / 2)) ^ 2) + (((pycor - cy) / (h / 2)) ^ 2)) <= 1.05
    ]
    if shp = "diamond" [
      set inside? (((abs (pxcor - cx)) / (w / 2)) + ((abs (pycor - cy)) / (h / 2))) <= 1.15
    ]
    if inside? [
      set terr 0
      set room-id idx
    ]
  ]
  ask patch (room-cx r) (room-cy r) [
    set terr 0
    set room-id idx
  ]
end

to carve-corridor [ax ay bx by2]
  ifelse random 2 = 0 [
    carve-h ay ax bx
    carve-v bx ay by2
  ] [
    carve-v ax ay by2
    carve-h by2 ax bx
  ]
end

to carve-h [yy xa xb]
  let lo min (list xa xb)
  let hi max (list xa xb)
  foreach (range lo (hi + 1)) [ xx -> carve-cell xx yy ]
end

to carve-v [xx ya yb]
  let lo min (list ya yb)
  let hi max (list ya yb)
  foreach (range lo (hi + 1)) [ yy -> carve-cell xx yy ]
end

to carve-cell [x y]
  ask patch x y [
    if terr = 1 [
      set terr 0
      set corr? true
    ]
  ]
end

to put-pillar [x y rid]
  let p patch x y
  if p != nobody [
    ask p [
      if terr = 0 and room-id = rid [
        if not any? neighbors4 with [ terr = 1 or terr = 2 ] [ set terr 6 ]
      ]
    ]
  ]
end

to decorate-rooms
  foreach (range n-rooms) [ i ->
    let r item i rooms
    let x1 item 0 r
    let y1 item 1 r
    let w item 2 r
    let h item 3 r
    let cx room-cx r
    if i > 1 and i < n-rooms - 1 [
      if level = 1 and w >= 6 and h >= 5 [
        put-pillar (x1 + 1) (y1 + 1) i
        put-pillar (x1 + w - 2) (y1 + 1) i
        put-pillar (x1 + 1) (y1 + h - 2) i
        put-pillar (x1 + w - 2) (y1 + h - 2) i
      ]
      if level = 2 [
        repeat 2 [
          put-pillar (x1 + 1 + random (w - 2)) (y1 + 1 + random (h - 2)) i
        ]
      ]
      if level = 4 and w >= 7 [
        foreach (range 1 (w - 1)) [ k ->
          let xx x1 + k
          if (k mod 3 != 2) and xx != cx [
            put-pillar xx (y1 + 1) i
            put-pillar xx (y1 + h - 2) i
          ]
        ]
      ]
    ]
  ]
end

to-report map-connected?
  let r0 item 0 rooms
  let start patch (room-cx r0) (room-cy r0)
  ask patches [ set dmap 9999 ]
  ask start [ set dmap 0 ]
  let frontier (patch-set start)
  while [ any? frontier ] [
    let nxt no-patches
    ask frontier [
      ask neighbors4 with [ dmap = 9999 and terr != 1 and terr != 6 ] [
        set dmap 0
        set nxt (patch-set nxt self)
      ]
    ]
    set frontier nxt
  ]
  report not any? patches with [ room-id >= 0 and terr = 0 and dmap = 9999 ]
end

;; Sala del tesoro: cerrada con una puerta sellada que requiere Llave de mazmorra
to add-treasure-room
  set has-treasure? false
  let tries 0
  while [ (not has-treasure?) and tries < 80 ] [
    set tries tries + 1
    let w 4 + random 2
    let h 4
    let x1 (min-pxcor + 3) + random (world-width - w - 6)
    let y1 (min-pycor + 3) + random (world-height - h - 6)
    let blocked? any? patches with [ pxcor >= x1 - 2 and pxcor <= x1 + w + 1 and pycor >= y1 - 2 and pycor <= y1 + h + 1 and terr != 1 ]
    if not blocked? [
      set has-treasure? try-attach-treasure x1 y1 w h
    ]
  ]
end

to-report try-attach-treasure [x1 y1 w h]
  let cx x1 + floor (w / 2)
  let cy y1 + floor (h / 2)
  let sides (list (list (x1 - 1) cy -1 0) (list (x1 + w) cy 1 0) (list cx (y1 - 1) 0 -1) (list cx (y1 + h) 0 1))
  let best-len 99
  let best []
  foreach sides [ s ->
    let sx item 0 s
    let sy item 1 s
    let ddx item 2 s
    let ddy item 3 s
    let len 0
    let found? false
    let stuck? false
    while [ (not found?) and (not stuck?) and len < 14 ] [
      let pp patch (sx + ddx * len) (sy + ddy * len)
      ifelse pp = nobody [
        set stuck? true
      ] [
        ifelse [terr] of pp = 1 [
          set len len + 1
        ] [
          ifelse ([terr] of pp = 0) or ([terr] of pp = 2) [ set found? true ] [ set stuck? true ]
        ]
      ]
    ]
    if found? and len >= 1 and len < best-len [
      set best-len len
      set best s
    ]
  ]
  if empty? best [ report false ]
  ask patches with [ pxcor >= x1 and pxcor < x1 + w and pycor >= y1 and pycor < y1 + h ] [
    set terr 0
    set room-id 99
  ]
  let bx item 0 best
  let by1 item 1 best
  let bdx item 2 best
  let bdy item 3 best
  foreach (range best-len) [ k ->
    ask patch (bx + bdx * k) (by1 + bdy * k) [
      ifelse k = 0 [
        set terr 7
      ] [
        set terr 0
        set corr? true
      ]
    ]
  ]
  report true
end

to mark-doors
  ask patches with [ corr? and terr = 0 ] [
    let rn count neighbors4 with [ terr = 0 and room-id >= 0 and (not corr?) ]
    if rn = 1 [ set terr 2 ]
  ]
end

;; ------------------------------------------------------------
;;  PELIGROS AMBIENTALES Y TRAMPAS
;; ------------------------------------------------------------
to place-hazards
  if level = 2 [
    ;; zonas de esporas venenosas
    repeat 6 [
      let rid 2 + random (n-rooms - 3)
      let c one-of patches with [ room-id = rid and terr = 0 ]
      if c != nobody [
        ask ([patches in-radius 2] of c) [
          if room-id >= 0 and terr = 0 [
            set terr 4
            set hz 1
          ]
        ]
      ]
    ]
  ]
  if level = 3 [
    ;; ríos de lava con un puente central
    foreach (range n-rooms) [ i ->
      if i >= 2 and i <= n-rooms - 2 and random 100 < 65 [
        let r item i rooms
        let lx (item 0 r) + 1 + random ((item 2 r) - 2)
        if lx = room-cx r [ set lx lx + 1 ]
        let cy room-cy r
        ask patches with [ room-id = i and pxcor = lx and terr = 0 and pycor != cy ] [
          set terr 4
          set hz 2
        ]
      ]
    ]
  ]
  if level = 4 [
    ;; salas inundadas y corrientes de agua
    foreach (range n-rooms) [ i ->
      if i >= 2 and i <= n-rooms - 2 [
        if random 100 < 60 [
          ask patches with [ room-id = i and terr = 0 and random 100 < 80 ] [
            set terr 4
            set hz 4
          ]
        ]
        if random 100 < 55 [
          let r item i rooms
          let dirx ifelse-value (random 2 = 0) [ 1 ] [ -1 ]
          let cy room-cy r
          ask patches with [ room-id = i and pycor = cy + 1 and terr != 1 and terr != 6 ] [
            set terr 4
            set hz 5
            set flow-x dirx
            set flow-y 0
          ]
        ]
      ]
    ]
  ]
  if level = 5 [
    ;; grietas dimensionales y zonas de corrupción
    repeat 8 [
      let rid 2 + random (n-rooms - 3)
      let c one-of patches with [ room-id = rid and terr = 0 ]
      if c != nobody [ ask c [ set terr 4 set hz 6 ] ]
    ]
    repeat 5 [
      let rid 2 + random (n-rooms - 3)
      let c one-of patches with [ room-id = rid and terr = 0 ]
      if c != nobody [
        ask ([patches in-radius 1.5] of c) [
          if room-id >= 0 and terr = 0 [
            set terr 4
            set hz 7
          ]
        ]
      ]
    ]
  ]
end

to make-trap [p static-ok?]
  ask p [
    set terr 3
    ifelse static-ok? and random 100 < 40 [
      set trap-phase -1
    ] [
      set trap-phase random trap-period
    ]
  ]
end

to place-traps
  let r0 item 0 rooms
  let start patch (room-cx r0) (room-cy r0)
  let cand-corr patches with [ corr? and terr = 0 and room-id = -1 and distance start > 7 ]
  let cand-room patches with [ terr = 0 and room-id >= 2 and room-id < boss-room-id and room-id != 99 ]
  let n 5 + 2 * level + random 3
  repeat n [
    ifelse random 100 < 55 and any? cand-corr [
      let p one-of cand-corr
      make-trap p false
      set cand-corr cand-corr with [ self != p ]
    ] [
      if any? cand-room [
        let p one-of cand-room
        make-trap p true
        set cand-room cand-room with [ self != p ]
      ]
    ]
  ]
end

;; ------------------------------------------------------------
;;  APARICIÓN DE OBJETOS, NPC Y ENEMIGOS
;; ------------------------------------------------------------
to-report free-spot [rid]
  let c patches with [ room-id = rid and terr = 0 and (not any? turtles-here) ]
  let good c with [ (not any? neighbors4 with [ terr = 2 or terr = 7 or terr = 1 ]) ]
  if any? good [ report one-of good ]
  report one-of c
end

to spawn-npcs
  let p free-spot 1
  if p != nobody [
    create-merchants 1 [
      move-to p
      set shape "merchant"
      set size 1.1
      set color 45
    ]
  ]
end

to place-chest [rid rich?]
  let p free-spot rid
  if p != nobody [
    create-chests 1 [
      move-to p
      set shape "chest"
      set size 1
      set color 35
      set c-open? false
      set c-rich? rich?
    ]
  ]
end

to-report random-item-id [lv rich?]
  let epic item (lv - 1) [0 5 12 22 32]
  let rare item (lv - 1) [15 30 38 42 42]
  let r (random 100) - (ifelse-value rich? [ 25 ] [ 0 ])
  let rar "común"
  if r < epic + rare [ set rar "raro" ]
  if r < epic [ set rar "épico" ]
  let want-cons? (random 100 < (ifelse-value rich? [ 15 ] [ 40 ]))
  let pool filter [ i -> (i != 27) and (it-rar i = rar) and (it-min i <= lv) and ((it-type i = "cons") = want-cons?) ] (range (length items-db))
  if empty? pool [
    set pool filter [ i -> (i != 27) and (it-rar i = "común") and (it-min i <= lv) and ((it-type i = "cons") = want-cons?) ] (range (length items-db))
  ]
  if empty? pool [ report 21 ]
  report one-of pool
end

to spawn-loot [p kind id qty]
  create-loots 1 [
    move-to p
    set l-kind kind
    set l-id id
    set l-qty qty
    set size 0.8
    ifelse kind = "gold" [
      set shape "coin"
      set color 45
    ] [
      set shape loot-shape id
      set color rar-color (it-rar id)
    ]
  ]
end

to spawn-items
  ;; cofres normales (el de la sala 1 siempre existe)
  foreach (range n-rooms) [ i ->
    if i >= 1 and i <= n-rooms - 2 [
      if i = 1 or random 100 < 40 [ place-chest i false ]
    ]
  ]
  ;; tesoro y llave
  if has-treasure? [
    place-chest 99 true
    place-chest 99 true
    let kr 2 + random (n-rooms - 3)
    let kp free-spot kr
    if kp != nobody [ spawn-loot kp "item" 27 1 ]
  ]
  ;; objetos y oro sueltos
  repeat 3 + level [
    let rid 1 + random (n-rooms - 2)
    let p free-spot rid
    if p != nobody [
      ifelse random 100 < 50 [
        spawn-loot p "gold" 0 (3 + random (6 + 4 * level))
      ] [
        spawn-loot p "item" (random-item-id level false) 1
      ]
    ]
  ]
end

to init-enemy [id]
  let r item id enemy-db
  set e-name item 0 r
  set e-type item 1 r
  set e-maxhp item 2 r
  set e-hp e-maxhp
  set e-dmg item 3 r
  set e-def item 4 r
  set e-detect item 5 r
  set e-range item 6 r
  set e-xp item 7 r
  set e-drop item 8 r
  set e-special item 9 r
  set e-speed item 10 r
  set e-stun 0
  set e-boss? false
  set e-phase 1
  set e-cd 0
  set e-mv 0
  set e-alert? false
  set e-bid -1
  set e-warn no-patches
  set shape item 11 r
  set color item 12 r
  set size item 13 r
  set e-color color
  set e-size size
  set label ""
  set label-color 9.9
end

to init-boss [bid]
  let r item bid boss-db
  set e-name item 0 r
  set e-type "boss"
  set e-maxhp item 1 r
  set e-hp e-maxhp
  set e-dmg item 2 r
  set e-def item 3 r
  set e-detect 10
  set e-range item 4 r
  set e-xp item 5 r
  set e-drop 0
  set e-special "boss"
  set e-speed item 6 r
  set e-stun 0
  set e-boss? true
  set e-phase 1
  set e-cd 0
  set e-mv 0
  set e-alert? false
  set e-bid bid
  set e-warn no-patches
  set shape item 7 r
  set color item 8 r
  set size item 9 r
  set e-color color
  set e-size size
  set label ""
end

to spawn-one-enemy [rid base]
  let r random 100
  let k ifelse-value (r < 32) [ 0 ] [ ifelse-value (r < 58) [ 1 ] [ ifelse-value (r < 82) [ 2 ] [ 3 ] ] ]
  let id base + k
  let grp ifelse-value ((item 0 (item id enemy-db)) = "Rata de cripta") [ 3 ] [ 1 ]
  let c patches with [ room-id = rid and terr = 0 and (not any? turtles-here) ]
  repeat grp [
    if any? c [
      let p one-of c
      set c c with [ self != p ]
      create-enemies 1 [
        init-enemy id
        move-to p
      ]
    ]
  ]
end

to spawn-enemies
  let base (level - 1) * 4
  foreach (range n-rooms) [ i ->
    if i >= 2 and i <= n-rooms - 2 [
      let area count patches with [ room-id = i and terr = 0 ]
      let cnt 1 + random 2 + (ifelse-value (level >= 3) [ 1 ] [ 0 ]) + (ifelse-value (area > 36) [ 1 ] [ 0 ])
      repeat cnt [ spawn-one-enemy i base ]
    ]
  ]
  ;; guardián reforzado en la sala previa al jefe
  let pre n-rooms - 2
  let pc one-of patches with [ room-id = pre and terr = 0 and (not any? turtles-here) ]
  if pc != nobody [
    create-enemies 1 [
      init-enemy (base + 3)
      move-to pc
    ]
  ]
  ;; guardián de la sala del tesoro
  if has-treasure? [
    let tc one-of patches with [ room-id = 99 and terr = 0 and (not any? turtles-here) ]
    if tc != nobody [
      create-enemies 1 [
        init-enemy (base + 3)
        move-to tc
      ]
    ]
  ]
end

to spawn-boss
  let r item (n-rooms - 1) rooms
  create-enemies 1 [
    init-boss (level - 1)
    move-to patch (room-cx r) (room-cy r)
  ]
end

to place-portal
  if level >= 5 [ stop ]
  let r item (n-rooms - 1) rooms
  let cx room-cx r
  let cy room-cy r
  let cand patches with [ room-id = n-rooms - 1 and terr = 0 and (not any? turtles-here) and distancexy cx cy >= 3 ]
  if not any? cand [
    set cand patches with [ room-id = n-rooms - 1 and terr = 0 and (not any? turtles-here) ]
  ]
  let p max-one-of cand [ distancexy cx cy ]
  if p != nobody [
    create-portals 1 [
      move-to p
      set shape "portal"
      set size 1.4
      set color 5
    ]
  ]
end

;; ------------------------------------------------------------
;;  CLASIFICACIÓN DE CASILLAS
;; ------------------------------------------------------------
to-report walkable?
  report terr = 0 or terr = 2 or terr = 3 or terr = 4 or terr = 8
end

to-report blocks?
  report terr = 1 or terr = 6 or terr = 7
end

to-report occupied?
  report any? turtles-here with [ breed = enemies or breed = heroes or breed = chests or breed = merchants or breed = portals ]
end

to-report player-free?
  report walkable? and (not any? turtles-here with [ breed = enemies or breed = chests or breed = merchants ])
end

to-report enemy-ok?
  report terr = 0 or terr = 2 or terr = 8 or terr = 3 or (terr = 4 and (hz = 1 or hz = 4 or hz = 5))
end

to-report enemy-free?
  report enemy-ok? and (not occupied?)
end

to-report trap-active?
  if trap-phase < 0 [ report true ]
  report ((ticks + trap-phase) mod trap-period) < trap-on-turns
end

to-report trap-soon?
  if trap-phase < 0 [ report false ]
  report (((ticks + 1 + trap-phase) mod trap-period) < trap-on-turns) and (not trap-active?)
end

to-report flow-arrow
  if flow-x > 0 [ report ">" ]
  if flow-x < 0 [ report "<" ]
  if flow-y > 0 [ report "^" ]
  report "v"
end

;; Línea de visión entre dos casillas
to-report los? [x1 y1 x2 y2]
  let ddx x2 - x1
  let ddy y2 - y1
  let n max (list (abs ddx) (abs ddy))
  if n <= 1 [ report true ]
  let ok? true
  let i 1
  while [ ok? and i < n ] [
    let pp patch (round (x1 + ddx * i / n)) (round (y1 + ddy * i / n))
    if pp = nobody [ set ok? false ]
    if pp != nobody [
      if [blocks?] of pp [ set ok? false ]
    ]
    set i i + 1
  ]
  report ok?
end

;; ------------------------------------------------------------
;;  VISIÓN (niebla de guerra) Y PINTADO
;; ------------------------------------------------------------
to update-vision
  ask patches with [ vis? ] [ set vis? false ]
  let r 6 + (ifelse-value (p-torch > 0) [ 3 ] [ 0 ])
  set vis-r r
  let me [patch-here] of pl
  let px0 [pxcor] of me
  let py0 [pycor] of me
  let cand ([patches in-radius r] of me) with [ los? px0 py0 pxcor pycor ]
  ask cand [
    set vis? true
    set seen? true
  ]
  ask me [
    set vis? true
    set seen? true
  ]
end

to paint-patch
  if not (vis? or seen?) [
    set pcolor black
    set plabel ""
    stop
  ]
  let lvd item (level - 1) level-db
  let chk (pxcor + pycor) mod 2
  let h item 3 lvd
  let s ifelse-value (chk = 0) [ item 4 lvd ] [ item 5 lvd ]
  let lab ""
  let lc 9.9
  let lit? false
  let wave sin (anim-t * 20 + pxcor * 47 + pycor * 31)
  let tpar (anim-t + pxcor + pycor) mod 4
  ;; ---- profundidad: borde iluminado en paredes y sombra bajo ellas ----
  if terr = 1 [
    set h item 6 lvd
    set s ifelse-value (chk = 0) [ item 7 lvd ] [ item 8 lvd ]
    let sp patch-at 0 -1
    if sp != nobody [
      if [walkable?] of sp [
        set s s + 0.9
        ;; antorchas en las paredes de las Catacumbas y de la Forja
        if (level = 1 or level = 3) and (((pxcor * 5 + pycor * 7 + 400) mod 13) = 0) [
          set s s + 1.2
          set lab "i"
          set lc ifelse-value (((anim-t + pxcor) mod 2) = 0) [ 25 ] [ 45 ]
          set lit? true
        ]
      ]
    ]
  ]
  if terr = 0 or terr = 2 or terr = 3 or terr = 4 or terr = 8 [
    let np patch-at 0 1
    if np != nobody [
      if [terr] of np = 1 [ set s s - 0.7 ]
    ]
  ]
  if terr = 6 [
    set h item 6 lvd
    set s 5.4
    set lab "#"
    set lc 2
  ]
  if terr = 2 [
    set h item 9 lvd
    set s 4.6
    set lab "+"
  ]
  if terr = 7 [
    set h 45
    set s 5.2
    set lab "L"
    set lc 0
    set lit? true
  ]
  if terr = 8 [
    set h item 9 lvd
    set s 3.6
    set lab "'"
  ]
  if terr = 0 [
    ;; decoración propia de cada mazmorra
    let k (pxcor * 7 + pycor * 13 + 200) mod 17
    if k = 0 [
      if level = 1 [ set lab "x" set lc 5 ]
      if level = 2 [
        set h 85
        set s 4.2 + 0.6 * wave
        set lab "."
        set lit? true
      ]
      if level = 3 [ set lab "-" set lc 15 ]
      if level = 4 [ set lab "=" set lc 7 ]
      if level = 5 [ set lab "." set lc 115 ]
    ]
  ]
  if terr = 3 [
    ifelse level = 3 [
      ifelse trap-active? [
        set h 5
        set s 8.2
        set lab "~"
        set lc 5
        set lit? true
      ] [
        ifelse trap-soon? [
          set h 45
          set s 6
          set lab "~"
          set lc 0
          set lit? true
        ] [
          set h 5
          set s 2.4
          set lab "o"
          set lc 3
        ]
      ]
    ] [
      ifelse trap-active? [
        set h 15
        set s 6.5
        set lab "^"
        set lit? true
      ] [
        ifelse trap-soon? [
          set h 45
          set s 6
          set lab "^"
          set lc 0
          set lit? true
        ] [
          set h item 10 lvd
          set s 2.6
          set lab "."
          set lc 5
        ]
      ]
    ]
  ]
  ;; ---- peligros animados ----
  if terr = 4 and hz = 1 [
    set h 65
    set s (ifelse-value (chk = 0) [ 3.6 ] [ 4.1 ]) + 0.3 * wave
    set lab ifelse-value (tpar < 2) [ "*" ] [ "." ]
  ]
  if terr = 4 and hz = 2 [
    set h 25
    set s (ifelse-value (chk = 0) [ 5.6 ] [ 6.4 ]) + 0.7 * wave
    set lab ifelse-value (tpar < 2) [ "~" ] [ "-" ]
    set lc 15
    set lit? true
  ]
  if terr = 4 and hz = 4 [
    set h 95
    set s (ifelse-value (chk = 0) [ 3.8 ] [ 4.4 ]) + 0.35 * wave
    set lab ifelse-value (tpar < 2) [ "~" ] [ "-" ]
  ]
  if terr = 4 and hz = 5 [
    set h 85
    set s 4.4 + 0.3 * wave
    set lab flow-arrow
  ]
  if terr = 4 and hz = 6 [
    set h ifelse-value (tpar < 2) [ 105 ] [ 125 ]
    set s ifelse-value (chk = 0) [ 6.2 ] [ 5.2 ]
    set lab "@"
    set lit? true
  ]
  if terr = 4 and hz = 7 [
    set h 15
    set s 2.8 + 0.5 * wave
    set lab "%"
    set lc 125
  ]
  if trail > 0 [
    set h 65
    set s 4.6
    set lab "o"
    set lc 9.9
    set lit? true
  ]
  if warn? [
    set h 15
    set s 6
    set lab "!"
    set lc 9.9
    set lit? true
  ]
  ifelse vis? [
    ;; iluminación: más brillo cerca del héroe, oscuridad hacia el borde de la visión
    let dd distance pl
    let lf 1 - 0.5 * ((dd / (vis-r + 1)) ^ 2)
    if lit? [ set lf max (list lf 0.95) ]
    set lf lf * (1 + 0.035 * sin (anim-t * 50))
    set pcolor scale-color h (s * lf) 0 10
    set plabel lab
    set plabel-color lc
  ] [
    set pcolor scale-color h (s * 0.45) 0 10
    set plabel ""
  ]
end

;; ------------------------------------------------------------
;;  ANIMACIÓN Y EFECTOS AMBIENTALES
;; ------------------------------------------------------------
to spawn-motes
  ask motes [ die ]
  let cols item (level - 1) [ [6 9.5] [85 65] [25 45] [95 9.5] [115 125] ]
  let floors patches with [ terr = 0 ]
  create-motes 24 [
    set shape "dot"
    set size 0.18 + random-float 0.2
    set m-age random 40
    move-to one-of floors
    set heading random 360
    set color item 0 cols
    set label ""
  ]
end

to animate-motes
  let cols item (level - 1) [ [6 9.5] [85 65] [25 45] [95 9.5] [115 125] ]
  ask motes [
    set m-age m-age + 1
    ifelse (level = 3 or level = 4) [
      set heading (random 41) - 20
    ] [
      set heading heading + (random 61) - 30
    ]
    let stp 0.1 + random-float 0.12
    ifelse can-move? stp [
      fd stp
    ] [
      set m-age 99
    ]
    if m-age > 40 [
      move-to one-of patches with [ terr = 0 ]
      set m-age 0
    ]
    set color item (m-age mod 2) cols
    set hidden? not ([vis?] of patch-here)
  ]
end

to animate-entities
  ask enemies [
    let amp ifelse-value e-boss? [ 0.04 ] [ 0.07 ]
    set size e-size * (1 + amp * sin (anim-t * 30 + who * 57))
  ]
  ask heroes [ set size 1.2 + 0.05 * sin (anim-t * 25) ]
  ask loots [ set size 0.8 + 0.1 * sin (anim-t * 35 + who * 41) ]
  ask portals [
    ifelse portal-open? [
      set size 1.4 + 0.15 * sin (anim-t * 30)
      set color scale-color 85 (5 + 2.2 * sin (anim-t * 20)) 0 10
    ] [
      set size 1.4
    ]
  ]
end

;; Botón "Animación" (forever): mueve partículas, lava, agua, antorchas, etc. sin gastar turnos
to animate-ambient
  if not playable? [ stop ]
  set anim-t anim-t + 1
  animate-motes
  animate-entities
  ask patches with [ vis? ] [ paint-patch ]
end

to refresh-view
  update-vision
  set anim-t anim-t + 1
  ask patches [ paint-patch ]
  ask enemies [
    set hidden? not ([vis?] of patch-here)
    set label ifelse-value e-boss? [ "" ] [ e-hp ]
    set label-color 9.9
  ]
  ask (turtle-set loots chests portals merchants) [
    set hidden? not ([seen?] of patch-here)
  ]
  ask heroes [ set hidden? false ]
  animate-motes
  animate-entities
end

;; ------------------------------------------------------------
;;  EFECTOS VISUALES
;; ------------------------------------------------------------
to clear-fx
  ask fxs [ die ]
  ask enemies [ set color e-color ]
  ask pl [ set color hero-color ]
end

to fx-text [t txt col]
  ask t [
    hatch-fxs 1 [
      set shape "spark"
      set color col
      set size 1.1
      set label txt
      set label-color 9.9
      set hidden? false
    ]
  ]
end

to fx-line [x1 y1 x2 y2 c]
  let ddx x2 - x1
  let ddy y2 - y1
  let n max (list 1 (ceiling (sqrt (ddx * ddx + ddy * ddy))))
  ask pl [
    foreach (range 1 n) [ i ->
      hatch-fxs 1 [
        setxy (x1 + ddx * i / n) (y1 + ddy * i / n)
        set shape "dot"
        set color c
        set size 0.5
        set label ""
        set hidden? false
      ]
    ]
  ]
end

;; ------------------------------------------------------------
;;  FLUJO DE TURNOS
;; ------------------------------------------------------------
to finish-turn
  refresh-view
  update-hud
end

to end-player-turn [free?]
  if game-over? [ finish-turn stop ]
  reap-dead
  apply-tile-effects
  if game-over? [ finish-turn stop ]
  if not free? [
    status-tick
    if game-over? [ finish-turn stop ]
    enemy-turn
    if game-over? [ finish-turn stop ]
    reap-dead
    tick
    world-turn
  ]
  finish-turn
  check-level-completion
end

to status-tick
  if p-poison > 0 [
    let d 2 + floor (level / 2)
    set p-poison p-poison - 1
    damage-player-flat d "Veneno"
  ]
end

to world-turn
  ask patches with [ trail > 0 ] [ set trail trail - 1 ]
  if p-torch > 0 [ set p-torch p-torch - 1 ]
  if p-slow > 0 [ set p-slow p-slow - 1 ]
  if p-weak > 0 [ set p-weak p-weak - 1 ]
  let gain 0
  if ticks mod 3 = 0 [ set gain gain + 1 ]
  if p-class = "Arcanista" [ set gain gain + 1 ]
  if has-fx? "flujo" [ set gain gain + 1 ]
  set p-mp min (list maxmp-now (p-mp + gain))
  if has-fx? "regen" [ set p-hp min (list maxhp-now (p-hp + 2)) ]
  push-by-current
end

to push-by-current
  let p [patch-here] of pl
  if ([terr] of p = 4) and ([hz] of p = 5) [
    let t [patch-at flow-x flow-y] of p
    if t != nobody [
      if [player-free?] of t [
        ask pl [ move-to t ]
        log-msg "La corriente te arrastra."
      ]
    ]
  ]
end

;; ------------------------------------------------------------
;;  EFECTOS DEL TERRENO SOBRE EL JUGADOR
;; ------------------------------------------------------------
to apply-tile-effects
  let p [patch-here] of pl
  let t [terr] of p
  if t = 3 [
    if [trap-active?] of p [ activate-trap ]
  ]
  if game-over? [ stop ]
  if t = 4 [ hazard-hit ([hz] of p) ]
  if game-over? [ stop ]
  if ([trail] of p) > 0 [
    set p-poison max (list p-poison 3)
    log-msg "¡Un rastro tóxico te envenena!"
  ]
end

to activate-trap
  let dmg 4 + 3 * level
  damage-player-flat dmg (word "Trampa (" (item 11 (item (level - 1) level-db)) ")")
  if game-over? [ stop ]
  if level = 2 [ set p-slow max (list p-slow 2) ]
  if level = 3 [ set p-poison max (list p-poison 3) ]
  if level = 4 [ set p-weak max (list p-weak 3) ]
  if level = 5 [ set p-mp max (list 0 (p-mp - 8)) ]
end

to hazard-hit [h]
  if h = 1 [
    set p-poison max (list p-poison 4)
    log-msg "Las esporas te envenenan."
  ]
  if h = 2 [
    let d 6 + 2 * level
    if has-fx? "ignifuga" [ set d round (d * 0.4) ]
    damage-player-flat d "Lava"
  ]
  if h = 4 or h = 5 [ set p-slow max (list p-slow 2) ]
  if h = 6 [ rift-teleport ]
  if h = 7 [
    damage-player-flat (3 + level) "Corrupción"
    set p-weak max (list p-weak 3)
  ]
end

to rift-teleport
  let here [patch-here] of pl
  let c patches with [ terr = 0 and room-id >= 0 and room-id != 99 and room-id != boss-room-id and (not occupied?) and distance here >= 5 ]
  if any? c [
    ask pl [ move-to one-of c ]
    log-msg "Una grieta dimensional te arrastra a otro punto de El Umbral."
    damage-player-flat 4 "Grieta dimensional"
  ]
end

to damage-player-flat [amt src]
  set p-hp p-hp - amt
  ask pl [ set color 15 ]
  fx-text pl amt 15
  log-msg (word src ": -" amt " PV")
  if p-hp <= 0 [
    set p-hp 0
    player-defeat
  ]
end

to hit-player [raw src]
  let dmg max (list 1 round (raw * 10 / (10 + defense-now)))
  if p-class = "Guardián" [ set dmg max (list 1 (dmg - 1)) ]
  damage-player-flat dmg src
end

;; ------------------------------------------------------------
;;  MOVIMIENTO E INTERACCIÓN DEL JUGADOR
;; ------------------------------------------------------------
to move-player [ddx ddy]
  if not playable? [ stop ]
  clear-fx
  let t [patch-at ddx ddy] of pl
  if t = nobody [ stop ]
  let foe one-of enemies-on t
  if foe != nobody [
    player-attack
    stop
  ]
  if [terr] of t = 7 [
    log-msg "Puerta sellada: acércate y usa Interactuar con una Llave de mazmorra."
    stop
  ]
  if not [player-free?] of t [
    log-msg "No puedes avanzar por ahí."
    stop
  ]
  if p-slow > 0 [
    set slow-toggle not slow-toggle
    if slow-toggle [
      log-msg "Avanzas con dificultad..."
      end-player-turn false
      stop
    ]
  ]
  ask pl [ move-to t ]
  set move-count move-count + 1
  pickup-item
  end-player-turn ((p-class = "Cazador") and (move-count mod 3 = 0))
end

to pickup-item
  let p [patch-here] of pl
  foreach sort (loots-on p) [ loot-it ->
    ifelse [l-kind] of loot-it = "gold" [
      set p-gold p-gold + [l-qty] of loot-it
      log-msg (word "Recoges " ([l-qty] of loot-it) " de oro.")
    ] [
      let id [l-id] of loot-it
      give-item id ([l-qty] of loot-it)
      log-msg (word "Recoges: " (it-name id) " [" (it-rar id) "]")
    ]
    ask loot-it [ die ]
  ]
end

to interact
  if not playable? [ stop ]
  clear-fx
  let me [patch-here] of pl
  let near (patch-set me ([neighbors] of me))
  let po one-of portals-on near
  if po != nobody [
    ifelse boss-dead? and portal-open? [
      log-msg "Cruzas el portal hacia las profundidades..."
      next-level
    ] [
      log-msg "El portal está sellado: derrota al jefe de este nivel para activarlo."
    ]
    stop
  ]
  let ch one-of (chests-on near) with [ not c-open? ]
  if ch != nobody [
    open-chest ch
    stop
  ]
  let dr one-of (([neighbors4] of me) with [ terr = 7 ])
  if dr != nobody [
    open-door dr
    stop
  ]
  let mc one-of merchants-on near
  if mc != nobody [
    show-shop
    stop
  ]
  log-msg "No hay nada con qué interactuar aquí."
end

to open-chest [c]
  ask c [
    set c-open? true
    set shape "chest-open"
  ]
  let rich? [c-rich?] of c
  let gold (6 + random (10 + 6 * level)) * (ifelse-value rich? [ 2 ] [ 1 ])
  set p-gold p-gold + gold
  log-msg (word "Abres el cofre: +" gold " de oro.")
  let n 1 + (ifelse-value rich? [ 1 + random 2 ] [ random 2 ])
  repeat n [
    let id random-item-id level rich?
    give-item id 1
    log-msg (word "Encuentras: " (it-name id) " [" (it-rar id) "]")
  ]
  end-player-turn false
end

to open-door [dr]
  if item 27 bag <= 0 [
    log-msg "La puerta está sellada. Necesitas una Llave de mazmorra."
    stop
  ]
  set bag replace-item 27 bag ((item 27 bag) - 1)
  ask dr [ set terr 8 ]
  log-msg "Usas la llave: la puerta sellada se abre. ¡La cámara del tesoro te espera!"
  end-player-turn false
end

to show-shop
  log-msg "--- MERCADER --- (elige con '< Tienda' / 'Tienda >' y pulsa Comprar)"
  log-msg (word "Tu oro: " p-gold)
  foreach (range (length items-db)) [ i ->
    if it-min i <= level [
      log-msg (word (it-name i) " [" (it-rar i) "] - " (it-val i) " oro")
    ]
  ]
end

to buy-selected
  if not playable? [ stop ]
  fix-selection
  let id sel-shop
  let me [patch-here] of pl
  let near (patch-set me ([neighbors] of me))
  if not any? merchants-on near [
    log-msg "Debes estar junto al mercader para comprar."
    stop
  ]
  if it-min id > level [
    log-msg "El mercader aún no tiene ese objeto."
    stop
  ]
  if p-gold < it-val id [
    log-msg (word "Oro insuficiente: cuesta " (it-val id) ".")
    stop
  ]
  set p-gold p-gold - it-val id
  give-item id 1
  log-msg (word "Compras: " (it-name id) " por " (it-val id) " de oro.")
  update-hud
end

to show-inventory
  if not playable? [ stop ]
  log-msg "--- INVENTARIO ([E] = equipado) ---"
  foreach (range (length items-db)) [ i ->
    if item i bag > 0 [
      log-msg (word (ifelse-value (member? i equipped) [ "[E] " ] [ "    " ]) (it-name i) " x" (item i bag) " (" (it-rar i) ")")
    ]
  ]
  log-msg (word "Oro: " p-gold)
end

;; ------------------------------------------------------------
;;  COMBATE DEL JUGADOR
;; ------------------------------------------------------------
to-report in-reach? [ty rng]
  let d distance pl
  let extra ifelse-value e-boss? [ 1.2 ] [ 0 ]
  if d > rng + extra [ report false ]
  if ty = "melee" [ report true ]
  report (([vis?] of patch-here) and (los? (round xcor) (round ycor) ([xcor] of pl) ([ycor] of pl)))
end

to attack-enemy [t raw pierce]
  let df ([e-def] of t) * (1 - pierce)
  let dmg max (list 1 round (raw - df))
  if p-weak > 0 [ set dmg max (list 1 round (dmg * 0.7)) ]
  set last-dmg dmg
  ask t [
    set e-hp e-hp - dmg
    set e-alert? true
    set color 9.9
  ]
  fx-text t dmg 15
  log-msg (word "Golpeas a " ([e-name] of t) ": -" dmg)
end

to stun-enemy [t]
  if not [e-boss?] of t [
    ask t [ set e-stun 1 ]
    log-msg (word ([e-name] of t) " queda aturdido.")
  ]
end

to player-attack
  if not playable? [ stop ]
  clear-fx
  let w weapon-id
  if w < 0 [
    log-msg "No tienes arma equipada."
    stop
  ]
  let ty it-type w
  let rng it-rng w
  let fxn it-fx w
  let cost ifelse-value (ty = "magic") [ it-mp w ] [ 0 ]
  if p-mp < cost [
    log-msg "No tienes maná suficiente para usar esta arma."
    stop
  ]
  let cands enemies with [ in-reach? ty rng ]
  if not any? cands [
    log-msg "No hay enemigos al alcance de tu arma."
    stop
  ]
  let tg min-one-of cands [ distance pl ]
  set p-mp p-mp - cost
  let raw (it-dmg w) + random 3
  if ty = "melee" [ set raw raw + p-atk ]
  if ty = "ranged" [ set raw raw + p-atk + (ifelse-value (p-class = "Cazador") [ 3 ] [ 0 ]) ]
  if ty = "magic" [ set raw raw + p-mag + (ifelse-value (p-class = "Arcanista") [ 2 ] [ 0 ]) ]
  if (fxn = "critico") and (random 100 < 25) [
    set raw raw * 2
    log-msg "¡Golpe crítico!"
  ]
  let pierce 0
  if fxn = "perforar" [ set pierce 0.5 ]
  if fxn = "vacio" [ set pierce 1 ]
  if ty = "ranged" [ fx-line ([xcor] of pl) ([ycor] of pl) ([xcor] of tg) ([ycor] of tg) 45 ]
  if ty = "magic" [ fx-line ([xcor] of pl) ([ycor] of pl) ([xcor] of tg) ([ycor] of tg) 115 ]
  attack-enemy tg raw pierce
  if fxn = "barrido" [
    foreach sort (enemies with [ self != tg and distance pl <= 1.6 ]) [ v -> attack-enemy v (raw * 0.7) 0 ]
  ]
  if fxn = "area" [
    foreach sort (enemies with [ self != tg and distance tg <= 1.6 ]) [ v -> attack-enemy v (raw * 0.6) 0 ]
  ]
  if fxn = "aturdir" and random 100 < 35 [ stun-enemy tg ]
  if fxn = "hielo" and random 100 < 50 [ stun-enemy tg ]
  if fxn = "robo" [
    set p-hp min (list maxhp-now (p-hp + max (list 1 round (last-dmg * 0.25))))
    log-msg "La espada rúnica absorbe vida."
  ]
  end-player-turn false
end

to-report skill-cost
  report item (position p-class ["Guardián" "Cazador" "Arcanista"]) [6 6 8]
end

to player-magic-attack
  if not playable? [ stop ]
  clear-fx
  let cost skill-cost
  if p-mp < cost [
    log-msg (word "Necesitas " cost " de maná para tu habilidad.")
    stop
  ]
  let wd (ifelse-value (weapon-id >= 0) [ it-dmg weapon-id ] [ 0 ]) / 2
  if p-class = "Guardián" [
    let tg enemies with [ in-reach? "melee" 2.2 ]
    if not any? tg [
      log-msg "No hay enemigos cerca para el Golpe sísmico."
      stop
    ]
    set p-mp p-mp - cost
    log-msg "¡GOLPE SÍSMICO!"
    foreach sort tg [ v ->
      attack-enemy v (p-atk * 1.3 + wd + 2 + random 4) 0.3
      stun-enemy v
    ]
  ]
  if p-class = "Cazador" [
    let cands enemies with [ in-reach? "ranged" 8 ]
    if not any? cands [
      log-msg "No hay enemigos visibles para el Disparo certero."
      stop
    ]
    let t0 min-one-of cands [ distance pl ]
    set p-mp p-mp - cost
    log-msg "¡DISPARO CERTERO!"
    fx-line ([xcor] of pl) ([ycor] of pl) ([xcor] of t0) ([ycor] of t0) 45
    attack-enemy t0 (p-atk * 2 + wd + 6 + random 4) 0.5
  ]
  if p-class = "Arcanista" [
    let cands enemies with [ in-reach? "magic" 4 ]
    if not any? cands [
      log-msg "No hay enemigos visibles para la Nova arcana."
      stop
    ]
    set p-mp p-mp - cost
    log-msg "¡NOVA ARCANA!"
    foreach sort cands [ v ->
      fx-line ([xcor] of pl) ([ycor] of pl) ([xcor] of v) ([ycor] of v) 115
      attack-enemy v (p-mag * 1.5 + wd + 6 + random 4) 1
    ]
  ]
  end-player-turn false
end

;; ------------------------------------------------------------
;;  MUERTE DE ENEMIGOS Y RECOMPENSAS
;; ------------------------------------------------------------
to reap-dead
  let dead enemies with [ e-hp <= 0 ]
  foreach sort dead [ en -> kill-enemy en ]
end

to kill-enemy [en]
  let p [patch-here] of en
  let nm [e-name] of en
  let xp [e-xp] of en
  let is-boss? [e-boss?] of en
  let bid [e-bid] of en
  let dr [e-drop] of en
  set kills kills + 1
  ask ([e-warn] of en) [ set warn? false ]
  ask en [ die ]
  log-msg (word nm " derrotado. +" xp " XP")
  gain-xp xp
  let spot p
  if not ([walkable?] of p) [
    set spot min-one-of (patches with [ walkable? ]) [ distance p ]
  ]
  if not is-boss? [
    if random 100 < 45 [ spawn-loot spot "gold" 0 (2 + random (4 + 3 * level)) ]
    if random 100 < dr [ spawn-loot spot "item" (random-item-id level false) 1 ]
  ]
  if is-boss? [ boss-defeated bid spot ]
end

to boss-defeated [bid p]
  set boss-dead? true
  set seals seals + 1
  let lvd item bid level-db
  log-msg (word "¡¡" (item 0 (item bid boss-db)) " ha caído!! Obtienes el " (item 2 lvd) ".")
  set p-hp min (list maxhp-now (p-hp + round (maxhp-now * 0.5)))
  set p-mp min (list maxmp-now (p-mp + round (maxmp-now * 0.5)))
  let gold 40 * (bid + 1)
  set p-gold p-gold + gold
  log-msg (word "Recompensa: +" gold " de oro; recuperas vida y maná.")
  foreach (item bid boss-rewards) [ id ->
    let spots patches with [ walkable? and distance p <= 3.5 and (not any? loots-here) and (not occupied?) ]
    let q p
    if any? spots [ set q one-of spots ]
    spawn-loot q "item" id 1
  ]
end

;; ------------------------------------------------------------
;;  IA DE ENEMIGOS
;; ------------------------------------------------------------
to compute-dmap
  ask patches [ set dmap 9999 ]
  let start [patch-here] of pl
  ask start [ set dmap 0 ]
  let frontier (patch-set start)
  let d 0
  while [ any? frontier and d < 30 ] [
    set d d + 1
    let nxt no-patches
    ask frontier [
      ask neighbors4 with [ dmap = 9999 and enemy-ok? ] [
        set dmap d
        set nxt (patch-set nxt self)
      ]
    ]
    set frontier nxt
  ]
end

to enemy-turn
  compute-dmap
  ask enemies [
    if not game-over? [ enemy-act ]
  ]
end

to-report sees-player?
  report los? (round xcor) (round ycor) ([xcor] of pl) ([ycor] of pl)
end

to enemy-act
  if e-hp <= 0 [ stop ]
  if e-stun > 0 [
    set e-stun e-stun - 1
    stop
  ]
  let d distance pl
  let hr [room-id] of ([patch-here] of pl)
  ifelse e-boss? [
    if (not e-alert?) and ((hr = boss-room-id) or (d < 7)) [
      set e-alert? true
      log-msg (word "¡" e-name " despierta!")
    ]
  ] [
    ifelse e-alert? [
      if d > e-detect * 2.2 [ set e-alert? false ]
    ] [
      if d <= e-detect and sees-player? [ set e-alert? true ]
    ]
  ]
  ifelse e-boss? [
    boss-attack
  ] [
    ifelse e-alert? [ enemy-fight d ] [ enemy-idle ]
  ]
  if e-hp > 0 and e-special = "regen" and e-hp < e-maxhp [
    set e-hp min (list e-maxhp (e-hp + 2))
  ]
end

to enemy-fight [d]
  let can-hit? false
  ifelse e-type = "ranged" [
    set can-hit? (d <= e-range) and sees-player?
  ] [
    set can-hit? (d <= e-range)
  ]
  ifelse can-hit? [ enemy-attack ] [ enemy-move ]
end

to enemy-idle
  if random 100 < 30 [
    let rid [room-id] of patch-here
    let nb [neighbors4] of patch-here
    let c nb with [ enemy-free? and room-id = rid and terr = 0 ]
    if any? c [ move-to one-of c ]
  ]
end

to enemy-move
  if e-special = "teleport" and random 100 < 35 [
    blink
    stop
  ]
  let origin patch-here
  set e-mv e-mv + e-speed
  let steps floor e-mv
  set e-mv e-mv - steps
  repeat steps [
    if distance pl > 1.5 [
      ifelse e-type = "phase" [ phase-step ] [ step-toward-player ]
    ]
  ]
  if e-special = "trail+pegajoso" and origin != patch-here [
    ask origin [ set trail 3 ]
  ]
end

to step-toward-player
  let here patch-here
  let cur [dmap] of here
  let nb [neighbors4] of here
  let cands nb with [ enemy-free? and dmap < cur ]
  ifelse any? cands [
    move-to min-one-of cands [ dmap ]
  ] [
    if cur >= 9999 [
      let hh [patch-here] of pl
      let dnow distance hh
      let c2 nb with [ enemy-free? and distance hh < dnow ]
      if any? c2 [ move-to min-one-of c2 [ distance hh ] ]
    ]
  ]
end

to phase-step
  let hh [patch-here] of pl
  let ddx [pxcor] of hh - pxcor
  let ddy [pycor] of hh - pycor
  let sx ifelse-value (ddx > 0) [ 1 ] [ ifelse-value (ddx < 0) [ -1 ] [ 0 ] ]
  let sy ifelse-value (ddy > 0) [ 1 ] [ ifelse-value (ddy < 0) [ -1 ] [ 0 ] ]
  let tgt nobody
  ifelse abs ddx >= abs ddy [
    set tgt patch-at sx 0
  ] [
    set tgt patch-at 0 sy
  ]
  if tgt != nobody [
    if not [occupied?] of tgt [ move-to tgt ]
  ]
end

to blink
  let hh [patch-here] of pl
  let c ([patches in-radius 4] of hh) with [ enemy-free? and distance hh >= 2 ]
  if any? c [
    move-to one-of c
    log-msg (word e-name " se desvanece y reaparece cerca de ti.")
  ]
end

to enemy-attack
  if e-range > 2 [
    fx-line (round xcor) (round ycor) ([xcor] of pl) ([ycor] of pl) (ifelse-value (e-special = "quemar") [ 25 ] [ 15 ])
  ]
  hit-player (e-dmg + random 3 - 1) e-name
  if game-over? [ stop ]
  if e-special = "veneno" [
    set p-poison max (list p-poison 4)
    log-msg "¡Estás envenenado!"
  ]
  if e-special = "quemar" [
    set p-poison max (list p-poison 3)
    log-msg "¡Quemadura!"
  ]
  if e-special = "debilitar" [
    set p-weak max (list p-weak 4)
    log-msg "Tu fuerza se debilita."
  ]
  if e-special = "trail+pegajoso" [
    set p-slow max (list p-slow 2)
    log-msg "El slime te ralentiza."
  ]
  if e-special = "robo" [
    set e-hp min (list e-maxhp (e-hp + 3 + level))
  ]
  if e-range <= 2.6 and has-fx? "espinas" [
    set e-hp e-hp - (2 + level)
    log-msg "Tu escudo con espinas hiere al atacante."
  ]
end

;; ------------------------------------------------------------
;;  JEFES
;; ------------------------------------------------------------
to boss-attack
  if any? e-warn [ boss-resolve ]
  if game-over? [ stop ]
  set e-cd e-cd + 1
  if e-phase = 1 and e-hp <= e-maxhp * 0.5 [ boss-enrage ]
  if not e-alert? [ stop ]
  ifelse e-bid = 0 [
    boss0-act
  ] [
    ifelse e-bid = 1 [
      boss1-act
    ] [
      ifelse e-bid = 2 [
        boss2-act
      ] [
        ifelse e-bid = 3 [ boss3-act ] [ boss4-act ]
      ]
    ]
  ]
end

to boss-enrage
  set e-phase 2
  set e-dmg round (e-dmg * 1.25)
  set e-speed e-speed + 0.3
  if e-bid = 4 [
    set e-speed 2
    set e-dmg round (e-dmg * 1.15)
  ]
  log-msg (word "¡¡" e-name " entra en FURIA (fase 2)!!")
end

to boss-resolve
  let hh [patch-here] of pl
  ifelse member? hh e-warn [
    hit-player (e-dmg * 1.4 + random 4) (word e-name " (ataque de área)")
    if e-bid = 3 [ set p-slow 2 ]
  ] [
    log-msg "¡Esquivas el ataque de área!"
  ]
  ask e-warn [ set warn? false ]
  set e-warn no-patches
end

to boss-telegraph [r txt]
  set e-warn (patches in-radius r) with [ terr != 1 and terr != 6 ]
  ask e-warn [ set warn? true ]
  log-msg txt
end

to boss-wave
  let hh [patch-here] of pl
  let row [pycor] of hh
  let col [pxcor] of hh
  ifelse random 2 = 0 [
    set e-warn patches with [ room-id = boss-room-id and pycor = row and walkable? ]
  ] [
    set e-warn patches with [ room-id = boss-room-id and pxcor = col and walkable? ]
  ]
  ask e-warn [ set warn? true ]
  log-msg "¡El Bibliotecario desata una ola de agua! (casillas marcadas con !)"
end

to boss-melee [mult]
  hit-player (e-dmg * mult + random 4) e-name
end

to boss-ranged [mult txt]
  fx-line (round xcor) (round ycor) ([xcor] of pl) ([ycor] of pl) 115
  hit-player (e-dmg * mult + random 4) txt
end

to boss-chase
  set e-mv e-mv + e-speed
  let steps floor e-mv
  set e-mv e-mv - steps
  repeat steps [
    if distance pl > 1.5 [ step-toward-player ]
  ]
end

to boss-retreat
  let hh [patch-here] of pl
  let dnow distance pl
  let nb [neighbors4] of patch-here
  let c nb with [ enemy-free? and distance hh > dnow ]
  ifelse any? c [
    move-to max-one-of c [ distance hh ]
  ] [
    boss-melee 0.8
  ]
end

to boss-summon [id cnt]
  if count enemies with [ not e-boss? ] >= 7 [ stop ]
  let spots (patches in-radius 4) with [ enemy-free? ]
  log-msg (word e-name " invoca refuerzos.")
  repeat cnt [
    if any? spots [
      let p one-of spots
      set spots spots with [ self != p ]
      hatch-enemies 1 [
        init-enemy id
        move-to p
        set e-alert? true
      ]
    ]
  ]
end

to boss-heal [amt]
  set e-hp min (list e-maxhp (e-hp + amt))
  log-msg (word e-name " recupera " amt " de vida con sus raíces.")
end

to boss-clouds
  let hh [patch-here] of pl
  ask ([patches in-radius 1.5] of hh) [
    if walkable? [ set trail 6 ]
  ]
  log-msg "La Matriarca libera una nube de esporas venenosas."
end

;; Guardián del Osario: golpes pesados e invocación de esqueletos
to boss0-act
  let d distance pl
  let cada ifelse-value (e-phase = 2) [ 3 ] [ 4 ]
  ifelse e-cd mod cada = 0 [
    boss-summon 0 2
  ] [
    ifelse d <= 2.5 [
      boss-melee (ifelse-value (e-cd mod 2 = 0) [ 1.4 ] [ 1 ])
    ] [
      boss-chase
    ]
  ]
end

;; Matriarca de las Esporas: nubes, invocación y regeneración
to boss1-act
  let d distance pl
  ifelse e-cd mod 5 = 0 [
    boss-summon 5 2
  ] [
    ifelse e-cd mod 3 = 0 [
      boss-clouds
    ] [
      ifelse (e-cd mod 4 = 0) and (e-hp < e-maxhp) [
        boss-heal (ifelse-value (e-phase = 2) [ 16 ] [ 10 ])
      ] [
        ifelse d <= 2.5 [ boss-melee 1 ] [ boss-chase ]
      ]
    ]
  ]
end

;; Coloso Fundidor: golpe contra el suelo telegrafiado (ataque de área)
to boss2-act
  let d distance pl
  let cada ifelse-value (e-phase = 2) [ 2 ] [ 3 ]
  ifelse e-cd mod cada = 0 [
    boss-telegraph 3.3 "¡El Coloso alza los puños! Sal de las casillas marcadas (!)"
  ] [
    ifelse d <= 2.5 [ boss-melee 1 ] [ boss-chase ]
  ]
end

;; Bibliotecario Abismal: mantiene distancia, proyectiles, olas e invocación de libros
to boss3-act
  let d distance pl
  ifelse e-cd mod 5 = 0 [
    boss-summon 13 2
  ] [
    ifelse e-cd mod 4 = 0 [
      boss-wave
    ] [
      ifelse d < 3 [
        boss-retreat
      ] [
        ifelse d <= e-range and sees-player? [
          boss-ranged 1 "Proyectil mágico del Bibliotecario"
        ] [
          boss-chase
        ]
      ]
    ]
  ]
end

;; Devoraluz: fase 1 persecución y energía oscura; fase 2 más veloz, invoca y ataca en área
to boss4-act
  let d distance pl
  ifelse e-phase = 1 [
    ifelse (e-cd mod 2 = 0) and (d <= e-range) and sees-player? [
      boss-ranged 1 "Energía oscura del Devoraluz"
    ] [
      ifelse d <= 2.5 [ boss-melee 1 ] [ boss-chase ]
    ]
  ] [
    ifelse e-cd mod 4 = 0 [
      boss-summon (16 + random 4) 2
    ] [
      ifelse e-cd mod 3 = 0 [
        boss-telegraph 3.6 "¡El Devoraluz concentra su poder! Sal de las casillas marcadas (!)"
      ] [
        ifelse d <= 2.5 [
          boss-melee 1
        ] [
          ifelse (d <= e-range) and (e-cd mod 2 = 1) and sees-player? [
            boss-ranged 1.2 "Tormenta de vacío"
          ] [
            boss-chase
          ]
        ]
      ]
    ]
  ]
end

;; ------------------------------------------------------------
;;  HUD
;; ------------------------------------------------------------
to-report repeat-str [s n]
  let r ""
  repeat n [ set r (word r s) ]
  report r
end

to-report hp-bar [cur mx]
  let fill max (list 0 (min (list 10 (round (10 * cur / mx)))))
  report (word "[" (repeat-str "#" fill) (repeat-str "-" (10 - fill)) "]")
end

to-report status-text
  let s ""
  if p-poison > 0 [ set s (word s "Veneno(" p-poison ") ") ]
  if p-slow > 0 [ set s (word s "Lento ") ]
  if p-weak > 0 [ set s (word s "Débil ") ]
  if p-torch > 0 [ set s (word s "Antorcha(" p-torch ") ") ]
  if s = "" [ report "Normal" ]
  report s
end

to-report boss-text
  let b enemies with [ e-boss? ]
  if not any? b [
    report ifelse-value boss-dead? [ "Jefe derrotado: portal abierto" ] [ "-" ]
  ]
  let bb one-of b
  if not [e-alert?] of bb [ report "Jefe en su cámara (aún dormido)" ]
  report (word ([e-name] of bb) " " (hp-bar ([e-hp] of bb) ([e-maxhp] of bb)) " " ([e-hp] of bb) "/" ([e-maxhp] of bb))
end

to-report weapon-text
  let w weapon-id
  if w < 0 [ report "Sin arma" ]
  let extra ""
  if it-type w = "magic" [ set extra (word " maná " (it-mp w)) ]
  report (word (it-name w) " [" (it-rar w) "] daño " (it-dmg w) " alcance " (it-rng w) extra)
end

to-report equip-text
  let names map [ i -> ifelse-value (i < 0) [ "-" ] [ it-name i ] ] (but-first equipped)
  report (word "Escudo: " (item 0 names) " | Cuerpo: " (item 1 names) " | Amuleto: " (item 2 names))
end

to update-hud
  fix-selection
  let lvd item (level - 1) level-db
  set hud-nivel (word level "/5 - " (item 0 lvd))
  set hud-vida (word p-hp " / " maxhp-now)
  set hud-mana (word p-mp " / " maxmp-now)
  set hud-pj (word p-class " Nv." p-lvl)
  set hud-xp (word p-xp " / " p-xpnext)
  set hud-oro p-gold
  set hud-arma weapon-text
  set hud-def defense-now
  set hud-pociones (word "Vida " ((item 21 bag) + (item 23 bag)) " | Maná " (item 22 bag))
  set hud-jefe boss-text
  if not game-over? [ set hud-estado status-text ]
  set hud-sellos (word seals " / 5")
  set hud-equipo equip-text
  set hud-sel selection-text
  set hud-tienda shop-text
end
@#$#@#$#@
GRAPHICS-WINDOW
225
8
963
566
-1
-1
18.0
1
10
1
1
1
0
0
0
1
-20
20
-15
15
0
0
1
ticks
30.0

BUTTON
5
5
218
40
NUEVA PARTIDA (setup)
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

CHOOSER
5
45
218
90
arquetipo
arquetipo
"Guardián" "Cazador" "Arcanista"
0

MONITOR
5
95
218
140
Mazmorra
hud-nivel
0
1
11

MONITOR
5
145
110
190
Personaje
hud-pj
0
1
11

MONITOR
113
145
218
190
Sellos
hud-sellos
0
1
11

MONITOR
5
195
110
240
Vida
hud-vida
0
1
14

MONITOR
113
195
218
240
Maná
hud-mana
0
1
14

MONITOR
5
245
110
290
Experiencia
hud-xp
0
1
11

MONITOR
113
245
218
290
Oro
hud-oro
0
1
11

MONITOR
5
295
110
340
Defensa
hud-def
0
1
11

MONITOR
113
295
218
340
Pociones
hud-pociones
0
1
10

MONITOR
5
345
218
390
Estado
hud-estado
0
1
11

MONITOR
5
395
218
515
Equipo
hud-equipo
0
1
10

BUTTON
5
521
218
566
Animación ambiental (ON/OFF)
animate-ambient
T
1
T
OBSERVER
NIL
N
NIL
NIL
1

MONITOR
225
571
963
611
Jefe
hud-jefe
0
1
11

MONITOR
225
616
963
656
Arma equipada
hud-arma
0
1
11

MONITOR
225
661
590
701
Objeto elegido del inventario
hud-sel
0
1
10

MONITOR
595
661
963
701
Objeto de la tienda
hud-tienda
0
1
10

TEXTBOX
972
5
1207
23
MOVIMIENTO (W A S D)
11
0.0
1

BUTTON
1032
26
1147
56
Arriba (W)
move-player 0 1
NIL
1
T
OBSERVER
NIL
W
NIL
NIL
1

BUTTON
972
60
1052
90
Izq. (A)
move-player -1 0
NIL
1
T
OBSERVER
NIL
A
NIL
NIL
1

BUTTON
1055
60
1124
90
Esperar
go
NIL
1
T
OBSERVER
NIL
Q
NIL
NIL
1

BUTTON
1127
60
1207
90
Der. (D)
move-player 1 0
NIL
1
T
OBSERVER
NIL
D
NIL
NIL
1

BUTTON
1032
94
1147
124
Abajo (S)
move-player 0 -1
NIL
1
T
OBSERVER
NIL
S
NIL
NIL
1

BUTTON
972
130
1087
163
Atacar (F)
player-attack
NIL
1
T
OBSERVER
NIL
F
NIL
NIL
1

BUTTON
1092
130
1207
163
Habilidad (R)
player-magic-attack
NIL
1
T
OBSERVER
NIL
R
NIL
NIL
1

BUTTON
972
168
1087
201
Interactuar (E)
interact
NIL
1
T
OBSERVER
NIL
E
NIL
NIL
1

BUTTON
1092
168
1207
201
Cambiar arma (C)
equip-weapon
NIL
1
T
OBSERVER
NIL
C
NIL
NIL
1

BUTTON
972
206
1087
239
Poción vida (H)
use-potion "vida"
NIL
1
T
OBSERVER
NIL
H
NIL
NIL
1

BUTTON
1092
206
1207
239
Poción maná (M)
use-potion "mana"
NIL
1
T
OBSERVER
NIL
M
NIL
NIL
1

BUTTON
972
247
1087
280
< Objeto
cycle-inv -1
NIL
1
T
OBSERVER
NIL
Z
NIL
NIL
1

BUTTON
1092
247
1207
280
Objeto >
cycle-inv 1
NIL
1
T
OBSERVER
NIL
X
NIL
NIL
1

BUTTON
972
285
1122
318
Usar / Equipar
use-selected
NIL
1
T
OBSERVER
NIL
U
NIL
NIL
1

BUTTON
1127
285
1207
318
Lista
show-inventory
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
972
324
1087
357
< Tienda
cycle-shop -1
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
1092
324
1207
357
Tienda >
cycle-shop 1
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
972
362
1207
395
Comprar (junto al mercader)
buy-selected
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

OUTPUT
972
400
1207
701
11
@#$#@#$#@
## ¿QUÉ ES?

CRÓNICAS DEL UMBRAL: EL CORAZÓN DE LAS CINCO MAZMORRAS es un RPG de exploración de mazmorras por turnos (Dungeon Crawler) hecho en NetLogo para la Unidad III de Tecnología en Desarrollo de Software (UTP).

## CÓMO JUGAR

1. Elige un arquetipo (Guardián, Cazador o Arcanista) y pulsa NUEVA PARTIDA (setup).
2. Muévete con los botones (o W A S D). Cada acción es un turno: después, los enemigos reaccionan.
   Con "< Objeto" / "Objeto >" eliges SOLO entre lo que llevas en el inventario; "Usar / Equipar" lo usa. En la tienda usa "< Tienda" / "Tienda >" y "Comprar".
   El botón "Animación ambiental" (forever) añade movimiento: partículas, lava, agua y antorchas.
3. Atacar (F), Habilidad (R), Interactuar (E) con cofres, puertas selladas, mercader y portales.
4. Derrota al jefe de cada mazmorra para abrir el portal. Vence al Devoraluz en el nivel 5.

Más detalles en el README.md del repositorio.
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

guardian
false
0
Circle -7500403 true true 105 15 90
Rectangle -16777216 true false 125 50 175 70
Polygon -7500403 true true 90 105 210 105 225 225 75 225
Rectangle -7500403 true true 90 225 135 285
Rectangle -7500403 true true 165 225 210 285
Polygon -1184463 true false 5 110 85 110 85 210 45 255 5 210
Rectangle -1 true false 235 30 255 200
Rectangle -6459832 true false 215 195 275 212

hunter
false
0
Circle -7500403 true true 105 25 90
Polygon -10899396 true false 90 75 150 0 210 75 190 100 110 100
Polygon -7500403 true true 100 105 200 105 215 235 85 235
Rectangle -7500403 true true 100 235 140 290
Rectangle -7500403 true true 160 235 200 290
Polygon -6459832 true false 235 20 258 20 285 150 258 280 235 280 262 150
Line -1 false 240 25 240 275

mage
false
0
Polygon -8630108 true false 150 0 95 100 205 100
Rectangle -8630108 true false 70 95 230 112
Circle -7500403 true true 110 108 80
Polygon -7500403 true true 95 185 205 185 235 290 65 290
Line -6459832 false 255 60 255 290
Circle -1184463 true false 237 35 36

skull
false
0
Circle -7500403 true true 60 20 180
Rectangle -7500403 true true 100 170 200 250
Circle -16777216 true false 95 90 45
Circle -16777216 true false 160 90 45
Polygon -16777216 true false 150 150 135 180 165 180
Line -16777216 false 125 200 125 250
Line -16777216 false 150 200 150 250
Line -16777216 false 175 200 175 250

bat
false
0
Polygon -7500403 true true 150 100 60 40 0 120 60 110 90 190 150 150 210 190 240 110 300 120 240 40
Circle -7500403 true true 115 80 70
Circle -2674135 true false 125 100 20
Circle -2674135 true false 155 100 20

beast
false
0
Polygon -7500403 true true 30 150 90 100 210 100 270 140 280 190 220 210 100 210 40 200
Polygon -7500403 true true 220 100 240 55 262 110
Line -7500403 true 30 160 0 230
Circle -2674135 true false 235 130 25
Rectangle -7500403 true true 90 205 120 270
Rectangle -7500403 true true 190 205 220 270

slime
false
0
Polygon -7500403 true true 30 255 40 150 90 80 150 60 210 80 260 150 270 255
Circle -1 true false 90 125 45
Circle -1 true false 170 125 45
Circle -16777216 true false 103 145 18
Circle -16777216 true false 183 145 18
Line -16777216 false 110 210 190 210

spider
false
0
Circle -7500403 true true 95 110 110
Circle -7500403 true true 115 45 70
Line -7500403 true 100 140 20 80
Line -7500403 true 100 160 5 150
Line -7500403 true 100 185 20 260
Line -7500403 true 110 205 55 290
Line -7500403 true 200 140 280 80
Line -7500403 true 200 160 295 150
Line -7500403 true 200 185 280 260
Line -7500403 true 190 205 245 290
Circle -2674135 true false 125 65 15
Circle -2674135 true false 160 65 15

cultist
false
0
Polygon -7500403 true true 150 10 70 120 40 290 260 290 230 120
Rectangle -16777216 true false 115 70 185 135
Circle -1184463 true false 125 95 16
Circle -1184463 true false 160 95 16

worm
false
0
Circle -7500403 true true 10 160 80
Circle -7500403 true true 70 125 90
Circle -7500403 true true 140 90 90
Circle -7500403 true true 200 45 90
Circle -16777216 true false 238 75 20
Circle -16777216 true false 215 75 15

imp
false
0
Circle -7500403 true true 90 95 120
Circle -7500403 true true 100 30 100
Polygon -7500403 true true 105 55 75 0 125 38
Polygon -7500403 true true 195 55 225 0 175 38
Circle -1184463 true false 120 62 20
Circle -1184463 true false 160 62 20
Line -7500403 true 150 215 235 285
Polygon -7500403 true true 90 130 20 90 40 170
Polygon -7500403 true true 210 130 280 90 260 170

golem
false
0
Rectangle -7500403 true true 105 20 195 100
Rectangle -7500403 true true 60 100 240 220
Rectangle -7500403 true true 10 110 60 250
Rectangle -7500403 true true 240 110 290 250
Rectangle -7500403 true true 80 220 140 290
Rectangle -7500403 true true 160 220 220 290
Rectangle -1184463 true false 120 50 140 65
Rectangle -1184463 true false 160 50 180 65
Circle -2674135 true false 125 140 50

book
false
0
Rectangle -7500403 true true 40 70 260 240
Rectangle -1 true false 55 85 245 225
Line -7500403 true 150 70 150 240
Circle -2674135 true false 120 125 60
Circle -16777216 true false 140 140 20
Polygon -7500403 true true 40 110 0 60 0 150
Polygon -7500403 true true 260 110 300 60 300 150

ghost
false
0
Polygon -7500403 true true 60 285 60 110 100 30 200 30 240 110 240 285 210 245 180 285 150 245 120 285 90 245
Circle -16777216 true false 100 100 40
Circle -16777216 true false 160 100 40
Circle -16777216 true false 130 170 40

boss-osario
false
0
Circle -7500403 true true 95 5 110
Circle -2674135 true false 120 45 22
Circle -2674135 true false 158 45 22
Rectangle -7500403 true true 100 120 200 225
Line -16777216 false 100 145 200 145
Line -16777216 false 100 170 200 170
Line -16777216 false 100 195 200 195
Rectangle -7500403 true true 40 125 100 140
Rectangle -7500403 true true 200 125 260 140
Rectangle -7500403 true true 105 225 140 295
Rectangle -7500403 true true 160 225 195 295
Rectangle -6459832 true false 262 20 280 240
Rectangle -9276814 true false 225 10 300 70

boss-matriarca
false
0
Polygon -7500403 true true 20 150 40 70 90 20 150 5 210 20 260 70 280 150
Circle -1 true false 70 50 40
Circle -1 true false 150 30 50
Circle -1 true false 200 85 40
Polygon -6459832 true false 110 150 190 150 210 275 90 275
Circle -16777216 true false 118 180 22
Circle -16777216 true false 160 180 22
Line -6459832 false 90 275 30 300
Line -6459832 false 120 280 100 300
Line -6459832 false 180 280 200 300
Line -6459832 false 210 275 270 300

boss-coloso
false
0
Rectangle -7500403 true true 100 5 200 75
Rectangle -7500403 true true 30 70 270 130
Rectangle -7500403 true true 75 130 225 240
Rectangle -7500403 true true 0 90 60 265
Rectangle -7500403 true true 240 90 300 265
Rectangle -7500403 true true 85 240 140 300
Rectangle -7500403 true true 160 240 215 300
Rectangle -2674135 true false 115 30 185 45
Circle -955883 true false 105 150 90
Circle -1184463 true false 125 170 50

boss-biblio
false
0
Polygon -7500403 true true 150 0 60 120 30 295 270 295 240 120
Circle -16777216 true false 110 55 80
Circle -11221820 true false 125 90 18
Circle -11221820 true false 157 90 18
Rectangle -1 true false 5 130 75 185
Line -16777216 false 40 130 40 185
Rectangle -1 true false 225 130 295 185
Line -16777216 false 260 130 260 185

boss-devoraluz
false
0
Circle -7500403 true true 60 60 180
Circle -16777216 true false 95 95 110
Circle -2674135 true false 125 125 50
Circle -16777216 true false 141 135 18
Line -7500403 true 150 60 150 0
Line -7500403 true 150 240 150 300
Line -7500403 true 60 150 0 150
Line -7500403 true 240 150 300 150
Line -7500403 true 85 85 30 30
Line -7500403 true 215 85 270 30
Line -7500403 true 85 215 30 270
Line -7500403 true 215 215 270 270

chest
false
0
Rectangle -6459832 true false 40 110 260 250
Polygon -6459832 true false 40 110 70 55 230 55 260 110
Rectangle -1184463 true false 40 145 260 165
Rectangle -1184463 true false 135 135 165 185
Rectangle -16777216 false false 40 110 260 250

chest-open
false
0
Rectangle -6459832 true false 40 130 260 250
Rectangle -16777216 true false 55 135 245 165
Circle -1184463 true false 100 120 45
Circle -1184463 true false 150 125 40
Polygon -6459832 true false 40 130 70 30 230 30 260 130
Rectangle -1184463 true false 40 160 260 175

portal
false
0
Circle -7500403 true true 15 15 270
Circle -16777216 true false 55 55 190
Circle -7500403 true true 90 90 120
Circle -1 true false 130 130 40

merchant
false
0
Circle -7500403 true true 105 15 90
Polygon -6459832 true false 85 15 150 0 215 15 195 40 105 40
Polygon -7500403 true true 90 105 210 105 240 290 60 290
Circle -1184463 true false 195 170 75
Line -6459832 false 210 170 230 150

coin
false
0
Circle -1184463 true false 70 70 160
Circle -955883 true false 100 100 100
Line -6459832 false 150 115 150 185

potion
false
0
Circle -7500403 true true 55 100 190
Rectangle -7500403 true true 125 30 175 115
Rectangle -6459832 true false 118 10 182 38
Circle -1 false false 90 135 50

weapon
false
0
Polygon -7500403 true true 140 5 160 5 168 200 132 200
Rectangle -6459832 true false 90 198 210 218
Rectangle -6459832 true false 140 218 160 285

armor
false
0
Polygon -7500403 true true 40 40 260 40 260 150 150 285 40 150
Rectangle -1 true false 60 95 240 115
Rectangle -1 true false 140 60 160 220

scroll
false
0
Rectangle -1 true false 80 40 220 260
Circle -6459832 true false 60 20 50
Circle -6459832 true false 190 20 50
Circle -6459832 true false 60 230 50
Circle -6459832 true false 190 230 50
Line -16777216 false 110 90 190 90
Line -16777216 false 110 130 190 130
Line -16777216 false 110 170 190 170

key
false
0
Circle -1184463 true false 20 80 120
Circle -16777216 true false 55 115 50
Rectangle -1184463 true false 130 125 285 155
Rectangle -1184463 true false 235 150 255 195
Rectangle -1184463 true false 190 150 210 185

spark
false
0
Polygon -7500403 true true 150 0 180 110 300 150 180 190 150 300 120 190 0 150 120 110

dot
false
0
Circle -7500403 true true 105 105 90
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
<experiments>
</experiments>
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
