//	FixMath.h						   2003.10.07

/////////////////////////////////////////////////////////////////////////////

static unsigned short bank1	FixC;
static unsigned short bank1	FixD;
static unsigned short bank1	FixE;
static unsigned short bank1	FixF;
static unsigned char bank1	FixNorm;
static unsigned char bank1	FixCnt;

static bit 	bank1	FixSA;
static bit 	bank1	FixSB;

/////////////////////////////////////////////////////////////////////////////

extern unsigned short	FixMul(unsigned short);
extern unsigned short	Fix_Mul(unsigned short, unsigned short);
extern unsigned short	FixDiv(unsigned short);
extern unsigned short	Fix_Div(unsigned short, unsigned short);
extern unsigned short	FixSqrt(void);
extern unsigned short	Fix_Sqrt(unsigned short);
extern unsigned short	FixLn(void);
extern unsigned short	Fix_Ln(unsigned short);
extern unsigned short	FixExp(void);
extern unsigned short	Fix_Exp(unsigned short);

/////////////////////////////////////////////////////////////////////////////

