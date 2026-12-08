; Date: 
;
; PIC 12C508A (production version)

;#define CLOCK	D'4000000' ; INTRC
 
#define 	PIC12F629	1
#define		DEBUG		0


			TITLE	"Project"

#if PIC12F629
			LIST P=12F629
#include <p12F629.inc>        ; processor specific variable definitions
			__CONFIG   _MCLRE_OFF & _CP_OFF & _WDT_OFF & _INTRC_OSC_NOCLKOUT
#else
			LIST P=12C508A
#include <p12c508a.inc>        ; processor specific variable definitions
			__CONFIG   _MCLRE_OFF & _CP_OFF & _WDT_OFF & _IntRC_OSC
#endif

			INCLUDE	"ram.asm"
;			INCLUDE	"pins.asm"
;			INCLUDE "const.asm"


Start:			ORG	0000h

;	movwf  OSCCAL
	movlw  0xFF                          
	tris    GPIO                        
	movlw  0x82                          
	option                               
	goto   L0x00F2                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	retlw  0x4F                          
	retlw  0x4E                          
	retlw  0x45                          
	retlw  0x63                          
	retlw  0x68                          
	retlw  0x69                          
	retlw  0x70                          
	retlw  0x20                          
	retlw  0x56                          
	retlw  0x31                          
	retlw  0x2E                          
	retlw  0x30                          
	retlw  0x30                          
	retlw  0x20                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
	xorlw  0xFF                          
L0x0040:
	movlw  0x03                           
	movwf  R0x0F                           
	movlw  0xFF                          
	movwf  R0x0E                           
	retlw  0x00                           
L0x0045:
	movlw  0x32                          
L0x0046:
	movwf  R0x0A                           
L0x0047:
	movlw  0xC8                          
	movwf  R0x0B                           
L0x0049:
	btfss  GPIO,0x5                       
	clrf   R0x0E                           
	decfsz R0x0B,f                           
	goto   L0x0049                          
	decfsz R0x0A,f                           
	goto   L0x0047                          
	retlw  0x00                           
L0x0050:
	movlw  0xFD                          
	tris    GPIO                        
	movlw  0xF9                          
	movwf  GPIO                           
	retlw  0x00                           
L0x0055:
	movlw  0xFF                          
	tris    GPIO                        
	movlw  0xFF                          
	movwf  GPIO                           
	retlw  0x00                           
L0x005A:
	movlw  0xFD                          
	tris    GPIO                        
	movlw  0xF9                          
	movwf  GPIO                           
	movlw  0x04                           
	goto   L0x0046                          
L0x0060:
	movlw  0xFD                          
	tris    GPIO                        
	movlw  0x04                           
	movwf  R0x0A                           
L0x0064:
	movlw  0x69                          
	movwf  R0x0B                           
L0x0066:
	movlw  0xFB                          
	btfss  GPIO,0x2                       
	movlw  0xF9                          
	movwf  GPIO                           
	btfss  GPIO,0x5                       
	clrf   R0x0E                           
	decfsz R0x0B,f                           
	goto   L0x0066                          
	movlw  0xFB                          
	btfss  GPIO,0x2                       
	movlw  0xF9                          
	movwf  GPIO                           
	nop                                  
	decfsz R0x0A,f                           
	goto   L0x0064                          
	retlw  0x00                           
L0x0076:
	clrf   R0x0D                           
	movlw  0x04                           
	movwf  R0x08                           
	btfsc  R0x11,0x0                      
	goto   L0x0088                          
	call   L0x0040                          
	movlw  0x12                          
	movwf  R0x12                          
L0x007E:
	movlw  0x04                           
	call   L0x0046                          
	decfsz R0x0F,f                           
	goto   L0x0085                          
	btfsc  0xE,0x0                       
	goto   L0x00B0                          
	call   L0x0040                          
L0x0085:
	decfsz R0x12,f                          
	goto   L0x007E                          
	goto   L0x008C                          
L0x0088:
	movlw  0x48                          
	call   L0x0046                          
	movlw  0xFF                          
	movwf  R0x0F                           
L0x008C:
	movf   R0x0D,W                         
	call   L0x00B1                          
	movwf  R0x0C                           
	comf   R0x0C,f                           
	movlw  0x09                           
	movwf  R0x09                           
	goto   L0x0096                          
L0x0093:
	rrf    R0x0C,f                           
	btfss  0x03,0x0                       
	goto   L0x0098                          
L0x0096:
	call   L0x0060                          
	goto   L0x009A                          
L0x0098:
	call   L0x005A                          
	nop                                  
L0x009A:
	decfsz R0x0F,f                           
	goto   L0x009F                          
	btfsc  R0x0E,0x0                       
	goto   L0x00B0                          
	call   L0x0040                          
L0x009F:
	decfsz R0x09,f                           
	goto   L0x0093                          
	call   L0x005A                          
	decfsz R0x0F,f                           
	goto   L0x00A7                          
	btfsc  0xE,0x0                       
	goto   L0x00B0                          
	call   L0x0040                          
L0x00A7:
	call   L0x005A                          
	decfsz R0x0F,f                           
	goto   L0x00AD                          
	btfsc  R0x0E,0x0                       
	goto   L0x00B0                          
	call   L0x0040                          
L0x00AD:
	incf   R0x0D,f                           
	decfsz R0x08,f                           
	goto   L0x008C                          
L0x00B0:
	retlw  0x00                           
L0x00B1:
	addwf  0x02,f                           
	retlw  0x53                          
	retlw  0x43                          
	retlw  0x45                          
	retlw  0x45                          
L0x00B6:
	movlw  0x64                          
	call   L0x0046                          
	movlw  0x19                          
	movwf  R0x12                          
L0x00BA:
	btfss  GPIO,0x0                       
	goto   L0x00CD                          
	movlw  0x64                          
	call   L0x0046                          
	call   L0x0050                          
	btfss  GPIO,0x0                       
	goto   L0x00CD                          
	movlw  0x64                          
	call   L0x0046                          
	call   L0x0055                          
	decfsz R0x12,f                          
	goto   L0x00BA                          
	call   L0x0050                          
L0x00C7:
	btfsc  GPIO,0x0                       
	goto   L0x00C7                          
	movlw  0xFF                          
	tris    GPIO                        
L0x00CB:
	nop                                  
	goto   L0x00CB                          
L0x00CD:
	call   L0x0050                          
	movlw  0x1E                          
	movwf  R0x07                           
L0x00D0:
	call   L0x0045                          
	decfsz R0x07,f                           
	goto   L0x00D0                          
	movlw  0xF9                          
	movwf  GPIO                           
	movlw  0xFD                          
	tris    GPIO                        
	movlw  0x07                           
	movwf  R0x07                           
L0x00D9:
	call   L0x0045                          
	decfsz R0x07,f                           
	goto   L0x00D9                          
	movlw  0x22                          
	movwf  R0x10                          
	goto   L0x00E1                          
L0x00DF:
	movlw  0x18                          
	movwf  R0x10                          
L0x00E1:
	call   L0x0050                          
L0x00E2:
	btfsc  GPIO,0x0                       
	goto   L0x00E2                          
	movlw  0xFF                          
	movwf  R0x11                          
L0x00E6:
	call   L0x0076                          
	btfsc  GPIO,0x0                       
	goto   L0x00DF                          
	decfsz R0x10,f                          
	goto   L0x00E6                          
	call   L0x0050                          
	clrf   R0x11                          
L0x00ED:
	call   L0x0076                          
	call   L0x0050                          
	btfsc  GPIO,0x0                       
	goto   L0x00DF                          
	goto   L0x00ED                          
L0x00F2:
	movlw  0x14
	movwf  R0x13                          
L0x00F4:
	call   L0x0045                          
	decfsz R0x13,f                          
	goto   L0x00F4                          
L0x00F7:
	btfss  GPIO,0x3                       
	goto   L0x00F7                          
	bcf    GPIO,0x4                       
	movlw  0x1D                          
	movwf  R0x14                          
L0x00FC:
	call   L0x0045                          
	decfsz R0x14,f                          
	goto   L0x00FC                          
L0x00FF:
	btfss  GPIO,0x3                       
	goto   L0x00FF                          
	nop                                  
	nop                                  
	nop                                  
	nop                                  
	nop                                  
	nop                                  
	nop                                  
	movlw  0xEF                          
	tris    GPIO                        
	nop                                  
	nop                                  
	nop                                  
	nop                                  
	movlw  0xFF                          
	tris    GPIO                        
	goto   L0x00B6                          

			END
