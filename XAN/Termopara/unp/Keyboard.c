//	Keyboard.c						   2003.10.25

/////////////////////////////////////////////////////////////////////////////
/*

Key_X_Hit == 1        -- Импульс в момент нажатия кнопки "X".
Key_X_Status == 1     -- Нажатость кнопки "X".
Keyboard_Status == 0  -- Ни одна кнопка не нажата.
Keyboard_Flags == 0   -- Ни одна кнопка не нажата.
Key_Multi == 1        -- Если одновременно нажаты несколько кнопок.
Key_Long == 1     -- Если нажата хотя бы одна и нет изменений более 2 секунд.

*/
/////////////////////////////////////////////////////////////////////////////

void	Init_Keyboard(void)							// ??
{
Keyboard_Timer = 0;
Clock_Flags |= 0x01;
Keyboard();
Keyboard_Timer = 0xff;
Keyboard_Timer2 = 0xff;
}

/////////////////////////////////////////////////////////////////////////////

void	Keyboard(void)							// Ok
{
Keyboard_Hits = 0;
if (!(Clock_Flags & 0x01))	return;			// 128 Hz

Keyboard_Input = 0;

if (!Key_U_Pin)		Key_U_Input   = 1;
if (!Key_D_Pin)		Key_D_Input   = 1;
if (!Key_L_Pin)		Key_L_Input   = 1;
if (!Key_R_Pin)		Key_R_Input   = 1;
if (!Key_On_Pin)	Key_On_Input  = 1;
if (!Key_Off_Pin)	Key_Off_Input = 1;

if (Keyboard_Tinkle != Keyboard_Input)
   {
   Keyboard_Tinkle = Keyboard_Input;
   Keyboard_Timer = 0x09;
   }

Key_Long = 0;
if (Keyboard_Timer2 == 0)	Key_Long = 1;
if (Keyboard_Timer2  > 0)	Keyboard_Timer2--;
if (Keyboard_Status == 0)	Keyboard_Timer2 = 0xff;	// two seconds

if (Keyboard_Timer == 0)	return;			// No event

Keyboard_Timer--;
if (Keyboard_Timer != 0)	return;			// Tinkle

// --------------------------------------------------------------------------

Keyboard_Hits  = ~Keyboard_Status;
Keyboard_Hits  &= Keyboard_Tinkle;
Keyboard_Status = Keyboard_Tinkle;
Keyboard_Timer2 = 0xff;

// --------------------------------------------------------------------------

if (Keyboard_Status == 0)	Key_Multi = 0;
Keyboard_Flags &= 0xf0;
if (Key_U_Status)		Keyboard_Flags++;
if ((Keyboard_Flags & 0x0e))	Key_Multi = 1;

Lcd_Blink_Timer = 0;
Indicator_Flag = 1;

// --------------------------------------------------------------------------
}

/////////////////////////////////////////////////////////////////////////////
