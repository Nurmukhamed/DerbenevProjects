;--------------------------------------------------------------------
; LCD MT-12864A-2YLG (128*64 pixels)
; PIC18 family
; Rev. Date: 2007-1030
; Status: initial

;--------------------------------------------------------------------
#define LCD_A0_Port	LATC
#define LCD_A0_Tris	TRISC
#define LCD_A0_Bit	2

#define LCD_RDWR_Port	LATC
#define LCD_RDWR_Tris	TRISC
#define LCD_RDWR_Bit	1

#define LCD_RES_Port	LATC
#define LCD_RES_Tris	TRISC
#define LCD_RES_Bit	0

#define LCD_CS1_Port	LATC
#define LCD_CS1_Tris	TRISC
#define LCD_CS1_Bit	5

#define LCD_CS2_Port	LATC
#define LCD_CS2_Tris	TRISC
#define LCD_CS2_Bit	6

#define LCD_DATA_Port	LATD
#define LCD_DATA_Tris	TRISD

;--------------------------------------------------------------------
LCD_Init:
; configure ports
	BSF	LCD_RDWR_Port,LCD_RDWR_Bit
	BCF	LCD_RDWR_Tris,LCD_RDWR_Bit

	BSF	LCD_RES_Port,LCD_RES_Bit
	BCF	LCD_RES_Tris,LCD_RES_Bit

	BSF	LCD_A0_Port,LCD_RES_Bit
	BCF	LCD_A0_Tris,LCD_RES_Bit

	BCF	LCD_E_Port,LCD_E_Bit
	BCF	LCD_E_Tris,LCD_E_Bit
	RETURN

;--------------------------------------------------------------------
