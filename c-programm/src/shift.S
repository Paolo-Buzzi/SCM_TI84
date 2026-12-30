; 64-Bit-Schieben (BC:DE:HL, Anzahl auf dem Stapel). Die Fassung der Toolchain schiebt bitweise;
; hier hoechstens 7 Bit einzeln, der Rest byteweise ueber den Stapel. Macht alle Kommarechnungen schneller.
	.assume	adl=1
	.section	.text.__llshr,"ax",@progbits
	.global	__llshru
	.type	__llshru, @function
	.global	__llshrs
	.type	__llshrs, @function
.macro SHL1
	add	hl, hl
	ex	de, hl
	adc	hl, hl
	ex	de, hl
	rl	c
	rl	b
.endm
__llshrs:
	push	af
	ld	a, b
	rlca
	sbc	a, a
	jr	.Lright
__llshru:
	push	af
	xor	a, a
.Lright:			; A = neuntes Byte
	push	iy
	ld	iy, 0
	add	iy, sp
	push	af
	ld	a, (iy + 9)
	neg
	and	a, 7
	ld	iyl, a
	pop	af
	inc	iyl
	jr	2f
1:	SHL1
	rla
2:	dec	iyl
	jr	nz, 1b
	ld	iy, -17
	add	iy, sp
	ld	sp, iy
	ld	(iy + 0), hl
	ld	(iy + 3), de
	ld	(iy + 6), bc
	ld	(iy + 8), a
	add	a, a
	sbc	hl, hl
	ld	(iy + 9), hl
	ld	(iy + 12), hl
	ld	(iy + 13), hl
	ld	a, (iy + 26)
	add	a, 7
	rrca
	rrca
	rrca
	and	a, 15
	ld	bc, 0
	ld	c, a
	add	iy, bc
	ld	hl, (iy + 0)
	ld	de, (iy + 3)
	ld	bc, (iy + 6)
	ld	iy, 17
	add	iy, sp
	ld	sp, iy
	pop	iy
	pop	af
	ret

	.section	.text.__llshl,"ax",@progbits
	.global	__llshl
	.type	__llshl, @function
__llshl:
	push	af
	push	iy
	ld	iy, 0
	add	iy, sp
	ld	a, (iy + 9)
	and	a, 7
	inc	a
	jr	2f
1:	SHL1
2:	dec	a
	jr	nz, 1b
	ld	a, (iy + 9)
	rrca
	rrca
	rrca
	and	a, 7
	jr	z, 3f
	neg
	add	a, 8
	ld	iy, -17
	add	iy, sp
	ld	sp, iy
	ld	(iy + 8), hl
	ld	(iy + 11), de
	ld	(iy + 14), bc
	or	a, a
	sbc	hl, hl
	ld	(iy + 1), hl
	ld	(iy + 4), hl
	ld	(iy + 5), hl
	ld	bc, 0
	ld	c, a
	add	iy, bc
	ld	hl, (iy + 0)
	ld	de, (iy + 3)
	ld	bc, (iy + 6)
	ld	iy, 17
	add	iy, sp
	ld	sp, iy
3:	pop	iy
	pop	af
	ret
