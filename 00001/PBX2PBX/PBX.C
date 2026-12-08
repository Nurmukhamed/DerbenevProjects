/* PBX to PBX switching module */
/* rev. 1999-Oct-10  */

#include <stdio.h>
#include <conio.h>
#include <sys.h>

// #include <bios.h>
#include <dos.h>

#define AddrPort	0x300
#define PortData0W	AddrPort+0
#define PortData1W	AddrPort+1
#define PortData2W	AddrPort+2
#define PortData3W	AddrPort+3

//int outportb();

void TurnRelayOn();
void TurnRelayOff();

unsigned char RamPortData0W, RamPortData1W, RamPortData2W, RamPortData3W;

main()
{
   int i;
//   unsigned char Data0,Data1;

/* initialize values (reset all) */
   RamPortData0W=RamPortData1W=RamPortData2W=RamPortData3W=0x00;
   
   fprintf(stdout,"\r\nTest program \r\n");
//   getch();
//   clrscr();

#if 1
 do
 {
   for(i=0; i<32; i++)
   {

    TurnRelayOn(i);
    fprintf(stdout,"\r\nChannel: %d is ON\n",i);
    getch();
   }

   for(i=0; i<32; i++)
   {
    TurnRelayOff(i);
    fprintf(stdout,"\r\nChannel: %d is OFF\n",i);
    getch();
   }
 } while (1); /* end while */
#else
  do
  {
   Data0=inportb(PortData0W);
   Data1=inportb(PortData1W);
   fprintf(stdout,"\r\nRG0: %x    RG1: %x",Data0,Data1);
  }
  while(1);
#endif
 
}

/* --------------------------------------------------------- */
void TurnRelayOn(Channel)
unsigned char Channel;
{

       if (Channel<8)
       {
	switch (Channel)
	{
	 case 0x00:
		RamPortData0W|=0x01;
	 	break;
	 case 0x01:
	 	RamPortData0W|=0x02;
	 	break;
	 case 0x02:
	 	RamPortData0W|=0x04;
	 	break;
	 case 0x03:
	 	RamPortData0W|=0x08;
	 	break;
	 case 0x04:
	 	RamPortData0W|=0x10;
	 	break;
	 case 0x05:
	 	RamPortData0W|=0x20;
		break;
	 case 0x06:
	 	RamPortData0W|=0x40;
	 	break;
	 case 0x07:
	 	RamPortData0W|=0x80;
	 	break;
	}
/* update hardware register 0 */
        outportb(PortData0W,RamPortData0W);
       }
       else
       if (Channel<16)
       {
        switch(Channel)
        {
	 case 0x08:
		RamPortData1W|=0x01;
	 	break;
	 case 0x09:
	 	RamPortData1W|=0x02;
	 	break;
	 case 0x0A:
	 	RamPortData1W|=0x04;
	 	break;
	 case 0x0B:
	 	RamPortData1W|=0x08;
	 	break;
	 case 0x0C:
	 	RamPortData1W|=0x10;
	 	break;
	 case 0x0D:
	 	RamPortData1W|=0x20;
		break;
	 case 0x0E:
	 	RamPortData1W|=0x40;
	 	break;
	 case 0x0F:
	 	RamPortData1W|=0x80;
	 	break;
        }
/* update hardware register 1 */
        outportb(PortData1W,RamPortData1W);
       }
       else
       if (Channel<24)
       {
        switch(Channel)
        {
	 case 0x10:
		RamPortData2W|=0x01;
	 	break;
	 case 0x11:
	 	RamPortData2W|=0x02;
	 	break;
	 case 0x12:
	 	RamPortData2W|=0x04;
	 	break;
	 case 0x13:
	 	RamPortData2W|=0x08;
	 	break;
	 case 0x14:
	 	RamPortData2W|=0x10;
	 	break;
	 case 0x15:
	 	RamPortData2W|=0x20;
		break;
	 case 0x16:
	 	RamPortData2W|=0x40;
	 	break;
	 case 0x17:
	 	RamPortData2W|=0x80;
	 	break;
        }
/* update hardware register 2 */
        outportb(PortData2W,RamPortData2W);
       }
       else
       if (Channel<32)
       {
        switch(Channel)
        {
	 case 0x18:
		RamPortData3W|=0x01;
	 	break;
	 case 0x19:
	 	RamPortData3W|=0x02;
	 	break;
	 case 0x1A:
	 	RamPortData3W|=0x04;
	 	break;
	 case 0x1B:
	 	RamPortData3W|=0x08;
	 	break;
	 case 0x1C:
	 	RamPortData3W|=0x10;
	 	break;
	 case 0x1D:
	 	RamPortData3W|=0x20;
		break;
	 case 0x1E:
	 	RamPortData3W|=0x40;
	 	break;
	 case 0x1F:
	 	RamPortData3W|=0x80;
	 	break;
        }
/* update hardware register 3 */
        outportb(PortData3W,RamPortData3W);
       }
       
}
/* --------------------------------------------------------- */
void TurnRelayOff(Channel)
unsigned char Channel;
{

       if (Channel<8)
       {
	switch (Channel)
	{
	 case 0x00:
		RamPortData0W&=0xFE;
	 	break;
	 case 0x01:
	 	RamPortData0W&=0xFD;
	 	break;
	 case 0x02:
	 	RamPortData0W&=0xFB;
	 	break;
	 case 0x03:
	 	RamPortData0W&=0xF7;
	 	break;
	 case 0x04:
	 	RamPortData0W&=0xEF;
	 	break;
	 case 0x05:
	 	RamPortData0W&=0xDF;
		break;
	 case 0x06:
	 	RamPortData0W&=0xBF;
	 	break;
	 case 0x07:
	 	RamPortData0W&=0x7F;
	 	break;
	}
/* update hardware register 0 */
        outportb(PortData0W,RamPortData0W);
       }
       else
       if (Channel<16)
       {
        switch(Channel)
        {
	 case 0x08:
		RamPortData1W&=0xFE;
	 	break;
	 case 0x09:
	 	RamPortData1W&=0xFD;
	 	break;
	 case 0x0A:
	 	RamPortData1W&=0xFB;
	 	break;
	 case 0x0B:
	 	RamPortData1W&=0xF7;
	 	break;
	 case 0x0C:
	 	RamPortData1W&=0xEF;
	 	break;
	 case 0x0D:
	 	RamPortData1W&=0xDF;
		break;
	 case 0x0E:
	 	RamPortData1W&=0xBF;
	 	break;
	 case 0x0F:
	 	RamPortData1W&=0x7F;
	 	break;
        }
/* update hardware register 1 */
        outportb(PortData1W,RamPortData1W);
       }
       else
       if (Channel<24)
       {
        switch(Channel)
        {
	 case 0x10:
		RamPortData2W&=0xFE;
	 	break;
	 case 0x11:
	 	RamPortData2W&=0xFD;
	 	break;
	 case 0x12:
	 	RamPortData2W&=0xFB;
	 	break;
	 case 0x13:
	 	RamPortData2W&=0xF7;
	 	break;
	 case 0x14:
	 	RamPortData2W&=0xEF;
	 	break;
	 case 0x15:
	 	RamPortData2W&=0xDF;
		break;
	 case 0x16:
	 	RamPortData2W&=0xBF;
	 	break;
	 case 0x17:
	 	RamPortData2W&=0x7F;
	 	break;
        }
/* update hardware register 2 */
        outportb(PortData2W,RamPortData2W);
       }
       else
       if (Channel<32)
       {
        switch(Channel)
        {
	 case 0x18:
		RamPortData3W&=0xFE;
	 	break;
	 case 0x19:
	 	RamPortData3W&=0xFD;
	 	break;
	 case 0x1A:
	 	RamPortData3W&=0xFB;
	 	break;
	 case 0x1B:
	 	RamPortData3W&=0xF7;
	 	break;
	 case 0x1C:
	 	RamPortData3W&=0xEF;
	 	break;
	 case 0x1D:
	 	RamPortData3W&=0xDF;
		break;
	 case 0x1E:
	 	RamPortData3W&=0xBF;
	 	break;
	 case 0x1F:
	 	RamPortData3W&=0x7F;
	 	break;
        }
/* update hardware register 3 */
        outportb(PortData3W,RamPortData3W);
       }
       
}
