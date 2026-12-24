# Los enemigos

El juego no les pone nombre: los de aquí son nuestros, por su aspecto. Todos entran por el lado al que miras y van hacia ti. Se les pisa cayendo encima; tocarlos de otra manera mata.

| | | Puntos |
|---|---|---|
| ![gorra](../imagenes/anima_gorra.gif) | **El de la gorra.** Anda recto | 70 |
| ![gorra roja](../imagenes/anima_gorra_rojo.gif) | **El mismo, en rojo.** Suelta un objeto. Es el número 14 de cada vida, y luego uno de cada diez | 70 |
| ![saltador](../imagenes/anima_saltador.gif) | **El saltador.** Anda y da un salto cada medio segundo | 150 |
| ![avión](../imagenes/avion.png) | **El avión.** Pasa por arriba, se lanza en diagonal y vuelve a subir | 200 |
| ![lanzador](../imagenes/anima_lanzador.gif) | **El que tira bolas.** Va y viene por la pantalla | 300 |
| ![bola](../imagenes/bola.png) | **La bola.** Va al doble de velocidad que quien la tira. **No se puede pisar** | |
| ![coche](../imagenes/coche.png) | **El coche.** Rápido y recto. **No se puede pisar** | |
| ![nube](../imagenes/nube.png) | **La nube.** Suelta un rayo cuando va a caerte encima. Ella no hace nada | |
| ![rayo](../imagenes/anima_rayo.gif) | **El rayo.** Baja recto | 500 |

![pisar](../imagenes/gorra.gif) ![el saltador](../imagenes/saltador.gif) ![el avión](../imagenes/avion.gif)

![el lanzador](../imagenes/lanzador.gif) ![la nube](../imagenes/nube.gif) ![los coches](../imagenes/coches.gif)

*Para verlos a todos se ha empezado en la ronda donde sale cada uno; en el del avión se lleva además una zapatilla, y en el de los coches se ha adelantado la lista de enemigos.*

![el vuelo del avión](../imagenes/anima_avion.gif)

*La pasada entera del avión, con el jugador quieto en el centro, sin dibujar.*

## Quién sale y cuándo

Cada ronda tiene una lista escrita. Cada línea dice cuánto dura y cada cuánto sale cada tipo (`linea_de_enemigos`, 0x548F). Al llegar al final se repiten las tres últimas.

Los cuatro sprites de los enemigos de la calle se cambian el sitio sin parar (`rota_enemigos`, 0x5AAB). El MSX no puede dibujar más de cuatro sprites en una misma línea; así, si sobran, **parpadean todos en lugar de desaparecer uno**.
