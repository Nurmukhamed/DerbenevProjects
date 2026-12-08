//	SendByte.c						   2003.10.23

/////////////////////////////////////////////////////////////////////////////
/*
	“ип блока один единственный.
	ћежду блоками посылаютс€ 0xFF, маркер начала блока = 0x00.
	ѕосле маркера посылаютс€ пары байтов массива V[23].

*/
/////////////////////////////////////////////////////////////////////////////

				// From interrupt
void	Send_Byte(void)							// Ok
{
if (Usart_Tx_State == 0)			// Wait state
   {
   Usart_Data = 0XFF;
   return;
   }

//---------------------------------------------------------------------------

if (Usart_Tx_State == 1)			// Marker
   {
   Tx_lo_hi = 0;
   Tx_index = 0;
   Usart_Data = 0;
   Usart_Tx_State++;
   return;
   }

//---------------------------------------------------------------------------

if (Tx_lo_hi)				// Send second byte
   {
   Usart_Data = Tx_byte.byte.hi;		// high byte
   Tx_lo_hi = 0;
   Tx_index++;
   if (Tx_index > 34)
      {
      Tx_index = 0;
      Usart_Tx_State = 0;
//      ADC_New_Done = 1;
      }
   return;
   }

//---------------------------------------------------------------------------

Tx_byte.word = V[Tx_index];

/*
if (Tx_index == 0)	Tx_byte.word = V[0];
if (Tx_index == 1)	Tx_byte.word = V[1];
if (Tx_index == 2)	Tx_byte.word = V[2];
if (Tx_index == 3)	Tx_byte.word = V[3];
if (Tx_index == 4)	Tx_byte.word = V[4];
if (Tx_index == 5)	Tx_byte.word = V[5];
if (Tx_index == 6)	Tx_byte.word = V[6];
if (Tx_index == 7)	Tx_byte.word = V[7];
if (Tx_index == 8)	Tx_byte.word = V[8];
if (Tx_index == 9)	Tx_byte.word = V[9];
if (Tx_index == 10)	Tx_byte.word = V[10];
if (Tx_index == 11)	Tx_byte.word = V[11];
if (Tx_index == 12)	Tx_byte.word = V[12];
if (Tx_index == 13)	Tx_byte.word = V[13];
if (Tx_index == 14)	Tx_byte.word = V[14];
if (Tx_index == 15)	Tx_byte.word = V[15];
if (Tx_index == 16)	Tx_byte.word = V[16];
if (Tx_index == 17)	Tx_byte.word = V[17];
if (Tx_index == 18)	Tx_byte.word = V[18];
if (Tx_index == 19)	Tx_byte.word = V[19];
if (Tx_index == 20)	Tx_byte.word = V[20];
if (Tx_index == 21)	Tx_byte.word = V[21];
if (Tx_index == 22)	Tx_byte.word = V[22];
if (Tx_index == 23)	Tx_byte.word = V[23];
if (Tx_index == 24)	Tx_byte.word = V[24];
if (Tx_index == 25)	Tx_byte.word = V[25];
if (Tx_index == 26)	Tx_byte.word = V[26];
if (Tx_index == 27)	Tx_byte.word = V[27];
if (Tx_index == 28)	Tx_byte.word = V[28];
if (Tx_index == 29)	Tx_byte.word = V[29];
if (Tx_index == 30)	Tx_byte.word = V[30];
if (Tx_index == 31)	Tx_byte.word = V[31];
if (Tx_index == 32)	Tx_byte.word = V[32];
if (Tx_index == 33)	Tx_byte.word = V[33];
*/

Usart_Data = Tx_byte.byte.lo;		// low byte
Tx_lo_hi = 1;
}

/////////////////////////////////////////////////////////////////////////////
