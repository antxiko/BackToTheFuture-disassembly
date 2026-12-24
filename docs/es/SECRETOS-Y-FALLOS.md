# Secretos y fallos

## El menú de rondas, y la pista

![el menú secreto](../imagenes/menu_rondas.gif)

En el título, apretar a la vez **SELECT, arriba, izquierda y la barra**: sale un menú para empezar en cualquier ronda de la 1 a la 6 (`elige_ronda`, 0x7451).

![el cartel de la ronda 3](../imagenes/cartel_ronda_3.png)

*Un cartel de la ronda 3.*

**La pista está en el propio juego**: «SEL», una flecha hacia arriba a la izquierda y el dibujo de la barra. Solo sale en esa ronda.

Quien empieza más allá de la ronda 1 se queda sin los 100.000 puntos del final (0x612A).

## Un estornudo en la cabecera

Justo detrás de los primeros bytes del cartucho hay 23 que no se leen en toda la partida (0x4004). Son un texto en japonés:

> ヘックション ! カゼ ヒイチマッタゼ !
>
> **¡Achís! ¡Me he resfriado!**

## Dos frutas por ronda

![las uvas](../imagenes/uvas.gif) ![la manzana](../imagenes/manzana.gif)

En cada calle hay **unas uvas y una manzana** invisibles, de 3.000 puntos. Salen al pasar tres veces por un punto exacto del aire (0x48DA). Dónde están se ve en los mapas de [LAS RONDAS](LAS-RONDAS.html).

Con el salto normal solo se alcanzan las uvas de la ronda 1 y las manzanas de la 5 y la 8. Para las demás hace falta la zapatilla.

## Dónde se esconden lo dicen los puntos

![una ventana](../imagenes/anima_ventana.gif)

No es al azar: sale de las cifras del marcador al empezar la ronda (`esconde_a_los_dos`, 0x5D63). Como la partida empieza siempre con cero, **en la ronda 1 el chico está siempre en la primera ventana y la chica en la octava**, contando desde el salón hacia la derecha.

En la última parte, el escondite es la cifra de las centenas más uno.

## Acabar en lo más alto

![en lo alto del salto](../imagenes/en_lo_alto.gif)

Si la pareja llega a la puerta justo cuando estás **en lo más alto de un salto**, hay 3.000 puntos más (0x42E4). En un salto normal ese momento dura dos cuadros, una trigésima de segundo.

## El monopatín no salva de todo

![el monopatín y las bolas](../imagenes/monopatin_y_bolas.gif) ![el monopatín y un coche](../imagenes/monopatin_y_coche.gif)

*Con el monopatín puesto a mano, en las rondas 4 y 3.*

Subido en él, los enemigos se van con tocarlos. **Los coches y las bolas, no: matan igual** (`choca_de_cerca`, 0x5B4B). Si es a propósito, no lo sabemos.

## Rondas donde no llega la zapatilla

En las rondas 4, 7 y 9, durante una vida entera sin pisar a nadie, **no sale ningún enemigo rojo**: la zapatilla hay que traerla de antes. En la 7, tres de las cinco ventanas son altas. Está medido mirando siempre a la derecha; pisando enemigos puede ser distinto.

## Un volcado que se cuelga

De este cartucho circulan tres volcados.

- **El de esta web.**
- **El marcado [a]** solo cambia el último byte, que no lee nadie.
- **El marcado [a2] está mal.** Un byte cambiado en 0x6328 estropea el bucle de la escena final: **el juego se cuelga con el coche en pantalla y no se llega nunca al final**.

Hay además un parche de aficionado llamado «BiFi Level Fix». No hemos encontrado ningún fallo de niveles que arregle. Lo que hace es alargar el menú secreto hasta la ronda 9, dar nueve zapatillas fijas y quitar la instrucción que resta vidas; esto último está leído, no probado.

## Cosas menores

- **Escribe en la BIOS**: al cambiar de lado intenta guardar un 2 en 0x0003, que es memoria de solo lectura (0x4A9A). No pasa nada. Parece una dirección mal escrita.
- **Un registro de más**: al arrancar manda quince valores al chip de sonido de una lista de catorce. El último es el primer byte del programa que va detrás (0x6BC4).
