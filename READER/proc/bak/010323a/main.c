#include <stdio.h>

void ByteToHex(char Byte, char *Result);
void ByteToBin(char Byte, char *Result);
void RecodeAddress(long SourceAddr, long *ResultAddr);

main(argc,argv)
int argc;
char **argv;
{
FILE *FpR00,*FpRes;
const FileNameLength=40;
const NumberOfFiles=2;
const long ROMsize=48040;

long DataCount, Address;

int ExitFlag;
unsigned char FileNameR00[FileNameLength], FileNameRes[FileNameLength];
unsigned char Code00,Code01,ByteCounter;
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

// PROCESS DATA
    DataCount=0;
    do
    {
     Code00=DataArray[DataCount++];
     if(Code00=='U')
     {
	ByteCounter=0;
	if ((DataArray[DataCount+1]==DataArray[DataCount+3])&&
	(DataArray[DataCount+2]==DataArray[DataCount+4]))
	{
          strcpy(ByteStr2,"+ ");
          fprintf(FpRes,"%s",ByteStr2);
	}
	else
	{
          strcpy(ByteStr2,"- ");
          fprintf(FpRes,"%s",ByteStr2);
	}
     }
     else
     {
      ByteToHex(Code00,ByteStr2);
      fprintf(FpRes,"%s ",ByteStr2);
      if(++ByteCounter==0x06)
      {
      Code00=DataArray[DataCount-6];
      ByteToBin(Code00,ByteStr2);
      fprintf(FpRes," %s ",ByteStr2);
       strcpy(ByteStr2,"\r\n");
       fprintf(FpRes,"%s",ByteStr2);
      }
     }
    }
    while(DataCount<=ROMsize);
    fprintf(FpRes,"\r\nFinished OK\r\n");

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
void ByteToBin(Byte,Result)
char Byte;
char *Result;
{
  if (Byte&0x80) Result[0]='1'; else Result[0]='0';
  if (Byte&0x40) Result[1]='1'; else Result[1]='0';
  if (Byte&0x20) Result[2]='1'; else Result[2]='0';
  if (Byte&0x10) Result[3]='1'; else Result[3]='0';
  if (Byte&0x08) Result[4]='1'; else Result[4]='0';
  if (Byte&0x04) Result[5]='1'; else Result[5]='0';
  if (Byte&0x02) Result[6]='1'; else Result[6]='0';
  if (Byte&0x01) Result[7]='1'; else Result[7]='0';
  Result[8]=0x00;
}
