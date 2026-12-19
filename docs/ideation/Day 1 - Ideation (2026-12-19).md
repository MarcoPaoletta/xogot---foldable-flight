# Xogot Jam 5 · Dia 1: la idea (2026-12-19)

Tema de la jam: **Foldable** ("un tema sobre cambiar de forma"). Link: https://itch.io/jam/xogot-jam-5 . Entregas hasta el 4-ene-2027 04:59 ART. Submission fuera de concurso (decision de Marco del 19-dic).

## Proceso del dia 1 (para contar en el video y en X)
1. Lei el tema de la jam y lo relei varias veces para entrar en contexto: ok, *foldable*.
2. Le pregunte a la IA que significa y que lecturas tiene: plegable, algo que se dobla o se cierra sobre si mismo. Xogot da tres: literal (origami, doblar ropa), mecanica (doblar el nivel para juntar lugares lejanos) y narrativa (una historia que se dobla sobre si misma).
3. Investigue un poco mas que usos y que mecanicas se le pueden dar a la palabra.
4. Se me ocurrio lo del papel. Fue mi idea, literalmente: un avion de papel que vos mismo plegas y despues lanzas con una gomera.
5. Lo quise con un fondo tipo Roblox (no es Roblox, pero esta influenciado): comprar cosas, contratar especialistas, progresar.

## La idea base (palabras de Marco, ordenadas)
Sos un personajito (un monstruito) al borde de un acantilado. Del otro lado del vacio esta tu enamorada. Tenes una hoja de papel y la doblas como quieras, con libertad, para hacer tu avion. Lo metes en una gomera, tiras hacia atras y lo soltas: segun la forma que le diste, vuela de una forma u otra. Tiene que ser realista pero jugable: siempre vuela mas o menos bien (en la vida real, si no haces la forma perfecta no vuela un carajo), y la gente tiene que entenderlo rapido. Podes comprar o contratar especialistas en aerodinamica (tres niveles, tres personajitos) que te dan un plano cada vez mejor para imitar. Mundo pose, muy estilizado.

## Desarrollo (propuesta de Claude, a validar con Marco)

**High concept.** A tiny monster is stuck on one side of a canyon; the one he loves waits on the other. Fold a sheet of paper into your own plane, load it into a giant slingshot, pull and let go. How you folded it decides how it flies. Every throw goes a little farther, until one day it makes it across.

**Loop principal (30 a 60 s por intento).**
1. **Plegar:** la hoja en primer plano; arrastras una esquina o un borde con el dedo y el pliegue se marca sobre lineas guia (con snap a angulos limpios: 15, 30, 45, 90). Libertad real, pero cuantizada para que no se rompa.
2. **Cargar:** el avion va a la gomera con una animacion corta.
3. **Apuntar y tirar:** arrastras hacia atras (fuerza y angulo), linea de trayectoria punteada corta para ayudar.
4. **Volar:** camara que sigue al avion sobre el vacio, nubes, viento; control minimo opcional (inclinar el telefono o tocar un lado para corregir apenas).
5. **Resultado:** distancia, monedas, hitos del camino (un pajaro, una roca flotante, la mitad del vacio). Vuelta a plegar.

**El sistema de plegado (el corazon y el riesgo principal).** Cada pliegue cambia pocas variables que el jugador puede leer:
- **Envergadura y area de ala** -> sustentacion (planea mas).
- **Peso en la nariz** (capas dobladas adelante) -> estabilidad; sin peso adelante entra en perdida y cae.
- **Simetria** -> si un ala es distinta a la otra, gira hacia un lado.
- **Angulo de las alas (diedro)** -> estabilidad lateral.
- **Aletas o pliegues en la cola** -> sube o baja.
Antes de tirar se muestran 3 barras simples (Planeo, Estabilidad, Velocidad). La fisica es una version amable de la real: una forma mala igual vuela corto y torcido, una buena llega lejos, la perfecta cruza. Referencia de formas reales para calibrar: el dardo (rapido, poco planeo), el planeador de alas anchas (planea mucho) y el de nariz bloqueada (estable).

**Los tres especialistas (la capa tipo Roblox).** Se contratan con monedas y te dan un plano (una silueta fantasma sobre la hoja que podes imitar; cuanto mas parecido, mejor vuela):
1. **El aprendiz** (barato): plano basico tipo dardo.
2. **La ingeniera**: plano de planeador, mas lejos.
3. **El maestro de aerodinamica** (caro): el plano capaz de cruzar.
Mas compras: tipos de papel (comun, cartulina mas pesada y estable, papel brillante mas rapido), mejoras de la gomera (mas fuerza), sellos y dibujos para decorar el avion (cosmetico).

**Narrativa minima.** Cada avion lleva una cartita para ella; los que caen en el vacio desbloquean frases cortas de la historia, y los hitos muestran que te vas acercando (ella te saluda cada vez mas cerca). Final: el ultimo plano es un avion tan grande que el monstruito se sube y cruza volando a reencontrarse. Cierre emotivo en una pantalla.

**Look.** Diorama estilizado y pose: low poly suave, colores pastel, un acantilado de un lado y otro, un vacio con nubes abajo, luz de atardecer. El papel blanco con lineas de pliegue marcadas que resalta contra el fondo. Sin Kenney (es de Xogot) y sin Meshy (no es video de Meshy): assets CC0 permitidos o hechos por el agente.

**Encaje con la jam.** Uso literal y mecanico del tema a la vez (plegar ES el juego y cambia como vuela). Mobile primero: plegar arrastrando el dedo y tirar de la gomera son gestos tactiles naturales, que es lo que mas pesa en el criterio de iPhone y iPad.

**Alcance para la jam (hasta el 3-ene).**
- MVP: una hoja con 4 a 6 lineas de pliegue posibles, el calculo de las 5 variables, la gomera, el vuelo con camara, distancia y monedas, los 3 especialistas con su plano, el final al cruzar.
- Si sobra tiempo: tipos de papel, decoracion, viento variable, leaderboard local, mas hitos.

**Preguntas abiertas para Marco.**
- Plegado libre total o sobre lineas guia con snap (recomendado para que sea jugable y entendible rapido).
- 3D completo o 2.5D (vista lateral del vuelo).
- Nombre del juego (opciones de trabajo: Paper Crossing, Fold & Fling, Letters Across).
- Control durante el vuelo: ninguno, inclinacion del telefono o toques.

## Chequeo contra el banco (2026-12-19)
Sin match. Vecinas por el verbo plegar, distintas en mecanica: 135 Foldhaven (plegar y desplegar el mundo, usada en Pixel Engine 11) y 48 Creaseborn (metroidvania de origami, usada en Semrush). Ninguna tiene plegado libre + lanzamiento con gomera + vuelo. Idea nueva 225 en el banco.

---

## Dia 1, parte 2: seguimos ideando y cerramos la idea (Marco, 2026-12-19)

### Proceso (para el video)
Con la primera version arriba, Marco corrigio varias cosas: el personaje se SUBE al avion (no manda cartas), el plegado es totalmente libre, hace falta algo que impulse el avion, las monedas se juntan en el aire moviendo el avion con el dedo, y el lanzador sirve para que nadie gane en el primer intento. Es 3D y el titulo tiene que decir Foldable.

### IDEA CONFIRMADA (reemplaza las propuestas de arriba donde choquen)
- **Historia:** el monstruito (una bolita de pelos) esta de un lado del vacio y su enamorada del otro. Plega su avion de papel, **se sube** y trata de cruzar para reencontrarse. Final: cruza y se reencuentran.
- **Plegado TOTALMENTE LIBRE** (decision de Marco): aparece una hoja y la doblas como quieras. Se puede elegir la forma de la hoja, siempre de tamaño fijo: **cuadrada, rectangular, circular, hexagonal** y un **modo poligonal** donde elegis cuantos lados tiene. La forma final calcula como vuela (envergadura, peso adelante, simetria, angulo de alas, cola).
- **Lanzador: un VENTILADOR** puesto abajo y en diagonal, detras del avion. Un boton en la UI lo prende y el viento te tira. Resuelve como se impulsa una bolita de pelos sobre un papel.
- **Anti "gane en el primer intento":** la forma buena hace que vueles derecho y estable, pero la DISTANCIA la pone la potencia del ventilador. Aunque pliegues el avion perfecto, con el ventilador inicial te caes al vacio igual. Para cruzar hay que mejorar el ventilador (varios niveles).
- **Vuelo:** moves el avion de izquierda a derecha con el dedo para juntar **monedas** en el aire (y esquivar lo que haya). Si te caes, volves a intentar con lo que ganaste.
- **Monedas -> tienda:** se compran **mejoras del ventilador** y los **planos de los especialistas** (cartografo / experto en aerodinamica, 3 niveles, 3 personajitos). Los planos son sugerencias para imitar; el jugador puede ignorarlos y hacer cualquier forma.
- **3D**, estilizado y pose, mobile primero.
- **Titulo con "Foldable"** (a elegir): Foldable Flight, Foldable Void, Foldable Plane, Foldable Skies, Foldable Crossing.

### Siguiente paso
~10 concept images, cuando Marco lo pida (todavia NO).

---

## Dia 1, parte 3: la tienda tipo Roblox y el titulo (Marco, 2026-12-19)

**Titulo elegido: FOLDABLE FLIGHT.**

**Tienda en el piso, estilo Roblox (decision de Marco):** todas las compras se hacen caminando. En el suelo hay un cuadrado (pad) con el precio escrito; delante del pad se ve la mejora (un icono o el objeto). Te paras encima y se va llenando una barrita en el propio pad; cuando se llena, se compra. Como el tipico juego de Roblox.
- **Mejoras del papel** (una fila de pads): **tamaño** (1, 1.25, 1.5, 2) y **dureza** del papel; se pueden sumar otras con su icono.
- **Especialistas / cartografos:** parados en fila, cada uno con su pad adelante: nivel 1, nivel 2, nivel 3. Comprarlos te da su plano para imitar.
- **Ventilador:** su pad esta al lado del ventilador: nivel 1, nivel 2, nivel 3 (mas potencia, mas distancia).

---

## Dia 1, parte 4: la cinematica de apertura (Marco, 2026-12-19)

Apenas das Play hay una mini cinematica con buenos paneos de camara y dialogos tiernos (globos de texto). Despues arranca el juego. Plano por plano:

1. **Primer plano del monstruito.** La camara encuadra solo al personaje; de fondo, la naturaleza de su isla. Dice: *"Oh no, my beautiful monster wife is on the other side of the void."* (texto final a escribir en ingles, tono tierno).
2. **Giro de 180 grados.** La camara gira hacia donde mira el personaje: aparece el vacio y, a lo lejos, la otra monstruita del otro lado.
3. **Sobrevuelo del vacio.** La camara sube y se inclina un poco hacia abajo para mostrar bien la profundidad del vacio; a medida que avanza hacia el otro borde se va inclinando hacia arriba.
4. **Primer plano de la monstruita.** La camara baja y la enfoca. Le dice algo muy tierno: que lo extraña, "my cutie patootie", que ya quiere estar con el (no es un rescate: no hay peligro, es reencontrarse).
5. **Vuelta rapida.** Otro giro de 180 grados de regreso al monstruito, mas rapido que el primero (ya se vio el recorrido). El dice: *"Yes, my love, I'll find a way."*
6. **Plano alto de la isla.** La camara sube y muestra su isla desde arriba: el ventilador, el papel, los especialistas, los pads de la tienda. El dice: *"I have a few things on this island to get back to you. Let me see what I can come up with."*
7. **Fin de la cinematica:** la camara baja a la vista de juego y arranca el control.

Notas: textos cortos y legibles en el celular; boton Skip para quien ya la vio; dura ~30 a 45 s. Estos 6 planos tambien sirven de guia para las concept images.

**Puesta en escena de la cinematica y del mapa (Marco, 2026-12-19):**
- **Clave:** en los primeros planos NO se tiene que ver que el monstruito esta en un lugar con recursos para volver. El primer plano es solo el monstruito con naturaleza de fondo: se lo ubica en una esquina de su isla, de espaldas a unos arboles, para que solo se vean arboles. Los recursos (ventilador, papel, especialistas, tienda) se revelan recien en el plano alto del final.
- **Su isla:** una planicie de pasto, muy linda y decorada, con todo lo que hace falta. Ambiente simple a proposito, nada complicado.
- **Del otro lado:** la monstruita rodeada de un bosque tranquilo. Tampoco es un mundo abierto complejo.
- Personajes (idea de Marco, a confirmar con los asset packs): hongos tiernos; el es el hongo rojo y ella la version celeste del mismo modelo, recoloreada.


## DECISION DE MARCO (2026-12-19, reemplaza los picks del agente donde choquen)
- **Personajes: Plush Rabbits de Quaternius** (Poly Pizza, CC0, animados, 5 colores): https://poly.pizza/m/SwKX8OIlw8 , https://poly.pizza/m/cMsI6FDhNx . NO los hongos. El tiene que leerse claramente masculino y ella claramente femenina (color, y si hace falta un detalle chico como un moño para ella o algo en la cabeza para el; definir al importar con los 5 colores reales).
- **Especialistas: Gobkit Character Pack Vol.20** (https://gobkit.com/freebies, CC0, rigueados, 7 animaciones), sin el pintor. Orden de nivel 1 a 3: (1) el de casco amarillo; (2) casco naranja con remera amarilla; (3) remera azul con casco celeste.
- **Naturaleza: Ultimate Stylized Nature Pack** (https://quaternius.com/packs/ultimatestylizednature.html , CC0, 63 assets, todo gratis con texturas y normal maps). El agente habia elegido el MegaKit solo porque entendio que Marco lo habia nombrado; el Ultimate trae TODO gratis, asi que va el Ultimate.
- Props: Quaternius Platformer Game Kit (moneda, numeros, carteles). Ventilador: pendiente de decision de Marco (CC-BY pastel con credito, o CC0 simple).
- Ojo de estilo a verificar en el primer import: conejos de Quaternius + obreros de Gobkit + naturaleza Quaternius tienen que verse del mismo mundo (paleta y escala).

- **Props (Marco, 2026-12-19): KayKit, NO el Platformer Game Kit de Quaternius ("es horrible").** Los dos packs de KayKit del contact sheet 4 sirven para lo que haga falta (pads de la tienda, carteles, botones). La moneda, si KayKit no la trae, se resuelve aparte.
- **Ventilador (Marco, 2026-12-19): modelo PROPIO** hecho por Claude en Blender, con la referencia del pastel retro desk fan (antoine1germ) pero SOLO la jaula redonda y las aspas que giran, sin poste ni base. Lo edita Claude, no Marco. Carpeta `0 - Assets\Fan\`.

---

## Dia 1, parte 5: concepts y GDD (2026-12-19, noche)

- **12 concept images** en `Concept\` (PNG 1672x941, Codex `gpt-6.1-sol` medium con `image_gen`, referencias por `view_image`: conejo rubio, conejo de coletas, Gobkit Vol.20, Ultimate Stylized Nature, render del ventilador propio; KayKit en las de pads). Prompts en `Concept\_prompts\` (con logs), previews JPG de 1200 px en `Concept\_previews\`. Las 12 salieron a la primera y ninguna se regenero.
  1 Key art, 2 Cinematica plano 1 (el solo con arboles), 3 Cinematica el vacio, 4 Primer plano de ella, 5 Plano alto de la isla, 6 Pantalla de plegado en iPhone, 7 Lanzamiento con el ventilador, 8 Vuelo con monedas y dedo, 9 Pads de papel, 10 Especialistas, 11 Pads del ventilador, 12 Reencuentro.
  Detalles que no se corrigieron (los resuelve el GDD): en 5, 6 y 10 el conejo a veces sale sin la gorra; el casco del nivel 3 sale azul oscuro; los precios pintados en los pads no son los del GDD; las monedas llevan estrella.
- **Nombres:** el **Biscuit** (conejo rubio, gorra de aviador con antiparras para que se lea varon), ella **Mochi** (coletas menta, vestido lila y moño rosa). Especialistas **Rivet** (nv1), **Ruler** (nv2) y **Skye** (nv3).
- **Decisiones del agente (Marco puede pisarlas):** juego en **horizontal** (landscape) en iPhone e iPad; renderer **Compatibility** (lo exige el Web Export a itch); la honda quedo descartada, lanza el ventilador; balance: vacio de 240 m, rango del ventilador 90 / 140 / 200 / 250 m, eficiencia del avion 0.35 a 0.97, solo se cruza con ventilador nv3; monedas de 1, 3 y 5 segun la distancia; 22 a 30 vuelos en 15 a 25 min; moneda propia hecha en Blender o Xogot Modeler (KayKit no trae).
- **GDD en ingles:** `Documents\Foldable Flight - Build GDD.md` (26 secciones, cinco checkpoints `step-1` a `step-5` en una sola corrida).
