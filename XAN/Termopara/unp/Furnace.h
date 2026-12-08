//	Furnace.h						   2005.03.01

/////////////////////////////////////////////////////////////////////////////

//		Prototypes

void	Usart_Tx_Irq(void);
void	Init_Ports(void);
void	Init_Datas(void);
void	Init_ADC(void);
void	ADC(void);
void	Calculation(void);
int	EE_Read(void);
void	EE_Write(unsigned char data);
void	Const_Read(void);
void	Const_Write(void);
void	Setting(void);
void	Furnace_States(void);
void	Calibration(void);
void	Calculation(void);
void	Indicator(void);
void	Lcd_Out(void);
void	Fixed_to_Digits(void);
void	Digits_to_Fixed(void);

/////////////////////////////////////////////////////////////////////////////

//		Constants

/////////////////////////////////////////////////////////////////////////////

//		Defines

#define	INTERRUPT_ENABLE	GIE = 1
#define	INTERRUPT_DISABLE	GIE = 0

/////////////////////////////////////////////////////////////////////////////

//		Struct definition

struct	words
{
unsigned short	lo, hi;
};

union	longnum
{
struct	words	word2;
unsigned long	word4;
};

//-----------------------------

struct	bytes
{
unsigned char	lo, hi;
};

union	shortnum
{
struct	bytes	byte;
unsigned short	word;
};

//-----------------------------

struct	bits
{
unsigned	b0:1, b1:1, b2:1, b3:1, b4:1, b5:1, b6:1, b7:1;
};

union	flags
{
struct	bits	bits;
unsigned char	flags;
};

/////////////////////////////////////////////////////////////////////////////

