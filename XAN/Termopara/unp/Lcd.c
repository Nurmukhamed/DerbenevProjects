//	Lcd.c							   2004.10.05

/////////////////////////////////////////////////////////////////////////////

void	Lcd_Wait(void)
{
#asm
	nop
	nop
	nop		// 1.52 us for LCD
	nop
	nop
	nop
	nop
	nop
	nop
	nop		// 3.04 us for indicator
	nop
	nop
	nop
	nop		// 3.91 us with spare
#endasm
return;
}

/////////////////////////////////////////////////////////////////////////////

void	Lcd_Digit_Out(void)
{
LCD_C = 1;
LCD_D = 1;
Lcd_Wait();
Lcd_Digit &= 0x0F;
if (Lcd_Digit == 0x0A)	Lcd_Digit = 0x00;
  else
    if (Lcd_Digit == 0)	Lcd_Digit = 0x0A;

if (!(Lcd_Digit & 0x08))	LCD_D = 0;
if ( (Lcd_Digit & 0x08))	LCD_D = 1;
Lcd_Wait();
LCD_C = 0;
Lcd_Wait();
LCD_C = 1;

if (!(Lcd_Digit & 0x04))	LCD_D = 0;
if ( (Lcd_Digit & 0x04))	LCD_D = 1;
Lcd_Wait();
LCD_C = 0;
Lcd_Wait();
LCD_C = 1;

if (!(Lcd_Digit & 0x02))	LCD_D = 0;
if ( (Lcd_Digit & 0x02))	LCD_D = 1;
Lcd_Wait();
LCD_C = 0;
Lcd_Wait();
LCD_C = 1;

if (!(Lcd_Digit & 0x01))	LCD_D = 0;
if ( (Lcd_Digit & 0x01))	LCD_D = 1;
Lcd_Wait();
LCD_C = 0;
Lcd_Wait();
LCD_D = 0;
}

/////////////////////////////////////////////////////////////////////////////

//		Выводит на LCD-10 десять цифр из Lcd_Digits.
//		Если установлен старший бит, то цифра может блинкать.
//		Вызывается при необходимости обновить инфу
//		Частота блинканья = 1 Гц.

void	Lcd_Out(void)
{
LCD_C = 1;
LCD_D = 1;
Lcd_Wait();
for (i=0; i<10; i++)
    {
    Lcd_Digit = Lcd_Digits[i];
    if ((Lcd_Digit & 0x80) && (Lcd_Blink_Timer & 0x01))	Lcd_Digit = 0x0a;
    Lcd_Digit_Out();
    }
Lcd_Blink_Timer++;
}

/////////////////////////////////////////////////////////////////////////////
