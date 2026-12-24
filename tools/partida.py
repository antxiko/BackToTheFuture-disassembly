#!/usr/bin/env python3
"""Juega con las teclas y nada mas: un programa que prueba en copias del juego lo que pasaria con cada movimiento y se queda con el mejor.

    j = Jugador(m)        m, una Maquina ya en el bucle (0x4179)
    j.abre(i)             abre la ventana i
    j.lleva(columna)      se pone ahi y espera a que el chico llegue
    j.ronda()             la ronda entera: el chico, la chica y a la puerta del baile
"""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import AIRE, ANCHO, BUCLE, COLUMNA, FASE, TIEMPO  # noqa: E402

ACABA, MUERE, TORRE, OTRA = 0x42D8, 0x448E, 0x62F6, 0x41DE
PINTADO = 0x41C7                                                       # sprites y calle recien subidos
VENTANA = 0x4E6A                                                       # IX = la ventana que se va a pintar
QUIETO, IZQ, DER, SALTO, SALTO_I, SALTO_D, ALTO, ALTO_I, ALTO_D = range(9)
TECLAS = {QUIETO: (), IZQ: ("izquierda",), DER: ("derecha",), SALTO: ("espacio",), SALTO_I: ("espacio", "izquierda"),
          SALTO_D: ("espacio", "derecha"), ALTO: ("espacio", "arriba"), ALTO_I: ("espacio", "arriba", "izquierda"),
          ALTO_D: ("espacio", "arriba", "derecha")}


LETRA = {(): ".", ("izquierda",): "i", ("derecha",): "d", ("espacio",): "S", ("espacio", "izquierda"): "I", ("espacio", "derecha"): "D",
         ("espacio", "arriba"): "A", ("espacio", "arriba", "izquierda"): "Y", ("espacio", "arriba", "derecha"): "E", ("arriba",): "a",
         ("arriba", "izquierda"): "y", ("arriba", "derecha"): "e"}
TECLA = {v: k for k, v in LETRA.items()}


class NoSale(Exception):
    pass


class Jugador:
    def __init__(self, m, camara=None):
        self.m, self.camara, self.fin, self.pensando = m, camara, None, False
        self.pila, self.azar, self.jugado = [], random.Random(1985), []

    # ---------------------------------------------------------------- una vuelta
    def vuelta(self, teclas, de_verdad=True):
        """Una vuelta del bucle con esas teclas. Devuelve False si la vida o la ronda se han acabado."""
        m = self.m
        m.pulsa(*teclas)
        if de_verdad:
            self.jugado.append(LETRA[teclas])
        while True:
            r = m.hasta(BUCLE, ACABA, MUERE, TORRE, OTRA, PINTADO, *((VENTANA,) if de_verdad and self.camara else ()), tope=600)
            if r == VENTANA:
                self.camara.p.ventana((m.z.ix - 0xEE00) // 6, m.mem[m.z.ix + 4])
                continue
            if r == PINTADO:
                if de_verdad and self.camara:
                    self.camara(m)
                continue
            break
        if r != BUCLE:
            self.fin = r
            return False
        return True

    def haz(self, accion, n, de_verdad=False):
        """La accion entera: un salto dura hasta tocar el suelo; lo demas, n vueltas. False si muere."""
        m = self.m
        if accion >= SALTO:
            if not self.vuelta(TECLAS[accion], de_verdad):
                return self.fin in (ACABA, TORRE, OTRA)
            t = tuple(k for k in TECLAS[accion] if k != "espacio")
            while m.mem[AIRE] and not m.mem[FASE]:
                if not self.vuelta(t, de_verdad):
                    return self.fin in (ACABA, TORRE, OTRA)
        else:
            for _ in range(n):
                if not self.vuelta(TECLAS[accion], de_verdad):
                    return self.fin in (ACABA, TORRE, OTRA)
                if m.mem[FASE]:
                    return False
        return not m.mem[FASE]

    # ---------------------------------------------------------------- pensar
    def dist(self, a, b):
        w = self.m.w(ANCHO)
        d = (a - b) % w
        return min(d, w - d)

    def piensa(self, valor, hondo=3, n=6):
        """La mejor accion segun `valor(m)`, mirando `hondo` acciones por delante. None si en todas muere."""
        m = self.m
        acc = [QUIETO, IZQ, DER, SALTO, SALTO_I, SALTO_D] + ([ALTO, ALTO_I, ALTO_D] if m.mem[0xF2B2] else [])

        def mira(h):
            e = m.guarda()
            mejor, cual = None, None
            for a in acc:
                self.fin = None
                if self.haz(a, n):
                    v = valor(m) - (0.2 if a >= SALTO else 0) + (10 ** 6 + h if self.fin else 0)
                    if h > 1 and not self.fin and v < 5000:
                        s = mira(h - 1)[0]
                        v = None if s is None else s + 0.05 * v
                    if v is not None and (mejor is None or v > mejor):
                        mejor, cual = v, a
                m.recupera(e)
            self.fin = None
            return mejor, cual
        self.pensando = True
        r = mira(hondo)[1]
        self.pensando = False
        return r

    def hasta(self, valor, listo, tope=600, hondo=2):
        """Acciones hasta que `listo(m)`. Si se queda sin salida vuelve unas cuantas acciones atras y prueba otro camino: lo jugado al
        final es una sola partida seguida, sin saltos."""
        m, ruido = self.m, 0.0
        atras, fallos = 3, 0
        for _ in range(tope):
            if listo(m) or self.fin:
                return True
            f = valor if not ruido else (lambda m, k=ruido: valor(m) + self.azar.uniform(0, k))
            a = self.piensa(f, hondo)
            if a is None:
                a = self.piensa(f, hondo + 1, 3)
            if a is not None:
                self.pila.append((m.guarda(), self.camara and self.camara.marca(), len(self.jugado)))
                del self.pila[:-60]
                self.haz(a, 6, True)
                if self.fin:
                    return True
                if not m.mem[FASE]:
                    ruido *= 0.9 if ruido > 0.3 else 0
                    continue
            fallos += 1
            if fallos > 60 or not self.pila:
                raise NoSale("sin salida en la columna %d" % m.w(COLUMNA))
            for _ in range(min(atras, len(self.pila))):
                e = self.pila.pop()
            atras = atras % 14 + 2
            ruido = 6.0
            m.recupera(e[0])
            del self.jugado[e[2]:]
            if self.camara:
                self.camara.vuelve(e[1])
        raise NoSale("se acaba el tiempo")

    # ---------------------------------------------------------------- lo que hay que hacer
    def ventana(self, i):
        d = 0xEE00 + 6 * i
        return {"tipo": self.m.mem[d] & 15, "abierta": self.m.mem[d] >> 6 & 1, "fila": self.m.mem[d + 1], "columna": self.m.w(d + 2)}

    def ventanas(self):
        return [self.ventana(i) for i in range(self.m.mem[0xF222])]

    def objeto(self, cual, listo, **k):
        """Pisa al de la gorra roja de la manera que suelta ese objeto (0x5B8C) y lo coge."""
        def valor(m):
            if listo(m):
                return 10 ** 4
            if m.mem[0xF29F] and m.mem[0xF29C] == cual:
                return 3000 - abs(m.mem[0xF299] - 0x78) / 8
            v, d = 0, 0xF100
            while m.mem[d] != 0x80:
                if m.mem[d] == 0 and m.mem[d + 1] & 4:
                    v = 100 - abs(m.mem[d + 3] - 0x78) / 8
                d += 13
            return v
        return self.hasta(valor, listo, **k)

    def zapatilla(self, **k):
        z = self.m.mem[0xF2B2]
        return self.objeto(1, lambda m: m.mem[0xF2B2] > z, **k)

    def abre(self, i, **k):
        if self.ventana(i)["fila"] < 8 and not self.m.mem[0xF2B2]:
            self.zapatilla(tope=2000)
        d, c = 0xEE00 + 6 * i, self.ventana(i)["columna"]
        return self.hasta(lambda m: (10000 if m.mem[d] & 0x40 else 0) - self.dist(m.w(COLUMNA), c), lambda m: m.mem[d] & 0x40, **k)

    def lleva(self, columna, listo, **k):
        return self.hasta(lambda m: -self.dist(m.w(COLUMNA), columna), listo, **k)

    def ronda(self, todas=False, zapatillas=0):
        """La ronda entera. Con `todas` abre todas las ventanas que puede; con `zapatillas` no se va sin llevar esas."""
        m = self.m
        while m.mem[0xF2B2] < zapatillas and m.mem[TIEMPO] > 6 and not self.fin:
            z = m.mem[0xF2B2]
            self.objeto(1, lambda m: m.mem[0xF2B2] > z or m.mem[TIEMPO] <= 6, tope=2000)
        v = self.ventanas()
        if todas:
            faltan = [i for i, x in enumerate(v) if not x["abierta"]]
            while faltan and not self.fin:
                bajas = [i for i in faltan if v[i]["fila"] >= 8]
                i = min(bajas or faltan, key=lambda i: self.dist(m.w(COLUMNA), v[i]["columna"]))
                self.abre(i)
                faltan = [i for i, x in enumerate(self.ventanas()) if not x["abierta"]]
        for t in (2, 3):
            for i, x in enumerate(v):
                if x["tipo"] == t and not self.ventana(i)["abierta"]:
                    self.abre(i)
        self.hasta(lambda m: 0, lambda m: m.mem[0xF273] == 2)
        chica = [x for x in v if x["tipo"] == 3][0]["columna"]
        self.junta(chica, lambda m: m.mem[0xF27D] == 2)
        self.junta(m.w(0xF2B0), lambda m: self.fin)

    def ultima(self):
        """Despues de la 9: buscar al que esta escondido y llevarlo a la torre."""
        m = self.m
        self.abre([i for i, x in enumerate(self.ventanas()) if x["tipo"] == 2][0])
        self.hasta(lambda m: 0, lambda m: m.mem[0xF273] == 2)
        t = (m.w(0xF2BB) + 4) % m.w(ANCHO)
        self.hasta(lambda m: -self.dist(m.w(COLUMNA), t) - 0.3 * self.dist(m.w(0xF275), t), lambda m: self.fin)

    def junta(self, columna, listo):
        """Hace que el chico pase por esa columna: el jugador se pone un poco mas alla, al otro lado."""
        def valor(m):
            w = m.w(ANCHO)
            d = (columna - m.w(0xF275)) % w                            # cuanto le falta al chico hacia la derecha
            t = (columna + (5 if d <= w // 2 else -5)) % w
            return -self.dist(m.w(COLUMNA), t) - 0.3 * self.dist(m.w(0xF275), columna) + (10 ** 4 if listo(m) else 0)
        self.hasta(valor, listo)


def repite(m, jugado, camara=None):
    """Una partida ya jugada, tecla a tecla. Devuelve donde acaba."""
    j = Jugador(m, camara)
    for c in expande(jugado):
        if not j.vuelta(TECLA[c]):
            break
    return j


def comprime(t):
    """"iiiiS.." -> "4iS2." """
    o, i = "", 0
    while i < len(t):
        k = i
        while k < len(t) and t[k] == t[i]:
            k += 1
        o += (str(k - i) if k - i > 1 else "") + t[i]
        i = k
    return o


def expande(t):
    o, n = [], ""
    for c in t:
        if c.isdigit():
            n += c
        elif not c.isspace():
            o += [c] * int(n or 1)
            n = ""
    return o
