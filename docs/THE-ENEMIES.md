# The enemies

The game does not name them: the names here are ours, from how they look. They all come in from the side you are facing and head for you. You stomp on them by landing on top; touching them any other way kills you.

| | | Points |
|---|---|---|
| ![cap](imagenes/anima_gorra.gif) | **The one in the cap.** Walks straight on | 70 |
| ![red cap](imagenes/anima_gorra_rojo.gif) | **The same one, in red.** Drops an object. He is number 14 of each life, and then one in every ten | 70 |
| ![jumper](imagenes/anima_saltador.gif) | **The jumper.** Walks, and jumps every half second | 150 |
| ![plane](imagenes/avion.png) | **The plane.** Flies over, dives diagonally and climbs again | 200 |
| ![thrower](imagenes/anima_lanzador.gif) | **The ball thrower.** Goes back and forth across the screen | 300 |
| ![ball](imagenes/bola.png) | **The ball.** Moves twice as fast as whoever throws it. **It cannot be stomped on** | |
| ![car](imagenes/coche.png) | **The car.** Fast and straight. **It cannot be stomped on** | |
| ![cloud](imagenes/nube.png) | **The cloud.** Drops lightning when it is going to land on you. The cloud itself does nothing | |
| ![lightning](imagenes/anima_rayo.gif) | **The lightning.** Comes straight down | 500 |

![stomping](imagenes/gorra.gif) ![the jumper](imagenes/saltador.gif) ![the plane](imagenes/avion.gif)

![the thrower](imagenes/lanzador.gif) ![the cloud](imagenes/nube.gif) ![the cars](imagenes/coches.gif)

*To show them all, the game was started in the round where each appears; in the plane one the player also has a shoe, and in the cars one the list of enemies was moved forward.*

![the plane's flight](imagenes/anima_avion.gif)

*The plane's whole pass, with the player standing in the centre, not drawn.*

## Who comes out, and when

Each round has a written list. Every line says how long it lasts and how often each kind comes out (`linea_de_enemigos`, 0x548F). At the end, the last three are repeated.

The four sprites of the enemies in the street keep swapping places (`rota_enemigos`, 0x5AAB). The MSX cannot draw more than four sprites on the same line; this way, if there are too many, **they all flicker instead of one disappearing**.
