//	FtD.c							   2002-03-02

/////////////////////////////////////////////////////////////////////////////
/*

FtD Превращает число с фиксированной точкой (-1.9999...+1.9999) в шесть цифр.
DtF ...

*/
/////////////////////////////////////////////////////////////////////////////

void	Digits_to_Fixed(void)
{
FtD_Input = 0X21CC;

if (FtD_Digits[5] & 0x01)	FtD_Input += 0x346E;
FtD_Input >>= 1;
if (FtD_Digits[5] & 0x02)	FtD_Input += 0x346E;
FtD_Input >>= 1;
if (FtD_Digits[5] & 0x04)	FtD_Input += 0x346E;
FtD_Input >>= 1;
if (FtD_Digits[5] & 0x08)	FtD_Input += 0x346E;

if (FtD_Digits[4] & 0x01)	FtD_Input += 0x4189;
FtD_Input >>= 1;
if (FtD_Digits[4] & 0x02)	FtD_Input += 0x4189;
FtD_Input >>= 1;
if (FtD_Digits[4] & 0x04)	FtD_Input += 0x4189;
FtD_Input >>= 1;
if (FtD_Digits[4] & 0x08)	FtD_Input += 0x4189;

if (FtD_Digits[3] & 0x01)	FtD_Input += 0x51EB;
FtD_Input >>= 1;
if (FtD_Digits[3] & 0x02)	FtD_Input += 0x51EB;
FtD_Input >>= 1;
if (FtD_Digits[3] & 0x04)	FtD_Input += 0x51EB;
FtD_Input >>= 1;
if (FtD_Digits[3] & 0x08)	FtD_Input += 0x51EB;

if (FtD_Digits[2] & 0x01)	FtD_Input += 0x6667;
FtD_Input >>= 1;
if (FtD_Digits[2] & 0x02)	FtD_Input += 0x6667;
FtD_Input >>= 1;
if (FtD_Digits[2] & 0x04)	FtD_Input += 0x6667;
FtD_Input >>= 1;
if (FtD_Digits[2] & 0x08)	FtD_Input += 0x6667;
FtD_Input >>= 1;

if (FtD_Digits[1] & 0x01)	FtD_Input += 0x4000;
if (FtD_Digits[1] & 0x02)	FtD_Input += 0x8000;
}

/////////////////////////////////////////////////////////////////////////////

void	Fixed_to_Digits__(void)
{
FtD_tmp <<= 1;
if (FtD_Input >= 0x6666)
    {
    FtD_Input -= 0x6666;
    FtD_tmp++;
    }
}

//---------------------------------------------------------------------------

void	Fixed_to_Digits_(void)
{
FtD_tmp = 0;
Fixed_to_Digits__();
FtD_Input <<= 1;
Fixed_to_Digits__();
FtD_Input <<= 1;
Fixed_to_Digits__();
FtD_Input <<= 1;
Fixed_to_Digits__();
FtD_Temp = FtD_Input;
FtD_Temp >>= 2;
FtD_Input += FtD_Temp;
}

//---------------------------------------------------------------------------

void	Fixed_to_Digits(void)
{
FtD_Digits[0] = 0x0a;
FtD_tmp = 0;
if (FtD_Input & 0x8000)
   {
   FtD_Input = -FtD_Input;
   FtD_Digits[0] = 0x0f;
   }

if (FtD_Input & 0x8000)
   {
   FtD_Digits[0] = 0x0f;
   FtD_Digits[1] = 0x0f;
   FtD_Digits[2] = 0x0f;
   FtD_Digits[3] = 0x0f;
   FtD_Digits[4] = 0x0f;
   FtD_Digits[5] = 0x0f;
   return;
   }

if (FtD_Input & 0x4000)	FtD_tmp += 1;

if (FtD_tmp == 0)	FtD_tmp = 0x0a;
FtD_Digits[1] = FtD_tmp;
if (FtD_Digits[0] == 0x0f && FtD_tmp == 0x0a)
   {
   FtD_Digits[0] = 0x0a;
   FtD_Digits[1] = 0x0f;
   }

FtD_Input <<= 1;			// not more then 0.9999
FtD_Input &= 0x7FFF;

Fixed_to_Digits_();
FtD_Digits[2] = FtD_tmp;
Fixed_to_Digits_();
FtD_Digits[3] = FtD_tmp;
Fixed_to_Digits_();
FtD_Digits[4] = FtD_tmp;
Fixed_to_Digits_();
FtD_Digits[5] = FtD_tmp;
}

/////////////////////////////////////////////////////////////////////////////
