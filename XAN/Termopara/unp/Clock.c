//	Clock.c							   2005.04.13

/////////////////////////////////////////////////////////////////////////////

//unsigned char		Clock_Ticks;	// 8-bits binary counter (1/256 s)
//unsigned char		Clock_Seconds;
//unsigned char		Clock_Minutes;
//unsigned short	TickPrescaler;
//unsigned char		TickCnt;
//unsigned char		Clock_Ticks_Old;
//unsigned char		Clock_Flags;		// Some periodical signals

/////////////////////////////////////////////////////////////////////////////

void	Clock_Tick(void)				    // From interrupt
{
TickPrescaler += 32;
while (TickPrescaler >= 1125)
    {
    TickPrescaler -= 1125;
    TickCnt++;
    }
}

/////////////////////////////////////////////////////////////////////////////

void	Init_Clock(void)				    // For Start
{
TickPrescaler = 0;
TickCnt = 0;
Clock_Ticks = 0;
Clock_Flags = 0;
}

/////////////////////////////////////////////////////////////////////////////

void	Clock(void)					    // From Main Loop
{
Clock_Flags = 0;
while (TickCnt > 0)
    {
    TickCnt--;
    Clock_Ticks++;

//---------------------------------------------------------------------------

    Clock_Ticks_Old &= Clock_Ticks;
    Clock_Flags |= Clock_Ticks_Old;
    Clock_Ticks_Old = ~Clock_Ticks;

//---------------------------------------------------------------------------
    }
}

/////////////////////////////////////////////////////////////////////////////
