#!/usr/bin/env python3
"""Los GIF jugados. Cada escena se juega con las teclas (tools/partida.py las busca y se quedan apuntadas en tools/jugadas.txt); al
repetirla, en cada vuelta se lee el estado del juego, se pinta la pantalla desde la ROM (tools/pinta.py) y se compara, punto a punto, con lo
que hay en la VRAM del cartucho ejecutado. El GIF lleva lo pintado desde la ROM.

Uso: escenas.py busca [escena ...]     busca las teclas que falten
     escenas.py [carpeta] [escena ...] los GIF
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
import pinta as P  # noqa: E402
import partida as J  # noqa: E402
from maquina import BUCLE, COLUMNA, FASE, RONDA, TIEMPO, VIDAS, Maquina  # noqa: E402

JUGADAS = os.path.join(AQUI, "jugadas.txt")
CADA = 3                                                               # una imagen cada tres vueltas
SUBIDO = 0x709A                                                        # el ret de 0x707D: los sprites ya estan en la VRAM
NEGRO = bytes([0, 0]) + bytes(range(2, 256))                           # el 0 (transparente) y el 1 son el mismo negro


class Camara:
    """Pinta desde la ROM, coteja con la maquina y guarda."""

    def __init__(self, pintor=None, cada=CADA):
        self.p, self.cada = pintor, cada
        self.n = self.distintos = self.vistas = 0
        self.t, self.fin = [], None

    def __call__(self, m, v=None, rotulos=(), siempre=False):
        if v is None:
            v = self.p.juego(P.estado(m), rotulos)
        ix = P.rapido(m, v)
        self.vistas += 1
        a, b = ix.translate(NEGRO), m.indices().translate(NEGRO)
        if a != b:
            self.distintos += sum(x != y for x, y in zip(a, b))
        if self.n % self.cada == 0 or siempre:
            self.t.append((m.cuadro, ix))
        self.n += 1
        self.fin = m.cuadro + 1

    def guarda(self, ruta, espera=60):
        from vdp import Gif
        g = Gif()
        for (c, ix), (s, _) in zip(self.t, self.t[1:] + [(self.fin + espera, None)]):
            g.pon(P.imagen(ix), max(s - c, 1))
        g.guarda(ruta)
        print("%-24s %4d imagenes, %5.1f s, %5d KB; cotejadas %d pantallas, %d puntos distintos" % (
            os.path.basename(ruta), len(g), sum(g.durs) / 1000, os.path.getsize(ruta) // 1024, self.vistas, self.distintos), flush=True)
        return self.distintos


# ------------------------------------------------------------------ lo que se busca en cada una
def monopatin_puesto(m):
    m.mem[0xF2A8], m.mem[0xF270] = 1, 1
    m.pw(0xF2A9, 4000)


def linea_de_coches(m):
    m.pw(0xF26B, 0x5325)                                               # la cuarta linea de la ronda 3: solo coches
    m.mem[0xF269] = m.mem[0xF26A] = 1
    m.mem[0xF236] = 24                                                 # y el reloj de salidas, cerca de la suya


def monopatin_y_linea_de_coches(m):
    monopatin_puesto(m)
    linea_de_coches(m)


def primero_rojo(m):
    m.mem[0xF2A0] = 1


def espera(n, seguir=False):
    def f(j):
        for _ in range(n):
            if not j.vuelta(()):
                break
    return f


def coge(cual, despues=40, corre=False):
    """Pisar al de la gorra roja como hace falta para que suelte ese objeto (0 lata, 1 zapatilla, 2 reloj, 3 monopatin) y cogerlo."""
    def f(j):
        m = j.m
        t, z, q = m.mem[TIEMPO], m.mem[0xF2B2], [m.puntos(), False]

        def lata(m):                                                   # habia una y ya no, y hay 1.000 puntos mas
            if q[1] and not m.mem[0xF29F] and 1000 <= m.puntos() - q[0] < 1300:
                return True
            if not j.pensando:
                q[:] = [m.puntos(), m.mem[0xF29F] and m.mem[0xF29C] == 0]
            return False
        listo = {0: lata,
                 1: lambda m: m.mem[0xF2B2] > z, 2: lambda m: m.mem[TIEMPO] > t, 3: lambda m: m.mem[0xF2A8]}[cual]
        j.objeto(cual, listo, tope=300)
        sigue(j, despues, corre)
    return f


def sigue(j, n, corre=False):
    """Unas vueltas mas sin morirse."""
    c = len(j.jugado)
    j.hasta(lambda m: j.dist(m.w(COLUMNA), j.c0) if corre else 0, lambda m: len(j.jugado) - c >= n)


def fruta(k):
    def f(j):
        m, r = j.m, 0xF300 + k
        x, y = m.w(0xF306 + 2 * k), m.mem[0xF30A + k]
        j.hasta(lambda m: (5000 if m.mem[r] else 20 * (3 - m.mem[0xF302 + k])) - j.dist(m.w(COLUMNA), x), lambda m: m.mem[r])
        j.hasta(lambda m: 0, lambda m: m.mem[r] == 2)
        p = m.puntos()
        j.hasta(lambda m: 5000 if m.puntos() >= p + 3000 else -abs(m.mem[0xF299] - 0x78) / 8, lambda m: m.puntos() >= p + 3000)
        sigue(j, 30)
    return f


def pisa(tipo, n=1, despues=30):
    """Pisa n de ese tipo: se sabe porque desaparece de la lista y suben los puntos."""
    vale = {0: 70, 1: 150, 2: 200, 3: 300, 7: 500}[tipo]

    def f(j):
        m = j.m
        for _ in range(n):
            p = [m.puntos()]

            def ya(m):
                return m.puntos() - p[0] in (vale, 2 * vale, vale + 70, vale + 140)

            def listo(m):
                if ya(m):
                    return True
                p[0] = m.puntos()                                      # lo que se haya pisado por el camino no cuenta
                return False

            def cerca(m):
                d, v = 0xF100, -40
                while m.mem[d] != 0x80:
                    if m.mem[d] == tipo:
                        v = max(v, -abs(m.mem[d + 3] - 0x78) / 8)
                    d += 13
                return v
            j.hasta(lambda m: 5000 if ya(m) else cerca(m), listo)
        sigue(j, despues)
    return f


def dos(j):
    m = j.m
    j.hasta(lambda m: 5000 if m.mem[0xF2B9] else 0, lambda m: m.mem[0xF2B9], tope=1500, hondo=3)
    sigue(j, 80)


def alta(j):
    v = j.ventanas()
    i = min((i for i, x in enumerate(v) if x["fila"] < 8), key=lambda i: j.dist(j.m.w(COLUMNA), v[i]["columna"]))
    j.abre(i)
    sigue(j, 40)


def en_lo_alto(j):
    """La ronda 1, acabandola justo en lo mas alto de un salto: 3.000 puntos (0x42E4)."""
    m = j.m
    v = j.ventanas()
    for t in (2, 3):
        i = [i for i, x in enumerate(v) if x["tipo"] == t][0]
        j.abre(i)
    j.hasta(lambda m: 0, lambda m: m.mem[0xF273] == 2)
    j.junta([x for x in v if x["tipo"] == 3][0]["columna"], lambda m: m.mem[0xF27D] == 2)

    b = m.w(0xF2B0)

    def valor(m):
        t = b + (5 if (b - m.w(0xF275)) % m.w(0xF224) <= m.w(0xF224) // 2 else -5)
        return -j.dist(m.w(COLUMNA), t) - 0.3 * j.dist(m.w(0xF275), b) - (10 ** 7 if j.fin else 0)
    j.hasta(valor, lambda m: j.dist(m.w(0xF275), b) <= 3 and not m.mem[0xF206] and j.dist(m.w(COLUMNA), b) < 12)
    e = m.guarda()
    for k in range(60):                                                # cuantas vueltas esperar antes de saltar para que coincida
        m.recupera(e)
        n = len(j.jugado)
        j.fin = None
        if all(j.vuelta(()) for _ in range(k)) and j.vuelta(("espacio",)):
            while m.mem[0xF206] and not m.mem[FASE] and j.vuelta(()):
                pass
        if j.fin and m.mem[0xF206] and m.mem[0xF296] == 0:
            return
        del j.jugado[n:]
    raise J.NoSale("no ha acabado en lo alto")


ESC = {
    # nombre: (ronda, lo que se cambia en la memoria al empezar, lo que se hace, lo que sale despues)
    "ronda_1": (1, None, lambda j: j.ronda(True), "recuento"),
    "ronda_2": (2, None, lambda j: j.ronda(), "recuento"),
    "lata_de_bebida": (1, primero_rojo, coge(0), None),
    "zapatilla": (1, primero_rojo, coge(1), None),
    "reloj": (1, lambda m: (primero_rojo(m), m.mem.__setitem__(TIEMPO, 4)), coge(2), None),
    "monopatin": (1, primero_rojo, coge(3, 200, True), None),
    "salto_alto": (4, lambda m: m.mem.__setitem__(0xF2B2, 1), alta, None),
    "uvas": (1, None, fruta(0), None),
    "manzana": (1, lambda m: m.mem.__setitem__(0xF2B2, 1), fruta(1), None),
    "gorra": (1, None, pisa(0, 3), None),
    "saltador": (2, None, pisa(1, 1), None),
    "avion": (6, lambda m: m.mem.__setitem__(0xF2B2, 1), pisa(2, 1), None),
    "lanzador": (4, None, pisa(3, 1), None),
    "nube": (7, None, pisa(7, 1), None),
    "coches": (3, linea_de_coches, lambda j: sigue(j, 260), None),
    "dos_a_la_vez": (2, None, dos, None),
    "en_lo_alto": (1, None, en_lo_alto, "recuento"),
    "vida_extra": (1, lambda m: m.pon_puntos(9950), pisa(0, 1, 90), None),
    "muerte": (1, None, espera(2000), None),
    "sin_tiempo": (1, lambda m: (m.mem.__setitem__(TIEMPO, 0), m.pw(0xF233, 90)), espera(600), None),
    "monopatin_y_coche": (3, monopatin_y_linea_de_coches, espera(2000), None),
    "monopatin_y_bolas": (4, monopatin_puesto, espera(500), None),
    "game_over": (1, lambda m: (m.mem.__setitem__(VIDAS, 0), m.pon_puntos(23450)), espera(2000), "record"),
}


def lee_jugadas():
    o = {}
    if os.path.exists(JUGADAS):
        with open(JUGADAS, encoding="utf-8") as f:
            for l in f:
                n, _, t = l.strip().partition(" ")
                if n:
                    o[n] = t
    return o


def monta(m, base, n):
    """La partida puesta en su ronda y con lo que cambia la escena."""
    m.recupera(base)
    ronda, poke, _, _ = ESC[n]
    m.empieza(ronda)
    if poke:
        poke(m)
        m.repinta()


def busca(nombres):
    m = Maquina()
    m.enciende()
    base = m.guarda()
    for n in nombres or ESC:
        if not nombres and n in lee_jugadas():
            continue
        for k in range(12):
            monta(m, base, n)
            j = J.Jugador(m)
            j.azar.seed(k)
            j.p0, j.c0 = m.puntos(), m.w(COLUMNA)
            try:
                for _ in range(5 * k):
                    j.vuelta(())
                ESC[n][2](j)
                break
            except J.NoSale as x:
                print("   ", n, k, x, flush=True)
        else:
            print(n, "NO SALE", flush=True)
            continue
        q = lee_jugadas()
        q[n] = J.comprime("".join(j.jugado))
        with open(JUGADAS, "w", encoding="utf-8", newline="\n") as f:
            for a, b in q.items():
                f.write("%s %s\n" % (a, b))
        print(n, len(j.jugado), "vueltas", flush=True)


def recuento(m, c):
    """Desde el final de la ronda hasta la siguiente: "COMPLETED", los premios y el tiempo."""
    c.cada, c.n = 2, 0
    while m.hasta(SUBIDO, 0x40F5) == SUBIDO:
        c(m, rotulos=((11, 12, 0x439E, 9),))


def record(m, c):
    """"GAME OVER" y, letra a letra, que hay record (0x44A0-0x44C5)."""
    assert m.hasta(SUBIDO) == SUBIDO
    r, n = [(11, 11, 0x73F9, 9)], 0

    def pinta(n):
        e = dict(P.estado(m), vidas=0)                                 # 0x449E ya ha puesto cuatro, pero no las pinta
        c(m, c.p.juego(e, r + [(9, 3, 0x44F0, n)]), siempre=True)
    while True:
        q = m.hasta(0x44EA, 0x44BE, 0x5FC6)
        if q == 0x44EA:
            n += 1
            pinta(n)
        elif q == 0x44BE and n:
            pinta(n)
            m.hasta(0x5FC6)
            c.fin = m.cuadro
            return


def graba(m, base, n, jugado):
    monta(m, base, n)
    c = Camara(P.Pintor(m.mem[RONDA]))
    c.p.pintadas = {}
    j = J.repite(m, jugado, c)
    m.pulsa()
    {"recuento": recuento, "record": record}.get(ESC[n][3], lambda *_: None)(m, c)
    return c, j


def demo(m, base):
    m.recupera(base)
    c = Camara()
    c(m, P.titulo(), siempre=True)
    assert m.hasta(BUCLE) == BUCLE
    c.t[-1] = (m.cuadro - 180, c.t[-1][1])                             # de los 12 segundos del titulo, tres
    c.p = P.Pintor(0)
    while m.hasta(J.PINTADO, 0x5FC6) == J.PINTADO:
        c(m)
    return c


def menu(m, base):
    """La seleccion de ronda: SELECT, arriba e izquierda con la barra; el cursor baja hasta la 6 y vuelve a la 1."""
    m.recupera(base)
    c = Camara()
    m.pulsa("espacio", "select", "arriba", "izquierda")
    assert m.hasta(0x7469) == 0x7469
    m.pulsa()
    assert m.hasta(0x7491) == 0x7491
    for k in (1, 2, 3, 4, 5, 6, 1):
        m.cuadros(26)
        assert m.mem[RONDA] == k
        c(m, P.menu(k), siempre=True)
        m.pulsa("abajo")
        m.cuadros(4)
        m.pulsa()
    return c


ENTERA = os.path.join(AQUI, "partida_entera.txt")


def entera(m, base, carpeta=None, rondas=("7", "10")):
    """La partida entera, de la ronda 1 al final, sin tocar la memoria y sin perder una vida. Todo se coteja; se guardan los GIF de la ronda
    7, de la ultima parte, de la escena del rayo y de los mensajes. Devuelve el resumen."""
    m.recupera(base)
    m.empieza(1)
    o = {"rondas": [], "distintos": 0, "vistas": 0}

    def guarda(c, n):
        o["distintos"] += c.distintos
        o["vistas"] += c.vistas
        if carpeta and n:
            c.guarda(os.path.join(carpeta, n + ".gif"))
    with open(ENTERA, encoding="utf-8") as f:
        jugado = [l.split() for l in f if l.strip()]
    p = None
    for r, t in jugado:
        if r != "10":
            p = P.Pintor(m.mem[RONDA])
            p.pintadas = {}
        c = Camara(p)
        j = J.repite(m, t, c)
        m.pulsa()
        o["rondas"].append((int(r), j.fin, m.puntos(), m.mem[0xF2B5], m.mem[0xF222], m.mem[0xF2B2], m.mem[VIDAS], m.mem[TIEMPO], len(j.jugado)))
        if j.fin == J.ACABA:
            recuento(m, c)
        guarda(c, {"7": "ronda_7", "10": "ultima_parte"}.get(r))
        if j.fin != J.TORRE:
            assert m.hasta(BUCLE, tope=5000) == BUCLE
    e = P.estado(m)
    c = Camara(cada=2)
    assert m.hasta(0x6326) == 0x6326
    for v in P.escena_final(e["columna"], e["puntos"], e["record"], e["vidas"], p.cuales(e), e["suelo"], e["tiempo"]):
        assert m.hasta(SUBIDO) == SUBIDO
        c(m, v)
    guarda(c, "escena_final")
    c = Camara(cada=6)
    n, k = m.mem[0xF2B7], 0
    for v in P.final(e["puntos"], e["record"], e["vidas"], e["zapatillas"], True, n, e["tiempo"]):
        q = m.hasta(0x62EF, 0x5FC6)
        if q != 0x62EF:
            break
        c(m, v)
        k += 1
    o["cuadros_final"], o["acaba"] = k, m.hasta(0x62EF, 0x5FC6)
    o["puntos"] = m.puntos()
    guarda(c, "final")
    return o


def main():
    a = sys.argv[1:]
    if a and a[0] == "busca":
        return busca(a[1:])
    d = a[0] if a else "work/web"
    q = lee_jugadas()
    m = Maquina()
    m.enciende()
    m.cuadros(2)
    base = m.guarda()
    mal = 0
    for n in a[1:] or ["demo", "menu_rondas"] + list(q):
        if n in ("demo", "menu_rondas"):
            c = (demo if n == "demo" else menu)(m, base)
        elif n in ESC:
            c, _ = graba(m, base, n, q[n])
        else:
            continue
        mal += c.guarda(os.path.join(d, n + ".gif"))
    if not a[1:] or "entera" in a[1:]:
        o = entera(m, base, d)
        mal += o["distintos"]
        print(o)
    print("en total, %d puntos distintos" % mal)


if __name__ == "__main__":
    main()
