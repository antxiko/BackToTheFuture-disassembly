#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Back to the Future'
EDITOR = 'Pony Canyon'
ANIO = 1985
REPOSITORIO = 'https://github.com/antxiko/BackToTheFuture-disassembly'
SHA1 = '1a6a751334c663fbfdf93f617a7d779f76f488ce'
TAM = 32768
CODIGO = 9917
DATOS = 22851
RUTINAS = 507
INSTRUCCIONES = 4767
COMENTARIOS = 2458


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Back to the Future</em> es un juego de Pony de 1985 para MSX. Todos los derechos sobre el juego siguen siendo de sus '
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Back to the Future</em> is a 1985 Pony game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Back to the Future - desensamblado comentado',
        'claim': 'El primer <em>Regreso al futuro</em> del MSX: hay que encontrar a un chico y a una chica escondidos tras las '
                 'ventanas y llevarlos juntos al baile. Aqu&iacute; est&aacute;n <b>las nueve calles enteras</b>, el final y la '
                 'partida que lleva hasta &eacute;l. Y sus secretos: <b>un men&uacute; de rondas con la pista dibujada en un '
                 'cartel</b>, y <b>un estornudo en japon&eacute;s escondido en la cabecera</b> del cartucho.',
        'ficha': ['Pony Canyon - <b>(c) 1985</b>',
                  'por <b>M. Ichinoseki</b>',
                  '<b>32 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>1a6a7513...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro, y las partidas est&aacute;n jugadas con las teclas.'},
 'en': {'titulo': 'Back to the Future - commented disassembly',
        'claim': 'The first <em>Back to the Future</em> on the MSX: find a boy and a girl hidden behind the windows and take '
                 'them to the dance together. Here are <b>the nine whole streets</b>, the ending and the game that leads to it. '
                 'And its secrets: <b>a round menu whose clue is drawn on a sign</b>, and <b>a sneeze in Japanese hidden in the '
                 'cartridge header</b>.',
        'ficha': ['Pony Canyon - <b>(c) 1985</b>',
                  'by <b>M. Ichinoseki</b>',
                  '<b>32 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>1a6a7513...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours, and the games are played with the keys.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the couple, the windows, the objects and the points',
   'la pareja, las ventanas, los objetos y los puntos'),
  ('THE-ROUNDS.html',
   'LAS-RONDAS.html',
   'The rounds',
   'Las rondas',
   'the nine whole streets, and the ending',
   'las nueve calles enteras, y el final'),
  ('THE-ENEMIES.html',
   'LOS-ENEMIGOS.html',
   'The enemies',
   'Los enemigos',
   'who can be stomped on and who cannot',
   'a qui&eacute;n se puede pisar y a qui&eacute;n no'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'the characters, the screens and what is never used',
   'los personajes, las pantallas y lo que no se usa'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'the six tunes and the ten effects, in MP3',
   'las seis m&uacute;sicas y los diez efectos, en MP3'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'everything it says, translated, and who signs it',
   'todo lo que dice, traducido, y qui&eacute;n lo firma')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the round menu, the hidden fruit, the sneeze and a dump that hangs',
   'el men&uacute; de rondas, la fruta escondida, el estornudo y un volcado que se cuelga')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'rebuilding the ROM, a street that never ends and the memory',
   'rehacer la ROM, una calle que no se acaba y la memoria')]]

VIEJAS = {}

LOGOTIPO = 'titulo.png'
