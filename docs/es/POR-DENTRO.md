# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `backtothefuture.rom` (32.768 bytes, sha1 `1a6a751334c663fbfdf93f617a7d779f76f488ce`):

    make comprueba    # el sha256 del volcado
    make              # trazado, listado, reensamblado byte a byte y comprobaciones
    make test         # las pruebas (las del juego necesitan gcc y una BIOS de MSX)
    make imagenes     # las imágenes de la web (necesita PIL)
    make gif          # los GIF
    make musica       # los MP3 (necesita lameenc)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes del cartucho | 32.768 |
| de ellos, código | 9.917 |
| y datos, con nombre | 22.851 |
| bytes sin identificar | 0 |
| instrucciones | 4.767 |
| instrucciones comentadas | 2.458 (51,6 %) |
| rutinas y etiquetas | 507 |

La partida entera, de la ronda 1 al final, dibujada desde la ROM y comparada con la memoria de vídeo del cartucho ejecutado: 29.104 pantallas, 0 puntos distintos. Todo está medido en nuestro emulador, no en un MSX.

## Una calle que no se acaba

El jugador no se mueve del centro: se mueve la calle. El programa la tiene montada en la memoria, con 24 columnas de más a cada lado de lo que se ve (`pinta_calle`, 0x4522). Al andar la corre entera un carácter y, cuando hace falta, añade un tramo por el borde.

Las diez calles están hechas con solo **20 tramos** que se repiten: el salón, tres casas, árboles, vallas, nubes, la torre... La lista de cada una lleva delante la dirección del último tramo y detrás la del primero. Así **la calle da la vuelta en los dos sentidos** sin que el programa tenga que mirar si ha llegado al final (0x46B2).

La primera fila no se ve: lleva las marcas de dónde empieza y acaba cada tramo.

## Un cielo por ronda

Los dibujos son los mismos en todas. Al empezar cada ronda, el programa busca dos azules en los caracteres marcados y los cambia por los dos colores de esa ronda, uno en las líneas pares y otro en las impares (`pinta_colores`, 0x71BD). Por eso el cielo es de rayas.

## Hasta trece a la vez

Cada enemigo son trece bytes, y caben trece: tres por la calle, cuatro volando y lo que sueltan. Dos tablas dicen qué rutina los crea y cuál los mueve, según su tipo (0x5695 y 0x57F1).

## La memoria

| Zona | Qué hay |
|---|---|
| 0x4000-0x4003 | la cabecera |
| 0x4004-0x401A | el estornudo |
| 0x401B-0x7FFF | el programa, los textos, las músicas y las calles |
| 0x8000-0xBFFF | los dibujos y el relleno |
