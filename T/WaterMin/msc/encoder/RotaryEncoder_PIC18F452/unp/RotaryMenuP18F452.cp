#line 1 "C:/Evil Genius/MikroC/P18F452/Rotary Menu/RotaryMenuP18F452.c"
#line 1 "c:/evil genius/mikroc/p18f452/rotary menu/delay.h"


void DelaySub(unsigned int ms)

{
unsigned int i, j;
 for (i = 0; i < ms; i++)
 for (j = 0; j < ms; j++);


}

void Delay5ms()
{
Delay_ms(5);
}

void Delay10ms()
{
Delay_ms(10);
}

void Delay50ms()
{
Delay_ms(50);
}

void Delay100ms()
{
Delay_ms(100);
}

void Delay120ms()
{
Delay_ms(120);
}

void Delay1000ms()
{
Delay_ms(1000);
}

void Delay2000ms()
{
Delay_ms(2000);
}

void Delay2ms()
{
Delay_ms(2);
}
void Delay5us()
{
Delay_us(5);
}

void Delay10us()
{
Delay_us(10);
}

void Delay20us()
{
Delay_us(20);
}

void Delay30us()
{
Delay_us(30);
}
#line 1 "c:/evil genius/mikroc/p18f452/rotary menu/slcd.h"
#line 18 "c:/evil genius/mikroc/p18f452/rotary menu/slcd.h"
const sLCD_FIRST_ROW = 128;
const sLCD_SECOND_ROW = 192;
const sLCD_THIRD_ROW = 148;
const sLCD_FOURTH_ROW = 212;
const sLCD_CLEAR = 1;
const sLCD_RETURN_HOME = 2;
const sLCD_CURSOR_OFF = 12;
const sLCD_UNDERLINE_ON = 14;
const sLCD_BLINK_CURSOR_ON = 15;
const sLCD_MOVE_CURSOR_LEFT = 16;
const sLCD_MOVE_CURSOR_RIGHT = 20;
const sLCD_TURN_OFF = 0;
const sLCD_TURN_ON = 8;
const sLCD_SHIFT_LEFT = 24;
const sLCD_SHIFT_RIGHT = 28;


void Nybble(unsigned char LCDOut, unsigned char RS)

{
unsigned char i;
  PORTA.F5  = 0;
 for (i = 0; i < 6; i++)
 {
  PORTA.F4  = 1;
 Delay5us();
  PORTA.F4  = 0;
 }
 LCDOut = LCDOut | (1 << 5) | ((RS & 1) * (1 << 4));
 for (i = 0; i < 6; i++)
 {
 if (0 != (LCDOut & (1 << 5)))
  PORTA.F5  = 1;
 else
  PORTA.F5  = 0;
 LCDOut = LCDOut << 1;
  PORTA.F4  = 1;
 Delay5us();
  PORTA.F4  = 0;
 }
  PORTA.F5  = 1;
  PORTA.F5  = 1;
  PORTA.F5  = 0;
  PORTA.F5  = 0;

}


void sLCDWrite(unsigned char LCDData, unsigned char RSValue)

{
 Nybble((LCDData >> 4) & 0x0F, RSValue);
 Nybble(LCDData & 0x0F, RSValue);
 if ((0 == (LCDData & 0xFC)) && (0 == RSValue))
 Delay20us();
 else
 Delay20us();
}


void sLCD_Chr(unsigned char row, unsigned char col, unsigned char character)

{
 sLCDWrite((row + (col - 1)), 0);
 sLCDWrite(character, 1);
}


void sLCD_Chr_Cp(unsigned char character)

{
 sLCDWrite(character, 1);
}


void sLCD_Cmd(unsigned char instruction)

{
 sLCDWrite (instruction, 0);
}


void sMove_Cursor(unsigned char row, unsigned char col)

{
 sLCDWrite((row + (col - 1)), 0);
}


int NumtoChar(unsigned char val)
{
 unsigned char ch;
 if (val < 10)
 {
 ch = val + '0';
 }
 else
 {
 val = val - 10;
 ch = val + 'A';
 }
 return(ch);
}


void sResetLCD()

{
 sLCDWrite(0b00000001, 0);
 Delay5ms();
 sLCDWrite(0b00000110, 0);
 Delay5ms();
 sLCDWrite(0b00001100, 0);
 Delay5ms();
}


void sLCD_Out(unsigned char row, unsigned char col, const char s[])



{
 int i;
 sLCDWrite(row + (col - 1), 0);
 for (i = 0; s[i] != 0; i++)
 {
 sLCDWrite(s[i], 1);
 }
}

void sLCD_Outn(unsigned char row, unsigned char col, char *s)



{
 int i;
 sLCDWrite(row + (col - 1), 0);
 for (i = 0; s[i] != 0; i++)
 {
 sLCDWrite(s[i], 1);
 }
}



void sLCD_Out_Cp(const char s[])



{
 int i;

 for (i = 0; s[i] != 0; i++)
 {
 sLCDWrite(s[i], 1);
 }
}


void sLCDtoBCD(long int val, unsigned char digits)

{
 int d;
 unsigned char ch;

 if (digits == 5)
 {
 d = val/10000;
 ch = NumtoChar(d);
 sLCDWrite(ch, 1);
 }
 if (digits > 3)
 {
 val = val%10000;
 d = val/1000;
 ch = NumtoChar(d);
 sLCDWrite(ch, 1);
 }
 if (digits > 2)
 {
 val = val%1000;
 d = val/100;
 ch = NumtoChar(d);
 sLCDWrite(ch, 1);
 }
 if (digits > 1)
 {
 val = val%100;
 d = val/10;
 ch = NumtoChar(d);
 sLCDWrite(ch, 1);
 }
 if (digits == 1)
 {
 val = val%100;
 }
 d = val % 10;
 ch = NumtoChar(d);
 sLCDWrite(ch, 1);
}




void Init_sDisplay()
{
char i;
 for (i = 0; i < 3; i++)
 {
 Delay5ms();
 Nybble(3, 0);
 }
 Nybble(2, 0);
 Delay5ms();
}
#line 22 "C:/Evil Genius/MikroC/P18F452/Rotary Menu/RotaryMenuP18F452.c"
const char Message1[9] = "Select 1";
const char Message2[9] = "Select 2";
const char Message3[9] = "Select 3";
const char Message4[9] = "Select 4";
const char Message5[9] = "Menu 1  ";
const char Message6[9] = "Menu 2  ";
const char Message7[9] = "Menu 3  ";
const char Message8[9] = "Menu 4  ";
const char Message9[9] = "Count = ";
const char Message19[17] = "Rotary Enc Menu ";
const char Message20[17] = "by RCI PIC18F452";
const char Message99[17] = "                ";
unsigned char temp, counter;
unsigned char old[3], new[3], count[5], cursorpos, cursortemp;

char txt[4];

void Interrupt()
{
if (INTCON.F2 == 1)
 {

if ((PORTE & 0b00000010) ^ old[0] != 0)
 new[0] = PORTE & 0b00000010;
 if (new[0] > old[0])
 if ((PORTE & 0b00000001) == 1)
 {
 ++count[0];
 }
 else
 {
 --count[0];
 }
 old[0] = new[0];

 }
 INTCON.F2 = 0;
}

void main()
{
unsigned char i, j, k, n, z;
unsigned char m, h, cleararrow;

 ADCON1 = 0b00000100;
 PORTA = 0b00000000;
 PORTB = 0b00000000;
 PORTC = 0b00000000;
 PORTD = 0b00000000;
 PORTE = 0b00000000;
 TRISA = 0b00001111;
 TRISB = 0b00000000;
 TRISC = 0b10111111;
 TRISD = 0b11111111;
 TRISE = 0b00000111;
 T0CON = 0b11000000;
 INTCON = 0b10100000;
 INTCON.TMR0IE = 1;
 INTCON.TMR0IF = 0;
 n = 0;
 h = 1;
 m = 128;
 cleararrow = 128;
 count[0] = 1;



 for (i = 1; i < 5; i++)
 {
 count[i] = 0;
 }



 Init_sDisplay();
 sResetLCD();
 Delay2000ms();
start:

 sLCD_Out(sLCD_FIRST_ROW, 1, Message19);
 sLCD_Out(sLCD_SECOND_ROW, 1, Message20);
 Delay2000ms();
 sResetLCD();
 Delay120ms();


while (1 == 1)
 {


 sLCD_Out(sLCD_FIRST_ROW, 1, Message1);
 sLCD_Out(sLCD_SECOND_ROW, 1, Message2);
 sLCD_Out(sLCD_THIRD_ROW, 1, Message3);
 sLCD_Out(sLCD_FOURTH_ROW, 1, Message4);

 while ( PORTE.F2  == 1)
 {
 while ( PORTE.F2  == 0)
 {
 }

 cursorpos = count[0];
 if (cursorpos >= 4) cursorpos = 4;
 if (cursorpos < 2) cursorpos = 1;
 if (cursorpos == 1) m = sLCD_FIRST_ROW;
 if (cursorpos == 2) m = sLCD_SECOND_ROW;
 if (cursorpos == 3) m = sLCD_THIRD_ROW;
 if (cursorpos == 4) m = sLCD_FOURTH_ROW;
 if (cleararrow == m)
 {
 sLCD_Chr(m, 11, 127);
 goto loop;
 }

 sResetLCD();
 sLCD_Out(sLCD_FIRST_ROW, 1, Message1);
 sLCD_Out(sLCD_SECOND_ROW, 1, Message2);
 sLCD_Out(sLCD_THIRD_ROW, 1, Message3);
 sLCD_Out(sLCD_FOURTH_ROW, 1, Message4);
 sLCD_Chr(m, 11, 127);
 cleararrow = m;
loop:
 Delay120ms();
 cursortemp = cursorpos;
 }
 cursortemp = cursorpos;


 Delay120ms();
 Delay120ms();
 if (cursorpos == 1)
 {
 n = 1;
 count[0] = count[n];
 }
 if (cursorpos == 2)
 {
 n = 2;
 count[0] = count[n];
 }
 if (cursorpos == 3)
 {
 n = 3;
 count[0] = count[n];
 }
 if (cursorpos == 4)
 {
 n = 4;
 count[0] = count[n];
 }
 sResetLCD();

switch(n)
 {

 case 1:

 sLCD_Out(sLCD_FIRST_ROW, 1, Message5);
 while ( PORTE.F2  == 1)
 {

 z = count[0];
 count[n] = z;
 sLCD_Out(sLCD_SECOND_ROW, 1, Message9);
 sLCDtoBCD(z, 3);
 }
 while ( PORTE.F2  == 0)
 {
 }
 count[0] = cursortemp;
 sResetLCD();
 Delay120ms();
 n = 0;


 break;

 case 2:

 sLCD_Out(sLCD_FIRST_ROW, 1, Message6);
 while ( PORTE.F2  == 1)
 {

 z = count[0];
 count[n] = z;
 sLCD_Out(sLCD_SECOND_ROW, 1, Message9);
 sLCDtoBCD(z, 3);
 }
 while ( PORTE.F2  == 0)
 {
 }
 count[0] = cursortemp;
 sResetLCD();
 Delay120ms();
 n = 0;;

 break;

 case 3:

 sLCD_Out(sLCD_FIRST_ROW, 1, Message7);
 while ( PORTE.F2  == 1)
 {

 z = count[0];
 count[n] = z;
 sLCD_Out(sLCD_SECOND_ROW, 1, Message9);
 sLCDtoBCD(z, 3);
 }
 while ( PORTE.F2  == 0)
 {
 }
 count[0] = cursortemp;
 sResetLCD();
 Delay120ms();
 n = 0;

 break;

 case 4:

 sLCD_Out(sLCD_FIRST_ROW, 1, Message8);
 while ( PORTE.F2  == 1)
 {

 z = count[0];
 count[n] = z;
 sLCD_Out(sLCD_SECOND_ROW, 1, Message9);
 sLCDtoBCD(z, 3);
 }
 while ( PORTE.F2  == 0)
 {
 }
 count[0] = cursortemp;
 sResetLCD();
 Delay120ms();
 n = 0;

 break;


 default:
 z = 0;

 }
 }
}
