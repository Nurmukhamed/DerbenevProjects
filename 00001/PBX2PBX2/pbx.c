/* PBX to PBX switching module BOARD 2*/
/* rev. 1999-Oct-20  */

/*
only one relay on selected channel is allowed to be activated at a time
(by hardware)
*/

#include <stdio.h>
#include <conio.h>
#include <sys.h>

// #include <bios.h>
#include <dos.h>

#define AddrPort	0x300
#define PortData0W	AddrPort+0
#define PortData0R	AddrPort+0
#define PortData1R	AddrPort+1

#define OPTION	1

//int outportb();

void ResetChannelOne(), ResetChannelTwo();
void ChannelOneTurnRelayOn(), ChannelTwoTurnRelayOn();

unsigned char RamPortData0W;

main()
{
#if OPTION
   unsigned char Data0, Data1;
#else
   int i;
#endif
   
/* initialize values (reset all) */
   ResetChannelOne();
   ResetChannelTwo();
   
   fprintf(stdout,"\r\nTest program \r\n");
//   getch();
//   clrscr();

#if !OPTION
 do
 {
   for(i=0; i<=7; i++)
   {
    ChannelOneTurnRelayOn(i);
    fprintf(stdout,"\r\nChannel 01, Relay: %d is ON",i);
    getch();
   }
   for(i=0; i<=7; i++)
   {
    ChannelTwoTurnRelayOn(i);
    fprintf(stdout,"\r\nChannel 02, Relay: %d is ON",i);
    getch();
   }
    fprintf(stdout,"\r\n");
 } while (1); /* end while */
#else
  do
  {
   Data0=inportb(PortData0R);
   Data1=inportb(PortData1R);
   fprintf(stdout,"\r\nRG0: %x    RG1: %x",Data0,Data1);
  }
  while(1);
#endif
 
}

/* --------------------------------------------------------- */
/* Turn off all relays of channel 1 */
void ResetChannelOne()
{
	RamPortData0W&=0xF0;	// do not touch bits 4..7 (channel 2)
	RamPortData0W|=0x40;	// deactivate ENABLE signal for DC
        outportb(PortData0W,RamPortData0W);
}

/* --------------------------------------------------------- */
/* Turn off all relays of channel 2 */
void ResetChannelTwo()
{
	RamPortData0W&=0x0F;	// do not touch bits 0..3 (channel 1)
	RamPortData0W|=0x80;	// deactivate ENABLE signal for DC
        outportb(PortData0W,RamPortData0W);
}

/* --------------------------------------------------------- */
/* RelayNumber value should be in range 00..07	*/
void ChannelOneTurnRelayOn(RelayNumber)
unsigned char RelayNumber;
{
       if (RelayNumber<8)
       {
	RamPortData0W&=0xF0;	// do not touch bits 4..7 (channel 2)
	RamPortData0W|=RelayNumber;	// set relay number
	RamPortData0W&=0xF7;	// set ENABLE signal to activate output of DC
        outportb(PortData0W,RamPortData0W); // update hardware register
       }
       else
       {
	; // error condition - invalud channel number
       }
}

/* --------------------------------------------------------- */
/* RelayNumber value should be in range 00..07	*/
void ChannelTwoTurnRelayOn(RelayNumber)
unsigned char RelayNumber;
{
       if (RelayNumber<8)
       {
	RamPortData0W&=0x0F;	// do not touch bits 4..7 (channel 2)
	RamPortData0W|=(RelayNumber<<4)&0x7F;	// set relay number
	RamPortData0W&=0x7F;	// set ENABLE signal to activate output of DC
        outportb(PortData0W,RamPortData0W); // update hardware register
       }
       else
       {
	; // error condition - invalud channel number
       }
}
