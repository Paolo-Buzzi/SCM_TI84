# 1 "/home/user/SCM_TI84/modelle/../c-programm/src/blit.S"
# 1 "<built-in>" 1
# 1 "<built-in>" 3
# 381 "<built-in>" 3
# 1 "<command line>" 1
# 1 "<built-in>" 2
# 1 "/home/user/SCM_TI84/modelle/../c-programm/src/blit.S" 2
; void blit(const uint8_t *data, uint8_t *dst, uint8_t bytes, uint8_t rows, uint8_t base, unsigned skip)
; zeichnet ein Zeichen: 2 Bit je Pixel, Stufe 0 bleibt durchsichtig
 .assume adl=1
 .section .text._blit,"ax",@progbits
 .global _blit
 .type _blit, @function
.macro PIX
 rlca
 rlca
 ld c, a
 and a, 3
 jr z, 1f
 or a, b
 ld (de), a
1:
 inc de
 ld a, c
.endm
_blit:
 push ix
 ld ix, 0
 add ix, sp
 ld hl, (ix + 6)
 ld de, (ix + 9)
 ld b, (ix + 18)
.Lrow:
 ld a, (ix + 12)
 ld iyl, a
.Lbyte:
 ld a, (hl)
 inc hl
 or a, a
 jr z, .Lempty
 PIX
 PIX
 PIX
 PIX
.Lnext:
 dec iyl
 jr nz, .Lbyte
 push hl
 ld hl, (ix + 21)
 add hl, de
 ex de, hl
 pop hl
 dec (ix + 15)
 jr nz, .Lrow
 pop ix
 ret
.Lempty:
 inc de
 inc de
 inc de
 inc de
 jr .Lnext
