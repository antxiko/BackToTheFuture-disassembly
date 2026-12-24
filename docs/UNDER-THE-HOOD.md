# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `backtothefuture.rom` (32,768 bytes, sha1 `1a6a751334c663fbfdf93f617a7d779f76f488ce`):

    make comprueba    # the sha256 of the dump
    make              # trace, listing, byte-for-byte rebuild and checks
    make test         # the tests (the game ones need gcc and an MSX BIOS)
    make imagenes     # the site's pictures (needs PIL)
    make gif          # the GIFs
    make musica       # the MP3s (needs lameenc)
    make web          # the pages, with Jekyll

## The figures

| | |
|---|---|
| bytes of the cartridge | 32,768 |
| of them, code | 9,917 |
| and data, named | 22,851 |
| unidentified bytes | 0 |
| instructions | 4,767 |
| commented instructions | 2,458 (51.6%) |
| routines and labels | 507 |

The whole game, from round 1 to the ending, drawn from the ROM and compared with the video memory of the cartridge running: 29,104 screens, 0 pixels of difference. Everything has been measured in our emulator, not on an MSX.

## A street that never ends

The player never leaves the centre: the street moves. The program keeps it built in memory, with 24 extra columns on each side of what is seen (`pinta_calle`, 0x4522). As you walk it shifts the whole thing one character and, when needed, adds a stretch at the edge.

The ten streets are made from just **20 stretches** that repeat: the hall, three houses, trees, fences, clouds, the tower... The list of each one has the address of the last stretch in front and that of the first behind. That way **the street goes round in both directions** without the program having to check whether it has reached the end (0x46B2).

The first row is not seen: it holds the marks of where each stretch starts and ends.

## A sky for each round

The drawings are the same in all of them. At the start of each round, the program looks for two blues in the marked characters and changes them for the two colours of that round, one on the even lines and the other on the odd ones (`pinta_colores`, 0x71BD). That is why the sky is striped.

## Up to thirteen at once

Each enemy takes thirteen bytes, and there is room for thirteen: three in the street, four flying and whatever they drop. Two tables say which routine creates them and which one moves them, by kind (0x5695 and 0x57F1).

## The memory

| Area | What is there |
|---|---|
| 0x4000-0x4003 | the header |
| 0x4004-0x401A | the sneeze |
| 0x401B-0x7FFF | the program, the texts, the music and the streets |
| 0x8000-0xBFFF | the drawings and the padding |
