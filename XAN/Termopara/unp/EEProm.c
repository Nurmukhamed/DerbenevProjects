
//	EEProm.c						   2001-06-12

/////////////////////////////////////////////////////////////////////////////

int	EE_Read(void)
{
EECON1 = 0;
EEPGD = 0;	// Data memory
EEADR = addr;
RD = 1;		// Do a 'read'
return(EEDATA);
}

/////////////////////////////////////////////////////////////////////////////

void	EE_Write(unsigned char data)
{
//if (Error_Flags)	return;

RB6 = 0;
CLRWDT();
EEDATA = data;
EEADR = addr;
EECON1 = 0;
EEPGD = 0;	// Data memory
WREN = 1;
INTERRUPT_DISABLE;
EECON2 = 0x55;
EECON2 = 0xAA;
WR = 1;		// Do a 'write'
#asm
	nop
#endasm
while (WR == 1);
//    if (WRERR)	break;
WREN = 0;
INTERRUPT_ENABLE;
if (WRERR)	RB6 = 1;	//EE_Error = 1;
}

/////////////////////////////////////////////////////////////////////////////

void	Const_Read(void)
{
addr = 2;
CS = 0;
    Word.byte.lo = EE_Read();
    addr++;
    Word.byte.hi = EE_Read();
    addr++;
SetPoint = Word.word;
    CS += Word.word;
    Word.byte.lo = EE_Read();
    addr++;
    Word.byte.hi = EE_Read();
    addr++;
Thermo_Coeff = Word.word;
    CS += Word.word;
    Word.byte.lo = EE_Read();
    addr++;
    Word.byte.hi = EE_Read();
    addr++;
k1 = Word.word;
    CS += Word.word;
    Word.byte.lo = EE_Read();
    addr++;
    Word.byte.hi = EE_Read();
    addr++;
k2 = Word.word;
    CS += Word.word;
    Word.byte.lo = EE_Read();
    addr++;
    Word.byte.hi = EE_Read();
    addr++;
Step = Word.word;
    CS += Word.word;

Word.byte.lo = EE_Read();
addr++;
Word.byte.hi = EE_Read();
CS += Word.word;
}

/////////////////////////////////////////////////////////////////////////////

void	Const_Write(void)
{
addr = 2;
CS = 0;
Word.word = SetPoint;
   CS += Word.word;
   EE_Write(Word.byte.lo);
   addr++;
   EE_Write(Word.byte.hi);
   addr++;
Word.word = Thermo_Coeff;
   CS += Word.word;
   EE_Write(Word.byte.lo);
   addr++;
   EE_Write(Word.byte.hi);
   addr++;
Word.word = k1;
   CS += Word.word;
   EE_Write(Word.byte.lo);
   addr++;
   EE_Write(Word.byte.hi);
   addr++;
Word.word = k2;
   CS += Word.word;
   EE_Write(Word.byte.lo);
   addr++;
   EE_Write(Word.byte.hi);
   addr++;
Word.word = Step;
   CS += Word.word;
   EE_Write(Word.byte.lo);
   addr++;
   EE_Write(Word.byte.hi);
   addr++;
Word.word = -CS;
EE_Write(Word.byte.lo);
addr++;
EE_Write(Word.byte.hi);
CS = 0;
}

/////////////////////////////////////////////////////////////////////////////
