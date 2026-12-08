//		Ram.h						   2005.08.04

/////////////////////////////////////////////////////////////////////////////
//
//			       === Bank 0 ===
//
//---------------------------------------------------------------------------
//				    ADC

static unsigned short		ADC_Irq_Cnt;		// 8200 ... 1
static union shortnum		ADC_Result;		//
static unsigned short 		u;			// 0 ... 0xFFC0
static unsigned short 		uu;			// 0 ... 0xFF00

static unsigned long		ADC_Line4;		// ADC
static unsigned long		ADC_Power4;		// ADC
static unsigned long		ADC_Thermo4;		// ADC
static union longnum 		Power_Wave;		// ADC
static union longnum		Line4;			// ADC
static union longnum		Power4;			// ADC
static union longnum		Thermo4;		// ADC

static unsigned char		Power_Cnt;		// ADC
static unsigned short 		Power_Target;		// ADC
static unsigned short 		Difference;		// ADC

static unsigned char		PWM_Cnt;		// ADC
static unsigned char		PWM_Target;		// ADC

static unsigned char		f[10];			// ADC
static unsigned short 		ff;			// ADC
static unsigned short 		NN0;

//---------------------------------------------------------------------------
//				Modes

static enum State		{ WORK, CALIBRATION, SETTING } State;
static enum WorkState		{ STANDBY, HEAT, ERROR } WorkState;
static enum SettingState	{ SET_STANDBY } SettingState;
static enum CalState		{ CAL_STANDBY = 88, CAL_END = 99 } CalState;

static enum SubState		{ NOTHING, KEY_L = 3, KEY_R, SETTING_L, SETTING_R,
				 KEY_LR, KEY_LR_LONG, OTHER} SubState;

//---------------------------------------------------------------------------

/////////////////////////////////////////////////////////////////////////////

static	bit			ADC_New_Results;
static	bit			Thyristor_Enable;	//
static	bit			Thyristor_On;		//

static	bit			New_Sign;		//
static	bit			Old_Sign;		//
static	bit			Zero_Flag;
static	bit			Indicator_Flag;
static	bit	bank1		ADC_Overflow;		//
static	bit	bank1		Overflow_Flag;		//
static	bit	bank1		Temperature_Ok;		//

/////////////////////////////////////////////////////////////////////////////
//
//			       === Bank 1 ===
//
//---------------------------------------------------------------------------
//				   Usart

static unsigned char	bank1	Usart_Tx_State;		// Usart, Calc
static unsigned char	bank1	Usart_Data;		// Usart
static unsigned char	bank1	Usart_Parity;		// Usart
static unsigned char	bank1	Send_Byte_Cnt;		// Usart

//---------------------------------------------------------------------------
//				 Indicator

static union shortnum	bank1	Word;			// eeprom
static unsigned char	bank1	addr;			// eeprom

static unsigned char	bank1	i;
static unsigned char	bank1	Lcd_Blink_Timer;
static unsigned char	bank1	Lcd_Digit;
static unsigned char	bank1	Lcd_Digits[10];
static unsigned char	bank1	Parameter;

//---------------------------------------------------------------------------
//				    FtD

static unsigned short	bank1	FtD_Temp;
static unsigned short	bank1	FtD_tmp;
static unsigned short	bank1	FtD_Input;
static unsigned char	bank1	FtD_Digits[6];
static unsigned char	bank1	RLY_Cnt;

//---------------------------------------------------------------------------

static unsigned short	bank1	Temperature_Old;
static unsigned short	bank1	y1;
static unsigned short	bank1	y2;

static unsigned char	bank1	Cal_Digit;
static unsigned char	bank1	Error;
static unsigned char	bank1	Error1_Cnt;
static unsigned char	bank1	Error2_Cnt;
static unsigned char	bank1	Error3_Cnt;

//---------------------------------------------------------------------------

static unsigned short	bank1	V[20];

#define		SetPoint	V[0]
#define		Step		V[1]
#define		Thermo_Coeff	V[2]
#define		k1		V[3]
#define		k2		V[4]
#define		CS		V[5]

#define		Line		V[6]
#define		Power		V[7]
#define		Thermo		V[8]
#define		Temperature	V[9]
#define		Delta_T		V[10]
#define		dT_dt		V[11]

#define		x1		V[12]
#define		x2		V[13]
#define		N0		V[14]
#define		N		V[15]
#define		Set_Power	V[16]
#define		WavePower	V[17]

#define		x18		V[18]
#define		Block_Cnt	V[19]

//---------------------------------------------------------------------------


/////////////////////////////////////////////////////////////////////////////
