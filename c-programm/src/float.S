; Kommarechnung im 64-Bit-Format (IEEE double, zur naechsten Zahl gerundet) fuer den eZ80.
; Ersetzt die langsamen C-Routinen der Toolchain. Sehr kleine Zahlen (unter 1e-307) werden 0.
; x steht in BC:DE:HL, y auf dem Stapel, Resultat in BC:DE:HL; AF, IX und IY bleiben erhalten.
	.assume	adl=1
	.section	.bss.floatw,"aw",@nobits
; je Zahl: 0-7 Mantisse linksbuendig, 8 Ueberlauf, 9 Vorzeichen, 10-12 Exponent
W:	.space	64
	.section	.text.float,"ax",@progbits
	.global	__dadd
	.type	__dadd, @function
	.global	__dsub
	.type	__dsub, @function
	.global	__dmul
	.type	__dmul, @function
	.global	__ddiv
	.type	__ddiv, @function
	.global	__ltod
	.type	__ltod, @function
	.global	__ultod
	.type	__ultod, @function
	.equ	X, 1		; Versatz, damit X-1 lesbar ist
	.equ	Y, 16
	.equ	P, 30		; Produkt / verschobene Mantisse
	.equ	FL, 48
.macro SHL1
	add	hl, hl
	ex	de, hl
	adc	hl, hl
	ex	de, hl
	rl	c
	rl	b
.endm
.macro LDX d
	ld	hl, (iy + \d)
	ld	de, (iy + \d + 3)
	ld	bc, (iy + \d + 6)
.endm
.macro STX d
	ld	(iy + \d), hl
	ld	(iy + \d + 3), de
	ld	(iy + \d + 6), bc
.endm

; Zahl zerlegen nach IX
unp:	ld	(ix + 1), hl
	ld	(ix + 4), de
	ld	(ix + 7), c
	ld	(ix + 8), b
	ld	(ix + 0), 0
	ld	a, b
	and	a, 0x80
	ld	(ix + 9), a
	xor	a, b
	ld	b, a
	ld	a, c
	ld	c, 16
	mlt	bc
	rrca
	rrca
	rrca
	rrca
	and	a, 15
	or	a, c
	ld	hl, 0
	ld	l, a
	ld	h, b
	ld	(ix + 10), hl
	ld	hl, (ix + 0)
	ld	bc, (ix + 6)
	ld	de, (ix + 3)
	SHL1
	SHL1
	SHL1
	set	7, b
	ld	(ix + 0), hl
	ld	(ix + 3), de
	ld	(ix + 6), bc
	ld	(ix + 8), 0
; Art: A = 0 normal, 1 null, 2 unendlich, 4 keine Zahl
	ld	hl, (ix + 10)
	ld	a, h
	or	a, l
	jr	z, 1f
	inc	hl
	bit	3, h
	ld	a, 0
	ret	z
	res	7, b		; nur das fuehrende Bit gesetzt?
	ld	a, b
	or	a, c
	ld	hl, (ix + 0)
	ld	de, (ix + 3)
	or	a, h
	or	a, l
	or	a, d
	or	a, e
	or	a, (ix + 2)
	or	a, (ix + 5)
	ld	a, 2
	ret	z
	ld	a, 4
	ret
1:	inc	a
	ret

; Vorspann: A = Bit, das y im Vorzeichen umdreht. Danach B = Art x, C = Art y, A = beide
enter:	ld	iy, W
	ld	(iy + FL), a
	ld	ix, W + X
	call	unp
	push	af
	ld	ix, 0
	add	ix, sp
	ld	hl, (ix + 18)	; af, ret, iy, ix, af, ret
	ld	de, (ix + 21)
	ld	bc, (ix + 24)
	ld	a, b
	xor	a, (iy + FL)
	ld	b, a
	ld	ix, W + Y
	call	unp
	ld	c, a
	pop	af
	ld	b, a
	or	a, c
	ret
.macro PROLOG
	push	ix
	push	iy
.endm

; ---- Addition ----
__dsub:	push	af
	ld	a, 0x80
	jr	1f
__dadd:	push	af
	xor	a, a
1:	PROLOG
	call	enter
	jr	z, add_n
	bit	2, a
	jp	nz, nan
	ld	a, (iy + X + 9)
	bit	1, b
	jr	z, 1f
	bit	1, c
	jp	z, inf		; Vorzeichen von x
	cp	a, (iy + Y + 9)
	jp	nz, nan
	jp	inf
1:	bit	1, c
	jr	nz, 3f
	bit	0, c
	jr	z, 2f		; x = 0: y
	bit	0, b
	jr	z, 4f		; y = 0: x
	and	a, (iy + Y + 9)	; beide 0
	ld	(iy + X + 9), a
	jp	zero
2:	call	takey
4:	LDX	X
	jp	pack
3:	call	takey
	jp	inf
takey:	ld	hl, (iy + Y + 10)
	ld	(iy + X + 10), hl
	ld	a, (iy + Y + 9)
	LDX	Y
	STX	X
	ld	(iy + X + 9), a
	ret
swap:	ld	hl, W + X
	ld	de, W + Y
	ld	b, 13
1:	ld	c, (hl)
	ld	a, (de)
	ld	(hl), a
	ld	a, c
	ld	(de), a
	inc	hl
	inc	de
	djnz	1b
add_n:	ld	hl, (iy + X + 10)
	ld	de, (iy + Y + 10)
	or	a, a
	sbc	hl, de
	jr	c, swap		; x soll den groesseren Exponenten haben
	jr	z, .Laligned
	ld	a, h
	or	a, a
	jr	nz, .Lbig
	ld	a, l
	cp	a, 64
	jr	c, .Lshift
.Lbig:	ld	a, 64		; y ist viel kleiner und zaehlt nur noch als Rest
.Lshift:			; y um A Stellen nach rechts, verlorene Bits in Bit 0 merken
	ld	(iy + FL), a
	neg
	and	a, 7
	inc	a
	ld	(iy + FL + 1), a
	LDX	Y
	xor	a, a
	jr	2f
1:	SHL1
	rla
2:	dec	(iy + FL + 1)
	jr	nz, 1b
	STX	P
	ld	(iy + P + 8), a
	or	a, a
	sbc	hl, hl
	ld	(iy + P + 9), hl
	ld	(iy + P + 12), hl
	ld	(iy + P + 14), hl
	ld	a, (iy + FL)
	add	a, 7
	rrca
	rrca
	rrca
	and	a, 15
	ld	b, a
	ld	hl, W + P
	xor	a, a
1:	or	a, (hl)
	inc	hl
	djnz	1b
	ld	de, W + Y
	ld	bc, 8
	ldir
	or	a, a
	jr	z, .Laligned
	set	0, (iy + Y)
.Laligned:
	ld	a, (iy + X + 9)
	xor	a, (iy + Y + 9)
	jr	nz, .Ldiff
	ld	hl, (iy + X)
	ld	de, (iy + Y)
	add	hl, de
	ld	(iy + X), hl
	ld	hl, (iy + X + 3)
	ld	de, (iy + Y + 3)
	adc	hl, de
	ld	(iy + X + 3), hl
	ld	hl, (iy + X + 6)
	ld	de, (iy + Y + 6)
	adc	hl, de
	ld	(iy + X + 6), hl
	ld	a, (iy + X + 8)
	or	a, a
	jr	z, 2f
	ld	hl, W + X + 8	; Uebertrag: um 1 nach rechts
	ld	b, 9
	or	a, a
1:	rr	(hl)
	dec	hl
	djnz	1b
	jr	nc, 3f
	set	0, (iy + X)
3:	ld	hl, (iy + X + 10)
	inc	hl
	ld	(iy + X + 10), hl
2:	LDX	X
	jp	pack
.Ldiff:	or	a, a
	ld	hl, (iy + X)
	ld	de, (iy + Y)
	sbc	hl, de
	ld	(iy + X), hl
	ld	hl, (iy + X + 3)
	ld	de, (iy + Y + 3)
	sbc	hl, de
	ld	(iy + X + 3), hl
	ld	hl, (iy + X + 6)
	ld	de, (iy + Y + 6)
	sbc	hl, de
	ld	(iy + X + 6), hl
	jr	nc, norm
	ld	hl, W + X	; negativ: umdrehen
	ld	b, 8
	or	a, a
1:	ld	a, 0
	sbc	a, (hl)
	ld	(hl), a
	inc	hl
	djnz	1b
	ld	a, (iy + X + 9)
	xor	a, 0x80
	ld	(iy + X + 9), a
; Mantisse in X nach links ruecken, bis das oberste Bit gesetzt ist
norm:	ld	b, 8
1:	ld	a, (iy + X + 7)
	or	a, a
	jr	nz, 2f
	push	bc
	ld	hl, W + X + 6
	ld	de, W + X + 7
	ld	bc, 7
	lddr
	pop	bc
	ld	(iy + X), a
	ld	hl, (iy + X + 10)
	ld	de, -8
	add	hl, de
	ld	(iy + X + 10), hl
	djnz	1b
	ld	(iy + X + 9), b	; genau 0
	jp	zero
2:	LDX	X
3:	bit	7, b
	jp	nz, pack
	SHL1
	call	dece
	jr	3b
dece:	push	hl
	ld	hl, (iy + X + 10)
	dec	hl
	ld	(iy + X + 10), hl
	pop	hl
	ret

; ---- ganze Zahl E:HL ----
__ultod:
	push	af
	xor	a, a
	jr	1f
__ltod:	push	af
	bit	7, e
	ld	a, 0
	jr	z, 1f
	push	de		; Betrag
	ex	de, hl
	or	a, a
	sbc	hl, hl
	sbc	hl, de
	pop	de
	sbc	a, e
	ld	e, a
	ld	a, 0x80
1:	PROLOG
	ld	iy, W
	ld	(iy + X + 9), a
	ld	bc, 0
	ld	(iy + X), bc
	ld	(iy + X + 1), bc
	ld	(iy + X + 4), hl
	ld	(iy + X + 7), e
	ld	hl, 1023 + 31
	ld	(iy + X + 10), hl
	jp	norm

; ---- Multiplikation: 7 x 7 Bytes, spaltenweise ----
.macro MAC i, j
	ld	b, (iy + X + 1 + \i)
	ld	c, (iy + Y + 1 + \j)
	mlt	bc
	add	hl, bc
.endm
.macro COL n			; unterstes Byte ablegen, Rest um 8 Bit weiter
	ld	(iy + P + \n), hl
	ld	(iy + P + \n + 3), 0
	ld	hl, (iy + P + \n + 1)
.endm
special:			; A = Arten vereinigt
	bit	2, a
	jp	nz, nan
	cp	a, 3
	jp	z, nan
	cp	a, 1
	jp	z, zero
	jp	inf
__dmul:	push	af
	xor	a, a
	PROLOG
	call	enter
	call	signs
	jr	nz, special
	ld	hl, (iy + X + 10)
	ld	de, (iy + Y + 10)
	add	hl, de
	ld	de, -1022
	add	hl, de
	ld	(iy + X + 10), hl
	or	a, a
	sbc	hl, hl
	ld	bc, 0
; Spalte 0
	MAC	0, 0
	COL	0
; Spalte 1
	MAC	0, 1
	MAC	1, 0
	COL	1
; Spalte 2
	MAC	0, 2
	MAC	1, 1
	MAC	2, 0
	COL	2
; Spalte 3
	MAC	0, 3
	MAC	1, 2
	MAC	2, 1
	MAC	3, 0
	COL	3
; Spalte 4
	MAC	0, 4
	MAC	1, 3
	MAC	2, 2
	MAC	3, 1
	MAC	4, 0
	COL	4
; Spalte 5
	MAC	0, 5
	MAC	1, 4
	MAC	2, 3
	MAC	3, 2
	MAC	4, 1
	MAC	5, 0
	COL	5
; Spalte 6
	MAC	0, 6
	MAC	1, 5
	MAC	2, 4
	MAC	3, 3
	MAC	4, 2
	MAC	5, 1
	MAC	6, 0
	COL	6
; Spalte 7
	MAC	1, 6
	MAC	2, 5
	MAC	3, 4
	MAC	4, 3
	MAC	5, 2
	MAC	6, 1
	COL	7
; Spalte 8
	MAC	2, 6
	MAC	3, 5
	MAC	4, 4
	MAC	5, 3
	MAC	6, 2
	COL	8
; Spalte 9
	MAC	3, 6
	MAC	4, 5
	MAC	5, 4
	MAC	6, 3
	COL	9
; Spalte 10
	MAC	4, 6
	MAC	5, 5
	MAC	6, 4
	COL	10
; Spalte 11
	MAC	5, 6
	MAC	6, 5
	COL	11
; Spalte 12
	MAC	6, 6
	COL	12
	; Produktbytes 0..13; die unteren 6 zaehlen nur als Rest
	ld	a, (iy + P)
	or	a, (iy + P + 1)
	or	a, (iy + P + 2)
	or	a, (iy + P + 3)
	or	a, (iy + P + 4)
	or	a, (iy + P + 5)
	LDX	P + 6
	jr	z, 1f
	set	0, l
1:
fin:	bit	7, b
	jp	nz, pack
	SHL1
	call	dece
	jp	pack
signs:	push	af
	ld	a, (iy + X + 9)
	xor	a, (iy + Y + 9)
	ld	(iy + X + 9), a
	pop	af
	ret

; ---- Division: Bit fuer Bit, 56 Stellen und Rest ----
__ddiv:	push	af
	xor	a, a
	PROLOG
	call	enter
	call	signs
	jr	z, .Ldivn
	ld	a, c		; durch 0 = mal unendlich und umgekehrt
	bit	2, a
	jr	nz, 1f
	or	a, a
	jr	z, 1f
	xor	a, 3
1:	or	a, b
	jp	special
.Ldivn:	ld	hl, (iy + X + 10)
	ld	de, (iy + Y + 10)
	sbc	hl, de
	ld	de, 1023
	add	hl, de
	ld	(iy + X + 10), hl
	; Nenner: Bytes 1..7 der Mantisse; oberstes Byte in IXL. Beide zuerst um 1 nach rechts,
	; damit der Rest in 56 Bit Platz hat (die unteren 11 Bit der Mantissen sind 0)
	ld	hl, W + X + 7
	call	rrm
	ld	hl, W + Y + 7
	call	rrm
	ld	a, (iy + Y + 7)
	ld	ixl, a
	ld	bc, (iy + Y + 1)
	ld	de, (iy + Y + 4)
	ld	hl, (iy + X + 4)
	push	hl
	ld	hl, (iy + X + 1)
	ld	a, (iy + X + 7)
	ld	iy, W + P + 6
	ld	(iy + 0), 1
	ld	ixh, 7
	jr	.Lsub
.Lbit:	add	hl, hl
	ex	(sp), hl
	adc	hl, hl
	ex	(sp), hl
	adc	a, a
.Lsub:	or	a, a
	sbc	hl, bc
	ex	(sp), hl
	sbc	hl, de
	ex	(sp), hl
	sbc	a, ixl
	jr	nc, 1f
	add	hl, bc
	ex	(sp), hl
	adc	hl, de
	ex	(sp), hl
	adc	a, ixl
1:	rl	(iy + 0)	; sammelt das umgekehrte Bit; die 1 vom Anfang meldet das Ende
	jr	nc, .Lbit
	dec	iy
	ld	(iy + 0), 1
	dec	ixh
	jr	nz, .Lbit
	pop	de
	ld	iy, W
	or	a, a		; Rest vorhanden?
	jr	nz, 1f
	adc	hl, de
	jr	c, 1f
	jr	z, 2f
1:	ld	a, 1
2:	ld	(iy + P - 1), a
	ld	hl, W + P
	ld	b, 7
1:	ld	a, (hl)
	cpl
	ld	(hl), a
	inc	hl
	djnz	1b
	LDX	P - 1
	jp	fin
rrm:	ld	b, 7
	or	a, a
1:	rr	(hl)
	dec	hl
	djnz	1b
	ret

; ---- runden und zusammensetzen: BC:DE:HL mit gesetztem oberstem Bit ----
pack:	ld	a, h
	and	a, 7
	xor	a, 4
	or	a, l
	push	af		; Z: genau in der Mitte
	push	bc
	ld	bc, 0x400
	add	hl, bc
	pop	bc
	jr	nc, 1f
	ex	de, hl
	push	bc
	ld	bc, 1
	add	hl, bc
	pop	bc
	ex	de, hl
	jr	nc, 1f
	inc	c
	jr	nz, 1f
	inc	b
	jr	nz, 1f
	ld	b, 0x80
	push	hl
	ld	hl, (iy + X + 10)
	inc	hl
	ld	(iy + X + 10), hl
	pop	hl
1:	pop	af
	jr	nz, 1f
	res	3, h		; auf gerade Zahl
1:	xor	a, a
	SHL1			; 11 Stellen nach rechts = 5 nach links und 2 Bytes weiter
	rla
	SHL1
	rla
	SHL1
	rla
	SHL1
	rla
	SHL1
	rla
	STX	P
	ld	(iy + P + 8), a
	ld	hl, (iy + X + 10)
	ld	a, h		; Exponent pruefen: 1..2046
	or	a, l
	jr	z, zero
	push	hl
	add	hl, hl
	pop	hl
	jr	c, zero
	ld	de, 2047
	or	a, a
	sbc	hl, de
	jr	nc, inf
	add	hl, de
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl		; H:L = Exponent um 4 nach links
	ld	a, (iy + P + 8)
	and	a, 15
	or	a, l
	ld	c, a
	ld	a, h
	or	a, (iy + X + 9)
	ld	b, a
	ld	hl, (iy + P + 2)
	ld	de, (iy + P + 5)
leave:	pop	iy
	pop	ix
	pop	af
	ret
zero:	ld	c, 0
	ld	b, c
	jr	1f
nan:	ld	bc, 0x7FF8
	jr	2f
inf:	ld	bc, 0x7FF0
1:	ld	a, b
	or	a, (iy + X + 9)
	ld	b, a
2:	or	a, a
	sbc	hl, hl
	ex	de, hl
	or	a, a
	sbc	hl, hl
	jr	leave
