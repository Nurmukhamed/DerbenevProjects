//	Clock.h							   1999-09-12

/////////////////////////////////////////////////////////////////////////////

unsigned char		Clock_Ticks;		// Clock
unsigned char		Clock_Seconds;		// Clock
unsigned char		Clock_Minutes;		// Clock
unsigned short		TickPrescaler;		// Clock
unsigned char		TickCnt;		// Clock
unsigned char		Clock_Ticks_Old;	// Clock
unsigned char		Clock_Flags;		// Clock, Keyboard, Windows

/////////////////////////////////////////////////////////////////////////////

void	Clock_Tick(void);				    // From interrupt
void	Init_Clock(void);
void	Clock(void);					    // From Main Loop

/////////////////////////////////////////////////////////////////////////////
