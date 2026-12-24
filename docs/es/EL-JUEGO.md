# El juego

En cada calle hay un chico y una chica escondidos detrás de las ventanas. Hay que encontrarlos, juntarlos y llevarlos al salón de baile.

![la ronda 1 entera](../imagenes/ronda_1.gif)

*La ronda 1 entera. La juega un programa que prueba, vuelve atrás y solo pulsa teclas (`tools/partida.py`).*

Está basado en la película, pero la ROM no nombra a nadie. Que el protagonista sea Marty, y la pareja sus padres, George y Lorraine, es suposición nuestra.

## Una ronda

1. **Abrir ventanas**, saltando delante de ellas. En una está el chico y en otra la chica; las demás están vacías.
2. **El chico** se asoma, baja a la calle y te sigue.
3. **La chica** se asoma y espera. Solo baja cuando el chico pasa justo por debajo de su ventana (`baja_la_chica`, 0x5DEE).
4. **Llevarlos a la puerta.** Van hacia donde estés tú, así que hay que ponerse al otro lado de la puerta.

La calle da la vuelta: al llegar al final se vuelve al principio.

## Los controles

| | Teclado | Mando |
|---|---|---|
| andar | izquierda y derecha | izquierda y derecha |
| saltar | barra | cualquiera de los dos botones |
| salto alto, con zapatilla | arriba y barra | arriba y botón |
| pausa, y seguir | STOP | |

El rumbo se decide al saltar: en el aire no se cambia.

## El de la gorra roja

De vez en cuando sale un enemigo rojo. Al pisarlo suelta un objeto, y **cuál es depende de cómo se le pise** (`elige_objeto`, 0x5B8C):

| | Cómo pisarlo | Para qué sirve |
|---|---|---|
| ![lata](../imagenes/anima_objeto_lata.gif) | de frente, con el salto en diagonal | 1.000 puntos |
| ![zapatilla](../imagenes/anima_objeto_zapatilla.gif) | de frente, con el salto en vertical | **salto alto** y puntos dobles. Se guardan; con cada vida se pierde una |
| ![reloj](../imagenes/anima_objeto_reloj.gif) | mirando hacia donde va él, en vertical | más tiempo |
| ![monopatín](../imagenes/anima_objeto_monopatin.gif) | mirando hacia donde va él, en diagonal | ocho segundos cuatro veces más rápido, derribando enemigos con tocarlos |

«De frente» es mirando al lado contrario del que anda él. En cada ronda hay tres zapatillas, un reloj y dos monopatines; pasado ese número, sale una lata.

![la lata](../imagenes/lata_de_bebida.gif) ![la zapatilla](../imagenes/zapatilla.gif) ![el reloj](../imagenes/reloj.gif) ![el monopatín](../imagenes/monopatin.gif)

*Los cuatro. Se ha cambiado la memoria para que el primer enemigo salga ya rojo, y en el del reloj, para que quede poco tiempo.*

## Las ventanas altas

![el salto alto](../imagenes/salto_alto.gif)

*La ronda 4, con una zapatilla puesta a mano.*

Las del segundo piso solo se alcanzan con el salto alto. Si el chico o la chica están en una, **sin zapatilla no hay manera de acabar la ronda**.

## El tiempo y las vidas

![morir](../imagenes/muerte.gif) ![sin tiempo](../imagenes/sin_tiempo.gif)

*Un choque, y el tiempo agotado. En el segundo se ha dejado la barra casi vacía a mano.*

- Hay **65 segundos** por vida.
- Se empieza con **cinco vidas**. Al perder una se sigue en el mismo sitio, con las ventanas abiertas como estaban.
- Hay vida extra a los 10.000, 20.000, 50.000 y 100.000 puntos, y luego cada 100.000 hasta los 900.000.

![vida extra](../imagenes/vida_extra.gif) ![GAME OVER](../imagenes/game_over.gif)

*La vida de los 10.000 puntos, y el final con récord. Los puntos se han puesto a mano.*

## Los puntos

| | Puntos |
|---|---|
| abrir una ventana | 50 |
| pisar a un enemigo | de 70 a 500; con el salto alto, el doble |
| pisar a dos a la vez | 1.000 más |
| pisar a tres o más a la vez | 10.000 más |
| coger un objeto | 1.000, 1.500 o 2.000 |
| coger una fruta escondida | 3.000 |
| acabar la ronda | 1.000 |
| **acabarla con todas las ventanas abiertas** | **10.000** |
| cada trozo de tiempo que sobre | 800 |

![dos a la vez](../imagenes/dos_a_la_vez.gif)

*Dos de un salto. El premio por pisar a tres está leído en el listado; no lo hemos visto en marcha.*

Al llegar al final del juego se paga además 20.000 por cada vida de reserva, 10.000 por zapatilla y 100.000 si se empezó en la ronda 1.
