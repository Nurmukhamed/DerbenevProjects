//	ADC.c							   2005.04.21

/////////////////////////////////////////////////////////////////////////////

void	Init_ADC(void)
{
ADCON0 = 0b10000001;
//	    \\\\\\\\___ADON = On
//	     \\\\\\\___x
//	      \\\\\\___GO/~DOWN = Off
//	       \\\\\___Channel = #0
//		\\_____Clock = 1/8 (01 for 4 MHz, 10 for 16MHz)

ADCON1 = 0b00001000;
//	    \\\\\\\\___Ref+ = RA3
//	     \\\\\\\___Config = RA0,1,5, RE0,1,2 are analog
//	      \\\\\____Ref- = RA2
//	       \\\\____x
//	        \\_____ADCS2 - see pdf for pic16f87xA
//	         \_____Left justified

}

/////////////////////////////////////////////////////////////////////////////

void	ADC(void)
{
f[0] = ADC_Result.byte.hi;		// Line

ADC_Result.byte.hi = ADRESH;		// Read previous result (Thermo)
ADC_Result.byte.lo = ADRESL;

//---------------------------------------------------------------------------

ADGO = 1;				// Start convertion Ch0 - Line

ADC_Thermo4 += ADC_Result.word;		// Wait_1us();
CHS0 = 1;
CHS1 = 0;				// Select Channel 1
CHS2 = 0;
if (ADC_Result.word == 0 || ADC_Result.word == 0xFFC0) ADC_Overflow = 1;

ff  = f[3];
ff += f[4];
ff += f[5];
ff += f[6];
ff <<= 1;
ff += f[1];
ff += f[2];
ff += f[7];
ff += f[8];
ff <<= 1;
ff += f[0];
ff += f[2];
ff += f[4];
ff += f[5];
ff += f[7];
ff += f[9];
f[9] = f[8];
f[8] = f[7];
f[7] = f[6];
f[6] = f[5];
f[5] = f[4];
f[4] = f[3];
f[3] = f[2];
f[2] = f[1];
f[1] = f[0];						// 102 cycles
if (ff > 0x0EF1)		New_Sign = 1;
  else				New_Sign = 0;
Zero_Flag = 0;
							// 112 cycles (const)

		// Conversion requires 96 cycles

ADC_Result.byte.hi = ADRESH;		// Read new result (Line)
ADC_Result.byte.lo = ADRESL;

u = ADC_Result.word;
u ^= 0x8000;
ADC_Line4 += uu;
if (ADC_Result.word == 0 || ADC_Result.word == 0xFFC0) ADC_Overflow = 1;
uu = 0;
							// 144 cycles (const)

		// Between next start must be 164 cycles.

ADGO = 1;				// Start convertion Ch1 - Temperature

//---------------------------------------------------------------------------

if ((u & 0x8000))	u = -u;

CHS0 = 0;				// Select Channel 0
CHS1 = 0;
CHS2 = 0;

if ((u & 0x0040))	uu += u;	uu >>= 1;
if ((u & 0x0080))	uu += u;	uu >>= 1;
if ((u & 0x0100))	uu += u;	uu >>= 1;
if ((u & 0x0200))	uu += u;	uu >>= 1;
if ((u & 0x0400))	uu += u;	uu >>= 1;
if ((u & 0x0800))	uu += u;	uu >>= 1;
if ((u & 0x1000))	uu += u;	uu >>= 1;
if ((u & 0x2000))	uu += u;	uu >>= 1;
if ((u & 0x4000))	uu += u;

if (Thyristor_On)
   {
   ADC_Power4 += uu;
   Power_Wave.word4 += uu;
   }

PWM_Cnt--;
if (PWM_Cnt == 0)	PWM_Cnt = 90;

if (Old_Sign != New_Sign)
   {
   Old_Sign = New_Sign;
   PWM_Cnt = 84;
   Zero_Flag = 1;			// Zero Crossing Flag
   }

Zero_Off;
if (PWM_Cnt == 5)
   {
   Thyristor_On = 0;
   Zero_On;
   }

if (Zero_Flag)
   {
   Power_Cnt++;
   Power_Cnt &= 3;
   if (!Power_Cnt)
      {
      Power_Wave.word4 >>= 11;
      Difference = Power_Wave.word2.lo - Power_Target;
      if ( (Difference & 0x8000))	PWM_Target++;
      if (!(Difference & 0x8000))	PWM_Target--;
      if (PWM_Target > 75)		PWM_Target = 75;
      if (PWM_Target < 7)		PWM_Target = 7;
      WavePower = Power_Wave.word2.lo;
      Power_Wave.word4 = 0;
      }
   }

if (!Thyristor_Enable)	{ Difference = 0; PWM_Target = 5; }

PWM_Off;
if (Thyristor_Enable && PWM_Cnt == PWM_Target && PWM_Cnt > 9)
   {
   Thyristor_On = 1;
   PWM_On;
   }
							// >= 164 + 96 cycles
//---------------------------------------------------------------------------

ADC_Irq_Cnt--;
if (ADC_Irq_Cnt == 0)					// plus 43 cycles
   {
//   ADC_Irq_Cnt = 16400;
//   ADC_Irq_Cnt = 32800;
   ADC_Irq_Cnt = 33010;
   Line4.word4 = ADC_Line4;		ADC_Line4 = 0;
   Power4.word4 = ADC_Power4;		ADC_Power4 = 0;
   Thermo4.word4 = ADC_Thermo4;	ADC_Thermo4 = 0;
   Overflow_Flag = ADC_Overflow;
   ADC_Overflow = 0;
   ADC_New_Results = 1;				       // Set New Result Flag
   }
}

/////////////////////////////////////////////////////////////////////////////
