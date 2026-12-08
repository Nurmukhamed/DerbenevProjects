/*
* Register Declarations for AT89S8252 Processor 
*/


/*  BYTE Register  */
sfr at 0x80 P0   ;
sfr at 0x90 P1   ;
sfr at 0xA0 P2   ;
sfr at 0xB0 P3   ;
sfr at 0xD0 PSW  ;
sfr at 0xE0 ACC  ;
sfr at 0xF0 B    ;
sfr at 0x81 SP   ;
sfr at 0x82 DPL  ;
sfr at 0x83 DPH  ;
sfr at 0x87 PCON ;
sfr at 0x88 TCON ;
sfr at 0x89 TMOD ;
sfr at 0x8A TL0  ;
sfr at 0x8B TL1  ;
sfr at 0x8C TH0  ;
sfr at 0x8D TH1  ;
sfr at 0xA8 IE   ;
sfr at 0xB8 IP   ;
sfr at 0x98 SCON ;
sfr at 0x99 SBUF ;

/* 8252 Extensions */

sfr at 0xC8 	T2CON ;
sfr at 0xC9 	T2MOD ;
sfr at 0xCA 	RCAP2L ;
sfr at 0xCB 	RCAP2H ;
sfr at 0xCC TL2 ;
sfr at 0xCD TH2 ;
sfr at 0x96 	WMCON ;
sfr at 0xD5 SPCR ;
sfr at 0xAA SPSR ;
sfr at 0x86 SPDR ;

/*  BIT Register  */
/*  PSW   */
sbit at 0xD7 CY   ;
sbit at 0xD6 AC   ;
sbit at 0xD5 F0   ;
sbit at 0xD4 RS1  ;
sbit at 0xD3 RS0  ;
sbit at 0xD2 OV   ;
sbit at 0xD0 P    ;

/*  TCON  */
sbit at 0x8F TF1  ;
sbit at 0x8E TR1  ;
sbit at 0x8D TF0  ;
sbit at 0x8C TR0  ;
sbit at 0x8B IE1  ;
sbit at 0x8A IT1  ;
sbit at 0x89 IE0  ;
sbit at 0x88 IT0  ;

/*  IE   */
sbit at 0xAF EA   ;
sbit at 0xAC ES   ;
sbit at 0xAB ET1  ;
sbit at 0xAA EX1  ;
sbit at 0xA9 ET0  ;
sbit at 0xA8 EX0  ;

/*  IP   */ 
sbit at 0xBC PS   ;
sbit at 0xBB PT1  ;
sbit at 0xBA PX1  ;
sbit at 0xB9 PT0  ;
sbit at 0xB8 PX0  ;

/*  P3  */
sbit at 0xB7 RD   ;
sbit at 0xB6 WR   ;
sbit at 0xB5 T1   ;
sbit at 0xB4 T0   ;
sbit at 0xB3 INT1 ;
sbit at 0xB2 INT0 ;
sbit at 0xB1 TXD  ;
sbit at 0xB0 RXD  ;

/*  SCON  */
sbit at 0x9F SM0  ;
sbit at 0x9E SM1  ;
sbit at 0x9D SM2  ;
sbit at 0x9C REN  ;
sbit at 0x9B TB8  ;
sbit at 0x9A RB8  ;
sbit at 0x99 TI   ;
sbit at 0x98 RI   ;

/* 8252 Extensions */

/* IE */
sbit at 0xAD 	ET2  ;
/* IP */
sbit at 0xBD 	PT2  ;
/* P1 */
sbit at 0x90		T2  ;
sbit at 0x91		T2EX  ;
sbit at 0x94		SS  ;
sbit at 0x95		MOSI  ;
sbit at 0x96		MISO  ;
sbit at 0x97		SCK  ;

/*    T2CON       */
sbit at 0xC8 	CP_RL2;
sbit at 0xC9 	C_T2  ;
sbit at 0xCA 	TR2	 ;
sbit at 0xCB 	EXEN2 ;
sbit at 0xCC 	TCLK  ;
sbit at 0xCD 	RCLK  ;
sbit at 0xCE 	EXF2  ;
sbit at 0xCF 	TF2   ;



