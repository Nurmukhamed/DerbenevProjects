STROBE	equ	8

	LOCALS
	.Model TPascal
	.code

GetPort:
	mov	ah,2
	mov	dx,0
	push	bp
	push	ds
	int	17h
	pop	ds
	pop	bp
	mov	bl,0
	mov	al,ah
	xor	al,30h
	shr	al,1
	shr	al,1
	shr	al,1
	shr	al,1
	rcl	bl,1
	shr	al,1
	rcl	bl,1
	shr	al,1
	rcl	bl,1
	shr	al,1
	rcl	bl,1
	mov	al,bl
	ret

ReadPair:
	call	GetPort
	and	al,3
	ret

ReadByte:
	mov	cl,0
	mov	ch,0
@@0:
	push	cx
@@1:
	call	GetPort
	and	al,STROBE
	jz	@@1
	call	ReadPair
	pop	cx
	rol	al,cl
	or	ch,al
	push	cx
@@2:
	call	GetPort
	and	al,STROBE
	jnz	@@2
	pop	cx	
	inc	cl
	inc	cl
	cmp	cl,8
	jnz	@@0
	mov	al,ch
	ret

public ReadByte
	end