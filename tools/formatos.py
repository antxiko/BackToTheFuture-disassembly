#!/usr/bin/env python3
"""Los formatos de Back to the Future (MSX), leidos de la ROM: calles, ventanas, enemigos, regalos, colores, letras y musica.

Aqui no se ejecuta nada del cartucho: cada funcion transcribe una rutina del listado y lo dice.
"""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORG = 0x4000
with open(os.path.join(RAIZ, "backtothefuture.rom"), "rb") as _f:
    ROM = _f.read()

N_RONDAS = 9


def B(d, n=1):
    return ROM[d - ORG:d - ORG + n]


def b(d):
    return ROM[d - ORG]


def W(d):
    return ROM[d - ORG] | ROM[d - ORG + 1] << 8


def ronda(k):
    """Lo que lee 0x4103-0x411D: k = 0 es la demostracion y 1 a 9 las rondas."""
    p = 0x468A + 4 * k
    d = W(p) + 3
    tramos = []
    while b(d) != 0xFF:
        tramos.append(b(d))
        d += 1
    return {"lista": W(p) + 3, "tramos": tramos, "color_b": b(p + 2), "color_c": b(p + 3)}


def tramo(n):
    """Un tramo de calle (0x47E5): filas de cielo, filas de dibujo, ancho, dibujo y las puertas (fila, columna)."""
    d = W(0x47E5 + 2 * n)
    p, puertas = d + 5, []
    while b(p) != 0xFF:
        puertas.append((b(p), b(p + 1)))
        p += 2
    return {"dir": d, "cielo": b(d), "alto": b(d + 1), "ancho": b(d + 2), "dibujo": W(d + 3), "puertas": puertas,
            "fin": p + 1}


N_TRAMOS = (0x480D - 0x47E5) // 2


def calle(k):
    """La calle entera de la ronda k en caracteres, 18 filas por el ancho, y sus puertas [fila, columna, tipo]
    (0x45D5 la mide y apunta las puertas; 0x51DB pinta cada tramo y 0x457B el suelo)."""
    r = ronda(k)
    ancho = sum(tramo(t)["ancho"] for t in r["tramos"])
    f = [[0x20] * ancho for _ in range(18)]
    puertas, x, cabina = [], 0, None
    for n in r["tramos"]:
        t = tramo(n)
        if n == 0x12:
            cabina = x
        for i in range(t["alto"]):
            for c in range(t["ancho"]):
                f[t["cielo"] + i][x + c] = b(t["dibujo"] + i * t["ancho"] + c)
        puertas += [[a, x + c, 0] for a, c in t["puertas"]]
        x += t["ancho"]
    for c in range(ancho):                                             # el suelo, como cae al empezar la ronda
        for i in range(5):
            f[13 + i][c] = b(0x459A + 5 * ((c - tramo(r["tramos"][0])["ancho"] - 1) % 6) + i)
    return {"filas": f, "ancho": ancho, "puertas": puertas, "torre": cabina, **r}


def puerta(estado):
    """Los 4x3 caracteres de una puerta: 0 cerrada, 1 y 2 abriendose, 3 abierta (0x4E94, 0x4E78)."""
    return [list(B(0x4E94 + 16 * estado + 4 * i, 4)) for i in range(3)]


def esconde(puertas, puntos_altos, puntos_medios):
    """Que puerta esconde a cada uno: 0x5D88 con los dos bytes altos de los puntos. Devuelve (primero, segundo)."""
    n = len(puertas)
    a = puntos_altos % n
    c = (puntos_medios + 7 & 0xFF) % n
    if c == a:
        c = (c + 1) % n
    return a, c


def colores(fuente, k):
    """0x71BD: los caracteres marcados en 0x7263 cambian el 5 y el 7 por los dos colores de la ronda, uno en las lineas
    pares y otro en las impares."""
    t = bytearray(B(fuente, 0x800))
    r = ronda(k)
    for ch in range(256):
        if not b(0x7263 + ch // 8) & 0x80 >> ch % 8:
            continue
        for i in range(8):
            c = r["color_c"] if i % 2 == 0 else r["color_b"]
            v = t[ch * 8 + i]
            if v & 15 in (5, 7):
                v = v & 0xF0 | c
            elif v >> 4 in (5, 7):
                v = (c << 4 | c >> 4 | (v & 15)) & 0xFF
                # 0x724F: rota C cuatro veces y hace OR con el fondo; C no pasa de 15
            t[ch * 8 + i] = v
    return t


REGS = bytes([0x02, 0xE2, 0x06, 0xFF, 0x03, 0x36, 0x07, 0x00])         # 0x7075 y la pantalla encendida (0x4092)


def vram_ronda(k):
    """La VRAM como la dejan 0x716B y 0x71BD: patrones, colores y sprites, con los nombres a 0xFF."""
    v = bytearray(0x4000)
    v[0x3800:0x4000] = B(0xA000, 0x800)
    v[0x1000:0x1800] = B(0x8000, 0x800)
    v[0x3000:0x3800] = B(0x8800, 0x800)
    c = colores(0x9800, k)
    for t in (0, 0x800):
        v[t:t + 0x800] = B(0x9000, 0x800)
        v[0x2000 + t:0x2800 + t] = c
    v[0x1860:0x1AA0] = b"\xff" * 0x240
    v[0x1B00:0x1B80] = b"\xe0\x00\x00\x00" * 32
    v[0x1B5C] = 0xD0                                                   # 0x70A9: el sprite 23 cierra la lista
    return v


def pon(v, d, datos):
    v[d:d + len(datos)] = datos


def letras(v):
    """0x7521: las letras de las pantallas de texto en los dos primeros tercios."""
    v[0x1860:0x1AA0] = b"\xff" * 0x240
    for t in (0, 0x800):
        pon(v, 0x148 + t, B(0x8148, 0x3C0))
        pon(v, 0x2148 + t, B(0x8948, 0x3C0))


# El juego de letras: los codigos 0x29-0x51, vistos en el dibujo de 0x8148
LETRAS = {0x29 + i: c for i, c in enumerate("0123456789 ABCDEFGHIJKLMNOPQRSTUVWXYZ.,")}
LETRAS[0x50] = "©"


def texto(d, n):
    return "".join(LETRAS.get(c, "<%02X>" % c) for c in B(d, n))
