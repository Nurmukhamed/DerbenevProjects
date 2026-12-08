//	FixMath.c						   2003.11.16

/////////////////////////////////////////////////////////////////////////////
/*
	Mul	 130
	Div	 116
	Sqrt	 136
	Ln	 329
	Exp	 348
	 =	1059
*/
/////////////////////////////////////////////////////////////////////////////

extern unsigned	short	FixMul(unsigned short FixB)
{
return Fix_Mul(FixC, FixB);
}

extern unsigned	short	Fix_Mul(unsigned short FixA, unsigned short FixB)
{
if (FixA == 0x8000)	return 0x8000;		// Bad value
if (FixB == 0x8000)	return 0x8000;		// Bad value

FixSA = 0;
FixSB = 0;

if (FixA & 0x8000)
    {
    FixSA = 1;
    FixA = -FixA;
    }
if (FixB & 0x8000)
    {
    FixSB = 1;
    FixB = -FixB;
    }

FixC = 0;
FixD = 1;
while(1)
    {
    FixC >>= 1;
    if (FixA & FixD)	FixC += FixB;
    FixD <<= 1;
    if (FixD & 0x8000)	break;
    }
if (FixA & 0x8000)	FixC += FixB;
if (FixA & 0x8000)	FixC += FixB;

if (FixC & 0x8000)
    {
    return 0x8000;
    }

if (FixSA && !FixSB || !FixSA && FixSB)	FixC = -FixC;
return  FixC;
}

/////////////////////////////////////////////////////////////////////////////

extern unsigned	short	FixDiv(unsigned short FixB)
{
return Fix_Div(FixC, FixB);
}

extern unsigned	short	Fix_Div(unsigned short FixA, unsigned short FixB)
{
if (FixA == 0x8000)	return 0x8000;		// Bad value
if (FixB == 0x8000)	return 0x8000;		// Bad value

FixSA = 0;
FixSB = 0;

if (FixA & 0x8000)
    {
    FixSA = 1;
    FixA = -FixA;
    }
if (FixB & 0x8000)
    {
    FixSB = 1;
    FixB = -FixB;
    }

FixC = 0;
FixD = 0x4000;
while(1)
    {
    FixC <<= 1;
    if (FixA >= FixB)
	{
	FixA -= FixB;
	FixC++;
	if (FixD == 0x4000 && FixA >= FixB)
	    {
	    return 0x8000;
	    }
	}
    FixA <<= 1;
    FixD >>= 1;
    if (FixD == 0)	break;
    }

if (FixSA && !FixSB || !FixSA && FixSB)	FixC = -FixC;
return  FixC;
}

/////////////////////////////////////////////////////////////////////////////

extern unsigned	short	FixSqrt(void)
{
return Fix_Sqrt(FixC);
}

extern unsigned	short	Fix_Sqrt(unsigned short FixA)
{
if (FixA & 0x8000)	return 0x8000;		// Bad value
if (FixA == 0)		return 0x0000;

FixNorm = 0;
while(1)
    {
    if (FixA & 0x6000)	break;
    FixA <<= 2;
    FixNorm++;
    }

FixE = FixA;
FixF = FixA;
FixF >>= 1;
FixF += 0x2000;

for (FixCnt=0; FixCnt<11; FixCnt++)
    {
    FixC = 0;
    FixD = 1;
    while(1)
        {
        FixC >>= 1;
        if (FixF & FixD)	FixC += FixF;
        FixD <<= 1;
        if (FixD & 0x8000)	break;
        }

    FixC -= FixE;
    FixC >>= 2;
    if (FixC & 0x2000)	FixC += 0xC000;
    FixF -= FixC;
    }

FixC = FixF;
while(1)
    {
    if (FixNorm == 0)	break;
    FixNorm--;
    FixC >>= 1;
    }

return FixC;
}

/////////////////////////////////////////////////////////////////////////////
