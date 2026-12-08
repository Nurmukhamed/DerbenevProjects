//	Setting.c						   2005.04.24

/////////////////////////////////////////////////////////////////////////////

void	Setting(void)
{
if (State != SETTING)		return;
if ((Clock_Flags & 0x40))	Indicator_Flag = 1;

//---------------------------------------------------------------------------

if (Lcd_Blink_Timer & 0x40)				// Timeout
   {
   State = WORK;
   SubState = NOTHING;
   SettingState = SET_STANDBY;
   Indicator_Flag = 1;
   return;
   }

//---------------------------------------------------------------------------

if (SettingState == SET_STANDBY)
   {
   FtD_Input = Fix_Mul(SetPoint, Thermo_Coeff);
   Fixed_to_Digits();
   Lcd_Digits[0] = 0x0a;
   Lcd_Digits[1] = FtD_Digits[2];
   Lcd_Digits[2] = FtD_Digits[3];
   Lcd_Digits[3] = FtD_Digits[4];
   Lcd_Blink_Timer = 0;

   if (SubState == SETTING_L)				// Setting start
      {
      SettingState = 3;
      Lcd_Digits[SettingState] |= 0x80;
      }

   if (SubState == SETTING_R)
      {
      SettingState = 1;
      Lcd_Digits[SettingState] |= 0x80;
      }
   }
//---------------------------------------------------------------------------

if (Key_L_Hit)
   {
   Lcd_Digits[SettingState] &= 0x7f;
   SettingState--;
   if (SettingState == 0)
      {
      SettingState = 9;
      return;
      }
   Lcd_Digits[SettingState] |= 0x80;
   }

if (Key_R_Hit)
   {
   Lcd_Digits[SettingState] &= 0x7f;
   SettingState++;
   if (SettingState == 4)
      {
      SettingState = 9;
      return;
      }
   Lcd_Digits[SettingState] |= 0x80;
   }

//---------------------------------------------------------------------------

if (Key_U_Hit)
   {
   Lcd_Digits[SettingState]++;
   if (Lcd_Digits[SettingState] == 0x8a) Lcd_Digits[SettingState] = 0x80;
   }

if (Key_D_Hit)
   {
   Lcd_Digits[SettingState]--;
   if (Lcd_Digits[SettingState] == 0x7f) Lcd_Digits[SettingState] = 0x89;
   }

//---------------------------------------------------------------------------

if (SettingState == 9)
   {
   if (Keyboard_Status == 0)				// Setting end
      {
      FtD_Digits[0] = 0;
      FtD_Digits[1] = 0;
      FtD_Digits[2] = Lcd_Digits[1];
      FtD_Digits[3] = Lcd_Digits[2];
      FtD_Digits[4] = Lcd_Digits[3];
      FtD_Digits[5] = 1;
      Digits_to_Fixed();
      if (FtD_Input > 0x2667)	FtD_Input = 0x2667;
      if (FtD_Input < 0x0667)	FtD_Input = 0x0667;
      SetPoint = Fix_Div(FtD_Input, Thermo_Coeff);
      Const_Write();
      Const_Read();
      State = WORK;
      SubState = NOTHING;
      SettingState = SET_STANDBY;
      Indicator_Flag = 1;
      }
   }
}
/////////////////////////////////////////////////////////////////////////////
