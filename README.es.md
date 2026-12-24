# Back to the Future - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Back to the Future** (Pony Canyon, 1985) para MSX, un cartucho de 32 KB.

- **100 %** del binario explicado: 9.917 bytes de código y 22.851 de datos con nombre; ni un byte sin asignar.
- **51,6 %** de las instrucciones comentadas, 507 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Las nueve calles enteras, con lo que esconden: [LAS RONDAS](docs/es/LAS-RONDAS.md). Cómo se juega y qué suelta cada enemigo: [EL JUEGO](docs/es/EL-JUEGO.md).
- El menú secreto y la pista que lo delata, el estornudo de la cabecera y otros hallazgos: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX emulado por nosotros.

La web: <https://antxiko.github.io/BackToTheFuture-disassembly/es/>
(en inglés: <https://antxiko.github.io/BackToTheFuture-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `backtothefuture.rom` (sha1 `1a6a7513...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
