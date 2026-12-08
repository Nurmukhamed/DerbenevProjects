/*
 * Pulse_Counter.asm
 *
 *  Created: 12.07.2013 3:04:50
 *   Author: User
 */ 

 RESET:
	CLI		; disable interrupts
	rjmp	RESET
 ;#include <avr/io.h>
               
               
               FUSES
               {
                   .low = LFUSE_DEFAULT,
                   .high = (FUSE_BOOTSZ0 & FUSE_BOOTSZ1 & FUSE_EESAVE & FUSE_SPIEN & FUSE_JTAGEN),
                   .extended = EFUSE_DEFAULT,
               };


WriteToEEPROM:
; Wait for completion of previous write
	sbic EECR,EEPE
	rjmp WriteToEEPROM
; Set up address (r17) in address register
	out  EEAR, r17
; Write data (r16) to data register
	out  EEDR,r16
; Write logical one to EEMPE
	sbi  EECR,EEMPE
; Start eeprom write by setting EEPE
	sbi  EECR,EEPE
	ret


EEPROM_read:
; Wait for completion of previous write
	sbic EECR,EEPE
	rjmp EEPROM_read
; Set up address (r17) in address register
	out  EEAR, r17
; Start eeprom read by writing EERE
	sbi  EECR,EERE
; Read data from data register
	in  r16,EEDR
	ret

