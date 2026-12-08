// Electronic water softener
// PIC 16C54

#include <stdio.h>

char BitMask(int BitNumber);
void ByteToHex(char Byte, char *Result);

main(argc,argv)
int argc;
char **argv;
{
FILE *FpR00,*FpRes;
const FileNameLength=40;
const NumberOfFiles=2;
const CodeLength=32768;

unsigned char ROM[32768];
unsigned char StartData;

/* minimum file size from source files - 
normally they should have the same size */
int ValidAreaSize, StartInterval, Interval;

int ExitFlag;
char FileNameR00[FileNameLength], FileNameRes[FileNameLength];
unsigned char Code00,Code01,Code02;
char BinStr8[9];
char ByteStr2[3];
unsigned char ResultCode[1], CurrentChar;
char DescriptionString[256];
unsigned int Ptr;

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

    for(ValidAreaSize=CodeLength,Ptr=0; Ptr<ValidAreaSize; Ptr++)
    {
     ROM[Ptr]=fgetc(FpR00); 
    }

    fprintf(stdout,"\r\n Read is OK\r\n");

#if 1
/* Main Cycle */
    ValidAreaSize=CodeLength;
    Ptr=0x0;	// the beginning of code area
    StartInterval=0x0; StartData=0x0;
    do
    {
// Print address in HEX
//    fprintf(FpRes,"\r\n");
    
//    ByteToHex((Ptr>>8)&0xFF,ByteStr2);
//    fprintf(FpRes,"%s",ByteStr2);
//    ByteToHex(Ptr&0xFF,ByteStr2);
//    fprintf(FpRes,"%s ",ByteStr2);

//    fprintf(FpRes,"%6d ",Ptr);

    CurrentChar=ROM[Ptr];
    if (CurrentChar!=StartData)
    {
     Interval=Ptr-StartInterval; StartInterval=Ptr;
     if (Ptr>1)
     {
      fprintf(FpRes,"\r\n%5d ",Interval);
      if ((StartData&0x02)==0) fprintf(FpRes,"0");
      else fprintf(FpRes,"1");
      if ((StartData&0x01)==0) fprintf(FpRes,"0");
      else fprintf(FpRes,"1");
//      fputc(StartData,FpRes);
     }
     if (Ptr>0) StartData=CurrentChar;
    }

/* Display current data processed */
//    fprintf(stdout,"\r        ");
//    fprintf(stdout,"\r%d",ValidAreaSize);

    ValidAreaSize--;
    }
    while(Ptr++<CodeLength);
    
#endif
    fprintf(stdout,"\r\nFinished OK\r\n");

Exit:

    if (fclose(FpR00)!=0) fprintf(stdout,"Error closing file %s",FileNameR00);
    if (fclose(FpRes)!=0) fprintf(stdout,"Error closing file %s",FileNameRes);
}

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

