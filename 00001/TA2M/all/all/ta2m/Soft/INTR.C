#include <reg8252.h>
#include "ports.h"


#define BufSize 100
#define MaxPeriod 35000		//max период колебаний вибратора     25000
#define SleepTime 15000		//мертвое время после импульса          8000     (было 10000)
#define MinPulse  100				//(было 100)min ширина импульса поддергивания   100
#define MaxPulse 8500			//(было 8500)max ширина импульса поддергивания   4000
#define AmpStep 40             //40
#define T_50ms 0xFFFF-50000
#define T_1ms 	 0xFFFF-1000

//--определены в misc.a51--
extern char Lo(int);
extern char Hi(int);
extern int readADC(void);
extern int chars_to_int(char,char);

bit cm=0, T0mode=0, SecDone=0, Ask=0, BigPulse=0;
unsigned char Command=0, Stage=0;
unsigned char  Tik=20, SecT=0, Sleep=0;
unsigned int Sec=0;
unsigned int PulseWidth=800;		//импульс вибратора в мкс
unsigned int WaitTime;						//время ожидания INTR0 в мкс

int VL[3];
bit BigPeriodFLAG;

char TransCnt=0;
idata char TransBuf[BufSize];
char *TransPtr1=TransBuf, *TransPtr2=TransBuf;
bit TransDO;

char RX(void);
void TX(char);
void Shaker(void);
void SetT0_50ms(void);
void SetT0_1ms(void);
//для вибратора---------------
bit WorkT0FLAG;
char TC0_Cnt;
unsigned char PWM_Cnt;
unsigned char PWM_Value =1;
//-----------------------------


void TIMER0(void) interrupt 1 using 2
{
if(!StirDo)
{
PWM_Cnt+=3;
if ( (PWM_Cnt&0x3F)<PWM_Value) PWM=1; else PWM=0;
}
if (WorkT0FLAG)
{
--TC0_Cnt;
if ( (BigPeriodFLAG)&&(TC0_Cnt==2)&&(Sleep==1) ) PWR=1;		//Выключаем импульсный преобразователь за 0.5мс до конца интегрирования
if (TC0_Cnt==0)
{
if(!T0mode)
  {
			//подготовительные этапы
 	TC0_Cnt=200;     //было 80
//	TH0=Hi(T_50ms); TL0=Lo(T_50ms);
	if(--Tik==0)
		{		//здесь бываем 1 раз в сек.
		Tik=20;
		if(SecT) SecT--;
		Sec--;
		SecDone=1;
		}
	}
	
else
	{			//измерение (развертка)
   TC0_Cnt=4;
   if (Sleep&0x70) BigPeriodFLAG=1;
	if(--Sleep==0)
		{		//конец интегрирования
//		ET0=0;
      WorkT0FLAG=0;
		if(Ask)
			{
			CEL4=1;
			CEL1=0; CEL2=1; CEL3=1; VL[0]=readADC();
			CEL1=1; CEL2=0; CEL3=1; VL[1]=readADC();
			CEL1=1; CEL2=1; CEL3=0; VL[2]=readADC();
			CEL3=1;
			MEAS=0;// PT0=0; PX0=1; PX1=1; PT1=1;
			PWR=0;	//Включаем импульсный преобразователь
			BigPeriodFLAG=0;
		}
   }
 }
}	
}
}

void INTR0(void) interrupt 0 using 1
{
EX0=0; IE0=0;
Stage=0;
Shaker();
}

void INTR1(void) interrupt 2
{
EX1=0; IE1=0;
BigPulse=1;
}

void TIMER1(void) interrupt 3 using 1
{
Shaker();
}

void Shaker(void)	//резонансный вибратор 
{
unsigned int W;
TR1=0;
if(Stage==3)		//время истекло - пинаем принудительно
	{								
	EX0=0; EX1=0; BigPulse=0;
	Stage=0;
	}
if(Stage==0)		//импульс поддергивания PulseWidth мкс
	{
	if(BigPulse) 
		{
		if(PulseWidth>=MinPulse)	PulseWidth-=PulseWidth/40;
		}
	else 
		{
		if(PulseWidth<=MaxPulse)	PulseWidth+=PulseWidth/40;
		}
	W=0xFFFF-PulseWidth;
	TH1=Hi(W); TL1=Lo(W);
	StirP=1;
	EX0=0; EX1=0;
	}
if(Stage==1)		//пауза SleepTime мкс
	{
	StirP=0;
	W=0xFFFF-SleepTime+PulseWidth;
	TH1=Hi(W); TL1=Lo(W);
	EX0=0; EX1=0;
	}
if(Stage==2)		//ждем INT0 и INT1
	{						
	WaitTime=MaxPeriod-PulseWidth-SleepTime;
	W=0xFFFF-WaitTime;
	TH1=Hi(W); TL1=Lo(W);
	BigPulse=0;
	EX0=1; IE0=0;
	EX1=1; IE1=0;
	}
if(++Stage>3) Stage=0;
TR1=1;	
}

void UART(void) interrupt 4 using 2
{
ES=0;  
if(RI)
	{
	Command=RX();
	if (Command!=0x97) 
	{
	TI=0;
	SBUF=Command;
	TransDO=1;
	cm=1;
	}
	else
	{
	PWM_Value=RX();  Command=0;
	}
	}
else
	{
	TI=0;
	if(TransCnt==0) TransDO=0;
	else
		{
		SBUF=*TransPtr1; TransDO=1;
		if(++TransPtr1>=TransBuf+BufSize) TransPtr1=TransBuf;
	        TransCnt--;
		}
	}	 
ES=1;
}

void TX(char Data)
{
ES=0;
*TransPtr2=Data;
if(++TransPtr2>=TransBuf+BufSize) TransPtr2=TransBuf;
TransCnt++;
if(!TransDO) TI=1;
ES=1;
}

char RX(void)
{
while(!RI);
RI=0;
return SBUF;
}

void SetT0_50ms(void)
{
TR0=0;
TC0_Cnt=200;  //было 80
//TH0=Hi(T_50ms); TL0=Lo(T_50ms);
T0mode=0;
TL0=-250; TF0=0;
TR0=1;
}

void SetT0_1ms(void)
{
TR0=0;
TC0_Cnt=4;
//TH0=Hi(T_1ms); TL0=Lo(T_1ms);
T0mode=1;
TL0=-250; TF0=0;
TR0=1;
} 






