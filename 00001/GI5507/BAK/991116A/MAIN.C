// GI 5507 system ROM(27C128) contents
// Z8 Disassembler
// Rev. 16-Nov-1999

#include <stdio.h>
#define ROMsize 16384
#define CodeLength 0x2A9F	// valid data in ROM
#define On 0
#define Off -1

void Subr001(char Val00,char *Result);
void DecCommand(unsigned int PC,
		unsigned char Code00, unsigned char Code01,
		unsigned char Code02, unsigned char *CommandLength,
		char *Result);
char BitMask(int BitNumber);
void ByteToHex(char Byte, char *Result);
void DecodeROM(unsigned char *Array, unsigned int Address,
 unsigned char *ResultCode); 

#if 0
void WhatIsIt(char Code00,char Code01,char Code02,char Code03,char *Result);
#endif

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

int ExitFlag;
char FileNameR00[FileNameLength], FileNameRes[FileNameLength];
unsigned char Code00,Code01,Code02;
char BinStr8[9];
char ByteStr2[3];
unsigned char ResultCode[1];
char DescriptionString[256];
unsigned char ROM[ROMsize];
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

// Read file data to ROM array
    ValidAreaSize=ROMsize;
    for(Ptr=0; Ptr<ValidAreaSize; Ptr++)
    {
     ROM[Ptr]=fgetc(FpR00); 
    }

// reopen source file
    if (fclose(FpR00)!=0) fprintf(stdout,"Error closing file %s",FileNameR00);
    fprintf(stdout,"\r\nSource file: %s",FileNameR00);
    if ((FpR00=fopen(FileNameR00,"rb"))==NULL)
    {
    fprintf(stdout,"\r\nCan't open source file %s",FileNameR00);
    goto Exit;
    }

/* Main Cycle */
    ValidAreaSize=CodeLength;
    Ptr=0x0C;	// the beginning of code area
    do
    {
// Print address in HEX
//    fprintf(FpRes,"%x  ",Ptr);
    ByteToHex((Ptr>>8)&0xFF,ByteStr2);
    fprintf(FpRes,"%s",ByteStr2);
    ByteToHex(Ptr&0xFF,ByteStr2);
    fprintf(FpRes,"%s ",ByteStr2);

    DecodeROM(ROM,Ptr,ResultCode); Ptr++;
    Code00=ResultCode[0];
    DecodeROM(ROM,Ptr,ResultCode); Ptr++;
    Code01=ResultCode[0];
    DecodeROM(ROM,Ptr,ResultCode); Ptr++;
    Code02=ResultCode[0];
    Ptr-=3;
//    fputc(Code00,FpRes);

//    fprintf(stdout,"Code: %x\n",Code00);
/* Print leading original four bytes in HEX */
//    ByteToHex(Code00,ByteStr2);
//    fprintf(FpRes,"%s ",ByteStr2);
//    ByteToHex(Code01,ByteStr2);

/* Print data in binary format */
/*
    Subr001(Code00,BinStr8);
    fprintf(FpRes," %s",BinStr8);
    fprintf(FpRes," %s",BinStr8);
*/

/* Display command information */
    DecCommand(Ptr,Code00,Code01,Code02,ResultCode,DescriptionString);
    Ptr+=*ResultCode;	//go to next command
    fprintf(FpRes," %s ",DescriptionString);

/* Display comment information */

#if 0
    WhatIsIt(Code00,Code01,Code02,Code03,DescriptionString);
    fprintf(FpRes," %s",DescriptionString);
#endif
    fprintf(FpRes,"\r\n");
    
/* Display current data processed */
    fprintf(stdout,"\r        ");
    fprintf(stdout,"\r%d",ValidAreaSize);

    ValidAreaSize--;
    }
    while(Ptr<CodeLength);
    
    fprintf(stdout,"\r\nFinished OK\r\n");
Exit:

    if (fclose(FpR00)!=0) fprintf(stdout,"Error closing file %s",FileNameR00);
    if (fclose(FpRes)!=0) fprintf(stdout,"Error closing file %s",FileNameRes);
}

/* Procedures */
/*------------------------------------------------------------------*/
void Subr001(Val00,Result)
char Val00;
char *Result;
{
int BitCounter,BitValue;
int Ptr;
    for(Ptr=0,BitCounter=7;BitCounter>=0;BitCounter--)
    {
     if((Val00 & BitMask(BitCounter)&0xFF)==0)
     {
      BitValue='0';
     }
     else
      BitValue='1';
    Result[Ptr++]=BitValue;
    }
    Result[Ptr]=0x00;
/*
Result[0]='0';
Result[1]=0x00;
*/
}
/*------------------------------------------------------------------*/
void DecodeROM(Array,Address,ResultCode)
unsigned char *Array;
unsigned int Address;
unsigned char *ResultCode;
{
unsigned int LookupAddress;
unsigned char Data;
unsigned char ResultData;
// calculate lookup address
    LookupAddress=0x0000;
    if(Address & 0x0001) LookupAddress|=0x0008;	//A0
    if(Address & 0x0002) LookupAddress|=0x0002;	//A1
    if(Address & 0x0004) LookupAddress|=0x0004;	//A2
    if(Address & 0x0008) LookupAddress|=0x0001;	//A3
    if(Address & 0x0010) LookupAddress|=0x0040;	//A4
    if(Address & 0x0020) LookupAddress|=0x0080;	//A5
    if(Address & 0x0040) LookupAddress|=0x0020;	//A6
    if(Address & 0x0080) LookupAddress|=0x0010;	//A7
    if(Address & 0x0100) LookupAddress|=0x0100;	//A8
    if(Address & 0x0200) LookupAddress|=0x0200;	//A9
    if(Address & 0x0400) LookupAddress|=0x0800;	//A10
    if(Address & 0x0800) LookupAddress|=0x0400;	//A11
    if(Address & 0x1000) LookupAddress|=0x1000;	//A12
    if(Address & 0x2000) LookupAddress|=0x2000;	//A13
    if(Address & 0x4000) LookupAddress|=0x4000;	//A14 - not used
    if(Address & 0x8000) LookupAddress|=0x8000;	//A15 - not used
// calculate real data sent to CPU
    ResultData=0x00;
    Data=Array[LookupAddress];
    if(Data & 0x01) ResultData|=0x80;
    if(Data & 0x02) ResultData|=0x40;
    if(Data & 0x04) ResultData|=0x20;
    if(Data & 0x08) ResultData|=0x01;
    if(Data & 0x10) ResultData|=0x02;
    if(Data & 0x20) ResultData|=0x04;
    if(Data & 0x40) ResultData|=0x08;
    if(Data & 0x80) ResultData|=0x10;
//   fprintf(stdout," %x %x %x %x \r\n",Address, LookupAddress, 
//    Array[Address], Array[LookupAddress]);
    *ResultCode=ResultData;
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

/*------------------------------------------------------------------*/
void CalculateAbsAddr(PC,Rel,Result)
unsigned int PC;
unsigned char Rel;
char *Result;
{
 char Buffer[256];
 
    if(Rel&0x80)
    { PC-=(Rel^0xFF)+1;
    }
    else PC+=Rel;
    strcpy(Result,"");
    ByteToHex((PC>>8)&0xFF,Buffer);
    strcat(Result,Buffer);
    ByteToHex(PC&0xFF,Buffer);
    strcat(Result,Buffer);
}

/*------------------------------------------------------------------*/
void DecodeCondition(Byte,Result)
char Byte;
char *Result;
{
    strcpy(Result,"");
    switch(Byte&0x0f)
    {
     case 0x00:
	  break;
     case 0x01:
        {
	 strcat(Result,"LT,");
         break;
	}
     case 0x02:
        {
	 strcat(Result,"LE,");
         break;
	}
     case 0x03:
        {
	 strcat(Result,"ULE,");
         break;
	}
     case 0x04:
        {
	 strcat(Result,"OV,");
         break;
	}
     case 0x05:
        {
	 strcat(Result,"MI,");
         break;
	}
     case 0x06:
        {
	 strcat(Result,"Z,");
         break;
	}
     case 0x07:
        {
	 strcat(Result,"C,");
         break;
	}
     case 0x08:
         break;
     case 0x09:
        {
	 strcat(Result,"GE,");
         break;
	}
     case 0x0A:
        {
	 strcat(Result,"GT,");
         break;
	}
     case 0x0B:
        {
	 strcat(Result,"UGT,");
         break;
	}
     case 0x0C:
        {
	 strcat(Result,"NOV,");
         break;
	}
     case 0x0D:
        {
	 strcat(Result,"PL,");
         break;
	}
     case 0x0E:
        {
	 strcat(Result,"NZ,");
         break;
	}
     case 0x0F:
        {
	 strcat(Result,"UGE,");
         break;
	}
    }
}

#if 0
/*------------------------------------------------------------------*/
void WhatIsIt(Code00,Code01,Code02,Code03,Result)
char Code00,Code01,Code02,Code03;
char *Result;
{
char Buffer[256];
const char _RESET=0x40;
const char _AddrStb=0x01;
const char _DataStb=0x04;
const char _Write=0x02;

    strcpy(Result,"* ");
    if ((Code01 & _RESET)==0) strcat(Result,"RES ");
    else
    {
     if ((Code01 & _AddrStb)==0) 
     {
      strcat(Result,"AddrStb:");
      ByteToHex(Code02,Buffer); strcat(Result,Buffer);
      ByteToHex(Code00,Buffer); strcat(Result,Buffer);
      strcat(Result," ");
     }
     if ((Code01 & _DataStb)==0)
     {
      strcat(Result,"DataStb:");
      ByteToHex(Code00,Buffer); strcat(Result,Buffer);
      strcat(Result," ");
     }
     if ((Code01 & _Write)==0)
     {
      strcat(Result,"WR:");
      ByteToHex(Code00,Buffer); strcat(Result,Buffer);
      strcat(Result," ");
     }
    }
}
#endif

/*------------------------------------------------------------------*/
void DecCommand(PC,Code00,Code01,Code02,CommandLength,ExtResult)
unsigned int PC;
unsigned char Code00,Code01,Code02;
unsigned char *CommandLength;
char *ExtResult;
{
const Alignment=12;
int i,j,Code;
char Buffer[256];
char Result[256];
    strcpy(ExtResult," ");
    strcpy(Result," ");

    Code=(int)Code00 & 0xFF;
/* Calculate command length in bytes */
    *CommandLength=1;
    switch(Code & 0x0F)
    {
     case 0x00:
     case 0x01:
     case 0x02:
     case 0x03:
     case 0x08:
     case 0x09:
     case 0x0A:
     case 0x0B:
     case 0x0C:
     {
       strcpy(ExtResult,"2 ");
       *CommandLength=2;
       break;
     }
     case 0x04:
     case 0x05:
     case 0x06:
     case 0x07:
     case 0x0D:
     {
       strcpy(ExtResult,"3 ");
       *CommandLength=3;
       break;
     }
     case 0x0E:
     case 0x0F:
     {
       strcpy(ExtResult,"1 ");
       *CommandLength=1;
       break; 
     }
    }
//
    if(*CommandLength==1)
    { 
     ByteToHex(Code00,Buffer); strcat(Result,Buffer);
     strcat(Result,"       ");
    }
    else
    if(*CommandLength==2)
    { 
     ByteToHex(Code00,Buffer); strcat(Result,Buffer);
     strcat(Result," ");
     ByteToHex(Code01,Buffer); strcat(Result,Buffer);
     strcat(Result,"    ");
    }
    else
    if(*CommandLength==3)
    { 
     ByteToHex(Code00,Buffer); strcat(Result,Buffer);
     strcat(Result," ");
     ByteToHex(Code01,Buffer); strcat(Result,Buffer);
     strcat(Result," ");
     ByteToHex(Code02,Buffer); strcat(Result,Buffer);
     strcat(Result," ");
    }
        
    switch (Code)
    {
     case 0x00:
            {
	     strcat(Result,"DEC "); //DEC R1
	     strcat(Result,"R");
	     ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	     break;
	    }
     case 0x01:
            {
	     strcat(Result,"DEC "); //DEC IR1
	     strcat(Result,"@R");
	     ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	     break;
	    }
     case 0x02:
         {
	  strcat(Result,"ADD  "); //ADD r1,r2
          strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
          strcat(Result,",r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x03:
         {
	  strcat(Result,"ADD  "); //ADD r1,Ir2
          strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
          strcat(Result,",@r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x04:
         {
	  strcat(Result,"ADD  "); //ADD R2,R1
          strcat(Result,"R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
          strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x05:
         {
	  strcat(Result,"ADD  "); //ADD IR2,R1
          strcat(Result,"@R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
          strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x06:
         {
	  strcat(Result,"ADD "); //ADD R1,IM
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
          strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x07:
         {
	  strcat(Result,"ADD ");	//ADD IR1,IM 
          strcat(Result,"@");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
          strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }

     case 0x08:
     case 0x18:
     case 0x28:
     case 0x38:
     case 0x48:
     case 0x58:
     case 0x68:
     case 0x78:
     case 0x88:
     case 0x98:
     case 0xA8:
     case 0xB8:
     case 0xC8:
     case 0xD8:
     case 0xE8:
     case 0xF8:
         {
	  strcat(Result,"LD  "); // LD  r1,R2
          strcat(Result,"r");
	  ByteToHex((Code00>>4)&0x0f,Buffer); strcat(Result,Buffer);
          strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }

     case 0x09:
     case 0x19:
     case 0x29:
     case 0x39:
     case 0x49:
     case 0x59:
     case 0x69:
     case 0x79:
     case 0x89:
     case 0x99:
     case 0xA9:
     case 0xB9:
     case 0xC9:
     case 0xD9:
     case 0xE9:
     case 0xF9:
         {
	  strcat(Result,"LD  "); //LD r2,R1
          strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
          strcat(Result,",r");
	  ByteToHex((Code00>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }

     case 0x0A:
     case 0x1A:
     case 0x2A:
     case 0x3A:
     case 0x4A:
     case 0x5A:
     case 0x6A:
     case 0x7A:
     case 0x8A:
     case 0x9A:
     case 0xAA:
     case 0xBA:
     case 0xCA:
     case 0xDA:
     case 0xEA:
     case 0xFA:
         {
	  strcat(Result,"DJNZ  "); //DJNZ r1,RA
          strcat(Result,"r");
	  ByteToHex((Code00>>4)&0x0f,Buffer); strcat(Result,Buffer);
          strcat(Result,",rel");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  CalculateAbsAddr(PC+2,Code01,Buffer);
          strcat(Result,"  ; ");
          strcat(Result,Buffer);
	  break;
	 }

     case 0x0B:
     case 0x1B:
     case 0x2B:
     case 0x3B:
     case 0x4B:
     case 0x5B:
     case 0x6B:
     case 0x7B:
     case 0x8B:
     case 0x9B:
     case 0xAB:
     case 0xBB:
     case 0xCB:
     case 0xDB:
     case 0xEB:
     case 0xFB:
         {
	  strcat(Result,"JR  "); //JR  cc,RA
          DecodeCondition(Code00>>4,Buffer);
          strcat(Result,Buffer);
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  CalculateAbsAddr(PC+2,Code01,Buffer);
          strcat(Result,"  ; ");
          strcat(Result,Buffer);
	  break;
	 }
     
     case 0x0C:
     case 0x1C:
     case 0x2C:
     case 0x3C:
     case 0x4C:
     case 0x5C:
     case 0x6C:
     case 0x7C:
     case 0x8C:
     case 0x9C:
     case 0xAC:
     case 0xBC:
     case 0xCC:
     case 0xDC:
     case 0xEC:
     case 0xFC:
         { 
	  strcat(Result,"LD   "); 	// LD  r1,IM
          strcat(Result,"r");
	  ByteToHex((Code00>>4)&0x0f,Buffer); strcat(Result,Buffer);
          strcat(Result,",#");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     
     case 0x0D:
     case 0x1D:
     case 0x2D:
     case 0x3D:
     case 0x4D:
     case 0x5D:
     case 0x6D:
     case 0x7D:
     case 0x8D:
     case 0x9D:
     case 0xAD:
     case 0xBD:
     case 0xCD:
     case 0xDD:
     case 0xED:
     case 0xFD:
         {
	  strcat(Result,"JP  "); //JP  cc,DA
          DecodeCondition(Code00>>4,Buffer);
          strcat(Result,Buffer);
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     
     case 0x0E:
     case 0x1E:
     case 0x2E:
     case 0x3E:
     case 0x4E:
     case 0x5E:
     case 0x6E:
     case 0x7E:
     case 0x8E:
     case 0x9E:
     case 0xAE:
     case 0xBE:
     case 0xCE:
     case 0xDE:
     case 0xEE:
     case 0xFE:
         {
	  strcat(Result,"INC  "); //INC  r1
	  strcat(Result,"r");
	  ByteToHex((Code00>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }

     case 0x0F:{ strcat(Result,"-------"); break;}
     
     case 0x10:
         {
	  strcat(Result,"RLC  "); //RLC  R1
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x11:
         {
	  strcat(Result,"RLC  "); //RLC IR1
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x12:
         {
	  strcat(Result,"ADC  "); //ADC r1,r2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x13:
         {
	  strcat(Result,"ADC  "); //ADC r1,Ir2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x14:
         {
	  strcat(Result,"ADC  "); //ADC R2,R1
	  strcat(Result,"R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x15:
         {
	  strcat(Result,"ADC  "); //ADC IR2,R1
	  strcat(Result,"@R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x16:
         {
	  strcat(Result,"ADC  "); //ADC R1,IM
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x17:
         {
	  strcat(Result,"ADC  "); //ADC IR1,IM
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x1F:{ strcat(Result,"-------"); break;}

     case 0x20:
         {
	  strcat(Result,"INC  "); // INC R1
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x21:
         {
	  strcat(Result,"INC  "); // INC IR1
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x22:
         {
	  strcat(Result,"SUB  "); //SUB r1,r2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x23:
         {
	  strcat(Result,"SUB  "); //SUB r1,Ir2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x24:
         {
	  strcat(Result,"SUB  "); //SUB R2,R1
	  strcat(Result,"R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x25:
         {
	  strcat(Result,"SUB  "); //SUB  IR2,R1
	  strcat(Result,"@R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x26:
         {
	  strcat(Result,"SUB  "); //SUB R1,IM
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x27:
         {
	  strcat(Result,"SUB  "); //SUB IR1,IM
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x2F:{ strcat(Result,"-------"); break;}

     case 0x30:
         {
	  strcat(Result,"JP  "); //JP IRR1
	  strcat(Result,"@rr");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x31:
         {
	  strcat(Result,"SRP  "); //SRP  IM
	  strcat(Result,"#");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x32:
         {
	  strcat(Result,"SBC  "); //SBC r1,r2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x33:
         {
	  strcat(Result,"SBC  "); //SBC r1,Ir2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x34:
         {
	  strcat(Result,"SBC  "); //SBC R2,R1
	  strcat(Result,"R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x35:
         {
	  strcat(Result,"SBC  "); //SBC IR2,R1
	  strcat(Result,"@R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x36:
         {
	  strcat(Result,"SBC  "); //SBC R1,IM
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x37:
         {
	  strcat(Result,"SBC  "); //SBC IR1,IM
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x3F:{ strcat(Result,"-------"); break;}

     case 0x40:
         {
	  strcat(Result,"DA  "); //DA R1
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x41:
         {
	  strcat(Result,"DA  "); //DA IR1
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x42:
         {
	  strcat(Result,"OR   "); //OR r1,r2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x43:
         {
	  strcat(Result,"OR  "); //OR  r1,Ir2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x44:
         {
	  strcat(Result,"OR   ");	// OR   R2,R1
	  strcat(Result,"R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x45:
         {
	  strcat(Result,"OR  "); //OR IR2,R1
	  strcat(Result,"@R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x46:
         {
	  strcat(Result,"OR   "); // OR  R1,IM
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x47:
         {
	  strcat(Result,"OR  "); //OR IR1,IM
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x4F:{ strcat(Result,"WDH"); break;}

     case 0x50:
         {
	  strcat(Result,"POP  "); //POP R1
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x51:
         {
	  strcat(Result,"POP  "); //POP IR1
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x52:
         {
	  strcat(Result,"AND  "); //AND  r1,r2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x53:
         {
	  strcat(Result,"AND  "); //AND r1,Ir2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x54:
         {
	  strcat(Result,"AND  "); //AND R2,R1
	  strcat(Result,"R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x55:
         {
	  strcat(Result,"AND  "); //AND IR2,R1
	  strcat(Result,"@R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x56:
         {
	  strcat(Result,"AND  "); //AND R1,IM
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x57:
         {
	  strcat(Result,"AND  "); //AND IR1,IM
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x5f:{ strcat(Result,"WDH"); break;}

     case 0x60:
         {
	  strcat(Result,"COM  "); //COM R1
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x61:
         {
	  strcat(Result,"COM  "); //COM IR1
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x62:
         {
	  strcat(Result,"TCM  "); //TCM R1,R2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x63:
         {
	  strcat(Result,"TCM  "); //TCM r1,Ir2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,"@r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x64:
         {
	  strcat(Result,"TCM  "); //TCM R2,R1
	  strcat(Result,"R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x65:
         {
	  strcat(Result,"TCM  "); //TCM IR2,R1
	  strcat(Result,"R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x66:
         {
	  strcat(Result,"TCM  "); //TCM R1,IM
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x67:
         {
	  strcat(Result,"TCM  "); //TCM IR1,IM
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x6F:{ strcat(Result,"STOP"); break;}

     case 0x70:
         {
	  strcat(Result,"PUSH "); //PUSH R2
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x71:
         {
	  strcat(Result,"PUSH "); //PUSH IR2
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x72:
         {
	  strcat(Result,"TM   "); //TM r1,r2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x73:
         {
	  strcat(Result,"TM   "); //TM r1,Ir2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x74:
         {
	  strcat(Result,"TM   "); //TM R2,R1
	  strcat(Result,"R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x75:
         {
	  strcat(Result,"TM   "); //TM IR2,R1
	  strcat(Result,"@R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x76:
         {
	  strcat(Result,"TM   "); //TM R1,IM
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x77:
         {
	  strcat(Result,"TM   "); //TM IR1,IM
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x7F:{ strcat(Result,"HALT"); break;}

     case 0x80:
         {
	  strcat(Result,"DECW "); //DECW RR1
	  strcat(Result,"rr");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x81:
         {
	  strcat(Result,"DECW "); //DECW IR1
	  strcat(Result,"@rr");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x82:
         {
	  strcat(Result,"LDE  "); //LDE  r1,Irr2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@rr");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x83:
         {
	  strcat(Result,"LDEI "); //LDEI Ir1,Irr2
	  strcat(Result,"@rr");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x84:
     case 0x85:
     case 0x86:
     case 0x87:{ strcat(Result,"-------"); break;}
     case 0x8F:{ strcat(Result,"DI"); break;}

     case 0x90:
         {
	  strcat(Result,"RL  "); //RL  R1
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x91:
         {
	  strcat(Result,"RL  "); //RL IR1
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x92:
         {
	  strcat(Result,"LDE  "); //LDE R2,Irr1
	  strcat(Result,"r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@rr");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x93:
         {
	  strcat(Result,"LDEI "); //LDEI Ir2,Irr1
	  strcat(Result,"@r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@rr");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0x94:
     case 0x95:
     case 0x96:
     case 0x97:{ strcat(Result,"-------"); break;}
     case 0x9F:{ strcat(Result,"EI"); break;}

     case 0xA0:
         {
	  strcat(Result,"INCW "); //INCW RR1
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xA1:
         {
	  strcat(Result,"INCW "); //INCW IR1
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xA2:
         {
	  strcat(Result,"CP  "); //CP r1,r2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xA3:
         {
	  strcat(Result,"CP  r1,Ir2"); 
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xA4:
         {
	  strcat(Result,"CP  "); //CP  R2,R1
	  strcat(Result,"R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xA5:
         {
	  strcat(Result,"CP  "); //CP IR2,R1
	  strcat(Result,"@R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xA6:
         {
	  strcat(Result,"CP  "); // CP  R1,IM
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xA7:
         {
	  strcat(Result,"CP  "); // CP  IR1,IM
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xAF:{ strcat(Result,"RET"); break;}

     case 0xB0:
         {
	  strcat(Result,"CLR  "); // CLR R1
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xB1:
         {
	  strcat(Result,"CLR  "); //CLR IR1
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xB2:
         {
	  strcat(Result,"XOR  "); //XOR r1,r2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xB3:
         {
	  strcat(Result,"XOR  "); //XOR r1,Ir2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xB4:
         {
	  strcat(Result,"XOR  "); //XOR R2,R1
	  strcat(Result,"R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xB5:
         {
	  strcat(Result,"XOR  "); //XOR IR2,R1
	  strcat(Result,"@R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xB6:
         {
	  strcat(Result,"XOR  "); //XOR R1,IM
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xB7:
         {
	  strcat(Result,"XOR  "); //XOR IR1,IM
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xBF:{ strcat(Result,"IRET"); break;}

     case 0xC0:
         {
	  strcat(Result,"RRC  "); //RRC R1
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xC1:
         {
	  strcat(Result,"RRC  "); //RRC IR1
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xC2:
         {
	  strcat(Result,"LDC  "); //LDc r1,Irr2
	  strcat(Result,"@rr");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xC3:
         {
	  strcat(Result,"LDCI "); //LDCI Ir1,Irr2
	  strcat(Result,"@rr");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xC4:
     case 0xC5:
     case 0xC6:{ strcat(Result,"-------"); break;}
     case 0xC7:{ strcat(Result,"LD r1,x,R2"); break;}
     case 0xCF:{ strcat(Result,"RCF"); break;}

     case 0xD0:
         {
	  strcat(Result,"SRA  "); //SRA R1
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xD1:
         {
	  strcat(Result,"SRA  "); //SRA IR1
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xD2:
         {
	  strcat(Result,"LDC  "); //LDC Irr1,r2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@rr");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xD3:
         {
	  strcat(Result,"LDCI "); //LDCI Irr1,Ir2
	  strcat(Result,"@r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@rr");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xD4:
         {
	  strcat(Result,"CALL "); //CALL Irr1
	  strcat(Result,"@rr");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xD5:{ strcat(Result,"-------"); break;}
     case 0xD6:
         { 
	  strcat(Result,"CALL ");	// CALL DA 
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xD7:{ strcat(Result,"LD r2,x,R1"); break;}
     case 0xDF:{ strcat(Result,"SCF"); break;}

     case 0xE0:
         {
	  strcat(Result,"RR   "); //RR R1
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xE1:
         {
	  strcat(Result,"RR   "); //RR  IR1
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xE2:{ strcat(Result,"-------"); break;}
     case 0xE3:
         {
	  strcat(Result,"LD   "); //LD r1,Ir2
	  strcat(Result,"r");
	  ByteToHex((Code01>>4)&0x0f,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@r");
	  ByteToHex(Code01&0x0f,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xE4:
         {
	  strcat(Result,"LD   "); // LD R2,R1
	  strcat(Result,"R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xE5:
         {
	  strcat(Result,"LD  "); //LD IR2,R1
	  strcat(Result,"@R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xE6:
         { 
	  strcat(Result,"LD   "); // LD R1,IM
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xE7:
         {
	  strcat(Result,"LD   ");  //LD IR1,IM
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  strcat(Result,",#");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xEF:{ strcat(Result,"CCF"); break;}

     case 0xF0:
         {
	  strcat(Result,"SWAP "); //SWAP R1
	  strcat(Result,"R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xF1:
         {
	  strcat(Result,"SWAP "); //SWAP IR1
	  strcat(Result,"@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xF2:{ strcat(Result,"-------"); break;}
     case 0xF3:
         {
	  strcat(Result,"LD  "); //LD Ir1,r2
	  strcat(Result,"@r");
	  ByteToHex((Code01>>4)&0x0F,Buffer); strcat(Result,Buffer);
	  strcat(Result,",r");
	  ByteToHex(Code01&0x0F,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xF4:{ strcat(Result,"-------"); break;}
     case 0xF5:
         {
	  strcat(Result,"LD   "); // LD R2,IR1
	  strcat(Result,"R");
	  ByteToHex(Code02,Buffer); strcat(Result,Buffer);
	  strcat(Result,",@R");
	  ByteToHex(Code01,Buffer); strcat(Result,Buffer);
	  break;
	 }
     case 0xF6:
     case 0xF7:{ strcat(Result,"-------"); break;}
     case 0xFF:{ strcat(Result,"NOP"); break;}

/*
     case 0x00:{ strcat(Result,""); break;}
*/
    }

    /* Align the commands to equal length for good-looking */
    for (i=0,j=Alignment-strlen(Result);i<j;i++)
     strcat(Result," ");
    strcat(ExtResult,Result);
}
