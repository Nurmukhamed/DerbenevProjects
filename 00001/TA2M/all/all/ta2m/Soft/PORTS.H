//подключение потенциостатов
sbit GATE1 	=	P0^0;
sbit GATE2 	=	P0^1;
sbit GATE3 	=	P0^2;
sbit CEL1 		=	P0^3;
sbit CEL2 		=	P0^4;
sbit CEL3 		=	P0^5;
sbit CEL4 		=	P0^6;
sbit MEAS 		=	P2^0;
sbit AUX 	 	=	P2^1;
sbit SCALE		=	P2^2;
sbit EQUV 		=	P2^3;
sbit ANAL 		=	P2^4;
sbit INTGR		=	P2^5;

// подключение исполнит. уст-в
sbit 	LI		 		=	P3^2;
//sbit	STAB		=	P3^3;
sbit 	UVI	 		=	P3^4;
sbit 	VALVE	=	P3^5;
sbit 	StirE 		=	P3^6; 
sbit 	StirP 		=	P3^7; 
sbit 	StirDo		=	P1^0; 
sbit PWM			= P2^7;
sbit PWR	=P2^6;


// подключение AD7894 в misc.a51
sbit CLK		= P1^1;
sbit CONV	= P1^6;
