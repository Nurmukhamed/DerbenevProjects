//	Calc.c							   2005.08.04

/////////////////////////////////////////////////////////////////////////////
/*

  Изменения:
  1. Расширен до 5 градусов "хороший" диапазон (когда светодиод не мигает).
  2. В "хорошем" диапазоне максимальная мощность ограничена величиной 2*N0.
  3. Изменён пик на 16ф877

*/
/////////////////////////////////////////////////////////////////////////////

void	Calculation(void)
{
if (!ADC_New_Results)	return;

ADC_New_Results = 0;
if (State == WORK)	Indicator_Flag = 1;
Usart_Tx_State = 1;

//---------------------------------------------------------------------------

Line = Line4.word2.hi;
Fix_Sqrt(Line);
Line = FixMul(0x120B);

Power = Power4.word2.hi;
Power = Fix_Div(Power, 0x2472);

Thermo4.word4 <<= 1;			// up to 0xFE000000
Thermo = Thermo4.word2.hi;

Thermo_Function();			// 1.0000 = 500 C

if (Temperature == 0x8000)		// Bad Temperature

   			Error1_Cnt++;
 else
   if (Error1_Cnt)	Error1_Cnt--;

if (Error1_Cnt > 30)	Error1_Cnt = 30;

if (Error1_Cnt > 16)
   {
   Error = 1;
   x18 |= 0x0001;
   WorkState = ERROR;
   }

if (Temperature == 0x8000)
   {
   return;
   }

//---------------------------------------------------------------------------

dT_dt = Temperature - Temperature_Old;
Temperature_Old = Temperature;
Temperature >>= 1;			// 0.5000 = 500 C

Delta_T = Temperature - SetPoint;

Temperature_Ok = 0;
if (!(Delta_T & 0x8000) && Delta_T < 0x0050)	Temperature_Ok = 1;
if ( (Delta_T & 0x8000) && Delta_T > 0xFFB0)	Temperature_Ok = 1;

//

if (Temperature_Ok)
   {
   if ((Delta_T & 0x8000))	N0 += 0x0008;
     else			N0 -= 0x0008;
   }
  else
   {
   if ((Delta_T & 0x8000))	N0 += 0x0040;
     else			N0 -= 0x0040;
   }

if ((N0 & 0x8000))	N0 = 0;
if (N0 > SetPoint)	N0 = SetPoint;
if (!Thyristor_Enable)	N0 = 0;

//	N = - 256 * k1 * (2 * dT * T0 + k2 * dT_dt / T0);

x1 = Fix_Mul(Delta_T, SetPoint);
x1 <<= 1;

Fix_Div(dT_dt, SetPoint);
x2 = FixMul(k2);

N = - x2 - x1;
N = Fix_Mul(N, k1);

//

if (!(N & 0x8000) && N > 0x0040) N = 0x0040;
if ( (N & 0x8000) && N < 0xFFC0) N = 0xFFC0;
N <<= 8;
N += N0;
if ((N & 0x8000))	N = 0;
if ((N & 0x4000))	N = 0x4000;
NN0 = N0;
NN0 <<= 1;
if ((NN0 & 0x8000))	NN0 = 0x7FFF;
if (Temperature_Ok && N > NN0)	N = NN0;

//

Set_Power = Fix_Mul(N, 0x0CCC);
Power_Target = Set_Power;

//---------------------------------------------------------------------------

if ( Thyristor_Enable &&		// Heat enabled
     N == 0x4000 &&			// Power = max
     Temperature < SetPoint &&		// Temp is low
    !(dT_dt & 0xFFE0))			// Speed is too low (< 0.79)

   			Error2_Cnt++;
 else
   if (Error2_Cnt)	Error2_Cnt--;

if (Error2_Cnt > 30)	Error2_Cnt = 30;

if (Error2_Cnt > 16)
   {
   Error = 2;
   x18 |= 0x0002;
   WorkState = ERROR;
   }

//

if ( Temperature > SetPoint &&		// Temp is high
    !(dT_dt & 0x8000))			// Speed is positive

   			Error3_Cnt++;
 else
   if (Error3_Cnt)	Error3_Cnt--;

if (Error3_Cnt > 30)	Error3_Cnt = 30;

if (Error3_Cnt > 16)
   {
   Error = 3;
   x18 |= 0x0004;
   WorkState = ERROR;
   }

//---------------------------------------------------------------------------
}

/////////////////////////////////////////////////////////////////////////////
