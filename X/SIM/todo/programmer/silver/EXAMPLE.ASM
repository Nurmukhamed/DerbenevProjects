;*********************************************************
;   	ASM Example for SILVER wafer CARD
;	PIC 16f876 & 24lc64
;	(eMail: dejan@net.yu)
;*********************************************************
 list p=16f876,f=inhx8m,r=dec	
 __fuses H'3f39'		;Here you can set configuration word


;************************************************
		org 0		

		clrw
		goto start

dt	'Here you can write PIC code and data. Size: 8192 words'


;************************************************

		org 2100h


de	'Here you can write PIC EEPROM data.  Size: 256 bytes'


;************************************************


		org 4000h

	
de	'Here you can write 24lc64 EEPROM data. Size: 8192 bytes'



end
;