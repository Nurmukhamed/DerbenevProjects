;*********************************************************
;   	ASM Example for GOLD wafer CARD
;	PIC 16f84 & 24lc16
;	(eMail: dejan@net.yu)
;*********************************************************
 list p=16f84,f=inhx8m,r=dec	
 __fuses H'3ff9'		;Here you can set configuration word


	include "picreg.h"

;************************************************
		org 0		

		clrw
		goto start

dt	'Here you can write PIC code and data. Size: 1024 words'


;************************************************

		org 2100h


de	'Here you can write PIC EEPROM data.  Size: 64 bytes'


;************************************************


		org 4000h

	
de	'Here you can write 24lc16 EEPROM data. Size: 2048 bytes'



end
;