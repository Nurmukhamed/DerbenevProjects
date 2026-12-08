#include <stdio.h>

void ByteToHex(char Byte, char *Result);
void RecodeAddress(long SourceAddr, long *ResultAddr);

main(argc,argv)
int argc;
char **argv;
{
FILE *FpR00,*FpRes;
const FileNameLength=40;
const NumberOfFiles=2;
const long ROMsize=524288;

long DataCount, Address;

int ExitFlag;
unsigned char FileNameR00[FileNameLength], FileNameRes[FileNameLength];
unsigned char Code00,Code01;
unsigned char DataArray[ROMsize];
unsigned char BinStr8[9];
unsigned char ByteStr2[3];

    if (argc !=(1+NumberOfFiles)){
     fprintf(stdout,"\nusage: %s <bin file1> <output_file>\n",argv[0]);
     goto Exit;
    }
    strcpy(FileNameR00,argv[1]);
    strcpy(FileNameRes,argv[2]);

    fprintf(stdout,"\r\nSource file: %s",FileNameR00);
    if ((FpR00=fopen(FileNameR00,"rb"))==NULL)
    {
    fprintf(stdout,"\r\nCan't open source file %s",FileNameR00);
    goto Exit;
    }

    fprintf(stdout,"\r\nResult file:    %s\r\n",FileNameRes);
    if ((FpRes=fopen(FileNameRes,"wb"))==NULL)
    {
    fprintf(stdout,"\r\nCan't open result file %s",FileNameRes);
    goto Exit;
    }

/* Main Cycle */
// READ DATA from a source file
    DataCount=0;
    do
    {
     Code00=fgetc(FpR00); 
     DataArray[DataCount++]=Code00;
    }
    while(DataCount<=ROMsize);

// Recode data

    DataCount=0;
    do
    {
     RecodeAddress(DataCount,&Address);
//    fprintf(stdout,"\r\nCan't open source file %s",FileNameR00);

     Code00=DataArray[Address];
     fputc(Code00,FpRes);

     DataCount++;
    }
    while(DataCount<ROMsize);

    
    fprintf(stdout,"\r\nFinished OK\r\n");
Exit:

    if (fclose(FpR00)!=0) fprintf(stdout,"Error closing file %s",FileNameR00);
    if (fclose(FpRes)!=0) fprintf(stdout,"Error closing file %s",FileNameRes);
}

/* Procedures */
/*------------------------------------------------------------------*/
char BitMask(BitNumber)
int BitNumber;
{
char Result;
    switch(BitNumber & 0x07)
    {
     case 0x07:
     {
      Result=0x7F; break;
     }
     case 0x06:
     {
      Result=0xBF; break;
     }
     case 0x05:
     {
      Result=0xDF; break;
     }
     case 0x04:
     {
     Result=0xEF; break;
     }
     case 0x03:
     {
      Result=0xF7; break;
     }
     case 0x02:
     {
      Result=0xFB; break;
     }
     case 0x01:
     {
      Result=0xFD; break;
     }
     case 0x00:
     {
      Result=0xFE; break;
     }
    }
return(Result ^ 0xFF);
}

/*------------------------------------------------------------------*/
void ByteToHex(Byte,Result)
char Byte;
char *Result;
{
int temp;

  temp=(Byte>>4)&0x0F;
  if (temp<10) Result[0]=('0'+temp);
    else Result[0]='A'-10+temp;
  temp=(int)Byte& 0x0F;
  if (temp<10) Result[1]='0'+temp;
    else Result[1]='A'-10+temp;
  Result[2]=0x00;
}

/*------------------------------------------------------------------*/
void RecodeAddress(SourceAddr,ResultAddr)
long SourceAddr;
long *ResultAddr;
{
    long TempAddr;
    
    TempAddr=0;
    if (SourceAddr & 0x00001) TempAddr|=0x40000;	//A0 to A18 	
    if (SourceAddr & 0x00002) TempAddr|=0x00001;	//A1		
    if (SourceAddr & 0x00004) TempAddr|=0x00002;	//A2
    if (SourceAddr & 0x00008) TempAddr|=0x00004;	//A3
    if (SourceAddr & 0x00010) TempAddr|=0x00008;	//A4
    if (SourceAddr & 0x00020) TempAddr|=0x00010;	//A5
    if (SourceAddr & 0x00040) TempAddr|=0x00020;	//A6
    if (SourceAddr & 0x00080) TempAddr|=0x00040;	//A7
    if (SourceAddr & 0x00100) TempAddr|=0x00080;	//A8
    if (SourceAddr & 0x00200) TempAddr|=0x00100;	//A9
    if (SourceAddr & 0x00400) TempAddr|=0x00200;	//A10
    if (SourceAddr & 0x00800) TempAddr|=0x00300;	//A11
    if (SourceAddr & 0x01000) TempAddr|=0x00800;	//A12
    if (SourceAddr & 0x02000) TempAddr|=0x01000;	//A13
    if (SourceAddr & 0x04000) TempAddr|=0x02000;	//A14
    if (SourceAddr & 0x08000) TempAddr|=0x04000;	//A15
    if (SourceAddr & 0x10000) TempAddr|=0x08000;	//A16
    if (SourceAddr & 0x20000) TempAddr|=0x10000;	//A17
    if (SourceAddr & 0x40000) TempAddr|=0x20000;	//A18

    *ResultAddr=TempAddr;
}

