//	Usart.c							   1999-09-14

/////////////////////////////////////////////////////////////////////////////

void	Init_Usart(void);	//
void	Usart_Tx_Irq(void);	//
void	Usart_Rc_Irq(void);	//
void	Get_Parity(void);	//
void	Send_Byte(void);

/////////////////////////////////////////////////////////////////////////////

#define	RC9D	0
#define	TX9D	0

/////////////////////////////////////////////////////////////////////////////

void	Init_Usart(void)
{
SPBRG = 0x0c;	//	baud rate = 19200 @ 16MHz (see table)
TXSTA.BRGH = 0;	//	Low speed
TXSTA.SYNC = 0;	//	asynchronous mode               
RCSTA.SPEN = 1;	//	serial port enable             
TXSTA.TX89 = 1;	//	9 bits                           
RCSTA.RC89 = 1;	//	9 bits                          
TXSTA.TXEN = 1;	//	Tx enable                      
RCSTA.CREN = 1;	//	Continuous receive enable

PIE1.RCIE = 1;		//	Eenable Reciver Irq
PIE1.TXIE = 0;		//	NOT enable Transmitter Irq
INTCON.PEIE = 1;	//	Enable Periferal
}

/////////////////////////////////////////////////////////////////////////////

void	Usart_Tx_Irq(void)					 // Interrupt
{
Send_Cnt++;				// Prepare byte to send.
Usart_Data = Send_Cnt;

// if (TXSTA.TRMT == 0)	Error_Cnt++;

Get_Parity();
if (Usart_Parity == 1)	TXSTA.TX9D = 0;
  else			TXSTA.TX9D = 1;
TXREG = Usart_Data;
}

/////////////////////////////////////////////////////////////////////////////

void	Usart_Rc_Irq(void)					 // Interrupt
{
Rc_Status = RCSTA;
if (Rc_Status & 4)	Error_Cnt++;
//if (Rc_Status & 6)
//   {
//   RCSTA.CREN = 0;
//   RCSTA.CREN = 1;
//   }

Rc_Status &= 1;

Received = RCREG;
Usart_Data = Received;
Get_Parity();

if (Usart_Parity == Rc_Status)	Error_Cnt++;
}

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
