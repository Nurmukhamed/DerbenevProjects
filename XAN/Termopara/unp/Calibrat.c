//	Calibration.c						   2005.04.24

/////////////////////////////////////////////////////////////////////////////

void	Show(void)
{
Lcd_Digits[0] = 0x0a;
Lcd_Digits[1] = 0x0a;
Lcd_Digits[3] = 0x0a;
if (CalState < 9)
   {
   Lcd_Digits[2] = CalState + 1;
   }
  else
   {
   Lcd_Digits[1] = 1;
   Lcd_Digits[2] = CalState - 9;
   }

FtD_Input = V[CalState];
Fixed_to_Digits();
Lcd_Digits[4] = FtD_Digits[0];
Lcd_Digits[5] = FtD_Digits[1];
Lcd_Digits[6] = FtD_Digits[2];
Lcd_Digits[7] = FtD_Digits[3];
Lcd_Digits[8] = FtD_Digits[4];
Lcd_Digits[9] = FtD_Digits[5];
if (CalState < 5 && Lcd_Digits[5] == 0x0a)	Lcd_Digits[5] = 0;
}
   
/////////////////////////////////////////////////////////////////////////////

void	Calibration(void)
{
if (State != CALIBRATION)	return;		// if not calibration mode
if ((Clock_Flags & 0x40))	Indicator_Flag = 1;

//---------------------------------------------------------------------------

if (CalState == CAL_STANDBY)				// Calibration start
   {
   CalState = 0;
   Cal_Digit = 0;
   Show();
   }

// --------------------------------------------------------------------------

if (Cal_Digit == 0)
   {
   if (Key_U_Hit)
      {
      CalState++;
      if (CalState > 17)	CalState = 0;
      }
   if (Key_D_Hit)
      {
      CalState--;
      if (CalState == 0xFF)	CalState = 17;
      }
   Show();
   }

// --------------------------------------------------------------------------

if (Cal_Digit == 0 && CalState < 6 && Key_R_Hit)	// Edit start
   {
   Keyboard_Hits = 0;
   Cal_Digit = 5;
   Lcd_Digits[5] |= 0x80;
   }

// --------------------------------------------------------------------------

if (Cal_Digit && Key_L_Hit)
   {
   Keyboard_Hits = 0;
   Lcd_Digits[Cal_Digit] &= 0x7f;
   Cal_Digit--;
   if (Cal_Digit == 4)
      {
      Cal_Digit = 99;
      return;
      }
   Lcd_Digits[Cal_Digit] |= 0x80;
   }

if (Cal_Digit && Key_R_Hit)
   {
   Keyboard_Hits = 0;
   Lcd_Digits[Cal_Digit] &= 0x7f;
   Cal_Digit++;
   if (Cal_Digit == 10)
      {
      Cal_Digit = 99;
      return;
      }
   Lcd_Digits[Cal_Digit] |= 0x80;
   }

if (Cal_Digit == 99)					// Edit end
   {
   FtD_Digits[0] = 0;
   FtD_Digits[1] = Lcd_Digits[5];
   FtD_Digits[2] = Lcd_Digits[6];
   FtD_Digits[3] = Lcd_Digits[7];
   FtD_Digits[4] = Lcd_Digits[8];
   FtD_Digits[5] = Lcd_Digits[9];
   Digits_to_Fixed();
   V[CalState] = FtD_Input;
   Const_Write();
   Const_Read();
   Cal_Digit = 0;
   }

// --------------------------------------------------------------------------

if (Cal_Digit && Key_U_Hit)
   {
   Lcd_Digits[Cal_Digit]++;
   if (Lcd_Digits[Cal_Digit] == 0x8a) Lcd_Digits[Cal_Digit] = 0x80;
   }

if (Cal_Digit && Key_D_Hit)
   {
   Lcd_Digits[Cal_Digit]--;
   if (Lcd_Digits[Cal_Digit] == 0x7f) Lcd_Digits[Cal_Digit] = 0x89;
   }

if (Cal_Digit == 5)
   {
   if (Lcd_Digits[5] == 0x89) Lcd_Digits[5] = 0x81;
   if (Lcd_Digits[5] == 0x82) Lcd_Digits[5] = 0x80;
   }

// --------------------------------------------------------------------------

if (Cal_Digit == 0 && Key_L_Hit)      CalState = CAL_END;

// --------------------------------------------------------------------------

if (CalState == CAL_END)				// Calibration end
   {
   if (Keyboard_Status == 0)
      {
      CalState = CAL_STANDBY;
      State = WORK;
      }
   }
}

/////////////////////////////////////////////////////////////////////////////
