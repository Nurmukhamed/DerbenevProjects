//	MainLoop.c						   2005.04.29

/////////////////////////////////////////////////////////////////////////////

void	MainLoop(void)
{
while(1) {
CLRWDT();
Clock();
Keyboard();
Furnace_States();
Setting();
Calibration();
Calculation();

//---------------------------------------------------------------------------

if (State == WORK)
   {
   if (Key_On_Hit)
      {
      WorkState = HEAT;
      Error = 0;
      }
   if (Key_Off_Hit)
      {
      WorkState = STANDBY;
      Error = 0;
      x18 = 0;
      }
   }

if (State == WORK && WorkState != ERROR)
   {
   if (Key_U_Hit && SetPoint < 0x2656)
      {
      SetPoint += Step;
      Indicator_Flag = 1;
      }
   if (Key_D_Hit && SetPoint > 0x0CCD)
      {
      SetPoint -= Step;
      Indicator_Flag = 1;
      }
   }

//---------------------------------------------------------------------------

if (WorkState != HEAT)
   {
   RLY_Off;
   RLY_Cnt = 0;
   Thyristor_Enable = 0;
   }

if (WorkState == HEAT)
   {
   RLY_On;
   if (RLY_Cnt != 0xFF)
      {
      RLY_Cnt++;
      }
     else
      {
      Thyristor_Enable = 1;
      }
   }

//---------------------------------------------------------------------------

if (Indicator_Flag)	Indicator();

if (Indicator_Flag)	Lcd_Out();

Indicator_Flag = 0;

//---------------------------------------------------------------------------

if (WorkState == STANDBY)
   {
   Led_Red_On;
   Led_Green_Off;
   }

if (WorkState == HEAT)
   {
   Led_Red_Off;
   if (!Temperature_Ok && (Clock_Ticks & 0x80))	Led_Green_Off;
     else					Led_Green_On;
   }

if (WorkState == ERROR)
   {
   Led_Green_Off;
   if ((Clock_Ticks & 0x10))	Led_Red_Off;
     else			Led_Red_On;
   }

//---------------------------------------------------------------------------

Usart_Tx_Irq();

}}

/////////////////////////////////////////////////////////////////////////////
