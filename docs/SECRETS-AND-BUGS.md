# Secrets and bugs

## The round menu, and the clue

![the secret menu](imagenes/menu_rondas.gif)

On the title screen, hold **SELECT, up, left and space** together: a menu lets you start in any round from 1 to 6 (`elige_ronda`, 0x7451).

![the sign in round 3](imagenes/cartel_ronda_3.png)

*A sign in round 3.*

**The clue is in the game itself**: "SEL", an arrow pointing up and left, and a drawing of the space bar. It only appears in that round.

Anyone who starts beyond round 1 goes without the 100,000 points of the ending (0x612A).

## A sneeze in the header

Right after the first bytes of the cartridge there are 23 that are not read in the whole game (0x4004). They are a text in Japanese:

> ヘックション ! カゼ ヒイチマッタゼ !
>
> **Achoo! I've gone and caught a cold!**

## Two pieces of fruit per round

![the grapes](imagenes/uvas.gif) ![the apple](imagenes/manzana.gif)

In every street there are invisible **grapes and an apple**, worth 3,000 points each. They appear after passing three times through an exact point in the air (0x48DA). The maps in [THE ROUNDS](THE-ROUNDS.html) show where they are.

With the normal jump you can only reach the grapes of round 1 and the apples of rounds 5 and 8. The others need the shoe.

## The score says where they hide

![a window](imagenes/anima_ventana.gif)

It is not random: it comes from the digits of the score when the round starts (`esconde_a_los_dos`, 0x5D63). As the game always starts at zero, **in round 1 the boy is always behind the first window and the girl behind the eighth**, counting from the dance hall to the right.

In the last part, the hiding place is the hundreds digit plus one.

## Finishing at the very top

![at the top of the jump](imagenes/en_lo_alto.gif)

If the couple reach the door just when you are **at the very top of a jump**, you get 3,000 more points (0x42E4). In a normal jump that moment lasts two frames, a thirtieth of a second.

## The skateboard does not save you from everything

![the skateboard and the balls](imagenes/monopatin_y_bolas.gif) ![the skateboard and a car](imagenes/monopatin_y_coche.gif)

*With the skateboard set by hand, in rounds 4 and 3.*

While you ride it, enemies are knocked out by touch. **Cars and balls are not: they kill all the same** (`choca_de_cerca`, 0x5B4B). Whether it is on purpose, we do not know.

## Rounds the shoe does not reach

In rounds 4, 7 and 9, during a whole life without stomping on anyone, **no red enemy comes out**: the shoe has to be brought from before. In round 7, three of the five windows are high. This was measured always facing right; stomping on enemies may change it.

## A dump that hangs

Three dumps of this cartridge are going around.

- **The one on this site.**
- **The one marked [a]** only changes the last byte, which nobody reads.
- **The one marked [a2] is bad.** One changed byte at 0x6328 breaks the loop of the final scene: **the game hangs with the car on screen and the ending is never reached**.

There is also a fan patch called "BiFi Level Fix". We have not found any level bug for it to fix. What it does is extend the secret menu to round 9, give a fixed nine shoes and remove the instruction that takes lives away; this last one has been read, not tried.

## Smaller things

- **It writes to the BIOS**: when changing sides it tries to store a 2 at 0x0003, which is read-only memory (0x4A9A). Nothing happens. It looks like a mistyped address.
- **One register too many**: at start-up it sends fifteen values to the sound chip from a list of fourteen. The last one is the first byte of the program that follows (0x6BC4).
