//	States.c						   2005.04.25

/////////////////////////////////////////////////////////////////////////////

void	Furnace_States(void)
{
if (State == WORK)
   {
// --------------------------------------------------------------------------

//   if (WorkState == STANDBY)
//      {
      if (Key_L_Status)			SubState = KEY_L;
      if (Key_R_Status)			SubState = KEY_R;
//      }

   if (SubState == KEY_L)
      {
      if (Key_R_Status)			SubState = KEY_LR;
      if (Keyboard_Status == 0)
         {
					SubState = SETTING_L;
					State = SETTING;
         }
      }

   if (SubState == KEY_R)
      {
      if (Key_L_Status)			SubState = KEY_LR;
      if (Keyboard_Status == 0)
         {
					SubState = SETTING_R;
					State = SETTING;
					Lcd_Blink_Timer = 0;   	
         }
      }

// --------------------------------------------------------------------------

   if (SubState == KEY_LR)
      {
      if (Key_Long)			SubState = KEY_LR_LONG;
      if (Keyboard_Status == 0)		SubState = NOTHING;
      }

   if (SubState == KEY_LR_LONG)
      {
      if (Keyboard_Status == 0)
         {
					SubState = NOTHING;
					State = CALIBRATION;   	
         }
      }

// --------------------------------------------------------------------------
   }
}

/////////////////////////////////////////////////////////////////////////////
