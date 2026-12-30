	.assume	ADL = 1
	.file	"llvm-link"
	.section	.text._plat_init,"ax",@progbits
	.globl	_plat_init                      ; -- Begin function plat_init
	.type	_plat_init,@function
_plat_init:                             ; @plat_init
; %bb.0:
	call	__frameset0
	ld	hl, -2883584
	xor	a, a
	ld	(-2883584), a
	push	hl
	pop	de
	inc	de
	ld	bc, 153599
	ldir
	call	_boot_Set48MHzMode
	ld	hl, (-1900520)
	ld	(_oldctl), hl
	or	a, a
	sbc	hl, hl
	ld	l, (ix + 9)
	add	hl, hl
	push	hl
	ld	hl, (ix + 6)
	push	hl
	ld	hl, _palette
	push	hl
	call	_memcpy
	pop	hl
	pop	hl
	pop	hl
	ld	iy, -3145600
	call	_os_DisableAPD
	ld	hl, -2883584
	ld	(-1900528), hl
	ld	bc, 512
	ld	de, -1900032
	ld	hl, _palette
	call	_OUTLINED_FUNCTION_1
	pop	ix
	ret
	.local	.Lfunc_end0
.Lfunc_end0:
	.size	_plat_init, .Lfunc_end0-_plat_init
                                        ; -- End function
	.section	.text._plat_flip,"ax",@progbits
	.globl	_plat_flip                      ; -- Begin function plat_flip
	.type	_plat_flip,@function
_plat_flip:                             ; @plat_flip
; %bb.0:
	ld	de, -1900032
	ld	hl, _palette
	ld	bc, 512
	call	_OUTLINED_FUNCTION_1
	ld	hl, (_vbuf)
	ld	(-1900528), hl
	ld	de, -2883584
	or	a, a
	sbc	hl, de
	jr	z, .LBB1_2
; %bb.1:
	ld	hl, -2883584
	jr	.LBB1_3
	.local	.LBB1_2
.LBB1_2:
	ld	hl, -2806784
	.local	.LBB1_3
.LBB1_3:
	ld	(_vbuf), hl
	ld	a, 4
	ld	(-1900504), a
	ld	a, 1
	ld	(_flipped), a
	ret
	.local	.Lfunc_end1
.Lfunc_end1:
	.size	_plat_flip, .Lfunc_end1-_plat_flip
                                        ; -- End function
	.section	.text._plat_poll,"ax",@progbits
	.globl	_plat_poll                      ; -- Begin function plat_poll
	.type	_plat_poll,@function
_plat_poll:                             ; @plat_poll
; %bb.0:
	call	_os_GetCSC
	ld	l, a
	or	a, a
	jr	z, .LBB2_3
; %bb.1:
	ld	a, (_qw)
	ld	e, a
	ld	a, (_qr)
	ld	c, a
	ld	a, e
	sub	a, c
	cp	a, 16
	jr	nc, .LBB2_3
; %bb.2:
	ld	iy, _queue
	ld	a, e
	inc	a
	ld	(_qw), a
	ld	a, e
	and	a, 15
	ld	de, 0
	ld	e, a
	add	iy, de
	ld	(iy), l
	.local	.LBB2_3
.LBB2_3:
	ret
	.local	.Lfunc_end2
.Lfunc_end2:
	.size	_plat_poll, .Lfunc_end2-_plat_poll
                                        ; -- End function
	.section	.text._plat_pending,"ax",@progbits
	.globl	_plat_pending                   ; -- Begin function plat_pending
	.type	_plat_pending,@function
_plat_pending:                          ; @plat_pending
; %bb.0:
	call	_plat_poll
	ld	a, (_qr)
	ld	l, a
	ld	a, (_qw)
	ld	e, a
	ld	a, l
	cp	a, e
	jr	nz, .LBB3_2
; %bb.1:
	xor	a, a
	ret
	.local	.LBB3_2
.LBB3_2:
	ld	a, -1
	ret
	.local	.Lfunc_end3
.Lfunc_end3:
	.size	_plat_pending, .Lfunc_end3-_plat_pending
                                        ; -- End function
	.section	.text._plat_key,"ax",@progbits
	.globl	_plat_key                       ; -- Begin function plat_key
	.type	_plat_key,@function
_plat_key:                              ; @plat_key
; %bb.0:
	.local	.LBB4_1
.LBB4_1:                                ; =>This Inner Loop Header: Depth=1
	call	_plat_pending
	rrca
	jr	c, .LBB4_3
; %bb.2:                                ;   in Loop: Header=BB4_1 Depth=1
	;APP
	ei
	halt
	.assume	ADL = 1
	;NO_APP
	jr	.LBB4_1
	.local	.LBB4_3
.LBB4_3:
	ld	a, (_flipped)
	bit	0, a
	ld	de, 25001
	jr	z, .LBB4_6
	.local	.LBB4_4
.LBB4_4:                                ; %.preheader
                                        ; =>This Inner Loop Header: Depth=1
	dec	de
	sbc	hl, hl
	adc	hl, de
	jr	z, .LBB4_6
; %bb.5:                                ;   in Loop: Header=BB4_4 Depth=1
	ld	a, (-1900512)
	bit	2, a
	jr	z, .LBB4_4
	.local	.LBB4_6
.LBB4_6:                                ; %.loopexit
	xor	a, a
	ld	(_flipped), a
	ld	a, (_qr)
	ld	hl, _qr
	inc	(hl)
	and	a, 15
	ld	de, 0
	ld	e, a
	ld	hl, _queue
	add	hl, de
	ld	a, (hl)
	ret
	.local	.Lfunc_end4
.Lfunc_end4:
	.size	_plat_key, .Lfunc_end4-_plat_key
                                        ; -- End function
	.section	.text._plat_show,"ax",@progbits
	.globl	_plat_show                      ; -- Begin function plat_show
	.type	_plat_show,@function
_plat_show:                             ; @plat_show
; %bb.0:
	ld	hl, -6
	call	__frameset
	ld	iy, (ix + 6)
	ld	hl, (ix + 9)
	ld	de, (ix + 15)
	ld	bc, 320
	call	__imulu
	lea	bc, iy + 0
	.local	.LBB5_1
.LBB5_1:                                ; =>This Inner Loop Header: Depth=1
	add	hl, bc
	push	hl
	pop	bc
	sbc	hl, hl
	adc	hl, de
	jr	z, .LBB5_5
; %bb.2:                                ;   in Loop: Header=BB5_1 Depth=1
	ld	(ix - 3), de
	ld	iy, (_vbuf)
	lea	hl, iy + 0
	ld	de, -2883584
	or	a, a
	sbc	hl, de
	ld	hl, -2806784
	jr	z, .LBB5_4
; %bb.3:                                ;   in Loop: Header=BB5_1 Depth=1
	ld	hl, -2883584
	.local	.LBB5_4
.LBB5_4:                                ;   in Loop: Header=BB5_1 Depth=1
	add	hl, bc
	add	iy, bc
	ld	de, (ix + 12)
	push	de
	push	iy
	push	hl
	ld	(ix - 6), bc
	call	_memcpy
	pop	hl
	pop	hl
	pop	hl
	ld	de, (ix - 3)
	dec	de
	ld	hl, (ix - 6)
	ld	bc, 320
	jr	.LBB5_1
	.local	.LBB5_5
.LBB5_5:
	ld	sp, ix
	pop	ix
	ret
	.local	.Lfunc_end5
.Lfunc_end5:
	.size	_plat_show, .Lfunc_end5-_plat_show
                                        ; -- End function
	.section	.text._plat_scroll,"ax",@progbits
	.globl	_plat_scroll                    ; -- Begin function plat_scroll
	.type	_plat_scroll,@function
_plat_scroll:                           ; @plat_scroll
; %bb.0:
	ld	hl, -12
	call	__frameset
	ld	iy, (ix + 6)
	ld	de, (ix + 12)
	sbc	hl, hl
	adc	hl, de
	push	de
	pop	bc
	jp	m, .LBB6_2
; %bb.1:
	ld	bc, 0
	.local	.LBB6_2
.LBB6_2:
	ld	hl, (ix + 9)
	ld	(ix - 3), hl
	ld	hl, (_vbuf)
	ld	(ix - 12), hl
	lea	hl, iy + 0
	or	a, a
	sbc	hl, bc
	ld	(ix - 9), hl
	ld	bc, 1
	push	de
	pop	hl
	or	a, a
	sbc	hl, bc
	call	pe, __setflag
	ex	de, hl
	jp	p, .LBB6_4
; %bb.3:
	or	a, a
	sbc	hl, hl
	.local	.LBB6_4
.LBB6_4:
	lea	de, iy + 0
	add	hl, de
	ld	(ix - 6), hl
	ld	de, -2883584
	ld	hl, (ix - 12)
	or	a, a
	sbc	hl, de
	jr	z, .LBB6_6
; %bb.5:
	ld	iy, -2883584
	jr	.LBB6_7
	.local	.LBB6_6
.LBB6_6:
	ld	iy, -2806784
	.local	.LBB6_7
.LBB6_7:
	ld	hl, (ix - 9)
	ld	bc, 320
	call	__imulu
	ex	de, hl
	lea	hl, iy + 0
	add	hl, de
	ld	(ix - 9), hl
	ld	hl, (ix - 6)
	call	__imulu
	ex	de, hl
	add	iy, de
	ld	hl, (ix - 3)
	call	__imulu
	ld	de, (ix - 9)
	ld	(ix + 6), de
	ld	(ix + 9), iy
	ld	(ix + 12), hl
	ld	sp, ix
	pop	ix
	jp	_memmove
	.local	.Lfunc_end6
.Lfunc_end6:
	.size	_plat_scroll, .Lfunc_end6-_plat_scroll
                                        ; -- End function
	.section	.text._plat_exit,"ax",@progbits
	.globl	_plat_exit                      ; -- Begin function plat_exit
	.type	_plat_exit,@function
_plat_exit:                             ; @plat_exit
; %bb.0:
	ld	iy, -2883584
	ld	a, -1
	ld	(-2883584), a
	lea	de, iy + 1
	lea	hl, iy + 0
	ld	bc, 153599
	ldir
	ld	(-1900528), iy
	ld	hl, (_oldctl)
	ld	(-1900520), hl
	ld	iy, -3145600
	call	_os_EnableAPD
	call	_os_ClrLCDFull
	call	_os_HomeUp
	jp	_os_DrawStatusBar
	.local	.Lfunc_end7
.Lfunc_end7:
	.size	_plat_exit, .Lfunc_end7-_plat_exit
                                        ; -- End function
	.section	.text._ui_init,"ax",@progbits
	.globl	_ui_init                        ; -- Begin function ui_init
	.type	_ui_init,@function
_ui_init:                               ; @ui_init
; %bb.0:
	ld	hl, -164
	call	__frameset
	lea	ix, ix - 36
	lea	iy, ix - 101
	ld	hl, _pairs
	ld	(ix - 104), hl
	ld	bc, 0
	lea	de, ix - 98
	ld	(ix - 107), de
	ld	(ix - 110), iy
	lea	de, iy + 0
	ld	(ix - 116), de
	.local	.LBB8_1
.LBB8_1:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB8_3 Depth 2
                                        ;       Child Loop BB8_5 Depth 3
	ld	de, 16
	push	bc
	pop	hl
	or	a, a
	sbc	hl, de
	jp	z, .LBB8_9
; %bb.2:                                ;   in Loop: Header=BB8_1 Depth=1
	push	bc
	pop	hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	ex	de, hl
	ld	hl, (ix - 107)
	add	hl, de
	ld	(ix - 122), hl
	ld	iy, 0
	.local	.LBB8_3
.LBB8_3:                                ;   Parent Loop BB8_1 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB8_5 Depth 3
	lea	hl, iy + 0
	ld	de, 4
	or	a, a
	sbc	hl, de
	jp	z, .LBB8_8
; %bb.4:                                ;   in Loop: Header=BB8_3 Depth=2
	ld	(ix - 119), bc
	lea	de, iy + 0
	ld	bc, 3
	push	bc
	pop	hl
	or	a, a
	sbc	hl, de
	ld	(ix - 125), hl
	ld	de, 0
	ld	(ix - 113), iy
	.local	.LBB8_5
.LBB8_5:                                ;   Parent Loop BB8_1 Depth=1
                                        ;     Parent Loop BB8_3 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	push	de
	pop	hl
	or	a, a
	sbc	hl, bc
	jr	z, .LBB8_7
; %bb.6:                                ;   in Loop: Header=BB8_5 Depth=3
	ld	iy, (ix - 104)
	add	iy, de
	ld	a, (iy)
	ld	bc, 0
	ld	c, a
	ld	hl, (ix - 125)
	call	__imulu
	ld	(ix - 128), hl
	ld	a, (iy + 3)
	ld	c, a
	ld	iy, (ix - 113)
	lea	hl, iy + 0
	call	__imulu
	ld	bc, (ix - 128)
	add	hl, bc
	ld	bc, 3
	call	__idivu
	ld	a, l
	ld	hl, (ix - 116)
	add	hl, de
	ld	(hl), a
	inc	de
	jr	.LBB8_5
	.local	.LBB8_7
.LBB8_7:                                ;   in Loop: Header=BB8_3 Depth=2
	ld	iy, (ix - 110)
	ld	a, (iy + 1)
	ld	d, 0
	ld	e, a
	ld	l, e
	ld	h, d
	ld	c, 13
	call	__sshl
	ld.sis	bc, -32768
	call	__sand
                                        ; kill: def $hl killed $hl def $uhl
	ld	(ix - 125), hl
	ld	a, (iy + 0)
	rrca
	rrca
	rrca
	and	a, 31
	ld	l, a
	ld	h, d
	ld	c, 10
	call	__sshl
	push	hl
	pop	iy
	ld	bc, (ix - 125)
	add	iy, bc
	push	de
	pop	hl
	add	hl, hl
	add	hl, hl
	ld.sis	bc, 992
	call	__sand
	ld	c, l
	ld	b, h
	lea	hl, iy + 0
	add	hl, bc
	ld	iy, (ix - 110)
	ld	a, (iy + 2)
	rrca
	rrca
	rrca
	and	a, 31
	ld	e, a
                                        ; kill: def $de killed $de killed $ude def $ude
	add	hl, de
	push	hl
	pop	iy
	ld	bc, (ix - 113)
	push	bc
	pop	hl
	add	hl, hl
	ex	de, hl
	ld	hl, (ix - 122)
	add	hl, de
	push	de
	lea	de, iy + 0
	ld	(hl), e
	inc	hl
	ld	(hl), d
	pop	de
	push	bc
	pop	iy
	inc	iy
	ld	bc, (ix - 119)
	jp	.LBB8_3
	.local	.LBB8_8
.LBB8_8:                                ;   in Loop: Header=BB8_1 Depth=1
	inc	bc
	ld	iy, (ix - 104)
	lea	iy, iy + 6
	ld	(ix - 104), iy
	jp	.LBB8_1
	.local	.LBB8_9
.LBB8_9:
	ld	hl, 64
	push	hl
	ld	hl, (ix - 107)
	push	hl
	call	_plat_init
	lea	hl, ix + 36
	ld	sp, hl
	pop	ix
	ret
	.local	.Lfunc_end8
.Lfunc_end8:
	.size	_ui_init, .Lfunc_end8-_ui_init
                                        ; -- End function
	.section	.text._rect,"ax",@progbits
	.globl	_rect                           ; -- Begin function rect
	.type	_rect,@function
_rect:                                  ; @rect
; %bb.0:
	ld	hl, -6
	call	__frameset
	ld	de, (ix + 12)
	ld	bc, 1
	push	de
	pop	hl
	or	a, a
	sbc	hl, bc
	call	pe, __setflag
	jp	p, .LBB9_2
	.local	.LBB9_1
.LBB9_1:                                ; %.loopexit
	ld	sp, ix
	pop	ix
	ret
	.local	.LBB9_2
.LBB9_2:
	ld	hl, (ix + 9)
	ld	bc, (ix + 15)
	ld	(ix - 3), bc
	ld	iy, (_vbuf)
	ld	bc, 320
	call	__imulu
	push	hl
	pop	bc
	add	iy, bc
	ld	bc, (ix + 6)
	.local	.LBB9_3
.LBB9_3:                                ; =>This Inner Loop Header: Depth=1
	add	iy, bc
	ld	hl, (ix - 3)
	ld	bc, 1
	or	a, a
	sbc	hl, bc
	call	pe, __setflag
	jp	m, .LBB9_1
; %bb.4:                                ;   in Loop: Header=BB9_3 Depth=1
	push	de
	ld	hl, (ix + 18)
	push	hl
	ld	(ix - 6), iy
	push	iy
	call	_memset
	ld	de, (ix + 12)
	pop	hl
	pop	hl
	pop	hl
	ld	hl, (ix - 3)
	dec	hl
	ld	(ix - 3), hl
	ld	bc, 320
	ld	iy, (ix - 6)
	jr	.LBB9_3
	.local	.Lfunc_end9
.Lfunc_end9:
	.size	_rect, .Lfunc_end9-_rect
                                        ; -- End function
	.section	.text._card,"ax",@progbits
	.globl	_card                           ; -- Begin function card
	.type	_card,@function
_card:                                  ; @card
; %bb.0:
	ld	hl, -12
	call	__frameset
	ld	hl, (ix + 18)
	push	hl
	ld	hl, (ix + 15)
	push	hl
	ld	hl, (ix + 12)
	push	hl
	ld	hl, (ix + 9)
	push	hl
	ld	hl, (ix + 6)
	push	hl
	call	_rect
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	ld	iy, (_vbuf)
	ld	hl, (ix + 9)
	ld	bc, 320
	call	__imulu
	ex	de, hl
	add	iy, de
	ld	de, (ix + 6)
	add	iy, de
	ld	(ix - 6), iy
	ld	hl, (ix + 15)
	call	__imulu
	ex	de, hl
	lea	hl, iy + 0
	add	hl, de
	ld	(ix - 9), hl
	ld	de, -320
	add	hl, de
	ld	(ix - 3), hl
	lea	hl, iy + 0
	ld	bc, (ix + 12)
	add	hl, bc
	ld	de, 319
	add	hl, de
	ld	a, (ix + 21)
	ld	(hl), a
	ld	iy, (ix - 6)
	inc	de
	add	iy, de
	ld	(iy), a
	ld	de, -2
	push	bc
	pop	hl
	add	hl, de
	ex	de, hl
	ld	hl, (ix - 6)
	push	hl
	pop	iy
	add	iy, de
	ld	(iy), a
	dec	bc
	ld	(ix - 12), bc
	push	hl
	pop	iy
	add	iy, bc
	ld	(iy), a
	push	hl
	pop	iy
	ld	(iy + 1), a
	ld	(iy), a
	ld	iy, (ix - 3)
	add	iy, de
	ld	(iy), a
	ld	iy, (ix - 3)
	add	iy, bc
	ld	(iy), a
	ld	de, -319
	ld	bc, (ix - 9)
	push	bc
	pop	iy
	add	iy, de
	ld	(iy), a
	ld	hl, (ix - 3)
	ld	(hl), a
	ld	de, -640
	push	bc
	pop	hl
	add	hl, de
	push	hl
	pop	iy
	ld	de, (ix - 12)
	add	iy, de
	ld	(iy), a
	ld	(hl), a
	ld	sp, ix
	pop	ix
	ret
	.local	.Lfunc_end10
.Lfunc_end10:
	.size	_card, .Lfunc_end10-_card
                                        ; -- End function
	.section	.text._textw,"ax",@progbits
	.globl	_textw                          ; -- Begin function textw
	.type	_textw,@function
_textw:                                 ; @textw
; %bb.0:
	ld	hl, -12
	call	__frameset
	ld	d, (ix + 6)
	ld	hl, (ix + 9)
	ld	iy, _fonts
	ld	bc, 0
	ld	(ix - 3), hl
	ld	e, 10
	mlt	de
	add	iy, de
	ld	(ix - 9), iy
	.local	.LBB11_1
.LBB11_1:                               ; =>This Inner Loop Header: Depth=1
	ld	a, (hl)
	or	a, a
	jr	z, .LBB11_3
; %bb.2:                                ;   in Loop: Header=BB11_1 Depth=1
	ld	iy, (ix - 9)
	ld	hl, (iy + 1)
	ld	(ix - 12), hl
	pea	ix - 3
	ld	(ix - 6), bc
	call	_glyph
	ld	iy, (ix - 6)
	pop	hl
	ld	de, 0
	ld	e, a
	ld	hl, (ix - 12)
	add	hl, de
	ld	e, (hl)
	add	iy, de
	lea	bc, iy + 0
	ld	hl, (ix - 3)
	jr	.LBB11_1
	.local	.LBB11_3
.LBB11_3:
	push	bc
	pop	hl
	ld	sp, ix
	pop	ix
	ret
	.local	.Lfunc_end11
.Lfunc_end11:
	.size	_textw, .Lfunc_end11-_textw
                                        ; -- End function
	.section	.text._glyph,"ax",@progbits
	.type	_glyph,@function                ; -- Begin function glyph
_glyph:                                 ; @glyph
; %bb.0:
	ld	hl, -6
	call	__frameset
	ld	hl, (ix + 6)
	ld	hl, (hl)
	ld	(ix - 6), hl
	ld	a, (hl)
	ld	bc, 0
	push	bc
	pop	hl
	ld	l, a
	ld	(ix - 3), hl
	cp	a, -32
	jr	c, .LBB12_2
; %bb.1:
	ld	hl, (ix - 3)
	push	bc
	pop	de
	ld	c, 12
	call	__ishl
                                        ; kill: def $hl killed $hl killed $uhl
	ld.sis	bc, -4096
	call	__sand
	push	de
	pop	bc
	ld	e, l
	ld	d, h
	ld	iy, (ix - 6)
	ld	a, (iy + 1)
	and	a, 63
	push	bc
	pop	hl
	ld	l, a
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, de
	ld	iy, (ix - 6)
	ld	a, (iy + 2)
	and	a, 63
	push	bc
	pop	de
	ld	e, a
	add	hl, de
	ld	(ix - 3), hl
	ld	iy, (ix - 6)
	lea	iy, iy + 3
	jr	.LBB12_4
	.local	.LBB12_2
.LBB12_2:
	ld	de, (ix - 6)
	cp	a, -64
	jr	c, .LBB12_5
; %bb.3:
	ld	hl, (ix - 3)
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
	add	hl, hl
                                        ; kill: def $hl killed $hl killed $uhl
	push	bc
	pop	iy
	ld.sis	bc, 1984
	call	__sand
	lea	bc, iy + 0
	push	hl
	pop	iy
	push	bc
	pop	hl
	ex	de, hl
	ld	e, iyl
	ld	d, iyh
	ex	de, hl
	ld	iy, (ix - 6)
	ld	a, (iy + 1)
	and	a, 63
	push	bc
	pop	de
	ld	e, a
	add	hl, de
	ld	(ix - 3), hl
	ld	iy, (ix - 6)
	lea	iy, iy + 2
	.local	.LBB12_4
.LBB12_4:
	lea	de, iy + 0
	jr	.LBB12_6
	.local	.LBB12_5
.LBB12_5:
	inc	de
	.local	.LBB12_6
.LBB12_6:
	ld	hl, (ix + 6)
	ld	(hl), de
	ld	de, 127
	ld	hl, (ix - 3)
	or	a, a
	sbc	hl, de
	jr	nc, .LBB12_8
; %bb.7:
	ld	l, -32
	ld	de, (ix - 3)
	ld	a, e
	add	a, l
	ld	e, a
	jr	.LBB12_13
	.local	.LBB12_8
.LBB12_8:
	ld	hl, _extra_cp
	ld	e, 95
	ld	d, 31
	.local	.LBB12_9
.LBB12_9:                               ; %.preheader
                                        ; =>This Inner Loop Header: Depth=1
	ld	a, e
	cp	a, 100
	jr	z, .LBB12_12
; %bb.10:                               ;   in Loop: Header=BB12_9 Depth=1
	push	hl
	pop	iy
	ld	hl, (hl)
	ld	c, l
	ld	b, h
	ld	hl, (ix - 3)
	or	a, a
	sbc	hl, bc
	jr	z, .LBB12_13
; %bb.11:                               ;   in Loop: Header=BB12_9 Depth=1
	inc	e
	lea	hl, iy + 2
	ld	bc, 0
	jr	.LBB12_9
	.local	.LBB12_12
.LBB12_12:
	ld	e, d
	.local	.LBB12_13
.LBB12_13:                              ; %.loopexit
	ld	a, e
	ld	sp, ix
	pop	ix
	ret
	.local	.Lfunc_end12
.Lfunc_end12:
	.size	_glyph, .Lfunc_end12-_glyph
                                        ; -- End function
	.section	.text._text,"ax",@progbits
	.globl	_text                           ; -- Begin function text
	.type	_text,@function
_text:                                  ; @text
; %bb.0:
	ld	hl, -30
	call	__frameset
	ld	d, (ix + 6)
	ld	a, (ix + 9)
	ld	hl, (ix + 12)
	ld	(ix - 6), hl
	ld	bc, (ix + 18)
	ld	hl, _fonts
	ld	(ix - 3), bc
	ld	e, 10
	mlt	de
	add	hl, de
	ld	(ix - 9), hl
	add	a, a
	add	a, a
	ld	(ix - 12), a
	call	_plat_poll
	ld	hl, (ix + 15)
	ld	bc, 320
	call	__imulu
	ld	(ix - 15), hl
	ld	l, (ix - 12)                    ; 1-byte Folded Reload
	ld	(ix - 12), hl
	ld	hl, (ix + 18)
	.local	.LBB13_1
.LBB13_1:                               ; =>This Inner Loop Header: Depth=1
	ld	a, (hl)
	or	a, a
	jp	z, .LBB13_4
; %bb.2:                                ;   in Loop: Header=BB13_1 Depth=1
	pea	ix - 3
	call	_glyph
	pop	hl
	ld	iy, (ix - 9)
	ld	hl, (iy + 1)
	ld	de, 0
	push	de
	pop	iy
	ld	iyl, a
	lea	bc, iy + 0
	add	hl, bc
	ld	a, (hl)
	push	de
	pop	bc
	ld	c, a
	ld	hl, (ix - 6)
	add	hl, bc
	ld	(ix - 21), hl
	ld	de, 321
	or	a, a
	sbc	hl, de
	call	pe, __setflag
	jp	p, .LBB13_4
; %bb.3:                                ;   in Loop: Header=BB13_1 Depth=1
	lea	de, iy + 0
	ld	iy, (ix - 9)
	ld	hl, (iy + 7)
	ld	(ix - 18), hl
	ld	iy, (ix - 9)
	ld	iy, (iy + 4)
	ex	de, hl
	add	hl, hl
	ex	de, hl
	add	iy, de
	ld	hl, (iy)
	ld	de, 0
	ld	e, l
	ld	d, h
	ld	(ix - 27), de
	ld	hl, (ix - 18)
	add	hl, de
	ld	(ix - 18), hl
	push	bc
	pop	hl
	ld	de, 3
	add	hl, de
	ld	(ix - 30), hl
	ld	c, 2
	call	__ishru
	ld	(ix - 24), hl
	ld	iy, (_vbuf)
	ld	de, (ix - 15)
	add	iy, de
	ld	de, (ix - 6)
	add	iy, de
	ld	hl, (ix - 9)
	ld	hl, (hl)
	ld	(ix - 6), hl
	ld	hl, (ix - 30)
                                        ; kill: def $hl killed $hl killed $uhl
	ld.sis	bc, 508
	call	__sand
	ld	de, (ix - 27)
	ld	e, l
	ld	d, h
	ld	hl, 320
	or	a, a
	sbc	hl, de
	push	hl
	ld	hl, (ix - 12)
	push	hl
	ld	hl, (ix - 6)
	push	hl
	ld	hl, (ix - 24)
	push	hl
	push	iy
	ld	hl, (ix - 18)
	push	hl
	call	_blit
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	ld	hl, (ix - 3)
	ld	de, (ix - 21)
	ld	(ix - 6), de
	jp	.LBB13_1
	.local	.LBB13_4
.LBB13_4:
	ld	hl, (ix - 6)
	ld	sp, ix
	pop	ix
	ret
	.local	.Lfunc_end13
.Lfunc_end13:
	.size	_text, .Lfunc_end13-_text
                                        ; -- End function
	.section	.text._textr,"ax",@progbits
	.globl	_textr                          ; -- Begin function textr
	.type	_textr,@function
_textr:                                 ; @textr
; %bb.0:
	ld	hl, -11
	call	__frameset
	ld	hl, (ix + 6)
	ld	(ix - 5), l                     ; 1-byte Folded Spill
	ld	a, (ix + 9)
	ld	(ix - 4), a
	ld	de, (ix + 12)
	ld	(ix - 11), de
	ld	de, (ix + 15)
	ld	(ix - 3), de
	ld	de, (ix + 18)
	ld	(ix - 8), de
	push	de
	push	hl
	call	_textw
	ex	de, hl
	pop	hl
	pop	hl
	ld	hl, (ix - 11)
	or	a, a
	sbc	hl, de
	ld	a, (ix - 5)
	ld	(ix + 6), a
	ld	a, (ix - 4)
	ld	(ix + 9), a
	ld	(ix + 12), hl
	ld	hl, (ix - 3)
	ld	(ix + 15), hl
	ld	hl, (ix - 8)
	ld	(ix + 18), hl
	ld	sp, ix
	pop	ix
	jp	_text
	.local	.Lfunc_end14
.Lfunc_end14:
	.size	_textr, .Lfunc_end14-_textr
                                        ; -- End function
	.section	.text._wrap,"ax",@progbits
	.globl	_wrap                           ; -- Begin function wrap
	.type	_wrap,@function
_wrap:                                  ; @wrap
; %bb.0:
	ld	hl, -107
	call	__frameset
	ld	bc, (ix + 6)
	ld	hl, (ix + 15)
	ld	(ix - 86), hl
	ld	iy, (ix + 21)
	ld	hl, _fonts
	lea	de, ix - 80
	ld	(ix - 98), de
	ld	e, 10
	ld	d, c
	mlt	de
	add	hl, de
	ld	(ix - 92), hl
	ld	de, 225
	.local	.LBB15_1
.LBB15_1:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB15_3 Depth 2
	ld	a, (iy)
	or	a, a
	jp	z, .LBB15_18
; %bb.2:                                ;   in Loop: Header=BB15_1 Depth=1
	or	a, a
	sbc	hl, hl
	push	hl
	pop	bc
	ld	(ix - 101), hl
	ld	(ix - 95), iy
	.local	.LBB15_3
.LBB15_3:                               ;   Parent Loop BB15_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	iy, bc
	or	a, a
	ld	(ix - 89), bc
	jp	z, .LBB15_14
; %bb.4:                                ;   in Loop: Header=BB15_3 Depth=2
	cp	a, 10
	jp	z, .LBB15_14
; %bb.5:                                ;   in Loop: Header=BB15_3 Depth=2
	ld	(ix - 104), hl
	push	bc
	pop	hl
	push	bc
	pop	de
	ld	bc, 76
	or	a, a
	sbc	hl, bc
	jr	nc, .LBB15_10
; %bb.6:                                ;   in Loop: Header=BB15_3 Depth=2
	ld	(ix - 83), iy
	ld	a, (iy)
	cp	a, 32
	jr	z, .LBB15_8
; %bb.7:                                ;   in Loop: Header=BB15_3 Depth=2
	ld	de, (ix - 101)
	.local	.LBB15_8
.LBB15_8:                               ;   in Loop: Header=BB15_3 Depth=2
	ld	(ix - 101), de
	ld	iy, (ix - 92)
	ld	hl, (iy + 1)
	ld	(ix - 107), hl
	pea	ix - 83
	call	_glyph
	pop	hl
	ld	de, 0
	ld	e, a
	ld	hl, (ix - 107)
	add	hl, de
	ld	e, (hl)
	ld	hl, (ix - 104)
	add	hl, de
	ex	de, hl
	ld	hl, (ix + 18)
	or	a, a
	sbc	hl, de
	call	pe, __setflag
	jp	m, .LBB15_11
; %bb.9:                                ;   in Loop: Header=BB15_3 Depth=2
	ld	iy, (ix - 95)
	lea	bc, iy + 0
	ld	hl, (ix - 83)
	or	a, a
	sbc	hl, bc
	push	hl
	pop	bc
	lea	hl, iy + 0
	add	hl, bc
	ld	a, (hl)
	ex	de, hl
	ld	de, 225
	jr	.LBB15_3
	.local	.LBB15_10
.LBB15_10:                              ;   in Loop: Header=BB15_1 Depth=1
	ld	de, 225
	jr	.LBB15_14
	.local	.LBB15_11
.LBB15_11:                              ;   in Loop: Header=BB15_1 Depth=1
	ld	bc, (ix - 101)
	sbc	hl, hl
	adc	hl, bc
	ld	de, 225
	ld	hl, (ix - 89)
	jr	z, .LBB15_13
; %bb.12:                               ;   in Loop: Header=BB15_1 Depth=1
	push	bc
	pop	hl
	.local	.LBB15_13
.LBB15_13:                              ;   in Loop: Header=BB15_1 Depth=1
	ld	(ix - 89), hl
	.local	.LBB15_14
.LBB15_14:                              ; %.loopexit
                                        ;   in Loop: Header=BB15_1 Depth=1
	ld	hl, (ix - 92)
	ld	a, (hl)
	ld	bc, 0
	ld	c, a
	ld	hl, (ix - 86)
	ld	(ix - 101), bc
	add	hl, bc
	or	a, a
	sbc	hl, de
	call	pe, __setflag
	ld	hl, (ix - 95)
	jp	p, .LBB15_18
; %bb.15:                               ;   in Loop: Header=BB15_1 Depth=1
	ld	de, (ix - 89)
	push	de
	push	hl
	ld	hl, (ix - 98)
	push	hl
	call	_memcpy
	pop	hl
	pop	hl
	pop	hl
	ld	bc, (ix - 98)
	push	bc
	pop	hl
	ld	de, (ix - 89)
	add	hl, de
	ld	(hl), 0
	push	bc
	ld	hl, (ix - 86)
	push	hl
	ld	hl, (ix + 12)
	push	hl
	ld	hl, (ix + 9)
	push	hl
	ld	hl, (ix + 6)
	push	hl
	call	_text
	ld	de, 225
	ld	bc, (ix - 86)
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	ld	iy, (ix - 95)
	push	bc
	pop	hl
	inc	hl
	ld	bc, (ix - 101)
	add	hl, bc
	ld	(ix - 86), hl
	ld	bc, (ix - 89)
	add	iy, bc
	ld	a, (iy)
	cp	a, 10
	jr	z, .LBB15_17
; %bb.16:                               ;   in Loop: Header=BB15_1 Depth=1
	cp	a, 32
	jp	nz, .LBB15_1
	.local	.LBB15_17
.LBB15_17:                              ;   in Loop: Header=BB15_1 Depth=1
	inc	iy
	jp	.LBB15_1
	.local	.LBB15_18
.LBB15_18:
	ld	hl, (ix - 86)
	ld	sp, ix
	pop	ix
	ret
	.local	.Lfunc_end15
.Lfunc_end15:
	.size	_wrap, .Lfunc_end15-_wrap
                                        ; -- End function
	.section	.text._main,"ax",@progbits
	.globl	_main                           ; -- Begin function main
	.type	_main,@function
_main:                                  ; @main
; %bb.0:
	ld	hl, -100
	call	__frameset
	lea	hl, ix - 64
	ld	(ix - 85), hl
	call	_ui_init
	.local	.LBB16_1
.LBB16_1:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB16_2 Depth 2
                                        ;     Child Loop BB16_5 Depth 2
                                        ;     Child Loop BB16_8 Depth 2
                                        ;     Child Loop BB16_11 Depth 2
                                        ;     Child Loop BB16_14 Depth 2
                                        ;     Child Loop BB16_17 Depth 2
                                        ;       Child Loop BB16_19 Depth 3
                                        ;     Child Loop BB16_23 Depth 2
                                        ;     Child Loop BB16_26 Depth 2
                                        ;       Child Loop BB16_34 Depth 3
                                        ;       Child Loop BB16_37 Depth 3
                                        ;       Child Loop BB16_44 Depth 3
                                        ;       Child Loop BB16_47 Depth 3
                                        ;         Child Loop BB16_54 Depth 4
                                        ;           Child Loop BB16_56 Depth 5
                                        ;     Child Loop BB16_71 Depth 2
	ld	iy, (_vbuf)
	or	a, a
	sbc	hl, hl
	push	hl
	pop	bc
	push	bc
	pop	de
	ld	(ix - 67), iy
	.local	.LBB16_2
.LBB16_2:                               ;   Parent Loop BB16_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	iy, de
	ld	(ix - 70), de
	ex	de, hl
	ld	de, 76800
	or	a, a
	sbc	hl, de
	jr	z, .LBB16_4
; %bb.3:                                ;   in Loop: Header=BB16_2 Depth=2
	ld	(iy), 24
	call	_OUTLINED_FUNCTION_0
	ld	hl, (ix - 70)
	ld	de, 320
	add	hl, de
	ex	de, hl
	ld	iy, (ix - 67)
	jr	.LBB16_2
	.local	.LBB16_4
.LBB16_4:                               ;   in Loop: Header=BB16_1 Depth=1
	push	bc
	pop	de
	.local	.LBB16_5
.LBB16_5:                               ; %rect.exit
                                        ;   Parent Loop BB16_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ld	iy, (ix - 67)
	add	iy, de
	ld	(ix - 70), de
	ex	de, hl
	ld	de, 7040
	or	a, a
	sbc	hl, de
	jr	z, .LBB16_7
; %bb.6:                                ;   in Loop: Header=BB16_5 Depth=2
	ld	(iy), 0
	call	_OUTLINED_FUNCTION_0
	ld	hl, (ix - 70)
	ld	de, 320
	add	hl, de
	ex	de, hl
	jr	.LBB16_5
	.local	.LBB16_7
.LBB16_7:                               ; %rect.exit8
                                        ;   in Loop: Header=BB16_1 Depth=1
	ld	hl, _.str.5
	push	hl
	ld	hl, 2
	push	hl
	ld	de, 6
	push	de
	push	bc
	push	hl
	call	_text
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	ld	hl, _.str.9
	push	hl
	or	a, a
	sbc	hl, hl
	push	hl
	call	_textw
	ex	de, hl
	ld	(ix - 67), de
	pop	hl
	pop	hl
	ld	hl, 314
	or	a, a
	sbc	hl, de
	ld	de, _.str.9
	push	de
	ld	de, 4
	push	de
	push	hl
	or	a, a
	sbc	hl, hl
	push	hl
	push	hl
	call	_text
	ld	bc, 0
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	ld	hl, 298
	ld	de, (ix - 67)
	or	a, a
	sbc	hl, de
	ld	iy, (_vbuf)
	ld	de, 1920
	add	iy, de
	ex	de, hl
	add	iy, de
	push	bc
	pop	de
	ld	(ix - 70), iy
	.local	.LBB16_8
.LBB16_8:                               ;   Parent Loop BB16_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	iy, de
	ld	(ix - 67), de
	ex	de, hl
	ld	de, 3200
	or	a, a
	sbc	hl, de
	jr	z, .LBB16_10
; %bb.9:                                ;   in Loop: Header=BB16_8 Depth=2
	ld	(iy), 44
	lea	hl, iy + 1
	ex	de, hl
	lea	hl, iy + 0
	ld	bc, 11
	call	_OUTLINED_FUNCTION_2
	jr	.LBB16_8
	.local	.LBB16_10
.LBB16_10:                              ; %rect.exit9
                                        ;   in Loop: Header=BB16_1 Depth=1
	ld	hl, _.str
	push	hl
	ld	hl, 23
	push	hl
	ld	hl, 12
	push	hl
	ld	hl, 6
	push	hl
	push	bc
	call	_text
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	ld	hl, _.str.7
	push	hl
	or	a, a
	sbc	hl, hl
	push	hl
	call	_textw
	ex	de, hl
	pop	hl
	pop	hl
	ld	hl, 320
	or	a, a
	sbc	hl, de
	ld	bc, 2
	call	__idivs
	ld	de, _.str.7
	push	de
	ld	de, 23
	push	de
	push	hl
	ld	hl, 6
	push	hl
	or	a, a
	sbc	hl, hl
	push	hl
	call	_text
	ld	bc, 0
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	ld	iy, (_vbuf)
	ld	de, 8964
	add	iy, de
	push	bc
	pop	de
	.local	.LBB16_11
.LBB16_11:                              ;   Parent Loop BB16_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	push	de
	pop	hl
	ld	bc, 58240
	or	a, a
	sbc	hl, bc
	jr	z, .LBB16_13
; %bb.12:                               ;   in Loop: Header=BB16_11 Depth=2
	lea	hl, iy + 0
	add	hl, de
	ld	(hl), 27
	ex	de, hl
	ld	de, 320
	add	hl, de
	ex	de, hl
	jr	.LBB16_11
	.local	.LBB16_13
.LBB16_13:                              ;   in Loop: Header=BB16_1 Depth=1
	ld	hl, 1
	push	hl
	pop	iy
	ld	hl, 4
	ld	bc, 0
	push	bc
	pop	de
	ld	(ix - 67), de
	.local	.LBB16_14
.LBB16_14:                              ; %rect.exit10
                                        ;   Parent Loop BB16_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	push	hl
	pop	bc
	add	hl, bc
	or	a, a
	sbc	hl, bc
	jr	z, .LBB16_16
; %bb.15:                               ;   in Loop: Header=BB16_14 Depth=2
	ld	hl, (ix - 67)
	ld	de, 25
	add	hl, de
	ld	de, 27
	push	de
	ld	de, 1
	push	de
	push	iy
	push	hl
	ld	(ix - 73), bc
	push	bc
	ld	(ix - 70), iy
	call	_rect
	ld	iy, (ix - 70)
	ld	bc, 0
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	ld	hl, (ix - 73)
	ld	de, (ix - 67)
	inc	de
	ld	(ix - 67), de
	dec	hl
	lea	iy, iy + 2
	push	bc
	pop	de
	jr	.LBB16_14
	.local	.LBB16_16
.LBB16_16:                              ; %rect.exit11.preheader
                                        ;   in Loop: Header=BB16_1 Depth=1
	ld	hl, _.str.1
	push	hl
	ld	hl, 211
	push	hl
	ld	hl, 12
	push	hl
	ld	hl, 6
	push	hl
	push	de
	call	_text
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	ld	hl, _.str.8
	push	hl
	or	a, a
	sbc	hl, hl
	push	hl
	call	_textw
	ex	de, hl
	pop	hl
	pop	hl
	ld	hl, 320
	or	a, a
	sbc	hl, de
	ld	bc, 2
	call	__idivs
	ld	de, _.str.8
	push	de
	ld	de, 211
	push	de
	push	hl
	ld	hl, 6
	push	hl
	or	a, a
	sbc	hl, hl
	push	hl
	call	_text
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	ld	hl, _.str
	push	hl
	or	a, a
	sbc	hl, hl
	push	hl
	call	_textw
	ex	de, hl
	pop	hl
	pop	hl
	ld	hl, 308
	or	a, a
	sbc	hl, de
	ld	de, _.str
	push	de
	ld	de, 211
	push	de
	push	hl
	ld	hl, 6
	push	hl
	or	a, a
	sbc	hl, hl
	push	hl
	call	_text
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	ld	iy, (_vbuf)
	lea	hl, iy + 0
	ld	de, 66884
	add	hl, de
	ld	(hl), 27
	inc	de
	add	iy, de
	lea	de, iy + 0
	ld	bc, 309
	ldir
	ld	bc, 0
	push	bc
	pop	iy
	.local	.LBB16_17
.LBB16_17:                              ; %rect.exit11
                                        ;   Parent Loop BB16_1 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB16_19 Depth 3
	lea	hl, iy + 0
	ld	de, 4
	or	a, a
	sbc	hl, de
	jr	z, .LBB16_22
; %bb.18:                               ;   in Loop: Header=BB16_17 Depth=2
	lea	bc, iy + 0
	ld	hl, 316
	or	a, a
	sbc	hl, bc
	ex	de, hl
	ld	hl, 209
	or	a, a
	sbc	hl, bc
	ld	(ix - 70), iy
	add	iy, iy
	inc	iy
	ld	(ix - 67), iy
	ld	iy, (_vbuf)
	ld	bc, 320
	call	__imulu
	push	hl
	pop	bc
	add	iy, bc
	add	iy, de
	.local	.LBB16_19
.LBB16_19:                              ;   Parent Loop BB16_1 Depth=1
                                        ;     Parent Loop BB16_17 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ld	hl, (ix - 67)
	ld	de, 1
	or	a, a
	sbc	hl, de
	call	pe, __setflag
	jp	m, .LBB16_21
; %bb.20:                               ;   in Loop: Header=BB16_19 Depth=3
	ld	(iy), 27
	ld	de, (ix - 67)
	dec	de
	ld	(ix - 67), de
	ld	bc, 320
	add	iy, bc
	jr	.LBB16_19
	.local	.LBB16_21
.LBB16_21:                              ; %rect.exit13
                                        ;   in Loop: Header=BB16_17 Depth=2
	ld	iy, (ix - 70)
	inc	iy
	ld	bc, 0
	jr	.LBB16_17
	.local	.LBB16_22
.LBB16_22:                              ;   in Loop: Header=BB16_1 Depth=1
	ld	iy, (_vbuf)
	ld	de, 11528
	add	iy, de
	push	bc
	pop	de
	ld	(ix - 70), iy
	.local	.LBB16_23
.LBB16_23:                              ;   Parent Loop BB16_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	iy, de
	ld	(ix - 67), de
	ex	de, hl
	ld	de, 54400
	or	a, a
	sbc	hl, de
	jr	z, .LBB16_25
; %bb.24:                               ;   in Loop: Header=BB16_23 Depth=2
	ld	(iy), 27
	lea	hl, iy + 1
	ex	de, hl
	lea	hl, iy + 0
	ld	bc, 309
	call	_OUTLINED_FUNCTION_2
	jr	.LBB16_23
	.local	.LBB16_25
.LBB16_25:                              ;   in Loop: Header=BB16_1 Depth=1
	push	bc
	pop	iy
	push	bc
	pop	hl
	.local	.LBB16_26
.LBB16_26:                              ; %rect.exit12
                                        ;   Parent Loop BB16_1 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB16_34 Depth 3
                                        ;       Child Loop BB16_37 Depth 3
                                        ;       Child Loop BB16_44 Depth 3
                                        ;       Child Loop BB16_47 Depth 3
                                        ;         Child Loop BB16_54 Depth 4
                                        ;           Child Loop BB16_56 Depth 5
	push	hl
	pop	bc
	ld	de, 4
	or	a, a
	sbc	hl, de
	jp	z, .LBB16_70
; %bb.27:                               ;   in Loop: Header=BB16_26 Depth=2
	bit	0, c
	ld	hl, 164
	ld	(ix - 70), hl
	jr	nz, .LBB16_29
; %bb.28:                               ;   in Loop: Header=BB16_26 Depth=2
	ld	hl, 9
	ld	(ix - 70), hl
	.local	.LBB16_29
.LBB16_29:                              ;   in Loop: Header=BB16_26 Depth=2
	ld	(ix - 91), bc
	push	bc
	pop	hl
	ld	de, 2
	or	a, a
	sbc	hl, de
	sbc	a, a
	bit	0, a
	ld	hl, 37
	ld	(ix - 67), hl
	jr	nz, .LBB16_31
; %bb.30:                               ;   in Loop: Header=BB16_26 Depth=2
	ld	hl, 128
	ld	(ix - 67), hl
	.local	.LBB16_31
.LBB16_31:                              ;   in Loop: Header=BB16_26 Depth=2
	bit	0, a
	ld	hl, 89
	ex	de, hl
	jr	nz, .LBB16_33
; %bb.32:                               ;   in Loop: Header=BB16_26 Depth=2
	ld	hl, 77
	ex	de, hl
	.local	.LBB16_33
.LBB16_33:                              ;   in Loop: Header=BB16_26 Depth=2
	ld	iy, (_vbuf)
	ld	hl, (ix - 67)
	ld	bc, 320
	call	__imulu
	push	de
	pop	bc
	ex	de, hl
	ld	(ix - 79), de
	add	iy, de
	ld	de, (ix - 70)
	add	iy, de
	ld	(ix - 73), bc
	.local	.LBB16_34
.LBB16_34:                              ;   Parent Loop BB16_1 Depth=1
                                        ;     Parent Loop BB16_26 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	push	bc
	pop	hl
	ld	de, 1
	or	a, a
	sbc	hl, de
	call	pe, __setflag
	jp	m, .LBB16_36
; %bb.35:                               ;   in Loop: Header=BB16_34 Depth=3
	ld	(iy), 28
	lea	hl, iy + 1
	ex	de, hl
	lea	hl, iy + 0
	ld	(ix - 76), bc
	ld	bc, 152
	ldir
	ld	bc, (ix - 76)
	dec	bc
	ld	de, 320
	add	iy, de
	jr	.LBB16_34
	.local	.LBB16_36
.LBB16_36:                              ; %rect.exit14
                                        ;   in Loop: Header=BB16_26 Depth=2
	ld	hl, (ix - 70)
	ld	de, 153
	add	hl, de
	ld	(ix - 76), hl
	ld	hl, (ix - 67)
	ld	bc, 308
	call	__imulu
	ex	de, hl
	ld	hl, 63140
	or	a, a
	sbc	hl, de
	push	hl
	pop	iy
	ld	bc, 0
	push	bc
	pop	de
	.local	.LBB16_37
.LBB16_37:                              ;   Parent Loop BB16_1 Depth=1
                                        ;     Parent Loop BB16_26 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ld	hl, (ix - 73)
	or	a, a
	sbc	hl, de
	jr	z, .LBB16_43
; %bb.38:                               ;   in Loop: Header=BB16_37 Depth=3
	ld	hl, (ix - 67)
	ld	(ix - 88), de
	add	hl, de
	ld	(ix - 94), hl
	ld	(ix - 82), iy
	lea	hl, iy + 0
	ld	bc, 168
	call	__idivs
	push	hl
	pop	iy
	ld	de, -15
	add	hl, de
	ex	de, hl
	lea	iy, iy + 33
	ld	hl, (ix - 70)
	or	a, a
	sbc	hl, de
	call	pe, __setflag
	jp	m, .LBB16_40
; %bb.39:                               ;   in Loop: Header=BB16_37 Depth=3
	ld	de, (ix - 70)
	.local	.LBB16_40
.LBB16_40:                              ;   in Loop: Header=BB16_37 Depth=3
	lea	hl, iy + 0
	ld	bc, (ix - 76)
	or	a, a
	sbc	hl, bc
	call	pe, __setflag
	jp	m, .LBB16_42
; %bb.41:                               ;   in Loop: Header=BB16_37 Depth=3
	ld	iy, (ix - 76)
	.local	.LBB16_42
.LBB16_42:                              ;   in Loop: Header=BB16_37 Depth=3
	lea	hl, iy + 0
	or	a, a
	sbc	hl, de
	ld	bc, 44
	push	bc
	ld	bc, 1
	push	bc
	push	hl
	ld	hl, (ix - 94)
	push	hl
	push	de
	call	_rect
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	ld	hl, (ix - 88)
	inc	hl
	ld	de, -308
	ld	iy, (ix - 82)
	add	iy, de
	ex	de, hl
	ld	bc, 0
	jp	.LBB16_37
	.local	.LBB16_43
.LBB16_43:                              ;   in Loop: Header=BB16_26 Depth=2
	ld	de, (ix - 91)
	push	de
	pop	hl
	add	hl, hl
	add	hl, de
	add	hl, hl
	add	hl, de
	ex	de, hl
	ld	hl, _models+15
	push	hl
	pop	iy
	add	iy, de
	ld	(ix - 73), iy
	ld	hl, (iy + 6)
	ld	(ix - 76), hl
	ld	a, l
	add	a, a
	add	a, a
	ld	iy, (_vbuf)
	ld	de, (ix - 79)
	add	iy, de
	ld	de, (ix - 70)
	add	iy, de
	ld	(ix - 79), iy
	.local	.LBB16_44
.LBB16_44:                              ;   Parent Loop BB16_1 Depth=1
                                        ;     Parent Loop BB16_26 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	add	iy, bc
	push	bc
	pop	hl
	ld	de, 4800
	or	a, a
	sbc	hl, de
	jr	z, .LBB16_46
; %bb.45:                               ;   in Loop: Header=BB16_44 Depth=3
	ld	(iy), a
	lea	hl, iy + 1
	ex	de, hl
	lea	hl, iy + 0
	push	bc
	pop	iy
	ld	bc, 152
	ldir
	lea	hl, iy + 0
	ld	de, 320
	add	hl, de
	push	hl
	pop	bc
	ld	iy, (ix - 79)
	jr	.LBB16_44
	.local	.LBB16_46
.LBB16_46:                              ; %rect.exit15
                                        ;   in Loop: Header=BB16_26 Depth=2
	ld	hl, (ix - 73)
	ld	hl, (hl)
	ld	(ix - 79), hl
	push	hl
	ld	hl, 1
	push	hl
	call	_textw
	ex	de, hl
	pop	hl
	pop	hl
	ld	hl, 153
	or	a, a
	sbc	hl, de
	ld	bc, 2
	call	__idivs
	ld	de, (ix - 70)
	add	hl, de
	ld	de, (ix - 79)
	push	de
	ld	de, (ix - 67)
	push	de
	push	hl
	ld	hl, (ix - 76)
	push	hl
	ld	hl, 1
	push	hl
	call	_text
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	ld	de, 15
	ld	hl, (ix - 67)
	add	hl, de
	ld	(ix - 67), hl
	ld	iy, (ix - 73)
	ld	iy, (iy + 3)
	ld	bc, (ix - 70)
	push	bc
	pop	hl
	ld	de, 3
	add	hl, de
	ld	(ix - 100), hl
	set	4, c
	ld	(ix - 70), bc
	.local	.LBB16_47
.LBB16_47:                              ;   Parent Loop BB16_1 Depth=1
                                        ;     Parent Loop BB16_26 Depth=2
                                        ; =>    This Loop Header: Depth=3
                                        ;         Child Loop BB16_54 Depth 4
                                        ;           Child Loop BB16_56 Depth 5
	ld	a, (iy)
	or	a, a
	jp	z, .LBB16_69
; %bb.48:                               ;   in Loop: Header=BB16_47 Depth=3
	ld	(ix - 73), a                    ; 1-byte Folded Spill
	ld	hl, 10
	push	hl
	push	iy
	ld	(ix - 88), iy
	call	_strchr
	ld	de, (ix - 88)
	push	hl
	pop	bc
	pop	hl
	pop	hl
	sbc	hl, hl
	adc	hl, bc
	ld	(ix - 94), bc
	jr	z, .LBB16_50
; %bb.49:                               ;   in Loop: Header=BB16_47 Depth=3
	push	bc
	pop	hl
	or	a, a
	sbc	hl, de
	ld	(ix - 97), hl
	jr	.LBB16_51
	.local	.LBB16_50
.LBB16_50:                              ;   in Loop: Header=BB16_47 Depth=3
	push	de
	call	_strlen
	ld	(ix - 97), hl
	pop	hl
	.local	.LBB16_51
.LBB16_51:                              ;   in Loop: Header=BB16_47 Depth=3
	ld	de, 0
	ld	a, (ix - 73)                    ; 1-byte Folded Reload
	cp	a, 62
	ld	hl, _.str.2
	jr	z, .LBB16_53
; %bb.52:                               ;   in Loop: Header=BB16_47 Depth=3
	ld	hl, _.str.3
	.local	.LBB16_53
.LBB16_53:                              ;   in Loop: Header=BB16_47 Depth=3
	push	hl
	ld	hl, (ix - 67)
	push	hl
	ld	hl, (ix - 100)
	push	hl
	ld	hl, 7
	push	hl
	push	de
	call	_text
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	ld	iy, (ix - 88)
	lea	hl, iy + 1
	ld	(ix - 76), hl
	ld	bc, (ix - 97)
	dec	bc
	.local	.LBB16_54
.LBB16_54:                              ;   Parent Loop BB16_1 Depth=1
                                        ;     Parent Loop BB16_26 Depth=2
                                        ;       Parent Loop BB16_47 Depth=3
                                        ; =>      This Loop Header: Depth=4
                                        ;           Child Loop BB16_56 Depth 5
	ld	de, (ix - 94)
	sbc	hl, hl
	adc	hl, bc
	jp	z, .LBB16_66
; %bb.55:                               ; %.preheader.preheader
                                        ;   in Loop: Header=BB16_54 Depth=4
	ld	(ix - 82), bc
	ld	bc, 0
	push	bc
	pop	hl
	ex	de, hl
	ld	hl, 1
	ld	(ix - 73), hl
	.local	.LBB16_56
.LBB16_56:                              ; %.preheader
                                        ;   Parent Loop BB16_1 Depth=1
                                        ;     Parent Loop BB16_26 Depth=2
                                        ;       Parent Loop BB16_47 Depth=3
                                        ;         Parent Loop BB16_54 Depth=4
                                        ; =>        This Inner Loop Header: Depth=5
	ld	hl, (ix - 82)
	ld	bc, (ix - 73)
	or	a, a
	sbc	hl, bc
	ld	(ix - 79), de
	jr	c, .LBB16_63
; %bb.57:                               ;   in Loop: Header=BB16_56 Depth=5
	ld	hl, (ix - 82)
	ld	bc, (ix - 73)
	or	a, a
	sbc	hl, bc
	jr	z, .LBB16_59
; %bb.58:                               ;   in Loop: Header=BB16_56 Depth=5
	ld	hl, (ix - 76)
	ld	bc, (ix - 73)
	add	hl, bc
	ld	a, (hl)
	cp	a, 32
	jr	nz, .LBB16_61
	.local	.LBB16_59
.LBB16_59:                              ;   in Loop: Header=BB16_56 Depth=5
	ld	hl, (ix - 73)
	push	hl
	ld	hl, (ix - 76)
	push	hl
	ld	hl, (ix - 85)
	push	hl
	call	_memcpy
	ld	bc, 0
	pop	hl
	pop	hl
	pop	hl
	ld	hl, (ix - 85)
	ld	de, (ix - 73)
	add	hl, de
	ld	(hl), b
	ld	hl, (ix - 79)
	add	hl, bc
	or	a, a
	sbc	hl, bc
	ex	de, hl
	jr	z, .LBB16_62
; %bb.60:                               ;   in Loop: Header=BB16_56 Depth=5
	ld	hl, (ix - 85)
	push	hl
	push	bc
	call	_textw
	pop	de
	pop	de
	ld	de, 136
	or	a, a
	sbc	hl, de
	ld	de, (ix - 79)
	call	pe, __setflag
	ld	hl, (ix - 73)
	jp	p, .LBB16_63
	jr	.LBB16_62
	.local	.LBB16_61
.LBB16_61:                              ;   in Loop: Header=BB16_56 Depth=5
	ex	de, hl
	.local	.LBB16_62
.LBB16_62:                              ;   in Loop: Header=BB16_56 Depth=5
	ld	de, (ix - 73)
	inc	de
	ld	(ix - 73), de
	ex	de, hl
	jr	.LBB16_56
	.local	.LBB16_63
.LBB16_63:                              ;   in Loop: Header=BB16_54 Depth=4
	push	de
	ld	hl, (ix - 76)
	push	hl
	ld	hl, (ix - 85)
	push	hl
	call	_memcpy
	pop	hl
	pop	hl
	pop	hl
	ld	bc, (ix - 85)
	push	bc
	pop	hl
	ld	de, (ix - 79)
	add	hl, de
	ld	(hl), 0
	push	bc
	ld	hl, (ix - 67)
	push	hl
	ld	hl, (ix - 70)
	push	hl
	ld	hl, 7
	push	hl
	or	a, a
	sbc	hl, hl
	push	hl
	call	_text
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	ld	de, 12
	ld	hl, (ix - 67)
	add	hl, de
	ld	(ix - 67), hl
	ld	de, (ix - 79)
	push	de
	pop	hl
	ld	bc, (ix - 82)
	or	a, a
	sbc	hl, bc
	jr	nc, .LBB16_65
; %bb.64:                               ;   in Loop: Header=BB16_54 Depth=4
	inc	de
	.local	.LBB16_65
.LBB16_65:                              ;   in Loop: Header=BB16_54 Depth=4
	ld	iy, (ix - 88)
	ld	hl, (ix - 76)
	add	hl, de
	ld	(ix - 76), hl
	push	bc
	pop	hl
	or	a, a
	sbc	hl, de
	push	hl
	pop	bc
	jp	.LBB16_54
	.local	.LBB16_66
.LBB16_66:                              ;   in Loop: Header=BB16_47 Depth=3
	sbc	hl, hl
	adc	hl, de
	ld	de, 1
	jr	nz, .LBB16_68
; %bb.67:                               ;   in Loop: Header=BB16_47 Depth=3
	ld	de, 0
	.local	.LBB16_68
.LBB16_68:                              ;   in Loop: Header=BB16_47 Depth=3
	ld	bc, (ix - 97)
	add	iy, bc
	add	iy, de
	jp	.LBB16_47
	.local	.LBB16_69
.LBB16_69:                              ;   in Loop: Header=BB16_26 Depth=2
	ld	hl, (ix - 91)
	inc	hl
	ld	bc, 0
	push	bc
	pop	iy
	jp	.LBB16_26
	.local	.LBB16_70
.LBB16_70:                              ;   in Loop: Header=BB16_1 Depth=1
	ld	hl, (_vbuf)
	ld	de, 72000
	add	hl, de
	lea	bc, iy + 0
	push	bc
	pop	de
	ld	(ix - 70), hl
	.local	.LBB16_71
.LBB16_71:                              ;   Parent Loop BB16_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	push	hl
	pop	iy
	add	iy, de
	ld	(ix - 67), de
	ex	de, hl
	ld	de, 4800
	or	a, a
	sbc	hl, de
	jr	z, .LBB16_73
; %bb.72:                               ;   in Loop: Header=BB16_71 Depth=2
	ld	(iy), 52
	call	_OUTLINED_FUNCTION_0
	ld	hl, (ix - 67)
	ld	de, 320
	add	hl, de
	ex	de, hl
	ld	hl, (ix - 70)
	jr	.LBB16_71
	.local	.LBB16_73
.LBB16_73:                              ; %rect.exit16
                                        ;   in Loop: Header=BB16_1 Depth=1
	ld	hl, _.str.6
	push	hl
	ld	hl, 226
	push	hl
	ld	hl, 6
	push	hl
	ld	hl, 13
	push	hl
	push	bc
	call	_text
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	ld	hl, _.str.4
	push	hl
	or	a, a
	sbc	hl, hl
	push	hl
	call	_textw
	ex	de, hl
	pop	hl
	pop	hl
	ld	hl, 64
	or	a, a
	sbc	hl, de
	ld	bc, 2
	call	__idivs
	ld	de, 256
	add	hl, de
	ld	de, _.str.4
	push	de
	ld	de, 226
	push	de
	push	hl
	ld	hl, 13
	push	hl
	or	a, a
	sbc	hl, hl
	push	hl
	call	_text
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	pop	hl
	call	_plat_flip
	call	_plat_key
	cp	a, 15
	jr	z, .LBB16_76
; %bb.74:                               ; %rect.exit16
                                        ;   in Loop: Header=BB16_1 Depth=1
	ld	l, -49
	add	a, l
	ld	b, a
	cp	a, 7
	jp	nc, .LBB16_1
; %bb.75:                               ; %rect.exit16
                                        ;   in Loop: Header=BB16_1 Depth=1
	ld	a, 1
	call	__bshl
	and	a, 81
	jp	z, .LBB16_1
	.local	.LBB16_76
.LBB16_76:
	call	_plat_exit
	or	a, a
	sbc	hl, hl
	ld	sp, ix
	pop	ix
	ret
	.local	.Lfunc_end16
.Lfunc_end16:
	.size	_main, .Lfunc_end16-_main
                                        ; -- End function
	.section	.text._OUTLINED_FUNCTION_0,"ax",@progbits
	.type	_OUTLINED_FUNCTION_0,@function  ; -- Begin function OUTLINED_FUNCTION_0
_OUTLINED_FUNCTION_0:                   ; @OUTLINED_FUNCTION_0
; %bb.0:
	lea	hl, iy + 1
	ex	de, hl
	lea	hl, iy + 0
	ld	bc, 319
	ldir
	ld	bc, 0
	ret
	.local	.Lfunc_end17
.Lfunc_end17:
	.size	_OUTLINED_FUNCTION_0, .Lfunc_end17-_OUTLINED_FUNCTION_0
                                        ; -- End function
	.section	.text._OUTLINED_FUNCTION_1,"ax",@progbits
	.type	_OUTLINED_FUNCTION_1,@function  ; -- Begin function OUTLINED_FUNCTION_1
_OUTLINED_FUNCTION_1:                   ; @OUTLINED_FUNCTION_1
; %bb.0:
	ldir
	ld	hl, (_oldctl)
	ld	a, l
	and	a, 241
	ld	l, a
	ld	de, 6
	add	hl, de
	ld	(-1900520), hl
	ret
	.local	.Lfunc_end18
.Lfunc_end18:
	.size	_OUTLINED_FUNCTION_1, .Lfunc_end18-_OUTLINED_FUNCTION_1
                                        ; -- End function
	.section	.text._OUTLINED_FUNCTION_2,"ax",@progbits
	.type	_OUTLINED_FUNCTION_2,@function  ; -- Begin function OUTLINED_FUNCTION_2
_OUTLINED_FUNCTION_2:                   ; @OUTLINED_FUNCTION_2
; %bb.0:
	ldir
	ld	bc, 0
	ld	hl, (ix - 67)
	ld	de, 320
	add	hl, de
	ex	de, hl
	ld	iy, (ix - 70)
	ret
	.local	.Lfunc_end19
.Lfunc_end19:
	.size	_OUTLINED_FUNCTION_2, .Lfunc_end19-_OUTLINED_FUNCTION_2
                                        ; -- End function
	.section	.bss._oldctl,"aw",@nobits
	.balign	1
	.local	_oldctl
_oldctl:
	.zero	3

	.section	.bss._palette,"aw",@nobits
	.balign	1
	.local	_palette
_palette:
	.zero	512

	.section	.bss._flipped,"aw",@nobits
	.balign	1
	.local	_flipped
_flipped:
	.zero	1

	.section	.bss._qw,"aw",@nobits
	.balign	1
	.local	_qw
_qw:
	.zero	1

	.section	.bss._qr,"aw",@nobits
	.balign	1
	.local	_qr
_qr:
	.zero	1

	.section	.bss._queue,"aw",@nobits
	.balign	1
	.local	_queue
_queue:
	.zero	16

	.section	.rodata._pairs,"a",@progbits
	.balign	1
	.local	_pairs
_pairs:
	.ascii	"\026\\\252"
	.zero	3,255
	.ascii	"\000zt"
	.zero	3,255
	.ascii	"\276T\020"
	.zero	3,255
	.ascii	"\252&\\"
	.zero	3,255
	.ascii	".v2"
	.zero	3,255
	.ascii	"b>\250"
	.zero	3,255
	.ascii	"\354\360\366"
	.ascii	"\026\036."
	.zero	3,255
	.ascii	"\026\036."
	.ascii	"\354\360\366"
	.ascii	"Vbx"
	.zero	3,255
	.ascii	"Vbx"
	.ascii	"\377\354\226"
	.ascii	"\026\036."
	.ascii	"\330\344\364"
	.ascii	"\n\030<"
	.ascii	"\330\344\364"
	.ascii	"BRp"
	.ascii	"\036(<"
	.zero	3,255
	.zero	3,255
	.ascii	"\310\024\036"
	.ascii	"\354\360\366"
	.ascii	"\276\310\330"

	.section	.data._vbuf,"aw",@progbits
	.balign	1
	.globl	_vbuf
_vbuf:
	d24	13970432

	.section	.rodata._extra_cp,"a",@progbits
	.balign	1
	.globl	_extra_cp
_extra_cp:
	dw	228                             ; 0xe4
	dw	246                             ; 0xf6
	dw	252                             ; 0xfc
	dw	8211                            ; 0x2013
	dw	8594                            ; 0x2192

	.section	.rodata._extra_n,"a",@progbits
	.balign	1
	.globl	_extra_n
_extra_n:
	db	5                               ; 0x5

	.section	.rodata._f0w,"a",@progbits
	.balign	1
	.local	_f0w
_f0w:
	.ascii	"\003\004\006\007\007\013\b\004\004\004\006\b\003\005\003\004\007\005\007\007\b\007\007\007\007\007\003\004\b\b\b\006\013\b\b\b\b\007\007\t\t\003\007\b\006\n\t\t\007\t\007\007\b\t\b\f\b\b\007\004\004\004\005\005\004\007\007\007\007\007\004\007\007\003\003\006\003\n\007\007\007\007\004\006\004\007\007\n\006\007\006\005\004\005\b\007\007\007\006\013"

	.section	.rodata._f0o,"a",@progbits
	.balign	1
	.local	_f0o
_f0o:
	dw	0                               ; 0x0
	dw	14                              ; 0xe
	dw	28                              ; 0x1c
	dw	56                              ; 0x38
	dw	84                              ; 0x54
	dw	112                             ; 0x70
	dw	154                             ; 0x9a
	dw	182                             ; 0xb6
	dw	196                             ; 0xc4
	dw	210                             ; 0xd2
	dw	224                             ; 0xe0
	dw	252                             ; 0xfc
	dw	280                             ; 0x118
	dw	294                             ; 0x126
	dw	322                             ; 0x142
	dw	336                             ; 0x150
	dw	350                             ; 0x15e
	dw	378                             ; 0x17a
	dw	406                             ; 0x196
	dw	434                             ; 0x1b2
	dw	462                             ; 0x1ce
	dw	490                             ; 0x1ea
	dw	518                             ; 0x206
	dw	546                             ; 0x222
	dw	574                             ; 0x23e
	dw	602                             ; 0x25a
	dw	630                             ; 0x276
	dw	644                             ; 0x284
	dw	658                             ; 0x292
	dw	686                             ; 0x2ae
	dw	714                             ; 0x2ca
	dw	742                             ; 0x2e6
	dw	770                             ; 0x302
	dw	812                             ; 0x32c
	dw	840                             ; 0x348
	dw	868                             ; 0x364
	dw	896                             ; 0x380
	dw	924                             ; 0x39c
	dw	952                             ; 0x3b8
	dw	980                             ; 0x3d4
	dw	1022                            ; 0x3fe
	dw	1064                            ; 0x428
	dw	1078                            ; 0x436
	dw	1106                            ; 0x452
	dw	1134                            ; 0x46e
	dw	1162                            ; 0x48a
	dw	1204                            ; 0x4b4
	dw	1246                            ; 0x4de
	dw	1288                            ; 0x508
	dw	1316                            ; 0x524
	dw	1358                            ; 0x54e
	dw	1386                            ; 0x56a
	dw	1414                            ; 0x586
	dw	1442                            ; 0x5a2
	dw	1484                            ; 0x5cc
	dw	1512                            ; 0x5e8
	dw	1554                            ; 0x612
	dw	1582                            ; 0x62e
	dw	1610                            ; 0x64a
	dw	1638                            ; 0x666
	dw	1652                            ; 0x674
	dw	1666                            ; 0x682
	dw	1680                            ; 0x690
	dw	1708                            ; 0x6ac
	dw	1736                            ; 0x6c8
	dw	1750                            ; 0x6d6
	dw	1778                            ; 0x6f2
	dw	1806                            ; 0x70e
	dw	1834                            ; 0x72a
	dw	1862                            ; 0x746
	dw	1890                            ; 0x762
	dw	1904                            ; 0x770
	dw	1932                            ; 0x78c
	dw	1960                            ; 0x7a8
	dw	1974                            ; 0x7b6
	dw	1988                            ; 0x7c4
	dw	2016                            ; 0x7e0
	dw	2030                            ; 0x7ee
	dw	2072                            ; 0x818
	dw	2100                            ; 0x834
	dw	2128                            ; 0x850
	dw	2156                            ; 0x86c
	dw	2184                            ; 0x888
	dw	2198                            ; 0x896
	dw	2226                            ; 0x8b2
	dw	2240                            ; 0x8c0
	dw	2268                            ; 0x8dc
	dw	2296                            ; 0x8f8
	dw	2338                            ; 0x922
	dw	2366                            ; 0x93e
	dw	2394                            ; 0x95a
	dw	2422                            ; 0x976
	dw	2450                            ; 0x992
	dw	2464                            ; 0x9a0
	dw	2492                            ; 0x9bc
	dw	2520                            ; 0x9d8
	dw	2548                            ; 0x9f4
	dw	2576                            ; 0xa10
	dw	2604                            ; 0xa2c
	dw	2632                            ; 0xa48

	.section	.rodata._f1w,"a",@progbits
	.balign	1
	.local	_f1w
_f1w:
	.ascii	"\003\004\007\b\b\f\b\004\005\005\007\b\004\006\004\005\b\005\b\b\b\b\b\007\b\b\004\004\b\b\b\007\f\t\b\t\t\007\007\t\t\003\007\t\007\013\t\t\b\t\b\b\b\t\t\f\t\t\b\005\005\005\006\006\004\007\b\007\b\007\005\b\007\003\003\007\003\013\007\007\b\b\005\007\004\007\007\n\007\007\007\006\004\006\b\007\007\007\006\013"

	.section	.rodata._f1o,"a",@progbits
	.balign	1
	.local	_f1o
_f1o:
	dw	0                               ; 0x0
	dw	15                              ; 0xf
	dw	30                              ; 0x1e
	dw	60                              ; 0x3c
	dw	90                              ; 0x5a
	dw	120                             ; 0x78
	dw	165                             ; 0xa5
	dw	195                             ; 0xc3
	dw	210                             ; 0xd2
	dw	240                             ; 0xf0
	dw	270                             ; 0x10e
	dw	300                             ; 0x12c
	dw	330                             ; 0x14a
	dw	345                             ; 0x159
	dw	375                             ; 0x177
	dw	390                             ; 0x186
	dw	420                             ; 0x1a4
	dw	450                             ; 0x1c2
	dw	480                             ; 0x1e0
	dw	510                             ; 0x1fe
	dw	540                             ; 0x21c
	dw	570                             ; 0x23a
	dw	600                             ; 0x258
	dw	630                             ; 0x276
	dw	660                             ; 0x294
	dw	690                             ; 0x2b2
	dw	720                             ; 0x2d0
	dw	735                             ; 0x2df
	dw	750                             ; 0x2ee
	dw	780                             ; 0x30c
	dw	810                             ; 0x32a
	dw	840                             ; 0x348
	dw	870                             ; 0x366
	dw	915                             ; 0x393
	dw	960                             ; 0x3c0
	dw	990                             ; 0x3de
	dw	1035                            ; 0x40b
	dw	1080                            ; 0x438
	dw	1110                            ; 0x456
	dw	1140                            ; 0x474
	dw	1185                            ; 0x4a1
	dw	1230                            ; 0x4ce
	dw	1245                            ; 0x4dd
	dw	1275                            ; 0x4fb
	dw	1320                            ; 0x528
	dw	1350                            ; 0x546
	dw	1395                            ; 0x573
	dw	1440                            ; 0x5a0
	dw	1485                            ; 0x5cd
	dw	1515                            ; 0x5eb
	dw	1560                            ; 0x618
	dw	1590                            ; 0x636
	dw	1620                            ; 0x654
	dw	1650                            ; 0x672
	dw	1695                            ; 0x69f
	dw	1740                            ; 0x6cc
	dw	1785                            ; 0x6f9
	dw	1830                            ; 0x726
	dw	1875                            ; 0x753
	dw	1905                            ; 0x771
	dw	1935                            ; 0x78f
	dw	1965                            ; 0x7ad
	dw	1995                            ; 0x7cb
	dw	2025                            ; 0x7e9
	dw	2055                            ; 0x807
	dw	2070                            ; 0x816
	dw	2100                            ; 0x834
	dw	2130                            ; 0x852
	dw	2160                            ; 0x870
	dw	2190                            ; 0x88e
	dw	2220                            ; 0x8ac
	dw	2250                            ; 0x8ca
	dw	2280                            ; 0x8e8
	dw	2310                            ; 0x906
	dw	2325                            ; 0x915
	dw	2340                            ; 0x924
	dw	2370                            ; 0x942
	dw	2385                            ; 0x951
	dw	2430                            ; 0x97e
	dw	2460                            ; 0x99c
	dw	2490                            ; 0x9ba
	dw	2520                            ; 0x9d8
	dw	2550                            ; 0x9f6
	dw	2580                            ; 0xa14
	dw	2610                            ; 0xa32
	dw	2625                            ; 0xa41
	dw	2655                            ; 0xa5f
	dw	2685                            ; 0xa7d
	dw	2730                            ; 0xaaa
	dw	2760                            ; 0xac8
	dw	2790                            ; 0xae6
	dw	2820                            ; 0xb04
	dw	2850                            ; 0xb22
	dw	2865                            ; 0xb31
	dw	2895                            ; 0xb4f
	dw	2925                            ; 0xb6d
	dw	2955                            ; 0xb8b
	dw	2985                            ; 0xba9
	dw	3015                            ; 0xbc7
	dw	3045                            ; 0xbe5

	.section	.rodata._f1d,"a",@progbits
	.balign	1
	.local	_f1d
_f1d:
	.asciz	"\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000<<<<<<\000((\000\000\000\000\000\000\000\000\000=\320)\320)\320\030\220\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\n(\0168\177\376m\271\034pm\264\277\374(\2404\340\000\000\000\000\000\000\000\000\000\000\001@\033\344>\274yX>\200\037\364\002\275um~\274\033\344\001@\000\000\000\000\000\000\000\000\000\000\000\000\000\037@\320*\202\200:\207\000\037M\000\000(\000\000q\370\000\322\234\002\202\234\007\001\370\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\013\220.\340,\240\036\320\037\205{\335\264\375~\374\037\356\000\000\000\000\000\000\000\000\000<((\030\000\000\000\000\000\000\000\000\000\000\000\000\000\000\013\000\036\000-\000,\000<\000<\000<\000,\000-\000\036\000\013\000\000\000\000\000\000\000\000\000\264\0008\000,\000-\000\035\000\036\000\035\000-\000,\0008\000t\000\000\000\000\000\000\000\000\000\007\000;\240\037\200;\240\007\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\001@\002\300\002\300?\374\027\324\002\300\002\200\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000(84p\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\025@\177\200\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000((\000\000\000\000\000\000\000\000\000\007@\013\000\013\000\016\000\035\000,\000(\0008\000t\000\260\000P\000\000\000\000\000\000\000\000\000\013\340.\270x-x\035\264\036x\035x-.\270\013\340\000\000\000\000\000\000\000\000\000\000\000\000\037@\177@W@\007@\007@\007@\007@\007@\007@\000\000\000\000\000\000\000\000\000\000\000\000\033\340>\270t8\000x\000\364\007\320\037@~\244\177\374\000\000\000\000\000\000\000\000\000\000\000\000\033\340>\270$8\001\264\003\340\000|d=~\274\033\344\000\000\000\000\000\000\000\000\000\000\000\000\001\370\002\370\007\270\017x-xxx\177\376j\271\000x\000\000\000\000\000\000\000\000\000\000\000\000/\370.\2448\000:\340.\270\000<$<>\270\033\340\000\000\000\000\000\000\000\000\000\000\000\000\013\340.\270x\030z\344~\274x-x-.\270\013\340\000\000\000\000\000\000\000\000\000\000\000\000\277\370j\270\000\360\001\340\002\300\007\200\013@\036\000-\000\000\000\000\000\000\000\000\000\000\000\000\000\033\340>\2708<.\264\037\340}|x-~\274\033\344\000\000\000\000\000\000\000\000\000\000\000\000\033\340>\270x<x<~\275\037\254d<>\264\033\320\000\000\000\000\000\000\000\000\000\000\000\000((\000\000((\000\000\000\000\000\000\000\000\000,,\000\000\000<8t`\000\000\000\000\000\000\000\000\000\000\000\030\001\274\033\344>\000/\220\002\374\000\030\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\032\250?\374\000\000?\374\032\250\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000$\000>@\013\364\000}\006\370/\220(\000\000\000\000\000\000\000\000\000\000\000\000\000/\220z\360d\260\001\340\007\200\013\000\005\000\n\000\013\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\025\000\006\377\320\036A\2708\276\235u\353\216v\202\216r\202\216u\333\3358\275\370\036@@\007\377\300\000U\000\000\000\000\000\000\000\000\000\000\003\340\000\007\364\000\013\270\000\017<\000\036-\000.n\000?\377\000x\017@\264\013\200\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\177\344z\274x<yx\177\364xmx-z\275\177\364\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\006\370\000/\276\000<\017@x\001\000t\000\000x\000\000<\017@/\276\000\007\370\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\177\344\000~\275\000x\036\000x\017\000x\013\000x\017\000x\036\000~\275\000\177\344\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\177\370z\244x\000z\244\177\364x\000x\000z\244\177\370\000\000\000\000\000\000\000\000\000\000\000\000\177\370z\244x\000x\000\177\364z\240x\000x\000x\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\006\370\000/\276\000<\013@x\000\000t\177@x\033@<\013@/\256\000\006\370\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000x\013@x\013@x\013@z\257@\177\377@x\013@x\013@x\013@x\013@\000\000\000\000\000\000\000\000\000\000\000\000xxxxxxxxx\000\000\000\000\000\000\000\000\000\000\264\000\264\000\264\000\264\000\264P\264\264\264~\360/\220\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000x\036\000x|\000x\364\000z\320\000\177\320\000~\360\000xx\000x-\000x\037\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000x\000x\000x\000x\000x\000x\000x\000z\244\177\364\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000~\002\364\177\003\364{G\264{\213\264z\317ty\336tx\375tx\274txxt\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000}\013@~\013@\177K@{\313@y\353@x\273@x\177@x/@x\017@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\006\370\000/\276\000<\013@x\007\200t\007\200x\007\200<\013@/\276\000\006\370\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\177\344z\274x-x-z\274\177\344x\000x\000x\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\006\370\000/\276\000<\013@x\007\200t\007\200xW\200<{@/\276\000\006\376\000\000\006@\000\000\000\000\000\000\000\000\000\000\000\000\177\344z\274x-x-z\274\177\364x\264xxx-\000\000\000\000\000\000\000\000\000\000\000\000\033\344>\274x\030>@\037\364\001\275t-~\274\033\344\000\000\000\000\000\000\000\000\000\000\000\000\277\376k\351\003\300\003\300\003\300\003\300\003\300\003\300\003\300\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000x\013\000x\013\000x\013\000x\013\000x\013\000x\017\000<\037\000/\276\000\013\364\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\264\013\200x\013@<\017\000-\036\000\036-\000\017<\000\013\270\000\007\364\000\003\360\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\264=\017x>\036<~\036<\273--\267|\036\347\270\016\323\270\013\302\364\013\201\360\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000|\017\000.-\000\017x\000\007\360\000\002\340\000\007\364\000\017|\000-.\000x\017@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\270\017@=\036\000\036<\000\013\270\000\007\360\000\002\320\000\002\320\000\002\320\000\002\320\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\177\375j\274\000\264\001\340\003\300\013@\036\000>\251\177\375\000\000\000\000\000\000\000\000\000\000\025\000?\0008\0008\0008\0008\0008\0008\0008\0008\000?\000\025\000\000\000\000\000\000\000\000\000\260\000\260\000t\0008\000,\000\035\000\016\000\016\000\013\000\007@\002@\000\000\000\000\000\000U\000~\000\036\000\036\000\036\000\036\000\036\000\036\000\036\000\036\000~\000U\000\000\000\000\000\000\000\000\000\005\000\037\000+\200u\300`\220\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\377\340UP\000\000\000\000\000(\035\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\033\320y\360\001\264/\364\264\264\271\364.\264\000\000\000\000\000\000\000\000\000\000\000\000x\000x\000z\340~\270x<x,x<~\270z\340\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\033\320>\264x$\264\000x$>\264\033\340\000\000\000\000\000\000\000\000\000\000\000\000\000<\000<\037|~\274x|\264<x|~\274\037|\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\033\320>\264xx\277\370t\000>\264\033\240\000\000\000\000\000\000\000\000\000\000\005@\037\200-\000\377@}@,\000,\000,\000,\000,\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\037|>\274x|\264<x|}\274\037\274\024x/\364\001@\000\000\000\000\000\000x\000x\000z\340~\370xxx8x8x8x8\000\000\000\000\000\000\000\000$t\000xxxxxxx\000\000\000\000\000$t\000xxxxxxxx\364@\000\000\000\000\000\000x\000x\000x\264z\340{\200\177\200z\320y\360x\270\000\000\000\000\000\000\000\000\000xxxxxxxxx\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000z\327\320~\376\360x\264\264xt\264xt\264xt\264xt\264\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000z\340~\370xxx8x8x8x8\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\033\320>\264xx\264<xx>\264\033\320\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000z\340~\270x<x,x<~\270z\340x\000x\000\024\000\000\000\000\000\000\000\000\000\000\000\037|~\274x|\264<x|~\274\037|\000<\000<\000\024\000\000\000\000\000\000\000\000\000\000{\200~@x\000x\000x\000x\000x\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000/\220y\360y\000/\340\021\364y\360/\320\000\000\000\000\000\000\000\000\000$8\377}888>\037\000\000\000\000\000\000\000\000\000\000\000\000\000x8x8x8x8xx>\270\037x\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\264<xx8\264,\340\036\340\017\320\013\200\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\264\360\360t\365\340y\371\320:\252\300.\236\200\037_\200\017\017@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000x\264-\340\037\320\017\200\036\320<\360\264\264\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\264<xx<\264-\340\036\320\017\300\013\200\013@>\000\024\000\000\000\000\000\000\000\000\000\000\000\177\360\026\360\002\320\013@\036\000>P\177\364\000\000\000\000\000\000\000\000\000\000\001@\007\300\013@\016\000\016\000m\000y\000\036\000\016\000\013@\007\300\001@\000\000\024,,,,,,,,,,,,,,\000\000\000\000P\000|\000\035\000\036\000\016\000\013\200\007\200\016\000\036\000\035\000}\000P\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\036\b:\354$\270\000\000\000\000\000\000\000\000\000\000\000\000\000\000\030\220(\320\000\000\033\320y\360\001\264/\364\264\264\271\364.\264\000\000\000\000\000\000\000\000\000\000\030\220\034\240\000\000\033\320>\264xx\264<xx>\264\033\320\000\000\000\000\000\000\000\000\000\000\030P\035\240\000\000x8x8x8x8xx>\270\037x\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000UP\377\360\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000(\000\000.\000\000\013\200\025V\340/\377\360\000\002\320\000\013@\000-\000\000\024\000\000\000\000\000\000"

	.section	.rodata._f2w,"a",@progbits
	.balign	1
	.local	_f2w
_f2w:
	.ascii	"\004\005\b\n\n\017\n\005\006\006\b\n\005\007\005\006\n\006\t\n\n\n\n\t\n\n\005\005\n\n\n\b\017\013\n\013\013\t\t\013\013\004\t\013\b\016\013\f\n\f\n\n\n\013\013\020\013\013\n\006\006\006\007\007\005\t\t\t\t\t\006\t\t\004\004\t\004\016\t\t\t\t\006\b\006\t\t\r\t\t\t\007\006\007\n\t\t\t\b\016"

	.section	.rodata._f2o,"a",@progbits
	.balign	1
	.local	_f2o
_f2o:
	dw	0                               ; 0x0
	dw	18                              ; 0x12
	dw	54                              ; 0x36
	dw	90                              ; 0x5a
	dw	144                             ; 0x90
	dw	198                             ; 0xc6
	dw	270                             ; 0x10e
	dw	324                             ; 0x144
	dw	360                             ; 0x168
	dw	396                             ; 0x18c
	dw	432                             ; 0x1b0
	dw	468                             ; 0x1d4
	dw	522                             ; 0x20a
	dw	558                             ; 0x22e
	dw	594                             ; 0x252
	dw	630                             ; 0x276
	dw	666                             ; 0x29a
	dw	720                             ; 0x2d0
	dw	756                             ; 0x2f4
	dw	810                             ; 0x32a
	dw	864                             ; 0x360
	dw	918                             ; 0x396
	dw	972                             ; 0x3cc
	dw	1026                            ; 0x402
	dw	1080                            ; 0x438
	dw	1134                            ; 0x46e
	dw	1188                            ; 0x4a4
	dw	1224                            ; 0x4c8
	dw	1260                            ; 0x4ec
	dw	1314                            ; 0x522
	dw	1368                            ; 0x558
	dw	1422                            ; 0x58e
	dw	1458                            ; 0x5b2
	dw	1530                            ; 0x5fa
	dw	1584                            ; 0x630
	dw	1638                            ; 0x666
	dw	1692                            ; 0x69c
	dw	1746                            ; 0x6d2
	dw	1800                            ; 0x708
	dw	1854                            ; 0x73e
	dw	1908                            ; 0x774
	dw	1962                            ; 0x7aa
	dw	1980                            ; 0x7bc
	dw	2034                            ; 0x7f2
	dw	2088                            ; 0x828
	dw	2124                            ; 0x84c
	dw	2196                            ; 0x894
	dw	2250                            ; 0x8ca
	dw	2304                            ; 0x900
	dw	2358                            ; 0x936
	dw	2412                            ; 0x96c
	dw	2466                            ; 0x9a2
	dw	2520                            ; 0x9d8
	dw	2574                            ; 0xa0e
	dw	2628                            ; 0xa44
	dw	2682                            ; 0xa7a
	dw	2754                            ; 0xac2
	dw	2808                            ; 0xaf8
	dw	2862                            ; 0xb2e
	dw	2916                            ; 0xb64
	dw	2952                            ; 0xb88
	dw	2988                            ; 0xbac
	dw	3024                            ; 0xbd0
	dw	3060                            ; 0xbf4
	dw	3096                            ; 0xc18
	dw	3132                            ; 0xc3c
	dw	3186                            ; 0xc72
	dw	3240                            ; 0xca8
	dw	3294                            ; 0xcde
	dw	3348                            ; 0xd14
	dw	3402                            ; 0xd4a
	dw	3438                            ; 0xd6e
	dw	3492                            ; 0xda4
	dw	3546                            ; 0xdda
	dw	3564                            ; 0xdec
	dw	3582                            ; 0xdfe
	dw	3636                            ; 0xe34
	dw	3654                            ; 0xe46
	dw	3726                            ; 0xe8e
	dw	3780                            ; 0xec4
	dw	3834                            ; 0xefa
	dw	3888                            ; 0xf30
	dw	3942                            ; 0xf66
	dw	3978                            ; 0xf8a
	dw	4014                            ; 0xfae
	dw	4050                            ; 0xfd2
	dw	4104                            ; 0x1008
	dw	4158                            ; 0x103e
	dw	4230                            ; 0x1086
	dw	4284                            ; 0x10bc
	dw	4338                            ; 0x10f2
	dw	4392                            ; 0x1128
	dw	4428                            ; 0x114c
	dw	4464                            ; 0x1170
	dw	4500                            ; 0x1194
	dw	4554                            ; 0x11ca
	dw	4608                            ; 0x1200
	dw	4662                            ; 0x1236
	dw	4716                            ; 0x126c
	dw	4752                            ; 0x1290

	.section	.rodata._fonts,"a",@progbits
	.balign	1
	.globl	_fonts
_fonts:
	db	14                              ; 0xe
	d24	_f0w
	d24	_f0o
	d24	_f0d
	db	15                              ; 0xf
	d24	_f1w
	d24	_f1o
	d24	_f1d
	db	18                              ; 0x12
	d24	_f2w
	d24	_f2o
	d24	_f2d

	.section	.rodata._f0d,"a",@progbits
	.balign	1
	.local	_f0d
_f0d:
	.ascii	"\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000444444\000$4\000\000\000\000\000\000\0006\200&\200&@\021@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\t$\f0\177\374\030`\030`\030\240\277\370$\2200\300\000\000\000\000\000\000\000\000\002\000\033\340:xv\024:\000\013\340\002xb(zx\037\340\002\000\000\000\000\000\000\000\000\000\000\000\037A\200&\203@&\212\000\037\\\000\0004\000\000\242\340\001\3030\002C0\006\002\340\000\000\000\000\000\000\000\000\000\000\000\000\000\037\200)\320(\320\037\200\037\0006\230p\370t\264/\254\000\000\000\000\000\000\000\0004$$\020\000\000\000\000\000\000\000\000\000\000\n\r\034((8((\034\r\005\000\000\000p4(,\034\034\034,(pP\000\000\000\000\000\t\000:\300\037@*\200\005\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\001\000\002@\002@?\370\002@\002@\001@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\02440`\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\177\200\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000$4\000\000\000\000\000\007\n\t\f\034(40`\240\000\000\000\000\000\000\013\320)\264t(p(p(p(t()\264\013\320\000\000\000\000\000\000\000\000\000\000\037\000{\000K\000\013\000\013\000\013\000\013\000\013\000\013\000\000\000\000\000\000\000\000\000\000\000\033\2209\260 t\000p\001\340\003\200\n\000-\000\177\364\000\000\000\000\000\000\000\000\000\000\033\3209\260\0204\000\260\007\320\000tP8y\264\037\320\000\000\000\000\000\000\000\000\000\000\001\360\002\360\007\260\rp(p4p\177\374\000\260\000p\000\000\000\000\000\000\000\000\000\000/\360(\0004\000;\320%\264\0004 49\264\033\320\000\000\000\000\000\000\000\000\000\000\013\320)t4\024w\340ytt8t8)t\013\320\000\000\000\000\000\000\000\000\000\000\277\360\000\260\000\320\001\300\003\200\007\000\n\000\035\000(\000\000\000\000\000\000\000\000\000\000\000\033\3209\26044)\260\037\3208tp8yt\037\340\000\000\000\000\000\000\000\000\000\000\033\2209\260p4p88\270\037\250\02049\260\037\220\000\000\000\000\000\000\000\000\000\000\0004$\000\000$4\000\000\000\000\000\000\000\000($\000\000\02040`\000\000\000\000\000\000\000\000\000\000$\006\344.@=\000\007\340\000d\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000/\370\000\000/\370\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000$\000\037\200\001\264\000\270\033\220)\000\000\000\000\000\000\000\000\000\000\000\000\000/\200u\320P\340\002\320\013@\n\000\004\000\t\000\r\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\002\376@\036A\2404\2734r\213(cC\030cC(r\213d4\272\340\036A\000\002\376@\000\000\000\000\000\000\000\003\300\007\320\n\240\016p\0354,8?\374t\035\260\n\000\000\000\000\000\000\000\000\000\000?\3405x4(4t?\3404h4\0344h?\344\000\000\000\000\000\000\000\000\000\000\007\364.m4\np\000p\000p\0004\n-m\007\364\000\000\000\000\000\000\000\000\000\000?\3405x4\r4\n4\n4\n4\r5x?\340\000\000\000\000\000\000\000\000\000\000?\3644\0004\0004\000?\3604\0004\0004\000?\364\000\000\000\000\000\000\000\000\000\000?\3644\0004\0004\000?\3404\0004\0004\0004\000\000\000\000\000\000\000\000\000\000\000\000\000\013\344\000-m\0004\n\000p\000\000p\177\000p\013\0008\n\000\036m\000\007\364\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\0004\n\0004\n\0004\n\0004\n\000?\376\0004\n\0004\n\0004\n\0004\n\000\000\000\000\000\000\000\000\000\000\000\000444444444\000\000\000\000\000\000\000\000\240\000\240\000\240\000\240\000\240\020\240\260\240u\340/\200\000\000\000\000\000\000\000\000\000\0004-4t5\3407\200?\2009\3204\260484\035\000\000\000\000\000\000\000\000\000\0004\0004\0004\0004\0004\0004\0004\0004\000?\360\000\000\000\000\000\000\000\000\000\000\000\000<\002\340=\003\340:\007\2407\n\2407M\2406\234\2405\350\2404\364\2404\260\240\000\000\000\000\000\000\000\000\000\000\000\000\000\000\0008\n\000=\n\000;\n\0007\212\0005\312\0004\252\0004z\0004.\0004\016\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\007\344\000.m\0004\n\000p\007\000p\007@p\007\0004\013\000-m\000\007\344\000\000\000\000\000\000\000\000\000\000\000\000\000\000?\3405x4(4(4x?\3404\0004\0004\000\000\000\000\000\000\000\000\000\000\000\000\000\007\344\000.m\0004\n\000p\007\000p\007@p\007\0004\253\000-}\000\007\374\000\000\005\000\000\000\000\000\000\000\000\000\000\000?\3405x4(4x?\3405\3404p484,\000\000\000\000\000\000\000\000\000\000\033\3409xt\0249\000\033\340\000\270`(xx\037\340\000\000\000\000\000\000\000\000\000\000\277\374\003\200\003@\003@\003@\003@\003@\003@\003@\000\000\000\000\000\000\000\000\000\000\000\0004\n\0004\n\0004\n\0004\n\0004\n\0004\n\0004\016\000-m\000\013\344\000\000\000\000\000\000\000\000\000\000\000\000\000\000\260\nt\r8\034((\0344\rp\n\240\007\320\003\300\000\000\000\000\000\000\000\000\000\000\000\000\2408\034p|,4\254(8\2354(\332p\035\306p\016\207\240\017C\320\013B\300\000\000\000\000\000\000\000\000\000\000\000\000\000t\035,8\016\260\007\320\003\300\013\340\035t((t\035\000\000\000\000\000\000\000\000\000\000\260\0168,\035t\n\240\007\320\002\200\002\200\002\200\002\200\000\000\000\000\000\000\000\000\000\000\177\370\000t\000\240\001\300\003@\n\000\035\0008\000\177\370\000\000\000\000\000\000\000\000>444444444>\000\000\000\240`p4(\034\f\t\n\007\000\000\000\000|\034\034\034\034\034\034\034\034\034|\000\000\000\000\000\000\000\036\000+\0002\200P\200\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\377\300\000\000\000\000\000\000$\030\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000/\200u\340\001\240/\340\260\240\261\340.\240\000\000\000\000\000\000\000\000\000\000p\000p\000w\320y\264t8p(t8y\264w\320\000\000\000\000\000\000\000\000\000\000\000\000\000\000\033\2209\240p\020\260\000p\0209\240\033\220\000\000\000\000\000\000\000\000\000\000\0004\0004\037t9\264pt\2604pt9\264\037t\000\000\000\000\000\000\000\000\000\000\000\000\000\000\033\2208\240pp\277\364p\0008\240\033\220\000\000\000\000\000\000\000\000\037(\377((((((\000\000\000\000\000\000\000\000\000\000\000\037t9\264pt\2604p48\264\037\264\024t\037\320\000\000\000\000\000\000p\000p\000w\320y\260tppppppppp\000\000\000\000\000\000\000\020p\000ppppppp\000\000\000\000\020p\000pppppppp\340\000\000\000\000\000p\000p\000p\240r\300{@\177\000w\200q\320p\260\000\000\000\000\000\000\000\000ppppppppp\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000w\213\200y\365\320t\240\320p\240\320p\240\320p\240\320p\240\320\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000w\320y\260tppppppppp\000\000\000\000\000\000\000\000\000\000\000\000\000\000\033\2209\260p4\2604p48\260\033\220\000\000\000\000\000\000\000\000\000\000\000\000\000\000w\320y\264t8p(t8y\264w\320p\000p\000\020\000\000\000\000\000\000\000\000\000\037t9\264pt\2604pt9\264\037t\0004\0004\000\020\000\000\000\000{ytpppp\000\000\000\000\000\000\000\000\000\000\000/\200t\220x\000\037\200\001\340t\340/\200\000\000\000\000\000\000\000\000$4\37644444\036\000\000\000\000\000\000\000\000\000\000\000pppppppptp9\260\037p\000\000\000\000\000\000\000\000\000\000\000\000\000\000\240tp\2604\240(\320\035\300\017\200\013@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\240\341\300q\342\2006\262\200*w@++\000\037\036\000\016\016\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000t\240)\320\037\200\013\000\036\200)\320p\240\000\000\000\000\000\000\000\000\000\000\000\000\000\000\240tp\2604\340)\300\036\200\013@\013\000\n\000x\000\000\000\000\000\000\000\000\000\000\000\177\340\001\320\003\200\013\000\035\0008\000\177\340\000\000\000\000\000\000\000\000\000\000\007@\016\000\r\000\r\000,\000x\000\034\000\r\000\r\000\016\000\007@\000\000((((((((((((($\000\000\000\000t\000,\000\034\000\f\000\016\000\007@\r\000\f\000\034\000,\000t\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000.\0007h!\364\000\000\000\000\000\000\000\000\000\000\000\000\024@)\300\000\000/\200u\340\001\240/\340\260\240\261\340.\240\000\000\000\000\000\000\000\000\004@\034\320\000\000\033\2209\260p4\2604p48\260\033\220\000\000\000\000\000\000\000\000\004@\030\320\000\000pppppppptp9\260\037p\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\377\340\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000(\000\000\n\000\000\002\200/\377\340\000\002\200\000\n\000\000\030"
	.zero	10

	.section	.rodata._f2d,"a",@progbits
	.balign	1
	.local	_f2d
_f2d:
	.ascii	"\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000.\000.\000.\000.\000.\000.\000.\000\025\000\004\000.\000\036\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000.x.x\036x\036x\031$\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\003\207\200\007\207@\007K@?\377\340o\257\220\016\016\000o\257\200\277\377\200\035,\000,,\000,8\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000P\000\000\220\000\006\371\000/\377\200>\233\300>\221@/\344\000\013\376@\000\277\300h\227\320}\233\300/\377\200\013\376\000\000\220\000\000P\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\013\320\n\000.\360-\000,\260t\000-\260\340\000\037\342\300\000\001G@\000\000\016\033\220\000,.\340\000t8\260\000\340=\340\002\300\037\320\000\000\005@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\007\364\000\037\374\000\036-\000\036<\000\017\364\000\013\341@>\366\320|\177\300|/\200?\377\200\033\346\340\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000.\000.\000\036\000\036\000\031\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\002\200\013\200\017\200\037\000\037\000.\000.\000.\000.\000.\000\037\000\017@\013\200\007\300\000\000\000\000\000\000\000\000d\000|\000.\000/\000\037\000\017@\017@\017@\017@\017@\037\000.\000=\000x\000\000\000\000\000\000\000\000\000\000\000\002\300*\230\037\370\033\364.\354\002\300\000@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\260\000\000\360\000\000\360\000/\377\300*\372\200\000\360\000\000\360\000\000\240\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\031\000-\000,\000<\0008\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000?\360*\240\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\004\000.\000\035\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\002\340\002\320\003\300\007\200\013@\013@\017\000\036\000-\000<\000x\000x\000\264\000\000\000\000\000\000\000\000\000\000\000\000\000\000\006\371\000\037\377@.\013\200=\007\320|\003\320|\003\320|\003\320=\007\320.\013\200\037\377@\006\371\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\013\340\177\340z\340R\340\002\340\002\340\002\340\002\340\002\340\002\340\002\340\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\007\370\000/\377\000=\037@(\013@\000\037@\000>\000\001\370\000\007\340\000\037\200\000?\377\200?\377\200\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\006\371\000/\377@=\017\200\000\017\200\001\276\000\001\376\000\000\037\200\024\007\300=\013\300/\377@\013\371\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000?\000\000\277\000\001\377\000\003\337\000\013\217\000\037\017\000-\017\000\177\257\320\177\377\340\000\017\000\000\017\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\037\377@/\377@.\000\000-\000\000.\271\000/\277@\005\013\200\000\007\300>\013\200/\377@\006\371\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\002\371\000\017\377@.\013\200=\001@}\275\000\177\257\200~\013\300=\007\300>\013\300\037\377@\006\371\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\277\377@\177\377@\000/\000\000=\000\000\274\000\000\364\000\002\360\000\003\320\000\013\300\000\017@\000/\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\006\371\000\037\377@>\013\200.\013\200\033\276\000\033\376\000>[\200|\007\300}\013\300/\277\200\013\371\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\006\370\000/\377\000=\013\200|\007\300}\013\300/\277\300\013\347\300\024\013\200>\037@/\376\000\007\370\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\035\000.\000\b\000\000\000\000\000\004\000.\000\035\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\031\000/\000\031\000\000\000\000\000\000\000\031\000-\000,\000<\0008\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000@\000\013\200\001\277\200\033\371\000/@\000/\220\000\006\376@\000o\200\000\002\200\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000/\377\200/\377\200\000\000\000/\377\200/\377\200\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\020\000\000.@\000\037\344\000\002\376@\000\037\300\000o\300\013\371\000/\220\000)\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\033\344?\375|>\000.\000\275\002\364\003\300\002\200\001@\007\300\007\200\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\032\224\000\002\377\376@\013\324\033\300\036\nY\340=?\374\2648\264|tx\260<xx\360,xx\264<\264<~\376\360.\037\213\220\017\200\000\000\007\376\275\000\000o\371\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\375\000\002\376\000\002\357\000\007\337@\013\317\200\013\213\300\037G\320/\377\340?\253\360}\001\364\274\000\370\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000?\376\000?\377\200=\013\300=\013\200>\256@?\376@=\033\300=\003\320=\007\320?\377\300?\376\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\002\276@\013\377\320/F\360>\000\364|\000\000|\000\000|\000\000=\000\264/F\360\013\377\320\002\276@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000?\371\000?\377\200=\007\320=\002\360=\001\360=\001\360=\001\360=\002\360=\007\320?\377\200?\371\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000?\377@?\377@=\000\000=\000\000?\376\000?\377\000=\000\000=\000\000=\000\000?\377@?\377@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000?\377@?\377@=\000\000=\000\000=\000\000?\376\000?\376\000=\000\000=\000\000=\000\000=\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\002\276@\013\377\320/F\360=\000\244|\000\000|\017\370|\n\370>\000\364/B\360\013\377\320\002\276@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000=\000\364=\000\364=\000\364=\000\364?\377\364?\377\364=\000\364=\000\364=\000\364=\000\364=\000\364\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000===========\000\000\000\000\000\000\000\000\000\000\000\000\000\000.\000\000.\000\000.\000\000.\000\000.\000\000.\000\000.\000\270.\000|.\000?\375\000\033\344\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000=\003\360=\013\320=/@=}\000=\370\000?\370\000?\275\000>/\000=\017\200=\007\320=\002\364\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000=\000=\000=\000=\000=\000=\000=\000=\000=\000?\376?\377\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000?\200/\300?\300?\300?\320\177\300>\340\273\300=\360\367\300=\365\367\300=\272\347\300={\327\300=?\207\300=/\207\300=\037\007\300\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000>\000\370?@\370?\300\370>\340\370=\364\370=\274\370=>\370=\037\270=\013\370=\003\370=\001\370\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\002\276@\013\377\320/F\360=\000\370|\000\270|\000\274|\000\270=\000\370/F\360\013\377\320\002\276@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000?\371\000?\377\200=\013\300=\007\300=\013\300?\377\200?\371\000=\000\000=\000\000=\000\000=\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\002\276@\013\377\320/F\360=\000\370|\000\270|\000\274|\000\270=-\370/O\364\013\377\320\002\276\340\000\000\244\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000?\375\000?\377\200=\013\300=\007\300=\013\300?\377\200?\376\000=.\000=\037@=\013\200=\007\320\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\006\371\000/\377@>\013\300=\001@/\224\000\013\376@\000o\300d\007\320}\013\300/\377\200\013\371\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\277\377\340\177\377\320\001\364\000\001\364\000\001\364\000\001\364\000\001\364\000\001\364\000\001\364\000\001\364\000\001\364\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000=\001\360=\001\360=\001\360=\001\360=\001\360=\001\360=\001\360=\001\360/G\340\037\377\320\006\376\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\274\000\370}\001\364.\002\360/\002\340\017C\320\013\207\300\007\313\200\003\337@\002\357\000\001\376\000\000\375\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\274\013\300|}\013\320\274=\017\340\370.\036\340\364/.\361\360\037-\266\340\017|\272\340\013\270{\320\007\370?\300\007\364/\200\003\360\037@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000>\002\360\037G\320\013\313\200\003\357\000\001\375\000\000\374\000\002\376\000\007\357@\017\213\300/\003\340}\001\364\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000}\001\364.\002\340\037G\320\013\317\200\003\357\000\001\375\000\000\374\000\000\270\000\000\270\000\000\270\000\000\270\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\177\377\300\177\377\300\000\037@\000>\000\000\274\000\001\364\000\003\340\000\013\200\000\037@\000?\377\320\177\377\320\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000*\200/\300.\000.\000.\000.\000.\000.\000.\000.\000.\000.\000/\200/\300\000\000\000\000\000\000\000\000\000\000\264\000x\000<\000<\000-\000\036\000\017\000\013@\013@\007\200\003\300\002\320\001\340\000\000\000\000\000\000\000\000j@\177@\013@\013@\013@\013@\013@\013@\013@\013@\013@\013@o@\177@\000\000\000\000\000\000\000\000\000\000\006@\013\300\036\340,\260xx\020\024\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\377\374\252\250\000\000\000\000\000\000\000\000\024\000\036\000\013\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\013\364\000?\275\000(.\000\001\276\000/\376\000}.\000\270.\000~\276\000/\236\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000=\000\000=\000\000=\271\000?\377\000>\017\200=\013\200<\013\300=\013\200>\017\200?\377\000=\271\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\006\370\000/\376\000=\037\000|\004\000|\000\000|\004\000=\037\000/\276\000\007\370\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\013\200\000\013\200\013\333\200/\377\200}\037\200|\013\200|\013\200|\013\200}\037\200/\377\200\013\333\200\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\007\364\000/\276\000=\037\000}_@\177\377@|\000\000=\n\000/\277\000\007\370\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\007\340\037\340\037\000\377\340\277\220\036\000\036\000\036\000\036\000\036\000\036\000\036\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\013\333\200/\377\200}\037\200|\013\200|\013\200|\013\200>\037\200/\373\200\006\233\200\024\017@?\277\000\013\371\000\000\000\000\000\000\000\000\000\000\000\000\000<\000\000<\000\000=\275\000?\377\000>\037@=\017@=\013@=\013@=\013@=\013@=\013@\000\000\000\000\000\000\000\000\000\000\000\000\000\000<,\000=========\000\000\000\000\000\000<,\000=========|\374\344\000\000\000\000\000\000\000\000\000\000=\000\000=\000\000=/@=}\000=\370\000?\340\000?\340\000>\364\000=\274\000=>\000=\037@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000===========\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000=\270~\000>\376\377\200>/K\200=\037\013\200=\037\013\200=\037\013\200=\037\013\200=\037\013\200=\037\013\200\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000<\275\000>\377\000>\037@=\017@=\013@=\013@=\013@=\013@=\013@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\006\370\000/\376\000=\037@|\013\200|\013\200|\017\200=\037@/\276\000\007\370\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000=\271\000?\377\000>\017\200=\013\200<\013\300=\013\200>\017\200?\377\000=\271\000=\000\000=\000\000=\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\013\333\200/\377\200}\037\200|\013\200|\013\200|\013\200}\037\200/\377\200\013\333\200\000\013\200\000\013\200\000\013\200\000\000\000\000\000\000\000\000\000\000\000\000\000=\260?\360>\000=\000=\000=\000=\000=\000=\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\033\364?\275|\031?\220\037\375\001\276h.?\275\033\364\000\000\000\000\000\000\000\000\000\000\000\000\000\000.\000.\000\377\300\277\200.\000.\000.\000.\000.\000/\200\013\320\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000=\013@=\013@=\013@=\013@=\013@=\017@>\037@/\377@\013\233@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\270\013\200|\017@=\037\000..\000\037=\000\017|\000\013\270\000\007\364\000\003\360\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\270.\017@|>\037@|\177\037\000=\273n\000.\267m\000\036\343\274\000\017\343\370\000\013\322\370\000\013\301\364\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000}\037\000.=\000\037|\000\013\364\000\007\360\000\013\364\000\037|\000>.\000|\037@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\270\013\200|\017@=\037\000..\000\037=\000\017|\000\013\370\000\007\364\000\003\340\000\003\340\000/\300\000>@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000?\376\000*\376\000\000\274\000\001\364\000\003\340\000\013\300\000\037@\000?\252\000\177\376\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\244\003\364\007\320\007\200\007\200\013\200>\000>\000\033\200\007\200\007\200\007\300\003\344\001\264\000\000\000\000\037\000\037\000\037\000\037\000\037\000\037\000\037\000\037\000\037\000\037\000\037\000\037\000\037\000\037\000\037\000\037\000\037\000\036\000\000\000\000\000h\000\177\000\037@\013@\013@\013\200\002\360\002\360\013\200\013@\013@\017@o\000y\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\033\223\300/\377\200<o@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\036<\000\0368\000\000\000\000\013\364\000?\275\000(.\000\001\276\000/\376\000}.\000\270.\000~\276\000/\236\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\017-\000\n,\000\000\000\000\006\370\000/\376\000=\037@|\013\200|\013\200|\017\200=\037@/\276\000\007\370\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\017-\000\n-\000\000\000\000=\013@=\013@=\013@=\013@=\013@=\017@>\037@/\377@\013\233@\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\377\376\252\251\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\000\007@\000\000\007\320\000\000\001\364\000\000\000}\000\n\252\257@\037\377\377\200\000\000.\000\000\000\370\000\000\003\340\000\000\007\200\000\000\001"
	.zero	14

	.section	.rodata._models,"a",@progbits
	.balign	1
	.local	_models
_models:
	d24	_.str.5
	d24	_.str.6
	d24	_.str.7
	d24	_.str.8
	d24	_.str.9
	d24	_.str.10
	d24	_.str.11
	db	1                               ; 0x1
	d24	_.str.12
	d24	_.str.13
	db	5                               ; 0x5
	d24	_.str.14
	d24	_.str.15
	db	4                               ; 0x4
	d24	_.str.16
	d24	_.str.17
	db	2                               ; 0x2

	.section	.rodata._.str,"a",@progbits
	.balign	1
	.local	_.str
_.str:
	.asciz	"hoch"

	.section	.rodata._.str.1,"a",@progbits
	.balign	1
	.local	_.str.1
_.str.1:
	.asciz	"gering"

	.section	.rodata._.str.2,"a",@progbits
	.balign	1
	.local	_.str.2
_.str.2:
	.asciz	"\342\206\222"

	.section	.rodata._.str.3,"a",@progbits
	.balign	1
	.local	_.str.3
_.str.3:
	.asciz	"\342\200\223"

	.section	.rodata._.str.4,"a",@progbits
	.balign	1
	.local	_.str.4
_.str.4:
	.asciz	"Ende"

	.section	.rodata._.str.5,"a",@progbits
	.balign	1
	.local	_.str.5
_.str.5:
	.asciz	"Beschaffungsportfolio"

	.section	.rodata._.str.6,"a",@progbits
	.balign	1
	.local	_.str.6
_.str.6:
	.asciz	"van Weele & Essig, 2017"

	.section	.rodata._.str.7,"a",@progbits
	.balign	1
	.local	_.str.7
_.str.7:
	.asciz	"Wirkung auf die Finanzergebnisse"

	.section	.rodata._.str.8,"a",@progbits
	.balign	1
	.local	_.str.8
_.str.8:
	.asciz	"Versorgungsrisiko"

	.section	.rodata._.str.9,"a",@progbits
	.balign	1
	.local	_.str.9
_.str.9:
	.asciz	"Marktgleichgewicht"

	.section	.rodata._.str.10,"a",@progbits
	.balign	1
	.local	_.str.10
_.str.10:
	.asciz	"Hebel-Lieferanten"

	.section	.rodata._.str.11,"a",@progbits
	.balign	1
	.local	_.str.11
_.str.11:
	.asciz	"-hohe Zahl von Konkurrenten\n-Massenprodukte\n>Nachfragedominanz"

	.section	.rodata._.str.12,"a",@progbits
	.balign	1
	.local	_.str.12
_.str.12:
	.asciz	"strategische Lieferanten"

	.section	.rodata._.str.13,"a",@progbits
	.balign	1
	.local	_.str.13
_.str.13:
	.asciz	"-Marktf\303\274hrer\n-spezielles Know-how\n>Machtverh\303\244ltnis zwischen Nachfrager und Anbieter unbestimmt"

	.section	.rodata._.str.14,"a",@progbits
	.balign	1
	.local	_.str.14
_.str.14:
	.asciz	"Routine-Lieferanten"

	.section	.rodata._.str.15,"a",@progbits
	.balign	1
	.local	_.str.15
_.str.15:
	.asciz	"-grosses Angebot\n-hohe Zahl abh\303\244ngiger Lieferanten\n>Zahl der Lieferanten verringern"

	.section	.rodata._.str.16,"a",@progbits
	.balign	1
	.local	_.str.16
_.str.16:
	.asciz	"Engpass-Lieferanten"

	.section	.rodata._.str.17,"a",@progbits
	.balign	1
	.local	_.str.17
_.str.17:
	.asciz	"-Technologief\303\274hrer\n-allenfalls geringe Ausweichm\303\266glichkeit\n>Anbieterdominanz"

	.ident	"clang version 22.1.8 (https://github.com/CE-Programming/llvm-project 3bdd6a55af20e833c34a1fcf920a2fac4e3017d0)"
	.section	".note.GNU-stack","",@progbits
	.extern	_os_HomeUp
	.extern	.fini_array
	.extern	__idivu
	.extern	_llvm.eh.sjlj.functioncontext
	.extern	.debug_addr
	.extern	.debug_pubtypes
	.extern	_llvm.smin.i24
	.extern	.debug_names
	.extern	.apple_objc
	.extern	.eh_frame
	.extern	_llvm.smax.i24
	.extern	_llvm.lifetime.end.p0
	.extern	_memcpy
	.extern	.debug_macro.dwo
	.extern	_llvm.memmove.p0.p0.i24
	.extern	.debug_pubnames
	.extern	.llvm_stats
	.extern	.debug_info
	.extern	__ishru
	.extern	_llvm.eh.sjlj.lsda
	.extern	.debug_gnu_pubtypes
	.extern	.debug_ranges
	.extern	.debug_macinfo
	.extern	_boot_Set48MHzMode
	.extern	__Unwind_SjLj_Unregister
	.extern	.sframe
	.extern	_strlen
	.extern	.data
	.extern	__idivs
	.extern	.debug_info.dwo
	.extern	_memmove
	.extern	.llvm_faultmaps
	.extern	__frameset
	.extern	.debug_tu_index
	.extern	.rodata.cst32
	.extern	.debug_frame
	.extern	.debug_str_offsets.dwo
	.extern	.tbss
	.extern	_memset
	.extern	.apple_namespaces
	.extern	__imulu
	.extern	__setflag
	.extern	.debug_macinfo.dwo
	.extern	.debug_rnglists.dwo
	.extern	.debug_line_str
	.extern	_os_EnableAPD
	.extern	.tdata
	.extern	.rodata.cst8
	.extern	.debug_str
	.extern	.GCC.command.line
	.extern	.debug_loc.dwo
	.extern	_llvm.memset.p0.i24
	.extern	.pseudo_probe
	.extern	.debug_line
	.extern	.llvm_stackmaps
	.extern	_llvm.memcpy.p0.p0.i24
	.extern	_os_GetCSC
	.extern	_llvm.eh.sjlj.callsite
	.extern	.init_array
	.extern	.debug_loclists
	.extern	_llvm.stacksave.p0
	.extern	.debug_aranges
	.extern	_os_DisableAPD
	.extern	_llvm.lifetime.start.p0
	.extern	.data.rel.ro
	.extern	_llvm.eh.sjlj.setup.dispatch
	.extern	.rodata
	.extern	__frameset0
	.extern	__Unwind_SjLj_Register
	.extern	_llvm.frameaddress.p0
	.extern	.llvm.callgraph
	.extern	_os_DrawStatusBar
	.extern	.debug_line.dwo
	.extern	__sshl
	.extern	__sand
	.extern	.debug_abbrev.dwo
	.extern	__bshl
	.extern	_llvm.stackrestore.p0
	.extern	.bss
	.extern	.pseudo_probe_desc
	.extern	.debug_macro
	.extern	_blit
	.extern	.rodata.cst16
	.extern	.apple_types
	.extern	.stack_sizes
	.extern	.debug_rnglists
	.extern	__ishl
	.extern	.apple_names
	.extern	.gcc_except_table
	.extern	.rodata.cst4
	.extern	.debug_loclists.dwo
	.extern	.debug_loc
	.extern	.debug_abbrev
	.extern	.debug_cu_index
	.extern	.debug_types.dwo
	.extern	.debug_str.dwo
	.extern	.debug_gnu_pubnames
	.extern	.debug_str_offsets
	.extern	_os_ClrLCDFull
	.extern	_strchr
