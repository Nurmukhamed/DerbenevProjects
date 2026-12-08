//	Furnace.c						   2005.08.04

/////////////////////////////////////////////////////////////////////////////

#include	<pic.h>
#include	"furnace.h"
#include	"ram.h"
#include	"ports.h"
#include	"clock.h"
#include	"adc.h"
#include	"fixmath.h"
#include	"keyboard.h"

/////////////////////////////////////////////////////////////////////////////

__IDLOC(5804);	// Furnace
__CONFIG(0x3D76);	// 11.1101.0111.0110  code protect off
//__CONFIG(0x0D46);	// 00.1101.0100.0110  code protect on
__EEPROM_DATA(0xFF,0xFF, 0xA4,0x10, 0x00,0x40, 0x33,0x13);
__EEPROM_DATA(0x33,0x13, 0xA4,0x00, 0x52,0x88, 0xFF,0xFF);

/////////////////////////////////////////////////////////////////////////////

#include	"vectors.c"	// Ok
#include	"timer0.c"	// Ok
#include	"adc.c"		//
#include	"clock.c"	// Ok
#include	"usart.c"	//
#include	"fixmath.h"	// Ok

#include	"eeprom.c"	//
#include	"datas.c"	//
#include	"fixmath.c"	// Ok
#include	"ftd.c"		// Ok
#include	"lcd.c"		// Ok
#include	"keyboard.c"	// Ok
#include	"ports.c"	// Ok
#include	"mainloop.c"	//
#include	"cro_alu.c"	//
#include	"thermo_f.c"	//
#include	"calc.c"	//
#include	"setting.c"	//
#include	"states.c"	//
#include	"calibrat.c"	//
#include	"indicatr.c"	//


/////////////////////////////////////////////////////////////////////////////

void	main(void)
{
INTCON = 0;
Init_Ports();
Init_ADC();
Init_Usart();
Init_Timer0();
Init_Datas();
Const_Read();
Init_Keyboard();
Init_Timer0();
Const_Read();
if (CS)
   {
   Error = 4;
   WorkState = ERROR;
   }

//Version =	0x5804;	// 2005.08.04
//		0xYMDD

GIE = 1;

MainLoop();
}

/////////////////////////////////////////////////////////////////////////////
