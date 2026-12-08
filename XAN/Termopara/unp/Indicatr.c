//	Indicatr.c						   2005.04.24

/////////////////////////////////////////////////////////////////////////////

void	Init_Indicator(void)						// ??
{
for (i=0; i<10; i++)	Lcd_Digits[i] = 0x88;
Indicator_Flag = 1;
FtD_Digits[5] = 0;
}

/////////////////////////////////////////////////////////////////////////////

void	Indicator(void)							// Ok
{
if (State == WORK)
   {
   if (WorkState == ERROR)
      {
      Lcd_Digits[0] = 0x0a;
      Lcd_Digits[1] = 0x0f;
      Lcd_Digits[2] = 0x0f;
      Lcd_Digits[3] = 0x0f;
      Lcd_Digits[4] = 0x0a;
      Lcd_Digits[5] = Error;
      Lcd_Digits[6] = 0x0a;
      Lcd_Digits[7] = 0x0f;
      Lcd_Digits[8] = 0x0f;
      Lcd_Digits[9] = 0x0a;
      }
    else
      {
      FtD_Input = Fix_Mul(SetPoint, Thermo_Coeff);
      Fixed_to_Digits();
      Lcd_Digits[0] = 0x0a;
      Lcd_Digits[1] = FtD_Digits[2];
      Lcd_Digits[2] = FtD_Digits[3];
      Lcd_Digits[3] = FtD_Digits[4];
      FtD_Input = Fix_Mul(Temperature, Thermo_Coeff);
      Fixed_to_Digits();
      Lcd_Digits[4] = FtD_Digits[0];
      Lcd_Digits[5] = FtD_Digits[1];
      Lcd_Digits[6] = FtD_Digits[2];
      Lcd_Digits[7] = FtD_Digits[3];
      Lcd_Digits[8] = FtD_Digits[4];
      Lcd_Digits[9] = 0x0a;
      }
   }
}

/////////////////////////////////////////////////////////////////////////////
