/* ДИЗАССЕМБЛЕР 8080 */
/* Sept.17, 1993 */
# include <stdio.h>
# include <dos.h>
# include <conio.h>
# include <string.h>
# define Ok 0
# define Error 1
# define MaxLength 16384
# define MaxLabel1 2048
# define MaxLabel2 2048

void GotoXY();
int
 PrtAddr(),PrtAddrH(); PrintHex(); PrintHex1(); PrintCom1(); 
 PrintCom2(); PrintCom3(); ReadHex(); 
 PrtRegRP1(),PrtRegRRR(),PrtRegR(),PrtRegRP2(),
 PrtRegRP3(),PrtFL1(),PrtFL2(),
 PrintCh(),PrintStr(),SaveCh(),ReadString(),
 InclTbl(),TestTbl();
 ReadHexAddr(); PrtAddr1(); TestLenCom();
//char toupper();
 
 FILE *FpW,*FpR;

main(int argc,char *argv[])
{
 static unsigned int Count,BegAddr,EndAddr;
 /* Массив для данных из файла */
 static unsigned int Data[MaxLength];

 /* Таблица адресов для команд CALL и JMP (условных и безусловных) */
 static unsigned int TblJmp[MaxLabel1];
 static unsigned int CountTblJmp;
 /* Таблица адресов для команд LXI, LDA, STA, LHLD, SHLD */
 static unsigned int TblDat[MaxLabel2];
 static unsigned int CountTblDat;

 static unsigned int Length,I,Listing;
 unsigned int i,OldY;
 signed int R,Flag;

 char FileNameR[40];
 char FileNameW[40];

 if(argc!=3)
 {
  cputs("dis8080 <fileobj> <fileasm>\r\n");
  goto Exit_;
 }
 strcpy(FileNameR,argv[1]);
 strcpy(FileNameW,argv[2]);

 for(Flag=0,i=0; i<strlen(FileNameR); i++)
 {
  if(FileNameR[i]=='.') Flag=1;
 }
 if(Flag==0) strcat(FileNameR,".obj");

 //textcolor(WHITE);
 //textbackground(BLACK);
 //clrscr();
 cputs("Disassembler 8080");
 //cprintf("\n\rCode file %s",FileNameR);

/* Open file for read */
 if((FpR=fopen(FileNameR,"rb"))==NULL)
 {
  //cprintf("\n\rCan't open file %s ",FileNameR);
  goto Exit;
 }

 do
 {
  //clreol();
  cputs("\r\nBegin address:");
 }
 while((ReadHexAddr(&BegAddr))==Error);

 do
 {
  cputs("\r\nSelect mode:");
  cputs("\n\r 1 - Listing file");
  cputs("\n\r 2 - Assembler file");
  R=getch();
 }
 while(R!='1' && R!='2');

 if(R=='1') Listing=1;
 else Listing=0;

 for(Flag=0,i=0; i<strlen(FileNameW); i++)
 {
  if(FileNameW[i]=='.') Flag=1;
 }
 if(Flag==0)
 {
  if(Listing) strcat(FileNameW,".lst");
  else strcat(FileNameW,".asm");
 }

 if(Listing) printf("\n\rListing file %s",FileNameW);
 else printf("\n\rAssembler file %s",FileNameW);
 if((FpW=fopen(FileNameW,"wb"))==NULL)
 {
  printf("\n\rCan't open file %s",FileNameW);
  goto Exit;
 }

 if(fclose(FpW)!=(int)NULL)
  goto Exit;

/* Open file for append */
 if((FpW=fopen(FileNameW,"ab"))==NULL)
 {
  printf("\n\rCan't open file %s ",FileNameW);
  goto Exit;
 }

Length=MaxLength;
for (I=0; I<MaxLength; I++)
{
 R=fgetc(FpR);
 if (R==EOF)
 {
  Length=I;
  break;
 }
 Data[I]=R;
}

EndAddr=BegAddr+Length;
cputs("\r\n");

// OldY=wherey();
// GotoXY(OldY,1);
// cputs("Addr:");
// GotoXY(OldY,11);
// cputs("Labels:");
// GotoXY(OldY,23);
// cputs("Data:");

/* Первый проход: */
/* Занесение адресов в таблицы для последующей расстановки меток */
CountTblJmp=0;
CountTblDat=0;

I=0;
while(1)
{
   if(I>Length) break;
   R=Data[I++];
   /* Проверка на CALL, JMP */
   if(R==0xCD || R==0xC3) goto LabelFnd1;
   /* Проверка на IN, OUT    */
   if((R&=0xF7)==0xD3) goto LabelNo2;
   /* Проверка на LDA, STA, LHLD, SHLD */
   if((R&=0xE7)==0x22) goto LabelFnd2;
   /* Проверка на MVI, ADI и т.д. */
   R&=0xC7;
   if(R==0x06 || R==0xC6) goto LabelNo2;
   /* Проверка на условный JMP и CALL */
   if(R==0xC2 || R==0xC4) goto LabelFnd1;
   R=Data[--I];
   I++;
   /* Проверка на LXI */
   if((R&=0xCF)==0x01) goto LabelFnd2;
   goto LabelNo;
LabelFnd1:
  R=(int)(Data[I+1]<<8)+Data[I];
  I+=2;
  if(InclTbl(R,&CountTblJmp,TblJmp,MaxLabel1)==Error)
  {
    cputs("\r\nПереполнение таблицы адресов 1");
    goto Exit;
  }
  GotoXY(OldY,18);
//  textcolor(RED);
  PrtAddr1(CountTblJmp);
  goto LabelNo;
LabelFnd2:
  R=(int)(Data[I+1]<<8)+Data[I];
  I+=2;
  if(InclTbl(R,&CountTblDat,TblDat,MaxLabel2)==Error)
  {
   cputs("\r\nПереполнение таблицы адресов 2");
   goto Exit;
  }
  GotoXY(OldY,28);
//  textcolor(GREEN);
  PrtAddr1(CountTblDat);
  goto LabelNo;
LabelNo2:
 I++;
LabelNo: ;
 GotoXY(OldY,6);
 //textcolor(WHITE);
 PrtAddr1(BegAddr+I);
}

 cputs("\r\n");
// textcolor(WHITE);
// textbackground(BLACK);

/* Первый проход завершен, таблицы заполнены */

// textcolor(GREEN);
 cputs("\r\n");

 Count=0;
 if(Listing)
 {
   PrtAddr(BegAddr);
   PrintStr("            ORG  ");
   PrtAddr(BegAddr);
   PrintStr("H\r\n");
 }
 else
 {
   PrintStr("      ORG  ");
   if(((BegAddr>>12) & 0x0F)>9)
    PrintStr("0");
   PrtAddr(BegAddr);
   PrintStr("H\r\n");
 }
while(1)
{
  if(TestTbl((BegAddr+Count),&CountTblDat,TblDat)==Ok)
  {
   PrintStr(";L");  /* Это может быть метка */
   PrtAddr(BegAddr+Count);
   PrintStr(":\r\n");
   putch('\r');
  }

  if(TestTbl((BegAddr+Count),&CountTblJmp,TblJmp)==Ok)
  {
   PrintStr("L");  /* Это метка */
   PrtAddr(BegAddr+Count);
   PrintStr(":");
  }
  else
  {
   if(Listing)
   {
    /* Печать адреса */
     PrtAddr(BegAddr+Count);
     PrintStr("  ");
   }
   else
   PrintStr("      ");
  }

   if(Count>=Length) break;

   /* Печать полного кода команды */
   switch(TestLenCom(Data[Count]))
   {
     case 3:
       /* Трехбайтовая команда */
   if(Listing)
    {  PrintHex(Data[Count]);
       PrintCh(' ');
       PrintHex(Data[Count+1]);
       PrintCh(' ');
       PrintHex(Data[Count+2]);
       PrintStr("  ");
     }
      PrintCom3(Data[Count],Data[Count+1]+((Data[Count+2]<<8)&0xFF00),
                BegAddr,EndAddr);
       Count+=3;
       break;
     case 2:
       /* Двухбайтовая команда */
   if(Listing)
    {   PrintHex(Data[Count]);
       PrintCh(' ');
       PrintHex(Data[Count+1]);
       PrintStr("     ");
     }
     PrintCom2(Data[Count],Data[Count+1]);
     Count+=2;
     break;
    case 1:
       /* Однобайтовая команда */
   if(Listing)
    {   PrintHex(Data[Count]);
       PrintStr("        ");
     }
       PrintCom1(Data[Count]);
       Count++;
       break;
   }
  PrintStr("\r\n");
}
 if(Listing)
 {
   /* Печать инструкции END */
   PrintStr("          END\r\n");
 }
 else
 PrintStr("END\r\n");

Exit:
 if(fclose(FpR)!=0) printf("Error write file %s\r\n",FileNameR);
 if(fclose(FpW)!=0) printf("Error write file %s\r\n",FileNameW);
Exit_:
;
}

int PrintHex(Chr)
int Chr;
{
  int Rab;

  Rab=Chr>>4;
  Rab&=0x0f;
  if (Rab<10) PrintCh('0'+Rab);
    else PrintCh('A'-10+Rab);
  Rab=(int)Chr;
  Rab&=0x0f;
  if (Rab<10) PrintCh('0'+Rab);
    else PrintCh('A'-10+Rab);
}

int PrintHexH(Chr)
int Chr;
{
  if(Chr>=0xA0) PrintCh('0');
 PrintHex(Chr);
 PrintCh('H');
}

int PrtAddrH(Addr)
int Addr;
{
  int Rab;

  Rab=(Addr>>8) & 0xFF;
  if(Rab>=0xA0) PrintCh('0');
  PrintHex(Rab);
	  PrintHex(Addr & 0xFF);
  PrintCh('H');
}

int PrtAddr(Addr)
unsigned int Addr;
{
  PrintHex((Addr>>8) & 0xFF);
  PrintHex(Addr & 0xFF);
}

int PrtRegRP1(A)
int A;
{
  if(A==0) PrintCh('B');
  else
  if(A==1) PrintCh('D');
  else
  if(A==2) PrintCh('H');
}

int PrtRegRRR(A)
int A;
{
  PrtRegR((A>>3) & 0x07);
  PrintCh(',');
  PrtRegR(A & 0x07);
}

int PrtRegR(A)
int A;
{
   if(A==0) PrintCh('B');
   else
   if(A==1) PrintCh('C');
   else
   if(A==2) PrintCh('D');
   else
   if(A==3) PrintCh('E');
   else
   if(A==4) PrintCh('H');
   else
   if(A==5) PrintCh('L');
   else
   if(A==6) PrintCh('M');
   else
   if(A==7) PrintCh('A');
}

int PrtRegRP2(A)
int A;
{
  if(A==3) PrintStr("SP");
  else
  PrtRegRP1(A);
}

int PrtRegRP3(A)
int A;
{
  if(A==3) PrintStr("PSW");
  else
  PrtRegRP1(A);
}

int PrtFL1(A)
int A;
{
  if(A==0) PrintStr("NZ  ");
  else
  if(A==1) PrintStr("Z   ");
  else
  if(A==2) PrintStr("NC  ");
  else
  if(A==3) PrintStr("C   ");
  else
  if(A==4) PrintStr("PO  ");
  else
  if(A==5) PrintStr("PE  ");
  else
  if(A==6) PrintStr("P   ");
  else
  if(A==7) PrintStr("M   ");
}

int PrtFL2(A)
int A;
{
  if(A==0) PrintStr("NZ");
  else
  if(A==1) PrintStr("Z");
  else
  if(A==2) PrintStr("NC");
  else
  if(A==3) PrintStr("C");
  else
  if(A==4) PrintStr("PO");
  else
  if(A==5) PrintStr("PE");
  else
  if(A==6) PrintStr("P");
  else
  if(A==7) PrintStr("M");
  PrintCh(',');
}

int PrtAddr1(Address)
unsigned int Address;
{
 int i;
  i=PrintHex1((Address>>8) & 0xFF);
  i=PrintHex1(Address & 0xFF);
}

int PrintHex1(Chr)
int Chr;
{
  int Rab;
  Rab=(Chr>>4)&0x0F;
  if (Rab<10) putch('0'+Rab);
    else putch('A'-10+Rab);
  Rab=Chr&0x0F;
  if (Rab<10) putch('0'+Rab);
    else putch('A'-10+Rab);
}

/* Включение адреса в таблицу (если такого в ней нет) */
/* Addr - адрес
   *Numb - число уже занесенных элементов
   Tbl  - адрес таблицы
   SizeTbl - емкость таблицы
*/
int InclTbl(Addr, Numb,Tbl,SizeTbl)
unsigned int Addr; unsigned int *Numb;
            unsigned int *Tbl; unsigned int SizeTbl;
{
  int i,j;
  if((*Numb)==0)
  {
    if(((*Numb)+1)>=SizeTbl)
      return(Error);
    Tbl[*Numb]=Addr;
    (*Numb)++;
    return(Ok);
  }
  for(i=0; i<(*Numb); i++)
    if(Addr==Tbl[i]) return(-2);
    else
    if(Addr<Tbl[i])
    {
     if(((*Numb)+1)>=SizeTbl)
      return(Error);
      for(j=(*Numb); j>i; j--)
        Tbl[j]=Tbl[j-1];
      Tbl[i]=Addr;
      (*Numb)++;
      return(Ok);
    }

  if(((*Numb)+1)>=SizeTbl)
    return(Error);
  Tbl[*Numb]=Addr;
  (*Numb)++;
  return(Ok);
}

int TestTbl(Addr, Numb,Tbl)
unsigned int Addr;
unsigned int *Numb;
unsigned int *Tbl;
{
/*  int i;

  for(i=0; i<(*Numb); i++)
    if(Addr==Tbl[i]) return(Ok);
  return(Error);
*/
 int Left,Right,Middle;
 Left=0;
 Right=(*Numb)-1;
 while(Left<=Right)
 {
   Middle=(Left+Right)>>1;
   if(Tbl[Middle]<Addr) Left=Middle+1;
   else
   if(Tbl[Middle]>Addr) Right=Middle-1;
   else return(Ok);
 }
 return(Error);
}

/* Определение длины команды по коду операции */
int TestLenCom(Code)
int Code;
{ int Rab;
  Rab=Code;
   /* Проверка на CALL, JMP */
   if(Rab==0xCD || Rab==0xC3) return(3);
   /* Проверка на IN, OUT    */
   if((Rab&=0xF7)==0xD3) return(2);
   /* Проверка на LDA, STA, LHLD, SHLD */
   if((Rab&=0xE7)==0x22) return(3);
   /* Проверка на MVI, ADI и т.д. */
   Rab&=0xC7;
   if(Rab==0x06 || Rab==0xC6) return(2);
   /* Проверка на условный JMP и CALL */
   if(Rab==0xC2 || Rab==0xC4) return(3);
   Rab=Code;
   /* Проверка на LXI */
   if((Rab & 0xCF)==0x01) return(3);
   return(1);
}

int PrintCom3(Code,Addr,BegAddr,EndAddr)
int Code;int Addr;int BegAddr;int EndAddr;
{
   if(Code==0x2A)
   { PrintStr("LHLD ");
     PrtAddrH(Addr);
     if(Addr>=BegAddr && Addr<=EndAddr)
     {
       PrintStr("  ; L");  /* Это может быть метка */
       PrtAddr(Addr);
     }
     else
       PrintStr("  ; !");
   }
   else
   if(Code==0x22)
   { PrintStr("SHLD ");
     PrtAddrH(Addr);
     if(Addr>=BegAddr && Addr<=EndAddr)
     {
       PrintStr("  ; L");  /* Это может быть метка */
       PrtAddr(Addr);
     }
     else
       PrintStr("  ; !");
   }
   else
   if(Code==0x3A)
   { PrintStr("LDA  ");
     PrtAddrH(Addr);
     if(Addr>=BegAddr && Addr<=EndAddr)
     {
       PrintStr("  ; L");  /* Это может быть метка */
       PrtAddr(Addr);
     }
     else
       PrintStr("  ; !");
   }
   else
   if(Code==0x32)
   { PrintStr("STA  ");
     PrtAddrH(Addr);
     if(Addr>=BegAddr && Addr<=EndAddr)
     {
       PrintStr("  ; L");  /* Это может быть метка */
       PrtAddr(Addr);
     }
     else
       PrintStr("  ; !");
   }
   else
   if(Code==0xC3)
   { PrintStr("JMP  ");
     if(Addr>=BegAddr && Addr<=EndAddr)
     {
       PrintStr("L");  /* Это метка */
       PrtAddr(Addr);
     }
     else
     {
       PrtAddrH(Addr);
       PrintStr("  ; !");
     }
   }
   else
   if(Code==0xCD)
   { PrintStr("CALL ");
     if(Addr>=BegAddr && Addr<=EndAddr)
     {
       PrintStr("L");  /* Это метка */
       PrtAddr(Addr);
     }
     else
     {
       PrtAddrH(Addr);
       PrintStr("  ; !");
     }
   }
   else
   if((Code & 0xCF)==0x01)
   { PrintStr("LXI  ");
     PrtRegRP2((Code>>4) & 0x03);
     PrintCh(',');
     PrtAddrH(Addr);
     if(Addr>=BegAddr && Addr<=EndAddr)
     {
       PrintStr("  ; L");  /* Это может быть метка */
       PrtAddr(Addr);
     }
     else
       PrintStr("  ; !");
   }
   else
   if((Code & 0xC7)==0xC4)
   { PrintStr("C");  /* Условный CALL */
     PrtFL1((Code>>3) & 0x07);
     if(Addr>=BegAddr && Addr<=EndAddr)
     {
       PrintStr("L");  /* Это метка */
       PrtAddr(Addr);
     }
     else
     {
       PrtAddrH(Addr);
       PrintStr("  ; !");
     }
   }
   else
   if((Code & 0xC7)==0xC2)
   { PrintStr("J");  /* Условный JMP */
     PrtFL1((Code>>3) & 0x07);
     if(Addr>=BegAddr && Addr<=EndAddr)
     {
       PrintStr("L");  /* Это метка */
       PrtAddr(Addr);
     }
     else
     {
       PrtAddrH(Addr);
       PrintStr("  ; !");
     }
   }
}

int PrintCom2(Code,Data)
int Code;
int Data;
{
   if(Code==0xE6)
   { PrintStr("ANI  ");
     PrintHexH(Data);
   }
   else
   if(Code==0xF6)
   { PrintStr("ORI  ");
     PrintHexH(Data);
   }
   else
   if(Code==0xDB)
   { PrintStr("IN   ");
     PrintHexH(Data);
   }
   else
   if(Code==0xD3)
   { PrintStr("OUT  ");
     PrintHexH(Data);
   }
   else
   if(Code==0xEE)
   { PrintStr("XRI  ");
     PrintHexH(Data);
   }
   else
   if(Code==0xC6)
   { PrintStr("ADI  ");
     PrintHexH(Data);
   }
   else
   if(Code==0xCE)
   { PrintStr("ACI  ");
     PrintHexH(Data);
   }
   else
   if(Code==0xD6)
   { PrintStr("SUI  ");
     PrintHexH(Data);
   }
   else
   if(Code==0xDE)
   { PrintStr("SBI  ");
     PrintHexH(Data);
   }
   else
   if(Code==0xFE)
   { PrintStr("CPI  ");
     PrintHexH(Data);
   }
   else
   if((Code & 0xC7)==0x06)
   { PrintStr("MVI  ");
     PrtRegR((Code>>3) & 0x07);
     PrintCh(',');
     PrintHexH(Data);
   }
}

int PrintCom1(Code)
int Code;
{
   if(Code==0x76)
     PrintStr("HLT");
   else
   if((Code & 0xC0)==0x40)
   { PrintStr("MOV  ");
     PrtRegRRR(Code);
   }
   else
   if(Code==0x2F)
     PrintStr("CMA");
   else
   if(Code==0x07)
     PrintStr("RLC");
   else
   if(Code==0x0F)
     PrintStr("RRC");
   else
   if(Code==0x17)
     PrintStr("RAL");
   else
   if(Code==0x1F)
     PrintStr("RAR");
   else
   if(Code==0x37)
     PrintStr("STC");
   else
   if(Code==0x3F)
     PrintStr("CMC");
   else
   if(Code==0xE9)
     PrintStr("PCHL");
   else
   if(Code==0xC9)
     PrintStr("RET");
   else
   if(Code==0xFB)
     PrintStr("EI");
   else
   if(Code==0xF3)
     PrintStr("DI");
   else
   if(Code==0x27)
     PrintStr("DAA");
   else
   if(Code==0xEB)
     PrintStr("XCHG");
   else
   if(Code==0xE3)
     PrintStr("XTHL");
   else
   if(Code==0xF9)
     PrintStr("SPHL");
   else
   if(Code==0)
     PrintStr("NOP");
   else
   if((Code & 0xCF)==0x0a)
   { PrintStr("LDAX ");
     PrtRegRP1((Code>>4)&0x03);
   }
   else
   if((Code & 0xCF)==0x02)
   { PrintStr("STAX ");
     PrtRegRP1((Code>>4) & 0x03);
   }
   else
   if((Code & 0xCF)==0xC5)
   { PrintStr("PUSH ");
     PrtRegRP3((Code>>4) & 0x03);
   }
   else
   if((Code & 0xCF)==0xC1)
   { PrintStr("POP  ");
     PrtRegRP3((Code>>4) & 0x03);
   }
   else
   if((Code & 0xF8)==0xA0)
   { PrintStr("ANA  ");
     PrtRegR(Code&0x07);
   }
   else
   if((Code & 0xF8)==0xB0)
   { PrintStr("ORA  ");
     PrtRegR(Code&0x07);
   }
   else
   if((Code & 0xF8)==0xA8)
   { PrintStr("XRA  ");
     PrtRegR(Code&0x07);
   }
   else
   if((Code & 0xC7)==0x04)
   { PrintStr("INR  ");
     PrtRegR((Code>>3) & 0x07);
   }
   else
   if((Code & 0xC7)==0x05)
   { PrintStr("DCR  ");
     PrtRegR((Code>>3) & 0x07);
   }
   else
   if((Code & 0xCF)==0x03)
   { PrintStr("INX  ");
     PrtRegRP2((Code>>4) & 0x03);
   }
   else
   if((Code & 0xCF)==0x0B)
   { PrintStr("DCX  ");
     PrtRegRP2((Code>>4) & 0x03);
   }
   else
   if((Code & 0xC7)==0xC0)
   { PrintStr("R");  /* Условный RET */
     PrtFL1((Code>>3) & 0x07);
   }
   else
   if((Code & 0xF8)==0x80)
   { PrintStr("ADD  ");
     PrtRegR(Code & 0x07);
   }
   else
   if((Code & 0xF8)==0x88)
   { PrintStr("ADC  ");
     PrtRegR(Code & 0x07);
   }
   else
   if((Code & 0xF8)==0x90)
   { PrintStr("SUB  ");
     PrtRegR(Code & 0x07);
   }
   else
   if((Code & 0xF8)==0x98)
   { PrintStr("SBB  ");
     PrtRegR(Code & 0x07);
   }
   else
   if((Code & 0xF8)==0xB8)
   { PrintStr("CMP  ");
     PrtRegR(Code & 0x07);
   }
   else
   if((Code & 0xCF)==0x09)
   { PrintStr("DAD  ");
     PrtRegRP2((Code>>4) & 0x03);
   }
   else
   if((Code & 0xC7)==0xC7)
   { PrintStr("RST  ");
     PrintCh(((Code>>3)&0x07)+'0');
   }
   else
   { PrintStr("DB   ");
     PrintHexH(Code);
   }
}

int ReadHexAddr(Addr)
int *Addr;
{
  int Rab,Chr;

  Chr=0;
  if(ReadHex(&Rab)==Error) return(Error);
  Chr|=(Rab<<12) & 0xF000;
  if(ReadHex(&Rab)==Error) return(Error);
  Chr|=(Rab<<8)  & 0x0F00;
  if(ReadHex(&Rab)==Error) return(Error);
  Chr|=(Rab<<4)  & 0x00F0;
  if(ReadHex(&Rab)==Error) return(Error);
  Chr|=Rab & 0x000F;
  *Addr=Chr;
  return(Ok);
}

int ReadHex(Code)
int *Code;
{
  int Chr;
  while((Chr=getch())==0)
   getch();
//  Chr=toupper(Chr);
  putch(Chr);
  if(Chr>='0' && Chr<='9')
  {
   *Code=Chr-'0';
   return(Ok);
  }
  else
  if(Chr>='A' && Chr<='F')
  {
   *Code=Chr-'A'+0x0A;
   return(Ok);
  }
  return(Error);
}

void GotoXY(x,y)
int x;int y;
{
  union REGS r;

   r.h.ah=2; /* функция установки курсора */
   r.h.dl=y; /* координата колонки       */
   r.h.dh=x; /* координата строки        */
   r.h.bh=0; /* видео страница           */
   int86(0x10,&r,&r);
}

int PrintStr(Stroka)
char *Stroka;
{
/*  cputs(Stroka); */
  if(fputs(Stroka,FpW)==EOF) return(Error);
  else return(Ok);
}

int PrintCh(Ch)
char Ch;
{
/*  putch(Ch); */
  if(fputc(Ch,FpW)==EOF)
  {
   cputs("Write error !");
   return(Error);
  }
  else return(Ok);
}

