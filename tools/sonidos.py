#!/usr/bin/env python3
"""Las musicas y los sonidos, sacados ejecutando el motor del cartucho: la rutina que pide cada uno y luego 0x6C0F, sesenta veces por
segundo. Lo que escribe en el PSG va a tools/psg_sintesis.py.

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
from bios import Msx  # noqa: E402

PIEZAS = [("musica_juego", 0x6913), ("musica_encontrado", 0x67C4), ("musica_corazones", 0x66A8), ("musica_vida_extra", 0x6926),
          ("musica_record", 0x67FF), ("musica_final", 0x650E), ("fx_salto", 0x68FC), ("fx_pisado", 0x68D2), ("fx_ventana", 0x67A7),
          ("fx_objeto", 0x6763), ("fx_bola", 0x678A), ("fx_rayo", 0x670F), ("fx_muerte", 0x6892), ("fx_golpe", 0x6873),
          ("fx_tiempo", 0x672C), ("fx_trueno", 0x64A5)]


class Motor(Msx):
    def __init__(self):
        super().__init__(F.ROM, 0x4000)
        self.escr = []
        self.mem[0xF25E] = 15                                          # 0x6503
        self.llama(0x6BBF)
        self.llama(0x6B43)

    def _bios(self):
        if self.pc == 0x0093:
            self.escr.append((self.a & 15, self.e))
        super()._bios()

    def cuadro(self):
        self.escr = []
        self.llama(0x6C0F)
        return self.escr


def primer_bote():
    """Cuantas vueltas tarda en caer (0x4CE3): entonces 0x4C8A calla las tres voces."""
    y, n = 0, 0
    while True:
        v = F.b(0x4CE3 + n)
        y += v - 256 if v & 0x80 else v
        n += 1
        if y >= 0:
            return n


def captura(d):
    """(cuadros, cuadro al que vuelve o None). La musica del juego no acaba, y la muerte la corta el primer bote: su ultima nota dura
    32.767 cuadros (0x68CE)."""
    m = Motor()
    tope = primer_bote() if d == 0x6892 else 20000
    m.escr = []
    m.llama(d)
    out, vistos = [m.escr], {}
    while True:
        if d == 0x6913:
            e = bytes(m.mem[0xF000:0xF040])
            if e in vistos:
                return out, vistos[e]
            vistos[e] = len(out)
        out.append(m.cuadro())
        if m.mem[0xF292]:
            return out, None
        if len(out) == tope:
            assert d == 0x6892
            return out + [[(8, 0), (9, 0), (10, 0)]], None


def mp3s(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for n, d in PIEZAS:
        c, vuelta = captura(d)
        assert not ps.sonido_mudo(c), n
        print("%-18s 0x%04X %5d cuadros, %.1f s%s" % (n, d, len(c), len(c) / 60, "" if vuelta is None else ", vuelve al %d" % vuelta), flush=True)
        c, k = ps.desarrolla(c, vuelta)
        ps.a_mp3(ps.sintetiza(c + [[]] * (0 if k else 12), 60, {7: 0xB8}), os.path.join(carpeta, n + ".mp3"), k)


if __name__ == "__main__":
    mp3s(sys.argv[1] if len(sys.argv) > 1 else "work/web")
