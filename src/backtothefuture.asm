; ==========================================================================
; Back to the Future - ROM de 32 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 0x401B
;   0x4000..0x4004  (4 bytes)
DATA_cabecera:
	defb 041h,042h,01bh,040h	; 4000

; ----------------------------------------------------------------------
; DATOS t_estornudo: Katakana de media anchura, nadie lo lee: "HEKKUSHON !
;   KAZE HIICHIMATTAZE !" (!Achis! !Me he resfriado!)
;   0x4004..0x401b  (23 bytes)
DATA_t_estornudo:
	defb 0cdh,0afh,0b8h,0bch,0aeh,0ddh,020h,021h,020h,0b6h,0beh,0deh,020h,0cbh,0b2h,0c1h,0cfh,0afh,0c0h,0beh,0deh,020h,021h	; 4004  ...... ! ... ........ !

; ======================================================================
; CODIGO 0x401b..0x439e  (899 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE =====
; ----------------------------------------------------------------------
init:		; INIT: la BIOS salta aqui con el cartucho en 0x4000-0x7FFF; pone la otra mitad en 0x8000 y prepara sonido, VDP y puntos
	di			;401b   ; sin interrupciones mientras se mueven las ranuras
	ld sp,0f380h		;401c   ; la pila, justo debajo de las variables de la BIOS
	call 00138h		;401f   ; BIOS RSLREG - Reads the primary slot register
	rrca			;4022   ; deja en los dos bits bajos la ranura de la pagina 1, la del cartucho
	rrca			;4023
	and 003h		;4024   ; de 0 a 3
	ld c,a			;4026
	ld b,000h		;4027
	ld hl,0fcc1h		;4029   ; EXPTBL: que ranuras estan expandidas
	add hl,bc			;402c
	or (hl)			;402d   ; el bit 7 dice si esta lo esta
	jp p,pon_la_segunda_mitad		;402e   ; sin expandir: ya vale
	ld c,a			;4031   ; guarda ranura y marca
	inc hl			;4032   ; SLTTBL, cuatro bytes mas alla: la subranura de cada pagina
	inc hl			;4033
	inc hl			;4034
	inc hl			;4035
	ld a,(hl)			;4036
	and 00ch		;4037   ; la de la pagina 1
	or c			;4039   ; y la junta con la ranura
pon_la_segunda_mitad:		; Con A = la ranura del cartucho, la pone tambien en 0x8000-0xBFFF
	ld hl,08000h		;403a   ; la pagina 2: ahi estan los dibujos
	call 00024h		;403d   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld hl,0f200h		;4040   ; desde 0xF200
	ld de,0f201h		;4043   ; la segunda variable
	ld bc,001ffh		;4046   ; 512 bytes de variables, hasta 0xF3FF
	ld (hl),000h		;4049   ; a cero
	ldir		;404b
	call calla_voces		;404d   ; las tres voces calladas
	di			;4050
	ld a,0c3h		;4051   ; el codigo de "jp"
	ld hl,0450ah		;4053   ; la rutina de cada cuadro
	ld (0fd9fh),a		;4056   ; H.TIMI: la BIOS pasa por aqui en cada interrupcion
	ld (0fda0h),hl		;4059   ; "jp 450A"
	ei			;405c
	xor a			;405d
	ld (0fcabh),a		;405e   ; CAPS y KANA sin fijar
	ld (0fcach),a		;4061   ; KANAST, de la BIOS
	ld a,00fh		;4064   ; registro 15 del PSG
	ld e,0bfh		;4066   ; puerto B: mando 1 y luz KANA apagada
	call 00093h		;4068   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,001h		;406b   ; distinto de cero: luz de CAPS apagada
	call 00132h		;406d   ; BIOS CHGCAP - Alternates the CAPS lamp status
	call prepara_vdp		;4070   ; los registros del VDP
	call limpia_psg		;4073   ; el PSG entero
	ld a,002h		;4076   ; record de salida: 020000
	ld (0f22bh),a		;4078   ; 0xF22B-0xF22D, dos cifras por byte
	ld a,000h		;407b   ; 00, las cifras de en medio
	ld (0f22ch),a		;407d   ; record, cifras de en medio
	ld a,000h		;4080   ; y las dos ultimas
	ld (0f22dh),a		;4082   ; record, las dos ultimas
	ld a,001h		;4085   ; modo demostracion
	ld (0f231h),a		;4087   ; 1: es la demostracion
	ld a,004h		;408a   ; vidas de reserva
	ld (0f235h),a		;408c   ; vidas de reserva
	call sube_graficos		;408f   ; graficos a la VRAM
	call 00044h		;4092   ; BIOS ENASCR - Displays the screen
	jp titulo		;4095   ; al titulo

; ----------------------------------------------------------------------
; ===== PARTIDA =====
; Aqui se llega con el disparador en el titulo o en la demostracion.
; ----------------------------------------------------------------------
empieza_partida:		; Pone los puntos a cero, ronda 1 (o la que se elija) y entra en el bucle
	ld sp,0f380h		;4098   ; se llega desde cualquier sitio: la pila, de nuevo
	call volumen_cero		;409b   ; las voces, a volumen cero
	call calla		;409e   ; corta lo que suene
	call espera_un_cuadro		;40a1   ; un cuadro para que se entere
	call volumen_normal		;40a4   ; y desde ahora arrancan con volumen 15
	call esconde_sprites		;40a7   ; sin sprites
	call sube_sprites		;40aa
	xor a			;40ad
	ld (0f231h),a		;40ae   ; ya no es demostracion
	ld (0f228h),a		;40b1   ; puntos a cero, los tres bytes
	ld (0f229h),a		;40b4   ; los miles y las centenas
	ld (0f22ah),a		;40b7   ; las dos ultimas
	call primer_umbral		;40ba   ; el primer umbral de vida extra, 10.000
	ld a,001h		;40bd   ; ronda 1
	ld (0f2afh),a		;40bf   ; 0xF2AF es la ronda
	call elige_ronda		;40c2   ; con SELECT y arriba-izquierda, a elegir ronda
empieza_juego:		; Comun a la partida y a la demostracion
	ld sp,0f380h		;40c5
	ld a,004h		;40c8   ; cuatro vidas de reserva, cinco en total
	ld (0f235h),a		;40ca   ; vidas de reserva
	ld a,(0f231h)		;40cd   ; demostracion?
	or a			;40d0
	jr z,sin_objetos		;40d1   ; es una partida
	call volumen_cero		;40d3   ; muda
	ld a,000h		;40d6   ; la calle 0 es la de la demostracion
	ld (0f2afh),a		;40d8   ; la ronda
	ld a,099h		;40db   ; umbral 999999: en la demostracion no hay vida extra
	ld (0f22eh),a		;40dd   ; a cuantos puntos toca vida extra
	ld (0f22fh),a		;40e0   ; sus cifras de en medio
	ld (0f230h),a		;40e3   ; sus dos ultimas
sin_objetos:
	xor a			;40e6
	ld (0f2a7h),a		;40e7   ; sin zapatilla recien cogida
	ld (0f2b2h),a		;40ea   ; sin zapatillas
	ld (0f2bdh),a		;40ed   ; aun no es la ultima parte
	ld a,00ch		;40f0   ; color 12, verde: el chico
	ld (0f2beh),a		;40f2   ; color del chico
empieza_ronda:		; Prepara la calle de la ronda (0xF2AF) desde cero
	ld a,001h		;40f5   ; mira a la derecha
	ld (0f20dh),a		;40f7   ; hacia donde mira: 1 derecha
	ld hl,00000h		;40fa   ; cuantas latas y zapatillas van ya en esta ronda
	ld (0f2a1h),hl		;40fd   ; latas en esta ronda
	ld (0f2a3h),hl		;4100   ; y cuantos relojes y monopatines
	ld a,(0f2afh)		;4103   ; la ronda
	add a,a			;4106   ; cuatro bytes por ronda
	add a,a			;4107
	ld l,a			;4108
	ld h,000h		;4109
	ld de,0468ah		;410b   ; tabla de rondas
	add hl,de			;410e
	ld e,(hl)			;410f   ; DE = la lista de tramos
	inc hl			;4110
	ld d,(hl)			;4111
	inc hl			;4112
	ld b,(hl)			;4113   ; color de las lineas impares
	inc hl			;4114
	ld c,(hl)			;4115   ; color de las lineas pares
	inc de			;4116   ; se salta la direccion de vuelta y el 0xFE del principio
	inc de			;4117
	inc de			;4118
	ld (0f21eh),de		;4119   ; el primer tramo de la calle
	ld (0f2adh),bc		;411d   ; los dos colores
	ld a,00dh		;4121   ; TIME lleno, 13
	ld (0f232h),a		;4123   ; 0xF232 es el tiempo
	call pinta_marcador		;4126   ; marcador y panel de abajo
	call presenta_ronda		;4129   ; "GET READY PLAYER 1"
	call pinta_colores		;412c   ; graficos con los colores de la ronda
	call donde_empieza		;412f   ; donde empieza el jugador
	call mide_calle		;4132   ; mide la calle y apunta las ventanas
	xor a			;4135   ; ninguna ventana abierta
	ld (0f2b5h),a		;4136   ; ventanas abiertas
	call pinta_calle		;4139   ; pinta los 80 caracteres de calle alrededor del jugador
	call pinta_suelo		;413c   ; y el suelo
	call esconde_a_los_dos		;413f   ; esconde al chico y a la chica
	call prepara_regalos		;4142   ; los dos regalos escondidos
empieza_vida:		; Aqui se vuelve al perder una vida: las ventanas siguen como estaban
	ld a,00dh		;4145   ; TIME, otra vez lleno
	ld (0f232h),a		;4147   ; TIME
	ld hl,00118h		;414a   ; cada punto de TIME son 280 vueltas
	ld (0f233h),hl		;414d   ; vueltas que le quedan a este punto de TIME
	call pinta_marcador		;4150
	call prepara_enemigos		;4153   ; los enemigos, desde el principio de su lista
	xor a			;4156
	ld (0f293h),a		;4157   ; vivo
	ld (0f206h),a		;415a   ; en el suelo
	ld (0f2abh),a		;415d   ; 1: salto alto, puntos dobles
	ld (0f202h),a		;4160   ; pasos dados dentro del caracter
	ld (0f2b9h),a		;4163   ; sin rotulo de premio
	ld h,078h		;4166   ; X = 0x78: siempre en el centro, se mueve la calle
	ld l,085h		;4168   ; Y = 0x85: los pies en la acera
	ld (0f20bh),hl		;416a   ; Y del jugador
	ld a,004h		;416d   ; cuatro pasos por caracter
	ld (0f270h),a		;416f   ; pasos por caracter: 4, o 1 con monopatin
	xor a			;4172
	ld (0f2ach),a		;4173   ; el sonido, en marcha
	call musica_del_juego		;4176   ; la musica

; ----------------------------------------------------------------------
; ===== UNA VUELTA DEL JUEGO =====
; ----------------------------------------------------------------------
bucle:		; Una vuelta por cuadro: mandos, enemigos, jugador, objetos, ventanas, desplazamiento y pintado
	call esconde_sprites		;4179   ; todos los sprites fuera
	ld hl,(0f220h)		;417c   ; donde estaba el jugador
	ld (0f226h),hl		;417f   ; lo miran las ventanas
	call lee_mandos		;4182   ; mandos
	call enemigos		;4185   ; enemigos
	call mueve_jugador		;4188   ; mueve al jugador
	call pinta_jugador		;418b   ; sus dos sprites
	xor a			;418e
	ld (0f21dh),a		;418f   ; a partir de aqui se cuentan cuadros
	call objeto_con_la_calle		;4192   ; el objeto se va con la calle
	call pinta_objeto		;4195   ; pinta el objeto
	call coge_objeto		;4198   ; lo coge?
	call pinta_zapatillas		;419b   ; icono de las zapatillas
	call monopatin		;419e   ; cuenta atras del monopatin
	call pareja		;41a1   ; el chico y la chica
	call mira_ventanas		;41a4   ; ventanas
	call pinta_premio		;41a7   ; rotulo de 1000 o 10000
	call mira_regalos		;41aa   ; regalos escondidos
	ld a,(0f293h)		;41ad   ; 0 vivo; de 1 a 5, muriendo
	or a			;41b0   ; muerto, la calle no se mueve
	call z,mueve_calle		;41b1   ; un caracter de calle, si toca
	call pon_game_over		;41b4   ; "GAME OVER" en la demostracion
espera_cuadro:
	ld a,(0f21dh)		;41b7   ; cuadros que han pasado
	cp 001h		;41ba   ; al menos un cuadro desde 0x418F
	jr c,espera_cuadro		;41bc   ; todavia no
	call sube_sprites		;41be   ; los sprites a la VRAM
	call sube_calle		;41c1   ; la calle a la VRAM
	call quita_game_over		;41c4   ; quita "GAME OVER" de la copia
	call mira_si_acaba		;41c7   ; ronda acabada?
	jp nc,ronda_acabada		;41ca   ; si
sigue_jugando:
	call baja_tiempo		;41cd   ; TIME
	ld a,(0f293h)		;41d0   ; 0 vivo; de 1 a 5, muriendo
	cp 005h		;41d3   ; 5: la muerte ya ha acabado
	jp nc,muerto		;41d5   ; perder una vida
	call pausa		;41d8   ; STOP para la partida
	jp bucle		;41db

; ----------------------------------------------------------------------
; ===== DESPUES DE LA RONDA 9 =====
; ----------------------------------------------------------------------
ultima_parte:		; Vuelve a cerrar las ventanas de la calle 9 y esconde en ella a otro personaje, al que hay que llevar a la torre del reloj
	ld hl,08580h		;41de   ; su retrato
	ld de,03ee0h		;41e1   ; en el sitio del del chico (dibujo 0xDC)
	ld bc,00020h		;41e4   ; 32 bytes
	call 0005ch		;41e7   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,085a0h		;41ea   ; sus cuatro dibujos andando
	ld de,03b00h		;41ed   ; en el sitio de los del chico (0x60-0x6F)
	ld bc,00080h		;41f0   ; 128 bytes
	call 0005ch		;41f3   ; BIOS LDIRVM - Block transfers to VRAM from memory
	call cierra_ventanas		;41f6   ; todas las ventanas, cerradas
	ld a,(0f229h)		;41f9   ; los miles y las centenas de los puntos
	and 00fh		;41fc   ; solo las centenas, de 0 a 9
	inc a			;41fe   ; la ventana sale de los puntos: de la 1 a la 10
	call donde_ventana		;41ff   ; la ficha de esa ventana
	ld (hl),002h		;4202   ; tipo 2: el que hay que encontrar
	ld a,00eh		;4204   ; color 14, gris
	ld (0f2beh),a		;4206   ; color del chico
	ld a,001h		;4209   ; ultima parte
	ld (0f2bdh),a		;420b   ; 1: la ultima parte
	ld hl,052aeh		;420e   ; enemigos de la ronda 1
	ld (0f26bh),hl		;4211   ; por donde va la lista de enemigos
	xor a			;4214   ; aun no ha salido
	ld (0f273h),a		;4215   ; el chico: 0 escondido, 1 asomado, 2 en la calle
	ld (0f27dh),a		;4218   ; y no hay chica
	jp sigue_jugando		;421b   ; sigue la misma vida, con el mismo tiempo
pon_game_over:		; En la demostracion, "GAME OVER" encima de la calle, guardando lo que tapa
	ld a,(0f231h)		;421e   ; 1: es la demostracion
	or a			;4221
	ret z			;4222   ; en una partida, no
	ld hl,0eaf3h		;4223   ; fila 8, columna 11 de la calle
	ld de,0f25fh		;4226   ; lo que tapa "GAME OVER"
	ld bc,00009h		;4229   ; nueve caracteres
	ldir		;422c
	ld hl,073f9h		;422e   ; el rotulo
	ld de,0eaf3h		;4231   ; el sitio de "GAME OVER" en la copia
	ld bc,00009h		;4234
	ldir		;4237
	ret			;4239
quita_game_over:		; Devuelve a la copia los nueve caracteres que tapaba
	ld a,(0f231h)		;423a   ; 1: es la demostracion
	or a			;423d
	ret z			;423e   ; en una partida, no
	ld hl,0f25fh		;423f   ; lo que tapa "GAME OVER"
	ld de,0eaf3h		;4242   ; el sitio de "GAME OVER" en la copia
	ld bc,00009h		;4245
	ldir		;4248
	ret			;424a
mira_si_acaba:		; Ronda acabada: NC. Hay que llevar juntos al chico y a la chica hasta la puerta del baile
	ld a,(0f2bdh)		;424b   ; 1: la ultima parte
	or a			;424e
	jp nz,mira_si_llega_a_la_torre		;424f   ; en la ultima parte es otra cosa
	ld a,(0f27dh)		;4252   ; la chica: 0 escondida, 1 asomada, 2 en la calle
	cp 002h		;4255   ; 2: la chica ya va con el
	scf			;4257
	ret nz			;4258   ; no: sigue la ronda
	ld hl,(0f275h)		;4259   ; donde esta el chico
	ld de,(0f2b0h)		;425c   ; la puerta del baile
	or a			;4260
	sbc hl,de		;4261   ; justo en ella
	scf			;4263
	ret nz			;4264   ; no esta en la puerta
	ld a,(0f2b4h)		;4265   ; se ve en pantalla?
	or a			;4268
	scf			;4269
	ret z			;426a   ; no se ve
	ld hl,(0f220h)		;426b   ; y el jugador
	ld de,00048h		;426e   ; a menos de 72 caracteres del principio de la calle
	or a			;4271
	sbc hl,de		;4272
	ccf			;4274   ; NC si esta cerca
	ret			;4275
mira_si_llega_a_la_torre:		; Lo mismo en la ultima parte
	ld a,(0f273h)		;4276   ; el chico: 0 escondido, 1 asomado, 2 en la calle
	cp 002h		;4279   ; 2: ya esta en la calle
	scf			;427b
	ret nz			;427c   ; aun no
	ld hl,(0f275h)		;427d   ; el
	call esta_en_la_torre		;4280
	ret c			;4283   ; no esta en la torre
	ld hl,(0f220h)		;4284   ; y el jugador, los dos
	call esta_en_la_torre		;4287
	ret			;428a
esta_en_la_torre:		; CF = 0 si HL cae en los 8 caracteres de la torre
	ld de,(0f2bbh)		;428b   ; 0xF2BB, donde empieza el tramo de la torre
	call compara_hl_de		;428f
	ret c			;4292   ; antes de llegar
	ex de,hl			;4293
	ld bc,00008h		;4294   ; ocho caracteres
	add hl,bc			;4297
	ex de,hl			;4298
	call compara_hl_de		;4299
	ccf			;429c   ; pasado: CF
	ret			;429d
acaba_la_demo:		; Dos segundos de espera y al titulo
	ld b,078h		;429e   ; 120 cuadros
L_42A0:
	push bc			;42a0
	call espera_un_cuadro		;42a1
	call lee_disparador		;42a4   ; disparador
	pop bc			;42a7
	or a			;42a8
	jp nz,empieza_partida		;42a9   ; a jugar
	djnz L_42A0		;42ac
	jp titulo		;42ae
calla:		; Corta las tres voces
	di			;42b1
	ld a,040h		;42b2   ; bit 6: fin de la voz
	ld (0f001h),a		;42b4   ; estado de la voz A
	ld (0f021h),a		;42b7   ; estado de la voz B
	ld (0f041h),a		;42ba   ; estado de la voz C
	xor a			;42bd
	ld (0f291h),a		;42be   ; sin musica guardada
	ei			;42c1
	ret			;42c2

; ----------------------------------------------------------------------
; ===== RONDA ACABADA =====
; ----------------------------------------------------------------------
ronda_acabada:		; Rotulo, premio del salto, corazones, tiempo que sobra y a la siguiente
	ld a,(0f231h)		;42c3   ; 1: es la demostracion
	or a			;42c6
	jr nz,acaba_la_demo		;42c7   ; en la demostracion no hay recuento
	ld a,(0f2bdh)		;42c9   ; 1: la ultima parte
	or a			;42cc
	jp nz,escena_final		;42cd   ; la ultima parte: al final
	ld a,(0f2afh)		;42d0   ; la ronda
	cp 009h		;42d3   ; la 9 no tiene recuento: sigue con la ultima parte
	jp z,ultima_parte		;42d5
espera_vida_extra:		; Si suena la musiquilla de vida extra, la deja acabar
	ld a,(0f291h)		;42d8   ; 1: suena la vida extra y hay musica guardada
	or a			;42db
	jr nz,espera_vida_extra		;42dc
	call calla		;42de
	call pon_completed		;42e1   ; "COMPLETED"
	ld a,(0f206h)		;42e4   ; en el aire?
	or a			;42e7
	jr z,recuento		;42e8
	ld a,(0f296h)		;42ea   ; lo que se mueve la Y en este cuadro del salto
	or a			;42ed   ; solo cuenta con 0: lo mas alto
	jr nz,recuento		;42ee
	ld hl,0a580h		;42f0   ; el dibujo "3000"
	call cambia_dibujo_B0		;42f3   ; en su sitio, que lo pudo pisar otro rotulo
	ld de,03000h		;42f6   ; 3.000 puntos
	call suma_puntos		;42f9
	ld hl,(0f20bh)		;42fc   ; Y del jugador
	ld a,l			;42ff
	sub 010h		;4300   ; encima de la cabeza
	ld l,a			;4302
	ld (0f1c8h),hl		;4303   ; sprite 18: "3000"
	ld a,0b0h		;4306   ; dibujo 0xB0
	ld (0f1cah),a		;4308   ; su dibujo
	ld c,000h		;430b
	ld b,040h		;430d   ; 64 cuadros
L_430F:
	call espera_un_cuadro		;430f
	ld a,c			;4312
	and 00fh		;4313   ; cambiando de color
	ld (0f1cbh),a		;4315   ; su color
	push bc			;4318
	call sube_sprites		;4319
	pop bc			;431c
	inc c			;431d
	djnz L_430F		;431e
recuento:
	ld c,050h		;4320   ; 80 cuadros quieto
	call espera_c		;4322
	call esconde_sprites		;4325
	call pinta_zapatillas		;4328   ; zapatillas
	call pinta_pareja		;432b   ; y la pareja
	call sube_sprites		;432e
	call corazones		;4331   ; los corazones
	call musica_corazones		;4334   ; su musica
	ld c,000h		;4337   ; el contador del parpadeo
espera_musica_corazones:
	call cuadro_de_corazones		;4339   ; los corazones parpadean
	ld a,(0f292h)		;433c   ; 1: han acabado las voces
	or a			;433f
	jr z,espera_musica_corazones		;4340
	ld a,(0f293h)		;4342   ; si ha muerto en ese mismo cuadro, no hay premio por el tiempo
	or a			;4345
	jr nz,pausa_y_siguiente		;4346
	ld a,(0f232h)		;4348   ; TIME que queda
	or a			;434b
	jr z,pausa_y_siguiente		;434c
	ld b,a			;434e
cuenta_tiempo:		; Cada punto de TIME, 800 puntos
	push bc			;434f
	ld hl,0f232h		;4350   ; TIME
	dec (hl)			;4353   ; uno menos
	call pinta_tiempo		;4354   ; repinta la barra
	ld de,00800h		;4357   ; 800 puntos
	call suma_puntos		;435a
	ld a,(0f291h)		;435d   ; 1: suena la vida extra y hay musica guardada
	or a			;4360
	jr nz,L_4366		;4361
	call sonido_recuento		;4363   ; el pitido, si no suena la vida extra
L_4366:
	di			;4366
	ld a,080h		;4367   ; corta lo guardado de la musiquilla
	ld (0f081h),a		;4369   ; estado guardado de la voz A
	ld (0f0a1h),a		;436c   ; estado guardado de la voz B
	ei			;436f
	ld b,008h		;4370   ; ocho cuadros por punto
	ld c,000h		;4372
cuadros_por_punto:
	call cuadro_de_corazones		;4374
	djnz cuadros_por_punto		;4377
	pop bc			;4379
	djnz cuenta_tiempo		;437a
pausa_y_siguiente:
	ld b,078h		;437c   ; dos segundos
	ld c,000h		;437e
L_4380:
	call cuadro_de_corazones		;4380
	djnz L_4380		;4383
	call esconde_sprites		;4385
	call repon_zapatillas		;4388   ; vuelve a poner el icono de las zapatillas
	ld hl,0f2afh		;438b   ; ronda siguiente
	inc (hl)			;438e
	jp empieza_ronda		;438f
pon_completed:		; "COMPLETED" en la fila 11
	ld hl,0196ch		;4392   ; fila 11, columna 12
	ld de,0439eh		;4395   ; el rotulo
	ld b,009h		;4398   ; nueve letras
	call escribe		;439a
	ret			;439d

; ----------------------------------------------------------------------
; DATOS r_completed: "COMPLETED", con las letras rojas de la calle
;   0x439e..0x43a7  (9 bytes)
DATA_r_completed:
	defb 0b0h,0b1h,0b2h,0b3h,0b4h,0b5h,0b6h,0b5h,0b7h	; 439e  .........

; ======================================================================
; CODIGO 0x43a7..0x4402  (91 bytes)
; ======================================================================


cambia_dibujo_B0:		; Copia 32 bytes de HL al dibujo de sprite 0xB0
	ld de,03d80h		;43a7   ; 0x3800 + 0xB0 x 8
	ld bc,00020h		;43aa   ; 32 bytes
	call 0005ch		;43ad   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;43b0
corazones:		; Diez corazones alrededor de la pareja: grandes y 10.000 puntos si no queda ventana sin abrir; si no, pequenos y 1.000
	ld a,(0f222h)		;43b1   ; cuantas ventanas hay
	ld c,a			;43b4
	ld a,(0f2b5h)		;43b5   ; cuantas se han abierto
	cp c			;43b8   ; todas?
	ld c,048h		;43b9   ; corazon grande
	ld de,00100h		;43bb   ; 10.000
	jr z,L_43C5		;43be   ; si
	ld c,04ch		;43c0   ; corazon pequeno
	ld de,00010h		;43c2   ; 1.000
L_43C5:
	push bc			;43c5   ; suma el premio
	call suma_miles		;43c6
	pop bc			;43c9
	ld ix,04402h		;43ca   ; las diez posiciones
	ld de,(0f1cch)		;43ce   ; Y y X del chico
	ld a,(0f28ah)		;43d2   ; anda hacia la derecha?
	or a			;43d5
	jr z,L_43DC		;43d6
	ld a,d			;43d8
	sub 010h		;43d9   ; el centro de la pareja, 16 puntos a un lado
	ld d,a			;43db
L_43DC:
	ld hl,0f180h		;43dc   ; los 32 sprites en RAM
	ld b,00ah		;43df   ; diez sprites, desde el 0
L_43E1:
	ld a,e			;43e1
	add a,(ix+000h)		;43e2   ; Y
	ld (hl),a			;43e5
	inc hl			;43e6
	ld a,d			;43e7
	add a,(ix+001h)		;43e8   ; X
	ld (hl),a			;43eb
	inc hl			;43ec
	ld (hl),c			;43ed   ; el corazon que toque
	inc hl			;43ee
	inc hl			;43ef
	inc ix		;43f0
	inc ix		;43f2
	djnz L_43E1		;43f4
	ld c,001h		;43f6
	call espera_c		;43f8
espera_que_acabe:
	ld a,(0f291h)		;43fb   ; 1: suena la vida extra y hay musica guardada
	or a			;43fe
	jr nz,espera_que_acabe		;43ff
	ret			;4401

; ----------------------------------------------------------------------
; DATOS t_corazones: Donde van los diez corazones, (Y, X) desde el chico
;   0x4402..0x4416  (20 bytes)
DATA_t_corazones:
	defb 0f0h,0ech	; 4402
	defb 0e3h,0f8h	; 4404
	defb 0eeh,008h	; 4406
	defb 0e3h,018h	; 4408
	defb 0f0h,024h	; 440a
	defb 000h,024h	; 440c
	defb 010h,018h	; 440e
	defb 018h,008h	; 4410
	defb 010h,0f8h	; 4412
	defb 000h,0ech	; 4414

; ======================================================================
; CODIGO 0x4416..0x44f0  (218 bytes)
; ======================================================================


cuadro_de_corazones:		; Un cuadro, con los corazones entre el color 8 y el 9 cada cuatro
	push bc			;4416
	ld a,c			;4417   ; el contador, entre cuatro
	rrca			;4418
	rrca			;4419
	and 001h		;441a   ; el bit 2
	add a,008h		;441c   ; 8 o 9
	ld hl,0f183h		;441e   ; el color del primer sprite
	ld de,00004h		;4421
	ld b,00ah		;4424   ; los diez
L_4426:
	ld (hl),a			;4426
	add hl,de			;4427
	djnz L_4426		;4428
	call espera_un_cuadro		;442a   ; un cuadro
	call sube_sprites		;442d
	pop bc			;4430
	inc c			;4431
	ret			;4432
pausa:		; STOP para la partida y STOP la sigue
	ld a,(0f231h)		;4433   ; 1: es la demostracion
	or a			;4436
	ret nz			;4437   ; en la demostracion no
	ld a,007h		;4438   ; fila 7 del teclado
	call 00141h		;443a   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 4,a		;443d   ; STOP
	ret nz			;443f   ; no la aprieta
	di			;4440
	ld a,001h		;4441
	ld (0f2ach),a		;4443   ; el sonido no avanza
	xor a			;4446
	ld (0f00fh),a		;4447   ; y las tres voces a cero
	ld (0f02fh),a		;444a   ; volumen que suena por la voz B
	ld (0f04fh),a		;444d   ; volumen que suena por la voz C
	ei			;4450
pausa_suelta:		; Espera a que suelte
	call cuadro_parado		;4451
	ld a,007h		;4454
	call 00141h		;4456   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 4,a		;4459   ; STOP
	jr z,pausa_suelta		;445b
pausa_pulsa:		; Espera a que vuelva a pulsar
	call cuadro_parado		;445d
	ld a,007h		;4460
	call 00141h		;4462   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 4,a		;4465   ; STOP
	jr nz,pausa_pulsa		;4467
pausa_suelta_2:		; Y a que suelte otra vez
	call cuadro_parado		;4469
	ld a,007h		;446c
	call 00141h		;446e   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 4,a		;4471   ; STOP
	jr z,pausa_suelta_2		;4473
	di			;4475
	xor a			;4476
	ld (0f2ach),a		;4477   ; sigue el sonido
	ei			;447a
	ret			;447b
cuadro_parado:		; Un cuadro sin mover nada; los sprites de los enemigos siguen rotando
	call rota_enemigos		;447c
	xor a			;447f
	ld (0f21dh),a		;4480   ; cuadros que han pasado
L_4483:
	ld a,(0f21dh)		;4483   ; cuadros que han pasado
	cp 001h		;4486
	jr c,L_4483		;4488
	call sube_sprites		;448a
	ret			;448d
muerto:		; Una vida menos, o fin de la partida
	ld a,(0f231h)		;448e   ; 1: es la demostracion
	or a			;4491
	jp nz,titulo		;4492   ; la demostracion vuelve al titulo
	ld hl,0f235h		;4495   ; vidas de reserva
	ld a,(hl)			;4498   ; vidas de reserva
	dec (hl)			;4499   ; una menos
	or a			;449a
	jp nz,empieza_vida		;449b   ; quedaba alguna
	ld (hl),004h		;449e   ; para la proxima partida
	call esconde_sprites		;44a0
	call sube_sprites		;44a3
	call pon_game_over_grande		;44a6   ; "GAME OVER"
	call apunta_record		;44a9   ; record?
	jr c,tres_segundos		;44ac   ; no
	call musica_record		;44ae   ; su musica
	call rotulo_record		;44b1   ; "YOUR SCORE IS HIGH SCORE !"
espera_musica_record:
	ld a,(0f292h)		;44b4   ; 1: no suena nada
	or a			;44b7
	jr z,espera_musica_record		;44b8
tres_segundos:
	xor a			;44ba
	ld (0f21dh),a		;44bb   ; cuadros que han pasado
L_44BE:
	ld a,(0f21dh)		;44be   ; cuadros que han pasado
	cp 0b4h		;44c1   ; 180 cuadros
	jr c,L_44BE		;44c3
	jp titulo		;44c5   ; y al titulo
apunta_record:		; Si los puntos llegan al record, lo cambia; CF = 1 si no
	call compara_record		;44c8
	ret c			;44cb   ; no hay record
	ld hl,0f228h		;44cc   ; los puntos: seis cifras
	ld de,0f22bh		;44cf   ; el record
	ldi		;44d2   ; los tres bytes
	ldi		;44d4
	ldi		;44d6
	or a			;44d8
	ret			;44d9
rotulo_record:		; Lo escribe letra a letra, cinco cuadros cada una
	ld hl,01923h		;44da   ; fila 9, columna 3
	ld de,044f0h		;44dd   ; desde r_record
	ld b,01ah		;44e0   ; 26 caracteres
L_44E2:
	ld a,(de)			;44e2
	call 0004dh		;44e3   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;44e6
	inc de			;44e7
	ld c,005h		;44e8   ; cinco cuadros
	call espera_c		;44ea
	djnz L_44E2		;44ed
	ret			;44ef

; ----------------------------------------------------------------------
; DATOS r_record: "YOUR SCORE IS HIGH SCORE !"
;   0x44f0..0x450a  (26 bytes)
DATA_r_record:
	defb 0feh,0b1h,0beh,01dh,019h,0fdh,0b0h,0b1h,01dh,01ch,019h,0fch,0fdh,019h,0fbh,0fch,015h,0fbh,019h,0fdh,0b0h,01ah,01dh,01ch,019h,0bfh	; 44f0  ..........................

; ======================================================================
; CODIGO 0x450a..0x459a  (144 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== CADA CUADRO =====
; ----------------------------------------------------------------------
cada_cuadro:		; H.TIMI: cuenta el cuadro, toca el sonido y desactiva teclas de la BIOS
	push af			;450a
	ld hl,0f21dh		;450b   ; 0xF21D, los cuadros que esperan las demas rutinas
	inc (hl)			;450e
	call toca		;450f   ; el sonido
	ld a,002h		;4512   ; INTCNT, de la BIOS
	ld (0fca2h),a		;4514
	ld (0f3f6h),a		;4517   ; SCNCNT: la BIOS no repasa el teclado
	xor a			;451a
	ld (0fb3fh),a		;451b   ; MUSICF: ni la musica de PLAY
	pop af			;451e
	and 0dfh		;451f   ; quita del estado del VDP el aviso de choque de sprites
	ret			;4521

; ----------------------------------------------------------------------
; ===== LA CALLE =====
; Un anillo de tramos de ancho distinto. En 0xE800 hay 19 filas de 80 caracteres alrededor del jugador; la fila 0 lleva las marcas de principio (FE) y fin (FF) de tramo.
; A la pantalla van 32 columnas, desde la 24. La columna que cuenta el jugador (0xF220) es la 38.
; ----------------------------------------------------------------------
pinta_calle:		; Llena los 80 caracteres poniendo tramos a izquierda y derecha del principio de la calle
	ld a,000h		;4522   ; cuanto asoma el tramo por la izquierda
	ld (0f215h),a		;4524   ; cuanto asoma lo pintado por la izquierda
	ld a,0dfh		;4527   ; -33: el tramo de la derecha empieza en la columna 23
	ld (0f214h),a		;4529   ; donde acaba lo pintado por la derecha
	ld hl,(0f21eh)		;452c   ; el primer tramo de la lista
	ld (0f218h),hl		;452f   ; hacia la izquierda, desde el primero
	inc hl			;4532
	ld (0f216h),hl		;4533   ; hacia la derecha, desde el segundo
	call borra_marcas		;4536
pinta_mas:
	call tramo_por_la_izquierda		;4539   ; un tramo por la izquierda
	push af			;453c
	call tramo_por_la_derecha		;453d   ; y uno por la derecha
	jr c,L_4545		;4540   ; CF: ya no cabe mas
	pop af			;4542
	jr pinta_mas		;4543
L_4545:
	pop af			;4545
	jr nc,pinta_mas		;4546   ; hasta que no quepa por ninguno de los dos lados
	ret			;4548
borra_marcas:		; La fila 0 a cero
	ld hl,0e800h		;4549   ; la copia de la calle: 19 filas de 80
	ld de,0e801h		;454c   ; la columna siguiente
	ld bc,0004fh		;454f
	ld (hl),000h		;4552
	ldir		;4554
	ret			;4556
pinta_suelo:		; Acera y calzada: un dibujo de seis columnas y cinco filas que se repite
	xor a			;4557
	ld (0f21bh),a		;4558   ; la del borde izquierdo
	ld hl,0ec60h		;455b   ; fila 14
	ld c,000h		;455e
	ld b,050h		;4560   ; 80 columnas
L_4562:
	push bc			;4562
	push hl			;4563
	ld a,c			;4564
	call columna_de_suelo		;4565
	pop hl			;4568
	pop bc			;4569
	inc hl			;456a
	ld e,c			;456b
	inc c			;456c
	ld a,c			;456d
	cp 006h		;456e   ; seis columnas distintas
	jr c,L_4574		;4570
	ld c,000h		;4572
L_4574:
	djnz L_4562		;4574
	ld a,e			;4576
	ld (0f21ah),a		;4577   ; por que columna va el extremo derecho
	ret			;457a
columna_de_suelo:		; La columna A del suelo, cinco caracteres hacia abajo desde HL
	call donde_columna_suelo		;457b
	ld b,005h		;457e   ; cinco filas
L_4580:
	push bc			;4580
	ld a,(de)			;4581
	ld (hl),a			;4582
	inc de			;4583
	ld bc,00050h		;4584   ; 80 mas: la fila siguiente
	add hl,bc			;4587
	pop bc			;4588
	djnz L_4580		;4589
	ret			;458b
donde_columna_suelo:		; DE = 0x459A + 5 x A
	ex de,hl			;458c
	ld c,a			;458d
	add a,a			;458e
	add a,a			;458f
	add a,c			;4590
	ld c,a			;4591
	ld b,000h		;4592
	ld hl,0459ah		;4594   ; la tabla del suelo
	add hl,bc			;4597
	ex de,hl			;4598
	ret			;4599

; ----------------------------------------------------------------------
; DATOS t_suelo: Las seis columnas de acera y calzada, cinco caracteres cada
;   una
;   0x459a..0x45b8  (30 bytes)
DATA_t_suelo:
	defb 004h,000h,000h,001h,006h	; 459a
	defb 005h,000h,000h,001h,007h	; 459f
	defb 004h,000h,000h,002h,008h	; 45a4
	defb 004h,000h,000h,000h,006h	; 45a9
	defb 004h,000h,000h,000h,007h	; 45ae
	defb 004h,000h,000h,003h,008h	; 45b3

; ======================================================================
; CODIGO 0x45b8..0x468a  (210 bytes)
; ======================================================================


donde_empieza:		; El jugador empieza a la derecha del primer tramo; la puerta del baile, tres caracteres antes
	ld hl,(0f21eh)		;45b8   ; la lista de tramos de la ronda
	ld a,(hl)			;45bb   ; el primer tramo es siempre el del baile
	call busca_tramo		;45bc
	push de			;45bf
	pop ix		;45c0
	ld e,(ix+002h)		;45c2   ; su ancho
	ld d,000h		;45c5
	ld hl,0000fh		;45c7   ; mas 15
	add hl,de			;45ca
	ld (0f220h),hl		;45cb   ; la columna del jugador en la calle
	dec hl			;45ce
	dec hl			;45cf
	dec hl			;45d0
	ld (0f2b0h),hl		;45d1   ; la puerta: ancho + 12
	ret			;45d4
mide_calle:		; Recorre los tramos: suma los anchos en 0xF224, apunta las ventanas en 0xEE00 y, por tramo, cuantas tiene y donde en 0xEF2C
	xor a			;45d5
	ld (0f222h),a		;45d6   ; ninguna ventana
	ld de,(0f21eh)		;45d9   ; la lista de tramos de la ronda
	ld bc,00000h		;45dd   ; columna 0
	ld iy,0ef2ch		;45e0   ; por tramo: cuantas ventanas y la direccion de la primera
	ld ix,0ee00h		;45e4   ; las ventanas
mide_tramo:
	ld a,(de)			;45e8
	cp 0ffh		;45e9   ; fin de la lista
	jr z,cierra_las_listas		;45eb
	cp 012h		;45ed   ; el tramo 0x12 es la torre del reloj
	jr nz,L_45F5		;45ef
	ld (0f2bbh),bc		;45f1   ; donde empieza
L_45F5:
	push de			;45f5
	push ix		;45f6
	pop de			;45f8
	ld (iy+001h),e		;45f9   ; aqui empiezan las suyas
	ld (iy+002h),d		;45fc   ; la primera, byte alto
	call busca_tramo		;45ff
	push de			;4602
	ld hl,00005h		;4603   ; la lista de ventanas va detras del ancho y del dibujo
	add hl,de			;4606
	call apunta_ventanas		;4607   ; las apunta
	ld (iy+000h),d		;460a   ; cuantas
	inc iy		;460d
	inc iy		;460f
	inc iy		;4611
	pop hl			;4613
	inc hl			;4614
	inc hl			;4615
	ld l,(hl)			;4616   ; el ancho del tramo
	ld h,000h		;4617
	add hl,bc			;4619   ; la columna del siguiente
	ld b,h			;461a
	ld c,l			;461b
	pop de			;461c
	inc de			;461d
	jr mide_tramo		;461e
cierra_las_listas:
	ld (ix+000h),080h		;4620   ; 0x80 cierra la lista de ventanas
	ld (iy+000h),0ffh		;4624   ; y 0xFF la de tramos
	ld (0f224h),bc		;4628   ; el ancho de la calle
	sra b		;462c   ; la mitad
	rr c		;462e
	ld (0f271h),bc		;4630   ; para saber por donde esta mas cerca
	ret			;4634
cierra_ventanas:		; Todas cerradas y sin nadie dentro
	ld ix,0ee00h		;4635   ; las ventanas de la calle, seis bytes cada una
	ld bc,00006h		;4639
L_463C:
	bit 7,(ix+000h)		;463c   ; hasta el 0x80
	ret nz			;4640   ; no quedan
	ld (ix+000h),000h		;4641   ; cerrada y vacia
	ld (ix+004h),000h		;4645   ; primer dibujo
	add ix,bc		;4649
	jr L_463C		;464b
busca_tramo:		; DE = la ficha del tramo A
	add a,a			;464d   ; dos bytes por puntero
	ld l,a			;464e
	ld h,000h		;464f
	ld de,047e5h		;4651   ; tabla de tramos
	add hl,de			;4654
	ld e,(hl)			;4655
	inc hl			;4656
	ld d,(hl)			;4657
	ret			;4658
apunta_ventanas:		; Las ventanas de un tramo: fila y columna de cada una, hasta 0xFF; D = cuantas
	ld d,000h		;4659
apunta_una:
	ld a,(hl)			;465b
	cp 0ffh		;465c   ; ya no hay mas
	ret z			;465e
	ld (ix+000h),000h		;465f   ; vacia
	ld (ix+001h),a		;4663   ; la fila
	inc hl			;4666
	push hl			;4667   ; la columna dentro del tramo
	ld l,(hl)			;4668
	ld h,000h		;4669
	add hl,bc			;466b   ; y en la calle
	ld (ix+002h),l		;466c   ; su columna
	ld (ix+003h),h		;466f   ; su columna, byte alto
	ld (ix+004h),000h		;4672   ; cerrada
	ld (ix+005h),000h		;4676   ; vueltas de este dibujo
	push de			;467a
	ld de,00006h		;467b   ; seis bytes por ventana
	add ix,de		;467e
	pop de			;4680
	ld hl,0f222h		;4681   ; cuantas ventanas hay
	inc (hl)			;4684   ; una mas en la calle
	pop hl			;4685
	inc hl			;4686
	inc d			;4687
	jr apunta_una		;4688

; ----------------------------------------------------------------------
; DATOS t_rondas: Diez calles (la 0, la de la demostracion): lista de tramos,
;   color de las lineas impares y de las pares
;   0x468a..0x46b2  (40 bytes)
DATA_t_rondas:
	defb 0b2h,046h,005h,007h	; 468a
	defb 0c4h,046h,004h,005h	; 468e
	defb 0dbh,046h,008h,00ah	; 4692
	defb 0f7h,046h,004h,001h	; 4696
	defb 014h,047h,00bh,00eh	; 469a
	defb 02bh,047h,004h,00eh	; 469e
	defb 05bh,047h,004h,005h	; 46a2
	defb 092h,047h,006h,00ch	; 46a6
	defb 0a5h,047h,005h,007h	; 46aa
	defb 0c4h,047h,004h,001h	; 46ae

; ----------------------------------------------------------------------
; DATOS t_listas: Cada lista: la direccion de su ultimo tramo, FE, los tramos,
;   FF y la direccion del primero. Asi la calle da la vuelta por los dos lados
;   0x46b2..0x47e5  (307 bytes)
DATA_t_listas:
	defb 0c0h,046h,0feh,001h,002h,004h,002h,008h,00ah,000h,001h,007h,009h,003h,003h,0ffh	; 46b2  .F..............
	defb 0b5h,046h,0d7h,046h,0feh,001h,002h,004h,002h,008h,003h,008h,002h,000h,000h,001h	; 46c2  .F.F............
	defb 007h,007h,001h,003h,003h,008h,0ffh,0c7h,046h,0f3h,046h,0feh,001h,002h,004h,001h	; 46d2  ........F.F.....
	defb 008h,002h,007h,00ah,007h,009h,003h,002h,000h,008h,000h,000h,003h,000h,001h,008h	; 46e2  ................
	defb 003h,003h,0ffh,0deh,046h,010h,047h,0feh,001h,002h,004h,002h,00ah,003h,008h,003h	; 46f2  ....F.G.........
	defb 00ah,000h,00ah,008h,00bh,008h,005h,008h,005h,008h,009h,007h,007h,002h,003h,0ffh	; 4702  ................
	defb 0fah,046h,027h,047h,0feh,001h,002h,004h,002h,003h,008h,005h,005h,006h,005h,006h	; 4712  .F'G............
	defb 006h,007h,008h,007h,006h,008h,0ffh,017h,047h,057h,047h,0feh,001h,002h,004h,002h	; 4722  ........GWG.....
	defb 009h,00ch,00ch,003h,008h,006h,006h,006h,006h,006h,006h,006h,006h,006h,00ch,013h	; 4732  ................
	defb 00ch,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,00ch,00dh,010h,011h	; 4742  ................
	defb 010h,00eh,00ch,003h,008h,003h,0ffh,02eh,047h,08eh,047h,0feh,001h,002h,004h,001h	; 4752  ........G.G.....
	defb 00dh,010h,010h,010h,010h,00fh,00eh,009h,000h,000h,002h,000h,000h,009h,000h,000h	; 4762  ................
	defb 00ch,000h,000h,008h,003h,003h,008h,007h,007h,00ch,007h,007h,009h,007h,007h,002h	; 4772  ................
	defb 007h,007h,009h,008h,00dh,00fh,010h,010h,010h,010h,010h,00eh,008h,0ffh,05eh,047h	; 4782  ..............^G
	defb 0a1h,047h,0feh,001h,002h,004h,001h,009h,008h,00ch,005h,00ch,003h,002h,003h,008h	; 4792  .G..............
	defb 0ffh,095h,047h,0c0h,047h,0feh,001h,002h,004h,002h,003h,008h,009h,013h,013h,00ch	; 47a2  ..G.G...........
	defb 005h,005h,00ch,008h,003h,00dh,00fh,010h,010h,010h,010h,00eh,00ch,003h,008h,0ffh	; 47b2  ................
	defb 0a8h,047h,0e1h,047h,0feh,001h,002h,004h,001h,006h,009h,007h,00ah,000h,009h,005h	; 47c2  .G.G............
	defb 009h,013h,00ah,003h,00ch,012h,00ch,008h,00dh,00fh,011h,010h,00eh,003h,006h,008h	; 47d2  ................
	defb 0ffh,0c7h,047h	; 47e2

; ----------------------------------------------------------------------
; DATOS t_tramos: Los 20 tramos
;   0x47e5..0x480d  (40 bytes)
DATA_t_tramos:
	defw 0480dh,04819h,0481fh,04825h	; 47e5  -> DATA_t_fichas 0x4819 0x481f 0x4825
	defw 0482bh,04831h,04841h,04847h	; 47ed
	defw 04851h,04857h,0485dh,04863h	; 47f5
	defw 04869h,0486fh,04875h,0487bh	; 47fd
	defw 04881h,04887h,0488dh,04893h	; 4805

; ----------------------------------------------------------------------
; DATOS t_fichas: Por tramo: filas de cielo, alto, ancho, dibujo y las
;   ventanas (fila, columna) hasta FF
;   0x480d..0x48a3  (150 bytes)
DATA_t_fichas:
	defb 003h,00ah,014h,0a5h,075h,009h,001h,009h,005h,009h,009h,0ffh,001h,00ch,008h,06dh	; 480d  ....u..........m
	defb 076h,0ffh,008h,005h,008h,0a5h,076h,0ffh,002h,00bh,008h,0cdh,076h,0ffh,002h,00bh	; 481d  v.....v.....v...
	defb 012h,025h,077h,0ffh,000h,00dh,012h,0ebh,077h,004h,000h,008h,000h,004h,006h,004h	; 482d  .%w.....w.......
	defb 00ch,008h,00ch,0ffh,001h,00ch,012h,0d5h,078h,0ffh,004h,009h,011h,0adh,079h,009h	; 483d  ........x.....y.
	defb 001h,009h,006h,0ffh,000h,00dh,008h,046h,07ah,0ffh,003h,00ah,009h,0aeh,07ah,0ffh	; 484d  .......Fz.....z.
	defb 00ah,003h,009h,0edh,07ah,0ffh,009h,004h,00bh,008h,07bh,0ffh,00ah,003h,00ah,034h	; 485d  ....z.....{....4
	defb 07bh,0ffh,00ah,003h,005h,052h,07bh,0ffh,00ah,003h,005h,061h,07bh,0ffh,001h,00ch	; 486d  {....R{....a{...
	defb 007h,070h,07bh,0ffh,00ah,003h,007h,0afh,07bh,0ffh,008h,005h,007h,0c4h,07bh,0ffh	; 487d  .p{.....{.....{.
	defb 001h,00ch,00ch,0e7h,07bh,0ffh,000h,00dh,012h,077h,07ch,004h,000h,004h,006h,008h	; 488d  ....{....w|.....
	defb 006h,004h,00ch,008h,00ch,0ffh	; 489d

; ======================================================================
; CODIGO 0x48a3..0x48da  (55 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== REGALOS ESCONDIDOS =====
; ----------------------------------------------------------------------
prepara_regalos:		; Los dos de la ronda: columna y altura por donde hay que pasar
	ld a,(0f2afh)		;48a3   ; la ronda
	ld l,a			;48a6
	ld h,000h		;48a7
	add hl,hl			;48a9   ; ocho bytes por ronda
	add hl,hl			;48aa
	add hl,hl			;48ab
	ld de,048dah		;48ac   ; la tabla
	add hl,de			;48af
	ld e,(hl)			;48b0
	inc hl			;48b1
	ld d,(hl)			;48b2
	ld (0f306h),de		;48b3   ; columna del primero
	inc hl			;48b7
	ld a,(hl)			;48b8
	ld (0f30ah),a		;48b9   ; altura del primero, en filas de ocho puntos
	inc hl			;48bc
	inc hl			;48bd
	ld e,(hl)			;48be
	inc hl			;48bf
	ld d,(hl)			;48c0
	ld (0f308h),de		;48c1   ; columna del segundo
	inc hl			;48c5
	ld a,(hl)			;48c6
	ld (0f30bh),a		;48c7   ; su altura
	xor a			;48ca
	ld (0f300h),a		;48cb   ; ninguno ha salido
	ld (0f301h),a		;48ce   ; el segundo, igual
	ld a,003h		;48d1   ; hay que estar tres vueltas en el sitio
	ld (0f302h),a		;48d3   ; vueltas que faltan en el sitio del primero
	ld (0f303h),a		;48d6   ; y en el del segundo
	ret			;48d9

; ----------------------------------------------------------------------
; DATOS t_regalos: Por ronda, dos regalos: columna, fila de ocho puntos y un 0
;   0x48da..0x492a  (80 bytes)
DATA_t_regalos:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 48da  ........
	defb 0b2h,000h,00dh,000h,03dh,000h,008h,000h	; 48e2  ....=...
	defb 0ach,000h,00bh,000h,095h,000h,008h,000h	; 48ea  ........
	defb 07dh,000h,00ah,000h,0b8h,000h,00bh,000h	; 48f2  }.......
	defb 09fh,000h,009h,000h,064h,000h,008h,000h	; 48fa  ....d...
	defb 01bh,000h,00bh,000h,040h,000h,00dh,000h	; 4902  ....@...
	defb 03bh,000h,008h,000h,026h,001h,008h,000h	; 490a  ;...&...
	defb 00bh,000h,00bh,000h,07ch,000h,00ah,000h	; 4912  ....|...
	defb 0cbh,000h,00ah,000h,06dh,000h,00dh,000h	; 491a  ....m...
	defb 0cch,000h,008h,000h,00fh,001h,008h,000h	; 4922  ........

; ======================================================================
; CODIGO 0x492a..0x4b60  (566 bytes)
; ======================================================================


mira_regalos:		; Si el jugador pasa tres vueltas por el sitio, a las 20 aparece la fruta
	ld a,(0f293h)		;492a   ; 0 vivo; de 1 a 5, muriendo
	or a			;492d
	ret nz			;492e   ; muerto, no
	ld a,(0f20bh)		;492f   ; la Y del jugador
	and 0f8h		;4932   ; en filas de ocho puntos
	rrca			;4934
	rrca			;4935
	rrca			;4936
	ld c,a			;4937
	ld de,(0f220h)		;4938   ; su columna
	ld a,(0f300h)		;493c   ; primer regalo: 0 escondido, 1 encontrado, 2 fuera
	cp 001h		;493f   ; 1: ya lo ha encontrado
	jr z,sale_el_primero		;4941
	jr nc,mira_el_segundo		;4943   ; 2: ya salio
	ld hl,(0f306h)		;4945   ; columna del primero
	call compara_hl_de		;4948   ; la columna justa?
	jr nz,mira_el_segundo		;494b   ; no: mira el segundo
	ld a,(0f30ah)		;494d   ; altura del primero
	cp c			;4950   ; y la altura?
	jr nz,mira_el_segundo		;4951   ; no esta a esa altura
	ld hl,0f302h		;4953   ; vueltas que faltan en el sitio del primero
	dec (hl)			;4956   ; una vuelta mas en el sitio
	jr nz,mira_el_segundo		;4957   ; hacen falta tres
	ld a,001h		;4959
	ld (0f300h),a		;495b   ; primer regalo: 0 escondido, 1 encontrado, 2 fuera
	ld a,014h		;495e   ; 20 vueltas para que salga
	ld (0f304h),a		;4960   ; vueltas hasta que salga el primero
	jr mira_el_segundo		;4963
sale_el_primero:
	ld hl,0f304h		;4965   ; vueltas hasta que salga el primero
	dec (hl)			;4968
	jr nz,mira_el_segundo		;4969   ; todavia no
	ld a,002h		;496b
	ld (0f300h),a		;496d   ; primer regalo: 0 escondido, 1 encontrado, 2 fuera
	push de			;4970
	push bc			;4971
	ld a,(0f30ah)		;4972   ; su altura
	add a,a			;4975
	add a,a			;4976
	add a,a			;4977
	ld (0f298h),a		;4978   ; la Y del objeto
	ld hl,(0f220h)		;497b   ; columna del jugador en la calle
	ld de,0fff1h		;497e   ; la columna de la izquierda de la pantalla
	add hl,de			;4981
	ex de,hl			;4982
	ld hl,(0f306h)		;4983   ; columna del primero
	or a			;4986
	sbc hl,de		;4987   ; a que distancia esta el sitio
	ld a,l			;4989
	add a,a			;498a   ; por ocho: la X
	add a,a			;498b
	add a,a			;498c
	ld (0f299h),a		;498d   ; X del objeto
	ld hl,08780h		;4990   ; las uvas
	ld de,03a00h		;4993   ; en el dibujo de sprite 0x40
	ld bc,00040h		;4996   ; 64 bytes
	call 0005ch		;4999   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld b,004h		;499c   ; objeto 4: 3.000 puntos
	ld d,040h		;499e
	ld c,00dh		;49a0   ; color 13, magenta
	ld e,001h		;49a2
	call pon_objeto		;49a4
	pop bc			;49a7
	pop de			;49a8
	ret			;49a9
mira_el_segundo:		; Igual, con el segundo
	ld a,(0f301h)		;49aa   ; el segundo, igual
	cp 001h		;49ad   ; 1: encontrado
	jr z,sale_el_segundo		;49af   ; cuenta las 20 vueltas
	ret nc			;49b1   ; ya salio
	ld hl,(0f308h)		;49b2   ; columna del segundo
	call compara_hl_de		;49b5
	ret nz			;49b8   ; la columna justa?
	ld a,(0f30bh)		;49b9   ; altura del segundo
	cp c			;49bc   ; a esa altura?
	ret nz			;49bd   ; y la altura?
	ld hl,0f303h		;49be   ; y en el del segundo
	dec (hl)			;49c1
	ret nz			;49c2   ; hacen falta tres vueltas
	ld a,001h		;49c3
	ld (0f301h),a		;49c5   ; el segundo, igual
	ld a,014h		;49c8   ; 20 vueltas para que salga
	ld (0f305h),a		;49ca   ; y el segundo
	ret			;49cd
sale_el_segundo:
	ld hl,0f305h		;49ce   ; y el segundo
	dec (hl)			;49d1
	ret nz			;49d2   ; todavia no
	ld a,002h		;49d3
	ld (0f301h),a		;49d5   ; el segundo, igual
	push de			;49d8
	push bc			;49d9
	ld a,(0f30bh)		;49da   ; altura del segundo
	add a,a			;49dd
	add a,a			;49de
	add a,a			;49df
	ld (0f298h),a		;49e0   ; la Y del objeto
	ld hl,(0f220h)		;49e3   ; columna del jugador en la calle
	ld de,0fff1h		;49e6
	add hl,de			;49e9
	ex de,hl			;49ea
	ld hl,(0f308h)		;49eb   ; columna del segundo
	or a			;49ee
	sbc hl,de		;49ef
	ld a,l			;49f1
	add a,a			;49f2
	add a,a			;49f3
	add a,a			;49f4
	ld (0f299h),a		;49f5   ; y la X
	ld hl,08740h		;49f8   ; la manzana
	ld de,03a00h		;49fb   ; VRAM: dibujo de sprite 0x40
	ld bc,00040h		;49fe   ; 64 bytes
	call 0005ch		;4a01   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld b,004h		;4a04
	ld d,040h		;4a06
	ld c,008h		;4a08   ; color 8, rojo
	ld e,001h		;4a0a
	call pon_objeto		;4a0c
	pop bc			;4a0f
	pop de			;4a10
	ret			;4a11

; ----------------------------------------------------------------------
; ===== MANDOS =====
; ----------------------------------------------------------------------
lee_mandos:		; Direccion y disparador, o lo que diga la lista de la demostracion
	ld a,(0f293h)		;4a12   ; 0 vivo; de 1 a 5, muriendo
	or a			;4a15
	ret nz			;4a16   ; muerto, no
	ld a,(0f231h)		;4a17   ; 1: es la demostracion
	or a			;4a1a
	jr nz,mandos_demo		;4a1b   ; demostracion
	call lee_disparador		;4a1d
	ld a,(0f206h)		;4a20   ; distinto de 0: en el aire
	or a			;4a23
	ret nz			;4a24   ; en el aire no se cambia de rumbo
	call lee_direccion		;4a25
	ld (0f209h),bc		;4a28   ; BC = 1, 0 o -1: lo que se mueve en cada paso
	ret			;4a2c
mandos_demo:		; La demostracion lee su lista, pero un disparo de verdad empieza la partida
	call lee_disparador		;4a2d
	or a			;4a30
	jp nz,empieza_partida		;4a31   ; a jugar
	ld hl,0f25dh		;4a34   ; vueltas que dura la orden
	dec (hl)			;4a37   ; vueltas que faltan para la orden siguiente
	jr nz,aplica_demo		;4a38
orden_demo:		; Una orden: bits 0-4 cuanto dura, bit 5 derecha, bit 6 izquierda, bit 7 salta
	ld hl,(0f259h)		;4a3a   ; por donde va la demostracion
	inc hl			;4a3d
	ld (0f259h),hl		;4a3e   ; por donde va la demostracion
	ld a,(hl)			;4a41
	and 01fh		;4a42   ; duracion
	ld (0f25dh),a		;4a44   ; vueltas que dura la orden
	ld a,(hl)			;4a47
	and 080h		;4a48   ; el salto
	rlca			;4a4a
	ld (0f25ch),a		;4a4b   ; si manda saltar
	ld a,(hl)			;4a4e
	bit 6,a		;4a4f   ; izquierda
	ld c,007h		;4a51   ; 7: izquierda
	jr nz,guarda_direccion_demo		;4a53
	bit 5,a		;4a55   ; derecha
	ld c,003h		;4a57   ; 3: derecha
	jr nz,guarda_direccion_demo		;4a59
	ld c,000h		;4a5b   ; quieto
guarda_direccion_demo:
	ld a,c			;4a5d
	ld (0f25bh),a		;4a5e   ; direccion que manda la demostracion
aplica_demo:
	ld a,(0f25ch)		;4a61   ; si manda saltar
	ld (0f258h),a		;4a64   ; 1: salta
	ld a,(0f206h)		;4a67   ; distinto de 0: en el aire
	or a			;4a6a
	ret nz			;4a6b   ; en el aire no cambia
	ld a,(0f25bh)		;4a6c   ; direccion que manda la demostracion
	call direccion_a_paso		;4a6f
	ld (0f209h),bc		;4a72   ; rumbo: -1, 0 o 1
	ret			;4a76

; ----------------------------------------------------------------------
; ===== EL JUGADOR =====
; ----------------------------------------------------------------------
mueve_jugador:		; Anda, salta o muere
	ld a,(0f293h)		;4a77   ; 0 vivo; de 1 a 5, muriendo
	or a			;4a7a
	jp nz,muere		;4a7b   ; esta muriendo
	ld a,(0f206h)		;4a7e   ; distinto de 0: en el aire
	or a			;4a81
	jp nz,en_el_aire		;4a82   ; en el aire
	ld bc,(0f209h)		;4a85   ; rumbo: -1, 0 o 1
	ld a,c			;4a89
	or a			;4a8a
	jr z,mira_si_salta		;4a8b   ; quieto
	ld hl,0f20dh		;4a8d   ; hacia donde mira: 1 derecha
	ld a,c			;4a90
	inc a			;4a91   ; 1 se queda en 1 y -1 pasa a 0
	srl a		;4a92
	cp (hl)			;4a94   ; el mismo de antes?
	jr z,mira_si_salta		;4a95   ; ya miraba hacia ahi
	ld (hl),a			;4a97   ; ahora mira al otro lado
	ld a,002h		;4a98
	ld (00003h),a		;4a9a   ; escribe en 0x0003, que es la ROM de la BIOS: no hace nada
mira_si_salta:
	ld a,(0f258h)		;4a9d   ; 1: salta
	or a			;4aa0
	jr nz,empieza_salto		;4aa1   ; disparador
anda:		; Cuatro pasos por caracter (uno con el monopatin); al completar uno, la calle se mueve
	xor a			;4aa3
	ld (0f21ch),a		;4aa4   ; la calle, quieta de momento
	ld a,(0f270h)		;4aa7   ; pasos por caracter
	ld d,a			;4aaa
	ld a,(0f202h)		;4aab   ; pasos dados dentro del caracter
	add a,c			;4aae   ; un paso
	cp d			;4aaf   ; ya son los que tocan?
	ld d,a			;4ab0
	jr c,apunta_paso		;4ab1   ; aun dentro del caracter
	ld a,c			;4ab3
	ld (0f21ch),a		;4ab4   ; -1 o 1: a donde se mueve la calle
	or a			;4ab7
	jr z,elige_dibujo		;4ab8   ; no se ha movido
	ld hl,(0f220h)		;4aba   ; columna del jugador en la calle
	add hl,bc			;4abd   ; una columna
	push de			;4abe
	ld de,(0f224h)		;4abf   ; la calle es un anillo
	call compara_hl_de		;4ac3
	pop de			;4ac6
	jr c,apunta_columna		;4ac7   ; sigue dentro
	ld hl,00000h		;4ac9   ; por la derecha vuelve a 0
	ld a,c			;4acc
	cp 001h		;4acd   ; hacia la derecha?
	jr z,apunta_columna		;4acf
	ld hl,(0f224h)		;4ad1   ; por la izquierda, a la ultima
	dec hl			;4ad4
apunta_columna:
	ld (0f220h),hl		;4ad5   ; columna del jugador en la calle
	ld a,c			;4ad8
	cp 001h		;4ad9
	ld a,000h		;4adb   ; hacia la derecha empieza en 0
	jr z,apunta_paso		;4add
	ld a,(0f270h)		;4adf   ; y hacia la izquierda, en el ultimo paso
	dec a			;4ae2
apunta_paso:
	ld (0f202h),a		;4ae3   ; pasos dados dentro del caracter
elige_dibujo:
	ld a,(0f206h)		;4ae6   ; distinto de 0: en el aire
	or a			;4ae9
	jr nz,dibujo_del_salto		;4aea   ; en el aire, otro
	ld a,c			;4aec
	or a			;4aed
	push af			;4aee
	call nz,dibujo_andando		;4aef   ; andando
	pop af			;4af2
	call z,dibujo_quieto		;4af3   ; quieto
	ret			;4af6
dibujo_del_salto:
	call dibujo_en_el_aire		;4af7
	ret			;4afa
empieza_salto:		; El salto normal, o el alto si se lleva zapatilla y se pulsa arriba
	call sonido_salto		;4afb   ; su sonido
	ld a,0ffh		;4afe
	ld (0f206h),a		;4b00   ; en el aire
	push bc			;4b03
	call direccion_en_bits		;4b04   ; la direccion en bits
	pop bc			;4b07
	bit 3,a		;4b08   ; bit 3: arriba
	ld hl,04b60h		;4b0a   ; 33 puntos de alto
	ld a,000h		;4b0d
	jr z,guarda_salto		;4b0f   ; sin arriba, el normal
	ld a,(0f2b2h)		;4b11   ; cuantas zapatillas lleva
	or a			;4b14   ; zapatillas
	ld a,000h		;4b15
	jr z,guarda_salto		;4b17   ; sin zapatilla, tambien el normal
	ld hl,04b7bh		;4b19   ; 73 puntos
	ld a,001h		;4b1c   ; el alto da los puntos dobles al pisar
guarda_salto:
	ld (0f2abh),a		;4b1e   ; 1: salto alto, puntos dobles
	ld (0f207h),hl		;4b21   ; por donde va la lista del salto
	jr en_el_aire		;4b24
en_el_aire:		; Sigue el salto y se mueve con el rumbo que llevaba
	call paso_de_salto		;4b26
	ld bc,(0f209h)		;4b29   ; rumbo: -1, 0 o 1
	jp anda		;4b2d
paso_de_salto:		; Suma a la Y el siguiente valor de la lista; al llegar al suelo, acaba
	ld hl,(0f207h)		;4b30   ; por donde va la lista del salto
	ld a,(hl)			;4b33
	ld (0f296h),a		;4b34   ; lo que se mueve: con el bit 7, sube
	ld a,(0f20bh)		;4b37   ; Y del jugador
	add a,(hl)			;4b3a
	cp 085h		;4b3b   ; el suelo
	jr c,guarda_y		;4b3d   ; no ha llegado
	ld a,0ffh		;4b3f
	ld (0f205h),a		;4b41   ; no salta otra vez hasta que suelte el disparador
	xor a			;4b44
	ld (0f206h),a		;4b45   ; en el suelo
	ld (0f20fh),a		;4b48   ; el dibujo, desde el principio
	ld a,002h		;4b4b
	ld (0f20eh),a		;4b4d   ; vueltas con este dibujo
	ld a,085h		;4b50   ; se queda en Y = 0x85
guarda_y:
	ld (0f20bh),a		;4b52   ; Y del jugador
	inc hl			;4b55
	ld a,(hl)			;4b56
	cp 080h		;4b57   ; 0x80 cierra la lista
	jr nz,guarda_paso_de_salto		;4b59
	dec hl			;4b5b   ; repite el ultimo valor
guarda_paso_de_salto:
	ld (0f207h),hl		;4b5c   ; por donde va la lista del salto
	ret			;4b5f

; ----------------------------------------------------------------------
; DATOS t_salto: El salto normal: lo que se mueve la Y en cada vuelta
;   0x4b60..0x4b7b  (27 bytes)
DATA_t_salto:
	defb 0fbh,0fch,0fch,0fch,0fdh,0fdh,0fdh,0feh,0feh,0ffh,0ffh,0ffh,000h,000h,001h,001h,001h,002h,002h,003h,003h,003h,004h,004h,004h,005h,080h	; 4b60  ...........................

; ----------------------------------------------------------------------
; DATOS t_salto_alto: El salto con la zapatilla
;   0x4b7b..0x4ba8  (45 bytes)
DATA_t_salto_alto:
	defb 0fah,0fah,0fbh,0fbh,0fbh,0fbh,0fch,0fch,0fch,0fch,0fch,0fdh,0fdh,0fdh,0fdh,0feh,0feh,0feh,0ffh,0ffh,0ffh,000h,000h	; 4b7b  .......................
	defb 001h,001h,001h,002h,002h,002h,003h,003h,003h,003h,004h,004h,004h,004h,004h,005h,005h,005h,005h,006h,006h,080h	; 4b92  ......................

; ======================================================================
; CODIGO 0x4ba8..0x4c1c  (116 bytes)
; ======================================================================


dibujo_andando:		; Cambia cada tres vueltas
	ld hl,0f20eh		;4ba8   ; vueltas con este dibujo
	inc (hl)			;4bab   ; vueltas con este dibujo
	ld a,(hl)			;4bac
	cp 003h		;4bad   ; tres vueltas
	ret c			;4baf   ; aun no
	ld (hl),000h		;4bb0
	ld a,(0f20fh)		;4bb2   ; que dibujo de los dos de andar
	inc a			;4bb5
	cp 002h		;4bb6   ; dos dibujos por lado
	jr c,pon_dibujo_andando		;4bb8
	xor a			;4bba
pon_dibujo_andando:
	ld (0f20fh),a		;4bbb   ; que dibujo de los dos de andar
	ld c,a			;4bbe
	ld a,(0f2a8h)		;4bbf   ; con el monopatin, otros dos
	or a			;4bc2
	jr nz,dibujo_con_monopatin		;4bc3
	ld a,(0f20dh)		;4bc5   ; hacia donde mira: 1 derecha
	add a,a			;4bc8   ; el lado, por dos
	add a,c			;4bc9
	add a,002h		;4bca   ; del 2 en adelante
	ld (0f210h),a		;4bcc   ; numero de dibujo del jugador
	ret			;4bcf
dibujo_con_monopatin:
	ld a,(0f20dh)		;4bd0   ; hacia donde mira: 1 derecha
	add a,008h		;4bd3   ; 8 o 9: agachado
	ld (0f210h),a		;4bd5   ; numero de dibujo del jugador
	ret			;4bd8
dibujo_quieto:
	ld a,002h		;4bd9
	ld (0f20eh),a		;4bdb   ; vueltas con este dibujo
	xor a			;4bde
	ld (0f20fh),a		;4bdf   ; que dibujo de los dos de andar
	ld a,(0f20dh)		;4be2   ; hacia donde mira: 1 derecha
	add a,000h		;4be5   ; 0 o 1
	ld (0f210h),a		;4be7   ; numero de dibujo del jugador
	ret			;4bea
dibujo_en_el_aire:
	ld a,(0f20dh)		;4beb   ; hacia donde mira: 1 derecha
	add a,006h		;4bee   ; 6 o 7
	ld (0f210h),a		;4bf0   ; numero de dibujo del jugador
	ret			;4bf3
pinta_jugador:		; Dos sprites, uno encima de otro: el 0 blanco y el 1 rojo
	ld hl,(0f20bh)		;4bf4   ; X e Y
	dec l			;4bf7   ; el VDP pinta una linea mas abajo
	ld (0f180h),hl		;4bf8   ; los 32 sprites en RAM
	ld (0f184h),hl		;4bfb   ; Y del sprite 1
	ld a,(0f210h)		;4bfe   ; que dibujo
	add a,a			;4c01
	ld c,a			;4c02
	ld b,000h		;4c03
	ld ix,04c1ch		;4c05   ; la tabla da los dos numeros de sprite
	add ix,bc		;4c09
	ld l,(ix+000h)		;4c0b
	ld h,00fh		;4c0e   ; blanco
	ld (0f182h),hl		;4c10   ; dibujo del fuego
	ld l,(ix+001h)		;4c13
	ld h,006h		;4c16   ; rojo
	ld (0f186h),hl		;4c18   ; dibujo y color del sprite 1
	ret			;4c1b

; ----------------------------------------------------------------------
; DATOS t_dibujos_jugador: Doce dibujos: numero de sprite blanco y rojo
;   0x4c1c..0x4c34  (24 bytes)
DATA_t_dibujos_jugador:
	defb 028h,02ch	; 4c1c
	defb 010h,014h	; 4c1e
	defb 020h,024h	; 4c20
	defb 018h,01ch	; 4c22
	defb 008h,00ch	; 4c24
	defb 000h,004h	; 4c26
	defb 018h,01ch	; 4c28
	defb 000h,004h	; 4c2a
	defb 030h,034h	; 4c2c
	defb 038h,03ch	; 4c2e
	defb 058h,05ch	; 4c30
	defb 050h,054h	; 4c32

; ======================================================================
; CODIGO 0x4c34..0x4ce3  (175 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== MORIR =====
; ----------------------------------------------------------------------
muere:		; Cinco fases en 0xF293
	dec a			;4c34
	jp z,muere_1		;4c35   ; 1: acaba de morir
	dec a			;4c38
	jp z,muere_2		;4c39   ; 2: primer bote
	dec a			;4c3c
	jp z,muere_3		;4c3d   ; 3: segundo bote
	dec a			;4c40
	jp z,muere_4		;4c41   ; 4: tumbado
	ret			;4c44
muere_1:		; Sale despedido hacia atras
	call sonido_muerte		;4c45   ; su sonido
	xor a			;4c48
	ld (0f291h),a		;4c49   ; si sonaba la vida extra, se pierde lo guardado
	ld a,(0f20dh)		;4c4c   ; hacia donde mira: 1 derecha
	xor 001h		;4c4f   ; al lado contrario del que mira
	add a,a			;4c51
	dec a			;4c52
	ld (0f209h),a		;4c53   ; rumbo: -1, 0 o 1
	xor a			;4c56
	ld (0f21ch),a		;4c57   ; la calle se para
	ld hl,04ce3h		;4c5a   ; primer bote
	ld (0f207h),hl		;4c5d   ; por donde va la lista del salto
	ld a,001h		;4c60
	ld (0f206h),a		;4c62   ; distinto de 0: en el aire
	ld a,(0f20dh)		;4c65   ; hacia donde mira: 1 derecha
	add a,00ah		;4c68   ; dibujo 10 u 11: boca arriba
	ld (0f210h),a		;4c6a   ; numero de dibujo del jugador
	ld hl,0f293h		;4c6d   ; 0 vivo; de 1 a 5, muriendo
	inc (hl)			;4c70   ; a la fase siguiente
	xor a			;4c71
	ld (0f2a7h),a		;4c72   ; 1: ha cogido una zapatilla (no lo lee nadie)
	ld a,(0f2b2h)		;4c75   ; zapatillas
	or a			;4c78
	ret z			;4c79   ; no llevaba
	ld hl,0f2b2h		;4c7a   ; cuantas zapatillas lleva
	dec (hl)			;4c7d   ; se pierde una
	ret			;4c7e
muere_2:		; El primer bote
	call arrastra		;4c7f
	call paso_de_salto		;4c82
	ld a,(0f206h)		;4c85   ; distinto de 0: en el aire
	or a			;4c88
	ret nz			;4c89   ; hasta tocar el suelo
	di			;4c8a
	ld a,040h		;4c8b   ; calla
	ld (0f001h),a		;4c8d   ; estado de la voz A
	ld (0f021h),a		;4c90   ; estado de la voz B
	ld (0f041h),a		;4c93   ; estado de la voz C
	ei			;4c96
	call sonido_golpe		;4c97   ; golpe
	ld hl,04d11h		;4c9a   ; segundo bote, mas bajo
	ld (0f207h),hl		;4c9d   ; por donde va la lista del salto
	ld a,001h		;4ca0
	ld (0f206h),a		;4ca2   ; distinto de 0: en el aire
	ld hl,0f293h		;4ca5   ; 0 vivo; de 1 a 5, muriendo
	inc (hl)			;4ca8
	ret			;4ca9
muere_3:		; El segundo bote
	call arrastra		;4caa
	call paso_de_salto		;4cad
	ld a,(0f206h)		;4cb0   ; distinto de 0: en el aire
	or a			;4cb3
	ret nz			;4cb4   ; hasta tocar el suelo
	call sonido_golpe		;4cb5   ; golpe
	ld hl,0003ch		;4cb8   ; 60 vueltas tumbado
	ld (0f294h),hl		;4cbb   ; vueltas tumbado
	ld hl,0f293h		;4cbe   ; 0 vivo; de 1 a 5, muriendo
	inc (hl)			;4cc1
	ret			;4cc2
muere_4:		; Espera y desaparece
	ld hl,(0f294h)		;4cc3   ; vueltas tumbado
	dec hl			;4cc6
	ld (0f294h),hl		;4cc7   ; vueltas tumbado
	ld a,h			;4cca
	or l			;4ccb
	ret nz			;4ccc   ; todavia no
	ld a,0e0h		;4ccd   ; fuera de la pantalla
	ld (0f20bh),a		;4ccf   ; Y del jugador
	ld hl,0f293h		;4cd2   ; 0 vivo; de 1 a 5, muriendo
	inc (hl)			;4cd5
	ret			;4cd6
arrastra:		; Al morir se mueve el, no la calle
	ld a,(0f209h)		;4cd7   ; rumbo: -1, 0 o 1
	ld c,a			;4cda
	ld a,(0f20ch)		;4cdb   ; X del jugador
	add a,c			;4cde
	ld (0f20ch),a		;4cdf   ; X del jugador
	ret			;4ce2

; ----------------------------------------------------------------------
; DATOS t_bote_1: La muerte, primer bote
;   0x4ce3..0x4d11  (46 bytes)
DATA_t_bote_1:
	defb 0fch,0fch,0fch,0fch,0fdh,0fdh,0fdh,0fdh,0fdh,0feh,0feh,0feh,0feh,0feh,0feh,000h,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h	; 4ce3  .......................
	defb 000h,000h,001h,001h,001h,001h,001h,002h,002h,002h,002h,002h,002h,003h,003h,003h,003h,003h,004h,004h,004h,004h,080h	; 4cfa  .......................

; ----------------------------------------------------------------------
; DATOS t_bote_2: Y el segundo
;   0x4d11..0x4d2e  (29 bytes)
DATA_t_bote_2:
	defb 0fch,0fch,0fdh,0fdh,0fdh,0fdh,0feh,0feh,0feh,0feh,0ffh,0ffh,0ffh,000h,000h,001h,001h,001h,002h,002h,002h,002h,003h,003h,003h,003h,004h,004h,080h	; 4d11  .............................

; ======================================================================
; CODIGO 0x4d2e..0x4e94  (358 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== VENTANAS =====
; Seis bytes: +0 quien hay dentro (0 nadie, 2 el chico, 3 la chica) con el bit 6 si ya se abrio y el 5 si se esta abriendo; +1 fila; +2 y +3 columna; +4 dibujo; +5 vueltas que le quedan.
; ----------------------------------------------------------------------
mira_ventanas:		; Repasa las ventanas de los tramos que se ven
	ld a,(0f293h)		;4d2e   ; 0 vivo; de 1 a 5, muriendo
	or a			;4d31
	ret nz			;4d32   ; muriendo, no
	ld hl,(0f218h)		;4d33   ; el tramo que asoma por la izquierda
	ld de,(0f21eh)		;4d36   ; la lista de tramos de la ronda
	or a			;4d3a
	sbc hl,de		;4d3b   ; su numero de orden
	ex de,hl			;4d3d
	ld hl,0ef2ch		;4d3e   ; tres bytes por tramo
	add hl,de			;4d41
	add hl,de			;4d42
	add hl,de			;4d43
	inc hl			;4d44   ; el siguiente
	inc hl			;4d45
	inc hl			;4d46
	ld b,006h		;4d47   ; seis tramos como mucho
siguiente_tramo:
	ld a,(hl)			;4d49
	inc hl			;4d4a
	dec a			;4d4b
	cp 0feh		;4d4c   ; 0: sin ventanas; FF: fin de la lista
	jr c,ventanas_del_tramo		;4d4e
	inc hl			;4d50
	inc hl			;4d51
	dec b			;4d52
	ret z			;4d53   ; vistos los seis
	inc a			;4d54
	jp z,siguiente_tramo		;4d55   ; sin ventanas: al siguiente
	ret			;4d58   ; fin de la lista de tramos
ventanas_del_tramo:		; Desde la primera de este tramo, quince ventanas seguidas
	ld e,(hl)			;4d59
	inc hl			;4d5a
	ld d,(hl)			;4d5b
	push de			;4d5c
	pop ix		;4d5d
	ld hl,(0f226h)		;4d5f   ; la columna donde estaba el jugador
	ld a,(0f20bh)		;4d62   ; su Y
	srl a		;4d65   ; entre ocho
	srl a		;4d67
	srl a		;4d69
	ld e,a			;4d6b
	dec e			;4d6c   ; las tres filas del marcador
	dec e			;4d6d
	dec e			;4d6e
	ld b,00fh		;4d6f   ; quince
una_ventana:
	ld d,(ix+000h)		;4d71   ; quien hay y si esta abierta
	bit 7,d		;4d74   ; el 0x80 del final
	ret nz			;4d76   ; fin
	push bc			;4d77
	bit 6,d		;4d78   ; ya abierta?
	call z,la_toca		;4d7a
	bit 5,d		;4d7d   ; abriendose?
	call nz,abriendo_ventana		;4d7f
	ld bc,00006h		;4d82   ; seis bytes por ventana
	add ix,bc		;4d85
	pop bc			;4d87
	djnz una_ventana		;4d88
	ret			;4d8a
la_toca:		; La abre si el jugador pasa por su columna a su altura
	ld a,h			;4d8b
	cp (ix+003h)		;4d8c   ; su columna, byte alto
	ret nz			;4d8f   ; la misma columna
	ld a,l			;4d90
	cp (ix+002h)		;4d91   ; su columna
	ret nz			;4d94   ; no es su columna
	ld a,e			;4d95   ; la fila de la cabeza
	sub (ix+001h)		;4d96   ; su fila
	cp 002h		;4d99   ; la suya o la siguiente
	ret nc			;4d9b   ; ni su altura
	set 6,(ix+000h)		;4d9c   ; abierta
	set 5,(ix+000h)		;4da0   ; y abriendose
	ld (ix+005h),00ch		;4da4   ; 12 vueltas por dibujo
	ld (ix+004h),001h		;4da8   ; primer dibujo
	push hl			;4dac
	push de			;4dad
	push bc			;4dae
	ld de,00050h		;4daf   ; 50 puntos
	call suma_puntos		;4db2
	ld hl,0f2b5h		;4db5   ; ventanas abiertas
	inc (hl)			;4db8   ; una mas
	ld a,(ix+000h)		;4db9   ; quien hay
	and 00fh		;4dbc   ; quien hay dentro
	cp 002h		;4dbe
	jr c,abre_vacia		;4dc0   ; nadie
	cp 004h		;4dc2
	jr nc,abre_vacia		;4dc4   ; tampoco
	call musica_encontrado		;4dc6   ; alguien: musiquilla
	jr ventana_tocada		;4dc9
abre_vacia:
	call sonido_ventana		;4dcb
ventana_tocada:
	pop bc			;4dce
	pop de			;4dcf
	pop hl			;4dd0
	ret			;4dd1
donde_en_la_copia:		; HL = 0xE800 + 80 x (fila + 1) + columna
	inc l			;4dd2
	ld h,000h		;4dd3
	add hl,hl			;4dd5
	add hl,hl			;4dd6
	add hl,hl			;4dd7
	add hl,hl			;4dd8   ; por 16
	ld b,h			;4dd9
	ld c,l			;4dda
	add hl,hl			;4ddb
	add hl,hl			;4ddc
	add hl,bc			;4ddd   ; por 80
	add hl,de			;4dde
	ld de,0e800h		;4ddf   ; la copia de la calle: 19 filas de 80
	add hl,de			;4de2
	ret			;4de3
abriendo_ventana:		; Cada 12 vueltas, el dibujo siguiente
	dec (ix+005h)		;4de4   ; vueltas de este dibujo
	ret nz			;4de7   ; aun no
	push de			;4de8
	push hl			;4de9
	push bc			;4dea
	ld (ix+005h),00ch		;4deb   ; vueltas de este dibujo
	ld hl,(0f226h)		;4def   ; solo se pinta si cae en los 80 caracteres
	ld de,00012h		;4df2   ; 18 a la izquierda del jugador
	or a			;4df5
	sbc hl,de		;4df6
	ex de,hl			;4df8
	ld l,(ix+002h)		;4df9   ; su columna
	ld h,(ix+003h)		;4dfc   ; su columna, byte alto
	or a			;4dff
	sbc hl,de		;4e00
	ld de,00025h		;4e02   ; y hasta 37
	call compara_hl_de		;4e05
	jr nc,siguiente_dibujo		;4e08   ; no se ve: no la pinta
	ld de,00014h		;4e0a   ; de la pantalla a la copia
	add hl,de			;4e0d
	ex de,hl			;4e0e
	call pinta_ventana		;4e0f
siguiente_dibujo:
	pop bc			;4e12
	pop hl			;4e13
	pop de			;4e14
	inc (ix+004h)		;4e15   ; cual de sus dibujos
	ld a,(ix+004h)		;4e18   ; en el 2 sale quien haya
	cp 002h		;4e1b
	jr z,sale_alguien		;4e1d
	cp 004h		;4e1f   ; el 3, abierta del todo
	ret c			;4e21   ; aun no
	res 5,(ix+000h)		;4e22   ; ya no se mueve
	dec (ix+004h)		;4e26   ; y se queda en el 3
	ret			;4e29
sale_alguien:		; El chico (2) o la chica (3) se asoman
	ld a,(ix+000h)		;4e2a   ; quien hay y si esta abierta
	and 00fh		;4e2d   ; quien hay dentro
	cp 002h		;4e2f
	ret c			;4e31   ; vacia
	cp 004h		;4e32
	ret nc			;4e34   ; nadie
	push af			;4e35
	ld a,(ix+001h)		;4e36   ; su fila
	add a,003h		;4e39   ; su Y, desde la fila de la ventana
	add a,a			;4e3b
	add a,a			;4e3c
	add a,a			;4e3d
	add a,005h		;4e3e   ; unos puntos mas abajo
	ld c,a			;4e40
	ld e,(ix+002h)		;4e41   ; y su columna
	ld d,(ix+003h)		;4e44   ; su columna, byte alto
	dec de			;4e47
	pop af			;4e48
	ld hl,0f27dh		;4e49   ; la chica
	cp 003h		;4e4c   ; es la chica?
	jr z,asomado		;4e4e
	push bc			;4e50
	push de			;4e51
	push ix		;4e52
	call mira_al_jugador		;4e54   ; el chico: hacia donde saldra andando
	pop ix		;4e57
	pop de			;4e59
	pop bc			;4e5a
	ld hl,0f273h		;4e5b   ; el chico: 0 escondido, 1 asomado, 2 en la calle
asomado:
	ld (hl),001h		;4e5e   ; 1: en la ventana
	inc hl			;4e60
	ld (hl),c			;4e61   ; su Y
	inc hl			;4e62
	ld (hl),e			;4e63   ; su columna
	inc hl			;4e64
	ld (hl),d			;4e65
	inc hl			;4e66
	ld (hl),028h		;4e67   ; 40 vueltas antes de bajar (solo cuenta para el chico)
	ret			;4e69
pinta_ventana:		; Pinta el dibujo +4 de la ventana en la columna DE de la copia
	ld l,(ix+001h)		;4e6a   ; su fila
	call donde_en_la_copia		;4e6d
	ex de,hl			;4e70
	ld l,(ix+004h)		;4e71   ; cual de sus dibujos
	call copia_dibujo_ventana		;4e74
	ret			;4e77
copia_dibujo_ventana:		; Cuatro por tres caracteres
	ld h,000h		;4e78
	add hl,hl			;4e7a
	add hl,hl			;4e7b
	add hl,hl			;4e7c
	add hl,hl			;4e7d   ; 16 bytes por dibujo
	ld bc,04e94h		;4e7e
	add hl,bc			;4e81
	ld b,003h		;4e82   ; tres filas
copia_fila_ventana:
	push bc			;4e84
	ld bc,00004h		;4e85
	ldir		;4e88
	ex de,hl			;4e8a
	ld bc,0004ch		;4e8b   ; a la fila siguiente
	add hl,bc			;4e8e
	ex de,hl			;4e8f
	pop bc			;4e90
	djnz copia_fila_ventana		;4e91
	ret			;4e93

; ----------------------------------------------------------------------
; DATOS t_ventana: Los cuatro dibujos de una ventana, 4x3 caracteres y cuatro
;   de relleno
;   0x4e94..0x4ed4  (64 bytes)
DATA_t_ventana:
	defb 0c0h,0c1h,0c2h,0c3h	; 4e94
	defb 0c4h,0c5h,0c6h,0c7h	; 4e98
	defb 0c8h,0c9h,0cah,0cbh	; 4e9c
	defb 000h,000h,000h,000h	; 4ea0
	defb 0c0h,0cdh,0ceh,0c3h	; 4ea4
	defb 0c4h,0d1h,0d2h,0c7h	; 4ea8
	defb 0c8h,0d5h,0d6h,0cbh	; 4eac
	defb 000h,000h,000h,000h	; 4eb0
	defb 0d8h,0e5h,0e6h,0dbh	; 4eb4
	defb 0dch,0e9h,0eah,0dfh	; 4eb8
	defb 0e0h,0edh,0eeh,0e3h	; 4ebc
	defb 000h,000h,000h,000h	; 4ec0
	defb 0e4h,0e5h,0e6h,0e7h	; 4ec4
	defb 0e8h,0e9h,0eah,0ebh	; 4ec8
	defb 0ech,0edh,0eeh,0efh	; 4ecc
	defb 000h,000h,000h,000h	; 4ed0

; ======================================================================
; CODIGO 0x4ed4..0x4f22  (78 bytes)
; ======================================================================


lee_disparador:		; A = 1 solo cuando se acaba de apretar
	call disparador		;4ed4
	ld c,a			;4ed7
	ld a,(0f205h)		;4ed8   ; seguia apretado?
	or a			;4edb
	jr nz,seguia_apretado		;4edc
	ld a,c			;4ede
	or a			;4edf
	jr z,guarda_disparador		;4ee0
	ld a,001h		;4ee2
	ld (0f205h),a		;4ee4   ; apretado
	ld a,c			;4ee7
guarda_disparador:
	ld (0f258h),a		;4ee8   ; 1: salta
	ret			;4eeb
seguia_apretado:		; No cuenta hasta que se suelte
	ld a,c			;4eec
	or a			;4eed
	ld a,000h		;4eee
	jr nz,guarda_disparador		;4ef0
	xor a			;4ef2
	ld (0f205h),a		;4ef3   ; 1: el disparador sigue apretado
	jr guarda_disparador		;4ef6
lee_direccion:		; BC = -1 izquierda, 1 derecha, 0 nada
	call cursores_o_mando		;4ef8
direccion_a_paso:		; Lo mismo con A = 0 a 8
	ld (0f203h),a		;4efb   ; direccion del mando, de 0 a 8
	call direccion_en_bits		;4efe
	ld (0f204h),a		;4f01   ; la misma, en bits
	ld bc,0ffffh		;4f04   ; izquierda
	bit 0,a		;4f07
	ret nz			;4f09
	ld bc,00001h		;4f0a   ; derecha
	bit 1,a		;4f0d
	ret nz			;4f0f
	ld bc,00000h		;4f10   ; ni a un lado ni al otro
	ret			;4f13
direccion_en_bits:		; Bit 0 izquierda, 1 derecha, 2 abajo, 3 arriba
	push hl			;4f14
	ld a,(0f203h)		;4f15   ; direccion del mando, de 0 a 8
	ld hl,04f22h		;4f18   ; la tabla
	ld c,a			;4f1b
	ld b,000h		;4f1c
	add hl,bc			;4f1e
	ld a,(hl)			;4f1f
	pop hl			;4f20
	ret			;4f21

; ----------------------------------------------------------------------
; DATOS t_direcciones: Los bits de cada direccion de GTSTCK, de 0 a 8
;   0x4f22..0x4f2b  (9 bytes)
DATA_t_direcciones:
	defb 000h,008h,00ah,002h,006h,004h,005h,001h,009h	; 4f22  .........

; ======================================================================
; CODIGO 0x4f2b..0x4f9f  (116 bytes)
; ======================================================================


cursores_o_mando:		; Los cursores y, si no hay nada, el mando 1
	ld a,000h		;4f2b   ; cursores
	call gtstck		;4f2d
	or a			;4f30
	ret nz			;4f31   ; si hay algo, vale
	ld a,001h		;4f32   ; mando 1
	call gtstck		;4f34
	ret			;4f37
gtstck:		; Guarda los registros
	push hl			;4f38
	push de			;4f39
	push bc			;4f3a
	call 000d5h		;4f3b   ; BIOS GTSTCK - Returns the joystick status
	pop bc			;4f3e
	pop de			;4f3f
	pop hl			;4f40
	ret			;4f41
disparador:		; Barra, boton 1 y boton 2 del mando 1
	ld a,000h		;4f42   ; la barra
	call 000d8h		;4f44   ; BIOS GTTRIG - Returns current trigger status
	or a			;4f47
	ret nz			;4f48   ; vale
	ld a,001h		;4f49   ; boton 1
	call 000d8h		;4f4b   ; BIOS GTTRIG - Returns current trigger status
	or a			;4f4e
	ret nz			;4f4f   ; vale
	ld a,003h		;4f50   ; boton 2
	call 000d8h		;4f52   ; BIOS GTTRIG - Returns current trigger status
	ret			;4f55
compara_hl_de:		; Los indicadores de HL - DE
	push hl			;4f56
	or a			;4f57
	sbc hl,de		;4f58
	pop hl			;4f5a
	ret			;4f5b

; ----------------------------------------------------------------------
; ===== PUNTOS Y TIEMPO =====
; Seis cifras, dos por byte, en 0xF228-0xF22A.
; ----------------------------------------------------------------------
suma_miles:		; Suma DE x 100: D decenas y centenas de millar, E miles
	ld b,d			;4f5c
	ld d,e			;4f5d
	ld e,000h		;4f5e
	jr suma_seis_cifras		;4f60
suma_puntos:		; Suma DE (cuatro cifras). En la demostracion no
	ld a,(0f231h)		;4f62   ; 1: es la demostracion
	or a			;4f65
	ret nz			;4f66   ; demostracion
	ld b,000h		;4f67
suma_seis_cifras:		; B, D y E
	ld hl,0f22ah		;4f69   ; el byte de abajo
	ld a,(hl)			;4f6c
	or a			;4f6d
	add a,e			;4f6e
	daa			;4f6f   ; en decimal
	ld (hl),a			;4f70
	dec hl			;4f71   ; el de en medio
	ld a,(hl)			;4f72
	adc a,d			;4f73
	daa			;4f74
	ld (hl),a			;4f75
	dec hl			;4f76
	ld a,(hl)			;4f77   ; y el de arriba
	adc a,b			;4f78
	daa			;4f79
	ld (hl),a			;4f7a
	call c,tope_de_puntos		;4f7b   ; pasa de 999.999: se queda ahi
	call pinta_puntos		;4f7e   ; pinta los puntos
	call llega_al_umbral		;4f81   ; llega al umbral de vida?
	ret c			;4f84   ; no
	call musica_vida_extra		;4f85   ; la musiquilla
	ld hl,0f235h		;4f88   ; vidas de reserva
	inc (hl)			;4f8b   ; una vida mas
	call pinta_vidas		;4f8c   ; pinta las vidas
siguiente_umbral:		; Pasa al siguiente valor de la tabla
	ld hl,(0f28fh)		;4f8f   ; el umbral de vida extra que viene
	ld de,0f22eh		;4f92   ; a cuantos puntos toca vida extra
	ldi		;4f95   ; tres bytes
	ldi		;4f97
	ldi		;4f99
	ld (0f28fh),hl		;4f9b   ; el umbral de vida extra que viene
	ret			;4f9e

; ----------------------------------------------------------------------
; DATOS t_umbrales: Vida extra a los 10.000, 20.000, 50.000, 100.000 y cada
;   100.000 hasta 900.000; 999999, nunca
;   0x4f9f..0x4fc6  (39 bytes)
DATA_t_umbrales:
	defb 001h,000h,000h	; 4f9f
	defb 002h,000h,000h	; 4fa2
	defb 005h,000h,000h	; 4fa5
	defb 010h,000h,000h	; 4fa8
	defb 020h,000h,000h	; 4fab
	defb 030h,000h,000h	; 4fae
	defb 040h,000h,000h	; 4fb1
	defb 050h,000h,000h	; 4fb4
	defb 060h,000h,000h	; 4fb7
	defb 070h,000h,000h	; 4fba
	defb 080h,000h,000h	; 4fbd
	defb 090h,000h,000h	; 4fc0
	defb 099h,099h,099h	; 4fc3

; ======================================================================
; CODIGO 0x4fc6..0x5225  (607 bytes)
; ======================================================================


primer_umbral:
	ld hl,04f9fh		;4fc6   ; desde el primero
	ld (0f28fh),hl		;4fc9   ; el umbral de vida extra que viene
	call siguiente_umbral		;4fcc
	ret			;4fcf
llega_al_umbral:		; CF = 1 si los puntos no llegan
	ld hl,0f22eh		;4fd0   ; a cuantos puntos toca vida extra
	ld de,0f228h		;4fd3   ; los puntos: seis cifras
	ld a,(hl)			;4fd6
	cp 099h		;4fd7   ; 99: ya no hay mas
	scf			;4fd9
	ret z			;4fda   ; sin mas vidas
	ld a,(de)			;4fdb
	cp (hl)			;4fdc   ; distintos: ya se sabe
	ret nz			;4fdd
	inc hl			;4fde
	inc de			;4fdf
	ld a,(de)			;4fe0
	cp (hl)			;4fe1
	ret nz			;4fe2
	inc hl			;4fe3
	inc de			;4fe4
	ld a,(de)			;4fe5
	cp (hl)			;4fe6
	ret			;4fe7
tope_de_puntos:		; 999.999
	ld hl,0f228h		;4fe8   ; los puntos: seis cifras
	ld (hl),099h		;4feb
	inc hl			;4fed
	ld (hl),099h		;4fee
	inc hl			;4ff0
	ld (hl),099h		;4ff1
	ret			;4ff3
baja_tiempo:		; Cada 280 vueltas, un punto menos de TIME; sin ninguno, muere
	ld a,(0f293h)		;4ff4   ; 0 vivo; de 1 a 5, muriendo
	or a			;4ff7
	ret nz			;4ff8   ; muriendo, no
	ld hl,(0f233h)		;4ff9   ; vueltas que le quedan a este punto de TIME
	dec hl			;4ffc   ; una vuelta menos
	ld (0f233h),hl		;4ffd   ; vueltas que le quedan a este punto de TIME
	ld a,h			;5000
	or l			;5001
	ret nz			;5002   ; aun no
	ld hl,00118h		;5003   ; otras 280
	ld (0f233h),hl		;5006   ; vueltas que le quedan a este punto de TIME
	ld hl,0f232h		;5009   ; TIME
	ld a,(hl)			;500c
	or a			;500d
	jr z,sin_tiempo		;500e   ; se acabo
	dec (hl)			;5010   ; un punto menos
	call pinta_tiempo		;5011   ; pinta la barra
	ret			;5014
sin_tiempo:
	ld a,001h		;5015
	ld (0f293h),a		;5017   ; a morir
	ret			;501a

; ----------------------------------------------------------------------
; ===== DESPLAZAMIENTO =====
; ----------------------------------------------------------------------
mueve_calle:		; Un caracter a un lado, si el jugador ha completado los cuatro pasos
	ld a,(0f21ch)		;501b   ; a donde se mueve la calle en esta vuelta
	or a			;501e
	ret z			;501f   ; no toca
	cp 001h		;5020
	jp z,a_la_derecha		;5022   ; hacia la derecha
	cp 0ffh		;5025   ; sobra: salta igual
	jp a_la_izquierda		;5027
a_la_derecha:
	call corre_a_la_izquierda		;502a
	call tramo_por_la_derecha		;502d   ; anade un tramo por la derecha si hace falta
	call tramo_por_la_izquierda		;5030   ; y por la izquierda
	ret			;5033
a_la_izquierda:
	call corre_a_la_derecha		;5034
	call tramo_por_la_derecha		;5037
	call tramo_por_la_izquierda		;503a
	ret			;503d
corre_a_la_izquierda:		; Todo un caracter a la izquierda y la columna nueva del suelo
	call mueve_copia_izquierda		;503e
	ld hl,0e84fh		;5041   ; la marca de la columna 79
	ld (hl),000h		;5044   ; sin marca en la columna nueva
	call suelo_por_la_derecha		;5046
	ld hl,0f214h		;5049   ; donde acaba lo pintado por la derecha
	dec (hl)			;504c   ; el borde derecho queda uno mas cerca
	ld hl,0f215h		;504d   ; cuanto asoma lo pintado por la izquierda
	inc (hl)			;5050   ; y el izquierdo, uno mas lejos
	call mira_los_bordes		;5051
	ret			;5054
suelo_por_la_derecha:
	ld a,(0f21ah)		;5055   ; la columna del suelo del borde derecho
	inc a			;5058   ; la columna siguiente de las seis
	cp 006h		;5059   ; pasa de la quinta?
	jr c,pon_suelo_derecho		;505b
	xor a			;505d
pon_suelo_derecho:
	ld (0f21ah),a		;505e   ; la columna del suelo del borde derecho
	ld a,(0f21bh)		;5061   ; la del borde izquierdo
	inc a			;5064
	cp 006h		;5065   ; pasa de la quinta?
	jr c,columna_nueva_derecha		;5067
	xor a			;5069
columna_nueva_derecha:
	ld (0f21bh),a		;506a   ; la del borde izquierdo
	ld hl,0ecafh		;506d   ; fila 14, columna 79
	ld a,(0f21ah)		;5070   ; la columna del suelo del borde derecho
	call columna_de_suelo		;5073
	ret			;5076
corre_a_la_derecha:		; Lo contrario
	call mueve_copia_derecha		;5077
	ld hl,0e800h		;507a   ; la copia de la calle: 19 filas de 80
	ld (hl),000h		;507d   ; sin marca en la columna nueva
	call suelo_por_la_izquierda		;507f
	ld hl,0f214h		;5082   ; donde acaba lo pintado por la derecha
	inc (hl)			;5085
	ld hl,0f215h		;5086   ; cuanto asoma lo pintado por la izquierda
	dec (hl)			;5089
	call mira_los_bordes		;508a
	ret			;508d
suelo_por_la_izquierda:
	ld a,(0f21ah)		;508e   ; la columna del suelo del borde derecho
	sub 001h		;5091
	jr nc,pon_suelo_izquierdo		;5093   ; no llega a menos uno
	ld a,005h		;5095   ; antes de la 0, la 5
pon_suelo_izquierdo:
	ld (0f21ah),a		;5097   ; la columna del suelo del borde derecho
	ld a,(0f21bh)		;509a   ; la del borde izquierdo
	sub 001h		;509d
	jr nc,columna_nueva_izquierda		;509f
	ld a,005h		;50a1
columna_nueva_izquierda:
	ld (0f21bh),a		;50a3   ; la del borde izquierdo
	ld hl,0ec60h		;50a6   ; fila 14, columna 0
	ld a,(0f21bh)		;50a9   ; la del borde izquierdo
	call columna_de_suelo		;50ac
	ret			;50af
mira_los_bordes:		; Si se ha ido un tramo entero, lo quita de la cuenta
	call borde_izquierdo		;50b0
	call borde_derecho		;50b3
	ret			;50b6
borde_izquierdo:
	ld a,(0e800h)		;50b7   ; la copia de la calle: 19 filas de 80
	cp 0feh		;50ba   ; en la columna 0 empieza un tramo: el de antes ya no se ve
	ret nz			;50bc   ; no: nada que quitar
	call mide_desde_la_izquierda		;50bd   ; su ancho
	ld a,(0f215h)		;50c0   ; cuanto asoma lo pintado por la izquierda
	sub c			;50c3   ; menos lo que ocupaba
	ld (0f215h),a		;50c4   ; cuanto asoma lo pintado por la izquierda
	ld hl,(0f218h)		;50c7   ; el tramo siguiente
	inc hl			;50ca
	ld a,(hl)			;50cb
	cp 0ffh		;50cc   ; fin de la lista: detras va la direccion del primero
	jr nz,guarda_izquierdo		;50ce
	inc hl			;50d0
	ld e,(hl)			;50d1
	inc hl			;50d2
	ld d,(hl)			;50d3
	ex de,hl			;50d4
guarda_izquierdo:
	ld (0f218h),hl		;50d5   ; el siguiente tramo por la izquierda
	ret			;50d8
borde_derecho:
	ld a,(0e84fh)		;50d9   ; la marca de la columna 79
	cp 0ffh		;50dc   ; en la columna 79 acaba un tramo
	ret nz			;50de   ; no: nada que quitar
	call mide_desde_la_derecha		;50df   ; su ancho
	ld a,(0f214h)		;50e2   ; donde acaba lo pintado por la derecha
	sub c			;50e5   ; menos lo que ocupaba
	ld (0f214h),a		;50e6   ; donde acaba lo pintado por la derecha
	ld hl,(0f216h)		;50e9   ; el tramo anterior
	dec hl			;50ec
	ld a,(hl)			;50ed
	cp 0feh		;50ee   ; el principio de la lista: delante va la direccion del ultimo
	jr nz,guarda_derecho		;50f0
	dec hl			;50f2
	ld d,(hl)			;50f3
	dec hl			;50f4
	ld e,(hl)			;50f5
	ex de,hl			;50f6
guarda_derecho:
	ld (0f216h),hl		;50f7   ; el siguiente tramo por la derecha
	ret			;50fa
mide_desde_la_izquierda:		; C = caracteres hasta el FF; borra las marcas
	ld hl,0e800h		;50fb   ; la copia de la calle: 19 filas de 80
	ld c,000h		;50fe
mide_izq_mas:
	ld a,(hl)			;5100
	ld (hl),000h		;5101
	inc hl			;5103
	inc c			;5104
	cp 0ffh		;5105   ; fin del tramo
	jr nz,mide_izq_mas		;5107
	ret			;5109
mide_desde_la_derecha:		; C = caracteres hasta el FE, hacia atras
	ld hl,0e84fh		;510a   ; la marca de la columna 79
	ld c,000h		;510d
mide_der_mas:
	ld a,(hl)			;510f
	ld (hl),000h		;5110
	dec hl			;5112
	inc c			;5113
	cp 0feh		;5114   ; principio del tramo
	jr nz,mide_der_mas		;5116
	ret			;5118
mueve_copia_izquierda:		; 19 filas de una vez
	ld hl,0e801h		;5119   ; la columna siguiente
	ld de,0e800h		;511c   ; la copia de la calle: 19 filas de 80
	ld bc,005efh		;511f   ; 1.519 bytes
	ldir		;5122
	ret			;5124
mueve_copia_derecha:		; Igual, desde el final
	ld hl,0edeeh		;5125   ; el penultimo caracter de la copia
	ld de,0edefh		;5128   ; el ultimo
	ld bc,005efh		;512b
	lddr		;512e
	ret			;5130
tramo_por_la_izquierda:		; Pinta otro tramo a la izquierda; CF = 1 si no cabe
	ld a,(0f215h)		;5131   ; cuanto asoma lo pintado por la izquierda
	ld e,a			;5134   ; cuanto asoma, con signo
	ld d,000h		;5135
	cp 001h		;5137   ; 0: justo en el borde
	jr c,pinta_por_la_izquierda		;5139   ; justo o fuera: hace falta otro
	bit 7,a		;513b   ; negativo: fuera
	scf			;513d
	ret z			;513e   ; no hace falta
	ld d,0ffh		;513f   ; negativo
pinta_por_la_izquierda:
	ld hl,0e817h		;5141   ; la columna 23 de la fila 0
	or a			;5144
	sbc hl,de		;5145
	push hl			;5147
	ld hl,(0f218h)		;5148   ; el siguiente tramo por la izquierda
	ld a,(hl)			;514b   ; que tramo
	call ficha_del_tramo		;514c   ; IX = su ficha
	pop hl			;514f
	ld e,(ix+002h)		;5150   ; empieza su ancho mas atras
	ld d,000h		;5153
	or a			;5155
	sbc hl,de		;5156
	push hl			;5158
	call pinta_tramo		;5159   ; lo pinta
	ld hl,(0f218h)		;515c   ; el siguiente tramo por la izquierda
	ld de,(0f21eh)		;515f   ; la lista de tramos de la ronda
	or a			;5163
	sbc hl,de		;5164   ; su numero de orden
	ex de,hl			;5166
	pop hl			;5167
	push ix		;5168
	call ventanas_del_tramo_pintado		;516a   ; y sus ventanas
	pop ix		;516d
	ld a,(0f215h)		;516f   ; cuanto asoma lo pintado por la izquierda
	add a,(ix+002h)		;5172   ; ahora asoma mas
	ld (0f215h),a		;5175   ; cuanto asoma lo pintado por la izquierda
	ld hl,(0f218h)		;5178   ; el anterior de la lista
	dec hl			;517b
	ld a,(hl)			;517c
	cp 0feh		;517d   ; principio de la lista
	jr nz,guarda_tramo_izquierdo		;517f
	dec hl			;5181   ; la direccion del ultimo
	ld d,(hl)			;5182
	dec hl			;5183
	ld e,(hl)			;5184
	ex de,hl			;5185
guarda_tramo_izquierdo:
	ld (0f218h),hl		;5186   ; el siguiente tramo por la izquierda
	xor a			;5189   ; CF = 0: pintado
	ret			;518a
tramo_por_la_derecha:		; Lo mismo por el otro lado
	ld a,(0f214h)		;518b   ; donde acaba lo pintado por la derecha
	ld e,a			;518e
	ld d,000h		;518f
	cp 001h		;5191   ; 0: justo en el borde
	jr c,pinta_por_la_derecha		;5193
	bit 7,a		;5195   ; negativo: fuera
	scf			;5197
	ret z			;5198   ; no hace falta otro
	ld d,0ffh		;5199   ; negativo
pinta_por_la_derecha:
	ld hl,0e838h		;519b   ; la columna 56
	add hl,de			;519e
	push hl			;519f
	ld hl,(0f216h)		;51a0   ; el siguiente tramo por la derecha
	ld a,(hl)			;51a3
	call ficha_del_tramo		;51a4   ; IX = su ficha
	pop hl			;51a7
	push hl			;51a8
	call pinta_tramo		;51a9   ; lo pinta
	ld hl,(0f216h)		;51ac   ; el siguiente tramo por la derecha
	ld de,(0f21eh)		;51af   ; la lista de tramos de la ronda
	or a			;51b3
	sbc hl,de		;51b4
	ex de,hl			;51b6
	pop hl			;51b7
	push ix		;51b8
	call ventanas_del_tramo_pintado		;51ba   ; y sus ventanas
	pop ix		;51bd
	ld a,(0f214h)		;51bf   ; donde acaba lo pintado por la derecha
	add a,(ix+002h)		;51c2   ; ahora asoma mas
	ld (0f214h),a		;51c5   ; donde acaba lo pintado por la derecha
	ld hl,(0f216h)		;51c8   ; el siguiente tramo por la derecha
	inc hl			;51cb
	ld a,(hl)			;51cc
	cp 0ffh		;51cd   ; fin de la lista: al primero
	jr nz,guarda_tramo_derecho		;51cf
	inc hl			;51d1
	ld e,(hl)			;51d2
	inc hl			;51d3
	ld d,(hl)			;51d4
	ex de,hl			;51d5
guarda_tramo_derecho:
	ld (0f216h),hl		;51d6   ; el siguiente tramo por la derecha
	xor a			;51d9
	ret			;51da
pinta_tramo:		; El tramo IX con su esquina en HL
	ld b,(ix+002h)		;51db   ; el ancho del tramo
	push hl			;51de
	call pon_marcas		;51df   ; las marcas de la fila 0
	pop hl			;51e2
	ld de,00050h		;51e3   ; la fila 1
	add hl,de			;51e6
	ex de,hl			;51e7
	ld l,(ix+003h)		;51e8   ; su dibujo
	ld h,(ix+004h)		;51eb   ; el dibujo, byte alto
	call pinta_filas		;51ee
	ret			;51f1
pinta_filas:		; Primero las filas de cielo y luego las suyas
	ld a,(ix+000h)		;51f2   ; filas de cielo
	ld b,a			;51f5
	or a			;51f6
	ld a,000h		;51f7
	call nz,fila_de_cielo		;51f9   ; cielo
	ld b,(ix+001h)		;51fc   ; alto del dibujo
otra_fila:
	push bc			;51ff
	call copia_fila		;5200
	pop bc			;5203
	djnz otra_fila		;5204
	ret			;5206
copia_fila:		; Una fila; DE queda en la de abajo
	ld c,(ix+002h)		;5207   ; su ancho
	ld b,000h		;520a
	push de			;520c
	ldir		;520d
	pop de			;520f
	ld bc,00050h		;5210   ; 80 mas
	ex de,hl			;5213
	add hl,bc			;5214
	ex de,hl			;5215
	inc a			;5216
	ret			;5217
fila_de_cielo:
	push bc			;5218
	push hl			;5219
	ld hl,05225h		;521a   ; 32 espacios
	call copia_fila		;521d
	pop hl			;5220
	pop bc			;5221
	djnz fila_de_cielo		;5222
	ret			;5224

; ----------------------------------------------------------------------
; DATOS t_cielo: 32 espacios
;   0x5225..0x5245  (32 bytes)
DATA_t_cielo:
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; 5225                                  

; ======================================================================
; CODIGO 0x5245..0x5299  (84 bytes)
; ======================================================================


pon_marcas:		; FE al principio del tramo y FF al final
	ld (hl),0feh		;5245
	inc hl			;5247
	dec b			;5248
marcas_en_medio:
	dec b			;5249
	jr z,marca_final		;524a
	ld (hl),000h		;524c
	inc hl			;524e
	jr marcas_en_medio		;524f
marca_final:
	ld (hl),0ffh		;5251
	ret			;5253
ficha_del_tramo:		; IX = la ficha del tramo A
	ld l,a			;5254
	ld h,000h		;5255
	add hl,hl			;5257
	ld de,047e5h		;5258   ; tabla de tramos
	add hl,de			;525b
	ld e,(hl)			;525c
	inc hl			;525d
	ld d,(hl)			;525e
	push de			;525f
	pop ix		;5260
	ret			;5262
ventanas_del_tramo_pintado:		; Pinta las ventanas del tramo que acaba de entrar, abiertas o cerradas
	push hl			;5263
	ld hl,0ef2ch		;5264   ; por tramo, cuantas ventanas y donde
	add hl,de			;5267   ; tres bytes por tramo
	add hl,de			;5268
	add hl,de			;5269
	pop de			;526a
	ld a,(hl)			;526b
	or a			;526c
	ret z			;526d   ; no tiene
	inc hl			;526e
	ld c,(hl)			;526f   ; la direccion de la primera
	inc hl			;5270
	ld b,(hl)			;5271
	push bc			;5272
	pop ix		;5273
	ld b,a			;5275
pinta_una_ventana:
	push bc			;5276
	push de			;5277
	ld hl,(0f220h)		;5278   ; columna del jugador en la calle
	ld de,00026h		;527b   ; la columna 0 de la copia es la del jugador menos 38
	or a			;527e
	sbc hl,de		;527f
	ex de,hl			;5281
	ld l,(ix+002h)		;5282   ; su columna
	ld h,(ix+003h)		;5285   ; su columna, byte alto
	or a			;5288
	sbc hl,de		;5289   ; su sitio en la copia
	ex de,hl			;528b
	call pinta_ventana		;528c
	ld de,00006h		;528f   ; la siguiente
	add ix,de		;5292
	pop de			;5294
	pop bc			;5295
	djnz pinta_una_ventana		;5296
	ret			;5298

; ----------------------------------------------------------------------
; DATOS t_enemigos: La lista de enemigos de cada ronda; la 0 y la 1, la misma
;   0x5299..0x52ad  (20 bytes)
DATA_t_enemigos:
	defw 052aeh,052aeh,052dch,0530ah,05341h	; 5299
	defw 05366h,05382h,053b0h,053d5h,053f1h	; 52a3

; ----------------------------------------------------------------------
; DATOS cero_suelto: Un cero que no lee nadie
;   0x52ad..0x52ae  (1 bytes)
DATA_cero_suelto:
	defb 000h	; 52ad

; ----------------------------------------------------------------------
; DATOS t_listas_enemigos: Lineas de nueve bytes: cuanto dura (en 20 vueltas)
;   y la mascara de cada tipo, 0 a 7. Un 0 al principio repite las tres
;   ultimas
;   0x52ae..0x541f  (369 bytes)
DATA_t_listas_enemigos:
	defb 008h,00fh,000h,000h,000h,000h,000h,000h,000h	; 52ae  .........
	defb 008h,007h,000h,000h,000h,000h,000h,000h,000h	; 52b7  .........
	defb 008h,000h,000h,00fh,000h,000h,000h,000h,000h	; 52c0  .........
	defb 008h,007h,000h,000h,000h,000h,000h,000h,000h	; 52c9  .........
	defb 00ch,003h,000h,000h,000h,000h,000h,000h,000h	; 52d2  .........
	defb 000h,008h,007h,000h,000h,000h,000h,000h,000h	; 52db  .........
	defb 000h,008h,003h,000h,000h,000h,000h,000h,000h	; 52e4  .........
	defb 000h,008h,007h,003h,000h,000h,000h,000h,000h	; 52ed  .........
	defb 000h,00ah,001h,000h,000h,000h,000h,000h,000h	; 52f6  .........
	defb 000h,00ah,000h,000h,01fh,000h,000h,000h,000h	; 52ff  .........
	defb 000h,000h,008h,007h,000h,000h,000h,000h,000h	; 5308  .........
	defb 000h,000h,00eh,003h,000h,000h,000h,000h,000h	; 5311  .........
	defb 000h,000h,008h,000h,000h,00fh,000h,000h,000h	; 531a  .........
	defb 000h,000h,008h,000h,000h,000h,000h,000h,01fh	; 5323  .........
	defb 000h,000h,008h,000h,003h,000h,000h,000h,000h	; 532c  .........
	defb 000h,000h,00ah,007h,000h,01fh,000h,000h,000h	; 5335  .........
	defb 000h,000h,000h,008h,000h,000h,000h,00fh,000h	; 533e  .........
	defb 000h,000h,000h,008h,007h,000h,000h,000h,000h	; 5347  .........
	defb 000h,000h,000h,008h,003h,000h,000h,000h,000h	; 5350  .........
	defb 000h,000h,000h,00ah,007h,000h,000h,000h,000h	; 5359  .........
	defb 000h,01fh,000h,000h,00ch,003h,000h,000h,000h	; 5362  .........
	defb 000h,000h,00fh,000h,008h,000h,000h,000h,000h	; 536b  .........
	defb 000h,000h,003h,000h,008h,000h,00fh,000h,000h	; 5374  .........
	defb 000h,000h,00fh,000h,000h,008h,003h,000h,000h	; 537d  .........
	defb 000h,000h,000h,000h,000h,008h,00fh,000h,000h	; 5386  .........
	defb 000h,000h,000h,007h,000h,008h,00fh,000h,010h	; 538f  .........
	defb 000h,000h,000h,000h,000h,008h,000h,000h,00fh	; 5398  .........
	defb 000h,000h,000h,00fh,000h,008h,001h,000h,000h	; 53a1  .........
	defb 000h,000h,000h,000h,000h,000h,008h,000h,000h	; 53aa  .........
	defb 000h,000h,000h,000h,003h,000h,008h,000h,000h	; 53b3  .........
	defb 010h,000h,000h,000h,003h,000h,00ch,00fh,000h	; 53bc  .........
	defb 000h,000h,000h,000h,000h,000h,008h,000h,000h	; 53c5  .........
	defb 000h,000h,000h,000h,001h,000h,000h,008h,001h	; 53ce  .........
	defb 000h,000h,000h,000h,000h,000h,000h,008h,003h	; 53d7  .........
	defb 000h,000h,000h,000h,000h,000h,000h,008h,001h	; 53e0  .........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,010h	; 53e9  .........
	defb 003h,000h,000h,000h,000h,000h,000h,000h,008h	; 53f2  .........
	defb 000h,000h,000h,003h,000h,000h,000h,000h,008h	; 53fb  .........
	defb 000h,000h,000h,000h,000h,007h,000h,000h,004h	; 5404  .........
	defb 000h,000h,003h,000h,000h,000h,000h,000h,008h	; 540d  .........
	defb 001h,000h,000h,000h,000h,000h,007h,000h,000h	; 5416  .........

; ======================================================================
; CODIGO 0x541f..0x5695  (630 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ENEMIGOS =====
; Hasta trece, 13 bytes cada uno desde 0xF100: +0 tipo (40 quitado, 80 fin de la lista), +1 bit 0 saltando, bit 1 volador, bit 2 lleva objeto, +2 Y, +3 X, +5 y +6 lista del salto, +7 espera o fase, +8 velocidad, +10 dibujo, +11 vueltas del dibujo, +12 lado (8 derecha).
; Tipos: 0 el de la gorra, 1 el que salta, 2 el avion, 3 el que tira bolas, 4 la bola, 5 el coche, 6 la nube, 7 el rayo.
; ----------------------------------------------------------------------
prepara_enemigos:		; Ninguno en la calle y la lista de la ronda desde el principio
	ld a,(0f2bdh)		;541f   ; 1: la ultima parte
	or a			;5422
	ld de,052aeh		;5423   ; la de la ronda 1
	jr nz,enemigos_desde_de		;5426   ; la ultima parte usa esa
	ld a,(0f2afh)		;5428   ; la ronda
	add a,a			;542b
	ld l,a			;542c
	ld h,000h		;542d
	ld de,05299h		;542f   ; una lista por ronda
	add hl,de			;5432
	ld e,(hl)			;5433
	inc hl			;5434
	ld d,(hl)			;5435
enemigos_desde_de:
	ld (0f26bh),de		;5436   ; por donde va la lista de enemigos
	ld a,080h		;543a
	ld (0f100h),a		;543c   ; lista vacia
	ld hl,0f241h		;543f   ; los ocho avisos y sus mascaras
	ld de,0f242h		;5442   ; la primera mascara
	ld bc,00013h		;5445
	ld (hl),000h		;5448
	ldir		;544a
	xor a			;544c
	ld (0f26dh),a		;544d   ; cuantos vuelan
	ld (0f26fh),a		;5450   ; contador de vueltas
	ld (0f26ah),a		;5453   ; vueltas de la unidad, 20
	ld (0f269h),a		;5456   ; unidades que le quedan a la linea
	ld (0f238h),a		;5459   ; cuantos enemigos hay
	ld (0f23bh),a		;545c   ; cuantos van por el suelo
	ld (0f26dh),a		;545f   ; cuantos vuelan
	ld (0f236h),a		;5462   ; el reloj de salidas
	ld (0f240h),a		;5465   ; de 0 a 2: cuanto rotan los sprites
	ld hl,0f100h		;5468   ; el primer hueco
	ld (0f239h),hl		;546b   ; el primer hueco libre
	ld a,008h		;546e   ; cada ocho vueltas se mira si sale alguien
	ld (0f237h),a		;5470   ; vueltas hasta la proxima salida
	call linea_de_enemigos		;5473   ; la primera linea de la lista
	ld a,00eh		;5476   ; el gorra numero 14 lleva objeto
	ld (0f2a0h),a		;5478   ; cuantos de la gorra faltan para el rojo
	xor a			;547b
	ld (0f29fh),a		;547c   ; sin objeto a la vista
	ld (0f2a8h),a		;547f   ; sin monopatin
	ret			;5482
cuenta_la_lista:		; Cada linea dura sus unidades de 20 vueltas
	ld hl,0f26ah		;5483   ; vueltas de la unidad, 20
	dec (hl)			;5486
	ret nz			;5487   ; aun no
	ld (hl),014h		;5488   ; otras 20 vueltas
	ld hl,0f269h		;548a   ; unidades que le quedan a la linea
	dec (hl)			;548d
	ret nz			;548e   ; la linea dura todavia
linea_de_enemigos:		; Nueve bytes: cuanto dura y, por cada tipo, cada cuanto sale
	ld hl,(0f26bh)		;548f   ; por donde va la lista de enemigos
	ld a,(hl)			;5492
	or a			;5493
	jr nz,pon_linea		;5494   ; no es el final
	ld bc,0fff7h		;5496   ; un 0: vuelve tres lineas atras y las repite siempre
	add hl,bc			;5499
	add hl,bc			;549a
	add hl,bc			;549b
	ld a,(hl)			;549c
pon_linea:
	ld (0f269h),a		;549d   ; unidades que le quedan a la linea
	inc hl			;54a0
	ld de,0f242h		;54a1   ; la primera mascara
	ld b,008h		;54a4   ; ocho mascaras
copia_mascara:
	ld a,(hl)			;54a6
	ld (de),a			;54a7
	inc hl			;54a8
	inc de			;54a9   ; entre ellas van los avisos
	inc de			;54aa
	djnz copia_mascara		;54ab
	ld (0f26bh),hl		;54ad   ; por donde va la lista de enemigos
	ret			;54b0
enemigos:		; Los mueve con la calle, los hace andar, mira choques y saca nuevos
	call cuenta_la_lista		;54b1
	xor a			;54b4
	ld (0f26eh),a		;54b5   ; 1: hay huecos en la lista de enemigos
	ld a,(0f293h)		;54b8   ; 0 vivo; de 1 a 5, muriendo
	or a			;54bb
	jr nz,enemigos_por_su_cuenta		;54bc   ; muriendo, la calle no se mueve
	call enemigos_con_la_calle		;54be   ; con la calle
	call aprieta_lista		;54c1   ; quita los que se han ido
enemigos_por_su_cuenta:
	xor a			;54c4
	ld (0f26eh),a		;54c5   ; 1: hay huecos en la lista de enemigos
	ld (0f2b8h),a		;54c8   ; pisados en esta vuelta
	call mueve_enemigos		;54cb   ; cada uno lo suyo
	call premio_por_varios		;54ce   ; premio por pisar dos o mas a la vez
	call aprieta_lista		;54d1
	ld a,(0f293h)		;54d4   ; 0 vivo; de 1 a 5, muriendo
	or a			;54d7
	call z,saca_enemigos		;54d8   ; y saca nuevos
	call rota_enemigos		;54db   ; sprites
	ret			;54de
premio_por_varios:		; Dos a la vez, 1.000 puntos mas; tres o mas, 10.000
	ld a,(0f2b8h)		;54df   ; enemigos pisados en esta vuelta
	cp 002h		;54e2   ; dos?
	ret c			;54e4   ; menos de dos
	ld hl,08660h		;54e5   ; "1000"
	ld de,00010h		;54e8   ; 1.000
	jr z,da_el_premio		;54eb
	ld hl,08680h		;54ed   ; "10000"
	ld de,00100h		;54f0   ; 10.000
da_el_premio:
	push de			;54f3
	call cambia_dibujo_B0		;54f4
	pop de			;54f7
	call suma_miles		;54f8
	ld a,001h		;54fb
	ld (0f2b9h),a		;54fd   ; 1: hay rotulo de premio
	ld a,050h		;5500   ; el rotulo, 80 vueltas
	ld (0f2bah),a		;5502   ; vueltas que le quedan al rotulo
	ret			;5505
pinta_premio:		; Debajo del jugador, cambiando de color
	ld a,(0f2b9h)		;5506   ; 1: hay rotulo de premio
	or a			;5509
	ret z			;550a   ; no hay
	ld hl,0f2bah		;550b   ; vueltas que le quedan al rotulo
	dec (hl)			;550e
	jr nz,pon_rotulo		;550f
	xor a			;5511   ; se acabo
	ld (0f2b9h),a		;5512   ; 1: hay rotulo de premio
	ret			;5515
pon_rotulo:
	ld h,078h		;5516
	ld l,097h		;5518
	ld (0f1b8h),hl		;551a   ; sprite 14: el rotulo de premio
	ld l,0b0h		;551d   ; el dibujo 0xB0
	ld a,(0f2bah)		;551f   ; vueltas que le quedan al rotulo
	and 00fh		;5522   ; el color, del contador
	ld h,a			;5524
	ld (0f1bah),hl		;5525   ; su dibujo y su color
	ret			;5528
enemigos_con_la_calle:		; Suma a cada X su velocidad y la del jugador
	ld hl,0f26fh		;5529   ; contador de vueltas
	inc (hl)			;552c   ; vueltas pares e impares
	ld ix,0f100h		;552d   ; la lista de enemigos
	ld a,(0f209h)		;5531   ; -1, 0 o 1
	ld b,a			;5534
	inc a			;5535
	srl a		;5536   ; 1 si va a la derecha
	add a,a			;5538
	add a,a			;5539
	add a,a			;553a
	ld c,a			;553b   ; 8 o 0, como el lado de los enemigos
	ld a,(0f2a8h)		;553c   ; 1: lleval monopatin
	or a			;553f
	jp nz,con_monopatin		;5540   ; con monopatin la calle va mas deprisa
uno_con_la_calle:
	bit 7,(ix+000h)		;5543   ; su tipo
	ret nz			;5547   ; fin de la lista
	ld l,(ix+008h)		;5548   ; su velocidad
	inc b			;554b
	dec b			;554c
	jr z,suma_velocidad		;554d   ; jugador quieto: su velocidad y ya
	ld a,c			;554f
	cp (ix+00ch)		;5550   ; va hacia el mismo lado que el jugador?
	jr nz,van_al_reves		;5553   ; no: de frente
	sra l		;5555   ; si: la mitad
	ld a,(0f26fh)		;5557   ; contador de vueltas
	and 001h		;555a   ; la mitad de las vueltas, quieto
	jr nz,suma_velocidad		;555c   ; y solo una vuelta de cada dos
	ld l,000h		;555e
	jp suma_velocidad		;5560
van_al_reves:
	ld a,(0f26fh)		;5563   ; contador de vueltas
	and 001h		;5566   ; la mitad de las vueltas, el doble
	jr nz,suma_velocidad		;5568   ; de frente: una vuelta su velocidad
	sla l		;556a   ; y la otra, el doble
suma_velocidad:
	ld a,l			;556c
	bit 7,a		;556d   ; hacia la izquierda?
	jr nz,resta_velocidad		;556f   ; hacia la izquierda
	add a,(ix+003h)		;5571   ; su X
	ld (ix+003h),a		;5574   ; su X
	jr nc,siguiente_con_la_calle		;5577   ; no se ha salido
	jr se_sale		;5579
resta_velocidad:
	neg		;557b
	ld l,a			;557d
	ld a,(ix+003h)		;557e   ; su X
	sub l			;5581
	ld (ix+003h),a		;5582   ; su X
	jr nc,siguiente_con_la_calle		;5585   ; no se ha salido
se_sale:		; Por cualquiera de los dos lados desaparece
	call quita_enemigo		;5587
siguiente_con_la_calle:
	ld de,0000dh		;558a
	add ix,de		;558d
	jp uno_con_la_calle		;558f
con_monopatin:		; Los de frente, cuatro puntos mas; los del mismo lado, seis menos
	inc b			;5592
	dec b			;5593
	jp z,uno_con_la_calle		;5594   ; jugador quieto
uno_con_monopatin:
	bit 7,(ix+000h)		;5597   ; su tipo
	ret nz			;559b   ; no quedan
	ld a,c			;559c
	cp (ix+00ch)		;559d   ; su lado: 8, derecha
	ld l,004h		;55a0   ; de frente, cuatro mas deprisa
	jr nz,cambia_velocidad		;55a2   ; de frente
	ld l,0fah		;55a4   ; del mismo lado, seis menos
cambia_velocidad:
	ld a,(ix+008h)		;55a6   ; su velocidad
	bit 7,a		;55a9   ; hacia la izquierda?
	jr nz,con_monopatin_izquierda		;55ab   ; iba hacia la izquierda
	add a,l			;55ad
	jp m,con_monopatin_resta		;55ae   ; cambia de sentido
con_monopatin_derecha:
	add a,(ix+003h)		;55b1   ; su X
	ld (ix+003h),a		;55b4   ; su X
	jr nc,siguiente_con_monopatin		;55b7
	call quita_enemigo		;55b9
	jr siguiente_con_monopatin		;55bc
con_monopatin_izquierda:
	sub l			;55be
	jp p,con_monopatin_derecha		;55bf
con_monopatin_resta:
	neg		;55c2
	ld l,a			;55c4
	ld a,(ix+003h)		;55c5   ; su X
	sub l			;55c8
	ld (ix+003h),a		;55c9   ; su X
	jr nc,siguiente_con_monopatin		;55cc
	call quita_enemigo		;55ce
siguiente_con_monopatin:
	ld de,0000dh		;55d1
	add ix,de		;55d4
	jp uno_con_monopatin		;55d6
quita_enemigo:		; Lo marca y descuenta
	ld hl,0f26eh		;55d9   ; 1: hay huecos en la lista de enemigos
	inc (hl)			;55dc   ; hay que apretar la lista
	ld hl,0f238h		;55dd   ; cuantos enemigos hay
	dec (hl)			;55e0   ; uno menos
	bit 1,(ix+001h)		;55e1   ; volador?
	ld hl,0f23bh		;55e5   ; los de la calle
	jr z,descuenta		;55e8
	ld hl,0f26dh		;55ea   ; los voladores
descuenta:
	dec (hl)			;55ed
	ld (ix+000h),040h		;55ee   ; 40: quitado
	ret			;55f2
aprieta_lista:		; Junta los que quedan
	ld a,(0f26eh)		;55f3   ; 1: hay huecos en la lista de enemigos
	or a			;55f6
	ret z			;55f7   ; no se ha ido ninguno
	ld hl,0f100h		;55f8   ; la lista de enemigos
	ld de,0f100h		;55fb   ; la lista de enemigos
aprieta_otro:
	ld bc,0000dh		;55fe
mira_hueco:
	ld a,(hl)			;5601
	cp 080h		;5602   ; fin
	jr z,fin_de_la_lista		;5604
	cp 040h		;5606   ; quitado: no se copia
	jr nz,copia_enemigo		;5608
	add hl,bc			;560a
	jp mira_hueco		;560b
copia_enemigo:
	ldir		;560e
	jp aprieta_otro		;5610
fin_de_la_lista:
	ld a,080h		;5613
	ld (de),a			;5615
	ld (0f239h),de		;5616   ; el primer hueco libre
	ret			;561a
saca_enemigos:		; Cada ocho vueltas mira las mascaras de la linea y crea los que toquen
	ld hl,0f237h		;561b   ; vueltas hasta la proxima salida
	dec (hl)			;561e
	ret nz			;561f   ; no toca
	ld (hl),008h		;5620   ; otras ocho
	ld hl,0f236h		;5622   ; el reloj de salidas
	inc (hl)			;5625   ; el reloj de salidas
	call apunta_salidas		;5626
	call atiende_salidas		;5629
	ret			;562c
apunta_salidas:		; Un tipo sale cuando todos los bits de su mascara estan a 1 en el reloj
	ld hl,0f242h		;562d   ; la primera mascara
	ld b,008h		;5630
una_mascara:
	ld a,(0f236h)		;5632   ; el reloj de salidas
	and (hl)			;5635   ; solo sus bits
	or a			;5636
	jr z,siguiente_mascara		;5637   ; mascara 0: no sale nunca
	cp (hl)			;5639   ; los tiene todos?
	jp nz,siguiente_mascara		;563a   ; no estan todos
	dec hl			;563d
	ld (hl),001h		;563e   ; aviso
	inc hl			;5640
siguiente_mascara:
	inc hl			;5641
	inc hl			;5642
	djnz una_mascara		;5643
	ret			;5645
atiende_salidas:
	ld iy,0f241h		;5646   ; los avisos de salida
	ld hl,0f241h		;564a   ; los avisos de salida
	ld b,008h		;564d   ; ocho tipos
	ld c,000h		;564f
una_salida:
	bit 0,(hl)		;5651
	jp z,siguiente_salida		;5653   ; sin aviso
	ld a,(0f238h)		;5656   ; cuantos enemigos hay
	cp 00dh		;5659   ; trece como mucho
	jr nc,siguiente_salida		;565b
	push hl			;565d
	push bc			;565e
	call crea_enemigo		;565f
	pop bc			;5662
	pop hl			;5663
siguiente_salida:
	inc hl			;5664
	inc hl			;5665
	inc c			;5666
	djnz una_salida		;5667
	ret			;5669
crea_enemigo:		; Entra por el lado al que mira el jugador y va hacia el; el tipo elige rutina
	ld ix,(0f239h)		;566a   ; el hueco libre
	ld a,(0f20dh)		;566e   ; hacia donde mira: 1 derecha
	or a			;5671
	ld l,000h		;5672   ; mira a la izquierda: entra por la izquierda
	jr z,pon_x_de_entrada		;5674   ; a la izquierda, X = 0
	ld l,0ffh		;5676   ; mira a la derecha: entra por la derecha
pon_x_de_entrada:
	ld (ix+003h),l		;5678   ; su X
	cpl			;567b   ; el lado, al reves
	and 001h		;567c
	ld (ix+00ch),a		;567e   ; su lado: 8, derecha
	add a,a			;5681
	dec a			;5682   ; 1 o -1
	ld b,000h		;5683
	ld hl,05695h		;5685   ; una rutina por tipo
	add hl,bc			;5688
	add hl,bc			;5689
	ld e,(hl)			;568a
	inc hl			;568b
	ld d,(hl)			;568c
	ld hl,fin_de_crear		;568d   ; direccion de vuelta
	push hl			;5690
	push de			;5691
	ld l,a			;5692
	ret			;5693   ; salta a la rutina
fin_de_crear:
	ret			;5694

; ----------------------------------------------------------------------
; DATOS t_crea: Una rutina por tipo de enemigo, para crearlo
;   0x5695..0x56a5  (16 bytes)
DATA_t_crea:
	defw 056a6h,056b9h,05742h,056ceh	; 5695  -> crea_gorra crea_saltador crea_avion crea_lanzador
	defw 056dbh,056dch,05776h,056a5h	; 569d  -> no_crea_2 crea_coche crea_nube no_crea

; ======================================================================
; CODIGO 0x56a5..0x57f1  (332 bytes)
; ======================================================================


no_crea:		; El rayo no sale solo
	ret			;56a5
crea_gorra:		; Tipo 0
	call crea_en_la_calle		;56a6
	ret c			;56a9   ; no cabe
	call quita_dos_avisos		;56aa   ; quita tambien el aviso del que salta
	ld hl,0f2a0h		;56ad   ; cuantos faltan
	dec (hl)			;56b0
	ret nz			;56b1   ; este no
	ld (hl),00ah		;56b2   ; y despues, uno de cada diez
	set 2,(ix+001h)		;56b4   ; ese lleva objeto
	ret			;56b8
crea_saltador:		; Tipo 1
	call crea_en_la_calle		;56b9
	ret c			;56bc   ; no cabe
	call quita_dos_avisos		;56bd
	ld (ix+007h),01eh		;56c0   ; salta a las 30 vueltas
	ret			;56c4
quita_dos_avisos:
	ld (iy+000h),000h		;56c5   ; su aviso
	ld (iy+002h),000h		;56c9   ; aviso del tipo 1
	ret			;56cd
crea_lanzador:		; Tipo 3
	call crea_en_la_calle		;56ce
	ret c			;56d1   ; no cabe
	ld (ix+007h),014h		;56d2   ; tira la primera a las 20 vueltas
	ld (iy+006h),000h		;56d6   ; quita el aviso
	ret			;56da
no_crea_2:		; La bola no sale sola
	ret			;56db
crea_coche:		; Tipo 5: el doble de rapido
	call crea_en_la_calle		;56dc
	ret c			;56df   ; no cabe
	sla (ix+008h)		;56e0   ; su velocidad
	ld (iy+00ah),000h		;56e4   ; quita el aviso
	ret			;56e8
crea_en_la_calle:		; Lo comun a los que van por el suelo; CF = 1 si ya hay tres
	ld a,(0f23bh)		;56e9   ; cuantos van por el suelo
	cp 003h		;56ec   ; tres como mucho
	ccf			;56ee
	ret c			;56ef   ; no cabe
	sla l		;56f0   ; dos puntos por cuadro
	ld (ix+008h),l		;56f2   ; su velocidad
	ld (ix+000h),c		;56f5   ; su tipo
	ld (ix+001h),000h		;56f8   ; sus marcas
	ld (ix+002h),085h		;56fc   ; en la acera
	ld (ix+00ah),000h		;5700   ; cual de sus dibujos
	ld (ix+00bh),005h		;5704   ; cinco vueltas por dibujo
	sla (ix+00ch)		;5708   ; el lado, por ocho
	sla (ix+00ch)		;570c   ; su lado: 8, derecha
	sla (ix+00ch)		;5710   ; su lado: 8, derecha
uno_mas_en_la_calle:
	ld hl,0f23bh		;5714   ; cuantos van por el suelo
	inc (hl)			;5717
uno_mas:
	ld hl,0f238h		;5718   ; cuantos enemigos hay
	inc (hl)			;571b
	push ix		;571c
	ld de,0000dh		;571e   ; el hueco siguiente
	add ix,de		;5721
	ld (ix+000h),080h		;5723   ; cierra la lista detras
	ld (0f239h),ix		;5727   ; el primer hueco libre
	pop ix		;572b
	or a			;572d   ; CF = 0: creado
	ret			;572e
uno_mas_volando:
	ld hl,0f26dh		;572f   ; cuantos vuelan
	inc (hl)			;5732
	jr uno_mas		;5733
cabe_otro_volando:		; CF = 1 si ya hay cuatro
	ld a,(0f26dh)		;5735   ; cuantos vuelan
	cp 004h		;5738
	ccf			;573a
	ret c			;573b   ; no cabe
	ld hl,0f26dh		;573c   ; cuantos vuelan
	inc (hl)			;573f
	jr uno_mas		;5740
crea_avion:		; Tipo 2
	push hl			;5742
	call cabe_otro_volando		;5743
	pop hl			;5746
	ret c			;5747   ; no cabe
	sla l		;5748   ; dos puntos por cuadro
	ld (ix+008h),l		;574a   ; su velocidad
	ld (ix+000h),c		;574d   ; su tipo
	ld (ix+001h),002h		;5750   ; volador
	ld (ix+002h),032h		;5754   ; Y = 50
	ld (ix+007h),000h		;5758   ; su espera o su fase
	sla (ix+00ch)		;575c   ; su lado: 8, derecha
	sla (ix+00ch)		;5760   ; su lado: 8, derecha
	ld a,(ix+00ch)		;5764   ; su lado: 8, derecha
	sla (ix+00ch)		;5767   ; su lado: 8, derecha
	add a,(ix+00ch)		;576b   ; el lado por 12: tres dibujos hacia cada lado
	ld (ix+00bh),a		;576e   ; vueltas de este dibujo
	ld (iy+004h),000h		;5771   ; quita el aviso
	ret			;5775
crea_nube:		; Tipo 6
	push hl			;5776
	call cabe_otro_volando		;5777
	pop hl			;577a
	ret c			;577b   ; no cabe
	sla l		;577c
	sla l		;577e   ; cuatro puntos por cuadro
	ld (ix+008h),l		;5780   ; su velocidad
	ld (ix+000h),c		;5783   ; su tipo
	ld (ix+001h),002h		;5786   ; sus marcas
	ld (ix+002h),018h		;578a   ; Y = 24
	ld (ix+007h),000h		;578e   ; su espera o su fase
	sla (ix+00ch)		;5792   ; su lado: 8, derecha
	sla (ix+00ch)		;5796   ; su lado: 8, derecha
	sla (ix+00ch)		;579a   ; su lado: 8, derecha
	ld (iy+00ch),000h		;579e   ; quita el aviso
	ret			;57a2

; ----------------------------------------------------------------------
; ===== CADA ENEMIGO =====
; ----------------------------------------------------------------------
esconde_enemigos:		; Los cinco sprites de la calle, fuera
	ld a,0e0h		;57a3
	ld (0f2c0h),a		;57a5   ; los sprites de la calle, antes de rotar
	ld (0f2c4h),a		;57a8   ; el segundo
	ld (0f2c8h),a		;57ab   ; el tercero
	ld (0f2cch),a		;57ae   ; el cuarto
	ld (0f2d0h),a		;57b1   ; el quinto
	ret			;57b4
mueve_enemigos:		; Llama a la rutina de cada tipo
	call esconde_enemigos		;57b5
	ld hl,0f2c0h		;57b8   ; los sprites de la calle, antes de rotar
	ld (0f23ch),hl		;57bb   ; donde va el siguiente sprite de la calle
	ld hl,0f19ch		;57be   ; sprite 7: el primero de los voladores
	ld (0f23eh),hl		;57c1   ; y el de los voladores
	ld ix,0f100h		;57c4   ; la lista de enemigos
mueve_uno:
	ld a,(ix+000h)		;57c8   ; su tipo
	cp 008h		;57cb
	ret nc			;57cd   ; 40 o 80: fin
	add a,a			;57ce
	ld e,a			;57cf
	ld d,000h		;57d0
	ld hl,057f1h		;57d2   ; una rutina por tipo
	add hl,de			;57d5
	ld e,(hl)			;57d6
	inc hl			;57d7
	ld d,(hl)			;57d8
	ld hl,siguiente_enemigo		;57d9   ; direccion de vuelta
	push hl			;57dc
	push de			;57dd
	ld l,(ix+002h)		;57de   ; Y
	ld h,(ix+003h)		;57e1   ; X
	ld a,(0f293h)		;57e4   ; Z si el jugador esta vivo
	or a			;57e7
	ret			;57e8   ; salta a la rutina
siguiente_enemigo:
	ld bc,0000dh		;57e9
	add ix,bc		;57ec
	jp mueve_uno		;57ee

; ----------------------------------------------------------------------
; DATOS t_mueve: Y para moverlo
;   0x57f1..0x5801  (16 bytes)
DATA_t_mueve:
	defw 05801h,05828h,05a3eh,058adh	; 57f1  -> mueve_gorra mueve_saltador mueve_avion mueve_lanzador
	defw 05943h,05950h,059a1h,059b2h	; 57f9  -> mueve_bola mueve_coche mueve_nube mueve_rayo

; ======================================================================
; CODIGO 0x5801..0x587f  (126 bytes)
; ======================================================================


mueve_gorra:		; Tipo 0: anda recto
	jr nz,pinta_gorra		;5801   ; el jugador ha muerto: solo se pinta
	call cambia_dibujo		;5803
	ld de,00070h		;5806   ; 70 puntos al pisarlo
	call choca_o_pisa		;5809
	jr nc,pinta_gorra		;580c   ; no lo ha pisado
	bit 2,(ix+001h)		;580e   ; llevaba objeto?
	jr z,pinta_gorra		;5812   ; no: se va sin mas
	call suelta_objeto		;5814   ; lo suelta
pinta_gorra:
	call dibujo_gorra		;5817
	ld c,004h		;581a   ; azul
	bit 2,(ix+001h)		;581c   ; sus marcas
	jr z,pinta_gorra_color		;5820   ; azul
	ld c,006h		;5822   ; rojo si lleva objeto
pinta_gorra_color:
	call sprite_de_la_calle		;5824
	ret			;5827
mueve_saltador:		; Tipo 1: anda y cada 30 vueltas salta
	jr nz,pinta_saltador		;5828   ; el jugador ha muerto
	call cambia_dibujo		;582a   ; cambia de dibujo
	ld de,00150h		;582d   ; 150 puntos
	call choca_o_pisa		;5830
	bit 0,(ix+001h)		;5833   ; ya esta en el aire
	jr nz,sigue_saltando		;5837   ; si
	dec (ix+007h)		;5839   ; su espera o su fase
	jr nz,sigue_saltando		;583c   ; aun no
	set 0,(ix+001h)		;583e   ; empieza el salto
	ld (ix+005h),07fh		;5842   ; su lista, 0x587F
	ld (ix+006h),058h		;5846   ; su salto, byte alto
sigue_saltando:
	bit 0,(ix+001h)		;584a   ; sus marcas
	call nz,salto_del_enemigo		;584e
pinta_saltador:
	call dibujo_gorra		;5851
	ld c,00ch		;5854   ; verde
	call sprite_de_la_calle		;5856
	ret			;5859
salto_del_enemigo:
	ld (ix+00ah),000h		;585a   ; con el primer dibujo
	ld l,(ix+005h)		;585e   ; por donde va su salto
	ld h,(ix+006h)		;5861   ; su salto, byte alto
	ld a,(hl)			;5864
	add a,(ix+002h)		;5865   ; lo que sube o baja
	ld (ix+002h),a		;5868   ; su Y
	inc hl			;586b
	ld (ix+005h),l		;586c   ; por donde va su salto
	ld (ix+006h),h		;586f   ; su salto, byte alto
	ld a,(hl)			;5872
	cp 080h		;5873   ; fin de la lista
	ret nz			;5875   ; no
	res 0,(ix+001h)		;5876   ; en el suelo
	ld (ix+007h),01eh		;587a   ; otras 30 vueltas
	ret			;587e

; ----------------------------------------------------------------------
; DATOS t_salto_enemigo: El salto del tipo 1
;   0x587f..0x589c  (29 bytes)
DATA_t_salto_enemigo:
	defb 0fch,0fch,0fch,0fdh,0fdh,0fdh,0fdh,0feh,0feh,0feh,0ffh,0ffh,0ffh,000h,000h,001h,001h,001h,002h,002h,002h,003h,003h,003h,003h,004h,004h,004h,080h	; 587f  .............................

; ======================================================================
; CODIGO 0x589c..0x5ffc  (1888 bytes)
; ======================================================================


dibujo_lanzador:		; Dibujos desde 0xB4
	ld d,0b4h		;589c
	jr calcula_dibujo		;589e
dibujo_gorra:		; Dibujos desde 0x80
	ld d,080h		;58a0
calcula_dibujo:		; D = base + lado + 4 x dibujo
	ld a,(ix+00ah)		;58a2   ; cual de sus dibujos
	add a,a			;58a5
	add a,a			;58a6
	add a,(ix+00ch)		;58a7   ; su lado: 8, derecha
	add a,d			;58aa
	ld d,a			;58ab
	ret			;58ac
mueve_lanzador:		; Tipo 3: va y viene por la pantalla y tira bolas
	jr nz,pinta_lanzador		;58ad   ; el jugador ha muerto
	call cambia_dibujo		;58af   ; cambia de dibujo
	ld de,00300h		;58b2   ; 300 puntos
	call choca_o_pisa		;58b5
	call da_la_vuelta		;58b8   ; da la vuelta en los bordes
	call tira_bola		;58bb   ; tira
pinta_lanzador:
	call dibujo_lanzador		;58be
	ld c,00ch		;58c1   ; verde
	call sprite_de_la_calle		;58c3
	ret			;58c6
tira_bola:
	bit 6,(ix+000h)		;58c7   ; su tipo
	ret nz			;58cb   ; lo acaban de pisar
	ld a,(ix+007h)		;58cc   ; su espera o su fase
	or a			;58cf
	jr z,crea_bola		;58d0   ; ya toca
	dec a			;58d2   ; una vuelta menos
	ld (ix+007h),a		;58d3   ; su espera o su fase
	ret			;58d6
crea_bola:		; Sale a su altura y al doble de velocidad
	ld a,(0f23bh)		;58d7   ; cuantos van por el suelo
	cp 003h		;58da   ; tres
	ret nc			;58dc   ; si ya hay tres en la calle, no
	ld (ix+007h),032h		;58dd   ; la siguiente, a las 50 vueltas
	ld iy,(0f239h)		;58e1   ; el hueco libre
	ld (iy+000h),004h		;58e5   ; tipo 4
	ld (iy+001h),000h		;58e9   ; sus marcas
	ld a,(ix+002h)		;58ed   ; su altura
	ld (iy+002h),a		;58f0   ; su Y
	ld l,(ix+008h)		;58f3   ; su velocidad
	sla l		;58f6   ; al doble que el
	ld (iy+008h),l		;58f8   ; su velocidad
	ld a,(ix+003h)		;58fb   ; su X
	sla l		;58fe
	sla l		;5900
	add a,l			;5902   ; sale dos pasos por delante
	ld (iy+003h),a		;5903   ; su X
	ld a,(ix+00ah)		;5906   ; cual de sus dibujos
	ld (iy+00ah),a		;5909   ; cual de sus dibujos
	ld a,(ix+00ch)		;590c   ; su lado
	ld (iy+00ch),a		;590f   ; su lado: 8, derecha
	push ix		;5912
	ld ix,(0f239h)		;5914   ; el primer hueco libre
	call uno_mas_en_la_calle		;5918   ; lo da de alta
	pop ix		;591b
	call sonido_bola		;591d   ; su sonido
	ret			;5920
da_la_vuelta:
	ld a,(ix+00ch)		;5921   ; su lado: 8, derecha
	or a			;5924
	ld a,(ix+003h)		;5925   ; su X
	jr nz,tope_derecho		;5928   ; va a la derecha
	cp 032h		;592a   ; X = 50
	jr c,cambia_de_lado		;592c   ; ha llegado
	ret			;592e
tope_derecho:
	cp 0beh		;592f   ; X = 190
	ret c			;5931   ; aun no
cambia_de_lado:
	ld a,(ix+00ch)		;5932   ; su lado: 8, derecha
	xor 008h		;5935   ; el otro lado
	ld (ix+00ch),a		;5937   ; su lado: 8, derecha
	ld a,(ix+008h)		;593a   ; su velocidad
	neg		;593d   ; la velocidad, al reves
	ld (ix+008h),a		;593f   ; su velocidad
	ret			;5942
mueve_bola:		; Tipo 4: recta; mata siempre, tambien con el monopatin
	jr nz,pinta_bola		;5943   ; el jugador ha muerto
	call choca_de_cerca		;5945   ; choca?
pinta_bola:
	ld d,0c4h		;5948
	ld c,006h		;594a   ; rojo
	call sprite_de_la_calle		;594c
	ret			;594f
mueve_coche:		; Tipo 5: como la bola
	jr nz,pinta_coche		;5950   ; el jugador ha muerto
	call choca_de_cerca		;5952   ; choca?
pinta_coche:
	ld a,(ix+00ch)		;5955   ; su lado: 8, derecha
	sra a		;5958
	add a,0c8h		;595a   ; base 0xC8
	ld d,a			;595c
	ld c,00dh		;595d   ; magenta
	call sprite_de_la_calle		;595f
	ret			;5962
sprite_de_la_calle:		; Lo apunta en la lista que luego va rotando
	ld a,(ix+003h)		;5963   ; su X
	ld hl,(0f23ch)		;5966   ; donde va el siguiente sprite de la calle
	ld e,(ix+002h)		;5969   ; su Y
	dec e			;596c   ; el VDP pinta una linea mas abajo
	ld (hl),e			;596d
	inc hl			;596e
	ld (hl),a			;596f
	inc hl			;5970
	ld (hl),d			;5971
	inc hl			;5972
	ld (hl),c			;5973
	inc hl			;5974
	ld (0f23ch),hl		;5975   ; donde va el siguiente sprite de la calle
	ret			;5978
sprite_volador:		; A la lista fija, sprites 7 en adelante
	ld a,(ix+003h)		;5979   ; su X
	ld hl,(0f23eh)		;597c   ; donde va el siguiente volador
	ld e,(ix+002h)		;597f   ; su Y
	dec e			;5982
	ld (hl),e			;5983
	inc hl			;5984
	ld (hl),a			;5985
	inc hl			;5986
	ld (hl),d			;5987
	inc hl			;5988
	ld (hl),c			;5989
	inc hl			;598a
	ld (0f23eh),hl		;598b   ; donde va el siguiente volador
	ret			;598e
cambia_dibujo:		; Cada cinco vueltas, el otro dibujo
	dec (ix+00bh)		;598f   ; vueltas de este dibujo
	ret nz			;5992   ; todavia no
	ld (ix+00bh),005h		;5993   ; vueltas de este dibujo
	ld a,(ix+00ah)		;5997   ; cual de sus dibujos
	xor 001h		;599a   ; el otro
	ld (ix+00ah),a		;599c   ; cual de sus dibujos
	xor a			;599f
	ret			;59a0
mueve_nube:		; Tipo 6: pasa por arriba y suelta un rayo
	jr nz,pinta_nube		;59a1   ; el jugador ha muerto
	bit 0,(ix+007h)		;59a3   ; su espera o su fase
	call z,suelta_rayo		;59a7   ; aun no lo ha soltado
pinta_nube:
	ld d,0a8h		;59aa
	ld c,00eh		;59ac   ; gris
	call sprite_volador		;59ae
	ret			;59b1
mueve_rayo:		; Tipo 7: baja cuatro puntos por vuelta
	jr nz,pinta_rayo		;59b2   ; el jugador ha muerto
	ld a,(ix+002h)		;59b4   ; su Y
	add a,004h		;59b7   ; cuatro puntos mas
	ld (ix+002h),a		;59b9   ; su Y
	ld a,085h		;59bc   ; el suelo
	cp (ix+002h)		;59be   ; su Y
	jr c,rayo_en_el_suelo		;59c1   ; se acaba
	ld de,00500h		;59c3   ; 500 puntos si se le salta encima
	call choca_o_pisa		;59c6
pinta_rayo:
	inc (ix+00ah)		;59c9   ; cual de sus dibujos
	ld a,(ix+00ch)		;59cc   ; su lado: 8, derecha
	sra a		;59cf
	add a,0d0h		;59d1   ; base 0xD0
	ld d,a			;59d3
	ld c,00ah		;59d4   ; color 10
	bit 1,(ix+00ah)		;59d6   ; parpadea cada dos vueltas
	jr nz,rayo_a_la_vista		;59da
	ld c,00bh		;59dc   ; color 11
rayo_a_la_vista:
	call sprite_volador		;59de
	ret			;59e1
rayo_en_el_suelo:
	call quita_enemigo		;59e2
	ret			;59e5
suelta_rayo:		; Cuando esta a la distancia justa para que caiga encima
	ld a,(ix+003h)		;59e6   ; su X
	add a,00ah		;59e9   ; el centro de la nube
	ret c			;59eb   ; aun entrando
	sub 07fh		;59ec   ; la distancia al jugador
	jp p,compara_altura		;59ee   ; la distancia, en positivo
	neg		;59f1
compara_altura:
	ld d,a			;59f3
	ld a,085h		;59f4   ; desde el suelo
	sub (ix+002h)		;59f6   ; lo que le falta para bajar
	cp d			;59f9   ; mas lejos que lo que baja?
	ret c			;59fa   ; mas lejos que alto
	ld (ix+007h),001h		;59fb   ; ya no suelta mas
	ld a,(0f26dh)		;59ff   ; cuantos vuelan
	cp 004h		;5a02
	ret nc			;5a04   ; cuatro voladores como mucho
	call sonido_rayo_nube		;5a05   ; su sonido
	ld iy,(0f239h)		;5a08   ; el primer hueco libre
	ld (iy+000h),007h		;5a0c   ; tipo 7
	ld (iy+001h),003h		;5a10   ; volador
	ld a,(ix+002h)		;5a14   ; su Y
	add a,008h		;5a17   ; ocho por debajo de la nube
	ld (iy+002h),a		;5a19   ; su Y
	ld l,(ix+008h)		;5a1c   ; su velocidad
	ld (iy+008h),l		;5a1f   ; a la misma velocidad
	ld a,(ix+003h)		;5a22   ; su X
	ld (iy+003h),a		;5a25   ; su X
	ld (iy+00ah),000h		;5a28   ; cual de sus dibujos
	ld a,(ix+00ch)		;5a2c   ; su lado: 8, derecha
	ld (iy+00ch),a		;5a2f   ; su lado: 8, derecha
	push ix		;5a32
	ld ix,(0f239h)		;5a34   ; el primer hueco libre
	call uno_mas_volando		;5a38   ; lo da de alta
	pop ix		;5a3b
	ret			;5a3d
mueve_avion:		; Tipo 2: pasa recto, se lanza hacia el jugador y vuelve a subir
	jr nz,pinta_avion		;5a3e   ; el jugador ha muerto
	ld de,00200h		;5a40   ; 200 puntos
	call choca_o_pisa		;5a43
	ld a,(ix+007h)		;5a46   ; su espera o su fase
	call rumbo_del_avion		;5a49   ; su fase
pinta_avion:
	ld a,(ix+007h)		;5a4c   ; su espera o su fase
	cp 003h		;5a4f
	jr c,dibujo_avion		;5a51
	ld a,000h		;5a53   ; 3: como al principio, recto
dibujo_avion:
	add a,a			;5a55
	add a,a			;5a56   ; tres dibujos: recto, bajando y subiendo
	add a,(ix+00bh)		;5a57   ; vueltas de este dibujo
	add a,090h		;5a5a   ; base 0x90
	ld d,a			;5a5c
	ld c,00ah		;5a5d   ; color 10
	call sprite_volador		;5a5f
	ret			;5a62
rumbo_del_avion:
	cp 003h		;5a63
	ret nc			;5a65   ; ya se va
	cp 001h		;5a66
	jr c,busca_al_jugador		;5a68   ; 0: busca
	jr z,avion_baja		;5a6a   ; 1: baja
	jr avion_sube		;5a6c
busca_al_jugador:
	ld a,(ix+003h)		;5a6e   ; su X
	sub 07fh		;5a71   ; la distancia al centro
	jp p,mira_si_baja		;5a73   ; la distancia, en positivo
	neg		;5a76
mira_si_baja:
	ld d,a			;5a78
	ld a,085h		;5a79   ; desde el suelo
	sub (ix+002h)		;5a7b   ; lo que le falta para bajar
	cp d			;5a7e
	ret c			;5a7f   ; aun lejos
	ld (ix+007h),001h		;5a80   ; a por el
	ret			;5a84
avion_baja:		; Dos puntos por vuelta
	ld a,(ix+002h)		;5a85   ; su Y
	add a,002h		;5a88   ; dos mas
	ld (ix+002h),a		;5a8a   ; su Y
	ld a,(0f20bh)		;5a8d   ; Y del jugador
	sub 008h		;5a90   ; ocho por encima del jugador
	cp (ix+002h)		;5a92   ; su Y
	ret nc			;5a95   ; aun no ha bajado bastante
	ld (ix+007h),002h		;5a96   ; y para arriba
	ret			;5a9a
avion_sube:
	ld a,(ix+002h)		;5a9b   ; su Y
	add a,0feh		;5a9e   ; dos puntos menos
	ld (ix+002h),a		;5aa0   ; su Y
	cp 028h		;5aa3   ; Y = 40
	ret nc			;5aa5   ; aun no ha subido bastante
	ld (ix+007h),003h		;5aa6   ; recto
	ret			;5aaa
rota_enemigos:		; Los cuatro sprites de la calle cambian de sitio en cada vuelta, para que si sobran en una linea parpadeen todos
	ld a,(0f240h)		;5aab   ; de 0 a 2: cuanto rotan los sprites
	inc a			;5aae
	cp 003h		;5aaf   ; tres posiciones
	jr c,copia_rotados		;5ab1
	xor a			;5ab3
copia_rotados:
	ld (0f240h),a		;5ab4   ; de 0 a 2: cuanto rotan los sprites
	ld hl,0f2c0h		;5ab7   ; los sprites de la calle, antes de rotar
	ld de,0f18ch		;5aba   ; los sprites 3 a 6
	or a			;5abd
	jr nz,copia_en_dos_trozos		;5abe   ; sin rotar
	ld bc,00010h		;5ac0
	ldir		;5ac3
	ret			;5ac5
copia_en_dos_trozos:
	add a,a			;5ac6
	add a,a			;5ac7   ; cuatro bytes por sprite
	ld c,a			;5ac8
	ld b,000h		;5ac9
	push bc			;5acb
	add hl,bc			;5acc
	ld a,010h		;5acd   ; lo que queda hasta el final
	sub c			;5acf
	ld c,a			;5ad0
	ldir		;5ad1
	ld hl,0f2c0h		;5ad3   ; y luego el principio
	pop bc			;5ad6
	ldir		;5ad7
	ret			;5ad9

; ----------------------------------------------------------------------
; ===== CHOQUES =====
; ----------------------------------------------------------------------
choca_o_pisa:		; DE = los puntos que da. CF = 1 si lo ha pisado; si lo toca de otra manera, muere el jugador
	push de			;5ada
	call se_tocan		;5adb   ; se tocan?
	ld a,e			;5ade
	pop de			;5adf
	ret nc			;5ae0   ; no
	cp l			;5ae1   ; el jugador esta mas abajo que el?
	jr nc,lo_ha_tocado		;5ae2   ; la cabeza del jugador no esta por encima: eso no es pisar
	ld a,(0f206h)		;5ae4   ; distinto de 0: en el aire
	or a			;5ae7
	jr z,lo_ha_tocado		;5ae8   ; en el suelo no se pisa a nadie
	ld a,(0f296h)		;5aea   ; lo que se mueve en esta vuelta del salto
	and 080h		;5aed   ; esta subiendo?
	jr nz,lo_ha_tocado		;5aef   ; subiendo tampoco
pisado:		; Suma los puntos, dobles si el salto es el de la zapatilla
	push de			;5af1
	call suma_puntos		;5af2
	pop de			;5af5
	ld a,(0f2abh)		;5af6   ; 1: salto alto, puntos dobles
	or a			;5af9   ; salto alto
	call nz,suma_puntos		;5afa   ; otra vez los puntos
	ld hl,0f2b8h		;5afd   ; enemigos pisados en esta vuelta
	inc (hl)			;5b00   ; uno mas en esta vuelta
	call quita_enemigo		;5b01   ; fuera
	call sonido_pisado		;5b04   ; su sonido
	scf			;5b07
	ret			;5b08
lo_ha_tocado:
	ld a,(0f2a8h)		;5b09   ; 1: lleval monopatin
	or a			;5b0c
	jr nz,pisado		;5b0d   ; con el monopatin, el que se va es el enemigo
mata_al_jugador:
	ld a,001h		;5b0f   ; 1: empieza a morir
	ld (0f293h),a		;5b11   ; 0 vivo; de 1 a 5, muriendo
	or a			;5b14
	ret			;5b15
se_tocan:		; CF = 1 si el enemigo (L, H) toca al jugador; en el suelo, el jugador es mas estrecho
	ld a,(0f20bh)		;5b16   ; Y del jugador
	add a,003h		;5b19   ; tres puntos por debajo de la cabeza
	ld e,a			;5b1b
	add a,00ah		;5b1c   ; diez de alto
	ld c,a			;5b1e
	ld a,(0f20ch)		;5b1f   ; X del jugador
	add a,004h		;5b22   ; cuatro por dentro
	ld d,a			;5b24
	add a,008h		;5b25   ; ocho de ancho
	ld b,a			;5b27
	ld a,(0f20bh)		;5b28   ; Y del jugador
	cp 085h		;5b2b   ; en el suelo?
	jr nz,rectangulos		;5b2d
	ld a,(0f20ch)		;5b2f   ; X del jugador
	add a,007h		;5b32   ; por la izquierda, siete por dentro
	ld d,a			;5b34
	add a,002h		;5b35   ; entonces solo dos de ancho
	ld b,a			;5b37
rectangulos:		; Contra un enemigo de 16x16
	ld a,h			;5b38
	cp b			;5b39
	ret nc			;5b3a   ; a la derecha del todo
	ld a,010h		;5b3b   ; el ancho del enemigo
	add a,h			;5b3d
	cp d			;5b3e
	ccf			;5b3f
	ret nc			;5b40   ; a la izquierda del todo
	ld a,l			;5b41
	cp c			;5b42
	ret nc			;5b43   ; por debajo
	ld a,010h		;5b44   ; el alto del enemigo
	add a,l			;5b46
	cp e			;5b47
	ccf			;5b48
	ret nc			;5b49   ; por encima
	ret			;5b4a
choca_de_cerca:		; Para bolas y coches: una caja pequena, y el monopatin no salva
	ld a,(0f20bh)		;5b4b   ; Y del jugador
	add a,004h		;5b4e   ; cuatro puntos por debajo de la cabeza
	ld e,a			;5b50
	add a,004h		;5b51   ; cuatro de alto
	ld c,a			;5b53
	ld d,07fh		;5b54   ; y dos de ancho
	ld b,081h		;5b56
	call rectangulos		;5b58
	call c,mata_al_jugador		;5b5b   ; muere, sin mirar el monopatin
	ret			;5b5e

; ----------------------------------------------------------------------
; ===== OBJETOS =====
; ----------------------------------------------------------------------
suelta_objeto:		; El de la gorra roja deja uno, segun como se le pise
	call elige_objeto		;5b5f
	ld a,065h		;5b62   ; a esa altura
	ld (0f298h),a		;5b64   ; Y del objeto
	ld a,(ix+003h)		;5b67   ; donde estaba el
	ld (0f299h),a		;5b6a   ; X del objeto
pon_objeto:		; B que es, D dibujo, C color, E color del borde
	ld a,b			;5b6d
	ld (0f29ch),a		;5b6e   ; que objeto es
	ld a,d			;5b71
	ld (0f29ah),a		;5b72   ; dibujo del objeto
	add a,004h		;5b75   ; el borde es el dibujo siguiente
	ld (0f2a5h),a		;5b77   ; dibujo del borde
	ld a,e			;5b7a
	ld (0f2a6h),a		;5b7b   ; color del borde
	ld a,c			;5b7e
	ld (0f29dh),a		;5b7f   ; color del objeto
	xor a			;5b82
	ld (0f29eh),a		;5b83   ; contador del parpadeo
	ld a,001h		;5b86   ; hay objeto
	ld (0f29fh),a		;5b88   ; 1: hay un objeto a la vista
	ret			;5b8b
elige_objeto:		; Depende del salto: con direccion o en vertical, y de frente al enemigo o en su mismo sentido
	ld b,000h		;5b8c   ; 0: lata, 1.000 puntos
	ld c,004h		;5b8e   ; azul
	ld e,00fh		;5b90   ; borde blanco
	ld d,0e0h		;5b92   ; el dibujo de la lata
	ld a,(0f206h)		;5b94   ; distinto de 0: en el aire
	or a			;5b97
	ret z			;5b98   ; en el suelo (con monopatin): lata
	ld a,(0f20dh)		;5b99   ; hacia donde mira el jugador
	add a,a			;5b9c
	add a,a			;5b9d
	add a,a			;5b9e
	cp (ix+00ch)		;5b9f   ; y hacia donde iba el enemigo
	jr z,en_su_sentido		;5ba2   ; el mismo
	ld a,(0f209h)		;5ba4   ; rumbo: -1, 0 o 1
	or a			;5ba7
	ret nz			;5ba8   ; de frente y moviendose: lata
	ld a,(0f2a2h)		;5ba9   ; de frente y salto vertical: zapatilla
	cp 003h		;5bac   ; quedan de las tres?
	ret nc			;5bae   ; tres por ronda
	inc a			;5baf
	ld (0f2a2h),a		;5bb0   ; zapatillas en esta ronda
	ld b,001h		;5bb3   ; 1: zapatilla
	ld c,006h		;5bb5   ; roja
	ld e,001h		;5bb7   ; borde negro
	ld d,0e8h		;5bb9   ; el dibujo de la zapatilla
	ret			;5bbb
en_su_sentido:
	ld a,(0f209h)		;5bbc   ; rumbo: -1, 0 o 1
	or a			;5bbf
	jr nz,en_su_sentido_y_moviendose		;5bc0   ; moviendose
	ld a,(0f2a3h)		;5bc2   ; en su sentido y salto vertical: reloj
	cp 001h		;5bc5   ; queda el de la ronda?
	ret nc			;5bc7   ; uno por ronda
	inc a			;5bc8
	ld (0f2a3h),a		;5bc9   ; relojes en esta ronda
	ld b,002h		;5bcc   ; 2: reloj
	ld c,00ch		;5bce   ; verde
	ld e,001h		;5bd0
	ld d,0f0h		;5bd2   ; el dibujo del reloj
	ret			;5bd4
en_su_sentido_y_moviendose:		; Monopatin
	ld a,(0f2a4h)		;5bd5   ; monopatines en esta ronda
	cp 002h		;5bd8   ; quedan de las dos?
	ret nc			;5bda   ; dos por ronda
	inc a			;5bdb
	ld (0f2a4h),a		;5bdc   ; monopatines en esta ronda
	ld b,003h		;5bdf   ; 3: monopatin
	ld c,00ah		;5be1   ; amarillo
	ld e,001h		;5be3
	ld d,0f8h		;5be5   ; el dibujo del monopatin
	ret			;5be7
objeto_con_la_calle:
	ld a,(0f29fh)		;5be8   ; 1: hay un objeto a la vista
	or a			;5beb
	ret z			;5bec   ; no hay objeto
	ld a,(0f21ch)		;5bed   ; a donde se mueve la calle en esta vuelta
	or a			;5bf0
	ret z			;5bf1   ; la calle no se ha movido
	cp 001h		;5bf2
	ld a,(0f299h)		;5bf4   ; X del objeto
	jr z,objeto_a_la_izquierda		;5bf7   ; el jugador va a la derecha
	add a,008h		;5bf9   ; a la derecha
	jr c,objeto_perdido		;5bfb   ; se ha salido
	ld (0f299h),a		;5bfd   ; X del objeto
	ret			;5c00
objeto_a_la_izquierda:
	sub 008h		;5c01   ; un caracter a la izquierda
	jr c,objeto_perdido		;5c03   ; se ha salido
	ld (0f299h),a		;5c05   ; X del objeto
	ret			;5c08
objeto_perdido:		; Se ha salido: ese no cuenta para el tope de la ronda
	xor a			;5c09
	ld (0f29fh),a		;5c0a   ; 1: hay un objeto a la vista
	ld a,(0f29ch)		;5c0d   ; que objeto es
	cp 004h		;5c10
	ret nc			;5c12   ; la fruta no lleva cuenta
	ld e,a			;5c13
	ld d,000h		;5c14
	ld hl,0f2a1h		;5c16   ; latas en esta ronda
	add hl,de			;5c19
	dec (hl)			;5c1a   ; uno menos
	ret			;5c1b
pinta_objeto:		; Dos sprites, que parpadean: ocho vueltas si y ocho no
	ld a,(0f29fh)		;5c1c   ; 1: hay un objeto a la vista
	or a			;5c1f
	ret z			;5c20   ; no hay
	ld hl,0f29eh		;5c21   ; contador del parpadeo
	inc (hl)			;5c24
	ld a,(0f29dh)		;5c25   ; color del objeto
	bit 3,(hl)		;5c28   ; bit 3 del contador
	jr z,color_del_objeto		;5c2a
	ld a,000h		;5c2c   ; color 0: no se ve
color_del_objeto:
	ld (0f29bh),a		;5c2e   ; color de esta vuelta
	ld hl,0f298h		;5c31   ; Y del objeto
	ld de,0f1d4h		;5c34   ; sprites 21 y 22
	ldi		;5c37
	ldi		;5c39
	ldi		;5c3b
	ldi		;5c3d
	ld hl,0f298h		;5c3f   ; Y del objeto
	ldi		;5c42
	ldi		;5c44
	ld a,(0f2a5h)		;5c46   ; el dibujo del borde
	ld (de),a			;5c49
	inc de			;5c4a
	ld a,(0f29bh)		;5c4b   ; color de esta vuelta
	or a			;5c4e
	jr z,color_del_borde		;5c4f
	ld a,(0f2a6h)		;5c51   ; color del borde
color_del_borde:
	ld (de),a			;5c54
	ret			;5c55
coge_objeto:
	ld a,(0f29fh)		;5c56   ; 1: hay un objeto a la vista
	or a			;5c59
	ret z			;5c5a   ; no hay
	ld hl,(0f298h)		;5c5b   ; Y del objeto
	call se_tocan		;5c5e
	ret nc			;5c61   ; no lo toca
	call sonido_objeto		;5c62   ; su sonido
	xor a			;5c65
	ld (0f29fh),a		;5c66   ; ya no esta
	ld a,(0f29ch)		;5c69   ; que objeto es
	cp 004h		;5c6c
	jp nc,coge_fruta		;5c6e   ; fruta
	cp 003h		;5c71
	jr z,coge_monopatin		;5c73   ; monopatin
	cp 001h		;5c75
	jr c,coge_lata		;5c77   ; lata
	jr z,coge_zapatilla		;5c79   ; zapatilla
	ld a,(0f232h)		;5c7b   ; TIME
	add a,008h		;5c7e   ; reloj: ocho puntos mas de TIME
	cp 00dh		;5c80   ; trece como mucho
	jr c,pon_tiempo		;5c82   ; no llega al tope
	ld a,00dh		;5c84   ; el tope
pon_tiempo:
	ld (0f232h),a		;5c86   ; TIME
	ld hl,00118h		;5c89   ; y las 280 vueltas enteras
	ld (0f233h),hl		;5c8c   ; vueltas que le quedan a este punto de TIME
	call pinta_tiempo		;5c8f   ; la barra
	ld de,02000h		;5c92   ; 2.000 puntos
	call suma_puntos		;5c95
	ret			;5c98
coge_lata:
	ld de,01000h		;5c99   ; 1.000 puntos
	call suma_puntos		;5c9c
	ret			;5c9f
coge_zapatilla:
	ld a,001h		;5ca0
	ld (0f2a7h),a		;5ca2   ; 1: ha cogido una zapatilla (no lo lee nadie)
	ld hl,0f2b2h		;5ca5   ; cuantas zapatillas lleva
	inc (hl)			;5ca8   ; una mas
	ld de,01500h		;5ca9   ; 1.500 puntos
	call suma_puntos		;5cac
	ret			;5caf
coge_monopatin:
	ld a,001h		;5cb0
	ld (0f2a8h),a		;5cb2   ; 1: lleval monopatin
	ld hl,001f4h		;5cb5   ; 500 vueltas
	ld (0f2a9h),hl		;5cb8   ; vueltas que le quedan al monopatin
	ld a,001h		;5cbb   ; un paso por caracter: cuatro veces mas rapido
	ld (0f270h),a		;5cbd   ; pasos por caracter: 4, o 1 con monopatin
	ld de,02000h		;5cc0   ; 2.000 puntos
	call suma_puntos		;5cc3
	ret			;5cc6
coge_fruta:
	ld de,03000h		;5cc7   ; 3.000 puntos
	call suma_puntos		;5cca
	ret			;5ccd
pinta_zapatillas:		; El icono, una "x" y cuantas quedan
	ld a,(0f2b2h)		;5cce   ; cuantas zapatillas lleva
	or a			;5cd1
	ret z			;5cd2   ; ninguna
	ld h,0a4h		;5cd3   ; el icono, en el panel de abajo
	ld l,0abh		;5cd5
	ld (0f1bch),hl		;5cd7   ; sprite 15: el icono de la zapatilla
	ld l,0e8h		;5cda   ; zapatilla
	ld h,008h		;5cdc   ; rojo
	ld (0f1beh),hl		;5cde   ; su dibujo y su color
	ld a,(0f2b2h)		;5ce1   ; cuantas zapatillas lleva
	cp 002h		;5ce4   ; cuantas
	ld hl,08548h		;5ce6   ; con una, sin cifra
	jr c,pon_cifra		;5ce9   ; una
	cp 00ah		;5ceb   ; de diez en adelante, "?"
	ld hl,08540h		;5ced   ; el "?"
	jr nc,pon_cifra		;5cf0   ; diez o mas
	dec a			;5cf2
	dec a			;5cf3
	add a,a			;5cf4   ; ocho bytes por cifra, desde el 2
	add a,a			;5cf5
	add a,a			;5cf6
	ld c,a			;5cf7
	ld b,000h		;5cf8
	ld hl,08500h		;5cfa   ; la cifra "2"
	add hl,bc			;5cfd
pon_cifra:
	ld de,03d60h		;5cfe   ; en el dibujo de sprite 0xAC
	ld bc,00008h		;5d01   ; 8 bytes
	call 0005ch		;5d04   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld h,0a1h		;5d07
	ld l,0ach		;5d09
	ld (0f1c4h),hl		;5d0b   ; sprite 17: cuantas zapatillas
	ld l,0ach		;5d0e
	ld h,00fh		;5d10   ; blanco
	ld (0f1c6h),hl		;5d12   ; su dibujo y su color
	ret			;5d15
monopatin:		; Descuenta y lo pinta en el panel y bajo los pies
	ld a,(0f2a8h)		;5d16   ; 1: lleval monopatin
	or a			;5d19
	ret z			;5d1a   ; no lleva
	ld hl,(0f2a9h)		;5d1b   ; vueltas que le quedan al monopatin
	dec hl			;5d1e   ; una vuelta menos
	ld (0f2a9h),hl		;5d1f   ; vueltas que le quedan al monopatin
	ld a,h			;5d22
	or l			;5d23
	jr nz,pinta_monopatin		;5d24
	xor a			;5d26   ; se acaban
	ld (0f2a8h),a		;5d27   ; 1: lleval monopatin
	ld a,004h		;5d2a   ; otra vez cuatro pasos por caracter
	ld (0f270h),a		;5d2c   ; pasos por caracter: 4, o 1 con monopatin
pinta_monopatin:
	ex de,hl			;5d2f
	ld h,0b5h		;5d30   ; en el panel
	ld l,0aeh		;5d32
	ld (0f1c0h),hl		;5d34   ; sprite 16: el icono del monopatin
	ld h,078h		;5d37   ; y bajo los pies
	ld l,08fh		;5d39
	ld (0f188h),hl		;5d3b   ; sprite 2: el monopatin bajo los pies
	ld l,0f8h		;5d3e
	ld h,00ah		;5d40
	ld a,d			;5d42
	or a			;5d43
	jr nz,pon_monopatin		;5d44
	ld a,e			;5d46   ; las ultimas 63 vueltas parpadean
	cp 040h		;5d47   ; 63 o menos
	jr nc,pon_monopatin		;5d49
	and 004h		;5d4b   ; encendidas cuatro vueltas y apagadas otras cuatro
	jr nz,pon_monopatin		;5d4d
	ld h,000h		;5d4f
pon_monopatin:
	ld (0f1c2h),hl		;5d51   ; su dibujo y su color
	ld a,h			;5d54
	or a			;5d55
	jr z,pon_monopatin_pies		;5d56
	ld a,e			;5d58
	and 002h		;5d59   ; cambia de color cada dos vueltas
	rrca			;5d5b
	add a,00ah		;5d5c   ; color 10 u 11
	ld h,a			;5d5e
pon_monopatin_pies:
	ld (0f18ah),hl		;5d5f   ; dibujo y color del monopatin
	ret			;5d62

; ----------------------------------------------------------------------
; ===== EL CHICO Y LA CHICA =====
; ----------------------------------------------------------------------
esconde_a_los_dos:		; En que ventanas estan: sale de los puntos que se llevan
	xor a			;5d63
	ld (0f288h),a		;5d64   ; que dibujo de los dos de andar
	ld a,004h		;5d67   ; cuatro vueltas por dibujo
	ld (0f287h),a		;5d69   ; vueltas hasta cambiar de dibujo
	ld a,(0f228h)		;5d6c   ; las dos cifras de arriba
	ld h,a			;5d6f
	ld a,(0f229h)		;5d70   ; y las de en medio
	ld l,a			;5d73
	ld a,(0f231h)		;5d74   ; 1: es la demostracion
	or a			;5d77
	jr z,reparte		;5d78   ; en la demostracion, como con cero puntos
	ld hl,00000h		;5d7a
reparte:
	call elige_ventanas		;5d7d
	xor a			;5d80
	ld (0f273h),a		;5d81   ; el, escondido
	ld (0f27dh),a		;5d84   ; y ella
	ret			;5d87
elige_ventanas:		; Resto de dividir entre el numero de ventanas
	ld a,(0f222h)		;5d88   ; cuantas ventanas hay
	ld c,a			;5d8b   ; cuantas hay
	ld a,h			;5d8c
	call resto		;5d8d
	ld d,a			;5d90
	ld a,l			;5d91
	add a,007h		;5d92   ; las de en medio, mas 7
	call resto		;5d94
	cp d			;5d97   ; la misma?
	jr nz,pon_a_cada_uno		;5d98   ; si coinciden, la siguiente
	inc a			;5d9a
	call resto		;5d9b
pon_a_cada_uno:
	push de			;5d9e
	call donde_ventana		;5d9f
	ld (hl),003h		;5da2   ; 3: la chica
	pop de			;5da4
	ld a,d			;5da5
	call donde_ventana		;5da6
	ld (hl),002h		;5da9   ; 2: el chico
	ret			;5dab
donde_ventana:		; HL = 0xEE00 + 6 x A
	ld l,a			;5dac
	ld h,000h		;5dad
	add hl,hl			;5daf
	ld d,h			;5db0
	ld e,l			;5db1
	add hl,hl			;5db2
	add hl,de			;5db3
	ld de,0ee00h		;5db4   ; las ventanas de la calle, seis bytes cada una
	add hl,de			;5db7
	ret			;5db8
resto:		; A = A mod C
	cp c			;5db9
	ret c			;5dba   ; ya es menor
	sub c			;5dbb
	jr resto		;5dbc
pareja:		; Los mueve y los pinta
	call anda_el_chico		;5dbe
	call baja_el_chico		;5dc1
	call baja_la_chica		;5dc4   ; baja ella
	call decide_rumbo		;5dc7   ; el rumbo
	xor a			;5dca
	ld (0f2b4h),a		;5dcb   ; a ver si se ven
	call pinta_pareja		;5dce
	ret			;5dd1
baja_el_chico:		; A las 40 vueltas salta de la ventana a la calle
	ld ix,0f273h		;5dd2   ; el chico: 0 escondido, 1 asomado, 2 en la calle
	ld a,(ix+000h)		;5dd6   ; como esta
	cp 001h		;5dd9   ; 1: asomado
	ret nz			;5ddb   ; no esta asomado
	dec (ix+004h)		;5ddc   ; vueltas asomado
	ret nz			;5ddf   ; aun no
	ld (ix+000h),002h		;5de0   ; 2: en la calle
	ld (ix+001h),075h		;5de4   ; Y = 117
	ld a,028h		;5de8   ; dentro de 40 vueltas mira otra vez donde esta el jugador
	ld (0f28dh),a		;5dea   ; vueltas hasta que decida otra vez
	ret			;5ded
baja_la_chica:		; Espera en la ventana a que el chico pase justo por debajo
	ld ix,0f27dh		;5dee   ; la chica: 0 escondida, 1 asomada, 2 en la calle
	ld a,(ix+000h)		;5df2   ; como esta
	cp 001h		;5df5   ; 1: asomada
	ret nz			;5df7   ; no esta asomada
	ld a,(0f273h)		;5df8   ; el chico: 0 escondido, 1 asomado, 2 en la calle
	cp 002h		;5dfb   ; el chico, en la calle
	ret nz			;5dfd   ; el aun no ha bajado
	ld hl,(0f27fh)		;5dfe   ; columna de la chica
	ld de,(0f275h)		;5e01   ; columna del chico
	call compara_hl_de		;5e05
	ret nz			;5e08   ; aun no ha llegado
	ld (ix+000h),002h		;5e09   ; baja: desde ahora van juntos
	ld (ix+001h),075h		;5e0d   ; Y = 117
	ret			;5e11
anda_el_chico:		; Un punto por vuelta
	ld a,(0f273h)		;5e12   ; el chico: 0 escondido, 1 asomado, 2 en la calle
	cp 002h		;5e15
	ret c			;5e17   ; no esta en la calle
	ld de,(0f28bh)		;5e18   ; rumbo del chico: 1 o -1
	ld a,(0f289h)		;5e1c   ; puntos dentro del caracter
	add a,e			;5e1f   ; 1 o -1
	ld (0f289h),a		;5e20   ; puntos dentro del caracter
	cp 008h		;5e23   ; de 0 a 7 dentro del caracter
	ret c			;5e25   ; no cambia de caracter
	ld a,000h		;5e26
	jr z,cambia_de_caracter		;5e28   ; hacia la derecha empieza en 0
	ld a,007h		;5e2a   ; hacia la izquierda, en 7
cambia_de_caracter:
	ld (0f289h),a		;5e2c   ; puntos dentro del caracter
	ld hl,(0f275h)		;5e2f   ; columna del chico
	add hl,de			;5e32
	ld (0f275h),hl		;5e33   ; columna del chico
	push de			;5e36
	ld de,(0f224h)		;5e37   ; ancho de la calle
	call compara_hl_de		;5e3b
	pop de			;5e3e
	ret c			;5e3f   ; la calle es un anillo
	ld a,e			;5e40
	ld hl,00000h		;5e41
	cp 001h		;5e44
	jr z,guarda_chico		;5e46
	ld hl,(0f224h)		;5e48   ; ancho de la calle
	dec hl			;5e4b
guarda_chico:
	ld (0f275h),hl		;5e4c   ; columna del chico
	ret			;5e4f
decide_rumbo:		; Cada 40 vueltas
	ld hl,0f28dh		;5e50   ; vueltas hasta que decida otra vez
	dec (hl)			;5e53
	ret nz			;5e54   ; aun no
mira_al_jugador:		; Va hacia el jugador por el lado mas corto del anillo
	ld a,028h		;5e55   ; otras 40
	ld (0f28dh),a		;5e57   ; vueltas hasta que decida otra vez
	ld hl,(0f275h)		;5e5a   ; el chico
	ld de,(0f220h)		;5e5d   ; el jugador
	call compara_hl_de		;5e61
	push af			;5e64
	jr nc,distancia		;5e65
	ex de,hl			;5e67   ; la distancia, siempre positiva
distancia:
	or a			;5e68
	sbc hl,de		;5e69
	ld de,(0f271h)		;5e6b   ; media calle
	call compara_hl_de		;5e6f   ; mas de media calle?
	ex af,af'			;5e72
	pop af			;5e73
	ld hl,00001h		;5e74   ; a la derecha
	ld de,0ffffh		;5e77   ; a la izquierda
	jr c,por_el_lado_corto		;5e7a   ; el jugador esta a su derecha
	ex de,hl			;5e7c
por_el_lado_corto:
	ex af,af'			;5e7d
	jr c,apunta_rumbo		;5e7e   ; menos de media calle: por ahi
	ex de,hl			;5e80   ; si no, por el otro lado
apunta_rumbo:
	ld a,l			;5e81
	cp 001h		;5e82
	ld a,008h		;5e84   ; los dibujos hacia la derecha van 8 mas alla
	jr z,guarda_rumbo		;5e86
	ld a,000h		;5e88
guarda_rumbo:
	ld (0f28ah),a		;5e8a   ; 8 si el chico va a la derecha
	ld (0f28bh),hl		;5e8d   ; rumbo del chico: 1 o -1
	ret			;5e90
pinta_pareja:
	ld hl,0f287h		;5e91   ; vueltas hasta cambiar de dibujo
	dec (hl)			;5e94
	jr nz,donde_se_ve		;5e95   ; cada cuatro vueltas, el otro dibujo
	ld (hl),004h		;5e97
	ld a,(0f288h)		;5e99   ; que dibujo de los dos de andar
	xor 001h		;5e9c   ; el otro
	ld (0f288h),a		;5e9e   ; que dibujo de los dos de andar
donde_se_ve:
	ld ix,0f1cch		;5ea1   ; sprite 19
	ld (ix+001h),0ffh		;5ea5   ; fuera
	ld a,(0f273h)		;5ea9   ; el chico: 0 escondido, 1 asomado, 2 en la calle
	cp 001h		;5eac
	jp c,la_chica		;5eae   ; escondido
	ld hl,(0f220h)		;5eb1   ; columna del jugador en la calle
	ld de,00010h		;5eb4
	call compara_hl_de		;5eb7   ; el jugador en los 16 primeros caracteres: la pantalla coge el final de la calle
	jr c,cerca_del_principio		;5eba   ; en los 16 primeros
	add hl,de			;5ebc
	ld de,(0f224h)		;5ebd   ; ancho de la calle
	call compara_hl_de		;5ec1
	jr c,caso_normal		;5ec4   ; y al reves: en los 16 ultimos coge el principio
	ld hl,(0f275h)		;5ec6   ; columna del chico
	ld de,00010h		;5ec9
	call compara_hl_de		;5ecc
	jr nc,caso_normal		;5ecf   ; el chico no esta al principio
	add hl,de			;5ed1
	ex de,hl			;5ed2
	ld hl,(0f224h)		;5ed3   ; ancho de la calle
	ld bc,(0f220h)		;5ed6   ; columna del jugador en la calle
	or a			;5eda
	sbc hl,bc		;5edb
	add hl,de			;5edd
	jr mira_si_se_ve		;5ede
cerca_del_principio:
	ld hl,(0f275h)		;5ee0   ; columna del chico
	ld de,00010h		;5ee3
	add hl,de			;5ee6
	ld de,(0f224h)		;5ee7   ; ancho de la calle
	or a			;5eeb
	sbc hl,de		;5eec
	jr c,caso_normal		;5eee   ; el tampoco esta al final
	ld de,(0f220h)		;5ef0   ; columna del jugador en la calle
	or a			;5ef4
	sbc hl,de		;5ef5
	jr nc,mira_si_se_ve		;5ef7
caso_normal:
	ld hl,(0f220h)		;5ef9   ; columna del jugador en la calle
	ld de,0fff0h		;5efc   ; la columna de la izquierda de la pantalla
	add hl,de			;5eff
	ex de,hl			;5f00
	ld hl,(0f275h)		;5f01   ; columna del chico
	or a			;5f04
	sbc hl,de		;5f05   ; a cuantos caracteres esta
mira_si_se_ve:
	ld a,h			;5f07
	or a			;5f08
	jr nz,la_chica		;5f09   ; lejos
	ld a,l			;5f0b
	or a			;5f0c
	jr z,la_chica		;5f0d   ; en el borde: no lo pinta
	cp 01eh		;5f0f   ; 30 caracteres
	jr nc,la_chica		;5f11   ; fuera de la pantalla
	add a,a			;5f13
	add a,a			;5f14
	add a,a			;5f15   ; por ocho
	ld l,a			;5f16
	ld a,(0f273h)		;5f17   ; el chico: 0 escondido, 1 asomado, 2 en la calle
	cp 001h		;5f1a
	jr z,pon_al_chico		;5f1c   ; en la ventana no se mueve
	ld a,(0f289h)		;5f1e   ; puntos dentro del caracter
	add a,l			;5f21   ; los puntos dentro del caracter
	ld l,a			;5f22
pon_al_chico:
	ld (ix+001h),l		;5f23   ; su X
	ld a,(0f274h)		;5f26   ; Y del chico
	ld (ix+000h),a		;5f29   ; su Y
	ld a,(0f288h)		;5f2c   ; que dibujo de los dos de andar
	add a,a			;5f2f
	add a,a			;5f30
	ld l,a			;5f31   ; el dibujo
	ld a,(0f28ah)		;5f32   ; 8 si el chico va a la derecha
	add a,l			;5f35
	ld l,a			;5f36
	ld (ix+002h),0dch		;5f37   ; asomado
	ld a,(0f273h)		;5f3b   ; el chico: 0 escondido, 1 asomado, 2 en la calle
	cp 001h		;5f3e
	jr z,color_del_chico		;5f40
	ld a,060h		;5f42   ; 0x60: andando
	add a,l			;5f44
	ld (ix+002h),a		;5f45   ; su dibujo
color_del_chico:
	ld a,(0f2beh)		;5f48   ; color del chico
	ld (ix+003h),a		;5f4b   ; su color
	ld a,001h		;5f4e
	ld (0f2b4h),a		;5f50   ; se ve
la_chica:
	ld de,00004h		;5f53
	add ix,de		;5f56
	ld a,(0f27dh)		;5f58   ; la chica: 0 escondida, 1 asomada, 2 en la calle
	or a			;5f5b   ; escondida
	ret z			;5f5c
	cp 002h		;5f5d   ; anda con el chico?
	jr nz,chica_en_la_ventana		;5f5f
	ld a,(ix-003h)		;5f61   ; la X del chico
	cp 0ffh		;5f64   ; el no se ve
	ret z			;5f66   ; va con el chico: si el no se ve, ella tampoco
	jr pon_a_la_chica		;5f67
chica_en_la_ventana:
	ld hl,(0f220h)		;5f69   ; columna del jugador en la calle
	ld de,0fff0h		;5f6c
	add hl,de			;5f6f
	ex de,hl			;5f70
	cp 001h		;5f71
	ld hl,(0f27fh)		;5f73   ; columna de la chica
	jr z,x_de_la_chica		;5f76
	ld hl,(0f275h)		;5f78   ; columna del chico
x_de_la_chica:
	or a			;5f7b
	sbc hl,de		;5f7c
	ld a,h			;5f7e
	or a			;5f7f
	ret nz			;5f80   ; lejos
	ld a,l			;5f81
	cp 020h		;5f82
	ret nc			;5f84   ; 32 caracteres
	add a,a			;5f85
	add a,a			;5f86
	add a,a			;5f87
pon_a_la_chica:
	ld l,a			;5f88
	ld a,(0f27dh)		;5f89   ; la chica: 0 escondida, 1 asomada, 2 en la calle
	cp 001h		;5f8c
	jr z,resto_de_la_chica		;5f8e   ; asomada
	ld a,(0f28ah)		;5f90   ; 8 si el chico va a la derecha
	or a			;5f93
	ld a,00ah		;5f94   ; diez puntos detras
	jr z,chica_detras		;5f96
	ld a,0f6h		;5f98   ; por el otro lado
chica_detras:
	add a,l			;5f9a
	ld l,a			;5f9b
resto_de_la_chica:
	ld (ix+001h),l		;5f9c   ; su X
	ld a,(0f27eh)		;5f9f   ; Y de la chica
	ld (ix+000h),a		;5fa2   ; su Y
	ld a,(0f288h)		;5fa5   ; que dibujo de los dos de andar
	add a,a			;5fa8
	add a,a			;5fa9
	ld l,a			;5faa
	ld a,(0f28ah)		;5fab   ; 8 si el chico va a la derecha
	add a,l			;5fae
	ld l,a			;5faf
	ld (ix+002h),0d8h		;5fb0   ; asomada: dibujo 0xD8
	ld a,(0f27dh)		;5fb4   ; la chica: 0 escondida, 1 asomada, 2 en la calle
	cp 001h		;5fb7
	jr z,color_de_la_chica		;5fb9
	ld a,070h		;5fbb   ; 0x70: andando
	add a,l			;5fbd
	ld (ix+002h),a		;5fbe   ; su dibujo
color_de_la_chica:
	ld (ix+003h),00dh		;5fc1   ; magenta
	ret			;5fc5

; ----------------------------------------------------------------------
; ===== TITULO Y FINAL =====
; ----------------------------------------------------------------------
titulo:		; La portada 12 segundos y, si nadie pulsa, la demostracion
	call esconde_sprites		;5fc6
	call sube_sprites		;5fc9
	call sube_sprites_rom		;5fcc   ; los sprites, como al principio
	ld a,001h		;5fcf   ; demostracion
	ld (0f231h),a		;5fd1   ; 1: es la demostracion
	ld a,005h		;5fd4   ; cinco, pero la demostracion pone otras
	ld (0f235h),a		;5fd6   ; vidas de reserva
	call pinta_titulo		;5fd9   ; la pinta
	ld bc,002d0h		;5fdc   ; 720 cuadros
espera_en_el_titulo:
	push bc			;5fdf
	call espera_un_cuadro		;5fe0
	call disparador		;5fe3   ; barra o boton
	pop bc			;5fe6
	or a			;5fe7
	jp nz,empieza_partida		;5fe8   ; a jugar
	dec bc			;5feb
	ld a,b			;5fec
	or c			;5fed
	jr nz,espera_en_el_titulo		;5fee
	ld hl,05ffbh		;5ff0   ; la lista de la demostracion, menos uno
	ld (0f259h),hl		;5ff3   ; por donde va la demostracion
	call orden_demo		;5ff6
	jp empieza_juego		;5ff9

; ----------------------------------------------------------------------
; DATOS t_demo: Las ordenes de la demostracion: bits 0-4 duracion, 5 derecha,
;   6 izquierda, 7 salta
;   0x5ffc..0x605e  (98 bytes)
DATA_t_demo:
	defb 01fh,00ch,03fh,03fh,03fh,023h,0a1h,03fh,03dh,0a1h,039h,012h,057h,004h,02ah,0a1h	; 5ffc  ..???#.?=.9.W.*.
	defb 039h,006h,081h,01fh,001h,03fh,036h,0a1h,039h,015h,05fh,05fh,04eh,0c1h,05fh,05fh	; 600c  9....?6.9.__N.__
	defb 059h,006h,081h,01fh,011h,03ah,0a1h,03fh,027h,01fh,01fh,00ch,081h,01fh,01dh,0a1h	; 601c  Y....:.?'.......
	defb 039h,00fh,02bh,0a1h,03fh,0a1h,03fh,022h,0a1h,03eh,0a1h,03dh,0a1h,03eh,0a1h,03dh	; 602c  9.+.?.?".>.=.>.=
	defb 0a1h,03fh,024h,00ch,081h,01fh,002h,04bh,0c1h,059h,01fh,003h,03fh,03fh,03fh,02ch	; 603c  .?$....K.Y..???,
	defb 009h,081h,01fh,01fh,007h,081h,01fh,01fh,009h,081h,01ch,081h,00ah,0e7h,081h,081h	; 604c  ................
	defb 01fh,01fh	; 605c

; ======================================================================
; CODIGO 0x605e..0x6097  (57 bytes)
; ======================================================================


pinta_titulo:
	call pinta_marcador		;605e
	call pon_letras		;6061   ; letras
	call pon_imagen_del_titulo		;6064   ; la imagen
	call coloca_imagen		;6067   ; y sus 384 caracteres
	ld hl,01a21h		;606a   ; fila 17, columna 1
	ld de,06097h		;606d   ; "BACK TO THE FUTURE"
	ld b,012h		;6070   ; 18 caracteres
	call escribe		;6072
	ld hl,01a41h		;6075   ; fila 18, columna 1
	ld de,060e0h		;6078   ; "(c) 1985 UNIVERSAL CITY"
	ld b,015h		;607b   ; 21 caracteres
	call escribe		;607d
	ld hl,01a73h		;6080   ; fila 19, columna 19
	ld de,060a9h		;6083   ; "STUDIOS,INC."
	ld b,00ch		;6086   ; 12 caracteres
	call escribe		;6088
	ld hl,01a81h		;608b   ; fila 20, columna 1
	ld de,060b5h		;608e   ; "COMPUTER PROGRAM(c)1985 PONY INC."
	ld b,01fh		;6091   ; 31 caracteres
	call escribe		;6093
	ret			;6096

; ----------------------------------------------------------------------
; DATOS r_titulo: "BACK TO THE FUTURE"
;   0x6097..0x60a9  (18 bytes)
DATA_r_titulo:
	defb 035h,034h,036h,03eh,033h,047h,042h,033h,047h,03bh,038h,033h,039h,048h,047h,048h,045h,038h	; 6097  546>3GB3G;839HGHE8

; ----------------------------------------------------------------------
; DATOS r_studios: "STUDIOS,INC."
;   0x60a9..0x60b5  (12 bytes)
DATA_r_studios:
	defb 046h,047h,048h,037h,03ch,042h,046h,04fh,03ch,041h,036h,04eh	; 60a9  FGH7<BFO<A6N

; ----------------------------------------------------------------------
; DATOS r_programa: "COMPUTER PROGRAM(c)1985 PONY INC."
;   0x60b5..0x60d4  (31 bytes)
DATA_r_programa:
	defb 036h,042h,040h,043h,048h,047h,038h,045h,033h,043h,045h,042h,03ah,045h,034h,040h,050h,02ah,032h,031h,02eh,033h,084h,085h,086h,087h,033h,088h,086h,089h,08ah	; 60b5  6B@CHG8E3CEB:E4@P*21.3....3....

; ======================================================================
; CODIGO 0x60d4..0x60e0  (12 bytes)
; ======================================================================


firma:		; "(c) M.ICHINOSEKI" en el panel, en el titulo y en la demostracion
	ld hl,01ac1h		;60d4   ; fila 22, columna 1
	ld de,060f5h		;60d7   ; desde r_firma
	ld b,00eh		;60da   ; 14 caracteres
	call escribe		;60dc
	ret			;60df

; ----------------------------------------------------------------------
; DATOS r_universal: "(c) 1985 UNIVERSAL CITY"
;   0x60e0..0x60f5  (21 bytes)
DATA_r_universal:
	defb 050h,033h,02ah,032h,031h,02eh,033h,048h,041h,03ch,049h,038h,045h,046h,034h,03fh,033h,036h,03ch,047h,04ch	; 60e0  P3*21.3HA<I8EF4?36<GL

; ----------------------------------------------------------------------
; DATOS r_firma: "(c) M.ICHINOSEKI"
;   0x60f5..0x6103  (14 bytes)
DATA_r_firma:
	defb 054h,05fh,055h,056h,057h,058h,059h,057h,05ah,05bh,05ch,05dh,05eh,057h	; 60f5  T_UVWXYWZ[\]^W

; ======================================================================
; CODIGO 0x6103..0x6187  (132 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; Los mensajes del final y los premios de cada cosa que queda.
; ----------------------------------------------------------------------
final:		; Recuento de vidas y zapatillas, 100.000 puntos si se empezo por la ronda 1, y gracias
	ld a,099h		;6103   ; sin mas vidas extra
	ld (0f22eh),a		;6105   ; a cuantos puntos toca vida extra
	ld (0f22fh),a		;6108   ; sus cifras de en medio
	ld (0f230h),a		;610b   ; sus dos ultimas
	call pinta_marcador		;610e
	call pon_letras		;6111
	call musica_final		;6114   ; la musica del final
	call felicitacion		;6117   ; la felicitacion
	call premio_vidas		;611a   ; las vidas
	ld c,03ch		;611d   ; un segundo
	call espera_parpadeando		;611f
	call premio_zapatillas		;6122   ; las zapatillas
	ld c,03ch		;6125   ; un segundo
	call espera_parpadeando		;6127
	ld a,(0f2b6h)		;612a   ; empezo en la ronda 1?
	or a			;612d
	jr nz,gracias		;612e   ; no: sin premio
	ld hl,01a09h		;6130   ; fila 16, columna 9
	ld de,061b1h		;6133   ; "AND 100000PTS."
	ld b,00eh		;6136   ; 14 caracteres
	call escribe		;6138
	ld de,01000h		;613b   ; 100.000
	call suma_miles		;613e
	ld c,03ch		;6141   ; un segundo
	call espera_parpadeando		;6143
gracias:
	ld c,03ch		;6146   ; un segundo
	call espera_parpadeando		;6148
	ld hl,01a42h		;614b   ; fila 18, columna 2
	ld de,06187h		;614e   ; "THANK YOU FORM PONY INC." (con la errata)
	ld b,018h		;6151   ; 24 caracteres
	call escribe		;6153
	ld hl,01a6dh		;6156   ; fila 19, columna 13
	ld de,0619fh		;6159   ; "AND PROGRAMMER M.I"
	ld b,012h		;615c   ; 18 caracteres
	call escribe		;615e
espera_musica_final:
	ld c,001h		;6161
	call espera_parpadeando		;6163
	ld a,(0f292h)		;6166   ; 1: no suena nada
	or a			;6169
	jr z,espera_musica_final		;616a
	ld c,0ffh		;616c   ; 255 cuadros mas
	call espera_parpadeando		;616e
	call apunta_record		;6171   ; record, sin rotulo
	xor a			;6174
	ld (0f2b2h),a		;6175   ; cuantas zapatillas lleva
	ld (0f2a7h),a		;6178   ; 1: ha cogido una zapatilla (no lo lee nadie)
	call espera_un_cuadro		;617b
	call esconde_sprites		;617e
	call sube_sprites		;6181
	jp titulo		;6184   ; al titulo: no hay otra vuelta

; ----------------------------------------------------------------------
; DATOS r_gracias: "THANK YOU FORM PONY INC."
;   0x6187..0x619f  (24 bytes)
DATA_r_gracias:
	defb 098h,099h,09ah,09bh,09ch,033h,09dh,09eh,09fh,033h,039h,042h,045h,040h,033h,084h,085h,086h,087h,033h,088h,086h,089h,08ah	; 6187  .....3...39BE@3....3....

; ----------------------------------------------------------------------
; DATOS r_programador: "AND PROGRAMMER M.I"
;   0x619f..0x61b1  (18 bytes)
DATA_r_programador:
	defb 034h,041h,037h,033h,08bh,08ch,08dh,08eh,08ch,08fh,090h,090h,091h,08ch,033h,092h,093h,094h	; 619f  4A73..........3...

; ----------------------------------------------------------------------
; DATOS r_cien_mil: "AND 100000PTS."
;   0x61b1..0x61bf  (14 bytes)
DATA_r_cien_mil:
	defb 034h,041h,037h,033h,02ah,029h,029h,029h,029h,029h,043h,047h,046h,04eh	; 61b1  4A73*)))))CGFN

; ======================================================================
; CODIGO 0x61bf..0x61e4  (37 bytes)
; ======================================================================


premio_zapatillas:
	ld hl,019cah		;61bf   ; fila 14, columna 10
	ld de,061e4h		;61c2   ; "10000 x"
	ld b,007h		;61c5   ; 7 caracteres
	call escribe		;61c7
	ld a,(0f2b2h)		;61ca   ; cuantas zapatillas lleva
	or a			;61cd
	ret z			;61ce   ; ninguna
	ld c,03ch		;61cf   ; un segundo
	call espera_parpadeando		;61d1
	ld hl,019d2h		;61d4   ; fila 14, columna 18
	ld de,00100h		;61d7   ; 10.000 cada una
	ld a,(0f2b2h)		;61da   ; cuantas zapatillas lleva
	ld b,a			;61dd
	ld c,096h		;61de   ; el dibujo de la zapatilla
	call cuenta_uno_a_uno		;61e0
	ret			;61e3

; ----------------------------------------------------------------------
; DATOS r_por_zapatilla: "10000 x"
;   0x61e4..0x61eb  (7 bytes)
DATA_r_por_zapatilla:
	defb 02ah,029h,029h,029h,029h,033h,097h	; 61e4

; ======================================================================
; CODIGO 0x61eb..0x6224  (57 bytes)
; ======================================================================


premio_vidas:
	ld hl,0198ah		;61eb   ; fila 12, columna 10
	ld de,06224h		;61ee   ; "20000 x"
	ld b,007h		;61f1   ; 7 caracteres
	call escribe		;61f3
	ld a,(0f235h)		;61f6   ; vidas de reserva
	or a			;61f9
	ret z			;61fa   ; ninguna
	ld c,03ch		;61fb   ; un segundo
	call espera_parpadeando		;61fd
	ld hl,01992h		;6200   ; fila 12, columna 18
	ld de,00200h		;6203   ; 20.000 cada una
	ld c,095h		;6206   ; la cara
	ld a,(0f235h)		;6208   ; vidas de reserva
cuenta_uno_a_uno:		; B iconos, cada uno con sus puntos y 20 cuadros
	ld b,a			;620b
cuenta_otro:
	push bc			;620c
	push hl			;620d
	push de			;620e
	ld a,c			;620f
	call 0004dh		;6210   ; BIOS WRTVRM - Writes data in VRAM
	pop de			;6213
	push de			;6214
	call suma_miles		;6215   ; sus puntos
	ld c,014h		;6218   ; 20 cuadros
	call espera_parpadeando		;621a
	pop de			;621d
	pop hl			;621e
	pop bc			;621f
	inc hl			;6220
	djnz cuenta_otro		;6221
	ret			;6223

; ----------------------------------------------------------------------
; DATOS r_por_vida: "20000 x"
;   0x6224..0x622b  (7 bytes)
DATA_r_por_vida:
	defb 02bh,029h,029h,029h,029h,033h,097h	; 6224

; ======================================================================
; CODIGO 0x622b..0x626c  (65 bytes)
; ======================================================================


felicitacion:		; Cuatro lineas
	ld hl,01887h		;622b   ; fila 4, columna 7
	ld de,0626ch		;622e   ; "CONGRATULATIONS !!"
	ld b,012h		;6231   ; 18 caracteres
	call escribe		;6233
	ld c,0dch		;6236   ; 220 cuadros
	call espera_parpadeando		;6238
	ld hl,018c4h		;623b   ; fila 6, columna 4
	ld de,0627eh		;623e   ; "YOU COMPLETED ALL ROUNDS"
	ld b,018h		;6241   ; 24 caracteres
	call escribe		;6243
	ld c,03ch		;6246   ; un segundo
	call espera_parpadeando		;6248
	ld hl,01902h		;624b   ; fila 8, columna 2
	ld de,06296h		;624e   ; "YOU HAVE A SPLENDID TECHNIC"
	ld b,01bh		;6251   ; 27 caracteres
	call escribe		;6253
	ld c,03ch		;6256   ; un segundo
	call espera_parpadeando		;6258
	ld hl,01946h		;625b   ; fila 10, columna 6
	ld de,062b1h		;625e   ; "SPECIAL BONUS FOR YOU"
	ld b,015h		;6261   ; 21 caracteres
	call escribe		;6263
	ld c,078h		;6266   ; dos segundos
	call espera_parpadeando		;6268
	ret			;626b

; ----------------------------------------------------------------------
; DATOS r_final_1: "CONGRATULATIONS !!"
;   0x626c..0x627e  (18 bytes)
DATA_r_final_1:
	defb 060h,061h,062h,063h,064h,065h,066h,067h,068h,069h,06ah,06bh,06ch,06dh,06eh,033h,06fh,06fh	; 626c  `abcdefghijklmn3oo

; ----------------------------------------------------------------------
; DATOS r_final_2: "YOU COMPLETED ALL ROUNDS"
;   0x627e..0x6296  (24 bytes)
DATA_r_final_2:
	defb 070h,071h,072h,033h,073h,071h,074h,075h,076h,077h,078h,077h,079h,033h,07ah,076h,076h,033h,07bh,071h,072h,07dh,079h,07eh	; 627e  pqr3sqtuvwxwy3zvv3{qr}y~

; ----------------------------------------------------------------------
; DATOS r_final_3: "YOU HAVE A SPLENDID TECHNIC"
;   0x6296..0x62b1  (27 bytes)
DATA_r_final_3:
	defb 070h,071h,072h,033h,07fh,07ah,080h,077h,033h,07ah,033h,07eh,075h,076h,077h,07dh,079h,081h,079h,033h,078h,077h,073h,07fh,07dh,081h,073h	; 6296  pqr3.z.w3z3~uvw}y.y3xws.}.s

; ----------------------------------------------------------------------
; DATOS r_final_4: "SPECIAL BONUS FOR YOU"
;   0x62b1..0x62c6  (21 bytes)
DATA_r_final_4:
	defb 07eh,075h,077h,073h,081h,07ah,076h,033h,082h,071h,07dh,072h,07eh,033h,083h,071h,07bh,033h,070h,071h,072h	; 62b1  ~uws.zv3.q}r~3.q{3pqr

; ======================================================================
; CODIGO 0x62c6..0x6426  (352 bytes)
; ======================================================================


espera_c:		; C cuadros
	xor a			;62c6
	ld (0f21dh),a		;62c7   ; cuadros que han pasado
espera_c_mas:
	ld a,(0f21dh)		;62ca   ; cuadros que han pasado
	cp c			;62cd
	jr c,espera_c_mas		;62ce
	ret			;62d0
espera_parpadeando:		; C cuadros, con "CONGRATULATIONS" entre rojo oscuro y rojo claro
	push hl			;62d1
	push de			;62d2
	push bc			;62d3
	call espera_un_cuadro		;62d4
	ld a,(0f2b7h)		;62d7   ; contador del parpadeo
	inc a			;62da
	ld (0f2b7h),a		;62db   ; contador del parpadeo
	and 002h		;62de   ; cada dos cuadros
	ld a,060h		;62e0   ; color 6
	jr z,pinta_color		;62e2
	ld a,090h		;62e4   ; color 9
pinta_color:
	ld hl,02300h		;62e6   ; los colores de los caracteres 0x60 a 0x6F
	ld bc,00080h		;62e9   ; 128 bytes
	call 00056h		;62ec   ; BIOS FILVRM - Fills VRAM with value
	pop bc			;62ef
	pop de			;62f0
	pop hl			;62f1
	dec c			;62f2
	jr nz,espera_parpadeando		;62f3
	ret			;62f5

; ----------------------------------------------------------------------
; ===== EL COCHE Y EL RAYO =====
; ----------------------------------------------------------------------
escena_final:		; El coche cruza la pantalla y un rayo cae en la torre
	call calla		;62f6
	ld c,03ch		;62f9   ; un segundo
	call espera_c		;62fb
	call esconde_sprites		;62fe
	call sube_sprites		;6301
	call pon_completed		;6304   ; "COMPLETED"
	ld c,078h		;6307   ; dos segundos
	call espera_c		;6309
	call sube_calle		;630c
	ld hl,08620h		;630f   ; los nueve dibujos de sprite de la escena
	ld de,038a0h		;6312   ; desde el 0x14
	ld bc,00120h		;6315   ; 288 bytes
	call 0005ch		;6318   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06489h		;631b   ; siete sprites
	ld de,0f180h		;631e   ; los 32 sprites en RAM
	ld bc,0001ch		;6321
	ldir		;6324
	ld b,0ffh		;6326   ; 255 cuadros
cuadro_de_la_escena:
	push bc			;6328
	ld c,b			;6329
	call mueve_escena		;632a
	call espera_un_cuadro		;632d
	call sube_sprites		;6330
	pop bc			;6333
	djnz cuadro_de_la_escena		;6334
	call esconde_sprites		;6336
	call sube_sprites		;6339
	jp final		;633c   ; al recuento
mueve_escena:
	call avanza_coche		;633f
	call fuego_del_coche		;6342
	call llamas		;6345
	ld a,(0f185h)		;6348   ; la X del coche
	cp 0b4h		;634b
	push af			;634d
	call nc,coche_parpadea		;634e   ; desde 180 parpadea
	pop af			;6351
	call z,cae_el_rayo		;6352   ; 180 justos: cae el rayo
	ld a,(0f185h)		;6355   ; X de la mitad de detras del coche
	cp 0c8h		;6358   ; 200: vuelve la noche
	call z,vuelve_la_noche		;635a
	cp 0d8h		;635d   ; 216: el coche ya no esta
	call z,esconde_coche		;635f
	ret			;6362
avanza_coche:		; Cuatro puntos por cuadro
	ld a,(0f181h)		;6363   ; X del fuego del coche
	cp 0ech		;6366   ; hasta el borde
	jr z,pon_x_del_coche		;6368
	add a,004h		;636a   ; cuatro puntos
pon_x_del_coche:
	ld (0f181h),a		;636c   ; X del fuego del coche
	add a,010h		;636f   ; la mitad de detras, 16 mas alla
	ld (0f185h),a		;6371   ; X de la mitad de detras del coche
	add a,010h		;6374   ; y la de delante
	ld (0f189h),a		;6376   ; X de la mitad de delante
	ret			;6379
fuego_del_coche:		; Dos dibujos y dos colores
	bit 0,c		;637a
	ld a,00ah		;637c   ; color 10
	jr nz,color_del_fuego		;637e
	ld a,009h		;6380   ; color 9
color_del_fuego:
	ld (0f183h),a		;6382   ; color del sprite 0
	ld a,c			;6385
	and 001h		;6386
	cp 001h		;6388   ; una vez de cada dos
	ret nz			;638a
	ld a,(0f182h)		;638b   ; dibujo del fuego
	cp 030h		;638e   ; el otro dibujo
	ld a,034h		;6390
	jr z,pon_fuego		;6392
	ld a,030h		;6394
pon_fuego:
	ld (0f182h),a		;6396   ; dibujo del fuego
	ret			;6399
llamas:		; Cuatro llamas en el suelo, tres dibujos cada una
	bit 0,c		;639a
	ld d,006h		;639c   ; color 6
	jr nz,pon_llamas		;639e
	ld d,009h		;63a0   ; o 9
pon_llamas:
	ld b,004h		;63a2
	ld hl,0f18ch		;63a4   ; sprite 3
una_llama:
	inc hl			;63a7
	inc hl			;63a8
	ld a,c			;63a9
	and 003h		;63aa   ; uno de cada cuatro
	cp 003h		;63ac   ; cada cuatro cuadros
	call z,dibujo_de_llama		;63ae
	inc hl			;63b1
	ld (hl),d			;63b2
	inc hl			;63b3
	djnz una_llama		;63b4
	ret			;63b6
dibujo_de_llama:
	ld a,(hl)			;63b7
	add a,004h		;63b8   ; el dibujo siguiente
	ld (hl),a			;63ba
	cp 030h		;63bb   ; del 0x24 al 0x2C
	ret c			;63bd   ; aun quedan
	ld (hl),024h		;63be
	ret			;63c0
coche_parpadea:
	ld a,c			;63c1
	and 00fh		;63c2   ; todos los colores
	ld (0f187h),a		;63c4   ; color de la mitad de detras
	ld (0f18bh),a		;63c7   ; color de la mitad de delante
	ret			;63ca
cae_el_rayo:
	ld a,085h		;63cb   ; el fuego y las llamas, a la calzada
	ld (0f180h),a		;63cd   ; los 32 sprites en RAM
	ld (0f18ch),a		;63d0   ; sprite 3
	ld (0f190h),a		;63d3   ; sprite 4
	ld (0f194h),a		;63d6   ; sprite 5
	ld (0f198h),a		;63d9   ; sprite 6
	call cielo_claro		;63dc   ; el cielo, claro
	call sonido_trueno		;63df   ; el trueno
	ret			;63e2
vuelve_la_noche:
	call cielo_de_noche		;63e3
	ret			;63e6
esconde_coche:
	ld a,0c2h		;63e7   ; por debajo de la pantalla
	ld (0f180h),a		;63e9   ; los 32 sprites en RAM
	ld (0f184h),a		;63ec   ; Y del sprite 1
	ld (0f188h),a		;63ef   ; sprite 2: el monopatin bajo los pies
	ret			;63f2
cielo_claro:		; Cambia los colores del cielo y del tejado de la torre en los dos tercios
	push bc			;63f3
	ld hl,06426h		;63f4   ; color 11 en las ocho lineas
	ld de,02100h		;63f7   ; el caracter 0x20, tercio de arriba
	ld bc,00008h		;63fa   ; 8 bytes
	call 0005ch		;63fd   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06426h		;6400   ; y de en medio
	ld de,02900h		;6403   ; VRAM: colores del caracter 0x20, tercio 2
	ld bc,00008h		;6406   ; 8 bytes
	call 0005ch		;6409   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0642eh		;640c   ; los del tejado de la torre, 0xCF y 0xD0
	ld de,02678h		;640f   ; VRAM: colores del caracter 0xCF, tercio 1
	ld bc,00010h		;6412   ; 16 bytes
	call 0005ch		;6415   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0642eh		;6418
	ld de,02e78h		;641b   ; VRAM: colores del caracter 0xCF, tercio 2
	ld bc,00010h		;641e   ; 16 bytes
	call 0005ch		;6421   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop bc			;6424
	ret			;6425

; ----------------------------------------------------------------------
; DATOS t_cielo_claro: Colores con el rayo: el cielo y el tejado de la torre
;   0x6426..0x643e  (24 bytes)
DATA_t_cielo_claro:
	defb 0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh	; 6426  ........
	defb 0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh	; 642e  ........
	defb 0ebh,0ebh,0ebh,0ebh,0ebh,0ebh,0ebh,0beh	; 6436  ........

; ======================================================================
; CODIGO 0x643e..0x6471  (51 bytes)
; ======================================================================


cielo_de_noche:		; Lo mismo, con los colores de la ronda 9
	push bc			;643e
	ld hl,06471h		;643f   ; desde t_cielo_noche
	ld de,02100h		;6442   ; VRAM: colores del caracter 0x20, tercio 1
	ld bc,00008h		;6445   ; 8 bytes
	call 0005ch		;6448   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06471h		;644b   ; desde t_cielo_noche
	ld de,02900h		;644e   ; VRAM: colores del caracter 0x20, tercio 2
	ld bc,00008h		;6451   ; 8 bytes
	call 0005ch		;6454   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06479h		;6457
	ld de,02678h		;645a   ; VRAM: colores del caracter 0xCF, tercio 1
	ld bc,00010h		;645d   ; 16 bytes
	call 0005ch		;6460   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06479h		;6463
	ld de,02e78h		;6466   ; VRAM: colores del caracter 0xCF, tercio 2
	ld bc,00010h		;6469   ; 16 bytes
	call 0005ch		;646c   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop bc			;646f
	ret			;6470

; ----------------------------------------------------------------------
; DATOS t_cielo_noche: Y los de siempre
;   0x6471..0x6489  (24 bytes)
DATA_t_cielo_noche:
	defb 000h,040h,000h,040h,000h,040h,000h,040h	; 6471  .@.@.@.@
	defb 00eh,04eh,00eh,04eh,00eh,04eh,00eh,0e0h	; 6479  .N.N.N..
	defb 0e0h,0e4h,0e0h,0e4h,0e0h,0e4h,0e0h,0e0h	; 6481  ........

; ----------------------------------------------------------------------
; DATOS t_escena: Los siete sprites de la escena: Y, X, dibujo y color
;   0x6489..0x64a5  (28 bytes)
DATA_t_escena:
	defb 0c2h,0f0h,030h,00ah	; 6489
	defb 085h,000h,014h,004h	; 648d
	defb 085h,010h,018h,004h	; 6491
	defb 0c2h,0c0h,024h,006h	; 6495
	defb 0c2h,0d0h,028h,006h	; 6499
	defb 0c2h,0e0h,02ch,006h	; 649d
	defb 0c2h,0f0h,024h,006h	; 64a1

; ======================================================================
; CODIGO 0x64a5..0x64b8  (19 bytes)
; ======================================================================


sonido_trueno:		; Tres voces
	ld a,000h		;64a5   ; desde la voz A
	ld c,003h		;64a7   ; tres voces
	ld hl,064b8h		;64a9   ; desde s_trueno
	ld de,064beh		;64ac
	ld ix,064c4h		;64af
	call empieza_pieza		;64b3
	ei			;64b6
	ret			;64b7

; ----------------------------------------------------------------------
; DATOS s_trueno: El trueno: las listas de las tres voces y sus trozos
;   0x64b8..0x6503  (75 bytes)
DATA_s_trueno:
	defb 000h,000h,0cah,064h,0ffh,0ffh	; 64b8
	defb 000h,000h,0ddh,064h,0ffh,0ffh	; 64be
	defb 000h,000h,0f0h,064h,0ffh,0ffh	; 64c4
	defb 083h,006h,086h,000h,008h,001h,001h,088h,000h,000h,089h,001h,0ffh,0ffh,08bh,001h,00ch,050h,080h	; 64ca  .................P.
	defb 083h,006h,086h,000h,008h,001h,001h,088h,003h,000h,089h,001h,0ffh,0ffh,08bh,001h,00ch,050h,080h	; 64dd  .................P.
	defb 083h,006h,086h,000h,008h,001h,001h,088h,006h,000h,089h,002h,0ffh,0ffh,08bh,001h,00ch,050h,080h	; 64f0  .................P.

; ======================================================================
; CODIGO 0x6503..0x6521  (30 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== SONIDO =====
; Tres voces de 32 bytes en 0xF001, 0xF021 y 0xF041. Cada pieza es una lista de trozos (0000 y la direccion; FFFF acaba; 8080 y otra direccion, sigue alli). En un trozo, un byte menor de 0x80 es una nota: bits 0-3 cual de las 12, bit 5 con ruido,
; bit 6 sin duracion detras (usa la de la orden 8A). De 0x80 en adelante son ordenes (0x6EA5).
; ----------------------------------------------------------------------
volumen_normal:		; Las voces arrancan con volumen 15
	ld a,00fh		;6503
	ld (0f25eh),a		;6505   ; volumen con que arrancan las voces
	ret			;6508
volumen_cero:		; Y aqui con 0: la demostracion es muda
	xor a			;6509
	ld (0f25eh),a		;650a   ; volumen con que arrancan las voces
	ret			;650d
musica_final:		; Tres voces
	ld a,000h		;650e   ; desde la voz A
	ld c,003h		;6510   ; tres voces
	ld hl,06521h		;6512   ; desde s_final
	ld de,06533h		;6515
	ld ix,06545h		;6518
	call empieza_pieza		;651c
	ei			;651f
	ret			;6520

; ----------------------------------------------------------------------
; DATOS s_final: La musica del final, tres voces
;   0x6521..0x66a8  (391 bytes)
DATA_s_final:
	defb 000h,000h,057h,065h,000h,000h,062h,065h,000h,000h,062h,065h,000h,000h,0abh,065h,0ffh,0ffh	; 6521  ..We..be..be...e..
	defb 000h,000h,0cah,065h,000h,000h,0d5h,065h,000h,000h,0d5h,065h,000h,000h,01eh,066h,0ffh,0ffh	; 6533  ...e...e...e...f..
	defb 000h,000h,039h,066h,000h,000h,044h,066h,000h,000h,044h,066h,000h,000h,08dh,066h,0ffh,0ffh	; 6545  ..9f..Df..Df...f..
	defb 083h,005h,086h,000h,005h,001h,001h,088h,000h,000h,080h,001h,012h,001h,012h,003h	; 6557  ................
	defb 012h,003h,009h,005h,012h,005h,012h,005h,009h,003h,012h,003h,012h,001h,012h,001h	; 6567  ................
	defb 012h,003h,012h,003h,009h,005h,012h,005h,012h,005h,009h,003h,012h,001h,012h,003h	; 6577  ................
	defb 012h,003h,012h,005h,012h,005h,009h,006h,012h,006h,012h,006h,009h,005h,012h,005h	; 6587  ................
	defb 012h,003h,012h,003h,012h,005h,012h,005h,009h,006h,012h,006h,012h,006h,009h,005h	; 6597  ................
	defb 012h,003h,012h,080h,001h,009h,003h,009h,001h,009h,085h,00ch,009h,084h,001h,009h	; 65a7  ................
	defb 003h,009h,001h,009h,085h,00ch,009h,084h,001h,009h,003h,009h,001h,009h,003h,009h	; 65b7  ................
	defb 001h,024h,080h,083h,005h,086h,000h,005h,001h,001h,088h,000h,000h,080h,005h,012h	; 65c7  .$..............
	defb 005h,012h,006h,012h,006h,009h,008h,012h,008h,012h,008h,009h,006h,012h,006h,012h	; 65d7  ................
	defb 005h,012h,005h,012h,006h,012h,006h,009h,008h,012h,008h,012h,008h,009h,006h,012h	; 65e7  ................
	defb 005h,012h,006h,012h,006h,012h,008h,012h,008h,009h,00ah,012h,00ah,012h,00ah,009h	; 65f7  ................
	defb 008h,012h,008h,012h,006h,012h,006h,012h,008h,012h,008h,009h,00ah,012h,00ah,012h	; 6607  ................
	defb 00ah,009h,008h,012h,006h,012h,080h,005h,009h,006h,009h,005h,009h,003h,009h,005h	; 6617  ................
	defb 009h,006h,009h,005h,009h,003h,009h,005h,009h,006h,009h,005h,009h,006h,009h,005h	; 6627  ................
	defb 024h,080h,083h,004h,086h,000h,003h,001h,001h,088h,000h,000h,080h,005h,012h,005h	; 6637  $...............
	defb 012h,003h,012h,003h,009h,001h,012h,001h,012h,001h,009h,003h,012h,003h,012h,005h	; 6647  ................
	defb 012h,005h,012h,003h,012h,003h,009h,001h,012h,001h,012h,001h,009h,003h,012h,001h	; 6657  ................
	defb 012h,006h,012h,006h,012h,005h,012h,005h,009h,003h,012h,003h,012h,003h,009h,005h	; 6667  ................
	defb 012h,006h,012h,006h,012h,006h,012h,005h,012h,005h,009h,003h,012h,003h,012h,003h	; 6677  ................
	defb 009h,005h,012h,003h,012h,080h,005h,009h,006h,009h,005h,009h,003h,009h,005h,009h	; 6687  ................
	defb 006h,009h,005h,009h,003h,009h,005h,009h,006h,009h,005h,009h,003h,009h,001h,024h	; 6697  ...............$
	defb 080h	; 66a7

; ======================================================================
; CODIGO 0x66a8..0x66b7  (15 bytes)
; ======================================================================


musica_corazones:		; Dos voces
	ld a,000h		;66a8   ; desde la voz A
	ld c,002h		;66aa   ; dos voces
	ld hl,066b7h		;66ac   ; desde s_corazones
	ld de,066bdh		;66af
	call empieza_pieza		;66b2
	ei			;66b5
	ret			;66b6

; ----------------------------------------------------------------------
; DATOS s_corazones: La de los corazones, dos voces
;   0x66b7..0x670f  (88 bytes)
DATA_s_corazones:
	defb 000h,000h,0c3h,066h,0ffh,0ffh	; 66b7
	defb 000h,000h,0e9h,066h,0ffh,0ffh	; 66bd
	defb 083h,005h,086h,000h,007h,001h,001h,088h,000h,000h,08ah,008h,000h,000h,001h,008h	; 66c3  ................
	defb 00ah,00ah,00ah,00ch,00ah,084h,003h,014h,008h,014h,003h,009h,001h,00ah,085h,00ch	; 66d3  ................
	defb 00ah,00ah,00ah,008h,028h,080h,083h,004h,086h,000h,007h,001h,001h,088h,000h,000h	; 66e3  ....(...........
	defb 08ah,008h,000h,008h,00ah,00ah,00ah,00ch,00ah,084h,003h,014h,008h,014h,003h,005h	; 66f3  ................
	defb 000h,003h,001h,00ah,085h,00ch,00ah,00ah,00ah,008h,028h,080h	; 6703  ..........(.

; ======================================================================
; CODIGO 0x670f..0x6716  (7 bytes)
; ======================================================================


sonido_rayo_nube:
	ld hl,06716h		;670f   ; desde s_rayo
	call voz_c_si_puede		;6712
	ret			;6715

; ----------------------------------------------------------------------
; DATOS s_rayo: El rayo de la nube
;   0x6716..0x672c  (22 bytes)
DATA_s_rayo:
	defb 000h,000h,01ch,067h,0ffh,0ffh	; 6716
	defb 083h,007h,086h,000h,003h,001h,001h,089h,003h,004h,000h,08bh,001h,00ch,014h,080h	; 671c  ................

; ======================================================================
; CODIGO 0x672c..0x673b  (15 bytes)
; ======================================================================


sonido_recuento:
	ld a,000h		;672c   ; desde la voz A
	ld c,002h		;672e   ; dos voces
	ld hl,0673bh		;6730   ; desde s_recuento
	ld de,06745h		;6733
	call empieza_pieza		;6736
	ei			;6739
	ret			;673a

; ----------------------------------------------------------------------
; DATOS s_recuento: El pitido de cada punto de TIME, dos voces
;   0x673b..0x6763  (40 bytes)
DATA_s_recuento:
	defb 000h,000h,04fh,067h,000h,000h,057h,067h,0ffh,0ffh	; 673b  ..Og..Wg..
	defb 000h,000h,04fh,067h,000h,000h,05dh,067h,0ffh,0ffh	; 6745  ..Og..]g..
	defb 083h,005h,086h,000h,002h,000h,001h,080h	; 674f  ........
	defb 088h,000h,000h,001h,00ah,080h,088h,003h	; 6757  ........
	defb 000h,001h,00ah,080h	; 675f

; ======================================================================
; CODIGO 0x6763..0x676f  (12 bytes)
; ======================================================================


sonido_objeto:
	ld a,001h		;6763
	ld (0f2b3h),a		;6765   ; los sonidos menores no la cortan
	ld hl,0676fh		;6768   ; desde s_objeto
	call voz_c		;676b
	ret			;676e

; ----------------------------------------------------------------------
; DATOS s_objeto: Coger un objeto
;   0x676f..0x678a  (27 bytes)
DATA_s_objeto:
	defb 000h,000h,075h,067h,0ffh,0ffh	; 676f
	defb 083h,006h,086h,000h,006h,001h,001h,08ah,00ah,000h,089h,003h,0f8h,0ffh,08bh,001h,041h,043h,045h,046h,080h	; 6775  ................ACEF.

; ======================================================================
; CODIGO 0x678a..0x6791  (7 bytes)
; ======================================================================


sonido_bola:
	ld hl,06791h		;678a   ; desde s_bola
	call voz_c_si_puede		;678d
	ret			;6790

; ----------------------------------------------------------------------
; DATOS s_bola: Tirar una bola
;   0x6791..0x67a7  (22 bytes)
DATA_s_bola:
	defb 000h,000h,097h,067h,0ffh,0ffh	; 6791
	defb 086h,000h,001h,00ah,006h,089h,001h,008h,000h,08bh,001h,083h,008h,02ch,00ah,080h	; 6797  .............,..

; ======================================================================
; CODIGO 0x67a7..0x67ae  (7 bytes)
; ======================================================================


sonido_ventana:
	ld hl,067aeh		;67a7   ; desde s_ventana
	call voz_c_si_puede		;67aa
	ret			;67ad

; ----------------------------------------------------------------------
; DATOS s_ventana: Abrir una ventana vacia
;   0x67ae..0x67c4  (22 bytes)
DATA_s_ventana:
	defb 000h,000h,0b4h,067h,0ffh,0ffh	; 67ae
	defb 086h,000h,006h,001h,001h,089h,005h,0f0h,0ffh,08bh,001h,083h,005h,001h,028h,080h	; 67b4  ..............(.

; ======================================================================
; CODIGO 0x67c4..0x67d0  (12 bytes)
; ======================================================================


musica_encontrado:
	ld a,001h		;67c4
	ld (0f2b3h),a		;67c6   ; los sonidos menores no la cortan
	ld hl,067d0h		;67c9   ; desde s_encontrado
	call voz_c		;67cc
	ret			;67cf

; ----------------------------------------------------------------------
; DATOS s_encontrado: Abrir una ventana con alguien
;   0x67d0..0x67ff  (47 bytes)
DATA_s_encontrado:
	defb 000h,000h,0e6h,067h,000h,000h,0f1h,067h,000h,000h,0f1h,067h,000h,000h,0f8h,067h,000h,000h,0f8h,067h,0ffh,0ffh	; 67d0  ...g...g...g...g...g..
	defb 086h,000h,005h,001h,001h,083h,005h,08ah,005h,000h,080h	; 67e6  ...........
	defb 046h,04ah,084h,041h,085h,04ah,080h	; 67f1
	defb 048h,04ch,084h,043h,085h,04ch,080h	; 67f8

; ======================================================================
; CODIGO 0x67ff..0x6812  (19 bytes)
; ======================================================================


musica_record:		; Tres voces
	ld a,000h		;67ff   ; desde la voz A
	ld c,003h		;6801   ; tres voces
	ld hl,06812h		;6803   ; desde s_record
	ld de,0681ch		;6806
	ld ix,06826h		;6809
	call empieza_pieza		;680d
	ei			;6810
	ret			;6811

; ----------------------------------------------------------------------
; DATOS s_record: El record, tres voces
;   0x6812..0x6873  (97 bytes)
DATA_s_record:
	defb 000h,000h,030h,068h,000h,000h,039h,068h,0ffh,0ffh	; 6812  ..0h..9h..
	defb 000h,000h,030h,068h,000h,000h,052h,068h,0ffh,0ffh	; 681c  ..0h..Rh..
	defb 000h,000h,030h,068h,000h,000h,065h,068h,0ffh,0ffh	; 6826  ..0h..eh..
	defb 086h,000h,005h,001h,001h,088h,000h,000h,080h,083h,005h,005h,00eh,005h,007h,005h	; 6830  ................
	defb 007h,005h,00eh,086h,000h,008h,001h,001h,006h,00eh,008h,01ch,00ch,01ch,084h,001h	; 6840  ................
	defb 038h,080h,083h,005h,001h,00eh,001h,007h,001h,007h,001h,00eh,003h,00eh,005h,01ch	; 6850  8...............
	defb 006h,01ch,005h,038h,080h,083h,004h,086h,000h,00ch,001h,001h,005h,054h,003h,01ch	; 6860  ...8.........T..
	defb 001h,038h,080h	; 6870

; ======================================================================
; CODIGO 0x6873..0x687a  (7 bytes)
; ======================================================================


sonido_golpe:
	ld hl,0687ah		;6873   ; desde s_golpe
	call voz_c		;6876
	ret			;6879

; ----------------------------------------------------------------------
; DATOS s_golpe: El golpe de cada bote
;   0x687a..0x6892  (24 bytes)
DATA_s_golpe:
	defb 000h,000h,080h,068h,0ffh,0ffh	; 687a
	defb 086h,000h,005h,008h,001h,083h,002h,00ah,001h,009h,001h,008h,001h,007h,001h,006h,03ch,080h	; 6880  ................<.

; ======================================================================
; CODIGO 0x6892..0x68a1  (15 bytes)
; ======================================================================


sonido_muerte:		; Dos voces
	ld a,000h		;6892   ; desde la voz A
	ld c,002h		;6894   ; dos voces
	ld hl,068a1h		;6896   ; desde s_muerte
	ld de,068abh		;6899
	call empieza_pieza		;689c
	ei			;689f
	ret			;68a0

; ----------------------------------------------------------------------
; DATOS s_muerte: Morir, dos voces
;   0x68a1..0x68d2  (49 bytes)
DATA_s_muerte:
	defb 000h,000h,0b9h,068h,000h,000h,0ceh,068h,0ffh,0ffh	; 68a1  ...h...h..
	defb 000h,000h,0b9h,068h,000h,000h,0cah,068h,000h,000h,0ceh,068h,0ffh,0ffh	; 68ab  ...h...h...h..
	defb 083h,005h,086h,000h,007h,001h,00ah,089h,005h,0fch,0ffh,088h,000h,000h,08bh,001h	; 68b9  ................
	defb 080h,088h,003h,000h,080h,001h,0ffh,0ffh,080h	; 68c9  .........

; ======================================================================
; CODIGO 0x68d2..0x68d9  (7 bytes)
; ======================================================================


sonido_pisado:
	ld hl,068d9h		;68d2   ; desde s_pisado
	call voz_c_si_calla		;68d5
	ret			;68d8

; ----------------------------------------------------------------------
; DATOS s_pisado: Pisar a un enemigo
;   0x68d9..0x68f5  (28 bytes)
DATA_s_pisado:
	defb 000h,000h,0dfh,068h,0ffh,0ffh	; 68d9
	defb 086h,000h,006h,001h,001h,083h,003h,008h,002h,006h,002h,08ah,001h,000h,004h,002h,084h,04ch,04bh,049h,048h,080h	; 68df  .................LKIH.

; ======================================================================
; CODIGO 0x68f5..0x6946  (81 bytes)
; ======================================================================


voz_c_si_puede:		; Salvo que suene un objeto o un encuentro
	ld a,(0f2b3h)		;68f5   ; 1: no se corta lo que suena por la voz C
	or a			;68f8
	ret nz			;68f9   ; suena algo que no se corta
	jr voz_c		;68fa
sonido_salto:
	ld hl,06b24h		;68fc   ; desde s_salto
voz_c_si_calla:		; Solo si la voz C esta callada
	ld a,(0f041h)		;68ff   ; estado de la voz C
	and 080h		;6902   ; el bit 7: callada
	ret z			;6904   ; suena algo
voz_c:		; HL = la pieza
	di			;6905
	call limpia_voz_c		;6906
	ld (0f042h),hl		;6909   ; la lista de la voz C
	ld a,020h		;690c   ; bit 5: empezar
	ld (0f041h),a		;690e   ; estado de la voz C
	ei			;6911
	ret			;6912
musica_del_juego:		; Dos voces, sin fin
	ld a,000h		;6913   ; desde la voz A
	ld c,002h		;6915   ; dos voces
	ld hl,06981h		;6917   ; desde s_juego
	ld de,069f9h		;691a
	ld ix,00000h		;691d
	call empieza_pieza		;6921
	ei			;6924
	ret			;6925
musica_vida_extra:		; Guarda la musica que suena, que vuelve cuando acaba la suya
	di			;6926
	ld hl,0f000h		;6927   ; 1: hay que tocar el mezclador
	ld de,0f080h		;692a   ; la copia
	ld bc,00080h		;692d   ; las tres voces enteras
	ldir		;6930
	ld a,001h		;6932
	ld (0f291h),a		;6934   ; hay musica guardada
	ld a,000h		;6937   ; desde la voz A
	ld c,002h		;6939   ; dos voces
	ld hl,06946h		;693b   ; desde s_vida
	ld de,06950h		;693e
	call empieza_pieza		;6941
	ei			;6944
	ret			;6945

; ----------------------------------------------------------------------
; DATOS s_vida: La vida extra, dos voces
;   0x6946..0x6981  (59 bytes)
DATA_s_vida:
	defb 000h,000h,05ah,069h,000h,000h,06dh,069h,0ffh,0ffh	; 6946  ..Zi..mi..
	defb 000h,000h,062h,069h,000h,000h,06dh,069h,0ffh,0ffh	; 6950  ..bi..mi..
	defb 086h,000h,008h,005h,00ah,083h,005h,080h	; 695a  ........
	defb 086h,000h,008h,005h,00ah,083h,005h,088h,002h,000h,080h	; 6962  ...........
	defb 008h,006h,00ah,006h,00ch,006h,084h,001h,006h,003h,006h,000h,006h,00ch,006h,000h,006h,008h,014h,080h	; 696d  ....................

; ----------------------------------------------------------------------
; DATOS s_juego: La musica del juego, dos voces; al acabar (8080) vuelve al
;   segundo trozo
;   0x6981..0x6b24  (419 bytes)
DATA_s_juego:
	defb 000h,000h,071h,06ah	; 6981
	defb 000h,000h,07dh,06ah	; 6985
	defb 000h,000h,07dh,06ah	; 6989
	defb 000h,000h,089h,06ah	; 698d
	defb 000h,000h,097h,06ah	; 6991
	defb 000h,000h,0a2h,06ah	; 6995
	defb 000h,000h,0adh,06ah	; 6999
	defb 000h,000h,0a2h,06ah	; 699d
	defb 000h,000h,0adh,06ah	; 69a1
	defb 000h,000h,0b6h,06ah	; 69a5
	defb 000h,000h,0b6h,06ah	; 69a9
	defb 000h,000h,0a2h,06ah	; 69ad
	defb 000h,000h,0adh,06ah	; 69b1
	defb 000h,000h,0a2h,06ah	; 69b5
	defb 000h,000h,0adh,06ah	; 69b9
	defb 000h,000h,0a2h,06ah	; 69bd
	defb 000h,000h,0adh,06ah	; 69c1
	defb 000h,000h,0a2h,06ah	; 69c5
	defb 000h,000h,0adh,06ah	; 69c9
	defb 000h,000h,0a2h,06ah	; 69cd
	defb 000h,000h,0adh,06ah	; 69d1
	defb 000h,000h,0b6h,06ah	; 69d5
	defb 000h,000h,0b6h,06ah	; 69d9
	defb 000h,000h,0a2h,06ah	; 69dd
	defb 000h,000h,0adh,06ah	; 69e1
	defb 000h,000h,0a2h,06ah	; 69e5
	defb 000h,000h,0adh,06ah	; 69e9
	defb 000h,000h,0a2h,06ah	; 69ed
	defb 000h,000h,0adh,06ah	; 69f1
	defb 080h,080h,085h,069h	; 69f5
	defb 000h,000h,0c1h,06ah	; 69f9
	defb 000h,000h,0cdh,06ah	; 69fd
	defb 000h,000h,0cdh,06ah	; 6a01
	defb 000h,000h,0d3h,06ah	; 6a05
	defb 000h,000h,0dch,06ah	; 6a09
	defb 000h,000h,0e7h,06ah	; 6a0d
	defb 000h,000h,0e7h,06ah	; 6a11
	defb 000h,000h,0e7h,06ah	; 6a15
	defb 000h,000h,0e7h,06ah	; 6a19
	defb 000h,000h,0f2h,06ah	; 6a1d
	defb 000h,000h,0f2h,06ah	; 6a21
	defb 000h,000h,0e7h,06ah	; 6a25
	defb 000h,000h,0e7h,06ah	; 6a29
	defb 000h,000h,000h,06bh	; 6a2d
	defb 000h,000h,00dh,06bh	; 6a31
	defb 000h,000h,0e7h,06ah	; 6a35
	defb 000h,000h,019h,06bh	; 6a39
	defb 000h,000h,0e7h,06ah	; 6a3d
	defb 000h,000h,0e7h,06ah	; 6a41
	defb 000h,000h,0e7h,06ah	; 6a45
	defb 000h,000h,0e7h,06ah	; 6a49
	defb 000h,000h,0f2h,06ah	; 6a4d
	defb 000h,000h,0f2h,06ah	; 6a51
	defb 000h,000h,0e7h,06ah	; 6a55
	defb 000h,000h,0e7h,06ah	; 6a59
	defb 000h,000h,000h,06bh	; 6a5d
	defb 000h,000h,00dh,06bh	; 6a61
	defb 000h,000h,0e7h,06ah	; 6a65
	defb 000h,000h,019h,06bh	; 6a69
	defb 080h,080h,0fdh,069h	; 6a6d
	defb 08ah,00ah,000h,086h	; 6a71
	defb 000h,003h,006h,004h	; 6a75
	defb 088h,000h,000h,080h	; 6a79
	defb 083h,005h,041h,041h	; 6a7d
	defb 041h,041h,041h,085h	; 6a81
	defb 04ah,048h,04ah,080h	; 6a85
	defb 083h,005h,041h,085h	; 6a89
	defb 04ah,048h,04ah,084h	; 6a8d
	defb 041h,085h,04ah,048h	; 6a91
	defb 04ah,080h,083h,004h	; 6a95
	defb 040h,048h,048h,048h	; 6a99
	defb 048h,048h,048h,048h	; 6a9d
	defb 080h,083h,004h,048h	; 6aa1
	defb 048h,048h,048h,048h	; 6aa5
	defb 048h,046h,045h,080h	; 6aa9
	defb 083h,004h,046h,045h	; 6aad
	defb 041h,041h,000h,028h	; 6ab1
	defb 080h,083h,004h,046h	; 6ab5
	defb 046h,045h,043h,045h	; 6ab9
	defb 043h,000h,014h,080h	; 6abd
	defb 08ah,00ah,000h,086h	; 6ac1
	defb 000h,002h,004h,002h	; 6ac5
	defb 088h,000h,000h,080h	; 6ac9
	defb 083h,003h,061h,000h	; 6acd
	defb 046h,080h,083h,003h	; 6ad1
	defb 061h,000h,01eh,061h	; 6ad5
	defb 000h,01eh,080h,083h	; 6ad9
	defb 002h,040h,068h,068h	; 6add
	defb 068h,068h,068h,068h	; 6ae1
	defb 068h,080h,083h,003h	; 6ae5
	defb 061h,041h,045h,045h	; 6ae9
	defb 068h,048h,045h,048h	; 6aed
	defb 080h,083h,003h,066h	; 6af1
	defb 046h,04ah,04ah,084h	; 6af5
	defb 061h,041h,085h,04ah	; 6af9
	defb 084h,041h,080h,083h	; 6afd
	defb 002h,068h,048h,04ch	; 6b01
	defb 04ch,084h,063h,043h	; 6b05
	defb 085h,04ch,048h,080h	; 6b09
	defb 083h,002h,066h,046h	; 6b0d
	defb 04ah,04ah,084h,061h	; 6b11
	defb 041h,043h,041h,080h	; 6b15
	defb 083h,003h,061h,041h	; 6b19
	defb 041h,041h,061h,041h	; 6b1d
	defb 041h,041h,080h	; 6b21

; ----------------------------------------------------------------------
; DATOS s_salto: El salto
;   0x6b24..0x6b3c  (24 bytes)
DATA_s_salto:
	defb 000h,000h,02ah,06bh,0ffh,0ffh	; 6b24
	defb 083h,005h,086h,000h,014h,001h,001h,08ah,002h,000h,041h,043h,045h,046h,048h,04ah,04ch,080h	; 6b2a  ..........ACEFHJL.

; ======================================================================
; CODIGO 0x6b3c..0x6b9f  (99 bytes)
; ======================================================================


calla_todo_sin_uso:		; Nadie llama aqui
	call limpia_psg		;6b3c
	call calla_voces		;6b3f
	ret			;6b42
calla_voces:		; Las tres voces como al principio
	call limpia_voz_a		;6b43
	call limpia_voz_b		;6b46
	call limpia_voz_c		;6b49
	xor a			;6b4c
	ld (0f291h),a		;6b4d   ; 1: suena la vida extra y hay musica guardada
	ret			;6b50
limpia_voz_a:
	push hl			;6b51
	push de			;6b52
	push bc			;6b53
	push af			;6b54
	ld hl,06b9fh		;6b55   ; los 32 bytes de una voz callada
	ld de,0f001h		;6b58   ; estado de la voz A
	ld bc,00020h		;6b5b
	ldir		;6b5e
	ld a,(0f25eh)		;6b60   ; volumen, 15 o 0
	ld (0f008h),a		;6b63   ; volumen de la voz A
	pop af			;6b66
	pop bc			;6b67
	pop de			;6b68
	pop hl			;6b69
	ret			;6b6a
limpia_voz_b:
	push hl			;6b6b
	push de			;6b6c
	push bc			;6b6d
	push af			;6b6e
	ld hl,06b9fh		;6b6f   ; desde t_voz
	ld de,0f021h		;6b72   ; estado de la voz B
	ld bc,00020h		;6b75
	ldir		;6b78
	ld a,(0f25eh)		;6b7a   ; volumen con que arrancan las voces
	ld (0f028h),a		;6b7d   ; volumen de la voz B
	pop af			;6b80
	pop bc			;6b81
	pop de			;6b82
	pop hl			;6b83
	ret			;6b84
limpia_voz_c:
	push hl			;6b85
	push de			;6b86
	push bc			;6b87
	push af			;6b88
	ld hl,06b9fh		;6b89   ; desde t_voz
	ld de,0f041h		;6b8c   ; estado de la voz C
	ld bc,00020h		;6b8f
	ldir		;6b92
	ld a,(0f25eh)		;6b94   ; volumen con que arrancan las voces
	ld (0f048h),a		;6b97   ; volumen de la voz C
	pop af			;6b9a
	pop bc			;6b9b
	pop de			;6b9c
	pop hl			;6b9d
	ret			;6b9e

; ----------------------------------------------------------------------
; DATOS t_voz: Una voz callada: 32 bytes
;   0x6b9f..0x6bbf  (32 bytes)
DATA_t_voz:
	defb 080h,000h,000h,000h,000h,000h,000h,00fh,0bdh,06fh,000h,000h,000h,000h,000h,000h	; 6b9f  .........o......
	defb 002h,001h,001h,000h,000h,000h,000h,000h,003h,000h,001h,004h,000h,000h,000h,000h	; 6baf  ................

; ======================================================================
; CODIGO 0x6bbf..0x6bd0  (17 bytes)
; ======================================================================


limpia_psg:		; Los 15 primeros registros
	ld hl,06bd0h		;6bbf   ; desde t_psg
	ld c,000h		;6bc2
	ld b,00fh		;6bc4   ; quince; la lista solo tiene catorce y el ultimo sale del codigo de detras
otro_registro:
	ld e,(hl)			;6bc6
	ld a,c			;6bc7
	call 00093h		;6bc8   ; BIOS WRTPSG - Writes data to PSG-register
	inc c			;6bcb
	inc hl			;6bcc
	djnz otro_registro		;6bcd
	ret			;6bcf

; ----------------------------------------------------------------------
; DATOS t_psg: Los registros 0 a 13 del PSG al arrancar
;   0x6bd0..0x6bde  (14 bytes)
DATA_t_psg:
	defb 080h,000h,000h,000h,000h,000h,00fh,0bfh,000h,000h,000h,000h,000h,000h	; 6bd0  ..............

; ======================================================================
; CODIGO 0x6bde..0x6ea5  (711 bytes)
; ======================================================================


empieza_pieza:		; A desde que voz, C cuantas; HL, DE e IX sus listas
	di			;6bde
	cp 001h		;6bdf   ; 0 voz A, 1 voz B, 2 voz C
	jr c,pieza_voz_a		;6be1
	jr z,pieza_voz_b		;6be3
	jr pieza_voz_c		;6be5
pieza_voz_a:
	call limpia_voz_a		;6be7
	ld (0f002h),hl		;6bea   ; su lista
	ld a,020h		;6bed   ; empezar
	ld (0f001h),a		;6bef   ; estado de la voz A
	dec c			;6bf2
	ret z			;6bf3   ; solo una
pieza_voz_b:
	call limpia_voz_b		;6bf4
	ld (0f022h),de		;6bf7   ; su lista
	ld a,020h		;6bfb   ; empezar
	ld (0f021h),a		;6bfd   ; estado de la voz B
	dec c			;6c00
	ret z			;6c01   ; no hay tercera
pieza_voz_c:
	call limpia_voz_c		;6c02
	ld (0f042h),ix		;6c05   ; su lista
	ld a,020h		;6c09   ; empezar
	ld (0f041h),a		;6c0b   ; estado de la voz C
	ret			;6c0e
toca:		; Cada cuadro: las tres voces y al PSG
	di			;6c0f
	xor a			;6c10
	ld (0f000h),a		;6c11   ; 1: hay que tocar el mezclador
	ld a,001h		;6c14   ; si nadie lo cambia, ya no suena nada
	ld (0f292h),a		;6c16   ; 1: no suena nada
	ld a,(0f2ach)		;6c19   ; 1: sonido parado
	or a			;6c1c
	jr nz,toca_y_repone		;6c1d   ; en pausa
	ld ix,0f001h		;6c1f   ; voz A
	call toca_voz		;6c23
	ld ix,0f021h		;6c26   ; voz B
	call toca_voz		;6c2a
	ld ix,0f041h		;6c2d   ; voz C
	call toca_voz		;6c31
	bit 7,(ix+000h)		;6c34
	jr z,toca_y_repone		;6c38   ; la voz C sigue
	xor a			;6c3a
	ld (0f2b3h),a		;6c3b   ; los sonidos menores ya pueden
toca_y_repone:
	call escribe_psg		;6c3e
	ld a,(0f292h)		;6c41   ; 1: no suena nada
	or a			;6c44
	ret z			;6c45   ; algo suena
	ld a,(0f291h)		;6c46   ; 1: suena la vida extra y hay musica guardada
	or a			;6c49
	ret z			;6c4a   ; no hay musica guardada
	xor a			;6c4b
	ld (0f291h),a		;6c4c   ; 1: suena la vida extra y hay musica guardada
	di			;6c4f
	ld hl,0f080h		;6c50   ; la que sonaba antes de la vida extra
	ld de,0f000h		;6c53   ; 1: hay que tocar el mezclador
	ld bc,00080h		;6c56
	ldir		;6c59
	ret			;6c5b
escribe_psg:
	ld a,(0f00fh)		;6c5c   ; volumen de A, registro 8
	ld e,a			;6c5f
	ld a,008h		;6c60   ; registro 8
	call 00093h		;6c62   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0f02fh)		;6c65   ; volumen de B
	ld e,a			;6c68
	ld a,009h		;6c69   ; registro 9
	call 00093h		;6c6b   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0f04fh)		;6c6e   ; volumen de C
	ld e,a			;6c71
	ld a,00ah		;6c72   ; registro 10
	call 00093h		;6c74   ; BIOS WRTPSG - Writes data to PSG-register
	ld hl,(0f00dh)		;6c77   ; los tres tonos
	ld a,000h		;6c7a   ; registros 0 y 1
	call escribe_tono		;6c7c
	ld hl,(0f02dh)		;6c7f   ; periodo de la voz B
	ld a,002h		;6c82   ; registros 2 y 3
	call escribe_tono		;6c84
	ld hl,(0f04dh)		;6c87   ; periodo de la voz C
	ld a,004h		;6c8a   ; registros 4 y 5
	call escribe_tono		;6c8c
	ld a,(0f000h)		;6c8f   ; 1: hay que tocar el mezclador
	or a			;6c92
	ret z			;6c93   ; el mezclador, solo si ha cambiado
	ld a,(0f05bh)		;6c94   ; bit 0 tono y bit 3 ruido, al reves que en el PSG
	cpl			;6c97   ; en el PSG, 0 es encendido
	and 009h		;6c98   ; los de la voz C
	rlca			;6c9a
	rlca			;6c9b
	ld e,a			;6c9c
	ld a,(0f03bh)		;6c9d   ; tono y ruido de la voz B
	cpl			;6ca0
	and 009h		;6ca1   ; los de B
	rlca			;6ca3
	or e			;6ca4
	ld e,a			;6ca5
	ld a,(0f01bh)		;6ca6   ; tono y ruido de la voz A
	cpl			;6ca9
	and 009h		;6caa   ; y los de A
	or e			;6cac
	or 080h		;6cad   ; el puerto B, de salida
	ld e,a			;6caf
	ld a,007h		;6cb0   ; registro 7
	call 00093h		;6cb2   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;6cb5
escribe_tono:		; Registro A y el siguiente
	ld e,l			;6cb6
	call 00093h		;6cb7   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,h			;6cba
	inc a			;6cbb
	call 00093h		;6cbc   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;6cbf
toca_voz:		; IX = la voz
	ld b,(ix+000h)		;6cc0   ; estado: 7 callada, 6 acaba, 5 empieza, 4 ruido, 3 desliza, 0 nota nueva
	bit 7,b		;6cc3   ; callada?
	ret nz			;6cc5   ; callada
	xor a			;6cc6
	ld (0f292h),a		;6cc7   ; algo suena
	bit 6,b		;6cca   ; se acaba?
	jp nz,acaba_voz		;6ccc   ; fin
	bit 5,b		;6ccf   ; empieza?
	call nz,empieza_voz		;6cd1   ; empieza la pieza
	bit 0,b		;6cd4   ; nota nueva?
	call nz,siguiente_nota		;6cd6   ; nota nueva
	bit 6,(ix+000h)		;6cd9   ; estado: 7 callada, 6 acaba, 5 empieza, 4 ruido, 3 desliza, 0 nota nueva
	jp nz,acaba_voz		;6cdd   ; la lista se ha acabado
	dec (ix+005h)		;6ce0   ; cuadros que le quedan
	jr nz,efectos		;6ce3
	ld a,(ix+006h)		;6ce5   ; cuadros de la nota, byte alto
	or a			;6ce8
	jr z,pide_nota		;6ce9   ; se acabo la nota
	dec (ix+006h)		;6ceb   ; cuadros de la nota, byte alto
	jr efectos		;6cee
pide_nota:
	set 0,(ix+000h)		;6cf0   ; estado: 7 callada, 6 acaba, 5 empieza, 4 ruido, 3 desliza, 0 nota nueva
efectos:
	bit 4,(ix+000h)		;6cf4   ; estado: 7 callada, 6 acaba, 5 empieza, 4 ruido, 3 desliza, 0 nota nueva
	call nz,ruido_corto		;6cf8   ; ruido corto
	bit 3,(ix+000h)		;6cfb   ; estado: 7 callada, 6 acaba, 5 empieza, 4 ruido, 3 desliza, 0 nota nueva
	call nz,desliza		;6cff   ; el tono se desliza
	call volumen		;6d02   ; el volumen
	ret			;6d05
desliza:		; Cada tantos cuadros suma un paso al periodo
	dec (ix+01fh)		;6d06   ; cuadros hasta el paso
	ret nz			;6d09   ; todavia no
	ld a,(ix+01ch)		;6d0a   ; cuadros entre pasos
	ld (ix+01fh),a		;6d0d   ; cuadros hasta el paso
	ld l,(ix+00ch)		;6d10   ; periodo
	ld h,(ix+00dh)		;6d13   ; periodo, byte alto
	ld e,(ix+01dh)		;6d16   ; el paso, con signo
	ld d,(ix+01eh)		;6d19   ; el paso, byte alto
	add hl,de			;6d1c
	ld (ix+00ch),l		;6d1d   ; periodo
	ld (ix+00dh),h		;6d20   ; periodo, byte alto
	ret			;6d23
acaba_voz:
	set 7,(ix+000h)		;6d24   ; estado: 7 callada, 6 acaba, 5 empieza, 4 ruido, 3 desliza, 0 nota nueva
	ld (ix+00ch),000h		;6d28   ; periodo cero
	ld (ix+00dh),000h		;6d2c   ; periodo, byte alto
	ld (ix+00eh),000h		;6d30   ; volumen cero
	ld (ix+01ah),000h		;6d34   ; tono (1) o tono y ruido (9)
	ld a,001h		;6d38
	ld (0f000h),a		;6d3a   ; hay que tocar el mezclador
	ret			;6d3d
ruido_corto:		; Solo unos cuadros al principio de la nota
	dec (ix+019h)		;6d3e   ; los que quedan de ruido
	ret nz			;6d41   ; aun dura
	res 4,(ix+000h)		;6d42   ; estado: 7 callada, 6 acaba, 5 empieza, 4 ruido, 3 desliza, 0 nota nueva
	ld (ix+01ah),001h		;6d46   ; solo tono
	ld a,001h		;6d4a
	ld (0f000h),a		;6d4c   ; 1: hay que tocar el mezclador
	ret			;6d4f
empieza_voz:		; La direccion del primer trozo
	res 5,(ix+000h)		;6d50   ; estado: 7 callada, 6 acaba, 5 empieza, 4 ruido, 3 desliza, 0 nota nueva
	res 3,(ix+000h)		;6d54   ; sin deslizar
	ld l,(ix+001h)		;6d58   ; la lista de trozos
	ld h,(ix+002h)		;6d5b   ; la lista, byte alto
	inc hl			;6d5e
	inc hl			;6d5f
	ld e,(hl)			;6d60
	inc hl			;6d61
	ld d,(hl)			;6d62
	inc hl			;6d63
	ld (ix+001h),l		;6d64   ; la lista de trozos
	ld (ix+002h),h		;6d67   ; la lista, byte alto
	ld (ix+003h),e		;6d6a   ; por donde va el trozo
	ld (ix+004h),d		;6d6d   ; por donde va, byte alto
	set 0,(ix+000h)		;6d70   ; pide la primera nota
	ret			;6d74
volumen:		; Sube, baja hasta el nivel sostenido y luego se apaga; 3 es quieto
	ld a,(ix+013h)		;6d75   ; fase del volumen
	cp 003h		;6d78
	ret nc			;6d7a   ; quieto
	cp 001h		;6d7b
	jr c,volumen_sube		;6d7d   ; 0: sube
	jr z,volumen_baja		;6d7f   ; 1: baja
	jp volumen_se_apaga		;6d81
volumen_sube:
	dec (ix+015h)		;6d84   ; los que quedan
	ret nz			;6d87   ; uno mas
	inc (ix+00eh)		;6d88   ; volumen que suena
	ld a,(ix+014h)		;6d8b   ; cuadros por paso de esta fase
	ld (ix+015h),a		;6d8e   ; los que quedan
	ld a,(ix+00eh)		;6d91   ; volumen que suena
	cp 00fh		;6d94   ; 15
	ret c			;6d96   ; aun no llega
	ld a,(ix+010h)		;6d97   ; los cuadros de la fase siguiente
volumen_otra_fase:
	ld (ix+014h),a		;6d9a   ; cuadros por paso de esta fase
	ld (ix+015h),a		;6d9d   ; los que quedan
	inc (ix+013h)		;6da0   ; fase del volumen
	ret			;6da3
volumen_baja:
	dec (ix+015h)		;6da4   ; los que quedan
	ret nz			;6da7   ; aun no toca
	dec (ix+00eh)		;6da8   ; uno menos
	ld a,(ix+014h)		;6dab   ; cuadros por paso de esta fase
	ld (ix+015h),a		;6dae   ; los que quedan
	ld a,(ix+00eh)		;6db1   ; volumen que suena
	cp (ix+011h)		;6db4   ; el nivel sostenido
	ret nz			;6db7   ; aun no llega
	ld a,(ix+012h)		;6db8   ; cuadros por paso al apagarse
	call volumen_otra_fase		;6dbb
	ld a,(ix+00eh)		;6dbe   ; volumen que suena
	or a			;6dc1
	ret nz			;6dc2   ; se queda para apagarse luego
	ld (ix+013h),003h		;6dc3   ; a cero: quieto
	ret			;6dc7
volumen_se_apaga:
	dec (ix+015h)		;6dc8   ; los que quedan
	ret nz			;6dcb   ; aun no toca
	ld a,(ix+014h)		;6dcc   ; cuadros por paso de esta fase
	ld (ix+015h),a		;6dcf   ; los que quedan
	dec (ix+00eh)		;6dd2   ; volumen que suena
	ret nz			;6dd5   ; aun suena
	inc (ix+013h)		;6dd6   ; fase del volumen
	ret			;6dd9
siguiente_nota:
	res 0,(ix+000h)		;6dda   ; estado: 7 callada, 6 acaba, 5 empieza, 4 ruido, 3 desliza, 0 nota nueva
	ld e,(ix+003h)		;6dde   ; por donde va el trozo
	ld d,(ix+004h)		;6de1   ; por donde va, byte alto
lee_orden_o_nota:
	bit 6,(ix+000h)		;6de4   ; estado: 7 callada, 6 acaba, 5 empieza, 4 ruido, 3 desliza, 0 nota nueva
	ret nz			;6de8   ; la voz ha acabado
	ld a,(de)			;6de9
	bit 7,a		;6dea   ; orden?
	jp nz,orden		;6dec   ; una orden
	and 00fh		;6def   ; la nota, de 0 a 15
	add a,a			;6df1
	ld c,a			;6df2
	ld b,000h		;6df3
	ld l,(ix+008h)		;6df5   ; la octava que toca
	ld h,(ix+009h)		;6df8   ; la octava, byte alto
	add hl,bc			;6dfb
	ld c,(hl)			;6dfc
	inc hl			;6dfd
	ld b,(hl)			;6dfe
	ld l,(ix+016h)		;6dff   ; el desafinado
	ld h,(ix+017h)		;6e02   ; desafinado, byte alto
	add hl,bc			;6e05
	ld (ix+00ch),l		;6e06   ; el periodo
	ld (ix+00dh),h		;6e09   ; periodo, byte alto
	ld l,(ix+00ah)		;6e0c   ; la duracion fija
	ld h,(ix+00bh)		;6e0f   ; duracion fija, byte alto
	ld a,(de)			;6e12
	push af			;6e13
	bit 6,a		;6e14   ; con la duracion detras?
	call z,lee_duracion		;6e16   ; bit 6: usa la fija
	ld (ix+005h),l		;6e19   ; lo que dura
	ld (ix+006h),h		;6e1c   ; cuadros de la nota, byte alto
	inc de			;6e1f
	ld (ix+003h),e		;6e20   ; por donde va
	ld (ix+004h),d		;6e23   ; por donde va, byte alto
	call ataque_de_la_nota		;6e26
	ld a,(ix+01ch)		;6e29   ; cuadros entre pasos
	ld (ix+01fh),a		;6e2c   ; cuadros hasta el paso
	ld a,001h		;6e2f
	ld (0f000h),a		;6e31   ; 1: hay que tocar el mezclador
	pop af			;6e34
	and 020h		;6e35   ; bit 5: con ruido
	ret z			;6e37   ; sin ruido
	set 4,(ix+000h)		;6e38   ; estado: 7 callada, 6 acaba, 5 empieza, 4 ruido, 3 desliza, 0 nota nueva
	ld a,(ix+018h)		;6e3c   ; cuadros de ruido
	ld (ix+019h),a		;6e3f   ; los que quedan de ruido
	ld (ix+01ah),009h		;6e42   ; tono y ruido
	ret			;6e46
ataque_de_la_nota:
	ld a,(ix+007h)		;6e47   ; volumen de la voz
	or a			;6e4a
	jr z,nota_muda		;6e4b   ; volumen cero: muda
	ld a,(ix+00fh)		;6e4d   ; cuadros por paso al subir
	or a			;6e50
	jr nz,ataque_subiendo		;6e51   ; hay subida
	ld a,(ix+007h)		;6e53   ; si no, empieza arriba
	ld (ix+00eh),a		;6e56   ; volumen que suena
	ld a,(ix+010h)		;6e59   ; cuadros por paso al bajar
	ld (ix+014h),a		;6e5c   ; cuadros por paso de esta fase
	ld (ix+015h),a		;6e5f   ; los que quedan
	ld (ix+013h),001h		;6e62   ; y baja
	ret			;6e66
ataque_subiendo:
	ld (ix+00eh),000h		;6e67   ; volumen que suena
	ld a,(ix+00fh)		;6e6b   ; cuadros por paso al subir
	ld (ix+014h),a		;6e6e   ; cuadros por paso de esta fase
	ld (ix+015h),a		;6e71   ; los que quedan
	ld (ix+013h),000h		;6e74   ; fase del volumen
	ret			;6e78
nota_muda:
	ld (ix+013h),003h		;6e79   ; fase del volumen
	ld (ix+00eh),000h		;6e7d   ; volumen que suena
	ret			;6e81
lee_duracion:		; Uno o dos bytes: con el bit 7, el primero es la parte alta
	inc de			;6e82
	ld a,(de)			;6e83
	ld l,a			;6e84
	ld h,000h		;6e85
	bit 7,a		;6e87   ; dos bytes?
	ret z			;6e89   ; uno
	and 07fh		;6e8a   ; los siete bits de la parte alta
	ld h,a			;6e8c
	inc de			;6e8d
	ld a,(de)			;6e8e
	ld l,a			;6e8f
	ret			;6e90
orden:		; Por la tabla 0x6EA5
	inc de			;6e91
	ld hl,lee_orden_o_nota		;6e92   ; al volver, sigue leyendo
	push hl			;6e95
	and 07fh		;6e96   ; el numero de orden
	add a,a			;6e98
	ld c,a			;6e99
	ld b,000h		;6e9a
	ld hl,06ea5h		;6e9c   ; desde t_ordenes_musica
	add hl,bc			;6e9f
	ld c,(hl)			;6ea0
	inc hl			;6ea1
	ld b,(hl)			;6ea2
	push bc			;6ea3
	ret			;6ea4

; ----------------------------------------------------------------------
; DATOS t_ordenes_musica: Una rutina por orden, de la 0x80 a la 0x8B
;   0x6ea5..0x6ebd  (24 bytes)
DATA_t_ordenes_musica:
	defw 06ebdh,06ebdh,06ee3h,06ee9h	; 6ea5  -> orden_80_fin_de_trozo orden_80_fin_de_trozo orden_82_volumen orden_83_octava
	defw 06f02h,06f0bh,06f14h,06f29h	; 6ead  -> orden_84_octava_mas orden_85_octava_menos orden_86_envolvente orden_87_nada
	defw 06f2ah,06f35h,06f45h,06f50h	; 6eb5  -> orden_88_desafina orden_89_desliza orden_8A_duracion_fija orden_8B_desliza_si_o_no

; ======================================================================
; CODIGO 0x6ebd..0x6f5d  (160 bytes)
; ======================================================================


orden_80_fin_de_trozo:		; Pasa al trozo siguiente de la lista
	ld l,(ix+001h)		;6ebd   ; la lista de trozos
	ld h,(ix+002h)		;6ec0   ; la lista, byte alto
mira_la_lista:
	ld a,(hl)			;6ec3
	inc hl			;6ec4
	inc hl			;6ec5
	or a			;6ec6
	jr nz,salto_o_fin		;6ec7   ; no es un trozo
	ld e,(hl)			;6ec9
	inc hl			;6eca
	ld d,(hl)			;6ecb
	inc hl			;6ecc
	ld (ix+001h),l		;6ecd   ; la lista de trozos
	ld (ix+002h),h		;6ed0   ; la lista, byte alto
	ret			;6ed3
salto_o_fin:
	cp 080h		;6ed4   ; 80: sigue en otra lista
	jr nz,fin_de_pieza		;6ed6   ; FF: fin
	ld e,(hl)			;6ed8
	inc hl			;6ed9
	ld d,(hl)			;6eda
	ex de,hl			;6edb   ; sigue en otra lista
	jr mira_la_lista		;6edc
fin_de_pieza:
	set 6,(ix+000h)		;6ede   ; estado: 7 callada, 6 acaba, 5 empieza, 4 ruido, 3 desliza, 0 nota nueva
	ret			;6ee2
orden_82_volumen:
	ld a,(de)			;6ee3
	ld (ix+007h),a		;6ee4   ; volumen de la voz
	inc de			;6ee7
	ret			;6ee8
orden_83_octava:
	ld a,(de)			;6ee9
	inc de			;6eea
	ld (ix+01bh),a		;6eeb   ; numero de octava
pon_octava:		; HL = 0x6F5D + 32 x (octava - 1)
	dec a			;6eee
	add a,a			;6eef
	add a,a			;6ef0
	add a,a			;6ef1
	add a,a			;6ef2
	ld l,a			;6ef3
	ld h,000h		;6ef4
	add hl,hl			;6ef6
	ld bc,06f5dh		;6ef7   ; los periodos
	add hl,bc			;6efa
	ld (ix+008h),l		;6efb   ; la octava
	ld (ix+009h),h		;6efe   ; la octava, byte alto
	ret			;6f01
orden_84_octava_mas:
	inc (ix+01bh)		;6f02   ; numero de octava
	ld a,(ix+01bh)		;6f05   ; numero de octava
	jp pon_octava		;6f08
orden_85_octava_menos:
	dec (ix+01bh)		;6f0b   ; numero de octava
	ld a,(ix+01bh)		;6f0e   ; numero de octava
	jp pon_octava		;6f11
orden_86_envolvente:		; Subida, bajada, nivel y apagado
	ld a,(de)			;6f14
	ld (ix+00fh),a		;6f15   ; cuadros por paso al subir
	inc de			;6f18
	ld a,(de)			;6f19
	ld (ix+010h),a		;6f1a   ; cuadros por paso al bajar
	inc de			;6f1d
	ld a,(de)			;6f1e
	ld (ix+011h),a		;6f1f   ; nivel sostenido
	inc de			;6f22
	ld a,(de)			;6f23
	ld (ix+012h),a		;6f24   ; cuadros por paso al apagarse
	inc de			;6f27
	ret			;6f28
orden_87_nada:
	ret			;6f29
orden_88_desafina:		; Se suma al periodo
	ld a,(de)			;6f2a
	ld (ix+016h),a		;6f2b   ; desafinado
	inc de			;6f2e
	ld a,(de)			;6f2f
	ld (ix+017h),a		;6f30   ; desafinado, byte alto
	inc de			;6f33
	ret			;6f34
orden_89_desliza:		; Cada cuantos cuadros y cuanto
	ld a,(de)			;6f35
	ld (ix+01ch),a		;6f36   ; cuadros entre pasos
	inc de			;6f39
	ld a,(de)			;6f3a
	ld (ix+01dh),a		;6f3b   ; el paso
	inc de			;6f3e
	ld a,(de)			;6f3f
	ld (ix+01eh),a		;6f40   ; el paso, byte alto
	inc de			;6f43
	ret			;6f44
orden_8A_duracion_fija:
	ld a,(de)			;6f45
	ld (ix+00ah),a		;6f46   ; duracion fija
	inc de			;6f49
	ld a,(de)			;6f4a
	ld (ix+00bh),a		;6f4b   ; duracion fija, byte alto
	inc de			;6f4e
	ret			;6f4f
orden_8B_desliza_si_o_no:
	ld a,(de)			;6f50
	inc de			;6f51
	res 3,(ix+000h)		;6f52   ; estado: 7 callada, 6 acaba, 5 empieza, 4 ruido, 3 desliza, 0 nota nueva
	or a			;6f56
	ret z			;6f57   ; 0: sin deslizar
	set 3,(ix+000h)		;6f58   ; estado: 7 callada, 6 acaba, 5 empieza, 4 ruido, 3 desliza, 0 nota nueva
	ret			;6f5c

; ----------------------------------------------------------------------
; DATOS t_periodos: Ocho octavas de 16 huecos; las notas usan los huecos 1 a
;   12
;   0x6f5d..0x705d  (256 bytes)
DATA_t_periodos:
	defw 00000h,00d5ch,00c9ch,00be7h,00b3ch,00a9ah,00a02h,00972h	; 6f5d
	defw 008eah,0086ah,007f1h,0077fh,00713h,00000h,00000h,00000h	; 6f6d
	defw 00000h,006aeh,0064eh,005f3h,0059eh,0054dh,00501h,004b9h	; 6f7d
	defw 00475h,00435h,003f8h,003bfh,00389h,00000h,00000h,00000h	; 6f8d
	defw 00000h,00357h,00327h,002f9h,002cfh,002a6h,00280h,0025ch	; 6f9d
	defw 0023ah,0021ah,001fch,001dfh,001c4h,00000h,00000h,00000h	; 6fad
	defw 00000h,001abh,00193h,0017ch,00167h,00153h,00140h,0012eh	; 6fbd
	defw 0011dh,0010dh,000feh,000efh,000e2h,00000h,00000h,00000h	; 6fcd
	defw 00000h,000d5h,000c9h,000beh,000b3h,000a9h,000a0h,00097h	; 6fdd
	defw 0008dh,00086h,0007fh,00077h,00071h,00000h,00000h,00000h	; 6fed
	defw 00000h,0006ah,00064h,0005fh,00059h,00054h,00051h,0004bh	; 6ffd
	defw 00047h,00043h,0003fh,0003bh,00038h,00000h,00000h,00000h	; 700d
	defw 00000h,00035h,00032h,0002fh,0002ch,0002ah,00028h,00025h	; 701d
	defw 00023h,00021h,0001fh,0001dh,0001ch,00000h,00000h,00000h	; 702d
	defw 00000h,0001ah,00017h,00014h,00012h,00010h,0000eh,0000ch	; 703d
	defw 0000ah,00008h,00006h,00004h,00002h,00000h,00000h,00000h	; 704d

; ======================================================================
; CODIGO 0x705d..0x7075  (24 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== PANTALLA =====
; ----------------------------------------------------------------------
prepara_vdp:		; Los ocho registros y los sprites fuera
	ld hl,07075h		;705d   ; desde t_registros_vdp
	ld c,000h		;7060   ; desde el registro 0
	ld b,008h		;7062   ; ocho
otro_registro_vdp:
	push bc			;7064
	ld b,(hl)			;7065
	call 00047h		;7066   ; BIOS WRTVDP - Writes data in the VDP-register
	pop bc			;7069
	inc hl			;706a
	inc c			;706b
	djnz otro_registro_vdp		;706c
	call esconde_sprites		;706e
	call sube_sprites		;7071
	ret			;7074

; ----------------------------------------------------------------------
; DATOS t_registros_vdp: SCREEN 2, sprites de 16x16 y la pantalla apagada
;   0x7075..0x707d  (8 bytes)
DATA_t_registros_vdp:
	defb 002h,0a2h,006h,0ffh,003h,036h,007h,000h	; 7075  .....6..

; ======================================================================
; CODIGO 0x707d..0x7263  (486 bytes)
; ======================================================================


sube_sprites:		; Los 24 primeros sprites a la VRAM, de un tiron
	ld hl,0f180h		;707d   ; los 32 sprites en RAM
	ld de,01b00h		;7080
	call pide_escribir_vram		;7083
	ld a,018h		;7086   ; 24
sube_uno:
	outi		;7088
	nop			;708a
	nop			;708b
	outi		;708c
	nop			;708e
	nop			;708f
	outi		;7090
	nop			;7092
	nop			;7093
	outi		;7094
	dec a			;7096
	jp nz,sube_uno		;7097
	ret			;709a
esconde_sprites:		; Y = 0xE0 en los 32
	ld hl,0f180h		;709b   ; los 32 sprites en RAM
	ld de,00004h		;709e
	ld b,020h		;70a1
	ld a,0e0h		;70a3   ; fuera de la pantalla
esconde_otro:
	ld (hl),a			;70a5
	add hl,de			;70a6
	djnz esconde_otro		;70a7
	ld a,0d0h		;70a9   ; el 23 cierra la lista
	ld (0f1dch),a		;70ab   ; sprite 23
	ld a,055h		;70ae   ; sobra: nadie lo usa
	ret			;70b0
espera_un_cuadro:
	xor a			;70b1
	ld (0f21dh),a		;70b2   ; cuadros que han pasado
espera_un_cuadro_mas:
	ld a,(0f21dh)		;70b5   ; cuadros que han pasado
	or a			;70b8
	jr z,espera_un_cuadro_mas		;70b9
	ret			;70bb
sube_calle:		; Las 18 filas de 32 caracteres; el bucle va escrito entero para que de tiempo
	ld hl,0e868h		;70bc   ; fila 1, columna 24 de la copia
	ld de,01860h		;70bf   ; fila 3 de la pantalla
	call pide_escribir_vram		;70c2
	ld a,012h		;70c5   ; 18 filas
	ld de,00030h		;70c7   ; 48 caracteres hasta la siguiente
sube_fila:
	outi		;70ca
	nop			;70cc
	nop			;70cd
	outi		;70ce
	nop			;70d0
	nop			;70d1
	outi		;70d2
	nop			;70d4
	nop			;70d5
	outi		;70d6
	nop			;70d8
	nop			;70d9
	outi		;70da
	nop			;70dc
	nop			;70dd
	outi		;70de
	nop			;70e0
	nop			;70e1
	outi		;70e2
	nop			;70e4
	nop			;70e5
	outi		;70e6
	nop			;70e8
	nop			;70e9
	outi		;70ea
	nop			;70ec
	nop			;70ed
	outi		;70ee
	nop			;70f0
	nop			;70f1
	outi		;70f2
	nop			;70f4
	nop			;70f5
	outi		;70f6
	nop			;70f8
	nop			;70f9
	outi		;70fa
	nop			;70fc
	nop			;70fd
	outi		;70fe
	nop			;7100
	nop			;7101
	outi		;7102
	nop			;7104
	nop			;7105
	outi		;7106
	nop			;7108
	nop			;7109
	outi		;710a
	nop			;710c
	nop			;710d
	outi		;710e
	nop			;7110
	nop			;7111
	outi		;7112
	nop			;7114
	nop			;7115
	outi		;7116
	nop			;7118
	nop			;7119
	outi		;711a
	nop			;711c
	nop			;711d
	outi		;711e
	nop			;7120
	nop			;7121
	outi		;7122
	nop			;7124
	nop			;7125
	outi		;7126
	nop			;7128
	nop			;7129
	outi		;712a
	nop			;712c
	nop			;712d
	outi		;712e
	nop			;7130
	nop			;7131
	outi		;7132
	nop			;7134
	nop			;7135
	outi		;7136
	nop			;7138
	nop			;7139
	outi		;713a
	nop			;713c
	nop			;713d
	outi		;713e
	nop			;7140
	nop			;7141
	outi		;7142
	nop			;7144
	nop			;7145
	outi		;7146
	add hl,de			;7148   ; la fila siguiente
	dec a			;7149
	jp nz,sube_fila		;714a
	ret			;714d
pide_escribir_vram:		; DE = a donde; C = el puerto de datos
	ld a,(00007h)		;714e   ; la BIOS dice cual es
	ld c,a			;7151
	inc c			;7152
	ld a,e			;7153
	di			;7154
	out (c),a		;7155
	ld a,d			;7157
	or 040h		;7158   ; bit 6: escribir
	out (c),a		;715a
	ei			;715c
	dec c			;715d
	ret			;715e
borra_calle:		; Las 18 filas con el caracter 0xFF
	ld hl,01860h		;715f   ; fila 3, columna 0
	ld bc,00240h		;7162   ; 576 bytes
	ld a,0ffh		;7165
	call 00056h		;7167   ; BIOS FILVRM - Fills VRAM with value
	ret			;716a
sube_graficos:		; Sprites, caracteres y colores
	call sube_sprites_rom		;716b
	ld hl,08000h		;716e   ; letras y panel: tercio de abajo
	ld de,01000h		;7171   ; VRAM: dibujo del caracter 0x00, tercio 3
	ld bc,00800h		;7174   ; 2048 bytes
	call 0005ch		;7177   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,08800h		;717a   ; sus colores
	ld de,03000h		;717d   ; VRAM: colores del caracter 0x00, tercio 3
	ld bc,00800h		;7180   ; 2048 bytes
	call 0005ch		;7183   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,09000h		;7186   ; la calle: tercio de arriba
	ld de,00000h		;7189   ; VRAM: dibujo del caracter 0x00, tercio 1
	ld bc,00800h		;718c   ; 2048 bytes
	call 0005ch		;718f   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,09800h		;7192   ; sus colores
	ld de,02000h		;7195   ; VRAM: colores del caracter 0x00, tercio 1
	ld bc,00800h		;7198   ; 2048 bytes
	call 0005ch		;719b   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,09000h		;719e   ; y tercio de en medio
	ld de,00800h		;71a1   ; VRAM: dibujo del caracter 0x00, tercio 2
	ld bc,00800h		;71a4   ; 2048 bytes
	call 0005ch		;71a7   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,09800h		;71aa   ; sus colores
	ld de,02800h		;71ad   ; VRAM: colores del caracter 0x00, tercio 2
	ld bc,00800h		;71b0   ; 2048 bytes
	call 0005ch		;71b3   ; BIOS LDIRVM - Block transfers to VRAM from memory
	call pinta_marcador		;71b6
	call pinta_colores		;71b9
	ret			;71bc
pinta_colores:		; Cambia los colores de la ronda y vuelve a subir la calle
	call borra_calle		;71bd
	ld hl,09800h		;71c0   ; los colores de la ROM
	ld de,0e800h		;71c3   ; a la RAM, que hace de borrador
	ld bc,00800h		;71c6
	ldir		;71c9
	ld hl,0e800h		;71cb   ; la copia de la calle: 19 filas de 80
	ld ix,07263h		;71ce   ; que caracteres cambian, un bit cada uno
	ld e,080h		;71d2   ; el bit 7
	ld c,020h		;71d4   ; 32 bytes: 256 caracteres
ocho_caracteres:
	ld b,008h		;71d6
un_caracter:
	ld a,(ix+000h)		;71d8   ; los ocho de este byte
	and e			;71db   ; le toca?
	jr z,siguiente_caracter		;71dc   ; este no
	push bc			;71de
	push hl			;71df
	ld b,004h		;71e0   ; cuatro parejas de lineas
dos_lineas:
	ld a,(0f2adh)		;71e2   ; el color de las pares
	ld c,a			;71e5
	call cambia_color		;71e6
	inc hl			;71e9
	ld a,(0f2aeh)		;71ea   ; el de las impares
	ld c,a			;71ed
	call cambia_color		;71ee
	inc hl			;71f1
	djnz dos_lineas		;71f2
	pop hl			;71f4
	pop bc			;71f5
siguiente_caracter:
	push bc			;71f6
	ld bc,00008h		;71f7   ; ocho lineas mas alla
	add hl,bc			;71fa
	pop bc			;71fb
	rrc e		;71fc
	djnz un_caracter		;71fe
	inc ix		;7200
	dec c			;7202
	jr nz,ocho_caracteres		;7203
	ld hl,09000h		;7205   ; los dibujos, otra vez: las letras los pisaron
	ld de,00000h		;7208   ; VRAM: dibujo del caracter 0x00, tercio 1
	ld bc,00800h		;720b   ; 2048 bytes
	call 0005ch		;720e   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,09000h		;7211   ; desde g_calle
	ld de,00800h		;7214   ; VRAM: dibujo del caracter 0x00, tercio 2
	ld bc,00800h		;7217   ; 2048 bytes
	call 0005ch		;721a   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0e800h		;721d   ; los colores nuevos, tercio de arriba
	ld de,02000h		;7220   ; VRAM: colores del caracter 0x00, tercio 1
	ld bc,00800h		;7223   ; 2048 bytes
	call 0005ch		;7226   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0e800h		;7229   ; y de en medio
	ld de,02800h		;722c   ; VRAM: colores del caracter 0x00, tercio 2
	ld bc,00800h		;722f   ; 2048 bytes
	call 0005ch		;7232   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;7235
cambia_color:		; El 5 y el 7 pasan a ser C, sean fondo o tinta
	ld a,(hl)			;7236
	and 00fh		;7237   ; el fondo
	cp 007h		;7239   ; fondo 7
	jr z,cambia_fondo		;723b
	cp 005h		;723d   ; o 5
	jr z,cambia_fondo		;723f
	ld a,(hl)			;7241
	rrca			;7242
	rrca			;7243
	rrca			;7244
	rrca			;7245
	and 00fh		;7246   ; la tinta
	cp 007h		;7248   ; tinta 7
	jr z,cambia_tinta		;724a
	cp 005h		;724c
	ret nz			;724e   ; ni 7 ni 5: se queda igual
cambia_tinta:
	ld a,(hl)			;724f
	and 00fh		;7250   ; se queda el fondo
	rlc c		;7252   ; C a los cuatro bits de arriba
	rlc c		;7254
	rlc c		;7256
	rlc c		;7258
	or c			;725a
	ld (hl),a			;725b
	ret			;725c
cambia_fondo:
	ld a,(hl)			;725d
	and 0f0h		;725e   ; se queda la tinta
	or c			;7260
	ld (hl),a			;7261
	ret			;7262

; ----------------------------------------------------------------------
; DATOS t_que_colores: Un bit por caracter: a cuales se les cambia el color
;   0x7263..0x7283  (32 bytes)
DATA_t_que_colores:
	defb 000h,000h,000h,000h,0c3h,0cfh,040h,0f0h	; 7263  ......@.
	defb 050h,000h,0d0h,000h,080h,000h,082h,002h	; 726b  P.......
	defb 08ah,0a0h,09ah,000h,000h,00ch,000h,000h	; 7273  ........
	defb 000h,001h,080h,000h,000h,000h,0e0h,000h	; 727b  ........

; ======================================================================
; CODIGO 0x7283..0x72f3  (112 bytes)
; ======================================================================


pinta_marcador:		; "SCORE", "HIGH", el logotipo PONYCA, TIME o la firma, y las vidas
	ld hl,01800h		;7283   ; las tres filas de arriba
	ld bc,00060h		;7286   ; 96 bytes
	ld a,00ah		;7289   ; azul
	call 00056h		;728b   ; BIOS FILVRM - Fills VRAM with value
	ld hl,01aa0h		;728e   ; las tres de abajo
	ld bc,00060h		;7291   ; 96 bytes
	ld a,009h		;7294   ; negro
	call 00056h		;7296   ; BIOS FILVRM - Fills VRAM with value
	ld hl,01821h		;7299   ; fila 1, columna 1
	ld de,072f3h		;729c   ; "SCORE"
	ld b,005h		;729f   ; 5 caracteres
	call escribe		;72a1
	ld hl,0182eh		;72a4   ; fila 1, columna 14
	ld de,072f8h		;72a7   ; "HIGH"
	ld b,004h		;72aa   ; 4 caracteres
	call escribe		;72ac
	ld a,(0f231h)		;72af   ; 1: es la demostracion
	or a			;72b2
	jr z,pon_time		;72b3   ; en una partida, TIME
	call firma		;72b5   ; si no, la firma
	jr pon_logotipo		;72b8
pon_time:
	ld hl,01ac1h		;72ba   ; fila 22, columna 1
	ld de,072fch		;72bd   ; "TIME"
	ld b,004h		;72c0   ; 4 caracteres
	call escribe		;72c2
	call pinta_tiempo		;72c5   ; la barra
pon_logotipo:		; Tres filas de doce
	ld hl,01ab3h		;72c8   ; fila 21, columna 19
	ld de,07300h		;72cb   ; desde r_logotipo
	ld b,00ch		;72ce   ; 12 caracteres
	call escribe		;72d0
	ld hl,01ad3h		;72d3   ; fila 22, columna 19
	ld b,00ch		;72d6   ; 12 caracteres
	call escribe		;72d8
	ld hl,01af3h		;72db   ; fila 23, columna 19
	ld b,00ch		;72de   ; 12 caracteres
	call escribe		;72e0
	call pinta_puntos		;72e3
	call pinta_vidas		;72e6
	ret			;72e9
escribe:		; B caracteres de DE a la VRAM HL
	ld a,(de)			;72ea
	call 0004dh		;72eb   ; BIOS WRTVRM - Writes data in VRAM
	inc de			;72ee
	inc hl			;72ef
	djnz escribe		;72f0
	ret			;72f2

; ----------------------------------------------------------------------
; DATOS r_score: "SCORE"
;   0x72f3..0x72f8  (5 bytes)
DATA_r_score:
	defb 00bh,00ch,00dh,00eh,00fh	; 72f3

; ----------------------------------------------------------------------
; DATOS r_high: "HIGH"
;   0x72f8..0x72fc  (4 bytes)
DATA_r_high:
	defb 010h,011h,012h,013h	; 72f8

; ----------------------------------------------------------------------
; DATOS r_time: "TIME"
;   0x72fc..0x7300  (4 bytes)
DATA_r_time:
	defb 00ah,00bh,00ch,00dh	; 72fc

; ----------------------------------------------------------------------
; DATOS r_logotipo: El logotipo "PONYCA", tres filas de doce
;   0x7300..0x7324  (36 bytes)
DATA_r_logotipo:
	defb 020h,021h,021h,021h,021h,021h,022h,010h,011h,012h,013h,014h	; 7300   !!!!!".....
	defb 023h,024h,024h,024h,024h,024h,025h,015h,016h,017h,018h,019h	; 730c  #$$$$$%.....
	defb 026h,027h,027h,027h,027h,027h,028h,01ah,01bh,01ch,01dh,01eh	; 7318  &'''''(.....

; ======================================================================
; CODIGO 0x7324..0x73f9  (213 bytes)
; ======================================================================


sube_sprites_rom:
	ld hl,0a000h		;7324   ; desde g_sprites
	ld de,03800h		;7327   ; VRAM: dibujo de sprite 0x00
	ld bc,00800h		;732a   ; 2048 bytes
	call 0005ch		;732d   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;7330
pinta_puntos:		; Los puntos y el record; si los puntos ganan al record, salen en los dos sitios
	call compara_record		;7331
	ld de,0f22bh		;7334   ; el record
	jr c,elige_record		;7337
	ld de,0f228h		;7339   ; los puntos: seis cifras
elige_record:
	ld hl,01832h		;733c   ; el record
	call seis_cifras		;733f
	dec hl			;7342   ; la ultima cifra, aunque sea un 0
	ld a,(de)			;7343
	and 00fh		;7344   ; la cifra
	call 0004dh		;7346   ; BIOS WRTVRM - Writes data in VRAM
	ld de,0f228h		;7349   ; los puntos: seis cifras
	ld hl,01826h		;734c   ; los puntos
	call seis_cifras		;734f
	dec hl			;7352
	ld a,(de)			;7353
	and 00fh		;7354   ; la cifra
	call 0004dh		;7356   ; BIOS WRTVRM - Writes data in VRAM
	ret			;7359
seis_cifras:		; Sin los ceros de delante
	ld c,000h		;735a   ; aun no ha salido ninguna
	ld a,(de)			;735c
	call dos_cifras		;735d
	inc de			;7360
	ld a,(de)			;7361
	call dos_cifras		;7362
	inc de			;7365
	ld a,(de)			;7366
	call dos_cifras		;7367
	ret			;736a
dos_cifras:
	push af			;736b
	rrca			;736c
	rrca			;736d
	rrca			;736e
	rrca			;736f
	call una_cifra		;7370
	pop af			;7373
una_cifra:
	and 00fh		;7374
	jr nz,cifra_distinta_de_cero		;7376   ; no es un 0
	bit 0,c		;7378   ; ha salido alguna?
	jr nz,pon_cifra_en_pantalla		;737a   ; ya ha salido alguna
	ld a,00ah		;737c   ; un cero de delante: en blanco
	jr pon_cifra_en_pantalla		;737e
cifra_distinta_de_cero:
	set 0,c		;7380
pon_cifra_en_pantalla:
	call 0004dh		;7382   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;7385
	ret			;7386
compara_record:		; CF = 1 si los puntos no llegan al record
	ld hl,0f22bh		;7387   ; el record
	ld de,0f228h		;738a   ; los puntos: seis cifras
	ld a,(de)			;738d
	cp (hl)			;738e
	ret nz			;738f   ; distintos: ya se sabe
	inc hl			;7390
	inc de			;7391
	ld a,(de)			;7392
	cp (hl)			;7393
	ret nz			;7394
	inc hl			;7395
	inc de			;7396
	ld a,(de)			;7397
	cp (hl)			;7398
	ret			;7399
pinta_tiempo:		; La barra de TIME: 13 trozos
	ld a,(0f231h)		;739a   ; 1: es la demostracion
	or a			;739d
	ret nz			;739e   ; en la demostracion no
	ld hl,01ac6h		;739f
	ld a,(0f232h)		;73a2   ; TIME
	or a			;73a5
	jr z,tiempo_gastado		;73a6
	ld b,a			;73a8
	ld a,00eh		;73a9   ; trozo lleno
	call repite		;73ab
tiempo_gastado:
	ld a,(0f232h)		;73ae   ; TIME
	ld c,a			;73b1
	ld a,00dh		;73b2
	sub c			;73b4   ; los gastados
	ret z			;73b5   ; ninguno
	ld b,a			;73b6
	ld a,009h		;73b7   ; trozo vacio
	call repite		;73b9
	ret			;73bc
repite:		; B veces el caracter A
	push af			;73bd
	call 0004dh		;73be   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;73c1
	inc hl			;73c2
	djnz repite		;73c3
	ret			;73c5
pinta_vidas:		; Seis como mucho, pegadas a la derecha
	ld hl,01839h		;73c6   ; fila 1, columna 25
	ld b,006h		;73c9
	ld a,00ah		;73cb   ; los seis huecos, vacios
	call repite		;73cd
	ld a,(0f235h)		;73d0   ; vidas de reserva
	or a			;73d3
	ret z			;73d4   ; ninguna
	cp 007h		;73d5   ; mas de seis?
	jr c,coloca_vidas		;73d7   ; seis o menos
	ld a,006h		;73d9
coloca_vidas:
	ld b,a			;73db
	dec a			;73dc
	ld a,006h		;73dd
	sub b			;73df   ; huecos a la izquierda
	ld e,a			;73e0
	ld d,000h		;73e1
	ld hl,01839h		;73e3   ; fila 1, columna 25
	add hl,de			;73e6
	ld a,014h		;73e7   ; la cara
	call repite		;73e9
	ret			;73ec
pon_game_over_grande:		; "GAME OVER" en la fila 11
	ld hl,0196bh		;73ed   ; fila 11, columna 11
	ld de,073f9h		;73f0   ; desde r_game_over
	ld b,009h		;73f3   ; 9 caracteres
	call escribe		;73f5
	ret			;73f8

; ----------------------------------------------------------------------
; DATOS r_game_over: "GAME OVER"
;   0x73f9..0x7402  (9 bytes)
DATA_r_game_over:
	defb 015h,016h,017h,018h,019h,01ah,01bh,01ch,01dh	; 73f9  .........

; ======================================================================
; CODIGO 0x7402..0x743a  (56 bytes)
; ======================================================================


presenta_ronda:		; "GET READY PLAYER 1" y "ROUND n", dos segundos
	ld a,(0f231h)		;7402   ; 1: es la demostracion
	or a			;7405
	ret nz			;7406   ; en la demostracion no
	call pon_letras		;7407
	call pinta_marcador		;740a
	ld hl,01927h		;740d   ; fila 9, columna 7
	ld de,0743ah		;7410   ; "GET READY PLAYER 1"
	ld b,012h		;7413   ; 18 caracteres
	call escribe		;7415
	ld hl,0198dh		;7418   ; fila 12, columna 13
	ld de,0744ch		;741b   ; "ROUND"
	ld b,005h		;741e   ; 5 caracteres
	call escribe		;7420
	ld a,(0f2afh)		;7423   ; la ronda
	add a,029h		;7426   ; la cifra
	ld hl,01993h		;7428   ; fila 12, columna 19
	call 0004dh		;742b   ; BIOS WRTVRM - Writes data in VRAM
	xor a			;742e
	ld (0f21dh),a		;742f   ; cuadros que han pasado
espera_presentacion:
	ld a,(0f21dh)		;7432   ; cuadros que han pasado
	cp 078h		;7435   ; 120 cuadros
	jr c,espera_presentacion		;7437
	ret			;7439

; ----------------------------------------------------------------------
; DATOS r_get_ready: "GET READY PLAYER 1"
;   0x743a..0x744c  (18 bytes)
DATA_r_get_ready:
	defb 03ah,038h,047h,033h,045h,038h,034h,037h,04ch,033h,043h,03fh,034h,04ch,038h,045h,033h,02ah	; 743a  :8G3E847L3C?4L8E3*

; ----------------------------------------------------------------------
; DATOS r_round: "ROUND"
;   0x744c..0x7451  (5 bytes)
DATA_r_round:
	defb 045h,042h,048h,041h,037h	; 744c

; ======================================================================
; CODIGO 0x7451..0x7510  (191 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ELEGIR RONDA =====
; ----------------------------------------------------------------------
elige_ronda:		; Solo si al empezar se aprieta SELECT con arriba-izquierda: de la 1 a la 6
	xor a			;7451
	ld (0f2b6h),a		;7452   ; se ha empezado en la ronda 1
	call cursores_o_mando		;7455
	cp 008h		;7458   ; 8: arriba e izquierda
	ret nz			;745a   ; no
	ld a,007h		;745b   ; fila 7
	call 00141h		;745d   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	and 040h		;7460   ; SELECT
	ret nz			;7462   ; no
	call pon_letras		;7463
	call pinta_marcador		;7466
espera_que_suelte:
	call disparador		;7469
	or a			;746c
	jr nz,espera_que_suelte		;746d
	call pinta_menu		;746f   ; los rotulos
	xor a			;7472
	ld (0f20dh),a		;7473   ; el jugador hace de cursor, mirando a la izquierda
	ld a,008h		;7476
	ld (0f210h),a		;7478   ; agachado, como corre con el monopatin
	ld a,001h		;747b
	ld (0f2afh),a		;747d   ; la ronda
	jp pinta_cursor		;7480
elegida:
	ld a,(0f2afh)		;7483   ; la ronda
	dec a			;7486
	ld (0f2b6h),a		;7487   ; 0xF2B6: cuantas rondas se ha saltado
	call esconde_sprites		;748a
	call sube_sprites		;748d
	ret			;7490
menu_de_rondas:
	call disparador		;7491
	jr nz,elegida		;7494   ; disparador: esa
	call cursores_o_mando		;7496
	or a			;7499
	jr z,menu_de_rondas		;749a   ; nada
	cp 001h		;749c   ; arriba
	ld c,0ffh		;749e   ; una menos
	jr z,mueve_cursor		;74a0
	cp 005h		;74a2   ; abajo
	ld c,001h		;74a4   ; una mas
	jr nz,menu_de_rondas		;74a6   ; otra direccion: nada
mueve_cursor:
	ld a,(0f2afh)		;74a8   ; la ronda
	dec a			;74ab
	add a,c			;74ac
	cp 006h		;74ad   ; de 0 a 5
	jr c,pon_ronda		;74af   ; vale
	ld a,005h		;74b1   ; por arriba, a la ultima
	inc c			;74b3
	jr z,pon_ronda		;74b4   ; iba hacia arriba
	ld a,000h		;74b6   ; por abajo, a la primera
pon_ronda:
	inc a			;74b8
	ld (0f2afh),a		;74b9   ; la ronda
pinta_cursor:
	ld a,(0f2afh)		;74bc   ; la ronda
	dec a			;74bf
	add a,a			;74c0   ; 16 puntos por ronda
	add a,a			;74c1
	add a,a			;74c2
	add a,a			;74c3
	add a,03bh		;74c4   ; desde Y = 59
	ld l,a			;74c6
	ld h,098h		;74c7   ; X = 152
	ld (0f20bh),hl		;74c9   ; Y del jugador
	call esconde_sprites		;74cc
	call pinta_jugador		;74cf
	call espera_un_cuadro		;74d2
	call sube_sprites		;74d5
espera_que_suelte_direccion:
	call cursores_o_mando		;74d8
	or a			;74db
	jr nz,espera_que_suelte_direccion		;74dc
	jr menu_de_rondas		;74de
pinta_menu:		; "ROUND SELECT MODE" y seis "ROUND n"
	ld hl,018a8h		;74e0   ; fila 5, columna 8
	ld de,07510h		;74e3   ; "ROUND SELECT MODE"
	ld b,011h		;74e6   ; 17 caracteres
	call escribe		;74e8
	ld hl,0190bh		;74eb   ; fila 8, columna 11
	ld b,006h		;74ee   ; seis
	ld c,02ah		;74f0   ; la cifra 1
linea_del_menu:
	push bc			;74f2
	push hl			;74f3
	ld de,00006h		;74f4   ; seis columnas mas alla, la cifra
	add hl,de			;74f7
	ld a,c			;74f8
	call 0004dh		;74f9   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;74fc
	push hl			;74fd
	ld de,07510h		;74fe   ; otra vez "ROUND", del mismo texto
	ld b,005h		;7501   ; 5 caracteres
	call escribe		;7503
	pop hl			;7506
	pop bc			;7507
	ld de,00040h		;7508   ; dos filas mas abajo
	add hl,de			;750b
	inc c			;750c
	djnz linea_del_menu		;750d
	ret			;750f

; ----------------------------------------------------------------------
; DATOS r_round_select: "ROUND SELECT MODE"
;   0x7510..0x7521  (17 bytes)
DATA_r_round_select:
	defb 045h,042h,048h,041h,037h,033h,046h,038h,03fh,038h,036h,047h,033h,040h,042h,037h,038h	; 7510  EBHA73F8?86G3@B78

; ======================================================================
; CODIGO 0x7521..0x75a5  (132 bytes)
; ======================================================================


pon_letras:		; El juego de letras en los dos tercios de arriba, encima de los dibujos de la calle
	call borra_calle		;7521
	ld hl,08148h		;7524   ; desde el caracter 0x29
	ld de,00148h		;7527   ; VRAM: dibujo del caracter 0x29, tercio 1
	ld bc,003c0h		;752a   ; 120 caracteres
	call 0005ch		;752d   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,08148h		;7530
	ld de,00948h		;7533   ; VRAM: dibujo del caracter 0x29, tercio 2
	ld bc,003c0h		;7536   ; 960 bytes
	call 0005ch		;7539   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld de,02148h		;753c   ; y sus colores
	ld hl,08948h		;753f
	ld bc,003c0h		;7542   ; 960 bytes
	call 0005ch		;7545   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld de,02948h		;7548   ; VRAM: colores del caracter 0x29, tercio 2
	ld hl,08948h		;754b
	ld bc,003c0h		;754e   ; 960 bytes
	call 0005ch		;7551   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;7554
pon_imagen_del_titulo:		; Los 384 caracteres de la imagen y sus colores
	call borra_calle		;7555
	ld hl,0a800h		;7558   ; la imagen
	ld de,00400h		;755b   ; desde el caracter 0x80 del primer tercio
	ld bc,00c00h		;755e   ; 3072 bytes
	call 0005ch		;7561   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,02400h		;7564   ; VRAM: colores del caracter 0x80, tercio 1
	ld bc,003f8h		;7567   ; 1016 bytes
	ld a,061h		;756a   ; tinta 6, roja, en fondo negro
	call 00056h		;756c   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02800h		;756f   ; VRAM: colores del caracter 0x00, tercio 2
	ld bc,007f8h		;7572   ; 2040 bytes
	ld a,061h		;7575
	call 00056h		;7577   ; BIOS FILVRM - Fills VRAM with value
	ld hl,027f8h		;757a   ; el caracter 0xFF, negro entero
	ld bc,00008h		;757d   ; 8 bytes
	ld a,011h		;7580
	call 00056h		;7582   ; BIOS FILVRM - Fills VRAM with value
	ld hl,02ff8h		;7585   ; VRAM: colores del caracter 0xFF, tercio 2
	ld bc,00008h		;7588   ; 8 bytes
	ld a,011h		;758b
	call 00056h		;758d   ; BIOS FILVRM - Fills VRAM with value
	ret			;7590
coloca_imagen:		; Los caracteres por orden, doce filas
	ld hl,01880h		;7591   ; fila 4
	ld bc,00180h		;7594   ; 384
	ld d,080h		;7597   ; desde el 0x80
coloca_otro:
	ld a,d			;7599
	call 0004dh		;759a   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;759d
	inc d			;759e
	dec bc			;759f
	ld a,b			;75a0
	or c			;75a1
	jr nz,coloca_otro		;75a2
	ret			;75a4

; ----------------------------------------------------------------------
; DATOS g_tramo_00: Dibujo del tramo 0x00: 20 de ancho por 10 de alto
;   0x75a5..0x766d  (200 bytes)
DATA_g_tramo_00:
	defb 020h,051h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,022h,043h,020h	; 75a5   Q@@@@@@@@@@@@@@@"C 
	defb 021h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,032h,053h,020h	; 75b9  !@@@@@@@@@@@@@@@@2S 
	defb 031h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,042h,033h,050h	; 75cd  1@@@@@@@@@@@@@@@@B3P
	defb 041h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,052h,033h,020h	; 75e1  A@@@@@@@@@@@@@@@@R3 
	defb 051h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,022h,033h,033h,020h	; 75f5  Q@@@@@@@@@@@@@@@"33 
	defb 020h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,033h,033h,020h	; 7609   000000000000000033 
	defb 020h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,024h,024h,024h,030h,033h,033h,020h	; 761d   000000000000$$$033 
	defb 025h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,024h,024h,024h,030h,033h,033h,025h	; 7631  %000000000000$$$033%
	defb 025h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,034h,024h,024h,030h,033h,023h,025h	; 7645  %0000000000004$$03#%
	defb 025h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,024h,024h,024h,030h,023h,025h,025h	; 7659  %000000000000$$$0#%%

; ----------------------------------------------------------------------
; DATOS g_tramo_01: Dibujo del tramo 0x01: 8 de ancho por 12 de alto
;   0x766d..0x76a5  (56 bytes)
DATA_g_tramo_01:
	defb 020h,020h,02ch,03ch,03ch,02dh,020h,020h	; 766d    ,<<-  
	defb 020h,02ch,03ch,03ch,03ch,03ch,02dh,020h	; 7675   ,<<<<- 
	defb 020h,02eh,03ch,03ch,03ch,03ch,02fh,020h	; 767d   .<<<</ 
	defb 020h,020h,020h,02eh,03ch,02fh,020h,020h	; 7685     .</  
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; 768d          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; 7695          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; 769d          

; ----------------------------------------------------------------------
; DATOS g_tramo_02: Dibujo del tramo 0x02: 8 de ancho por 5 de alto
;   0x76a5..0x76cd  (40 bytes)
DATA_g_tramo_02:
	defb 020h,026h,027h,020h,026h,027h,020h,020h	; 76a5   &' &'  
	defb 020h,028h,029h,020h,028h,029h,020h,020h	; 76ad   () ()  
	defb 025h,02ah,02bh,025h,02ah,02bh,025h,025h	; 76b5  %*+%*+%%
	defb 035h,035h,035h,035h,035h,035h,035h,025h	; 76bd  5555555%
	defb 045h,045h,045h,045h,045h,045h,045h,025h	; 76c5  EEEEEEE%

; ----------------------------------------------------------------------
; DATOS g_tramo_03: Dibujo del tramo 0x03: 8 de ancho por 11 de alto
;   0x76cd..0x7725  (88 bytes)
DATA_g_tramo_03:
	defb 020h,020h,038h,037h,039h,020h,020h,020h	; 76cd    879   
	defb 020h,038h,037h,037h,037h,039h,020h,020h	; 76d5   87779  
	defb 038h,037h,037h,037h,037h,037h,039h,020h	; 76dd  8777779 
	defb 037h,037h,037h,037h,037h,037h,037h,020h	; 76e5  7777777 
	defb 037h,037h,037h,037h,037h,037h,037h,020h	; 76ed  7777777 
	defb 03ah,037h,037h,036h,037h,037h,03bh,020h	; 76f5  :77677; 
	defb 020h,03ah,037h,036h,037h,03bh,020h,020h	; 76fd   :767;  
	defb 020h,020h,020h,036h,020h,020h,020h,020h	; 7705     6    
	defb 025h,025h,025h,036h,025h,025h,025h,025h	; 770d  %%%6%%%%
	defb 025h,025h,046h,047h,048h,025h,025h,025h	; 7715  %%FGH%%%
	defb 025h,025h,025h,025h,025h,025h,025h,025h	; 771d  %%%%%%%%

; ----------------------------------------------------------------------
; DATOS g_tramo_04: Dibujo del tramo 0x04: 18 de ancho por 11 de alto
;   0x7725..0x77eb  (198 bytes)
DATA_g_tramo_04:
	defb 020h,090h,062h,062h,062h,062h,062h,062h,062h,062h,062h,062h,062h,062h,062h,061h,084h,020h	; 7725   .bbbbbbbbbbbbba. 
	defb 060h,062h,062h,062h,062h,062h,062h,062h,062h,062h,062h,062h,062h,062h,062h,071h,094h,020h	; 7737  `bbbbbbbbbbbbbbq. 
	defb 070h,062h,062h,062h,062h,062h,062h,062h,062h,062h,062h,062h,062h,062h,062h,081h,092h,093h	; 7749  pbbbbbbbbbbbbbb...
	defb 080h,062h,062h,062h,062h,063h,064h,064h,064h,064h,065h,062h,062h,062h,062h,091h,092h,020h	; 775b  .bbbbcddddebbbb.. 
	defb 090h,062h,062h,062h,062h,066h,067h,068h,069h,06ah,06bh,062h,062h,062h,061h,092h,092h,020h	; 776d  .bbbbfghijkbbba.. 
	defb 020h,072h,072h,072h,072h,064h,064h,064h,064h,064h,064h,072h,072h,072h,072h,092h,092h,020h	; 777f   rrrrddddddrrrr.. 
	defb 020h,072h,054h,055h,056h,044h,072h,073h,075h,072h,044h,054h,055h,056h,072h,092h,092h,020h	; 7791   rTUVDrsurDTUVr.. 
	defb 020h,072h,057h,058h,059h,044h,072h,074h,074h,072h,044h,057h,058h,059h,072h,092h,092h,020h	; 77a3   rWXYDrttrDWXYr.. 
	defb 025h,072h,05ah,05bh,05ch,044h,072h,074h,074h,072h,044h,05ah,05bh,05ch,072h,092h,092h,025h	; 77b5  %rZ[\DrttrDZ[\r..%
	defb 082h,082h,082h,082h,082h,044h,072h,074h,074h,072h,044h,082h,082h,082h,082h,082h,083h,025h	; 77c7  .....DrttrD......%
	defb 082h,082h,082h,082h,082h,044h,072h,074h,074h,072h,044h,082h,082h,082h,082h,082h,025h,025h	; 77d9  .....DrttrD.....%%

; ----------------------------------------------------------------------
; DATOS g_tramo_05: Dibujo del tramo 0x05: 18 de ancho por 13 de alto
;   0x77eb..0x78d5  (234 bytes)
DATA_g_tramo_05:
	defb 076h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,077h,088h	; 77eb  v...............w.
	defb 086h,095h,095h,095h,095h,095h,079h,085h,085h,07ah,095h,095h,095h,095h,095h,095h,087h,078h	; 77fd  ......y..z.......x
	defb 096h,095h,095h,095h,095h,079h,085h,03fh,03fh,085h,07ah,095h,095h,095h,095h,095h,097h,078h	; 780f  .....y.??.z......x
	defb 085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,078h,078h	; 7821  ................xx
	defb 085h,085h,085h,085h,03dh,03eh,085h,085h,085h,085h,03dh,03eh,085h,085h,085h,085h,078h,078h	; 7833  ....=>....=>....xx
	defb 085h,085h,085h,085h,03dh,03eh,085h,085h,085h,085h,03dh,03eh,085h,085h,085h,085h,078h,078h	; 7845  ....=>....=>....xx
	defb 085h,085h,085h,085h,03dh,03eh,085h,085h,085h,085h,03dh,03eh,085h,085h,085h,085h,078h,078h	; 7857  ....=>....=>....xx
	defb 085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,078h,078h	; 7869  ................xx
	defb 085h,085h,085h,085h,03dh,085h,04ch,04ch,04ch,04ch,085h,03eh,085h,085h,085h,085h,078h,078h	; 787b  ....=.LLLL.>....xx
	defb 085h,085h,085h,085h,03dh,085h,04ch,04ch,04ch,04ch,085h,03eh,085h,085h,085h,085h,078h,078h	; 788d  ....=.LLLL.>....xx
	defb 085h,085h,085h,085h,0a0h,0a1h,04ch,04dh,04dh,04ch,0a0h,0a1h,085h,085h,085h,085h,078h,078h	; 789f  ......LMML......xx
	defb 085h,085h,085h,085h,0a2h,0a3h,04ch,04ch,04ch,04ch,0a2h,0a3h,085h,085h,085h,085h,078h,098h	; 78b1  ......LLLL......x.
	defb 085h,085h,085h,085h,0a4h,0a5h,049h,04ah,04ah,04bh,0a4h,0a5h,085h,085h,085h,085h,098h,025h	; 78c3  ......IJJK.......%

; ----------------------------------------------------------------------
; DATOS g_tramo_06: Dibujo del tramo 0x06: 18 de ancho por 12 de alto
;   0x78d5..0x79ad  (216 bytes)
DATA_g_tramo_06:
	defb 020h,020h,020h,020h,020h,038h,07bh,039h,020h,020h,020h,020h,020h,038h,037h,039h,020h,020h	; 78d5       8{9     879  
	defb 020h,020h,020h,020h,038h,07bh,07bh,07bh,07bh,039h,020h,038h,039h,07bh,07bh,07bh,039h,020h	; 78e7      8{{{{9 89{{{9 
	defb 020h,020h,020h,038h,07bh,037h,07bh,07bh,07bh,07bh,038h,07bh,037h,07bh,07bh,07bh,07bh,020h	; 78f9     8{7{{{{8{7{{{{ 
	defb 020h,038h,037h,039h,07bh,07bh,037h,07bh,07bh,07bh,037h,037h,037h,039h,07bh,07bh,07bh,039h	; 790b   879{{7{{{7779{{{9
	defb 020h,037h,037h,07bh,039h,07bh,07bh,07bh,037h,07bh,037h,037h,037h,037h,07bh,07bh,07bh,037h	; 791d   77{9{{{7{7777{{{7
	defb 038h,037h,07bh,037h,037h,07bh,037h,037h,07bh,07bh,037h,037h,07bh,037h,036h,07bh,07bh,037h	; 792f  87{77{77{{77{76{{7
	defb 07bh,037h,037h,037h,037h,07bh,036h,07bh,07bh,03bh,037h,07bh,037h,037h,036h,07bh,07bh,03bh	; 7941  {7777{6{{;7{776{{;
	defb 037h,07bh,036h,07bh,037h,07bh,036h,07bh,03bh,03ah,037h,036h,037h,03bh,036h,07bh,03bh,020h	; 7953  7{6{7{6{;:767;6{; 
	defb 03ah,037h,036h,07bh,03bh,020h,036h,020h,020h,020h,020h,036h,020h,020h,036h,020h,020h,020h	; 7965  :76{; 6    6  6   
	defb 025h,025h,036h,025h,025h,025h,036h,025h,025h,025h,025h,036h,025h,025h,036h,025h,025h,025h	; 7977  %%6%%%6%%%%6%%6%%%
	defb 04fh,04eh,06ch,06dh,04fh,04eh,06ch,04fh,06dh,06dh,04fh,06dh,06dh,04eh,06dh,04eh,06ch,06dh	; 7989  ONlmONlOmmOmmNmNlm
	defb 06fh,05dh,06eh,06fh,05dh,06eh,05dh,06eh,06fh,05dh,06fh,06eh,05dh,06eh,06eh,06fh,06fh,06eh	; 799b  o]no]n]no]on]nnoon

; ----------------------------------------------------------------------
; DATOS g_tramo_07: Dibujo del tramo 0x07: 17 de ancho por 9 de alto
;   0x79ad..0x7a46  (153 bytes)
DATA_g_tramo_07:
	defb 020h,096h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,077h,088h,020h	; 79ad   .............w. 
	defb 076h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,087h,078h,08ah	; 79be  v..............x.
	defb 086h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,097h,078h,020h	; 79cf  ...............x 
	defb 096h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,095h,077h,078h,078h,020h	; 79e0  .............wxx 
	defb 020h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,078h,078h,020h	; 79f1   .............xx 
	defb 020h,085h,085h,085h,085h,03dh,085h,085h,085h,085h,089h,089h,089h,085h,078h,078h,020h	; 7a02   ....=........xx 
	defb 025h,085h,085h,085h,085h,03eh,085h,085h,085h,085h,089h,089h,089h,085h,078h,078h,025h	; 7a13  %....>........xx%
	defb 025h,085h,085h,085h,085h,03dh,085h,085h,085h,085h,099h,089h,089h,085h,078h,098h,025h	; 7a24  %....=........x.%
	defb 025h,085h,085h,085h,085h,085h,085h,085h,085h,085h,089h,089h,089h,085h,098h,025h,025h	; 7a35  %..............%%

; ----------------------------------------------------------------------
; DATOS g_tramo_08: Dibujo del tramo 0x08: 8 de ancho por 13 de alto
;   0x7a46..0x7aae  (104 bytes)
DATA_g_tramo_08:
	defb 020h,020h,02ch,03ch,02dh,020h,020h,020h	; 7a46    ,<-   
	defb 02ch,03ch,03ch,03ch,03ch,02dh,020h,020h	; 7a4e  ,<<<<-  
	defb 03ch,03ch,07ch,07bh,07dh,03ch,020h,020h	; 7a56  <<|{}<  
	defb 02eh,03ch,037h,037h,037h,02fh,020h,020h	; 7a5e  .<777/  
	defb 020h,038h,07bh,037h,037h,039h,020h,020h	; 7a66   8{779  
	defb 020h,07bh,037h,07bh,037h,037h,039h,020h	; 7a6e   {7{779 
	defb 038h,037h,07bh,037h,037h,07bh,07bh,020h	; 7a76  87{77{{ 
	defb 07bh,037h,037h,07bh,037h,037h,07bh,020h	; 7a7e  {77{77{ 
	defb 07bh,07bh,037h,036h,037h,07bh,07bh,020h	; 7a86  {{767{{ 
	defb 03ah,07bh,07bh,036h,07bh,07bh,03bh,020h	; 7a8e  :{{6{{; 
	defb 025h,025h,025h,036h,025h,025h,025h,025h	; 7a96  %%%6%%%%
	defb 025h,025h,046h,047h,048h,025h,025h,025h	; 7a9e  %%FGH%%%
	defb 025h,025h,025h,025h,025h,025h,025h,025h	; 7aa6  %%%%%%%%

; ----------------------------------------------------------------------
; DATOS g_tramo_09: Dibujo del tramo 0x09: 9 de ancho por 10 de alto
;   0x7aae..0x7aed  (63 bytes)
DATA_g_tramo_09:
	defb 020h,020h,020h,02ch,03ch,02dh,020h,020h,020h	; 7aae     ,<-   
	defb 020h,02ch,03ch,03ch,03ch,03ch,02dh,020h,020h	; 7ab7   ,<<<<-  
	defb 020h,02eh,03ch,03ch,03ch,03ch,02fh,020h,020h	; 7ac0   .<<<</  
	defb 020h,020h,02eh,03ch,03ch,02fh,020h,020h,020h	; 7ac9    .<</   
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h	; 7ad2           
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h	; 7adb           
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h	; 7ae4           

; ----------------------------------------------------------------------
; DATOS g_tramo_0A: Dibujo del tramo 0x0A: 9 de ancho por 3 de alto
;   0x7aed..0x7b08  (27 bytes)
DATA_g_tramo_0A:
	defb 025h,025h,0a6h,0a7h,0a6h,0a7h,0a6h,0a6h,025h	; 7aed  %%......%
	defb 025h,0aah,0a8h,0a9h,0a8h,0a9h,0a8h,0a9h,0aah	; 7af6  %........
	defb 0abh,0aah,0aah,0abh,0aah,0abh,0aah,0abh,025h	; 7aff  ........%

; ----------------------------------------------------------------------
; DATOS g_tramo_0B: Dibujo del tramo 0x0B: 11 de ancho por 4 de alto
;   0x7b08..0x7b34  (44 bytes)
DATA_g_tramo_0B:
	defb 020h,020h,020h,0ach,07eh,07eh,07eh,0adh,020h,020h,020h	; 7b08     .~~~.   
	defb 025h,025h,025h,08bh,08ch,08dh,08eh,08fh,0abh,0aah,025h	; 7b13  %%%.......%
	defb 025h,025h,0abh,0aeh,07fh,07fh,07fh,0afh,0abh,025h,025h	; 7b1e  %%.......%%
	defb 025h,0aah,0abh,0abh,0aah,0abh,0abh,0abh,025h,025h,025h	; 7b29  %.......%%%

; ----------------------------------------------------------------------
; DATOS g_tramo_0C: Dibujo del tramo 0x0C: 10 de ancho por 3 de alto
;   0x7b34..0x7b52  (30 bytes)
DATA_g_tramo_0C:
	defb 025h,09ah,09bh,025h,09ah,09bh,025h,09ah,09bh,025h	; 7b34  %..%..%..%
	defb 025h,09ch,09dh,025h,09ch,09dh,025h,09ch,09dh,025h	; 7b3e  %..%..%..%
	defb 035h,035h,035h,035h,035h,035h,035h,035h,035h,035h	; 7b48  5555555555

; ----------------------------------------------------------------------
; DATOS g_tramo_0D: Dibujo del tramo 0x0D: 5 de ancho por 3 de alto
;   0x7b52..0x7b61  (15 bytes)
DATA_g_tramo_0D:
	defb 025h,025h,025h,025h,09eh	; 7b52
	defb 025h,025h,025h,09eh,09fh	; 7b57
	defb 025h,025h,09fh,09fh,09eh	; 7b5c

; ----------------------------------------------------------------------
; DATOS g_tramo_0E: Dibujo del tramo 0x0E: 5 de ancho por 3 de alto
;   0x7b61..0x7b70  (15 bytes)
DATA_g_tramo_0E:
	defb 09eh,09fh,09eh,025h,025h	; 7b61
	defb 09eh,09fh,025h,025h,025h	; 7b66
	defb 09eh,025h,025h,025h,025h	; 7b6b

; ----------------------------------------------------------------------
; DATOS g_tramo_0F: Dibujo del tramo 0x0F: 7 de ancho por 12 de alto
;   0x7b70..0x7baf  (63 bytes)
DATA_g_tramo_0F:
	defb 020h,020h,02ch,03ch,02dh,020h,020h	; 7b70
	defb 02ch,03ch,03ch,03ch,03ch,02dh,020h	; 7b77
	defb 03ch,03ch,03ch,03ch,03ch,03ch,020h	; 7b7e
	defb 02eh,03ch,03ch,03ch,03ch,02fh,020h	; 7b85
	defb 020h,02eh,03ch,02fh,020h,020h,020h	; 7b8c
	defb 020h,020h,020h,020h,020h,020h,020h	; 7b93
	defb 020h,020h,020h,020h,020h,020h,020h	; 7b9a
	defb 020h,020h,020h,020h,020h,020h,020h	; 7ba1
	defb 020h,020h,020h,020h,020h,020h,020h	; 7ba8

; ----------------------------------------------------------------------
; DATOS g_tramo_10: Dibujo del tramo 0x10: 7 de ancho por 3 de alto
;   0x7baf..0x7bc4  (21 bytes)
DATA_g_tramo_10:
	defb 09fh,09fh,09eh,09fh,09eh,09eh,09fh	; 7baf
	defb 09eh,09eh,09fh,09fh,09eh,09fh,09eh	; 7bb6
	defb 09eh,09fh,09eh,09eh,09fh,09fh,09eh	; 7bbd

; ----------------------------------------------------------------------
; DATOS g_tramo_11: Dibujo del tramo 0x11: 7 de ancho por 5 de alto
;   0x7bc4..0x7be7  (35 bytes)
DATA_g_tramo_11:
	defb 020h,064h,064h,064h,064h,0b9h,064h	; 7bc4
	defb 020h,066h,067h,068h,069h,06ah,0b8h	; 7bcb
	defb 09fh,064h,064h,064h,064h,0bah,064h	; 7bd2
	defb 09eh,09eh,0bbh,09fh,09eh,0bbh,09eh	; 7bd9
	defb 09eh,09fh,09eh,09eh,09fh,09fh,09eh	; 7be0

; ----------------------------------------------------------------------
; DATOS g_tramo_12: Dibujo del tramo 0x12: 12 de ancho por 12 de alto
;   0x7be7..0x7c77  (144 bytes)
DATA_g_tramo_12:
	defb 020h,020h,020h,020h,020h,0cfh,0d0h,020h,020h,020h,020h,020h	; 7be7       ..     
	defb 020h,020h,020h,020h,0cfh,0d9h,0dah,0d0h,020h,020h,020h,020h	; 7bf3      ....    
	defb 020h,020h,020h,020h,020h,0ddh,0deh,020h,020h,020h,020h,020h	; 7bff       ..     
	defb 020h,020h,020h,020h,0cfh,0cch,0cch,0d0h,020h,020h,020h,020h	; 7c0b      ....    
	defb 020h,020h,020h,0cfh,0cch,0cch,0cch,0cch,0d0h,020h,020h,020h	; 7c17     ......   
	defb 020h,020h,0cfh,0cch,03fh,03fh,03fh,03fh,0cch,0d0h,020h,020h	; 7c23    ..????..  
	defb 020h,0cfh,0cch,0cch,0cch,0cch,0cch,0cch,0cch,0cch,0d0h,020h	; 7c2f   .......... 
	defb 0cfh,0cch,0cch,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0cch,0cch,0d0h	; 7c3b  ............
	defb 020h,0cch,0d3h,0d3h,0d4h,04ch,04ch,0d4h,0d3h,0d3h,0cch,020h	; 7c47   ....LL.... 
	defb 025h,0cch,0d3h,0d3h,0d4h,04ch,04ch,0d4h,0d3h,0d3h,0cch,025h	; 7c53  %....LL....%
	defb 025h,0cch,0cch,0cch,0d4h,04ch,04ch,0d4h,0cch,0cch,0cch,025h	; 7c5f  %....LL....%
	defb 025h,0d7h,0d7h,0d7h,049h,04ah,04ah,04bh,0d7h,0d7h,0d7h,025h	; 7c6b  %...IJJK...%

; ----------------------------------------------------------------------
; DATOS g_tramo_13: Dibujo del tramo 0x13: 18 de ancho por 13 de alto
;   0x7c77..0x7d61  (234 bytes)
DATA_g_tramo_13:
	defb 0f0h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f4h,088h	; 7c77  ..................
	defb 0f1h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f5h,078h	; 7c89  .................x
	defb 0f2h,0f3h,0f3h,0f7h,03fh,03fh,0f8h,0f3h,0f3h,0f7h,03fh,03fh,0f8h,0f3h,0f3h,0f3h,0f6h,078h	; 7c9b  ....??....??.....x
	defb 085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,078h,078h	; 7cad  ................xx
	defb 085h,085h,085h,085h,03dh,03eh,085h,085h,085h,085h,03dh,03eh,085h,085h,085h,085h,078h,078h	; 7cbf  ....=>....=>....xx
	defb 085h,085h,085h,085h,03dh,03eh,085h,085h,085h,085h,03dh,03eh,085h,085h,085h,085h,078h,078h	; 7cd1  ....=>....=>....xx
	defb 085h,085h,085h,085h,03dh,03eh,085h,085h,085h,085h,03dh,03eh,085h,085h,085h,085h,078h,078h	; 7ce3  ....=>....=>....xx
	defb 085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,085h,078h,078h	; 7cf5  ................xx
	defb 085h,0f9h,0f9h,0f9h,0f9h,03eh,085h,085h,085h,085h,03dh,03eh,085h,085h,085h,085h,078h,078h	; 7d07  .....>....=>....xx
	defb 085h,0f9h,0f9h,0f9h,0f9h,03eh,085h,085h,085h,085h,03dh,03eh,085h,085h,085h,085h,078h,078h	; 7d19  .....>....=>....xx
	defb 085h,0f9h,0fah,0fah,0f9h,03eh,085h,085h,085h,085h,03dh,03eh,085h,085h,085h,085h,078h,078h	; 7d2b  .....>....=>....xx
	defb 085h,0f9h,0f9h,0f9h,0f9h,085h,0a0h,0a1h,0a0h,0a1h,0a0h,0a1h,0a0h,0a1h,0a0h,0a1h,078h,078h	; 7d3d  ................xx
	defb 085h,0f9h,0f9h,0f9h,0f9h,085h,0a2h,0a3h,0a2h,0a3h,0a2h,0a3h,0a2h,0a3h,0a2h,0a3h,078h,078h	; 7d4f  ................xx

; ======================================================================
; CODIGO 0x7d61..0x7d68  (7 bytes)
; ======================================================================


repon_zapatillas:		; El icono, despues del recuento
	call pinta_zapatillas		;7d61
	call sube_sprites		;7d64
	ret			;7d67

; ----------------------------------------------------------------------
; DATOS relleno_7D68: Relleno: 0x73
;   0x7d68..0x7fff  (663 bytes)
DATA_relleno_7D68:
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7d68  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7d88  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7da8  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7dc8  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7de8  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7e08  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7e28  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7e48  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7e68  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7e88  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7ea8  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7ec8  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7ee8  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7f08  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7f28  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7f48  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7f68  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7f88  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7fa8  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7fc8  ssssssssssssssssssssssssssssssss
	defb 073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h,073h	; 7fe8  sssssssssssssssssssssss

; ----------------------------------------------------------------------
; DATOS ultimo_byte: 0xFF
;   0x7fff..0x8000  (1 bytes)
DATA_ultimo_byte:
	defb 0ffh	; 7fff

; ----------------------------------------------------------------------
; DATOS g_letras: Los 256 caracteres del tercio de abajo: panel, letras,
;   cifras de las zapatillas (0x8500), y en 0x8560-0x879F siete dibujos de
;   sprite que la ROM guarda ahi
;   0x8000..0x8800  (2048 bytes)
DATA_g_letras:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8000  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8008  ........
	defb 0ffh,0ffh,0ffh,0feh,0fch,0ffh,0ffh,0ffh	; 8010  ........
	defb 0ffh,0ffh,0ffh,0f8h,0f0h,0ffh,0ffh,0ffh	; 8018  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8020  ........
	defb 0fch,0f9h,0f3h,0e7h,0cfh,09fh,0c0h,0c0h	; 8028  ........
	defb 07fh,0dfh,0bfh,0ffh,0ffh,03fh,0ffh,0ffh	; 8030  .....?..
	defb 0e0h,0b1h,0fbh,0fah,0b7h,017h,0e3h,0ffh	; 8038  ........
	defb 000h,0f8h,07ch,0feh,0feh,0f9h,0f8h,0ffh	; 8040  ..|.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8048  ........
	defb 081h,0e7h,0e7h,0e7h,0e7h,0e7h,0e7h,0ffh	; 8050  ........
	defb 081h,0e7h,0e7h,0e7h,0e7h,0e7h,081h,0ffh	; 8058  ........
	defb 0c6h,0eeh,0feh,0feh,0d6h,0c6h,0c6h,0ffh	; 8060  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0feh,0ffh	; 8068  ........
	defb 0ffh,0feh,0feh,0feh,0feh,0feh,000h,0ffh	; 8070  ........
	defb 000h,0eeh,0a8h,0aeh,0a8h,0e8h,000h,000h	; 8078  ........
	defb 0ffh,0ffh,0fch,0e0h,0c0h,080h,080h,0ffh	; 8080  ........
	defb 0ffh,0ffh,0f8h,0ffh,0ffh,0ffh,0ffh,0ffh	; 8088  ........
	defb 0ffh,0ffh,0ffh,0feh,083h,0c7h,0c7h,0efh	; 8090  ........
	defb 0ffh,0ffh,0c0h,0ffh,0ffh,0ffh,0ffh,0f8h	; 8098  ........
	defb 0ffh,0ffh,0c0h,0f8h,0fch,0feh,0feh,0ffh	; 80a0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 80a8  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0f8h,0ffh,0ffh	; 80b0  ........
	defb 0efh,0c7h,0c7h,083h,0feh,0ffh,0ffh,0ffh	; 80b8  ........
	defb 0f8h,0ffh,0ffh,0ffh,0ffh,0c0h,0ffh,0ffh	; 80c0  ........
	defb 0ffh,0feh,0feh,0fch,0f8h,0c0h,0ffh,0ffh	; 80c8  ........
	defb 0c7h,0dbh,0dbh,0dbh,0c7h,0dfh,0ffh,0ffh	; 80d0  ........
	defb 09dh,093h,093h,092h,092h,09dh,0ffh,0ffh	; 80d8  ........
	defb 0b6h,0b6h,0b6h,0cfh,0c6h,0b9h,0ffh,0ffh	; 80e0  ........
	defb 0e1h,0cfh,0cfh,0cfh,0cfh,0e1h,0ffh,0ffh	; 80e8  ........
	defb 09fh,0d8h,0d8h,0f8h,0d8h,0d8h,0ffh,0ffh	; 80f0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 80f8  ........
	defb 0ffh,0ffh,0ffh,0feh,0feh,0feh,0feh,0feh	; 8100  ........
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 8108  ........
	defb 0ffh,0ffh,0ffh,080h,080h,080h,080h,080h	; 8110  ........
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; 8118  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8120  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 8128  ........
	defb 0feh,0feh,0feh,0feh,0feh,0ffh,0ffh,0ffh	; 8130  ........
	defb 000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh	; 8138  ........
	defb 080h,080h,080h,080h,080h,0ffh,0ffh,0ffh	; 8140  ........
	defb 038h,04ch,0c6h,0c6h,0c6h,064h,038h,000h	; 8148  8L...d8.
	defb 018h,038h,018h,018h,018h,018h,07eh,000h	; 8150  .8....~.
	defb 07ch,0c6h,00eh,03ch,078h,0e0h,0feh,000h	; 8158  |..<x...
	defb 07ch,0c6h,006h,03ch,006h,0c6h,07ch,000h	; 8160  |..<..|.
	defb 01ch,03ch,06ch,0cch,0cch,0feh,00ch,000h	; 8168  .<l.....
	defb 0fch,0c0h,0fch,006h,006h,0c6h,07ch,000h	; 8170  ......|.
	defb 03ch,060h,0c0h,0fch,0c6h,0c6h,07ch,000h	; 8178  <`....|.
	defb 0feh,0c6h,00ch,018h,030h,030h,030h,000h	; 8180  ....000.
	defb 078h,0c4h,0e4h,078h,09eh,086h,07ch,000h	; 8188  x..x..|.
	defb 07ch,0c6h,0c6h,07eh,006h,00ch,078h,000h	; 8190  |..~..x.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8198  ........
	defb 038h,06ch,0c6h,0c6h,0feh,0c6h,0c6h,000h	; 81a0  8l......
	defb 0fch,0c6h,0c6h,0fch,0c6h,0c6h,0fch,000h	; 81a8  ........
	defb 03ch,066h,0c0h,0c0h,0c0h,066h,03ch,000h	; 81b0  <f...f<.
	defb 0f8h,0cch,0c6h,0c6h,0c6h,0cch,0f8h,000h	; 81b8  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0feh,000h	; 81c0  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0c0h,000h	; 81c8  ........
	defb 03eh,060h,0c0h,0ceh,0c6h,066h,03eh,000h	; 81d0  >`...f>.
	defb 0c6h,0c6h,0c6h,0feh,0c6h,0c6h,0c6h,000h	; 81d8  ........
	defb 07eh,018h,018h,018h,018h,018h,07eh,000h	; 81e0  ~.....~.
	defb 006h,006h,006h,006h,0c6h,0c6h,07ch,000h	; 81e8  ......|.
	defb 0c6h,0cch,0d8h,0f0h,0d8h,0cch,0c6h,000h	; 81f0  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0feh,000h	; 81f8  ........
	defb 0c6h,0eeh,0feh,0feh,0d6h,0c6h,0c6h,000h	; 8200  ........
	defb 0c6h,0e6h,0f6h,0feh,0deh,0ceh,0c6h,000h	; 8208  ........
	defb 07ch,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; 8210  |.....|.
	defb 0fch,0c6h,0c6h,0c6h,0fch,0c0h,0c0h,000h	; 8218  ........
	defb 07ch,0c6h,0c6h,0c6h,0deh,0cch,076h,000h	; 8220  |.....v.
	defb 0fch,0c6h,0c6h,0ceh,0f8h,0dch,0ceh,000h	; 8228  ........
	defb 078h,0cch,0c0h,07ch,006h,0c6h,07ch,000h	; 8230  x..|..|.
	defb 07eh,018h,018h,018h,018h,018h,018h,000h	; 8238  ~.......
	defb 0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; 8240  ......|.
	defb 0c6h,0c6h,0c6h,0c6h,06ch,038h,010h,000h	; 8248  ....l8..
	defb 0c6h,0c6h,0d6h,0feh,0feh,0eeh,0c6h,000h	; 8250  ........
	defb 0c6h,0eeh,07ch,038h,07ch,0eeh,0c6h,000h	; 8258  ..|8|...
	defb 066h,066h,066h,03ch,018h,018h,018h,000h	; 8260  fff<....
	defb 0feh,00eh,01ch,038h,070h,0e0h,0feh,000h	; 8268  ...8p...
	defb 000h,000h,000h,000h,000h,030h,030h,000h	; 8270  .....00.
	defb 000h,000h,000h,000h,030h,030h,010h,020h	; 8278  ....00. 
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch	; 8280  <B....B<
	defb 00eh,018h,018h,018h,018h,018h,00eh,000h	; 8288  ........
	defb 0e0h,030h,030h,030h,030h,030h,0e0h,000h	; 8290  .00000..
	defb 00ch,01ch,01ch,018h,018h,000h,030h,000h	; 8298  ......0.
	defb 0c3h,0bdh,0bdh,0a5h,0bdh,0a1h,0bdh,0c3h	; 82a0  ........
	defb 0c6h,0eeh,0feh,0feh,0d6h,0c6h,0c6h,0ffh	; 82a8  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0e7h,0e7h,0ffh	; 82b0  ........
	defb 081h,0e7h,0e7h,0e7h,0e7h,0e7h,081h,0ffh	; 82b8  ........
	defb 0c3h,099h,0c0h,0c0h,0c0h,099h,0c3h,0ffh	; 82c0  ........
	defb 0c6h,0c6h,0c6h,0feh,0c6h,0c6h,0c6h,0ffh	; 82c8  ........
	defb 0c6h,0e6h,0f6h,0feh,0deh,0ceh,0c6h,0ffh	; 82d0  ........
	defb 083h,0c6h,0c6h,0c6h,0c6h,0c6h,083h,0ffh	; 82d8  ........
	defb 087h,0cch,0c0h,083h,0f9h,0c6h,083h,0ffh	; 82e0  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0feh,0ffh	; 82e8  ........
	defb 0ceh,0dch,0f8h,0f0h,0f8h,0dch,0ceh,0ffh	; 82f0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 82f8  ........
	defb 03ch,072h,070h,0e0h,0e0h,0e4h,078h,000h	; 8300  <rp...x.
	defb 03ch,072h,072h,0e2h,0e4h,0e4h,078h,000h	; 8308  <rr...x.
	defb 031h,071h,07bh,0feh,0eeh,0e6h,0c4h,000h	; 8310  1q{.....
	defb 03ch,072h,070h,0eeh,0e6h,0e4h,078h,000h	; 8318  <rp...x.
	defb 03ch,072h,072h,0e2h,0fch,0ech,0c4h,000h	; 8320  <rr.....
	defb 03ch,072h,072h,0e2h,0feh,0e6h,0c4h,000h	; 8328  <rr.....
	defb 0feh,038h,038h,070h,070h,070h,060h,000h	; 8330  .88ppp`.
	defb 031h,071h,073h,0e2h,0e6h,0e6h,07ch,000h	; 8338  1qs...|.
	defb 030h,070h,070h,0e0h,0e0h,0e0h,07eh,000h	; 8340  0pp...~.
	defb 03ch,072h,072h,0e2h,0feh,0e6h,0c4h,000h	; 8348  <rr.....
	defb 0feh,038h,038h,070h,070h,070h,060h,000h	; 8350  .88ppp`.
	defb 07ch,038h,038h,030h,070h,070h,0f8h,000h	; 8358  |880pp..
	defb 03ch,072h,072h,0e2h,0e4h,0e4h,078h,000h	; 8360  <rr...x.
	defb 031h,071h,07bh,0feh,0eeh,0e6h,0c4h,000h	; 8368  1q{.....
	defb 03ch,072h,060h,03ch,006h,0ceh,07ch,000h	; 8370  <r`<..|.
	defb 01ch,01ch,038h,038h,030h,000h,060h,000h	; 8378  ..880.`.
	defb 066h,066h,066h,03ch,018h,018h,018h,000h	; 8380  fff<....
	defb 07ch,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; 8388  |.....|.
	defb 0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; 8390  ......|.
	defb 03ch,066h,0c0h,0c0h,0c0h,066h,03ch,000h	; 8398  <f...f<.
	defb 0c6h,0eeh,0feh,0feh,0d6h,0c6h,0c6h,000h	; 83a0  ........
	defb 0fch,0c6h,0c6h,0c6h,0fch,0c0h,0c0h,000h	; 83a8  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0feh,000h	; 83b0  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0feh,000h	; 83b8  ........
	defb 07eh,018h,018h,018h,018h,018h,018h,000h	; 83c0  ~.......
	defb 0f8h,0cch,0c6h,0c6h,0c6h,0cch,0f8h,000h	; 83c8  ........
	defb 038h,06ch,0c6h,0c6h,0feh,0c6h,0c6h,000h	; 83d0  8l......
	defb 0fch,0c6h,0c6h,0ceh,0f8h,0cch,0c6h,000h	; 83d8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 83e0  ........
	defb 0c6h,0e6h,0f6h,0feh,0deh,0ceh,0c6h,000h	; 83e8  ........
	defb 078h,0cch,0c0h,07ch,006h,0c6h,07ch,000h	; 83f0  x..|..|.
	defb 0c6h,0c6h,0c6h,0feh,0c6h,0c6h,0c6h,000h	; 83f8  ........
	defb 0c6h,0c6h,0c6h,0c6h,06ch,038h,010h,000h	; 8400  ....l8..
	defb 07eh,018h,018h,018h,018h,018h,07eh,000h	; 8408  ~.....~.
	defb 0fch,0c6h,0c6h,0fch,0c6h,0c6h,0fch,000h	; 8410  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0c0h,000h	; 8418  ........
	defb 0fch,0c6h,0c6h,0c6h,0fch,0c0h,0c0h,000h	; 8420  ........
	defb 07ch,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; 8428  |.....|.
	defb 0c6h,0e6h,0f6h,0feh,0deh,0ceh,0c6h,000h	; 8430  ........
	defb 0cch,0cch,0cch,078h,030h,030h,030h,000h	; 8438  ...x000.
	defb 07eh,018h,018h,018h,018h,018h,07eh,000h	; 8440  ~.....~.
	defb 03ch,066h,0c0h,0c0h,0c0h,066h,03ch,000h	; 8448  <f...f<.
	defb 000h,000h,000h,000h,000h,060h,060h,000h	; 8450  .....``.
	defb 0fch,0c6h,0c6h,0c6h,0fch,0c0h,0c0h,000h	; 8458  ........
	defb 0fch,0c6h,0c6h,0ceh,0f8h,0cch,0c6h,000h	; 8460  ........
	defb 07ch,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; 8468  |.....|.
	defb 03eh,060h,0c0h,0ceh,0c6h,066h,03eh,000h	; 8470  >`...f>.
	defb 038h,06ch,0c6h,0c6h,0feh,0c6h,0c6h,000h	; 8478  8l......
	defb 0c6h,0eeh,0feh,0feh,0d6h,0c6h,0c6h,000h	; 8480  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0feh,000h	; 8488  ........
	defb 0c6h,0eeh,0feh,0feh,0d6h,0c6h,0c6h,000h	; 8490  ........
	defb 000h,000h,000h,000h,000h,030h,030h,000h	; 8498  .....00.
	defb 0fch,030h,030h,030h,030h,030h,0fch,000h	; 84a0  .00000..
	defb 07ch,0feh,0d6h,0d6h,0fah,0c6h,07ch,000h	; 84a8  |.....|.
	defb 01ch,022h,062h,0beh,0dch,0fah,074h,000h	; 84b0  ."b...t.
	defb 000h,000h,044h,028h,010h,028h,044h,000h	; 84b8  ..D(.(D.
	defb 07eh,018h,018h,018h,018h,018h,018h,000h	; 84c0  ~.......
	defb 0c6h,0c6h,0c6h,0feh,0c6h,0c6h,0c6h,000h	; 84c8  ........
	defb 038h,06ch,0c6h,0c6h,0feh,0c6h,0c6h,000h	; 84d0  8l......
	defb 0c6h,0e6h,0f6h,0feh,0deh,0ceh,0c6h,000h	; 84d8  ........
	defb 0c6h,0cch,0d8h,0f0h,0d8h,0cch,0c6h,000h	; 84e0  ........
	defb 066h,066h,066h,03ch,018h,018h,018h,000h	; 84e8  fff<....
	defb 07ch,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; 84f0  |.....|.
	defb 0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; 84f8  ......|.
	defb 078h,08ch,01ch,078h,0e0h,0fch,000h,000h	; 8500  x..x....
	defb 0fch,00ch,078h,00ch,08ch,078h,000h,000h	; 8508  ..x..x..
	defb 038h,078h,0d8h,0d8h,0fch,018h,000h,000h	; 8510  8x......
	defb 0fch,0c0h,0f8h,00ch,00ch,0f8h,000h,000h	; 8518  ........
	defb 078h,0c0h,0f8h,0cch,0cch,078h,000h,000h	; 8520  x....x..
	defb 0fch,0cch,018h,030h,030h,030h,000h,000h	; 8528  ...000..
	defb 078h,0cch,078h,0cch,0cch,078h,000h,000h	; 8530  x.x..x..
	defb 078h,0cch,0cch,07ch,00ch,078h,000h,000h	; 8538  x..|.x..
	defb 078h,0cch,00ch,038h,030h,000h,030h,000h	; 8540  x..80.0.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8548  ........
	defb 080h,080h,080h,080h,084h,088h,070h,000h	; 8550  ......p.
	defb 008h,07eh,008h,07eh,038h,04ch,03ah,000h	; 8558  .~.~8L:.
	defb 008h,0feh,008h,038h,048h,038h,008h,000h	; 8560  ...8H8..
	defb 020h,020h,020h,020h,000h,000h,020h,000h	; 8568      .. .
	defb 0feh,0ffh,0feh,0feh,0feh,0ffh,0ffh,0ffh	; 8570  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8578  ........
	defb 01fh,07fh,0f0h,0efh,0ddh,05dh,01fh,00ch	; 8580  .....]..
	defb 087h,0d8h,07fh,03eh,01fh,000h,000h,000h	; 8588  ...>....
	defb 0f8h,0feh,01fh,0f7h,0bbh,0bah,0f8h,030h	; 8590  .......0
	defb 0e0h,010h,0fch,0f8h,0f8h,000h,000h,000h	; 8598  ........
	defb 03fh,07fh,0e0h,0dfh,0adh,0adh,03fh,011h	; 85a0  ?.....?.
	defb 00fh,030h,03bh,07fh,09fh,039h,030h,070h	; 85a8  .0;..90p
	defb 0e0h,0f8h,0f8h,07ch,0bch,0dch,0d8h,0c0h	; 85b0  ...|....
	defb 080h,060h,0f0h,0e8h,0c0h,0f0h,0f0h,010h	; 85b8  .`......
	defb 03fh,07fh,0e0h,0dfh,0adh,0adh,03fh,011h	; 85c0  ?.....?.
	defb 00fh,030h,03bh,03fh,01fh,00dh,00dh,01bh	; 85c8  .0;?....
	defb 0e0h,0f8h,0f8h,07ch,0bch,0dch,0d8h,0c0h	; 85d0  ...|....
	defb 080h,060h,0a0h,060h,0c0h,0c0h,080h,080h	; 85d8  .`.`....
	defb 007h,01fh,01fh,03eh,03dh,03bh,01bh,003h	; 85e0  ...>=;..
	defb 001h,006h,00fh,017h,003h,00fh,00fh,008h	; 85e8  ........
	defb 0fch,0feh,007h,0fbh,0b5h,0b5h,0fch,088h	; 85f0  ........
	defb 0f0h,00ch,0dch,0feh,0f9h,09ch,00ch,00eh	; 85f8  ........
	defb 007h,01fh,01fh,03eh,03dh,03bh,01bh,003h	; 8600  ...>=;..
	defb 001h,006h,005h,006h,003h,003h,001h,001h	; 8608  ........
	defb 0fch,0feh,007h,0fbh,0b5h,0b5h,0fch,088h	; 8610  ........
	defb 0f0h,00ch,0dch,0fch,0f8h,0b0h,0b0h,0d8h	; 8618  ........
	defb 000h,000h,0c0h,0f8h,0f3h,08fh,078h,0ffh	; 8620  ......x.
	defb 0ffh,0feh,0fch,07ch,00ch,004h,002h,001h	; 8628  ...|....
	defb 000h,03fh,070h,0f0h,0e0h,020h,0f7h,0fbh	; 8630  .?p.. ..
	defb 0fbh,03dh,01dh,01ch,05fh,0d0h,020h,0c0h	; 8638  .=.._. .
	defb 000h,080h,060h,018h,00eh,003h,0fbh,0fbh	; 8640  ..`.....
	defb 0fbh,0fah,0f4h,00ch,0fch,004h,002h,001h	; 8648  ........
	defb 000h,000h,000h,000h,000h,000h,0e0h,0fch	; 8650  ........
	defb 0ffh,03fh,01fh,01fh,01ch,010h,020h,0c0h	; 8658  .?.... .
	defb 05dh,055h,055h,055h,05dh,000h,000h,000h	; 8660  ]UUU]...
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8668  ........
	defb 0dch,054h,054h,054h,0dch,000h,000h,000h	; 8670  .TTT....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8678  ........
	defb 09bh,0a4h,0a4h,0a4h,09bh,000h,000h,000h	; 8680  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8688  ........
	defb 06ch,092h,092h,092h,06ch,000h,000h,000h	; 8690  l...l...
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8698  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 86a0  ........
	defb 000h,000h,000h,030h,020h,030h,038h,0fch	; 86a8  ...0 08.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 86b0  ........
	defb 000h,000h,000h,000h,000h,020h,038h,07fh	; 86b8  ..... 8.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 86c0  ........
	defb 000h,000h,000h,008h,00ch,03ch,038h,0fch	; 86c8  .....<8.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 86d0  ........
	defb 000h,000h,000h,000h,008h,00ch,038h,07fh	; 86d8  ......8.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 86e0  ........
	defb 000h,000h,000h,010h,038h,078h,038h,0fch	; 86e8  ....8x8.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 86f0  ........
	defb 000h,000h,000h,020h,000h,070h,038h,07fh	; 86f8  ... .p8.
	defb 000h,000h,00fh,001h,000h,001h,000h,000h	; 8700  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8708  ........
	defb 000h,0fch,0feh,0ffh,03fh,07eh,01ch,000h	; 8710  ....?~..
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8718  ........
	defb 000h,000h,001h,000h,001h,017h,000h,000h	; 8720  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8728  ........
	defb 000h,01ch,07eh,07fh,0ffh,0feh,0fch,000h	; 8730  ..~.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8738  ........
	defb 000h,000h,001h,001h,01dh,039h,07ch,07fh	; 8740  .....9|.
	defb 06fh,06fh,06fh,037h,03fh,01fh,00eh,000h	; 8748  ooo7?...
	defb 000h,0e0h,0f8h,000h,070h,038h,07ch,0fch	; 8750  ....p8|.
	defb 0fch,0fch,0fch,0f8h,0f8h,0f0h,0e0h,000h	; 8758  ........
	defb 000h,001h,002h,01eh,022h,046h,083h,080h	; 8760  ...."F..
	defb 090h,090h,090h,048h,040h,020h,011h,00eh	; 8768  ...H@ ..
	defb 0e0h,018h,004h,0f8h,088h,0c4h,082h,002h	; 8770  ........
	defb 002h,002h,002h,004h,004h,008h,010h,0e0h	; 8778  ........
	defb 000h,000h,00eh,01fh,01ch,003h,01dh,03eh	; 8780  .......>
	defb 03eh,004h,03bh,07dh,07dh,07dh,03bh,000h	; 8788  >.;}}};.
	defb 000h,030h,018h,00ch,0beh,0d6h,0d2h,0c0h	; 8790  .0......
	defb 0b8h,07ch,0bch,0dch,0d8h,0c0h,080h,000h	; 8798  .|......
	defb 000h,00eh,011h,020h,023h,01ch,022h,041h	; 87a0  ... #."A
	defb 041h,03bh,044h,082h,082h,082h,044h,03bh	; 87a8  A;D...D;
	defb 030h,048h,024h,0b2h,041h,029h,02dh,03ah	; 87b0  0H$.A)-:
	defb 044h,082h,042h,022h,024h,038h,040h,080h	; 87b8  D.B"$8@.
	defb 000h,0eeh,08ah,0eeh,08ah,08eh,000h,000h	; 87c0  ........
	defb 000h,0eeh,08ah,0eeh,082h,08eh,000h,000h	; 87c8  ........
	defb 000h,0eeh,08ah,0eeh,08ah,08ah,000h,000h	; 87d0  ........
	defb 000h,0e8h,088h,0eeh,08ah,08eh,000h,000h	; 87d8  ........
	defb 000h,0eeh,088h,0e8h,088h,08eh,000h,000h	; 87e0  ........
	defb 000h,0e2h,082h,0eeh,08ah,08eh,000h,000h	; 87e8  ........
	defb 000h,0eeh,088h,0eeh,088h,08eh,000h,000h	; 87f0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 87f8  ........

; ----------------------------------------------------------------------
; DATOS g_letras_color: Sus colores
;   0x8800..0x9000  (2048 bytes)
DATA_g_letras_color:
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 8800  ........
	defb 0e0h,0e0h,0e0h,0f0h,0f0h,0e0h,0e0h,0e0h	; 8808  ........
	defb 0e0h,0e0h,0e0h,0feh,0feh,0e0h,0e0h,0e0h	; 8810  ........
	defb 0e0h,0e0h,0e0h,0efh,0efh,0e0h,0e0h,0e0h	; 8818  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,040h	; 8820  .......@
	defb 0a8h,0a8h,0a8h,0a8h,0a8h,0a8h,08ah,0a4h	; 8828  ........
	defb 020h,020h,020h,020h,020h,060h,060h,060h	; 8830       ```
	defb 020h,020h,020h,020h,020h,020h,060h,060h	; 8838        ``
	defb 000h,020h,020h,020h,020h,062h,060h,060h	; 8840  .    b``
	defb 040h,040h,040h,040h,040h,040h,040h,040h	; 8848  @@@@@@@@
	defb 04eh,04eh,04eh,04eh,04eh,04eh,04eh,040h	; 8850  NNNNNNN@
	defb 04eh,04eh,04eh,04eh,04eh,04eh,04eh,040h	; 8858  NNNNNNN@
	defb 0e4h,0e4h,0e4h,0e4h,0e4h,0e4h,0e4h,040h	; 8860  .......@
	defb 0e4h,0e4h,0e4h,0e4h,0e4h,0e4h,0e4h,040h	; 8868  .......@
	defb 040h,030h,030h,030h,030h,030h,000h,040h	; 8870  @00000.@
	defb 000h,0d0h,0d0h,0d0h,0d0h,0d0h,000h,000h	; 8878  ........
	defb 040h,040h,048h,048h,048h,048h,048h,080h	; 8880  @@HHHHH.
	defb 040h,040h,084h,080h,080h,080h,080h,080h	; 8888  @@......
	defb 040h,040h,040h,048h,084h,084h,084h,084h	; 8890  @@@H....
	defb 040h,040h,048h,080h,080h,080h,080h,084h	; 8898  @@H.....
	defb 040h,040h,084h,084h,084h,084h,084h,040h	; 88a0  @@.....@
	defb 080h,080h,080h,080h,080h,080h,040h,040h	; 88a8  ......@@
	defb 080h,080h,080h,080h,080h,084h,040h,040h	; 88b0  ......@@
	defb 084h,084h,084h,084h,048h,040h,040h,040h	; 88b8  ....H@@@
	defb 084h,080h,080h,080h,080h,048h,040h,040h	; 88c0  .....H@@
	defb 040h,084h,084h,084h,084h,084h,040h,040h	; 88c8  @.....@@
	defb 048h,048h,048h,048h,048h,048h,040h,040h	; 88d0  HHHHHH@@
	defb 048h,084h,084h,084h,084h,048h,040h,040h	; 88d8  H....H@@
	defb 048h,048h,048h,084h,084h,048h,040h,040h	; 88e0  HHH..H@@
	defb 048h,048h,048h,048h,048h,048h,040h,040h	; 88e8  HHHHHH@@
	defb 048h,084h,084h,084h,084h,084h,040h,040h	; 88f0  H.....@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h	; 88f8  @@@@@@@@
	defb 040h,040h,040h,04fh,04fh,04fh,04fh,04fh	; 8900  @@@OOOOO
	defb 040h,040h,040h,0f0h,000h,000h,000h,000h	; 8908  @@@.....
	defb 040h,040h,040h,0f4h,0f4h,0f4h,0f4h,0f4h	; 8910  @@@.....
	defb 04fh,04fh,04fh,04fh,04fh,04fh,04fh,04fh	; 8918  OOOOOOOO
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8920  ........
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h	; 8928  ........
	defb 04fh,04fh,04fh,04fh,04fh,040h,040h,040h	; 8930  OOOOO@@@
	defb 000h,000h,000h,000h,0f0h,040h,040h,040h	; 8938  .....@@@
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,040h,040h,040h	; 8940  .....@@@
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8948  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8950  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8958  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8960  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8968  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8970  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8978  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8980  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8988  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8990  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8998  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 89a0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 89a8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 89b0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 89b8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 89c0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 89c8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 89d0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 89d8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 89e0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 89e8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 89f0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 89f8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8a00  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8a08  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8a10  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8a18  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8a20  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8a28  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8a30  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8a38  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8a40  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8a48  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8a50  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8a58  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8a60  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8a68  ........
	defb 000h,000h,000h,000h,000h,0f0h,0f0h,000h	; 8a70  ........
	defb 000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h	; 8a78  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8a80  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8a88  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8a90  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,000h,0f0h,000h	; 8a98  ........
	defb 04fh,04fh,0f4h,0f4h,0f4h,0f4h,04fh,04fh	; 8aa0  OO....OO
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,040h	; 8aa8  .......@
	defb 040h,040h,040h,040h,040h,04fh,04fh,040h	; 8ab0  @@@@@OO@
	defb 04fh,04fh,04fh,04fh,04fh,04fh,04fh,040h	; 8ab8  OOOOOOO@
	defb 04fh,04fh,0f4h,0f4h,0f4h,04fh,04fh,040h	; 8ac0  OO...OO@
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,040h	; 8ac8  .......@
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,040h	; 8ad0  .......@
	defb 04fh,0f4h,0f4h,0f4h,0f4h,0f4h,04fh,040h	; 8ad8  O.....O@
	defb 04fh,0f4h,0f4h,04fh,04fh,0f4h,04fh,040h	; 8ae0  O..OO.O@
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,040h	; 8ae8  .......@
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,040h	; 8af0  .......@
	defb 040h,040h,040h,040h,040h,040h,040h,040h	; 8af8  @@@@@@@@
	defb 060h,060h,060h,060h,060h,060h,060h,000h	; 8b00  ```````.
	defb 060h,060h,060h,060h,060h,060h,060h,000h	; 8b08  ```````.
	defb 060h,060h,060h,060h,060h,060h,060h,000h	; 8b10  ```````.
	defb 060h,060h,060h,060h,060h,060h,060h,000h	; 8b18  ```````.
	defb 060h,060h,060h,060h,060h,060h,060h,000h	; 8b20  ```````.
	defb 060h,060h,060h,060h,060h,060h,060h,000h	; 8b28  ```````.
	defb 060h,060h,060h,060h,060h,060h,060h,000h	; 8b30  ```````.
	defb 060h,060h,060h,060h,060h,060h,060h,000h	; 8b38  ```````.
	defb 060h,060h,060h,060h,060h,060h,060h,000h	; 8b40  ```````.
	defb 060h,060h,060h,060h,060h,060h,060h,000h	; 8b48  ```````.
	defb 060h,060h,060h,060h,060h,060h,060h,000h	; 8b50  ```````.
	defb 060h,060h,060h,060h,060h,060h,060h,000h	; 8b58  ```````.
	defb 060h,060h,060h,060h,060h,060h,060h,000h	; 8b60  ```````.
	defb 060h,060h,060h,060h,060h,060h,060h,000h	; 8b68  ```````.
	defb 060h,060h,060h,060h,060h,060h,060h,000h	; 8b70  ```````.
	defb 060h,060h,060h,060h,060h,000h,060h,000h	; 8b78  `````.`.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8b80  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8b88  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8b90  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8b98  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8ba0  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8ba8  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8bb0  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8bb8  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8bc0  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8bc8  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8bd0  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8bd8  PPPPPPP.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8be0  ........
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8be8  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8bf0  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8bf8  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8c00  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8c08  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8c10  PPPPPPP.
	defb 050h,050h,050h,050h,050h,050h,050h,000h	; 8c18  PPPPPPP.
	defb 080h,080h,080h,080h,080h,080h,080h,000h	; 8c20  ........
	defb 080h,080h,080h,080h,080h,080h,080h,000h	; 8c28  ........
	defb 080h,080h,080h,080h,080h,080h,080h,000h	; 8c30  ........
	defb 080h,080h,080h,080h,080h,080h,080h,000h	; 8c38  ........
	defb 080h,080h,080h,080h,080h,080h,080h,000h	; 8c40  ........
	defb 080h,080h,080h,080h,080h,080h,080h,000h	; 8c48  ........
	defb 000h,000h,000h,000h,000h,080h,080h,000h	; 8c50  ........
	defb 030h,030h,030h,030h,030h,030h,030h,000h	; 8c58  0000000.
	defb 030h,030h,030h,030h,030h,030h,030h,000h	; 8c60  0000000.
	defb 030h,030h,030h,030h,030h,030h,030h,000h	; 8c68  0000000.
	defb 030h,030h,030h,030h,030h,030h,030h,000h	; 8c70  0000000.
	defb 030h,030h,030h,030h,030h,030h,030h,000h	; 8c78  0000000.
	defb 030h,030h,030h,030h,030h,030h,030h,000h	; 8c80  0000000.
	defb 030h,030h,030h,030h,030h,030h,030h,000h	; 8c88  0000000.
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,000h	; 8c90  ........
	defb 000h,000h,000h,000h,000h,0b0h,0b0h,000h	; 8c98  ........
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,000h	; 8ca0  ........
	defb 060h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8ca8  ``......
	defb 080h,080h,080h,080h,080h,080h,080h,000h	; 8cb0  ........
	defb 000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h,000h	; 8cb8  ........
	defb 070h,070h,070h,070h,070h,070h,070h,000h	; 8cc0  ppppppp.
	defb 070h,070h,070h,070h,070h,070h,070h,000h	; 8cc8  ppppppp.
	defb 070h,070h,070h,070h,070h,070h,070h,000h	; 8cd0  ppppppp.
	defb 070h,070h,070h,070h,070h,070h,070h,000h	; 8cd8  ppppppp.
	defb 070h,070h,070h,070h,070h,070h,070h,000h	; 8ce0  ppppppp.
	defb 070h,070h,070h,070h,070h,070h,070h,000h	; 8ce8  ppppppp.
	defb 070h,070h,070h,070h,070h,070h,070h,000h	; 8cf0  ppppppp.
	defb 070h,070h,070h,070h,070h,070h,070h,000h	; 8cf8  ppppppp.
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h,000h	; 8d00  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h,000h	; 8d08  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h,000h	; 8d10  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h,000h	; 8d18  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h,000h	; 8d20  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h,000h	; 8d28  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h,000h	; 8d30  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h,000h	; 8d38  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,000h,0f0h,000h	; 8d40  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8d48  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8d50  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8d58  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8d60  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8d68  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8d70  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8d78  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8d80  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8d88  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8d90  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8d98  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8da0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8da8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8db0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8db8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8dc0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8dc8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8dd0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8dd8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8de0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8de8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8df0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8df8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e00  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e08  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e10  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e18  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e20  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e28  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e30  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e38  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e40  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e48  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e50  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e58  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e60  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e68  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e70  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e78  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e80  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e88  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e90  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8e98  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8ea0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8ea8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8eb0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8eb8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8ec0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8ec8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8ed0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8ed8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8ee0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8ee8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8ef0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8ef8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f00  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f08  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f10  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f18  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f20  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f28  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f30  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f38  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f40  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f48  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f50  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f58  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f60  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f68  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f70  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f78  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f80  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f88  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f90  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8f98  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8fa0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8fa8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8fb0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8fb8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8fc0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8fc8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8fd0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8fd8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8fe0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8fe8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8ff0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 8ff8  ........

; ----------------------------------------------------------------------
; DATOS g_calle: Los 256 caracteres de la calle
;   0x9000..0x9800  (2048 bytes)
DATA_g_calle:
	defb 0c7h,0b3h,0c6h,0c6h,0c6h,09bh,0c7h,0ffh	; 9000  ........
	defb 0e7h,0c7h,0e7h,0e7h,0e7h,0e7h,081h,0ffh	; 9008  ........
	defb 083h,0c6h,0f1h,0c3h,087h,0e0h,0feh,0ffh	; 9010  ........
	defb 083h,0c6h,0f9h,0c3h,0f9h,0c6h,083h,0ffh	; 9018  ........
	defb 0e3h,0c3h,093h,0cch,0cch,0feh,0f3h,0ffh	; 9020  ........
	defb 0fch,0c0h,0fch,0f9h,0f9h,0c6h,083h,0ffh	; 9028  ........
	defb 0c3h,09fh,0c0h,0fch,0c6h,0c6h,083h,0ffh	; 9030  ........
	defb 0feh,0c6h,0f9h,0f3h,0e7h,0cfh,0cfh,0ffh	; 9038  ........
	defb 087h,0c4h,0e4h,087h,09eh,086h,083h,0ffh	; 9040  ........
	defb 083h,0c6h,0c6h,081h,0f9h,0f3h,087h,0ffh	; 9048  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9050  ........
	defb 087h,0cch,0c0h,083h,0f9h,0c6h,083h,0ffh	; 9058  ........
	defb 0c3h,099h,0c0h,0c0h,0c0h,099h,0c3h,0ffh	; 9060  ........
	defb 083h,0c6h,0c6h,0c6h,0c6h,0c6h,083h,0ffh	; 9068  ........
	defb 0fch,0c6h,0c6h,0ceh,0f8h,0dch,0ceh,0ffh	; 9070  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0feh,0ffh	; 9078  ........
	defb 0c6h,0c6h,0c6h,0feh,0c6h,0c6h,0c6h,0ffh	; 9080  ........
	defb 081h,0e7h,0e7h,0e7h,0e7h,0e7h,081h,0ffh	; 9088  ........
	defb 0c1h,09fh,0c0h,0ceh,0c6h,099h,0c1h,0ffh	; 9090  ........
	defb 0c6h,0c6h,0c6h,0feh,0c6h,0c6h,0c6h,0ffh	; 9098  ........
	defb 083h,0feh,0d6h,0d6h,0fah,0c6h,083h,0ffh	; 90a0  ........
	defb 000h,07eh,0e0h,0e0h,0eeh,0e6h,07eh,000h	; 90a8  .~....~.
	defb 000h,07ch,0e6h,0e6h,0feh,0e6h,0e6h,000h	; 90b0  .|......
	defb 000h,0c6h,0eeh,0feh,0feh,0d6h,0c6h,000h	; 90b8  ........
	defb 000h,0feh,0e0h,0fch,0e0h,0e0h,0feh,000h	; 90c0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 90c8  ........
	defb 000h,07ch,0e6h,0e6h,0e6h,0e6h,07ch,000h	; 90d0  .|....|.
	defb 000h,0e6h,0e6h,0e6h,0ech,078h,030h,000h	; 90d8  .....x0.
	defb 000h,0feh,0e0h,0fch,0e0h,0e0h,0feh,000h	; 90e0  ........
	defb 000h,0fch,0e6h,0e6h,0feh,0ech,0e6h,000h	; 90e8  ........
	defb 092h,0d6h,0feh,0feh,0feh,0feh,0feh,0ffh	; 90f0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 90f8  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9100  ........
	defb 0feh,0feh,0feh,0feh,0fch,0fch,0fch,0fch	; 9108  ........
	defb 0ffh,0ffh,0ffh,0ffh,0feh,0feh,0feh,0feh	; 9110  ........
	defb 0ffh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h	; 9118  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9120  ........
	defb 0fdh,0bfh,0ffh,0fbh,0ffh,0dfh,0efh,0feh	; 9128  ........
	defb 0fch,0c8h,0c0h,082h,0fah,0f5h,0eah,0f5h	; 9130  ........
	defb 0cfh,0f8h,0fah,081h,0afh,05fh,0aeh,057h	; 9138  ....._.W
	defb 0fah,0f5h,0dah,082h,0c0h,080h,0d8h,0fch	; 9140  ........
	defb 0afh,05fh,0afh,0a1h,0fah,0f0h,0e7h,0c0h	; 9148  ._......
	defb 08ch,0f3h,0fbh,0cfh,0f8h,0fch,0fch,0fch	; 9150  ........
	defb 0c0h,0c0h,0c0h,0ceh,0dfh,0dfh,0f1h,0e0h	; 9158  ........
	defb 0ffh,0f8h,0c0h,0c0h,080h,080h,080h,080h	; 9160  ........
	defb 0ffh,0e0h,0f8h,0fch,0fch,0feh,0feh,0feh	; 9168  ........
	defb 080h,080h,080h,0c0h,0c0h,0c0h,0f0h,0ffh	; 9170  ........
	defb 0feh,0feh,0feh,0fch,0fch,0f8h,0e0h,0ffh	; 9178  ........
	defb 0ffh,0efh,0efh,0efh,0ffh,0feh,0feh,0feh	; 9180  ........
	defb 0f8h,0f8h,0f8h,0f8h,0f0h,0f0h,0f0h,0f0h	; 9188  ........
	defb 0fch,0fch,0fch,0fch,0f8h,0f8h,0f8h,0f8h	; 9190  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9198  ........
	defb 0f7h,0e3h,0e3h,0e3h,0e3h,0e3h,0f7h,0ffh	; 91a0  ........
	defb 0efh,0c7h,0c7h,0ffh,0ffh,0ffh,0c7h,0c7h	; 91a8  ........
	defb 0d3h,0c1h,091h,0aeh,0a5h,0b7h,0b4h,0d4h	; 91b0  ........
	defb 07fh,0dfh,0bfh,0f7h,0ffh,0ffh,0efh,077h	; 91b8  .......w
	defb 0ffh,0f8h,0c0h,0c0h,080h,080h,080h,080h	; 91c0  ........
	defb 0ffh,0e0h,0f8h,0fch,0fch,0feh,0feh,0feh	; 91c8  ........
	defb 080h,080h,080h,0c0h,0c0h,0c0h,0f0h,0ffh	; 91d0  ........
	defb 0feh,0feh,0feh,0fch,0fch,0f8h,0e0h,0ffh	; 91d8  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 91e0  ........
	defb 0ffh,0e0h,0e0h,0e0h,0ffh,0ffh,0ffh,0ffh	; 91e8  ........
	defb 0ffh,0f8h,0f8h,0f8h,0ffh,0ffh,0ffh,0ffh	; 91f0  ........
	defb 0ffh,099h,099h,099h,099h,099h,099h,099h	; 91f8  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9200  ........
	defb 0e0h,0e0h,0e0h,0e0h,0c0h,0c0h,0c0h,0c0h	; 9208  ........
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0e0h,0e0h	; 9210  ........
	defb 080h,080h,0c0h,0c0h,0e0h,0e0h,0f0h,0f0h	; 9218  ........
	defb 0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h	; 9220  ........
	defb 0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,0ffh,0ffh	; 9228  ........
	defb 0feh,0f8h,0f0h,0c0h,0fbh,0fdh,0f1h,0e7h	; 9230  ........
	defb 0ffh,0ffh,0ffh,0ffh,0fdh,083h,0d9h,0bch	; 9238  ........
	defb 080h,0e0h,0f0h,0beh,0c0h,0e0h,0c7h,0ffh	; 9240  ........
	defb 0c0h,0dfh,0dfh,0dfh,000h,07fh,07fh,07fh	; 9248  ........
	defb 000h,0ffh,0ffh,0ffh,000h,0ffh,0ffh,0ffh	; 9250  ........
	defb 001h,0f9h,0f9h,0f9h,001h,0e1h,0e1h,0e1h	; 9258  ........
	defb 0c1h,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0ffh	; 9260  ........
	defb 081h,0e7h,0c3h,0c3h,0c3h,0c3h,0e7h,0ffh	; 9268  ........
	defb 082h,0c6h,0ceh,0f7h,088h,084h,0fbh,0ffh	; 9270  ........
	defb 0edh,0cdh,0c9h,089h,093h,0efh,0ffh,0ffh	; 9278  ........
	defb 080h,080h,0c0h,0c0h,0e0h,0e0h,0ffh,0ffh	; 9280  ........
	defb 080h,080h,080h,080h,0ffh,0ffh,0ffh,0ffh	; 9288  ........
	defb 0c0h,0c0h,0c0h,0c0h,080h,080h,080h,080h	; 9290  ........
	defb 0f8h,0f8h,0fch,0fch,0feh,0feh,0feh,0feh	; 9298  ........
	defb 0ffh,0ffh,080h,0e0h,0c3h,086h,08ch,098h	; 92a0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0e7h,0cfh,0dfh,080h	; 92a8  ........
	defb 0ffh,0ffh,0feh,0f8h,0fch,0feh,0feh,0feh	; 92b0  ........
	defb 0b1h,0a3h,086h,08ch,098h,0b0h,0a0h,080h	; 92b8  ........
	defb 080h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 92c0  ........
	defb 0feh,0feh,0feh,0feh,0feh,0fah,0f2h,0e6h	; 92c8  ........
	defb 080h,080h,080h,0c0h,0e0h,080h,0ffh,0ffh	; 92d0  ........
	defb 0ffh,0ffh,0ffh,0feh,0ffh,0ffh,0ffh,0ffh	; 92d8  ........
	defb 0ceh,09eh,0c1h,083h,0f8h,0feh,0ffh,0ffh	; 92e0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 92e8  ........
	defb 000h,0eeh,088h,0eeh,028h,0eeh,000h,000h	; 92f0  ....(...
	defb 01fh,03fh,03fh,03fh,03fh,03fh,07fh,07fh	; 92f8  .?????..
	defb 0feh,0feh,0feh,0feh,0fch,0fch,0fch,0fch	; 9300  ........
	defb 0ffh,0ffh,0ffh,0ffh,0feh,0feh,0feh,0feh	; 9308  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9310  ........
	defb 0ffh,0f8h,0e0h,0c0h,0c0h,080h,080h,080h	; 9318  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9320  ........
	defb 0ffh,0e0h,0f8h,0fch,0fch,0feh,0feh,0feh	; 9328  ........
	defb 0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h	; 9330  ........
	defb 0ffh,0f8h,0ddh,0cdh,0cdh,0ddh,0f9h,0ffh	; 9338  ........
	defb 0ffh,0f3h,09bh,09bh,0fbh,09bh,09bh,0ffh	; 9340  ........
	defb 0ffh,0cch,0b7h,0f6h,0f6h,088h,0cch,0ffh	; 9348  ........
	defb 0ffh,0dfh,0d8h,0e0h,0e7h,0d8h,0dfh,0ffh	; 9350  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 9358  ........
	defb 0bfh,09fh,09eh,0ceh,0c4h,0c4h,0e2h,09dh	; 9360  ........
	defb 0fdh,092h,093h,0b3h,0b1h,0b5h,0f5h,0edh	; 9368  ........
	defb 09dh,0ddh,0cfh,0efh,0efh,0efh,0ffh,0ffh	; 9370  ........
	defb 0eeh,0eeh,0eeh,0efh,0efh,0e7h,0f7h,0ffh	; 9378  ........
	defb 0f8h,0f8h,0f8h,0f8h,0f0h,0f0h,0f0h,0f0h	; 9380  ........
	defb 0fch,0fch,0fch,0fch,0f8h,0f8h,0f8h,0f8h	; 9388  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9390  ........
	defb 0ffh,0f8h,0e0h,0c0h,080h,080h,000h,000h	; 9398  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 93a0  ........
	defb 0ffh,01fh,007h,003h,001h,001h,000h,000h	; 93a8  ........
	defb 0feh,0feh,0feh,0fch,0fch,0fch,0f8h,0f8h	; 93b0  ........
	defb 0ffh,0ffh,0ffh,0feh,0feh,0feh,0fch,0fch	; 93b8  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 93c0  ........
	defb 0ffh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h	; 93c8  ........
	defb 0ffh,080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh	; 93d0  ........
	defb 0ffh,0dbh,0bbh,0bch,0ffh,0bfh,0c7h,0fdh	; 93d8  ........
	defb 0ffh,0f8h,0c0h,0c0h,080h,080h,080h,080h	; 93e0  ........
	defb 0ffh,0e0h,0f8h,0fch,0fch,0feh,0feh,0feh	; 93e8  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 93f0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0fdh,0bbh,0ffh	; 93f8  ........
	defb 0e0h,0e0h,0e0h,0e0h,0c0h,0c0h,0c0h,0c0h	; 9400  ........
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0e0h,0e0h	; 9408  ........
	defb 073h,0edh,0deh,0deh,01dh,061h,06fh,0f7h	; 9410  s....ao.
	defb 0ffh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h	; 9418  ........
	defb 080h,080h,0c0h,0c0h,0e0h,0e0h,0f0h,0f0h	; 9420  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9428  ........
	defb 0f8h,0f0h,0f0h,0f0h,0e0h,0e0h,0e0h,0c0h	; 9430  ........
	defb 0fch,0f8h,0f8h,0f8h,0f0h,0f0h,0f0h,0e0h	; 9438  ........
	defb 080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh,0ffh	; 9440  ........
	defb 0feh,086h,0beh,0beh,0beh,0feh,0feh,0ffh	; 9448  ........
	defb 080h,0c0h,0e0h,0f0h,0f8h,0ffh,0ffh,0ffh	; 9450  ........
	defb 0ffh,0ffh,0f1h,0f7h,0f1h,0fdh,0f1h,0ffh	; 9458  ........
	defb 0ffh,0ffh,017h,077h,017h,077h,011h,0ffh	; 9460  ...w.w..
	defb 0ffh,0ffh,0c3h,0c7h,0c3h,0d1h,0f9h,0ffh	; 9468  ........
	defb 0ffh,0ffh,0c0h,0bfh,0bfh,0bfh,0c0h,0ffh	; 9470  ........
	defb 0ffh,0ffh,01fh,0efh,0efh,0efh,01fh,0ffh	; 9478  ........
	defb 080h,080h,080h,080h,0ffh,0ffh,0ffh,0ffh	; 9480  ........
	defb 0c0h,0c0h,0c0h,0c0h,080h,080h,080h,080h	; 9488  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9490  ........
	defb 080h,080h,0c0h,0c0h,0e0h,0e0h,0ffh,0ffh	; 9498  ........
	defb 0f8h,0f8h,0fch,0fch,0feh,0feh,0feh,0feh	; 94a0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 94a8  ........
	defb 0c0h,0c0h,080h,080h,080h,0ffh,0ffh,0ffh	; 94b0  ........
	defb 0e0h,0e0h,0c0h,0c0h,0c0h,080h,080h,080h	; 94b8  ........
	defb 0ffh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h	; 94c0  ........
	defb 0f3h,0e1h,0e1h,0e1h,0e1h,0e1h,0f3h,0ffh	; 94c8  ........
	defb 0f8h,0e0h,080h,080h,0ech,0f7h,0efh,0bch	; 94d0  ........
	defb 0e0h,0f8h,0feh,0feh,0e7h,0fbh,0afh,0dfh	; 94d8  ........
	defb 0bbh,0dfh,0bdh,0c6h,080h,0e0h,0fch,0f8h	; 94e0  ........
	defb 0dbh,0bbh,0f7h,0cfh,0feh,0f8h,0c0h,0e0h	; 94e8  ........
	defb 0b7h,0ffh,0a8h,0e8h,0fah,08fh,0fbh,081h	; 94f0  ........
	defb 0f7h,0dfh,0a8h,0f8h,08dh,09fh,0fbh,080h	; 94f8  ........
	defb 0f8h,0f0h,0c0h,0c0h,0f9h,0dfh,0bfh,0fdh	; 9500  ........
	defb 0c0h,0f0h,0f8h,0fch,0feh,0b7h,06fh,0fbh	; 9508  ......o.
	defb 0edh,0deh,0dfh,0f5h,0fbh,0bbh,0b7h,0bfh	; 9510  ........
	defb 0f7h,0dfh,06fh,0fbh,0fbh,05bh,0bbh,0e7h	; 9518  ..o..[..
	defb 0ddh,07eh,080h,0e3h,0f8h,0f8h,0f0h,0f0h	; 9520  .~......
	defb 0ffh,0feh,0feh,0f0h,0c0h,080h,0c0h,0e0h	; 9528  ........
	defb 0ffh,0ffh,0c3h,081h,099h,081h,0c3h,0e7h	; 9530  ........
	defb 0ffh,0c3h,081h,099h,081h,0c3h,0e6h,0e6h	; 9538  ........
	defb 099h,0dbh,0dbh,081h,081h,0c3h,0c3h,0e7h	; 9540  ........
	defb 09bh,09fh,081h,083h,0c3h,0e7h,0e7h,0ffh	; 9548  ........
	defb 0ffh,0c7h,0a3h,0c1h,0feh,0ffh,0feh,083h	; 9550  ........
	defb 0ffh,0ffh,0c7h,093h,0deh,081h,081h,0c3h	; 9558  ........
	defb 0ffh,0e0h,0c0h,080h,0ffh,0ffh,0ffh,0ffh	; 9560  ........
	defb 0ffh,0f8h,0fch,0feh,0ffh,0ffh,0ffh,0ffh	; 9568  ........
	defb 0ffh,0ffh,0ffh,080h,0c0h,0f0h,0f0h,0f0h	; 9570  ........
	defb 0ffh,0ffh,0ffh,0feh,0fch,087h,087h,087h	; 9578  ........
	defb 000h,07ch,0e6h,0e0h,0e0h,0e6h,07ch,000h	; 9580  .|....|.
	defb 000h,07ch,0e6h,0e6h,0e6h,0e6h,07ch,000h	; 9588  .|....|.
	defb 000h,0c6h,0eeh,0feh,0d6h,0c6h,0c6h,000h	; 9590  ........
	defb 000h,0fch,0e6h,0e6h,0e6h,0fch,0e0h,000h	; 9598  ........
	defb 000h,0e0h,0e0h,0e0h,0e0h,0e0h,0feh,000h	; 95a0  ........
	defb 000h,0feh,0e0h,0feh,0e0h,0e0h,0feh,000h	; 95a8  ........
	defb 000h,0feh,038h,038h,038h,038h,038h,000h	; 95b0  ..88888.
	defb 000h,0fch,0e6h,0e6h,0e6h,0e6h,0fch,000h	; 95b8  ........
	defb 0ffh,080h,0c0h,0e0h,0e0h,0c0h,080h,0ffh	; 95c0  ........
	defb 0ffh,0ffh,0bfh,09fh,08fh,087h,083h,081h	; 95c8  ........
	defb 081h,083h,087h,08fh,09fh,0bfh,0ffh,0ffh	; 95d0  ........
	defb 083h,083h,083h,083h,083h,087h,0fbh,081h	; 95d8  ........
	defb 0fbh,0fbh,0fah,0f8h,0f9h,0fbh,0ffh,0ffh	; 95e0  ........
	defb 080h,0ffh,080h,0ffh,0ffh,0ffh,0ffh,0ffh	; 95e8  ........
	defb 000h,0e6h,0e6h,0e6h,0e6h,0e6h,07ch,000h	; 95f0  ......|.
	defb 000h,01ch,03ch,03ch,038h,000h,070h,000h	; 95f8  ..<<8.p.
	defb 0ffh,0efh,0efh,0efh,0fdh,0feh,0feh,0feh	; 9600  ........
	defb 0ffh,0efh,0efh,0ffh,0ffh,0feh,0feh,0feh	; 9608  ........
	defb 0ffh,0efh,0efh,0ffh,0ffh,080h,080h,080h	; 9610  ........
	defb 0ffh,0efh,0efh,0efh,0bfh,081h,081h,081h	; 9618  ........
	defb 0fdh,0eeh,0eeh,0eeh,0fdh,0feh,0feh,0feh	; 9620  ........
	defb 0feh,0ffh,0feh,0feh,0feh,0feh,0ffh,0feh	; 9628  ........
	defb 080h,0ffh,080h,080h,080h,080h,0ffh,080h	; 9630  ........
	defb 0bfh,090h,090h,090h,0bfh,081h,081h,081h	; 9638  ........
	defb 0fdh,0eeh,0eeh,0eeh,0fch,0feh,0feh,0feh	; 9640  ........
	defb 0feh,0feh,0feh,0ffh,0ffh,0feh,0feh,0feh	; 9648  ........
	defb 080h,080h,080h,0ffh,0ffh,0feh,0feh,0feh	; 9650  ........
	defb 0bfh,090h,090h,090h,0c0h,0feh,0feh,0feh	; 9658  ........
	defb 000h,07fh,07fh,07fh,000h,0f7h,0f7h,0f7h	; 9660  ........
	defb 0ffh,0dfh,09fh,0e0h,0bfh,0dfh,0dfh,0dfh	; 9668  ........
	defb 0ffh,0ebh,0e9h,0e8h,0fdh,0fbh,0fbh,0fbh	; 9670  ........
	defb 0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h,0ffh	; 9678  ........
	defb 080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh,0ffh	; 9680  ........
	defb 09fh,0a0h,0dfh,0dfh,0dfh,0dfh,0a0h,09fh	; 9688  ........
	defb 0f9h,0fah,0fbh,0fbh,0fbh,0fbh,0fah,0f9h	; 9690  ........
	defb 0ffh,081h,0b1h,0a1h,081h,081h,081h,0ffh	; 9698  ........
	defb 083h,083h,083h,083h,08bh,08bh,09bh,083h	; 96a0  ........
	defb 0dfh,0dfh,0dfh,0bfh,0e0h,09eh,0deh,0feh	; 96a8  ........
	defb 0fbh,0fbh,0fbh,0fdh,0f8h,0f9h,0fah,0feh	; 96b0  ........
	defb 000h,07fh,03ch,07eh,0cfh,0bfh,0ffh,0ffh	; 96b8  ..<~....
	defb 0ffh,0eeh,0eeh,0eeh,0fdh,0feh,0feh,0feh	; 96c0  ........
	defb 0ffh,0fch,0f2h,0eeh,0dfh,0d3h,0b9h,09ch	; 96c8  ........
	defb 0ffh,03fh,04fh,077h,0ebh,0dbh,0bdh,079h	; 96d0  .?Ow...y
	defb 0ffh,090h,090h,090h,0bfh,081h,081h,081h	; 96d8  ........
	defb 0fdh,0eeh,0eeh,0eeh,0fdh,0feh,0feh,0feh	; 96e0  ........
	defb 09eh,0bfh,0dfh,0dfh,0efh,0f2h,0fch,0ffh	; 96e8  ........
	defb 079h,0fdh,0fbh,0fbh,0f7h,04fh,03fh,0ffh	; 96f0  y....O?.
	defb 0bfh,090h,090h,090h,0bfh,081h,081h,081h	; 96f8  ........
	defb 0fdh,0eeh,0eeh,0eeh,0fdh,0feh,0feh,0feh	; 9700  ........
	defb 000h,07fh,081h,0ffh,0dfh,0bfh,0ffh,083h	; 9708  ........
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; 9710  ........
	defb 0bfh,090h,090h,090h,0bfh,081h,081h,081h	; 9718  ........
	defb 0f7h,0f7h,0f3h,0f1h,0ebh,0f6h,0f6h,0f6h	; 9720  ........
	defb 0ffh,0efh,0efh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9728  ........
	defb 0ffh,0efh,0efh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9730  ........
	defb 0efh,0efh,0cfh,08fh,0d7h,091h,091h,091h	; 9738  ........
	defb 0edh,0f4h,0f6h,0f6h,0e9h,0f6h,0f4h,0f2h	; 9740  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9748  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9750  ........
	defb 0b7h,0d0h,090h,090h,097h,091h,0d1h,0b1h	; 9758  ........
	defb 0e9h,0f6h,0f6h,0f4h,0eeh,0f2h,0f6h,0feh	; 9760  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0feh	; 9768  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0feh	; 9770  ........
	defb 097h,090h,090h,0d0h,088h,0ceh,0eeh,0feh	; 9778  ........
	defb 0feh,0feh,0feh,0fch,0fch,0fch,0f8h,0f8h	; 9780  ........
	defb 0f8h,0f0h,0f0h,0f0h,0e0h,0e0h,0e0h,0c0h	; 9788  ........
	defb 0c0h,0c0h,080h,080h,080h,0ffh,0ffh,0ffh	; 9790  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9798  ........
	defb 0ffh,0ffh,0ffh,0feh,0feh,0feh,0fch,0fch	; 97a0  ........
	defb 0fch,0f8h,0f8h,0f8h,0f0h,0f0h,0f0h,0e0h	; 97a8  ........
	defb 0e0h,0e0h,0c0h,0c0h,0c0h,080h,080h,080h	; 97b0  ........
	defb 0ffh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h	; 97b8  ........
	defb 0ffh,080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh	; 97c0  ........
	defb 0feh,086h,0beh,0beh,0beh,0feh,0feh,0ffh	; 97c8  ........
	defb 0e7h,0c3h,0c3h,0c3h,0c3h,0c3h,0e7h,0ffh	; 97d0  ........
	defb 000h,0e6h,0e6h,0feh,0e6h,0e6h,0e6h,000h	; 97d8  ........
	defb 000h,0feh,038h,038h,038h,038h,0feh,000h	; 97e0  ..8888..
	defb 000h,07eh,0e0h,0f8h,03eh,00eh,0fch,000h	; 97e8  .~..>...
	defb 000h,0e6h,0e6h,0e6h,07ch,038h,038h,000h	; 97f0  ....|88.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 97f8  ........

; ----------------------------------------------------------------------
; DATOS g_calle_color: Sus colores, antes de cambiarlos por ronda
;   0x9800..0xa000  (2048 bytes)
DATA_g_calle_color:
	defb 04fh,04fh,0f4h,0f4h,0f4h,04fh,04fh,040h	; 9800  OO...OO@
	defb 04fh,04fh,04fh,04fh,04fh,04fh,04fh,040h	; 9808  OOOOOOO@
	defb 04fh,0f4h,04fh,04fh,04fh,0f4h,0f4h,040h	; 9810  O.OOO..@
	defb 04fh,0f4h,04fh,04fh,04fh,0f4h,04fh,040h	; 9818  O.OOO.O@
	defb 04fh,04fh,04fh,0f4h,0f4h,0f4h,04fh,040h	; 9820  OOO...O@
	defb 0f4h,0f4h,0f4h,04fh,04fh,0f4h,04fh,040h	; 9828  ...OO.O@
	defb 04fh,04fh,0f4h,0f4h,0f4h,0f4h,04fh,040h	; 9830  OO....O@
	defb 0f4h,0f4h,04fh,04fh,04fh,04fh,04fh,040h	; 9838  ..OOOOO@
	defb 04fh,0f4h,0f4h,04fh,0f4h,0f4h,04fh,040h	; 9840  O..O..O@
	defb 04fh,0f4h,0f4h,04fh,04fh,04fh,04fh,040h	; 9848  O..OOOO@
	defb 040h,040h,040h,040h,040h,040h,040h,040h	; 9850  @@@@@@@@
	defb 04bh,0b4h,0b4h,04bh,04bh,0b4h,04bh,040h	; 9858  K..KK.K@
	defb 04bh,04bh,0b4h,0b4h,0b4h,04bh,04bh,040h	; 9860  KK...KK@
	defb 04bh,0b4h,0b4h,0b4h,0b4h,0b4h,04bh,040h	; 9868  K.....K@
	defb 0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,040h	; 9870  .......@
	defb 0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,040h	; 9878  .......@
	defb 0e4h,0e4h,0e4h,0e4h,0e4h,0e4h,0e4h,040h	; 9880  .......@
	defb 04eh,04eh,04eh,04eh,04eh,04eh,04eh,040h	; 9888  NNNNNNN@
	defb 04eh,04eh,0e4h,0e4h,0e4h,04eh,04eh,040h	; 9890  NN...NN@
	defb 0e4h,0e4h,0e4h,0e4h,0e4h,0e4h,0e4h,040h	; 9898  .......@
	defb 046h,064h,0f4h,0f4h,0f4h,0f4h,04fh,040h	; 98a0  Fd....O@
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 98a8  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 98b0  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 98b8  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 98c0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 98c8  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 98d0  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 98d8  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 98e0  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 98e8  ........
	defb 0a4h,0a4h,0a4h,0a4h,0a4h,064h,0a4h,040h	; 98f0  .....d.@
	defb 040h,040h,040h,040h,040h,040h,040h,040h	; 98f8  @@@@@@@@
	defb 070h,050h,070h,050h,070h,050h,070h,050h	; 9900  pPpPpPpP
	defb 079h,059h,079h,059h,079h,059h,079h,059h	; 9908  yYyYyYyY
	defb 090h,090h,090h,090h,092h,092h,092h,092h	; 9910  ........
	defb 020h,026h,026h,026h,026h,026h,026h,026h	; 9918   &&&&&&&
	defb 050h,050h,050h,050h,050h,050h,050h,050h	; 9920  PPPPPPPP
	defb 069h,069h,060h,069h,060h,069h,069h,069h	; 9928  ii`i`iii
	defb 07bh,05bh,07bh,05bh,0b0h,0b0h,0b0h,0b0h	; 9930  {[{[....
	defb 07bh,0b5h,0b7h,05bh,0b0h,0b0h,0b0h,0b0h	; 9938  {..[....
	defb 0b0h,0b0h,0b0h,05bh,07bh,05bh,07bh,052h	; 9940  ...[{[{R
	defb 0b0h,0b0h,0b0h,05bh,0b7h,0b5h,07bh,025h	; 9948  ...[..{%
	defb 062h,026h,026h,026h,062h,062h,062h,062h	; 9950  b&&&bbbb
	defb 026h,026h,026h,026h,026h,026h,026h,026h	; 9958  &&&&&&&&
	defb 070h,05fh,07fh,05fh,07fh,05fh,07fh,05fh	; 9960  p_._._._
	defb 070h,0f5h,0f7h,0f5h,0f7h,0f5h,0f7h,0f5h	; 9968  p.......
	defb 07fh,05fh,07fh,05fh,07fh,05fh,07fh,050h	; 9970  ._._._.P
	defb 0f7h,0f5h,0f7h,0f5h,0f7h,0f5h,0f7h,050h	; 9978  .......P
	defb 0f0h,03fh,03fh,03fh,0f0h,03fh,03fh,03fh	; 9980  .???.???
	defb 079h,059h,079h,059h,079h,059h,079h,059h	; 9988  yYyYyYyY
	defb 092h,092h,092h,092h,092h,092h,092h,092h	; 9990  ........
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; 9998          
	defb 05fh,05fh,05fh,05fh,05fh,05fh,05fh,050h	; 99a0  _______P
	defb 06fh,06fh,06fh,0f0h,0f0h,0f0h,06fh,06fh	; 99a8  ooo...oo
	defb 068h,068h,068h,086h,086h,086h,086h,086h	; 99b0  hhh.....
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 99b8  ........
	defb 070h,05ch,07ch,05ch,07ch,05ch,07ch,05ch	; 99c0  p\|\|\|\
	defb 070h,0c5h,0c7h,0c5h,0c7h,0c5h,0c7h,0c5h	; 99c8  p.......
	defb 07ch,05ch,07ch,05ch,07ch,05ch,07ch,050h	; 99d0  |\|\|\|P
	defb 0c7h,0c5h,0c7h,0c5h,0c7h,0c5h,0c7h,050h	; 99d8  .......P
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 99e0  ........
	defb 0f0h,03fh,03fh,03fh,0f0h,0f0h,0f0h,0f0h	; 99e8  .???....
	defb 0f0h,0f3h,0f3h,0f3h,0f0h,0f0h,0f0h,0f0h	; 99f0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 99f8  ........
	defb 090h,090h,090h,090h,090h,090h,090h,090h	; 9a00  ........
	defb 079h,059h,079h,059h,079h,059h,079h,059h	; 9a08  yYyYyYyY
	defb 092h,092h,092h,092h,092h,092h,092h,092h	; 9a10  ........
	defb 067h,065h,027h,025h,027h,025h,027h,025h	; 9a18  ge'%'%'%
	defb 0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh	; 9a20  ........
	defb 06fh,06fh,06fh,06fh,06fh,06fh,060h,060h	; 9a28  oooooo``
	defb 068h,068h,068h,068h,086h,068h,068h,068h	; 9a30  hhhh.hhh
	defb 080h,080h,080h,080h,086h,068h,068h,068h	; 9a38  .....hhh
	defb 086h,086h,086h,086h,086h,086h,068h,060h	; 9a40  ......h`
	defb 0f0h,0f0h,0f0h,0f0h,000h,0f0h,0f0h,0f0h	; 9a48  ........
	defb 000h,0f0h,0f0h,0f0h,000h,0f0h,0f0h,0f0h	; 9a50  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 9a58  ........
	defb 086h,086h,086h,086h,086h,086h,086h,080h	; 9a60  ........
	defb 086h,08fh,08fh,08fh,08fh,08fh,08fh,080h	; 9a68  ........
	defb 0c6h,0c6h,0c6h,0c6h,06ch,06ch,0c6h,0c0h	; 9a70  ....ll..
	defb 06ch,06ch,06ch,06ch,06ch,0c6h,0c0h,0c0h	; 9a78  lllll...
	defb 067h,065h,067h,065h,067h,065h,070h,050h	; 9a80  gegegepP
	defb 079h,059h,079h,059h,090h,090h,090h,090h	; 9a88  yYyY....
	defb 092h,092h,092h,092h,092h,092h,092h,092h	; 9a90  ........
	defb 027h,025h,027h,025h,027h,025h,026h,026h	; 9a98  '%'%'%&&
	defb 0b0h,0b0h,0bfh,0f7h,0f7h,0f7h,0f7h,0f7h	; 9aa0  ........
	defb 0b0h,0b0h,0f0h,070h,07fh,07fh,07fh,0f7h	; 9aa8  ...p....
	defb 0b0h,0b0h,0fbh,07fh,07fh,07fh,07fh,07fh	; 9ab0  ........
	defb 0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h	; 9ab8  ........
	defb 0f7h,070h,070h,070h,070h,070h,070h,070h	; 9ac0  .ppppppp
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 9ac8  ........
	defb 0f7h,0f7h,0f7h,0f7h,0f7h,0bfh,0b0h,0b0h	; 9ad0  ........
	defb 070h,070h,070h,07fh,070h,0f0h,0b0h,0b0h	; 9ad8  ppp.p...
	defb 07fh,07fh,0f7h,0f7h,07fh,0fbh,0b0h,0b0h	; 9ae0  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 9ae8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 9af0  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 9af8  ........
	defb 074h,054h,074h,054h,074h,054h,074h,054h	; 9b00  tTtTtTtT
	defb 040h,040h,040h,040h,04ah,04ah,04ah,04ah	; 9b08  @@@@JJJJ
	defb 040h,040h,040h,040h,040h,040h,040h,040h	; 9b10  @@@@@@@@
	defb 040h,046h,046h,046h,046h,046h,046h,046h	; 9b18  @FFFFFFF
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; 9b20  ````````
	defb 040h,064h,064h,064h,064h,064h,064h,064h	; 9b28  @ddddddd
	defb 06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch	; 9b30  llllllll
	defb 0c0h,0fch,0fch,0fch,0fch,0fch,0fch,0c0h	; 9b38  ........
	defb 0c0h,0fch,0fch,0fch,0fch,0fch,0fch,0c0h	; 9b40  ........
	defb 0c0h,0cfh,0fch,0fch,0fch,0cfh,0cfh,0c0h	; 9b48  ........
	defb 0c0h,0fch,0fch,0cfh,0cfh,0fch,0fch,0c0h	; 9b50  ........
	defb 0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,0c6h	; 9b58  ........
	defb 06ch,06ch,06ch,06ch,06ch,06ch,06ch,0c6h	; 9b60  lllllll.
	defb 06ch,0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,0c6h	; 9b68  l.......
	defb 0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,0c0h,0c0h	; 9b70  ........
	defb 0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,0c0h	; 9b78  ........
	defb 074h,054h,074h,054h,074h,054h,074h,054h	; 9b80  tTtTtTtT
	defb 04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah	; 9b88  JJJJJJJJ
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h	; 9b90  ........
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,000h,000h	; 9b98  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 9ba0  ........
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,000h,000h	; 9ba8  ........
	defb 072h,052h,072h,052h,072h,052h,072h,052h	; 9bb0  rRrRrRrR
	defb 020h,020h,020h,02eh,02eh,02eh,02eh,02eh	; 9bb8     .....
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 9bc0  ........
	defb 020h,02fh,02fh,02fh,02fh,02fh,02fh,02fh	; 9bc8   ///////
	defb 020h,0f2h,0f2h,0f2h,0f2h,0f2h,0f2h,0f2h	; 9bd0   .......
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 9bd8  ........
	defb 0f0h,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 9be0  ........
	defb 0f0h,0cfh,0cfh,0cfh,0cfh,0cfh,0cfh,0cfh	; 9be8  ........
	defb 070h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 9bf0  p.......
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,069h,069h,060h	; 9bf8  .....ii`
	defb 074h,054h,074h,054h,074h,054h,074h,054h	; 9c00  tTtTtTtT
	defb 04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah	; 9c08  JJJJJJJJ
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 9c10  ........
	defb 0a0h,0a6h,0a6h,0a6h,0a6h,0a6h,0a6h,0a6h	; 9c18  ........
	defb 047h,045h,0a7h,0a5h,0a7h,0a5h,0a7h,0a5h	; 9c20  GE......
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 9c28  ........
	defb 072h,052h,072h,052h,072h,052h,072h,052h	; 9c30  rRrRrRrR
	defb 02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh	; 9c38  ........
	defb 0e7h,0e5h,0e7h,0e5h,0e7h,0e5h,0e7h,0e0h	; 9c40  ........
	defb 0abh,0abh,0abh,0abh,0abh,0abh,0abh,0b0h	; 9c48  ........
	defb 0c7h,0c5h,0c7h,0c5h,0c7h,050h,070h,050h	; 9c50  .....PpP
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 9c58  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 9c60  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 9c68  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 9c70  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 9c78  ........
	defb 074h,054h,074h,054h,040h,040h,040h,040h	; 9c80  tTtT@@@@
	defb 04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah	; 9c88  JJJJJJJJ
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 9c90  ........
	defb 047h,045h,047h,045h,047h,045h,070h,050h	; 9c98  GEGEGEpP
	defb 0a7h,0a5h,0a7h,0a5h,0a7h,0a5h,0a4h,0a4h	; 9ca0  ........
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; 9ca8          
	defb 072h,052h,072h,052h,072h,020h,020h,020h	; 9cb0  rRrRr   
	defb 02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh	; 9cb8  ........
	defb 0e0h,0e6h,0e6h,0e6h,0e6h,0e6h,0e6h,0e6h	; 9cc0  ........
	defb 0afh,0afh,0afh,0afh,0afh,0afh,0afh,0b0h	; 9cc8  ........
	defb 062h,062h,062h,062h,020h,020h,020h,020h	; 9cd0  bbbb    
	defb 026h,026h,026h,026h,020h,020h,020h,020h	; 9cd8  &&&&    
	defb 020h,020h,020h,020h,062h,062h,069h,069h	; 9ce0      bbii
	defb 020h,020h,020h,020h,026h,026h,096h,096h	; 9ce8      &&..
	defb 0c3h,0c0h,03ch,03ch,03ch,0c3h,0c3h,03ch	; 9cf0  ..<<<..<
	defb 0c3h,0c3h,03ch,03ch,0c3h,0c3h,0c3h,03ch	; 9cf8  ..<<...<
	defb 0f2h,0f2h,0f2h,0f2h,020h,020h,020h,020h	; 9d00  ....    
	defb 02fh,02fh,02fh,02fh,02fh,020h,020h,020h	; 9d08  /////   
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; 9d10          
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; 9d18          
	defb 020h,020h,0f2h,0f2h,0f6h,0f6h,0f6h,0f6h	; 9d20    ......
	defb 020h,02fh,02fh,02fh,06fh,06fh,06fh,06fh	; 9d28   ///oooo
	defb 060h,060h,06bh,06bh,06bh,06bh,06bh,06ch	; 9d30  ``kkkkkl
	defb 060h,06bh,06bh,06bh,06bh,06bh,06ch,06ch	; 9d38  `kkkkkll
	defb 0c6h,0c6h,0c6h,06ch,06ch,06ch,06ch,06ch	; 9d40  ...lllll
	defb 0c6h,0c6h,06ch,06ch,06ch,06ch,06ch,060h	; 9d48  ..lllll`
	defb 060h,06eh,06eh,06eh,0e6h,0e0h,0e6h,06eh	; 9d50  `nnn...n
	defb 060h,060h,06eh,06eh,0e6h,06eh,06eh,06eh	; 9d58  ``nn.nnn
	defb 070h,05eh,07eh,05eh,0e0h,0e0h,0e0h,0e0h	; 9d60  p^~^....
	defb 070h,0e5h,0e7h,0e5h,0e0h,0e0h,0e0h,0e0h	; 9d68  p.......
	defb 0e0h,0e0h,0e0h,06eh,06eh,06ah,06ah,06ah	; 9d70  ...nnjjj
	defb 0e0h,0e0h,0e0h,0e6h,0e6h,06ah,06ah,06ah	; 9d78  .....jjj
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 9d80  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 9d88  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 9d90  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 9d98  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 9da0  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 9da8  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 9db0  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 9db8  ........
	defb 060h,0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,060h	; 9dc0  `......`
	defb 060h,060h,06ch,06ch,06ch,06ch,06ch,06ch	; 9dc8  ``llllll
	defb 06ch,06ch,06ch,06ch,06ch,06ch,060h,060h	; 9dd0  llllll``
	defb 0cah,0cah,0cah,0cah,0cah,0cah,0c3h,03ch	; 9dd8  .......<
	defb 0efh,0efh,0efh,0efh,0efh,0efh,0e0h,0e0h	; 9de0  ........
	defb 0f7h,0f0h,0feh,0e0h,0e0h,0e0h,0e0h,0e0h	; 9de8  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 9df0  ........
	defb 000h,090h,090h,090h,090h,000h,090h,000h	; 9df8  ........
	defb 0f0h,03fh,03fh,03fh,0f3h,03fh,03fh,03fh	; 9e00  .???.???
	defb 0f0h,03fh,03fh,030h,0f0h,07fh,07fh,07fh	; 9e08  .??0....
	defb 0f0h,03fh,03fh,030h,0f0h,0f7h,0f7h,0f7h	; 9e10  .??0....
	defb 0f0h,03fh,03fh,03fh,0f3h,0f3h,0f3h,0f3h	; 9e18  .???....
	defb 0f3h,03fh,03fh,03fh,0f3h,03fh,03fh,03fh	; 9e20  .???.???
	defb 07fh,0f0h,07fh,07fh,07fh,07fh,0f0h,07fh	; 9e28  ........
	defb 0f7h,0f0h,0f7h,0f7h,0f7h,0f7h,0f0h,0f7h	; 9e30  ........
	defb 0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h	; 9e38  ........
	defb 0f3h,03fh,03fh,03fh,0f3h,03fh,03fh,03fh	; 9e40  .???.???
	defb 07fh,07fh,07fh,0f0h,030h,03fh,03fh,03fh	; 9e48  ....0???
	defb 0f7h,0f7h,0f7h,0f0h,030h,03fh,03fh,03fh	; 9e50  ....0???
	defb 0f3h,0f3h,0f3h,0f3h,03fh,03fh,03fh,03fh	; 9e58  ....????
	defb 000h,0e0h,0e0h,0e0h,000h,0e0h,0e0h,0e0h	; 9e60  ........
	defb 0f0h,03fh,03fh,0f3h,0f7h,07fh,07fh,07fh	; 9e68  .??.....
	defb 0f0h,03fh,03fh,03fh,0f7h,07fh,07fh,07fh	; 9e70  .???....
	defb 07eh,05eh,07eh,05eh,07eh,05eh,07eh,0e0h	; 9e78  ~^~^~^~.
	defb 0e7h,0e5h,0e7h,0e5h,0e7h,0e5h,0e7h,0e0h	; 9e80  ........
	defb 07fh,0f7h,07fh,07fh,07fh,07fh,0f7h,07fh	; 9e88  ........
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 9e90  ........
	defb 0f0h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f0h	; 9e98  ........
	defb 0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh	; 9ea0  ........
	defb 07fh,07fh,07fh,0f7h,0f3h,03fh,03fh,03fh	; 9ea8  .....???
	defb 07fh,07fh,07fh,0f7h,03fh,03fh,03fh,03fh	; 9eb0  ....????
	defb 000h,0e0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 9eb8  ........
	defb 0f0h,03fh,03fh,03fh,0f3h,03fh,03fh,03fh	; 9ec0  .???.???
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 9ec8  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 9ed0  ........
	defb 0f0h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h	; 9ed8  ........
	defb 0f3h,03fh,03fh,03fh,0f3h,03fh,03fh,03fh	; 9ee0  .???.???
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 9ee8  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 9ef0  ........
	defb 0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h	; 9ef8  ........
	defb 0f3h,03fh,03fh,03fh,0f3h,03fh,03fh,03fh	; 9f00  .???.???
	defb 000h,0e0h,0ech,0c0h,0c0h,0c0h,0c0h,0ech	; 9f08  ........
	defb 07bh,05bh,07bh,05bh,07bh,05bh,07bh,05bh	; 9f10  {[{[{[{[
	defb 0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h	; 9f18  ........
	defb 0f3h,03fh,03fh,03fh,0f3h,03fh,03fh,03fh	; 9f20  .???.???
	defb 0f0h,03fh,03fh,030h,0f0h,070h,070h,070h	; 9f28  .??0.ppp
	defb 0f0h,03fh,03fh,030h,0f0h,070h,070h,070h	; 9f30  .??0.ppp
	defb 0f3h,03fh,03fh,03fh,0f3h,0f3h,0f3h,0f3h	; 9f38  .???....
	defb 0f3h,03fh,03fh,03fh,0f3h,03fh,03fh,03fh	; 9f40  .???.???
	defb 070h,070h,070h,070h,070h,070h,070h,070h	; 9f48  pppppppp
	defb 070h,070h,070h,070h,070h,070h,070h,070h	; 9f50  pppppppp
	defb 0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h	; 9f58  ........
	defb 0f3h,03fh,03fh,03fh,0f3h,03fh,03fh,03fh	; 9f60  .???.???
	defb 070h,070h,070h,0f0h,030h,03fh,03fh,03fh	; 9f68  ppp.0???
	defb 070h,070h,070h,0f0h,030h,03fh,03fh,03fh	; 9f70  ppp.0???
	defb 0f3h,0f3h,0f3h,0f3h,03fh,03fh,03fh,03fh	; 9f78  ....????
	defb 078h,058h,078h,058h,078h,058h,078h,058h	; 9f80  xXxXxXxX
	defb 078h,058h,078h,058h,078h,058h,078h,058h	; 9f88  xXxXxXxX
	defb 078h,058h,078h,058h,078h,080h,080h,080h	; 9f90  xXxXx...
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 9f98  ........
	defb 080h,080h,080h,08eh,08eh,08eh,08eh,08eh	; 9fa0  ........
	defb 08eh,08eh,08eh,08eh,08eh,08eh,08eh,08eh	; 9fa8  ........
	defb 08eh,08eh,08eh,08eh,08eh,08eh,08eh,08eh	; 9fb0  ........
	defb 080h,08fh,08fh,08fh,08fh,08fh,08fh,08fh	; 9fb8  ........
	defb 080h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h	; 9fc0  ........
	defb 045h,045h,045h,045h,045h,045h,045h,050h	; 9fc8  EEEEEEEP
	defb 05fh,04fh,04fh,04fh,04fh,04fh,04fh,050h	; 9fd0  _OOOOOOP
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 9fd8  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 9fe0  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 9fe8  ........
	defb 000h,090h,090h,090h,090h,090h,090h,000h	; 9ff0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 9ff8  ........

; ----------------------------------------------------------------------
; DATOS g_sprites: Los 64 sprites
;   0xa000..0xa800  (2048 bytes)
DATA_g_sprites:
	defb 000h,000h,001h,007h,007h,00dh,00eh,003h,000h,006h,007h,010h,01eh,000h,000h,000h,000h,000h,0f0h,050h,050h,0f0h,030h,0e0h,000h,000h,080h,018h,038h,018h,000h,000h	; a000  ...................PP.0.....8...
	defb 007h,01fh,03eh,038h,038h,032h,011h,01ch,00fh,01fh,03fh,06fh,061h,07eh,020h,000h,0f8h,0fch,008h,0a8h,0a8h,008h,0c8h,010h,0e0h,0f0h,0f8h,0e4h,0c4h,024h,03eh,01ch	; a020  ..>882....?oa~ ..............$>.
	defb 000h,000h,001h,007h,007h,00dh,00eh,003h,000h,003h,001h,000h,001h,003h,003h,000h,000h,000h,0f0h,050h,050h,0f0h,030h,0e0h,000h,0a0h,0e0h,000h,0e0h,0f0h,060h,000h	; a040  ...................PP.0.......`.
	defb 007h,01fh,03eh,038h,038h,032h,011h,01ch,00fh,01fh,01fh,01fh,00fh,006h,00eh,00fh,0f8h,0fch,008h,0a8h,0a8h,008h,0c8h,010h,0e0h,0f0h,0f8h,0f8h,0d0h,0f8h,0f0h,0f8h	; a060  ..>882..........................
	defb 000h,000h,001h,007h,007h,00dh,00eh,003h,000h,003h,003h,000h,003h,003h,001h,000h,000h,000h,0f0h,050h,050h,0f0h,030h,0e0h,000h,000h,0e0h,000h,0c0h,0c0h,0c0h,000h	; a080  ...................PP.0.........
	defb 007h,01fh,03eh,038h,038h,032h,011h,01ch,00fh,01fh,01fh,01fh,00fh,006h,002h,007h,0f8h,0fch,008h,0a8h,0a8h,008h,0c8h,010h,0e0h,0f0h,0f8h,0f8h,0f0h,0e0h,0e0h,0f0h	; a0a0  ..>882..........................
	defb 000h,000h,00fh,00ah,00ah,00fh,00ch,007h,000h,000h,001h,018h,01ch,018h,000h,000h,000h,000h,080h,0e0h,0e0h,0b0h,070h,0c0h,000h,060h,0e0h,008h,078h,000h,000h,000h	; a0c0  ......................p..`..x...
	defb 01fh,03fh,010h,015h,015h,010h,013h,008h,007h,00fh,01fh,027h,023h,024h,07ch,038h,0e0h,0f8h,07ch,01ch,01ch,04ch,088h,038h,0f0h,0f8h,0fch,0f6h,086h,07eh,004h,000h	; a0e0  .?.........'#$|8..|..L.8.....~..
	defb 000h,000h,00fh,00ah,00ah,00fh,00ch,007h,000h,005h,007h,000h,007h,00fh,006h,000h,000h,000h,080h,0e0h,0e0h,0b0h,070h,0c0h,000h,0c0h,080h,000h,080h,0c0h,0c0h,000h	; a100  ......................p.........
	defb 01fh,03fh,010h,015h,015h,010h,013h,008h,007h,00fh,01fh,01fh,00bh,01fh,00fh,01fh,0e0h,0f8h,07ch,01ch,01ch,04ch,088h,038h,0f0h,0f8h,0f8h,0f8h,0f0h,060h,070h,0f0h	; a120  .?................|..L.8.....`p.
	defb 000h,000h,00fh,00ah,00ah,00fh,00ch,007h,000h,000h,007h,000h,003h,003h,003h,000h,000h,000h,080h,0e0h,0e0h,0b0h,070h,0c0h,000h,0c0h,0c0h,000h,0c0h,0c0h,080h,000h	; a140  ......................p.........
	defb 01fh,03fh,010h,015h,015h,010h,013h,008h,007h,00fh,01fh,01fh,00fh,007h,007h,00fh,0e0h,0f8h,07ch,01ch,01ch,04ch,088h,038h,0f0h,0f8h,0f8h,0f8h,0f0h,060h,040h,0e0h	; a160  .?................|..L.8.....`@.
	defb 000h,000h,000h,00fh,00ah,00ah,00fh,00ch,007h,000h,038h,000h,018h,01ch,018h,000h,000h,000h,000h,080h,0e0h,0e0h,0b0h,070h,0c0h,000h,07ch,030h,000h,070h,03ch,000h	; a180  ..........8............p..|0.p<.
	defb 000h,01fh,03fh,010h,015h,015h,010h,013h,008h,03fh,04fh,03fh,027h,023h,024h,07ch,000h,0e0h,0f8h,07ch,01ch,01ch,04ch,088h,038h,0fch,0fah,0fch,0f0h,08ch,07eh,01eh	; a1a0  ..?......?O?'#$|...|..L.8.....~.
	defb 000h,000h,000h,001h,007h,007h,00dh,00eh,003h,000h,03eh,00ch,000h,00eh,03ch,000h,000h,000h,000h,0f0h,050h,050h,0f0h,030h,0e0h,000h,01ch,000h,018h,038h,018h,000h	; a1c0  ..........>...<.....PP.0.....8..
	defb 000h,007h,01fh,03eh,038h,038h,032h,011h,01ch,03fh,05fh,03fh,00fh,031h,07eh,078h,000h,0f8h,0fch,008h,0a8h,0a8h,008h,0c8h,010h,0fch,0f2h,0fch,0e4h,0c4h,024h,03eh	; a1e0  ...>882..?_?.1~x..............$>
	defb 000h,000h,001h,001h,01dh,039h,07ch,07fh,06fh,06fh,06fh,037h,03fh,01fh,00eh,000h,000h,0e0h,0f8h,000h,070h,038h,07ch,0fch,0fch,0fch,0fch,0f8h,0f8h,0f0h,0e0h,000h	; a200  .....9|.ooo7?.......p8|.........
	defb 000h,001h,002h,01eh,022h,046h,083h,080h,090h,090h,090h,048h,040h,020h,011h,00eh,0e0h,018h,004h,0f8h,088h,0c4h,082h,002h,002h,002h,002h,004h,004h,008h,010h,0e0h	; a220  ...."F.....H@ ..................
	defb 000h,000h,000h,01ch,03eh,03fh,03fh,03fh,01fh,01fh,00fh,007h,001h,000h,000h,000h,000h,000h,000h,070h,0f8h,0f8h,0f8h,0d8h,0f0h,0b0h,060h,0c0h,000h,000h,000h,000h	; a240  ....>???...........p......`.....
	defb 000h,000h,000h,000h,00ch,01eh,01fh,01fh,00fh,00fh,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,060h,0f0h,0f0h,0f0h,0a0h,060h,0c0h,000h,000h,000h,000h,000h	; a260  ....................`....`......
	defb 000h,003h,005h,008h,015h,023h,036h,01fh,00eh,000h,002h,006h,01ch,000h,001h,000h,000h,000h,080h,0c4h,0a4h,04ch,098h,008h,000h,000h,00eh,00eh,0c6h,0c6h,0c0h,000h	; a280  .....#6..............L..........
	defb 00eh,01fh,03ah,07fh,0fah,0fch,0f9h,0f0h,079h,033h,007h,01fh,03fh,01dh,003h,003h,000h,080h,044h,02ah,04ah,0bah,074h,0f8h,0f8h,0feh,0f9h,0f9h,0fdh,0a5h,027h,0c0h	; a2a0  ..:.....y3..?.....D*J.t.......'.
	defb 000h,000h,001h,023h,025h,032h,019h,010h,000h,000h,070h,070h,063h,063h,003h,000h,000h,0c0h,0a0h,010h,0a8h,0c4h,06ch,0f8h,070h,000h,040h,060h,038h,000h,080h,000h	; a2c0  ...#%2....ppcc........l.p.@`8...
	defb 000h,001h,022h,054h,056h,05dh,02eh,01fh,01fh,07fh,09fh,09fh,0bfh,0a5h,0e4h,003h,070h,0f8h,07ch,0feh,05fh,03fh,09fh,00fh,09eh,0cch,0e0h,0f8h,0fch,0b8h,0c0h,0c0h	; a2e0  .."TV]..........p.|._?..........
	defb 00fh,01fh,010h,00ah,00ah,00fh,009h,007h,048h,05dh,03fh,00dh,00fh,00eh,00ch,01ch,0f0h,0d8h,018h,0e8h,0e8h,0f0h,0c0h,080h,060h,0d0h,0d0h,030h,0e0h,078h,038h,018h	; a300  ........H]?.............`..0.x8.
	defb 00fh,01fh,010h,00ah,00ah,00fh,009h,007h,008h,01dh,01fh,03dh,00fh,007h,003h,007h,0f0h,0d8h,018h,0e8h,0e8h,0f0h,0c0h,080h,060h,0d8h,0f4h,0f4h,0e0h,0c0h,0c0h,0c0h	; a320  ...........=............`.......
	defb 00fh,01bh,018h,017h,017h,00fh,003h,001h,006h,00bh,00bh,00ch,007h,01eh,01ch,018h,0f0h,0f8h,008h,050h,050h,0f0h,090h,0e0h,012h,0bah,0fch,0b0h,0f0h,070h,030h,038h	; a340  ...................PP........p08
	defb 00fh,01bh,018h,017h,017h,00fh,003h,001h,006h,01bh,02fh,02fh,007h,003h,003h,003h,0f0h,0f8h,008h,050h,050h,0f0h,090h,0e0h,010h,0b8h,0f8h,0bch,0f0h,0e0h,0c0h,0e0h	; a360  ..........//.......PP...........
	defb 00fh,01fh,03fh,035h,02ah,01ah,01fh,00dh,007h,058h,07fh,03fh,03fh,01dh,019h,038h,0d8h,0fch,0feh,066h,0aeh,0e4h,0c4h,080h,000h,0c0h,0a0h,030h,0e0h,080h,0e0h,060h	; a380  ..?5*....X.??..8...f.......0...`
	defb 00fh,01fh,03fh,035h,02ah,01ah,01fh,00dh,007h,018h,01fh,07fh,03fh,005h,005h,00bh,0d8h,0fch,0feh,066h,0aeh,0e4h,0c4h,080h,000h,0c0h,0d0h,0e8h,0e0h,080h,080h,080h	; a3a0  ..?5*.......?......f............
	defb 01bh,03fh,07fh,066h,075h,027h,023h,001h,000h,003h,005h,00ch,007h,001h,007h,006h,0f0h,0f8h,0fch,0ach,054h,058h,0f8h,0b0h,0e0h,01ah,0feh,0fch,0fch,0b8h,098h,01ch	; a3c0  .?.fu'#.............TX..........
	defb 01bh,03fh,07fh,066h,075h,027h,023h,001h,000h,003h,00bh,017h,007h,001h,001h,001h,0f0h,0f8h,0fch,0ach,054h,058h,0f8h,0b0h,0e0h,018h,0f8h,0feh,0fch,0a0h,0a0h,0d0h	; a3e0  .?.fu'#.............TX..........
	defb 007h,00bh,00fh,007h,000h,00fh,006h,028h,026h,03fh,00fh,00fh,007h,00fh,00ch,01ch,0e0h,0fch,0feh,0f0h,004h,0f4h,0e4h,008h,070h,0feh,0fah,0fah,0f0h,03ch,03ch,004h	; a400  .......(&?..............p....<<.
	defb 007h,00bh,00fh,007h,000h,00fh,006h,008h,006h,00fh,00fh,03fh,007h,007h,003h,003h,0e0h,0fch,0feh,0f0h,004h,0f4h,0e4h,008h,070h,0e8h,0e8h,098h,0f0h,060h,060h,0e0h	; a420  ...........?............p....``.
	defb 007h,03fh,07fh,00fh,020h,02fh,027h,010h,00eh,07fh,05fh,05fh,00fh,03ch,03ch,020h,0e0h,0d0h,0f0h,0e0h,000h,0f0h,060h,014h,064h,0fch,0f0h,0f0h,0e0h,0f0h,030h,038h	; a440  .?.. /'...__.<< ......`.d.....08
	defb 007h,03fh,07fh,00fh,020h,02fh,027h,010h,00eh,017h,017h,019h,00fh,006h,006h,007h,0e0h,0d0h,0f0h,0e0h,000h,0f0h,060h,010h,060h,0f0h,0f0h,0fch,0e0h,0e0h,0c0h,0c0h	; a460  .?.. /'...............`.`.......
	defb 000h,001h,001h,039h,00ch,02fh,0ffh,01eh,0edh,003h,001h,001h,000h,000h,000h,000h,0f0h,0f8h,0f0h,0e0h,003h,0e7h,0ffh,03eh,0f0h,0c0h,0f0h,0f8h,0f0h,000h,000h,000h	; a480  ...9./.................>........
	defb 00ch,01ch,03eh,03fh,03eh,01dh,01bh,00fh,03fh,06fh,04eh,05eh,07eh,0dch,0b0h,060h,000h,010h,018h,03ch,03ch,0feh,0e0h,0e0h,0a0h,078h,0feh,0feh,07ch,038h,000h,000h	; a4a0  ..>?>...?oN^~..`...<<....x..|8..
	defb 060h,0beh,0d3h,079h,03fh,03fh,01fh,003h,00dh,01eh,03fh,03eh,03eh,01ch,00ch,000h,000h,000h,01ch,07eh,0ffh,0bfh,0dch,0e8h,0e0h,0e0h,0f8h,03eh,03ch,038h,020h,000h	; a4c0  `..y??....?>>......~.......><8 .
	defb 00fh,01fh,00fh,007h,0c0h,0e7h,0ffh,07ch,00fh,003h,00fh,01fh,00fh,000h,000h,000h,000h,080h,080h,09ch,030h,0f4h,0ffh,078h,0b7h,0c0h,080h,080h,000h,000h,000h,000h	; a4e0  .......|............0..x........
	defb 000h,008h,018h,03ch,03ch,07fh,007h,007h,005h,01eh,07fh,07fh,03eh,01ch,000h,000h,030h,038h,07ch,0fch,07ch,0b8h,0d8h,0f0h,0fch,0f6h,072h,07ah,07eh,03bh,00dh,006h	; a500  ...<<.......>...08|.|.....rz~;..
	defb 000h,000h,038h,07eh,0ffh,0fdh,03bh,017h,007h,007h,01fh,07ch,03ch,01ch,004h,000h,006h,07dh,0cbh,09eh,0fch,0fch,0f8h,0c0h,0b0h,078h,0fch,07ch,07ch,038h,030h,000h	; a520  ..8~..;....|<....}.......x.||80.
	defb 000h,000h,01fh,03dh,07eh,05fh,0ffh,0ffh,0bfh,0d7h,06bh,03eh,000h,000h,000h,000h,000h,000h,000h,0dch,0feh,0fah,0ffh,0ffh,0fdh,0ebh,076h,03ch,000h,000h,000h,000h	; a540  ...=~_....k>..............v<....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a560  ................................
	defb 000h,000h,000h,000h,070h,098h,018h,019h,072h,01ah,01ah,09ah,071h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0b6h,049h,049h,049h,049h,0b6h,000h,000h,000h	; a580  ....p...r...q...........IIII....
	defb 02ah,07fh,000h,02eh,035h,03fh,038h,01fh,080h,0ffh,0cfh,032h,00dh,01ch,01eh,038h,0a0h,0f0h,030h,0d8h,0e8h,068h,0e0h,0c0h,030h,070h,030h,060h,0f8h,0f8h,008h,000h	; a5a0  *...5?8....2...8..0..h..0p0`....
	defb 02ah,07fh,000h,02eh,035h,03fh,038h,01fh,080h,0ffh,0cfh,032h,00dh,01dh,006h,00eh,0a0h,0f0h,030h,0d8h,0e8h,068h,0e0h,0c0h,030h,070h,030h,060h,0e0h,0c0h,080h,080h	; a5c0  *...5?8....2......0..h..0p0`....
	defb 005h,00fh,00ch,01bh,017h,016h,007h,003h,00ch,00eh,00ch,006h,01fh,01fh,010h,000h,054h,0feh,000h,074h,0ach,0fch,01ch,0f8h,001h,0ffh,0f3h,04ch,0b0h,038h,078h,01ch	; a5e0  ................T..t.......L.8x.
	defb 005h,00fh,00ch,01bh,017h,016h,007h,003h,00ch,00eh,00ch,006h,007h,003h,001h,001h,054h,0feh,000h,074h,0ach,0fch,01ch,0f8h,001h,0ffh,0f3h,04ch,0b0h,0b8h,060h,070h	; a600  ................T..t.......L..`p
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,007h,007h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0e0h,0e0h,0c0h,000h,000h,000h,000h	; a620  ................................
	defb 000h,000h,007h,00dh,009h,009h,011h,012h,072h,0ffh,0e7h,0d3h,0d3h,0dbh,024h,018h,000h,000h,0f0h,038h,038h,038h,01ch,01ch,03eh,0ffh,0e7h,0d3h,0d3h,0dbh,024h,018h	; a640  ........r.....$....888..>.....$.
	defb 000h,000h,00fh,01ch,01ch,01ch,038h,038h,07ch,0ffh,0e7h,0cbh,0cbh,0dbh,024h,018h,000h,000h,0e0h,0b0h,090h,090h,088h,048h,04eh,0ffh,0e7h,0cbh,0cbh,0dbh,024h,018h	; a660  ......88|.....$........HN.....$.
	defb 000h,000h,000h,001h,007h,01fh,03fh,07eh,03fh,00fh,003h,007h,00fh,01eh,038h,060h,000h,018h,070h,0e0h,0c0h,080h,000h,000h,0c0h,0f0h,0e0h,0c0h,000h,000h,000h,000h	; a680  ......?~?.....8`..p.............
	defb 000h,018h,00eh,007h,003h,001h,000h,000h,003h,00fh,007h,003h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,0f8h,0fch,07eh,0fch,0f0h,0c0h,0e0h,0f0h,078h,01ch,006h	; a6a0  .......................~.....x..
	defb 007h,00fh,01fh,01ah,015h,00dh,06fh,066h,033h,02ch,01fh,01fh,00fh,000h,000h,000h,0ech,0feh,0ffh,0b3h,057h,072h,0e2h,0c0h,080h,070h,0ech,0f4h,0ech,000h,000h,000h	; a6c0  ......of3,..........Wr...p......
	defb 00fh,01fh,010h,00dh,00dh,0cfh,0cch,067h,068h,07ch,03eh,01fh,01fh,000h,000h,000h,0f0h,0d8h,018h,068h,068h,0f0h,0c0h,080h,070h,0f8h,0fch,0ech,0ech,000h,000h,000h	; a6e0  .......gh|>........hh...p.......
	defb 000h,000h,000h,001h,003h,007h,00fh,01fh,03fh,03fh,07fh,05fh,06fh,033h,01fh,000h,000h,000h,078h,08ch,006h,022h,032h,0bah,0c4h,0f8h,0f0h,0e0h,0c0h,080h,000h,000h	; a700  ........??._o3....x.."2.........
	defb 000h,000h,001h,002h,004h,008h,012h,026h,047h,047h,083h,0a0h,090h,04ch,020h,01fh,000h,078h,0c4h,072h,0f9h,0ddh,0cdh,045h,03ah,084h,0a8h,0d0h,020h,040h,080h,000h	; a720  .......&GG...L ..x.r...E:... @..
	defb 000h,000h,000h,001h,002h,006h,00fh,03bh,03ch,077h,079h,07fh,07fh,03eh,000h,000h,000h,000h,0f8h,084h,006h,00eh,01eh,0fah,0f4h,0ech,0d8h,0a0h,080h,000h,000h,000h	; a740  .......;<wy..>..................
	defb 000h,000h,001h,002h,005h,009h,030h,046h,04bh,0b8h,0b6h,09ch,080h,041h,03eh,000h,000h,0f8h,004h,07ah,0f9h,0f1h,0e1h,005h,00ah,012h,024h,058h,060h,080h,000h,000h	; a760  ......0FK....A>....z......$X`...
	defb 000h,000h,06fh,078h,032h,06fh,06fh,05eh,04eh,05eh,06fh,06fh,032h,07ch,067h,000h,000h,000h,0eeh,03eh,0cch,096h,036h,07ah,0f2h,0fah,076h,076h,0cch,03eh,0e6h,000h	; a780  ..ox2oo^N^oo2|g....>..6z..vv.>..
	defb 000h,06fh,090h,087h,04dh,090h,090h,0a1h,0b1h,0a1h,090h,090h,04dh,083h,098h,067h,000h,0eeh,011h,0c1h,032h,069h,0e9h,085h,00dh,005h,089h,089h,032h,0c1h,019h,0e6h	; a7a0  .o..M.......M..g....2i......2...
	defb 000h,01fh,03fh,07fh,07fh,0ffh,0ffh,07fh,04ch,04ch,038h,000h,000h,000h,000h,000h,000h,0feh,0ffh,0ffh,0feh,0feh,0fch,0f8h,09ch,098h,070h,000h,000h,000h,000h,000h	; a7c0  ..?.....LL8...............p.....
	defb 01fh,020h,040h,080h,080h,000h,000h,080h,0b3h,0b3h,04ch,038h,000h,000h,000h,000h,0feh,001h,000h,000h,001h,001h,003h,006h,062h,064h,088h,070h,000h,000h,000h,000h	; a7e0  . @.......L8............bd.p....

; ----------------------------------------------------------------------
; DATOS g_titulo: La imagen del titulo, 384 caracteres sin color
;   0xa800..0xb400  (3072 bytes)
DATA_g_titulo:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a800  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a808  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a810  ........
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,0ffh	; a818  ........
	defb 000h,000h,000h,000h,000h,080h,0ffh,0ffh	; a820  ........
	defb 000h,000h,000h,000h,000h,000h,0f0h,0ffh	; a828  ........
	defb 000h,000h,000h,000h,000h,000h,000h,0feh	; a830  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a838  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a840  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a848  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a850  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a858  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a860  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a868  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a870  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a878  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a880  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a888  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a890  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a898  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a8a0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a8a8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a8b0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a8b8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a8c0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a8c8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a8d0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a8d8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a8e0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a8e8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a8f0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a8f8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a900  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a908  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a910  ........
	defb 0ffh,07fh,07fh,07fh,07fh,03fh,03fh,03fh	; a918  .....???
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a920  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,080h	; a928  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a930  ........
	defb 00fh,0cfh,0efh,0f7h,0ffh,0fbh,0fbh,0fbh	; a938  ........
	defb 0f0h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a940  ........
	defb 000h,0fch,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a948  ........
	defb 000h,000h,0fch,0ffh,0ffh,0ffh,0ffh,0ffh	; a950  ........
	defb 000h,000h,000h,000h,0c0h,0e0h,0e0h,0f0h	; a958  ........
	defb 000h,000h,000h,000h,007h,01fh,07fh,0ffh	; a960  ........
	defb 000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh	; a968  ........
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,0ffh	; a970  ........
	defb 000h,000h,000h,000h,000h,0f0h,0f3h,0f9h	; a978  ........
	defb 000h,000h,000h,000h,000h,000h,0ffh,0ffh	; a980  ........
	defb 000h,000h,000h,000h,000h,000h,0fch,0feh	; a988  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a990  ........
	defb 000h,000h,000h,000h,000h,000h,000h,03fh	; a998  .......?
	defb 000h,000h,000h,000h,000h,000h,000h,0ffh	; a9a0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,080h	; a9a8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9b0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9b8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9c0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9c8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9d0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9d8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9e0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9e8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9f0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9f8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aa00  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aa08  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aa10  ........
	defb 03fh,01fh,01fh,01fh,01fh,00fh,00fh,00fh	; aa18  ?.......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa20  ........
	defb 080h,080h,0c0h,0c0h,0c0h,0ffh,0ffh,0ffh	; aa28  ........
	defb 07fh,07fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh	; aa30  ..?.....
	defb 0f9h,0fdh,0fdh,0fdh,0fch,0fch,0f8h,0f0h	; aa38  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa40  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh	; aa48  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh	; aa50  ........
	defb 0f8h,0fch,0fch,0feh,0feh,0ffh,0ffh,0ffh	; aa58  ........
	defb 0ffh,0ffh,0ffh,0ffh,07fh,07fh,07fh,0ffh	; aa60  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa68  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0c0h	; aa70  ........
	defb 0f8h,0fch,0feh,0feh,0ffh,0ffh,0ffh,01fh	; aa78  ........
	defb 0ffh,07fh,07fh,03fh,01fh,08fh,087h,0c3h	; aa80  ...?....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa88  ........
	defb 000h,000h,080h,0c0h,0c0h,0e1h,0f1h,0fbh	; aa90  ........
	defb 07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa98  ........
	defb 0ffh,0ffh,0ffh,0feh,0feh,0fch,0fch,0f8h	; aaa0  ........
	defb 000h,060h,070h,078h,0fch,0ffh,0ffh,0ffh	; aaa8  .`px....
	defb 000h,000h,000h,000h,000h,000h,080h,0c0h	; aab0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aab8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aac0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aac8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aad0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aad8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aae0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aae8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aaf0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aaf8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ab00  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ab08  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ab10  ........
	defb 00fh,007h,007h,007h,007h,007h,007h,003h	; ab18  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab20  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h	; ab28  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,01fh	; ab30  ........
	defb 0e0h,080h,0f0h,0fch,0feh,0ffh,0ffh,0ffh	; ab38  ........
	defb 07fh,07fh,07fh,07fh,03fh,03fh,03fh,0bfh	; ab40  ....???.
	defb 0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab48  ........
	defb 03fh,03fh,01fh,00fh,00fh,087h,083h,0ffh	; ab50  ??......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab58  ........
	defb 0bfh,0ffh,0dfh,0ffh,0efh,0ffh,0f7h,0ffh	; ab60  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab68  ........
	defb 0e0h,0f0h,0f0h,0f8h,0f8h,0fch,0fch,0feh	; ab70  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ab78  ........
	defb 001h,001h,000h,000h,000h,000h,000h,000h	; ab80  ........
	defb 0ffh,0ffh,0ffh,0ffh,07fh,07fh,03fh,01fh	; ab88  ......?.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab90  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab98  ........
	defb 0f9h,0f9h,0f1h,0f3h,0e3h,0e7h,0c3h,0e1h	; aba0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aba8  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; abb0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; abb8  ........
	defb 0cfh,0e3h,0f0h,0f8h,0fch,0ffh,0ffh,0ffh	; abc0  ........
	defb 0e7h,0f1h,0fch,07eh,03fh,01fh,08fh,0c7h	; abc8  ...~?...
	defb 0e3h,0f9h,0fch,07eh,03fh,09fh,0cfh,0c7h	; abd0  ...~?...
	defb 0e3h,0f1h,0f8h,07ch,03eh,09fh,0cfh,0efh	; abd8  ...|>...
	defb 0c0h,0f0h,0f8h,07ch,03eh,01fh,08fh,0cfh	; abe0  ...|>...
	defb 000h,000h,000h,000h,000h,000h,080h,0c0h	; abe8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; abf0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; abf8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ac00  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ac08  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ac10  ........
	defb 003h,003h,003h,003h,003h,003h,003h,003h	; ac18  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac20  ........
	defb 0f0h,0f0h,0f0h,0f8h,0f8h,0f8h,0f8h,0ffh	; ac28  ........
	defb 007h,003h,003h,003h,003h,007h,007h,0ffh	; ac30  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac38  ........
	defb 0dfh,0dfh,0ffh,0ffh,0efh,0efh,0ffh,0efh	; ac40  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac48  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac50  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac58  ........
	defb 0fbh,0ffh,0fdh,0ffh,0feh,0ffh,0ffh,0ffh	; ac60  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,07fh,0ffh,0bfh	; ac68  ........
	defb 0feh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac70  ........
	defb 000h,000h,000h,000h,080h,080h,0ffh,0ffh	; ac78  ........
	defb 000h,000h,000h,000h,000h,000h,0ffh,0ffh	; ac80  ........
	defb 01fh,00fh,00fh,007h,007h,00fh,0ffh,0ffh	; ac88  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac90  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac98  ........
	defb 0f8h,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aca0  ........
	defb 07fh,01fh,0c7h,0f1h,0fch,0ffh,0ffh,0ffh	; aca8  ........
	defb 0ffh,0ffh,0ffh,0ffh,07fh,01fh,0c7h,0f1h	; acb0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; acb8  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; acc0  ........
	defb 0e3h,0f3h,0f1h,0f8h,0fch,0feh,0feh,0ffh	; acc8  ........
	defb 0e7h,0f3h,0f9h,0fch,07eh,07eh,03fh,03fh	; acd0  ....~~??
	defb 0f7h,0f3h,0f9h,0fch,0fch,07eh,03fh,03fh	; acd8  .....~??
	defb 0e3h,0e3h,0f1h,0f9h,078h,07ch,03eh,03eh	; ace0  ....x|>>
	defb 0c0h,0e0h,0e0h,0f0h,0f0h,0f8h,078h,078h	; ace8  ......xx
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; acf0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; acf8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ad00  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ad08  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ad10  ........
	defb 001h,001h,001h,001h,001h,001h,001h,001h	; ad18  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad20  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad28  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad30  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad38  ........
	defb 0efh,0ffh,0f7h,0f7h,0e7h,0e7h,0e7h,0c7h	; ad40  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad48  ........
	defb 0ffh,0c0h,0c0h,0c0h,0c0h,0c0h,0e0h,0e0h	; ad50  ........
	defb 0ffh,0ffh,03fh,01fh,01fh,00fh,00fh,007h	; ad58  ..?.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad60  ........
	defb 0bfh,0dfh,0dfh,0cfh,0c7h,0e3h,0e1h,0e0h	; ad68  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad70  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad78  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad80  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad88  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ad90  ........
	defb 0fbh,0f8h,0fch,0fch,0fch,0fch,0feh,0feh	; ad98  ........
	defb 0ffh,0ffh,03fh,00fh,003h,000h,000h,000h	; ada0  ..?.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,03fh,00fh	; ada8  ......?.
	defb 0fch,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; adb0  ........
	defb 07fh,01fh,087h,0c1h,0f0h,0fch,0feh,0ffh	; adb8  ........
	defb 0ffh,0ffh,0ffh,0e0h,0f0h,078h,01ch,08ch	; adc0  .....x..
	defb 0ffh,0ffh,0ffh,000h,000h,000h,000h,000h	; adc8  ........
	defb 01fh,09fh,09fh,000h,000h,000h,000h,000h	; add0  ........
	defb 09fh,09fh,08fh,000h,000h,000h,000h,000h	; add8  ........
	defb 09eh,09fh,09fh,000h,000h,000h,000h,000h	; ade0  ........
	defb 03ch,03ch,03ch,000h,000h,000h,000h,000h	; ade8  <<<.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; adf0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; adf8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ae00  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ae08  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ae10  ........
	defb 001h,001h,000h,000h,000h,000h,000h,000h	; ae18  ........
	defb 0ffh,0ffh,000h,000h,000h,0ffh,0ffh,0ffh	; ae20  ........
	defb 0ffh,0ffh,000h,000h,000h,0ffh,0ffh,0ffh	; ae28  ........
	defb 0ffh,0ffh,000h,000h,000h,08fh,09fh,03fh	; ae30  .......?
	defb 0feh,0f0h,000h,000h,000h,0feh,0ffh,0ffh	; ae38  ........
	defb 007h,007h,000h,000h,000h,007h,087h,087h	; ae40  ........
	defb 0ffh,0ffh,000h,000h,000h,0ffh,0ffh,0ffh	; ae48  ........
	defb 0e0h,0e0h,000h,000h,000h,0ffh,0ffh,0ffh	; ae50  ........
	defb 007h,007h,000h,000h,000h,0feh,0feh,0feh	; ae58  ........
	defb 0ffh,0ffh,000h,000h,000h,07fh,07fh,07fh	; ae60  ........
	defb 0e0h,0e0h,000h,000h,000h,0f8h,0f8h,0f8h	; ae68  ........
	defb 03fh,007h,000h,000h,000h,01fh,01fh,03fh	; ae70  ?......?
	defb 0ffh,0ffh,000h,000h,000h,0fdh,0fdh,0fdh	; ae78  ........
	defb 0ffh,0ffh,000h,000h,000h,0ffh,0ffh,0ffh	; ae80  ........
	defb 0ffh,0ffh,000h,000h,000h,0ffh,0ffh,0ffh	; ae88  ........
	defb 0ffh,0ffh,000h,000h,000h,0ffh,0ffh,0ffh	; ae90  ........
	defb 0feh,0feh,000h,000h,000h,0cfh,0cfh,08fh	; ae98  ........
	defb 000h,000h,000h,000h,000h,0feh,0feh,0feh	; aea0  ........
	defb 003h,000h,000h,000h,000h,01fh,01fh,01fh	; aea8  ........
	defb 0ffh,0ffh,000h,000h,000h,0fch,0fch,0fch	; aeb0  ........
	defb 0ffh,0ffh,000h,000h,000h,0ffh,0ffh,0ffh	; aeb8  ........
	defb 0e6h,0f1h,000h,000h,000h,0ffh,0ffh,0ffh	; aec0  ........
	defb 000h,000h,000h,000h,000h,0f0h,0fch,0feh	; aec8  ........
	defb 000h,000h,000h,000h,000h,01fh,01fh,03fh	; aed0  .......?
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,0ffh	; aed8  ........
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,0ffh	; aee0  ........
	defb 000h,000h,000h,000h,000h,0f8h,0f0h,0f0h	; aee8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aef0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aef8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; af00  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; af08  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; af10  ........
	defb 001h,001h,000h,000h,000h,000h,000h,000h	; af18  ........
	defb 0ffh,0ffh,007h,007h,007h,007h,00fh,00fh	; af20  ........
	defb 0ffh,0ffh,0e0h,0e0h,0e0h,0c0h,0c1h,0c1h	; af28  ........
	defb 07fh,07fh,07ch,0f8h,0f8h,0f8h,0f0h,0f0h	; af30  ..|.....
	defb 0ffh,0ffh,01fh,00fh,00fh,00fh,01fh,01fh	; af38  ........
	defb 0c7h,0cfh,0cfh,08fh,08fh,08fh,01fh,01fh	; af40  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af48  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; af50  ........
	defb 0feh,0feh,0fch,0fch,0fch,0fch,0f8h,000h	; af58  ........
	defb 07fh,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh	; af60  ........
	defb 0f8h,0f8h,0f8h,0f0h,0f0h,0f0h,0f0h,0f0h	; af68  ........
	defb 03fh,03fh,03fh,03fh,07fh,07fh,07fh,0ffh	; af70  ????....
	defb 0fdh,0fdh,0fbh,0fbh,0fbh,0fbh,0fbh,0f0h	; af78  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,007h	; af80  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af88  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,080h	; af90  ........
	defb 0bfh,0bfh,0bfh,0bfh,07fh,07fh,07fh,07fh	; af98  ........
	defb 0fch,0fch,0fch,0f8h,0f8h,0f0h,0f0h,0f0h	; afa0  ........
	defb 03fh,03fh,07fh,07fh,07fh,07fh,0ffh,0ffh	; afa8  ??......
	defb 0f9h,0f9h,0f9h,0f9h,0f3h,0f3h,0f3h,0e3h	; afb0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; afb8  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,00fh,00fh,00fh	; afc0  ........
	defb 0feh,0feh,0ffh,0feh,0feh,0feh,0fch,0fch	; afc8  ........
	defb 03fh,03fh,03fh,07fh,07fh,07fh,0ffh,0ffh	; afd0  ???.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0f0h,0f0h,0e0h	; afd8  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h	; afe0  ........
	defb 0e0h,0e0h,0e0h,0c0h,0c0h,000h,000h,000h	; afe8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aff0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aff8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b000  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b008  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b010  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b018  ........
	defb 00fh,00fh,01fh,01fh,03fh,03fh,03fh,000h	; b020  ....???.
	defb 081h,081h,083h,083h,001h,001h,000h,000h	; b028  ........
	defb 0f0h,0f0h,0f8h,0ffh,0ffh,0ffh,0ffh,000h	; b030  ........
	defb 03fh,03eh,07eh,0fch,0fch,0fch,0f0h,000h	; b038  ?>~.....
	defb 01fh,01fh,01fh,01fh,03fh,03fh,03fh,03fh	; b040  ....????
	defb 0ffh,0ffh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh	; b048  ........
	defb 000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh	; b050  ........
	defb 001h,001h,001h,0e3h,0e3h,0c3h,0c7h,0c7h	; b058  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b060  ........
	defb 0e0h,0e0h,0e0h,0e0h,0c1h,0c1h,081h,083h	; b068  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b070  ........
	defb 0f0h,0f0h,0f0h,0e0h,0e0h,0e0h,0c0h,0c0h	; b078  ........
	defb 007h,00fh,00fh,00fh,01fh,01fh,01fh,03fh	; b080  .......?
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0feh	; b088  ........
	defb 080h,080h,000h,000h,001h,001h,003h,003h	; b090  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b098  ........
	defb 0e0h,0e0h,0c1h,0c1h,083h,083h,087h,007h	; b0a0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b0a8  ........
	defb 0e7h,0e7h,0cfh,0cfh,09fh,09fh,0bfh,03fh	; b0b0  .......?
	defb 0feh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b0b8  ........
	defb 01fh,07fh,0ffh,0ffh,0ffh,0ffh,0feh,0fch	; b0c0  ........
	defb 0fdh,0f9h,0fbh,0f3h,083h,007h,007h,00fh	; b0c8  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b0d0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h	; b0d8  ........
	defb 0f0h,0e1h,0e0h,0c0h,0c0h,080h,000h,000h	; b0e0  ........
	defb 000h,0fdh,063h,063h,063h,063h,000h,000h	; b0e8  ..cccc..
	defb 000h,018h,0b8h,0f8h,058h,018h,000h,000h	; b0f0  ....X...
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b0f8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b100  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b108  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b110  ........
	defb 00fh,01fh,01fh,01fh,03fh,03fh,007h,003h	; b118  ....??..
	defb 0feh,0feh,0feh,0fch,0fdh,0fdh,0e1h,0e1h	; b120  ........
	defb 0f8h,0f8h,0f8h,0f0h,0f0h,0f0h,0ffh,0ffh	; b128  ........
	defb 07dh,07dh,07fh,0fbh,0ffh,0f7h,0f7h,0efh	; b130  }}......
	defb 0ffh,0ffh,0ffh,0feh,0feh,080h,080h,0f9h	; b138  ........
	defb 07fh,07fh,07fh,07fh,07fh,0ffh,0ffh,0ffh	; b140  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0f8h,0f8h,0f0h	; b148  ........
	defb 0ffh,0ffh,0ffh,0ffh,0feh,000h,000h,000h	; b150  ........
	defb 08fh,08fh,01fh,01fh,03fh,03fh,03fh,07fh	; b158  ....???.
	defb 0ffh,0ffh,0feh,0feh,0ffh,0ffh,0ffh,0ffh	; b160  ........
	defb 003h,007h,007h,00fh,01fh,0ffh,0ffh,0ffh	; b168  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh	; b170  ........
	defb 080h,080h,080h,000h,000h,001h,001h,003h	; b178  ........
	defb 03fh,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh	; b180  ?.......
	defb 0fch,0fch,0f8h,0f8h,0f0h,0f0h,0e0h,0e0h	; b188  ........
	defb 003h,007h,007h,00fh,00fh,01fh,01fh,03fh	; b190  .......?
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b198  ........
	defb 00fh,00fh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh	; b1a0  ........
	defb 0ffh,0feh,0feh,0fch,0fdh,0f9h,0f3h,0e7h	; b1a8  ........
	defb 07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b1b0  ........
	defb 0ffh,0ffh,0ffh,0dfh,0cfh,08fh,09fh,01fh	; b1b8  ........
	defb 0fch,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b1c0  ........
	defb 00fh,03fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b1c8  .?......
	defb 0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b1d0  ........
	defb 000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh	; b1d8  ........
	defb 000h,0c0h,080h,080h,000h,000h,000h,000h	; b1e0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b1e8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b1f0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b1f8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b200  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b208  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b210  ........
	defb 007h,007h,00fh,00fh,00fh,01fh,01fh,01fh	; b218  ........
	defb 0c3h,0c3h,0c7h,087h,08fh,00fh,00fh,01fh	; b220  ........
	defb 0ffh,0ffh,0ffh,0c7h,0c7h,08fh,08fh,09fh	; b228  ........
	defb 0efh,0dfh,0dfh,0beh,0beh,0bch,07fh,07fh	; b230  ........
	defb 0f9h,0f3h,0f3h,007h,007h,007h,0efh,0cfh	; b238  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b240  ........
	defb 0f0h,0e0h,0e0h,0c0h,0c0h,0c0h,080h,080h	; b248  ........
	defb 000h,000h,000h,001h,001h,001h,000h,000h	; b250  ........
	defb 07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh	; b258  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b260  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fch	; b268  ........
	defb 0fch,0f8h,0f8h,0f0h,0e0h,0c0h,000h,000h	; b270  ........
	defb 003h,007h,007h,00fh,00fh,01fh,01fh,03fh	; b278  .......?
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0e0h	; b280  ........
	defb 0c0h,0c0h,0c0h,080h,080h,000h,000h,000h	; b288  ........
	defb 03fh,03fh,03fh,03fh,03fh,01fh,00fh,000h	; b290  ?????...
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h	; b298  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0fch,0f0h,000h	; b2a0  ........
	defb 0e7h,0cfh,09fh,09fh,03fh,000h,000h,000h	; b2a8  ....?...
	defb 0feh,0feh,0fch,0fch,0f8h,000h,000h,000h	; b2b0  ........
	defb 01fh,03fh,03fh,000h,000h,000h,000h,000h	; b2b8  .??.....
	defb 0ffh,0ffh,0ffh,000h,000h,000h,000h,000h	; b2c0  ........
	defb 0ffh,0ffh,0e0h,000h,000h,000h,000h,000h	; b2c8  ........
	defb 0ffh,0ffh,000h,000h,000h,000h,000h,000h	; b2d0  ........
	defb 0fch,0fch,000h,000h,000h,000h,000h,000h	; b2d8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b2e0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b2e8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b2f0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b2f8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b300  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b308  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b310  ........
	defb 03eh,03eh,07ch,000h,000h,000h,000h,000h	; b318  >>|.....
	defb 01fh,03fh,03eh,000h,000h,000h,000h,000h	; b320  .?>.....
	defb 01eh,03eh,03ch,000h,000h,000h,000h,000h	; b328  .><.....
	defb 0ffh,0ffh,000h,000h,000h,000h,000h,000h	; b330  ........
	defb 0dfh,09fh,000h,000h,000h,000h,000h,000h	; b338  ........
	defb 0ffh,0ffh,000h,000h,000h,000h,000h,000h	; b340  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b348  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b350  ........
	defb 01fh,000h,000h,000h,000h,000h,000h,000h	; b358  ........
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h	; b360  ........
	defb 0e0h,000h,000h,000h,000h,000h,000h,000h	; b368  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b370  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b378  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b380  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b388  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b390  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b398  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b3a0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b3a8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b3b0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b3b8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b3c0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b3c8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b3d0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b3d8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b3e0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b3e8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b3f0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b3f8  ........

; ----------------------------------------------------------------------
; DATOS relleno_B400: Relleno: 0x69
;   0xb400..0xc000  (3072 bytes)
DATA_relleno_B400:
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b400  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b420  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b440  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b460  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b480  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b4a0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b4c0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b4e0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b500  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b520  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b540  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b560  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b580  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b5a0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b5c0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b5e0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b600  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b620  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b640  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b660  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b680  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b6a0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b6c0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b6e0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b700  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b720  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b740  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b760  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b780  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b7a0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b7c0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b7e0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b800  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b820  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b840  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b860  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b880  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b8a0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b8c0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b8e0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b900  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b920  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b940  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b960  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b980  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b9a0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b9c0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; b9e0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; ba00  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; ba20  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; ba40  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; ba60  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; ba80  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; baa0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bac0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bae0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bb00  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bb20  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bb40  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bb60  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bb80  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bba0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bbc0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bbe0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bc00  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bc20  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bc40  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bc60  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bc80  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bca0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bcc0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bce0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bd00  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bd20  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bd40  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bd60  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bd80  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bda0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bdc0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bde0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; be00  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; be20  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; be40  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; be60  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; be80  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bea0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bec0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bee0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bf00  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bf20  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bf40  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bf60  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bf80  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bfa0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bfc0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
	defb 069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h,069h	; bfe0  iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii
