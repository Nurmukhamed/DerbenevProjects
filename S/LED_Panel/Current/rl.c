/* ###############################################*/
/* #  Rotate left (countec-clockwize) charset 8x8 */
/* ###############################################*/

#include <stdio.h>
#include <string.h>
#define On 0
#define Off (-1)

void rl(char *SrcArray, char *DstArray);

main(argc,argv)
int argc;
char **argv;
{
FILE *FpR,*FpW;
char FileNameR[40];
char FileNameW[40];
unsigned char SrcArray[16], DstArray[16];
char ResultStr[255];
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

	Size=2048/8;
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
	 SrcArray[0]=fgetc(FpR);
	 SrcArray[1]=fgetc(FpR);
	 SrcArray[2]=fgetc(FpR);
	 SrcArray[3]=fgetc(FpR);
	 SrcArray[4]=fgetc(FpR);
	 SrcArray[5]=fgetc(FpR);
	 SrcArray[6]=fgetc(FpR);
	 SrcArray[7]=fgetc(FpR);

	 rl(SrcArray,DstArray);

	 fputc(DstArray[0],FpW);
	 fputc(DstArray[1],FpW);
	 fputc(DstArray[2],FpW);
	 fputc(DstArray[3],FpW);
	 fputc(DstArray[4],FpW);
	 fputc(DstArray[5],FpW);
	 fputc(DstArray[6],FpW);
	 fputc(DstArray[7],FpW);

	 strcpy(ResultStr,"_______");
	 printf("%s\n",ResultStr);
	 printf("%ld\n",Size);
	}while(--Size);

	fclose(FpR);
	fclose(FpW);
Exit:
	fprintf(stdout,"\nEXITING %ld\n\r",Size);

;
}

void rl(SrcArray, DstArray)
char *SrcArray;
char *DstArray;
{
 int SrcBitMask,DstBitMask;
 int ByteCounter,DstByteCounter;

 for (ByteCounter=0,DstBitMask=0x80;  ByteCounter<=7; DstBitMask>>=1,ByteCounter++)
 {
    for (DstByteCounter=0,SrcBitMask=0x80; DstByteCounter<=7; DstByteCounter++,SrcBitMask>>=1)
    {
	if (((SrcArray[ByteCounter])&SrcBitMask)!=0)
	{
            DstArray[7-DstByteCounter]|=DstBitMask; 
	}
	else DstArray[7-DstByteCounter]&=(DstBitMask^0xFF);
    }
 }
}


