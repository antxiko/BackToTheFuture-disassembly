# El sonido

Los MP3 salen de ejecutar el motor del juego y sintetizar lo que escribe en el chip de sonido: no están grabados de un MSX.

## Las músicas

| | |
|---|---|
| Jugando | <audio controls src="../audio/musica_juego.mp3"></audio> |
| Alguien en la ventana | <audio controls src="../audio/musica_encontrado.mp3"></audio> |
| Ronda acabada | <audio controls src="../audio/musica_corazones.mp3"></audio> |
| Vida extra | <audio controls src="../audio/musica_vida_extra.mp3"></audio> |
| Récord | <audio controls src="../audio/musica_record.mp3"></audio> |
| La felicitación del final | <audio controls src="../audio/musica_final.mp3"></audio> |

La de jugar parece **«Johnny B. Goode»**, la que se toca en el baile de la película. Es suposición nuestra por las notas: el bajo hace los doce compases de un blues en do. La ROM no lo dice.

La de la vida extra interrumpe la que esté sonando, que luego sigue donde estaba (0x6926).

## Los efectos

| | |
|---|---|
| Saltar | <audio controls src="../audio/fx_salto.mp3"></audio> |
| Pisar a un enemigo | <audio controls src="../audio/fx_pisado.mp3"></audio> |
| Abrir una ventana vacía | <audio controls src="../audio/fx_ventana.mp3"></audio> |
| Coger un objeto | <audio controls src="../audio/fx_objeto.mp3"></audio> |
| Una bola | <audio controls src="../audio/fx_bola.mp3"></audio> |
| El rayo de la nube | <audio controls src="../audio/fx_rayo.mp3"></audio> |
| Morir | <audio controls src="../audio/fx_muerte.mp3"></audio> |
| Cada bote al morir | <audio controls src="../audio/fx_golpe.mp3"></audio> |
| Cada trozo de tiempo del recuento | <audio controls src="../audio/fx_tiempo.mp3"></audio> |
| El rayo de la torre | <audio controls src="../audio/fx_trueno.mp3"></audio> |

El de morir está escrito para durar **nueve minutos** (0x68CE). No se nota porque el primer bote lo corta.
