"""El cartucho ejecutado (tools/maquina.c) contra lo que dice el listado. Hace falta el Python con PIL y numpy, y la ROM de una BIOS
japonesa de MSX1 (variable MSX_BIOS): sin ella, falla."""
import hashlib
import os
import sys
import tempfile
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import escenas as E  # noqa: E402
import formatos as F  # noqa: E402
import partida as J  # noqa: E402
import pinta as P  # noqa: E402
import sonidos as S  # noqa: E402
from maquina import BUCLE, FASE, RONDA, TIEMPO, VIDAS, Maquina, Y  # noqa: E402

M = Maquina()
M.enciende()
M.cuadros(2)
BASE = M.guarda()
JUGADAS = E.lee_jugadas()


def empieza(ronda=1, antes=None):
    M.recupera(BASE)
    M.empieza(ronda, antes)
    return M


def ve(ix):
    return ix.translate(E.NEGRO)


class Pantallas(unittest.TestCase):
    def test_titulo_y_presentacion(self):
        M.recupera(BASE)
        self.assertEqual(ve(M.indices()), ve(P.rapido(M, P.titulo())))
        M.pulsa("espacio")
        self.assertEqual(M.hasta(0x7432), 0x7432)
        M.cuadros(2)
        self.assertEqual(ve(M.indices()), ve(P.rapido(M, P.presenta(1))))

    def test_demostracion(self):
        c = E.demo(M, BASE)
        self.assertEqual((c.vistas, c.distintos), (1555, 0))

    def test_las_diez_calles_enteras(self):
        """Cada calle recorrida de punta a punta: la copia de 0xE800 contra la que sale de los tramos, sin una columna distinta."""
        for k in range(10):
            empieza(k)
            p = P.Pintor(k)
            w = p.calle["ancho"]
            M.pulsa("derecha")
            vistas, mal = set(), 0
            for _ in range(5 * w):
                M.mem[Y], M.mem[TIEMPO] = 0xD0, 13                     # fuera del alcance de los enemigos
                self.assertEqual(M.hasta(E.J.PINTADO), E.J.PINTADO)
                x = M.w(0xF220)
                if x in vistas:
                    continue
                vistas.add(x)
                e = P.estado(M)
                f = p.filas(x, e["ventanas"], e["suelo"])
                mal += sum(bytes(M.vram[0x1860 + 32 * i:0x1880 + 32 * i]) != f[i] for i in range(18))
            self.assertEqual((len(vistas), mal), (w, 0), k)


class Partidas(unittest.TestCase):
    def test_la_partida_entera(self):
        """De la ronda 1 al final con las teclas, sin tocar la memoria y sin perder una vida."""
        o = E.entera(M, BASE)
        self.assertEqual(o["distintos"], 0)
        self.assertGreater(o["vistas"], 25000)
        self.assertEqual([r[0] for r in o["rondas"]], list(range(1, 11)))
        self.assertEqual([r[1] for r in o["rondas"]], [J.ACABA] * 8 + [J.OTRA, J.TORRE])
        self.assertEqual(o["rondas"][-1][2], 123970)
        self.assertEqual(o["puntos"], 123970 + 8 * 20000 + 5 * 10000 + 100000)
        self.assertEqual(o["acaba"], 0x5FC6)                           # despues del final, el titulo

    def test_las_escenas(self):
        for n in ("ronda_1", "lata_de_bebida", "zapatilla", "reloj", "monopatin", "salto_alto", "uvas", "manzana", "saltador", "lanzador",
                  "nube", "dos_a_la_vez", "en_lo_alto", "vida_extra", "game_over"):
            c, _ = E.graba(M, BASE, n, JUGADAS[n])
            self.assertEqual(c.distintos, 0, n)

    def test_todas_las_ventanas(self):
        """La ronda 1 con las diez abiertas: 10.000 puntos y 800 por cada punto de TIME."""
        E.monta(M, BASE, "ronda_1")
        J.repite(M, JUGADAS["ronda_1"])
        a, t = M.puntos(), M.mem[TIEMPO]
        self.assertEqual((M.mem[0xF2B5], M.mem[0xF222]), (10, 10))
        M.pulsa()
        M.hasta(0x40F5, tope=5000)
        self.assertEqual(M.puntos() - a, 10000 + 800 * t)

    def test_en_lo_alto_del_salto(self):
        E.monta(M, BASE, "en_lo_alto")
        J.repite(M, JUGADAS["en_lo_alto"])
        a, t = M.puntos(), M.mem[TIEMPO]
        self.assertNotEqual(M.mem[0xF206], 0)
        self.assertEqual(M.mem[0xF296], 0)
        M.pulsa()
        M.hasta(0x40F5, tope=5000)
        self.assertEqual(M.puntos() - a, 3000 + 1000 + 800 * t)

    def test_objetos(self):
        for n, d in (("lata_de_bebida", 0), ("zapatilla", 1), ("reloj", 2), ("monopatin", 3)):
            E.monta(M, BASE, n)
            z, t = M.mem[0xF2B2], M.mem[TIEMPO]
            cogido = []
            j = J.Jugador(M)
            for c in J.expande(JUGADAS[n]):
                a = M.puntos(), M.mem[0xF29C], M.mem[0xF29F]
                j.vuelta(J.TECLA[c])
                if a[2] and not M.mem[0xF29F] and M.puntos() > a[0]:
                    cogido.append((a[1], M.puntos() - a[0]))
            self.assertIn((d, (1000, 1500, 2000, 2000)[d]), cogido, n)
            self.assertEqual(M.mem[0xF2B2] - z, int(d == 1))
            if d == 2:
                self.assertGreater(M.mem[TIEMPO], t)


class Reglas(unittest.TestCase):
    def test_time(self):
        """Trece puntos de 280 vueltas y otra tanda con la barra vacia: 3.920 vueltas, a una por cuadro."""
        empieza()
        n, c = 0, M.cuadro
        while not M.mem[FASE]:
            M.mem[Y] = 0xD0
            M.hasta(BUCLE)
            n += 1
        self.assertEqual((n, M.cuadro - c), (3920, 3920))

    def test_cinco_vidas(self):
        empieza()
        n = 0
        while M.hasta(0x448E, 0x5FC6, tope=6000) == 0x448E:
            n += 1
        self.assertEqual(n, 5)

    def test_el_monopatin_no_salva_de_bolas_ni_coches(self):
        for n, tipo in (("monopatin_y_bolas", 4), ("monopatin_y_coche", 5)):
            E.monta(M, BASE, n)
            j = J.Jugador(M)
            for c in J.expande(JUGADAS[n]):
                if not j.vuelta(J.TECLA[c]) or M.mem[FASE]:
                    break
            self.assertEqual((M.mem[FASE] > 0, M.mem[0xF2A8]), (True, 1), n)
            d, cerca = 0xF100, []
            while M.mem[d] != 0x80:
                if abs(M.mem[d + 3] - 0x78) < 16:
                    cerca.append(M.mem[d])
                d += 13
            self.assertIn(tipo, cerca, n)

    def test_el_monopatin_si_salva_de_los_demas(self):
        empieza(1)
        E.monopatin_puesto(M)
        for _ in range(1000):
            M.hasta(BUCLE)
        self.assertEqual(M.mem[FASE], 0)                               # mil vueltas quieto: 70 por cada gorra que choca con el
        self.assertGreaterEqual(M.puntos(), 700)
        self.assertEqual(M.puntos() % 10, 0)

    def test_donde_se_esconden(self):
        """El chico, por las decenas y centenas de millar; la chica, por los miles y las centenas; el de la ultima parte, por las centenas."""
        for ronda, puntos in ((1, 0), (2, 47300), (3, 123456), (6, 999999)):
            empieza(ronda, lambda m: m.pon_puntos(puntos))
            t = [M.mem[0xEE00 + 6 * i] for i in range(M.mem[0xF222])]
            s = "%06d" % puntos
            p = F.calle(ronda)["puertas"]
            self.assertEqual((t.index(2), t.index(3)), F.esconde(p, int(s[:2], 16), int(s[2:4], 16)), (ronda, puntos))
        for centenas in (0, 3, 9):
            empieza(9, lambda m: m.pon_puntos(5000 + 100 * centenas))
            M.z.pc = 0x41DE
            M.hasta(BUCLE)
            self.assertEqual([M.mem[0xEE00 + 6 * i] for i in range(15)].index(2), centenas + 1)

    def test_las_zapatillas_pasan_de_ronda_y_se_pierden_al_morir(self):
        empieza(1, lambda m: m.mem.__setitem__(0xF2B2, 3))
        self.assertEqual(M.mem[0xF2B2], 3)
        self.assertEqual(M.hasta(0x448E, tope=6000), 0x448E)
        self.assertEqual(M.mem[0xF2B2], 2)

    def test_menu_de_rondas(self):
        """Solo con SELECT, arriba, izquierda y la barra, y solo hasta la 6."""
        for t, r in ((("espacio", "select", "arriba", "izquierda"), 0x7469), (("espacio", "select"), 0x40C5), (("espacio", "arriba", "izquierda"), 0x40C5)):
            M.recupera(BASE)
            M.pulsa(*t)
            self.assertEqual(M.hasta(0x7469, 0x40C5), r, t)
        self.assertEqual(E.menu(M, BASE).distintos, 0)                 # baja hasta la 6 y vuelve a la 1

    def test_empezar_mas_adelante_quita_los_cien_mil(self):
        for salto, premio in ((0, 100000), (1, 0)):
            empieza(9)
            M.mem[0xF2B6], M.mem[0xF2B2], M.mem[VIDAS] = salto, 0, 0
            M.z.pc = 0x6103
            self.assertEqual(M.hasta(0x5FC6, tope=5000), 0x5FC6)
            self.assertEqual(M.puntos(), premio)

    def test_pausa(self):
        empieza()
        M.pulsa("stop")
        self.assertEqual(M.hasta(0x4451), 0x4451)
        M.pulsa()
        M.cuadros(300)
        self.assertEqual((M.w(0xF233), M.mem[0xF2AC]), (279, 1))       # ni TIME ni la musica avanzan
        M.pulsa("stop")
        M.cuadros(5)
        M.pulsa()
        self.assertEqual(M.hasta(BUCLE), BUCLE)
        self.assertEqual(M.mem[0xF2AC], 0)

    def test_record_igualado(self):
        """Con los mismos puntos que el record, 20.000, tambien dice que es record."""
        for p, r in ((20000, 0x67FF), (19990, 0x44BA)):
            empieza()
            M.pon_puntos(p)
            M.mem[VIDAS] = 0
            self.assertEqual(M.hasta(0x67FF, 0x44BA, tope=6000), r)

    def test_tope_de_puntos(self):
        empieza(1, lambda m: m.pon_puntos(999950))
        M.mem[0xF2A7] = 0
        M.z.sp -= 2
        M.pw(M.z.sp, BUCLE)
        M.z.d, M.z.e, M.z.pc = 0x30, 0x00, 0x4F62
        M.hasta(BUCLE)
        self.assertEqual(M.puntos(), 999999)

    def test_nadie_lee_el_estornudo(self):
        """Ni el estornudo, ni el relleno, ni la rutina de 0x6B3C, en la demostracion y la partida entera."""
        n = Maquina()                                                  # la misma maquina, recien encendida
        n.enciende()
        n.cuadros(2)
        b = n.guarda()
        E.demo(n, b)
        E.entera(n, b)
        self.assertFalse([a for a in range(0x4004, 0x401B) if n.leido[a]])
        self.assertFalse([a for a in range(0x6B3C, 0x6B43) if n.visto[a]])
        self.assertFalse([a for a in range(0x7D68, 0x8000) if n.leido[a]])
        self.assertFalse([a for a in range(0xB400, 0xC000) if n.leido[a]])
        self.assertGreater(sum(n.visto[a] for a in _ins()), 4300)      # de las 4.767 instrucciones del listado


def _ins():
    import re
    with open(os.path.join(RAIZ, "src", "backtothefuture.asm"), encoding="utf-8") as f:
        return [int(m.group(1), 16) for m in re.finditer(r"^\t(?!def)[^;\n]*;([0-9a-f]{4})", f.read(), re.M)]


class Volcados(unittest.TestCase):
    """Los otros volcados no se distribuyen: el [a2] se hace aqui cambiando el unico byte que cuenta."""

    def test_un_byte_mal_y_no_hay_final(self):
        for rom, vueltas in ((F.ROM, 255), (F.ROM[:0x2328] + b"\x85" + F.ROM[0x2329:], None)):
            m = Maquina(rom)
            m.enciende()
            m.empieza(9)
            m.z.pc = 0x62F6
            n = 0
            while m.hasta(0x6328, 0x6103, tope=600) == 0x6328 and n < 1000:
                n += 1
            self.assertEqual(m.z.pc == 0x6103, vueltas is not None)
            if vueltas:
                self.assertEqual(n, vueltas)
        Maquina()


class Sonido(unittest.TestCase):
    def test_piezas(self):
        d = {n: (len(c), v) for n, (c, v) in ((n, S.captura(d)) for n, d in S.PIEZAS)}
        self.assertEqual(len(d), 16)
        self.assertEqual(d["musica_juego"][1], 3)
        self.assertEqual(d["musica_final"][0], 1300)
        self.assertEqual([n for n, v in d.items() if v[1] is not None], ["musica_juego"])

    def test_la_demostracion_es_muda(self):
        M.recupera(BASE)
        M.hasta(BUCLE)
        M.sonidos()
        M.hasta(0x5FC6)
        self.assertEqual({v & 15 for _, r, v in M.sonidos() if r in (8, 9, 10)}, {0})


class Imagenes(unittest.TestCase):
    def test_se_repiten(self):
        """Las imagenes de work/web salen iguales al hacerlas otra vez."""
        import contextlib
        import io

        import imagenes as I
        with tempfile.TemporaryDirectory() as d, contextlib.redirect_stdout(io.StringIO()):
            I.imagenes(d)
            for n in os.listdir(d):
                with open(os.path.join(d, n), "rb") as a, open(os.path.join(RAIZ, "work", "web", n), "rb") as b:
                    self.assertEqual(hashlib.sha1(a.read()).digest(), hashlib.sha1(b.read()).digest(), n)


if __name__ == "__main__":
    unittest.main()
