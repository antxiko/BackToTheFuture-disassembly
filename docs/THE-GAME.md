# The game

In every street a boy and a girl are hidden behind the windows. You have to find them, bring them together and take them to the dance hall.

![round 1 in full](imagenes/ronda_1.gif)

*Round 1 in full. It is played by a program that tries, goes back and only presses keys (`tools/partida.py`).*

It is based on the film, but the ROM names nobody. That the hero is Marty, and the couple his parents, George and Lorraine, is our guess.

## A round

1. **Open windows** by jumping in front of them. The boy is behind one and the girl behind another; the rest are empty.
2. **The boy** leans out, comes down to the street and follows you.
3. **The girl** leans out and waits. She only comes down when the boy walks right under her window (`baja_la_chica`, 0x5DEE).
4. **Take them to the door.** They walk towards you, so you have to stand on the far side of it.

The street goes round: from the end you come back to the start.

## The controls

| | Keyboard | Joystick |
|---|---|---|
| walk | left and right | left and right |
| jump | space | either button |
| high jump, with a shoe | up and space | up and button |
| pause, and resume | STOP | |

The direction is set when you jump: it cannot be changed in the air.

## The one in the red cap

Now and then a red enemy comes along. Stomp on him and he drops an object, and **which one depends on how you do it** (`elige_objeto`, 0x5B8C):

| | How to stomp on him | What it does |
|---|---|---|
| ![can](imagenes/anima_objeto_lata.gif) | face to face, jumping diagonally | 1,000 points |
| ![shoe](imagenes/anima_objeto_zapatilla.gif) | face to face, jumping straight up | **high jump** and double points. They are kept; each life lost takes one |
| ![clock](imagenes/anima_objeto_reloj.gif) | facing the way he walks, straight up | more time |
| ![skateboard](imagenes/anima_objeto_monopatin.gif) | facing the way he walks, diagonally | eight seconds at four times the speed, knocking enemies out by touch |

"Face to face" means facing the opposite way to the one he walks. Each round has three shoes, one clock and two skateboards; after those, you get a can.

![the can](imagenes/lata_de_bebida.gif) ![the shoe](imagenes/zapatilla.gif) ![the clock](imagenes/reloj.gif) ![the skateboard](imagenes/monopatin.gif)

*All four. The memory was changed so that the first enemy is already red and, in the clock one, so that little time is left.*

## The high windows

![the high jump](imagenes/salto_alto.gif)

*Round 4, with a shoe set by hand.*

Those on the second floor can only be reached with the high jump. If the boy or the girl is in one, **without a shoe there is no way to finish the round**.

## Time and lives

![dying](imagenes/muerte.gif) ![out of time](imagenes/sin_tiempo.gif)

*A crash, and time running out. In the second, the bar was left almost empty by hand.*

- You have **65 seconds** per life.
- You start with **five lives**. After losing one you go on from the same place, with the windows open as they were.
- There is an extra life at 10,000, 20,000, 50,000 and 100,000 points, and then every 100,000 up to 900,000.

![extra life](imagenes/vida_extra.gif) ![GAME OVER](imagenes/game_over.gif)

*The 10,000-point life, and the end with a high score. The points were set by hand.*

## The points

| | Points |
|---|---|
| opening a window | 50 |
| stomping on an enemy | from 70 to 500; with the high jump, double |
| two at once | 1,000 more |
| three or more at once | 10,000 more |
| picking up an object | 1,000, 1,500 or 2,000 |
| picking up hidden fruit | 3,000 |
| finishing the round | 1,000 |
| **finishing it with every window open** | **10,000** |
| each piece of time left | 800 |

![two at once](imagenes/dos_a_la_vez.gif)

*Two in one jump. The prize for three has been read in the listing; we have not seen it happen.*

At the end of the game you also get 20,000 for each spare life, 10,000 for each shoe and 100,000 if you started in round 1.
