"""El listado y los formatos, sin ejecutar el juego y sin numpy ni PIL: lo corre cualquier python3."""
import hashlib
import json
import os
import re
import subprocess
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402


def lee(*p):
    with open(os.path.join(RAIZ, *p), encoding="utf-8") as f:
        return f.read()


ASM, NOTAS = lee("src", "backtothefuture.asm"), lee("src", "backtothefuture.notes")


def instrucciones():
    """[(direccion, texto, comentario)] de lo que el listado da como programa."""
    out = []
    for ln in ASM.splitlines():
        m = re.match(r"^\t([^;]*?)\s*;([0-9a-f]{4})\b(.*)$", ln)
        if m and not m.group(1).startswith("def"):
            out.append((int(m.group(2), 16), re.sub(r"\s+", " ", m.group(1)), m.group(3).strip(" ;")))
    return out


INS = instrucciones()
TXT = {a: t for a, t, _ in INS}


def suma(d):
    """Un salto: (alto, vueltas). Al llegar al 0x80 repite el ultimo valor (0x4B57)."""
    y = n = k = alto = 0
    while True:
        v = F.b(d + k)
        y += v - 256 if v & 0x80 else v
        n += 1
        alto = max(alto, -y)
        if y >= 0:
            return alto, n
        if F.b(d + k + 1) != 0x80:
            k += 1


class Rom(unittest.TestCase):
    def test_volcado(self):
        self.assertEqual(len(F.ROM), 0x8000)
        self.assertEqual(hashlib.sha1(F.ROM).hexdigest(), "1a6a751334c663fbfdf93f617a7d779f76f488ce")

    def test_cabecera_e_init(self):
        self.assertEqual(F.B(0x4000, 4), b"AB\x1b\x40")
        self.assertEqual(TXT[0x401B], "di")

    def test_el_estornudo(self):
        t = F.B(0x4004, 23)
        self.assertEqual(bytes(t).decode("shift_jis"), "ﾍｯｸｼｮﾝ ! ｶｾﾞ ﾋｲﾁﾏｯﾀｾﾞ !")
        self.assertFalse([x for x in INS if re.search(r"\b040(0[4-9a-f]|1[0-9a])h", x[1])])

    def test_los_rellenos(self):
        self.assertEqual(set(F.B(0x7D68, 0x297)), {0x73})
        self.assertEqual(F.b(0x7FFF), 0xFF)
        self.assertEqual(set(F.B(0xB400, 0xC00)), {0x69})


class Listado(unittest.TestCase):
    def test_comentadas(self):
        n = sum(1 for x in INS if x[2])
        self.assertGreater(n / len(INS), 0.5)

    def test_todas_las_rutinas_con_nombre(self):
        sin = set(re.findall(r"^\tcall (?:\w+,)?(L_[0-9A-F]{4})\b", ASM, re.M))
        self.assertEqual(sin, set())

    def test_ni_un_byte_sin_explicar(self):
        for t in ("presupuesto.py",):
            env = dict(os.environ, JUEGO="backtothefuture", TAM="0x8000", ESPEJO="0", W="work", PYTHONIOENCODING="utf-8")
            r = subprocess.run([sys.executable, os.path.join(RAIZ, "tools", t), "work", "src"], cwd=RAIZ, env=env, capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stdout + r.stderr)

    def test_saltos_calculados_en_las_entradas(self):
        """Las tres tablas de rutinas estan enteras en el trazado."""
        with open(os.path.join(RAIZ, "work", "backtothefuture.trace.json")) as f:
            json.load(f)
        for t, n in ((0x5695, 8), (0x57F1, 8), (0x6EA5, 12)):
            for i in range(n):
                self.assertIn(F.W(t + 2 * i), TXT)

    def test_nada_de_otros_juegos(self):
        for n in ("butamaru", "h.e.r.o", "projecta", "hal laboratory", "banco 13"):
            for d in ("src", "tools", "tests"):
                for f in os.listdir(os.path.join(RAIZ, d)):
                    if f.endswith((".py", ".asm", ".notes", ".c", ".entries")) and f not in ("test_listado.py", "test_web.py"):
                        self.assertNotIn(n, lee(d, f).lower(), (d, f))


class Textos(unittest.TestCase):
    def test_letras(self):
        self.assertEqual(F.texto(0x6097, 18), "BACK TO THE FUTURE")
        self.assertEqual(F.texto(0x60E0, 21), "© 1985 UNIVERSAL CITY")
        self.assertEqual(F.texto(0x743A, 18), "GET READY PLAYER 1")
        self.assertEqual(F.texto(0x7510, 17), "ROUND SELECT MODE")
        self.assertIn(" FORM ", F.texto(0x6187, 24))                   # la errata

    def test_firma(self):
        """0x54-0x5E: el circulo, M . I C H N O S E K y el hueco."""
        k = dict(zip(range(0x54, 0x60), "@M.ICHNOSEK "))
        self.assertEqual("".join(k[c] for c in F.B(0x60F5, 14)), "@ M.ICHINOSEKI")

    def test_el_cartel_de_la_ronda_3(self):
        """El tramo 0x0B, con el dibujo de "SEL", la flecha y la barra, solo esta en la ronda 3."""
        self.assertEqual([k for k in range(10) if 0x0B in F.ronda(k)["tramos"]], [3])


class Datos(unittest.TestCase):
    def test_calles(self):
        self.assertEqual([F.calle(k)["ancho"] for k in range(10)], [129, 188, 254, 251, 234, 560, 555, 129, 246, 291])
        self.assertEqual([len(F.calle(k)["puertas"]) for k in range(10)], [5, 10, 16, 17, 19, 5, 40, 5, 20, 15])
        self.assertEqual([sum(p[0] < 8 for p in F.calle(k)["puertas"]) for k in range(10)], [0, 0, 0, 6, 9, 3, 0, 3, 12, 6])

    def test_las_listas_dan_la_vuelta(self):
        """Cada lista lleva delante la direccion de su ultimo tramo y detras la del primero."""
        for k in range(10):
            r = F.ronda(k)
            d, n = r["lista"], len(r["tramos"])
            self.assertEqual(F.b(d - 1), 0xFE)
            self.assertEqual(F.W(d - 3), d + n - 1)
            self.assertEqual(F.W(d + n + 1), d)

    def test_saltos(self):
        self.assertEqual(suma(0x4B60), (33, 26))
        self.assertEqual(suma(0x4B7B), (73, 44))
        self.assertEqual(suma(0x587F), (33, 28))
        self.assertEqual(suma(0x4CE3), (48, 45))

    def test_hasta_donde_llega_cada_salto(self):
        """Una ventana de la fila f se abre con la Y entre 8(f + 3) y 8(f + 5) - 1 (0x4D6C, 0x4D96): las de la fila 4, solo con el alto."""
        for fila, alto in ((9, 33), (8, 33), (4, 73)):
            self.assertLess(0x85 - alto, 8 * (fila + 5))
        self.assertGreaterEqual(0x85 - 33, 8 * (4 + 5))

    def test_a_que_frutas_se_llega(self):
        """Hay que pasar por la fila de ocho puntos de 0x48DA: con el salto normal, de la 12 para abajo."""
        o = [(k, i) for k in range(1, 10) for i in (0, 1) if F.b(0x48DA + 8 * k + 2 + 4 * i) >= (0x85 - 33) // 8]
        self.assertEqual(o, [(1, 0), (5, 1), (8, 1)])

    def test_umbrales(self):
        t = [int(F.B(0x4F9F + 3 * i, 3).hex()) for i in range(13)]
        self.assertEqual(t, [10000, 20000, 50000] + [100000 * i for i in range(1, 10)] + [999999])

    def test_quien_sale_en_cada_ronda(self):
        o = []
        for k in range(1, 10):
            d, s = F.W(0x5299 + 2 * k), set()
            while F.b(d):
                s |= {i for i in range(8) if F.b(d + 1 + i)}
                d += 9
            o.append("".join(map(str, sorted(s))))
        self.assertEqual(o, ["02", "012", "0125", "036", "016", "026", "026", "0", "02356"])

    def test_donde_se_esconden(self):
        p = F.calle(1)["puertas"]
        self.assertEqual(F.esconde(p, 0, 0), (0, 7))
        self.assertEqual(F.esconde(p, 1, 4), (1, 2))                   # iguales: ella, en la siguiente


class Raro(unittest.TestCase):
    def test_escribe_en_la_rom(self):
        self.assertEqual(TXT[0x4A9A], "ld (00003h),a")

    def test_un_registro_de_mas(self):
        self.assertEqual(TXT[0x6BC4], "ld b,00fh")
        self.assertEqual(0x6BDE - 0x6BD0, 14)

    def test_bolas_y_coches_no_miran_el_monopatin(self):
        self.assertEqual(TXT[0x5B5B], "call c,mata_al_jugador")
        self.assertIn("(0f2a8h)", TXT[0x5B09])

    def test_nadie_lo_lee(self):
        """0xF2A7 se escribe y no se lee; a 0x6B3C no lleva ningun salto ni ningun puntero."""
        self.assertEqual({t for t in TXT.values() if "0f2a7h" in t}, {"ld (0f2a7h),a"})
        self.assertNotIn(b"\x3c\x6b", F.ROM)
        self.assertFalse([t for t in TXT.values() if "calla_todo_sin_uso" in t])


if __name__ == "__main__":
    unittest.main()
