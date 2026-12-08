#include<reg8252.h>
#include "ports.h"
#include "cmds.h"

#define UARTspeed 0xFFD9
//------------------------------------------------------------------------
//
// Компьютерное управление вибрацией
// Измерение суммарного сопротивления
//
//------------------------------------------------------------------------

//--определены в misc.a51--
extern char Lo(int);
extern char Hi(int);
extern char RotL(char,char);
//extern char RotR(char,char);
extern char ReadEEPROM(int Addr);
extern void WriteEEPROM(int Addr, char);
extern int readADC(void);
extern int ADC_V(void);
extern void writeDAC(int);
extern void InitDAC(void);
extern int chars_to_int(char,char);
extern void Delay(unsigned int);

//--определены в intr.c--
extern bit cm, ExtraPWR, Ask, SecDone, TransDO, BigPeriodFLAG;
extern unsigned char Command, Sleep, SecT, Stage;
extern unsigned int Sec;
extern int VL[3];
extern char RX(void);
extern void TX(char);
extern void SetT0_50ms(void);
extern void SetT0_1ms(void);
extern unsigned char PWM_Value;
extern bit WorkT0FLAG;


sbit STIR=ET1;	//вкл/выкл вибратора
sbit RxD=P3^0;
sbit TxD=P3^1;
bit c, EnData,g;
unsigned char b1,b2, Cntrl, Tint=20, dTx, DLY, j,chn;
int i, Ix, E[2], En, dE, Ep, Ebros[6], Rs, dFi[3],dF;
unsigned int N, Nbros, Npt;

char strLimit[11];

//!!!!!!!!!!!!!!!!!!!!!!!!!
char code UniversalPassword[8]="13578642";
//code char strExpired[] = "Time Expired"

bit LimitEnable, TimeExpired;
code char strSet[] = "Limit set";
code char strSetNew[] = "New limit set";
code char strRemove[] = "Limit removed";
code char strBad[] = "Bad identifier";

void PutStr(char * s)
{ 
while(*s) 
	{
	TX(*s);
	s++; 
	}
TX(0x0);
}

void Get3V(void)
{
EA=0; 
Ask=1; Sleep=Tint; 
SetT0_1ms(); 
MEAS=1; WorkT0FLAG=1; 
//PT0=1;
EA=1;
while(Sleep);
}

void SendData(char Ch)
{
char j;
TX(Ch);
j=0;
while(j<3)
	{
	TX(Lo(VL[j])); TX(Hi(VL[j]));
	j++;
	}
}

void delay_ms(char ms)
{
Sleep=ms; WorkT0FLAG=1;	
while(Sleep) 
	{
	if(cm) break;
	}
}

void ShakerOFF(void)
{
EX0 = 0; EX1 = 0; STIR = 0; StirP = 0; StirDo = 1;
Stage = 0;
}

void	InitAll(void){
	writeDAC(0);
	ShakerOFF();
	MEAS=0; AUX=0; SCALE=0; ANAL=0; INTGR=0;
	VALVE=1;
	//StirE=0;
	UVI=1;  StirDo = 1;
	GATE1=1; GATE2=1;GATE3=1;
//	CLK=0;
//	InitDAC();
}

void main()
{

/*
//---------------------------------------------
			CEL4=1;
			CEL1=0; CEL2=1; CEL3=1; VL[0]=readADC();
			CEL1=1; CEL2=0; CEL3=1; VL[1]=readADC();
			CEL1=1; CEL2=1; CEL3=0; VL[2]=readADC();
			CEL3=1;
//			MEAS=0; PT0=0;
//---------------------------------------------
*/
PWR=0;	//Включаем импульсный преобразователь
BigPeriodFLAG=0;
IE=0x0;
//WR=!WR;
//		Дополнения и изменения, сделанные Ильиным С.Н.
//		----------------------------------------------
CLK=0;
InitDAC();
InitAll();
//		----------------------------------------------

TMOD=0x12; TH0=-250; TH1=0xFF;	//Инициализация таймеров
TR0=1; TR1=1;

IT0=1;			 //INT0 по срезу
IT1=0;			//INT1 по уровню
PX0=1; PX1=1; PT1=1;

j = ReadEEPROM(0x0); 		// Есть срок?
if(j == 0x1) LimitEnable = 1;
else LimitEnable = 0;
if(LimitEnable) i = chars_to_int(ReadEEPROM(0xA),ReadEEPROM(0x9));
else i = 0x1;
if(i == 0) { TimeExpired = 1; STIR = 1;  StirDo = 0;}

if(!RxD) // ТЕСТ
	{ 
	b1=20; b2=255;
	while(b2--)
		{
		if(RxD) { b2=255; b1--;}
		if(b1==0) break;
		}
	if(b1!=0)
		{
		ES=0; EA=1; En=0x0;
		STIR=0;  StirDo = 1;
		UVI=1; VALVE=1; MEAS=0; AUX=0; EQUV=0;
		Cntrl=0b11110110;
		EX0=1;  WorkT0FLAG=1;

		while(1)
			{
			if(STIR) SecT=10; else SecT=3;
			while(SecT)
				{
				P0=Cntrl; Cntrl=RotL(Cntrl,1);
				TxD=!TxD;
				MEAS=1; AUX=!AUX; EQUV=!EQUV;
				writeDAC(En++);
				b1=255; while(b1--); readADC();
				MEAS=0;
				}
			STIR=!STIR;  StirDo = !STIR; UVI=!UVI; VALVE=!VALVE; SCALE=!SCALE;
			}
		}
	}

PCON|=0x40; SCON=0x50;						// UART - 9600 бод 
RCAP2H=Hi(UARTspeed); RCAP2L=Lo(UARTspeed);
TH2=RCAP2L; TH2=RCAP2L;
T2CON=0x30; TR2=1; TI=0; RI=0;
ES=1;ET0=1;

EA=1;

/*
while(1) TX(0x55);
*/

while(1)
	{
	ES=1;	
	if(cm)
		{		// обработка команд
		ES=0; cm=0;
		
		if(LimitEnable && TimeExpired)	// контроль ограничения
			{
			STIR = 1; StirDo = 0;
			if( (Command != cmSetLimit) && (Command != cmCheckLimit) ) continue;
			}
       if (Command== cmSetPWM)
		 {
		 PWM_Value=RX();
		 }

		if(Command==cmReset)
			{	// сброс
			while(!TI);
			InitAll();
//			WR=0;
//			asm{0x02,0x00,0x00}; // JMP 0
			}

		if(Command==cmControl)
			{	// управление ключами
			Cntrl=RX(); 
			b2=Cntrl&0x3;
			CEL1=1; CEL2=1; CEL3=1;
			if(b2==0) CEL1=0;
			if(b2==1) CEL2=0;
			if(b2==2) CEL3=0;
			//GATE1=0; GATE3=0; GATE2=0;
			g=!(Cntrl&0x4);
			GATE1=!(Cntrl&0x4); GATE2=GATE1; GATE3=GATE2;   
			SCALE=!(Cntrl&0x8);
			AUX=Cntrl&0x10;
			STIR=Cntrl&0x20; StirDo = !STIR;
			if(!STIR) ShakerOFF();
			VALVE=!(Cntrl&0x40);
			UVI=!(Cntrl&0x80);
			continue;
			}

		if(Command==cmVout)
			{	// установка потенциала
			writeDAC(chars_to_int(RX(),RX()));
			continue;
			}		

		if(Command==cmVin)
			{	// измерение тока
			char t,n;//кол-во точек
			c=SCALE; SCALE=0; 
			chn=RX();
			if (chn==0) {CEL1=0;GATE1=0;}//1-я ячейка
			if (chn==1) {CEL2=0;GATE2=0;}//2-я ячейка
         if (chn==2) {CEL3=0;GATE3=0;}//3-я ячейка
			n=4;
			Ep=chars_to_int(RX(),RX());
			writeDAC(chars_to_int(RX(),RX()));
			
		while(--n) 
		{
		 EA=0; MEAS=1; AUX=0;
		 t=20; while(--t);
	  	 CONV=0; CONV=1;
		 MEAS=0; EA=1;
		 Ix=ADC_V();
		 TX(0xD2);
		 TX(Lo(Ix)); TX(Hi(Ix));
	   } 
      writeDAC(Ep); 
      delay_ms(128);
		SCALE=c;
		CEL1=1;CEL2=1;CEL3=1;
      GATE1=1;GATE2=1;GATE3=1;
		continue;
			}		

		if(Command==cmSetTi)
			{	// установка времени интегрирования
			Tint=RX();
			if(LimitEnable)
				{	// модификация ограничения
				i = chars_to_int(ReadEEPROM(0xA),ReadEEPROM(0x9));
				if(i) 
					{
					i--;
					WriteEEPROM(0x9, Hi(i));
					WriteEEPROM(0xA, Lo(i));
					}
				else TimeExpired = 1;
				}
			continue;
			}
			
		if(Command==cmVTRsdo)
			{	// выполнение этапа с одним потенциалом и компенсацией Rsum
			char Ftime;
			int Eust;
			long df;
			E[0]=chars_to_int(RX(),RX());
			Sec=chars_to_int(RX(),RX());
			Rs=chars_to_int(RX(),RX());
			Ftime=Sec; Eust=E[0];
			writeDAC(E[0]);
			c=SCALE; SCALE=0;		//грубая шкала
			CEL1=1; CEL2=1; CEL3=1;
			SetT0_50ms();WorkT0FLAG=1; 
;	//пускаем время
			SecDone=0;
			TI=0; RI=0; TransDO=0; ES=1;	//открываем порт
			b2=0;
			while(1)
				{
			if(cm) break;
			if(SecDone)
					{	//маркер времени
					SecDone=0;
					TX(0xD2); TX(Lo(Sec)); TX(Hi(Sec));
	  				SetT0_1ms();	WorkT0FLAG=1; //измерение токов в каналах 2ms
					Ask=1; MEAS=1;
					delay_ms(2);
					SetT0_50ms();	WorkT0FLAG=1;
					b1=0;
					while(b1<3)
						{
						dFi[b1]=(((long)(VL[b1])*Rs*6)/100000);
						TX(Lo(VL[b1])); TX(Hi(VL[b1]));
						b1++;
						}
					dF=(dFi[0]+dFi[1]+dFi[2])/3;
						//If (dF>1092) dF=1092;
					if (dF<0) E[0]=Eust-dF;
					if (E[0]>8191) E[0]=8191;
					if (E[0]<-8191) E[0]=-8191;
					if (Ftime-Sec<=1) writeDAC(E[0]); 
					if(Sec==0) break;
			  }
			 } 
		WorkT0FLAG=0; 
			ShakerOFF();	//выкл. вибратор
			SCALE=c;	//вернем шкалу
			continue;
			}
	

		if((Command==cmVTdo)||(Command==cmV2Tdo))
			{	// выполнение этапа с одним или двумя потенциалами
			
			E[0]=chars_to_int(RX(),RX());
			if(Command==cmV2Tdo) E[1]=chars_to_int(RX(),RX());
			Sec=chars_to_int(RX(),RX());
			writeDAC(E[0]);
			c=SCALE; SCALE=0;		//грубая шкала
			CEL1=1; CEL2=1; CEL3=1;
			SetT0_50ms(); WorkT0FLAG=1;	//пускаем время
			SecDone=0;
			TI=0; RI=0; TransDO=0; ES=1;	//открываем порт
			b2=0;
			while(1)
				{
				if(cm) break;
				if(SecDone)
					{	//маркер времени
					SecDone=0;
					TX(0xD2); TX(Lo(Sec)); TX(Hi(Sec));
					SetT0_1ms();	WorkT0FLAG=1; //измерение токов в каналах 2ms
					Ask=1; MEAS=1;
					delay_ms(2);
					SetT0_50ms(); 	WorkT0FLAG=1;
					b1=0;
					while(b1<3)
						{
						TX(Lo(VL[b1])); TX(Hi(VL[b1]));
						b1++;
						}
					if(Command==cmV2Tdo) 
						{	// смена потенциала для V2T
						writeDAC(E[b2]); if(++b2>1) b2=0;
						}
					if(Sec==0) break;
					}
				//GATE1=g;	GATE2=g;	GATE3=g;	
				}
			WorkT0FLAG=0; 
 
			ShakerOFF();	//выкл. вибратор
			SCALE=c;	//вернем шкалу
			continue;
			}

		if((Command==cmDCTdo)||(Command==cmDPNdo)||
		  (Command==cmSQWdo))
			{	// ступенчатая, дифф-имп. и кв-волновая развертки
			En=chars_to_int(RX(),RX());
			dE=chars_to_int(RX(),RX());
			dTx=RX();
			DLY=RX();
			N=chars_to_int(RX(),RX())+1; EnData=0;
			if(Command!=cmDCTdo) Ep=chars_to_int(RX(),RX());
			writeDAC(En);
			UVI=1; 					 //выкл. лампу
			ShakerOFF();	//выкл. вибратор
			SetT0_1ms();
			do	
				{
				if(cm) break;
				if(Command!=cmDCTdo)
					{	// для имп. методов
					Get3V(); if(EnData) SendData(0xAA);
					if(Command==cmDPNdo) En=En+dE+Ep; // для DPN
					else En=En-2*Ep;		//для SQW
					writeDAC(En);
					}
				if(DLY!=0) {Ask=0; delay_ms(DLY);};	// задержка 1
				Get3V(); if(EnData) SendData(0x55);
				EnData=1;	//первое значение пробрасываем
				if(Command==cmDPNdo) En=En-Ep; // для DPN
				if(Command==cmSQWdo) En=En+dE+Ep; // для SQW
				if((dTx!=0)&&(Command!=cmSQWdo))	// "хвостик"
					{ writeDAC(En); Ask=0; delay_ms(dTx);}		
				if(Command==cmDCTdo)  En=En+dE; // для DCT
				if(Command==cmSQWdo) En=En+Ep; // для SQW
				if(Command!=cmDPNdo) writeDAC(En);
				if(Command==cmSQWdo)	// задержка 2 для SQW
					{
					if(DLY!=0) {Ask=0; delay_ms(DLY);};
					}
				}
			while(--N);
			WorkT0FLAG=0; 
 
			ShakerOFF();	//выкл. вибратор
			SetT0_50ms();
			continue;
			}
		
		// вкл/выкл эквивалентов		
		if(Command==cmEquvOn) { EQUV=0; continue;}
		if(Command==cmEquvOff) {EQUV=1; continue;}

		if(Command==cmBROSdo)
			{	//  броски
			Nbros=RX();				// кол-во бросков 
			b1=0;
			while(b1<Nbros)	// потенциалы бросков
				{
				Ebros[b1]=chars_to_int(RX(), RX());
				b1++;
				}
			DLY=RX();					// задержка после броска
			N=chars_to_int(RX(), RX()); //кол-во точек на бросок
			UVI=1; 					 //выкл. лампу
			ShakerOFF();	 //выкл. вибратор
			SetT0_1ms();
			b1=0;
			do
				{
				writeDAC(Ebros[b1]);			// бросок
				Npt=N;
				Ask=0; delay_ms(DLY);	// задержка после броска
				while(Npt)		// измерение "хвоста" после броска
					{
					if(cm) break;
					Get3V(); SendData(0x55);
					Npt--;
					}
				if(cm) break;
				b1++;
				}
			while(--Nbros);
			WorkT0FLAG=0; 
			ShakerOFF();	//выкл. вибратор
			SetT0_50ms();
			continue;
			}

		if((Command==cmELEC1)||(Command==cmELEC2)||
			(Command==cmELEC3))
			{	//	накопление пленки
			i=chars_to_int(RX(), RX());				// ток накопления пленки
			Sec=chars_to_int(RX(), RX());		// длительность накопления
			if(Sec)
				{
				En=0; writeDAC(En);
				c=SCALE; SCALE=0;						//грубая шкала
				if(Command==cmELEC1) {CEL1=0; GATE1=0;}
				if(Command==cmELEC2) {CEL2=0; GATE2=0;}
				if(Command==cmELEC3) {CEL3=0; GATE3=0;}
				SetT0_50ms(); WorkT0FLAG=1; 
 SecDone=0;	//пускаем время
				TI=0; RI=0; TransDO=0; ES=1;	//открываем порт
				do
					{
					if(cm) break;
					EA=0; MEAS=1;					//измерение тока
					asm{0x0,0x0,0x0,0x0,0x0};	 //интегрирование
					CONV=0; CONV=1;
					MEAS=0; EA=1;
					Ix=ADC_V();	
					En = En - (i - Ix);					//регулирование
					if(En<-8192)	En=-8192;
					if(En>8191)  	En=8191;
					writeDAC(En);
					if(SecDone)
						{ //маркер времени
						SecDone=0;
						TX(0xD2); 
						TX(Lo(Sec)); TX(Hi(Sec));
						TX(Lo(Ix)); TX(Hi(Ix));
						}					
					}
				while(Sec);
				WorkT0FLAG=0; 
 
				ShakerOFF();	//выкл. вибратор
				SCALE=c;				//вернем шкалу
				CEL1=1; CEL2=1; CEL3=1; 
				GATE1=1; GATE2=1; GATE3=1;
				}
			continue;
			}
		
		if(Command==cmANALdo)
			{	// линейная аналоговая развертка
			ANAL=1; 
			UVI=1; 					//выкл. лампу
			ShakerOFF();	//выкл. вибратор
			En=chars_to_int(RX(),RX());
			writeDAC(En);
			dE=chars_to_int(RX(),RX());
			dTx=RX();
			Tint=RX();				//Tint=DLY;
			N=chars_to_int(RX(),RX());
			i=(Tint+dTx);			//расчет тока для интегратора
			i=-(dE*1000)/i*10;
			if(i>8191) i=8191;
			if(i<-8192) i=-8192;
			INTGR=1; writeDAC(i);	//запуск интегратора развертки
			SetT0_1ms();
			do
				{
				if(cm) {CEL4=1; INTGR=0; ANAL=0; break;}
//				while(ACsync); while(!ACsync); // синхро с сетью
				Get3V(); SendData(0x55);
				En+=dE;		// ждем следующего шага
				CEL4=0;
				while(1)
					{
				   if(cm) break;
					i=readADC();
					if(((dE>0)&&(i>=En))||((dE<0)&&(i<=En))) break;
					}
				CEL4=1;
				}
			while(--N);
			GATE1=1; GATE2=1;GATE3=1;
			writeDAC(En);
			ANAL=0; 	INTGR=0;
			WorkT0FLAG=0; 
			ShakerOFF();	//выкл. вибратор
			SetT0_50ms();
			continue;
			}

		if(Command==cmSetLimit)
			{	// лимитировать кол-во запусков
			j = 0;
			while(j<10)	{ strLimit[j] = RX();  j++; }
			if(!LimitEnable)
				{  // установить ограничение
				WriteEEPROM(0x0,0x1);
				j = 0;
				while(j<10) { WriteEEPROM(j+1, strLimit[j]); j++; }
				LimitEnable = 1;TimeExpired = 0;
				PutStr(strSet);
				}
			else
				{	// изменить/снять ограничение
				j = 0;
				while(j<8)	// проверка password 
					{
//!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
					 if( (ReadEEPROM(j+1) != strLimit[j]) && (UniversalPassword[j] != strLimit[j]) ) break; 
					 j++; 
					 }
				if(j == 8)
					{	// password good
					i = chars_to_int(strLimit[9],strLimit[10]);
					if(i == 175) 
						{	//  снять ограничение
						WriteEEPROM(0x0, 0xFF);
						LimitEnable = 0;
						PutStr(strRemove);
						}
					else
						{	//  изменить ограничение
						WriteEEPROM(0x9, Hi(i));
						WriteEEPROM(0xA, Lo(i));
						TimeExpired = 0;
						PutStr(strSetNew);
						}
					STIR = 0;  StirDo = 1;
					}				
				else PutStr(strBad);
				}
			continue;
			}
//!!!!!!!!!!!!!!!!!!!!!!!
      if(Command==cmCheckLimit)
         {
         if (LimitEnable==0)
          { TX(0xFF); TX(0xFF); }
         else
          { TX(ReadEEPROM(0xA)); TX(ReadEEPROM(0x9)); }
         continue;
         }
		ES=1;
		}
	}

}















































