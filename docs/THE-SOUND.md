# The sound

The MP3s come from running the game's own player and synthesising what it writes to the sound chip: they are not recorded from an MSX.

## The tunes

| | |
|---|---|
| Playing | <audio controls src="audio/musica_juego.mp3"></audio> |
| Someone at the window | <audio controls src="audio/musica_encontrado.mp3"></audio> |
| Round finished | <audio controls src="audio/musica_corazones.mp3"></audio> |
| Extra life | <audio controls src="audio/musica_vida_extra.mp3"></audio> |
| High score | <audio controls src="audio/musica_record.mp3"></audio> |
| The congratulations at the end | <audio controls src="audio/musica_final.mp3"></audio> |

The one for playing seems to be **"Johnny B. Goode"**, the song played at the dance in the film. It is our guess, from the notes: the bass plays the twelve bars of a blues in C. The ROM does not say.

The extra life one interrupts whatever is playing, which then goes on where it was (0x6926).

## The effects

| | |
|---|---|
| Jumping | <audio controls src="audio/fx_salto.mp3"></audio> |
| Stomping on an enemy | <audio controls src="audio/fx_pisado.mp3"></audio> |
| Opening an empty window | <audio controls src="audio/fx_ventana.mp3"></audio> |
| Picking up an object | <audio controls src="audio/fx_objeto.mp3"></audio> |
| A ball | <audio controls src="audio/fx_bola.mp3"></audio> |
| The cloud's lightning | <audio controls src="audio/fx_rayo.mp3"></audio> |
| Dying | <audio controls src="audio/fx_muerte.mp3"></audio> |
| Each bounce when dying | <audio controls src="audio/fx_golpe.mp3"></audio> |
| Each piece of time in the tally | <audio controls src="audio/fx_tiempo.mp3"></audio> |
| The lightning on the tower | <audio controls src="audio/fx_trueno.mp3"></audio> |

The dying one is written to last **nine minutes** (0x68CE). Nobody notices because the first bounce cuts it off.
