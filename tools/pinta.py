#!/usr/bin/env python3
"""Las pantallas de Back to the Future dibujadas desde la ROM, transcribiendo las rutinas del listado. El juego no se ejecuta aqui: quien
llama da el estado (ronda, columna, ventanas abiertas, puntos, sprites) y esto monta la VRAM y la pinta.

    Pintor(ronda).juego(estado)          una vuelta del juego (0x4179)
    titulo(), menu(ronda), presenta(ronda), escena_final(...), final(...)
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from vdp import PALETA  # noqa: E402

B, pon = F.B, F.pon


def rot(v, fila, col, d, n):
    """0x72EA: n caracteres de la ROM en una fila."""
    pon(v, 0x1800 + 32 * fila + col, B(d, n))


def cifras(v, d, n):
    """0x735A y 0x7342: seis cifras sin los ceros de delante, y la ultima siempre."""
    s = "%06d" % n
    k = len(s) - len(s.lstrip("0"))
    k = min(k, 5)
    pon(v, d, [0x0A if i < k else int(c) for i, c in enumerate(s)])


def marcador(v, puntos, record, vidas, tiempo=None):
    """0x7283. Sin tiempo (titulo y demostracion), la firma."""
    pon(v, 0x1800, [0x0A] * 0x60)
    pon(v, 0x1AA0, [0x09] * 0x60)
    rot(v, 1, 1, 0x72F3, 5)
    rot(v, 1, 14, 0x72F8, 4)
    if tiempo is None:
        rot(v, 22, 1, 0x60F5, 14)
    else:
        rot(v, 22, 1, 0x72FC, 4)
        pon(v, 0x1AC6, [0x0E] * tiempo + [0x09] * (13 - tiempo))       # 0x739A
    for i in range(3):
        rot(v, 21 + i, 19, 0x7300 + 12 * i, 12)
    cifras(v, 0x1832, max(record, puntos))
    cifras(v, 0x1826, puntos)
    n = min(vidas, 6)
    pon(v, 0x1839, [0x0A] * (6 - n) + [0x14] * n)                      # 0x73C6


def sprites(v, datos):
    pon(v, 0x1B00, datos[:0x60])


FUERA = bytes([0xE0, 0, 0, 0]) * 23 + bytes([0xD0, 0, 0, 0])


class Pintor:
    """La VRAM de una ronda. Recuerda lo que el juego va cambiando en los dibujos de sprite."""

    def __init__(self, ronda, k=None):
        self.ronda = ronda
        self.calle = F.calle(ronda)
        self.v = F.vram_ronda(ronda)
        self.fruta = [0, 0]
        self.ultima = False
        self.pintadas = None                                           # por ventana, el ultimo dibujo que ha pedido 0x4E6A

    def ventana(self, i, n):
        """El juego vuelve a pintar una ventana al abrirse o cuando su tramo entra otra vez en la copia: puede ir un dibujo por delante."""
        self.pintadas[i] = n

    def cuales(self, e):
        return e["ventanas"] if self.pintadas is None else [self.pintadas.get(i, 0) for i in range(len(e["ventanas"]))]

    def dibujos(self, e):
        v = self.v
        if e["pisados"] >= 2:                                          # 0x54DF
            pon(v, 0x3D80, B(0x8660 if e["pisados"] == 2 else 0x8680, 32))
        if e["tres_mil"]:                                              # 0x42F0
            pon(v, 0x3D80, B(0xA580, 32))
        for i, (d, f) in enumerate(((0x8780, e["regalos"][0]), (0x8740, e["regalos"][1]))):
            if f == 2 and self.fruta[i] != 2:                          # 0x4990 y 0x49F8
                pon(v, 0x3A00, B(d, 64))
            self.fruta[i] = f
        z = e["zapatillas"]                                            # 0x5CCE
        if z:
            pon(v, 0x3D60, B(0x8548 if z < 2 else 0x8540 if z >= 10 else 0x8500 + 8 * (z - 2), 8))
        if e["ultima"] and not self.ultima:                            # 0x41DE
            pon(v, 0x3EE0, B(0x8580, 32))
            pon(v, 0x3B00, B(0x85A0, 128))
            self.ultima = True

    def filas(self, columna, ventanas, suelo=0, tiempo=0):
        """Las 18 filas de 32 caracteres con el jugador en esa columna: la pantalla empieza 14 a su izquierda. El suelo no da la vuelta
        con la calle: `suelo` dice por que columna de las seis va el borde (0xF21B)."""
        c = self.calle
        w = c["ancho"]
        f = c.get("con") or [bytearray(l) for l in c["filas"]]
        c["con"] = f
        if ventanas != c.get("est"):
            for (a, x, _), n in zip(c["puertas"], ventanas):
                for i, l in enumerate(F.puerta(n)):
                    for j in range(4):
                        f[a + i][(x + j) % w] = l[j]
            c["est"] = list(ventanas)
        x0 = (columna - 14) % w
        o = [bytes((l * 2)[x0:x0 + 32]) for l in map(bytes, f)]
        for i in range(5):
            o[13 + i] = bytes(F.b(0x459A + 5 * ((suelo + j) % 6) + i) for j in range(32))
        return o

    def juego(self, e, rotulos=()):
        v = self.v
        self.dibujos(e)
        marcador(v, e["puntos"], e["record"], e["vidas"], None if e["demo"] else e["tiempo"])
        for i, l in enumerate(self.filas(e["columna"], self.cuales(e), e["suelo"])):
            pon(v, 0x1860 + 32 * i, l)
        if e["demo"]:                                                  # 0x421E
            rot(v, 11, 11, 0x73F9, 9)
        for r in rotulos:
            rot(v, *r)
        sprites(v, e["sprites"])
        return v


def estado(m):
    """Lo que hace falta para pintar, leido de la RAM de tools/maquina.py."""
    r = m.mem
    n = r[0xF222]
    return {"ronda": r[0xF2AF], "columna": m.w(0xF220), # abriendose (bit 5), lo pintado va un dibujo por detras (0x4E0F y 0x4E15)
            "ventanas": [r[0xEE04 + 6 * i] - (r[0xEE00 + 6 * i] >> 5 & 1) for i in range(n)],
            "puntos": m.puntos(), "record": int("%02x%02x%02x" % tuple(r[0xF22B:0xF22E])), "vidas": r[0xF235], "tiempo": r[0xF232],
            "demo": r[0xF231], "suelo": r[0xF21B], "pisados": r[0xF2B8], "tres_mil": r[0xF1C8] < 0xD0, "regalos": (r[0xF300], r[0xF301]), "zapatillas": r[0xF2B2],
            "ultima": r[0xF2BD], "sprites": bytes(r[0xF180:0xF1E0])}


# ------------------------------------------------------------------ las pantallas de texto
def titulo(puntos=0, record=20000, vidas=5, v=None):
    """0x605E."""
    v = v or F.vram_ronda(0)
    pon(v, 0x3800, B(0xA000, 0x800))
    marcador(v, puntos, record, vidas)
    F.letras(v)
    pon(v, 0x400, B(0xA800, 0xC00))                                    # 0x7555
    pon(v, 0x2400, [0x61] * 0x3F8 + [0x11] * 8)
    pon(v, 0x2800, [0x61] * 0x7F8 + [0x11] * 8)
    pon(v, 0x1880, [(0x80 + i) & 255 for i in range(0x180)])           # 0x7591
    rot(v, 17, 1, 0x6097, 18)
    rot(v, 18, 1, 0x60E0, 21)
    rot(v, 19, 19, 0x60A9, 12)
    rot(v, 20, 1, 0x60B5, 31)
    sprites(v, FUERA)
    return v


def presenta(ronda, puntos=0, record=20000, vidas=4, v=None):
    """0x7402."""
    v = v or F.vram_ronda(0)
    F.letras(v)
    marcador(v, puntos, record, vidas, 13)
    rot(v, 9, 7, 0x743A, 18)
    rot(v, 12, 13, 0x744C, 5)
    v[0x1993] = 0x29 + ronda
    sprites(v, FUERA)
    return v


def menu(ronda, record=20000, vidas=5):
    """0x7463 y 0x74E0, con el cursor de 0x74BC."""
    v = F.vram_ronda(0)
    F.letras(v)
    marcador(v, 0, record, vidas, 0)
    rot(v, 5, 8, 0x7510, 17)
    for i in range(6):
        rot(v, 8 + 2 * i, 11, 0x7510, 5)
        v[0x1800 + 32 * (8 + 2 * i) + 17] = 0x2A + i
    s = bytearray(FUERA)
    y = 16 * (ronda - 1) + 0x3B
    d = 8
    s[:8] = bytes([y - 1, 0x98, F.b(0x4C1C + 2 * d), 15, y - 1, 0x98, F.b(0x4C1D + 2 * d), 6])
    sprites(v, s)
    return v


def final(puntos, record, vidas, zapatillas, premio=True, contador=0, tiempo=0, musica=1300, v=None):
    """0x6103-0x6184, cuadro a cuadro: las cuatro lineas, 20.000 por vida, 10.000 por zapatilla, los 100.000 y las gracias. `contador` es
    0xF2B7 y `musica`, los cuadros que dura la del final."""
    v = v or F.vram_ronda(9)
    st = {"p": puntos, "n": contador, "t": 0}
    marcador(v, puntos, record, vidas, tiempo)
    F.letras(v)
    sprites(v, FUERA)

    def espera(c):                                                     # 0x62D1
        for _ in range(c):
            st["n"] += 1
            st["t"] += 1
            pon(v, 0x2300, [0x90 if st["n"] & 2 else 0x60] * 0x80)
            yield v

    def suma(n):
        st["p"] = min(st["p"] + n, 999999)
        marcador(v, st["p"], record, vidas, tiempo)
    for r, c in (((4, 7, 0x626C, 18), 220), ((6, 4, 0x627E, 24), 60), ((8, 2, 0x6296, 27), 60), ((10, 6, 0x62B1, 21), 120)):
        rot(v, *r)
        yield from espera(c)
    for fila, d, icono, n, valor in ((12, 0x6224, 0x95, vidas, 20000), (14, 0x61E4, 0x96, zapatillas, 10000)):
        rot(v, fila, 10, d, 7)
        if n:
            yield from espera(60)
            for i in range(n):
                v[0x1800 + 32 * fila + 18 + i] = icono
                suma(valor)
                yield from espera(20)
        yield from espera(60)
    if premio:
        rot(v, 16, 9, 0x61B1, 14)
        suma(100000)
        yield from espera(60)
    yield from espera(60)
    rot(v, 18, 2, 0x6187, 24)
    rot(v, 19, 13, 0x619F, 18)
    yield from espera(max(musica - st["t"], 1) + 255)


def escena_final(columna, puntos, record, vidas, ventanas, suelo=0, tiempo=0):
    """0x62F6-0x6334: los 255 cuadros del coche y el rayo, uno detras de otro."""
    p = Pintor(9)
    v = p.v
    marcador(v, puntos, record, vidas, tiempo)
    for i, l in enumerate(p.filas(columna, ventanas, suelo)):
        pon(v, 0x1860 + 32 * i, l)
    pon(v, 0x38A0, B(0x8620, 0x120))
    s = bytearray(FUERA)
    s[:28] = B(0x6489, 28)
    for c in range(0xFF, 0, -1):
        if s[1] != 0xEC:                                               # 0x6363
            s[1] = (s[1] + 4) & 255
        s[5], s[9] = (s[1] + 0x10) & 255, (s[1] + 0x20) & 255
        s[3] = 0x0A if c & 1 else 0x09                                 # 0x637A
        if c & 1:
            s[2] = 0x34 if s[2] == 0x30 else 0x30
        for i in range(4):                                             # 0x639A
            q = 12 + 4 * i
            if c & 3 == 3:
                s[q + 2] += 4
                if s[q + 2] >= 0x30:
                    s[q + 2] = 0x24
            s[q + 3] = 6 if c & 1 else 9
        if s[5] >= 0xB4:                                               # 0x63C1
            s[7] = s[11] = c & 15
        if s[5] == 0xB4:                                               # 0x63CB
            for q in (0, 12, 16, 20, 24):
                s[q] = 0x85
        for x, base in ((0xB4, 0x6426), (0xC8, 0x6471)):               # 0x63F3 y 0x643E
            if s[5] == x:
                for t in (0x2000, 0x2800):
                    pon(v, t + 0x100, B(base, 8))
                    pon(v, t + 0x678, B(base + 8, 16))
        if s[5] == 0xD8:                                               # 0x63E7
            s[0] = s[4] = s[8] = 0xC2
        sprites(v, s)
        yield v


# ------------------------------------------------------------------ a imagen
def indices(v, regs=F.REGS, con_sprites=True):
    """Los 256x192 colores. Con la DLL de tools/maquina.c va rapido; sin ella, tools/vdp.py."""
    import vdp
    return bytes(c for f in vdp.tela(bytes(v), regs, con_sprites) for c in f)


def rapido(m, v):
    import ctypes as ct
    o = (ct.c_uint8 * (256 * 192))()
    m.d.pantalla_de(o, bytes(v), bytes(F.REGS), 1)
    return bytes(o)


def imagen(ix, ancho=256):
    from PIL import Image
    im = Image.frombytes("P", (ancho, len(ix) // ancho), bytes(ix))
    im.putpalette([c for p in PALETA for c in p] + [0] * (768 - 48))
    return im
