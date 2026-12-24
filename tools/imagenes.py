#!/usr/bin/env python3
"""Las imagenes quietas y las animaciones, dibujadas desde la ROM sin ejecutar el juego (tools/pinta.py, tools/formatos.py).

Uso: imagenes.py [carpeta]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import pinta as P  # noqa: E402
import vdp  # noqa: E402
from PIL import Image  # noqa: E402

PAL = vdp.PALETA
CIELO = (128, 128, 136)                                               # un gris: hay sprites azules, blancos y negros
CUADRO = 1000 / 60
S = 0xA000


def spr(n):
    return S + 8 * n


def pantalla(v):
    return P.imagen(P.indices(v)).convert("RGB")


def sprite(im, d, x, y, color):
    """Un sprite de 16x16 de la ROM."""
    b = F.B(d, 32)
    for f in range(16):
        w = b[f] << 8 | b[f + 16]
        for c in range(16):
            if w & 0x8000 >> c and 0 <= x + c < im.width and 0 <= y + f < im.height:
                im.putpixel((x + c, y + f), PAL[color])


def capas(lista, fondo=CIELO, ancho=16, alto=16):
    """[(direccion, x, y, color)], el primero encima."""
    im = Image.new("RGB", (ancho, alto), fondo)
    for d, x, y, c in reversed(lista):
        sprite(im, d, x, y, c)
    return im


def amplia(im, k):
    return im.resize((im.width * k, im.height * k), Image.NEAREST)


def tira(ims, k=6, sep=4, fondo=CIELO):
    o = Image.new("RGB", (sum(i.width + sep for i in ims) + sep, max(i.height for i in ims) + 2 * sep), fondo)
    x = sep
    for i in ims:
        o.paste(i, (x, sep))
        x += i.width + sep
    return amplia(o, k)


def gif(ruta, ims, cuadros, k=6):
    """Un GIF en bucle; `cuadros`, lo que dura cada imagen en cuadros del MSX."""
    ims = [amplia(i, k).convert("P", palette=Image.ADAPTIVE, colors=32) for i in ims]
    if isinstance(cuadros, int):
        cuadros = [cuadros] * len(ims)
    t, d = 0, []
    for c in cuadros:
        a = round(t * CUADRO / 10)
        t += c
        d.append(10 * max(round(t * CUADRO / 10) - a, 2))
    ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=d, loop=0, disposal=1)


# ------------------------------------------------------------------ las calles
def caracteres(v, filas, tercio=None):
    """Una rejilla de caracteres con los dibujos y los colores de esa VRAM; las filas de la calle van en la pantalla desde la 3."""
    im = Image.new("RGB", (8 * len(filas[0]), 8 * len(filas)))
    px = im.load()
    for y, l in enumerate(filas):
        t = 0x800 * ((y + 3) // 8) if tercio is None else tercio
        for x, n in enumerate(l):
            for i in range(8):
                p, c = v[t + n * 8 + i], v[0x2000 + t + n * 8 + i]
                for b in range(8):
                    px[8 * x + b, 8 * y + i] = PAL[c >> 4 if p & 0x80 >> b else c & 15]
    return im


def filas_calle(k, estados=None):
    c = F.calle(k)
    f = [bytearray(l) for l in c["filas"]]
    for i, (a, x, _) in enumerate(c["puertas"]):
        for j, l in enumerate(F.puerta(estados[i] if estados else 0)):
            for q in range(4):
                f[a + j][(x + q) % c["ancho"]] = l[q]
    return f, c


def regalos(k):
    """Los dos de 0x48DA: (dibujo, color, columna en la calle, Y). La X en pantalla es 8 x (columna - (jugador - 15)), y la pantalla
    empieza en jugador - 14: cae un caracter a la derecha de su columna."""
    d = 0x48DA + 8 * k
    return [(0x8780, 13, F.W(d), 8 * F.b(d + 2)), (0x8740, 8, F.W(d + 4), 8 * F.b(d + 6))]


def calle(k, fruta=True):
    f, c = filas_calle(k)
    im = caracteres(F.vram_ronda(k), f)
    if fruta and k:
        for d, col, x, y in regalos(k):
            for q, cc in ((d + 32, 1), (d, col)):
                sprite(im, q, 8 * ((x + 1) % c["ancho"]), y - 24, cc)
    x = 8 * (F.tramo(c["tramos"][0])["ancho"] + 15 + 1)                 # 0x45B8: el jugador, al empezar
    sprite(im, spr(0x24), x + 8, 0x85 - 24, 6)
    sprite(im, spr(0x20), x + 8, 0x85 - 24, 15)
    return im


def plegada(im, ancho=1040, sep=6):
    n = -(-im.width // ancho)
    if n == 1:
        return im
    o = Image.new("RGB", (ancho, n * (im.height + sep) - sep), (0, 0, 0))
    for i in range(n):
        o.paste(im.crop((i * ancho, 0, min((i + 1) * ancho, im.width), im.height)), (0, i * (im.height + sep)))
    return o


# ------------------------------------------------------------------ los personajes
def jugador(n):
    a, b = F.B(0x4C1C + 2 * n, 2)
    return capas([(spr(a), 0, 0, 15), (spr(b), 0, 0, 6)])


def uno(n, color):
    return capas([(spr(n), 0, 0, color)])


def objeto(n, color, borde):
    return capas([(spr(n), 0, 0, color), (spr(n + 4), 0, 0, borde)])


def fruta(d, color):
    return capas([(d, 0, 0, color), (d + 32, 0, 0, 1)])


def ventana(n, ronda=1):
    return caracteres(F.vram_ronda(ronda), F.puerta(n))


def imagenes(d):
    def g(n, im):
        im.save(os.path.join(d, n + ".png"))
        print("%-28s %d x %d" % (n + ".png", im.width, im.height))

    g("titulo", pantalla(P.titulo()))
    g("menu_rondas", pantalla(P.menu(1)))
    g("presenta_1", pantalla(P.presenta(1)))
    for k in range(10):
        im = calle(k)
        n = "calle_%d" % k if k else "calle_demo"
        g(n, im)
        g(n + "_peq", plegada(im))
    f, c = filas_calle(3)
    x = sum(F.tramo(t)["ancho"] for t in c["tramos"][:c["tramos"].index(0x0B)])
    g("cartel_ronda_3", amplia(caracteres(F.vram_ronda(3), f).crop((8 * x - 16, 56, 8 * x + 104, 112)), 4))
    g("jugador", tira([jugador(n) for n in (0, 2, 3, 6, 8, 10, 1, 4, 5, 7, 9, 11)]))
    g("chico", tira([uno(0xDC, 12)] + [uno(n, 12) for n in (0x60, 0x64, 0x68, 0x6C)]))
    g("chica", tira([uno(0xD8, 13)] + [uno(n, 13) for n in (0x70, 0x74, 0x78, 0x7C)]))
    g("ultimo_personaje", tira([capas([(0x8580, 0, 0, 14)])] + [capas([(0x85A0 + 32 * i, 0, 0, 14)]) for i in range(4)]))
    for n, l in (("enemigo_gorra", [(0x80, 4), (0x84, 4), (0x88, 4), (0x8C, 4)]), ("enemigo_gorra_rojo", [(0x80, 6), (0x84, 6)]),
                 ("enemigo_saltador", [(0x80, 12), (0x84, 12)]), ("enemigo_lanzador", [(0xB4, 12), (0xB8, 12), (0xBC, 12), (0xC0, 12)]),
                 ("bola", [(0xC4, 6)]), ("coche", [(0xC8, 13), (0xCC, 13)]), ("nube", [(0xA8, 14)]), ("rayo", [(0xD0, 10), (0xD4, 11)]),
                 ("avion", [(n, 10) for n in range(0x90, 0xA8, 4)])):
        g(n, tira([uno(*x) for x in l]))
    g("objetos", tira([objeto(0xE0, 4, 15), objeto(0xE8, 6, 1), objeto(0xF0, 12, 1), objeto(0xF8, 10, 1)]))
    g("frutas", tira([fruta(0x8780, 13), fruta(0x8740, 8)]))
    g("corazones", tira([uno(0x48, 8), uno(0x4C, 8)]))
    g("rotulos", tira([capas([(q, 0, 0, 10)]) for q in (0x8660, 0x8680, 0xA580)]))
    g("ventana", tira([ventana(n) for n in range(4)], 4))
    v = F.vram_ronda(0)
    F.letras(v)
    g("letras", amplia(caracteres(v, [range(0x29 + 24 * i, 0x29 + 24 * i + 24) for i in range(4)], 0), 3))
    v = F.vram_ronda(1)
    g("caracteres_calle", amplia(caracteres(v, [range(32 * i, 32 * i + 32) for i in range(8)], 0), 3))
    g("caracteres_abajo", amplia(caracteres(v, [range(32 * i, 32 * i + 32) for i in range(8)], 0x1000), 3))
    # lo que queda en los dibujos sin usarse: "shimasu!" y ocho fichas con su propio numero
    g("sin_usar_shimasu", amplia(caracteres(v, [range(0xAA, 0xAE)], 0x1000), 8))
    g("sin_usar_fichas", amplia(caracteres(v, [[0xF8, 0xFA, 0xFC, 0xFE], [0xF9, 0xFB, 0xFD, 0xFF]], 0x1000), 6))
    g("sprites", todos())
    im = Image.new("RGB", (48, 16), (0, 0, 0))
    for x, q, c in ((0, 0x8700, 10), (16, 0x8620, 15), (32, 0x8640, 15)):
        sprite(im, q, x, 0, c)
    g("coche_final", amplia(im, 6))

    # animaciones, al ritmo del listado
    def a(n, ims, c, k=6):
        gif(os.path.join(d, n + ".gif"), ims, c, k)
        print("%-28s %d imagenes" % (n + ".gif", len(ims)))
    a("anima_jugador", [jugador(4), jugador(5)], 3)
    a("anima_jugador_monopatin", [con_monopatin(9, c) for c in (10, 11)], 2)
    a("anima_chico", [uno(0x68, 12), uno(0x6C, 12)], 4)
    a("anima_chica", [uno(0x78, 13), uno(0x7C, 13)], 4)
    a("anima_ultimo", [capas([(0x85E0, 0, 0, 14)]), capas([(0x8600, 0, 0, 14)])], 4)
    a("anima_gorra", [uno(0x88, 4), uno(0x8C, 4)], 5)
    a("anima_gorra_rojo", [uno(0x88, 6), uno(0x8C, 6)], 5)
    a("anima_lanzador", [uno(0xBC, 12), uno(0xC0, 12)], 5)
    a("anima_saltador", salto_enemigo(), 1, 4)
    a("anima_avion", avion(), 1, 3)
    a("anima_rayo", [uno(0xD0, 11), uno(0xD0, 10)], 2)
    a("anima_ventana", [ventana(n) for n in range(4)], [24, 12, 12, 40], 4)
    for n, q, c, b in (("lata", 0xE0, 4, 15), ("zapatilla", 0xE8, 6, 1), ("reloj", 0xF0, 12, 1), ("monopatin", 0xF8, 10, 1)):
        a("anima_objeto_" + n, [objeto(q, c, b), Image.new("RGB", (16, 16), CIELO)], 8)
    a("anima_uvas", [fruta(0x8780, 13), Image.new("RGB", (16, 16), CIELO)], 8)
    a("anima_manzana", [fruta(0x8740, 8), Image.new("RGB", (16, 16), CIELO)], 8)
    a("anima_corazones", [tira([uno(0x48, c), uno(0x4C, c)], 1) for c in (8, 9)], 4)


def con_monopatin(n, color):
    """0x5D37: el monopatin (0xF8) en Y = 0x8F, con el jugador en 0x84."""
    a, b = F.B(0x4C1C + 2 * n, 2)
    return capas([(spr(a), 0, 0, 15), (spr(b), 0, 0, 6), (spr(0xF8), 0, 0x8F - 0x84, color)], alto=24)


def salto_enemigo():
    """El tipo 1 (0x5828): 30 vueltas andando y el salto de 0x587F, sin moverse de sitio para verlo."""
    o, y, d = [], 0, 0
    for i in range(30):
        d = i // 5 & 1
        o.append((y, d))
    for i in range(28):
        v = F.b(0x587F + i)
        y += v - 256 if v & 0x80 else v
        o.append((y, 0))
    return [capas([(spr(0x88 + 4 * e), 0, 34 + a, 12)], alto=52) for a, e in o]


def avion():
    """El tipo 2 (0x5A3E) hacia la derecha con el jugador quieto en X = 0x78: baja en diagonal, sube y se va."""
    o, x, y, f = [], 0, 50, 0
    while x < 0xF6:
        if f == 0 and 0x85 - y >= abs(x - 0x7F):
            f = 1
        elif f == 1:
            y += 2
            if 0x85 - 8 < y:
                f = 2
        elif f == 2:
            y -= 2
            if y < 40:
                f = 3
        o.append((x, y, f))
        x += 2
    return [capas([(spr(0x9C + 4 * (0 if f == 3 else f)), a, b - 32, 10)], ancho=256, alto=120) for a, b, f in o]


def todos():
    """Los 64 sprites de 0xA000, en blanco."""
    im = Image.new("RGB", (16 * 18 + 2, 4 * 18 + 2), CIELO)
    for n in range(64):
        sprite(im, S + 32 * n, 2 + n % 16 * 18, 2 + n // 16 * 18, 15)
    return amplia(im, 3)


if __name__ == "__main__":
    c = sys.argv[1] if len(sys.argv) > 1 else "work/web"
    os.makedirs(c, exist_ok=True)
    imagenes(c)
