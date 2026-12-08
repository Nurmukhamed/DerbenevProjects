//	Usart.c							   2005.04.14

/////////////////////////////////////////////////////////////////////////////

void	Init_Usart(void);	//
void	Usart_Tx_Irq(void);	//
void	Get_Parity(void);	//

/////////////////////////////////////////////////////////////////////////////

void	Get_Parity(void)
{
Usart_Parity  = Usart_Data;
if (Usart_Data & 0x02)	Usart_Parity++;
if (Usart_Data & 0x04)	Usart_Parity++;
if (Usart_Data & 0x08)	Usart_Parity++;
if (Usart_Data & 0x10)	Usart_Parity++;
if (Usart_Data & 0x20)	Usart_Parity++;
if (Usart_Data & 0x40)	Usart_Parity++;
if (Usart_Data & 0x80)	Usart_Parity++;
Usart_Parity &= 1;
}

/////////////////////////////////////////////////////////////////////////////

void	Init_Usart(void)
{
SPBRG = 0x0E;	//	baud rate = 19200 @ 18.432MHz (see table)
//BRGH = 0;	//	Low speed
SPEN = 1;	//	serial port enable             
SYNC = 0;	//	asynchronous mode               
TX9 = 1;	//	9 bits                           
RX9 = 1;	//	9 bits                          
TXEN = 1;	//	Tx enable                      
CREN = 1;	//	Rc enable

Usart_Tx_State = 0;

TXIF = 0;		//	Clear Irq Flags
RCIF = 0;		//	Clear Irq Flags
RCIE = 0;		//	NOT enable Reciver Irq
TXIE = 0;		//	NOT enable Transmitter Irq
//PEIE = 1;		//	Enable Periferal
Usart_Tx_State = 0;	//      For Send_Byte()
}

/////////////////////////////////////////////////////////////////////////////

void	Usart_Tx_Irq(void)					 // Interrupt
{
if (TXIF == 0)			return;
//---------------------------------------------------------------------------

if (Usart_Tx_State == 2)
   {
   IRP = 0;
   FSR = Send_Byte_Cnt;
   Usart_Data = INDF;			// get byte
   Send_Byte_Cnt++;
   }

if (Usart_Tx_State == 1)
   {
   Usart_Data = 0x00;			// marker
   Send_Byte_Cnt = &V[0];
   Block_Cnt++;
   Usart_Tx_State++;
   }

if (Usart_Tx_State == 0)
   {
   Usart_Data = 0xFF;			// spacer
   }

Get_Parity();
if (Usart_Parity == 1)	TX9D = 0;
  else			TX9D = 1;
TXREG = Usart_Data;			// send byte

if (Send_Byte_Cnt == 0xFF)
   {
   Usart_Tx_State = 0;			// end of block
   }
}

/////////////////////////////////////////////////////////////////////////////
