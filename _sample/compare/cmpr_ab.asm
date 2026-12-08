; There is a little assembler fast trick to check 
; if a variable X is in the A-B range or out of it, 
; A is the lower limit of the range and B is the upper limit 
	movf X, W ; bring X to the W register
	sublw A ; A and B are known litterals
	btfss status, 0 ; Carry set is W is below A
	sublw A-B ; A-B is computed at compile time

;Done! the carry bit (status, 0) is clear if A < X < B, 
; it is set if X <= A or X >= B.

