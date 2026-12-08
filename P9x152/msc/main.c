/* reverse bit order in text file */
#include <stdio.h>
#define On 0
#define Off -1

main(argc,argv)
int argc;
char **argv;
{
FILE *FpR00,*FpRes;
const FileNameLength=40;
const NumberOfFiles=2;

/* minimum file size from source files - 
normally they should have the same size */
int ValidAreaSize;

int i;
int ExitFlag;
char FileNameR00[FileNameLength], FileNameRes[FileNameLength];
char Code00,Code01;
char BinStr8[9];
char ByteStr2[3];
char DescriptionString[256];
char *FileData[40000];
char TempChar;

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
    ValidAreaSize=39594;
    i=0;
    ExitFlag=Off;
    do
    {
     FileData[i++]=fgetc(FpR00); 
     ValidAreaSize--;
    }
    while(ValidAreaSize);
/* Process Data */
    ValidAreaSize=39594;
    i=0;
    ExitFlag=Off;
    do
    {
     if(FileData[i]=='D' && FileData[i+1]=='B'&& FileData[i+2]==0x09)
     {
//      printf("#");

      TempChar=FileData[i+3];
      FileData[i+3]=FileData[i+10];
      FileData[i+10]=TempChar;
      
      TempChar=FileData[i+4];
      FileData[i+4]=FileData[i+9];
      FileData[i+9]=TempChar;
      
      TempChar=FileData[i+5];
      FileData[i+5]=FileData[i+8];
      FileData[i+8]=TempChar;
      
      TempChar=FileData[i+6];
      FileData[i+6]=FileData[i+7];
      FileData[i+7]=TempChar;

      i+=1;
     }
     else i++;
     ValidAreaSize--;
    }
    while(ValidAreaSize-11);
/* write results */
    ValidAreaSize=39594;
    i=0;
    ExitFlag=Off;
    do
    {
     fputc((int)FileData[i++],FpRes);
     ValidAreaSize--;
    }
    while(ValidAreaSize);

    
    fprintf(stdout,"\r\nFinished OK\r\n");
Exit:

    if (fclose(FpR00)!=0) fprintf(stdout,"Error closing file %s",FileNameR00);
    if (fclose(FpRes)!=0) fprintf(stdout,"Error closing file %s",FileNameRes);
}
