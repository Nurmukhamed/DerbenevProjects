#include <stdio.h>
#include <string.h>
#define On 0
#define Off (-1)

void byte2db(unsigned char Char00, char *ResultString);

main(argc,argv)
int argc;
char **argv;
{
FILE *FpR,*FpW;
char FileNameR[40];
char FileNameW[40];
char ResultStr[255];
char Code00;
/*int ExitFlag;*/
long Size;

	if (argc!=3)
	{
	 fprintf(stdout,"\nusage: %s <src file> <dst file>\n",argv[0]);
	 goto Exit;
	}
	strcpy(FileNameR,argv[1]);

	if ((FpR=fopen(FileNameR,"rb"))==NULL)
	{
	 fprintf(stdout,"\r\nCan't open source file %s",FileNameR);
	 goto Exit;
	}
	Size=32768;
	fprintf(stdout,"\nSize: %ld\n\r",Size);
	strcpy(FileNameW,argv[2]);

	if ((FpW=fopen(FileNameW,"wb"))==NULL)
	{
	 fprintf(stdout,"\r\nCan't create destination file %s",FileNameW);
	 goto Exit;
	}

/*	ExitFlag=Off; */
	do
	{
	 Code00=fgetc(FpR);
	 byte2db(Code00,ResultStr);
	 fprintf(FpW,"%s\r\n",ResultStr);
/*	 if (((Size-1)&0x07)==0) fprintf(FpW,"\r\n"); */
	}while(--Size);

	fclose(FpR);
	fclose(FpW);
Exit:
;
}

void byte2db(Char00, ResultString)
unsigned char Char00;
char *ResultString;
{
 int BitCounter;

 strcpy(ResultString,"");
/* strcat(ResultString,"		DB	"); */
 for (BitCounter=1; BitCounter>=0; BitCounter--)
 {
   if (((Char00)&0x02)==0) strcat(ResultString,"0");
   else strcat(ResultString,"1");
   Char00=Char00<<1;
 }
/* strcat(ResultString,"b"); */
}


