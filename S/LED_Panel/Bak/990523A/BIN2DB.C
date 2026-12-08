#include <stdio.h>
#include <string.h>
#define On 0
#define Off (-1)

main(argc,argv)
int argc;
char **argv;
{
FILE *FpR,*FpW;
char FileNameR[40];
char FileNameW[40];
char Code00;
int ExitFlag;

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
	strcpy(FileNameW,argv[2]);

	if ((FpW=fopen(FileNameW,"wb"))==NULL)
	{
	 fprintf(stdout,"\r\nCan't create destination file %s",FileNameW);
	 goto Exit;
	}

	ExitFlag=Off;
	do
	{
	 Code00=fgetc(FpR);
	}while(ExitFlag==Off);

Exit:
;
}

