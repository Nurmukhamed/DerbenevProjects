unit connect;
{
Uses serial interface to connect to a remote controller for processing
infrared signals from remote control units.
}
interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Menus, CommInt;

type
  TForm1 = class(TForm)
    Comm1: TComm;
    DisplayDataBox1: TEdit;
    DisplayDataBox2: TEdit;
    RxByteCounterBox: TEdit;
    Clear: TButton;
    ButtonCOM1: TRadioButton;
    ButtonCOM2: TRadioButton;
    ByteCountLabel: TLabel;
    GetDataHighButton: TButton;
    GetDataLowButton: TButton;
    GetDataProcButton: TButton;
    MainMenu1: TMainMenu;
    File1: TMenuItem;
    Set1: TMenuItem;
    Exit1: TMenuItem;
    GetDelayValueBox: TEdit;
    DelayValueLabel: TLabel;
    SpeedLabel: TLabel;
    DisplayCommandBox: TEdit;
    SkipNumberLabel: TLabel;
    SkipNumberBox: TEdit;
    procedure ButtonCOM1Click(Sender: TObject);
    procedure ButtonCOM2Click(Sender: TObject);
    procedure Comm1RxChar(Sender: TObject; Count: Integer);
    procedure ClearClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure DisplayBuffer;
    procedure DisplayCounter;
    procedure ClearBuffer;
    procedure DisplayErrorMessage;
    procedure GetDataHighButtonClick(Sender: TObject);
    function ByteToHex(Symbol:char): string;
    procedure GetDataLowButtonClick(Sender: TObject);
    procedure GetDataProcButtonClick(Sender: TObject);
    procedure Exit1Click(Sender: TObject);
    procedure GetDelayValueBoxExit(Sender: TObject);
    procedure SkipNumberBoxExit(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;
type
  TAboutBox = class(TForm)
    Label1: TLabel;
    Label2: TLabel;
    Button1: TButton;
    procedure Button1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;
const BufferLength=4096;
var
 AboutBox: TAboutBox;

 CheckFlag: boolean;
 CheckSymbol: char;

  Form1: TForm1;
  ComPortNumber: integer;
  ReadBuffer:    Array[0..4096] of char;
  ReadBufferPointer:            integer;
  ReadBuffer1:    Array[0..4096] of char;
  ResultText: string;
  ReadCount:     integer;
  DelayValue:    integer;
  SkipValue:    integer;
  ResultsFile:   file of char;

implementation

{$R *.DFM}


procedure TForm1.ButtonCOM1Click(Sender: TObject);
begin
     if ComPortNumber=2 then
      begin
        Comm1.Close;
        Comm1.DeviceName:='Com1';
        Comm1.Open;
        ComPortNumber:=1;
      end;
end;

procedure TForm1.ButtonCOM2Click(Sender: TObject);
begin
     if ComPortNumber=1 then
      begin
        Comm1.Close;
        Comm1.DeviceName:='Com2';
        Comm1.Open;
        ComPortNumber:=2;
      end;
end;

procedure TForm1.Comm1RxChar(Sender: TObject; Count: Integer);
var i:integer;
begin
     ReadCount:=Count;
     if ReadCount>0 then Comm1.Read(ReadBuffer1,ReadCount);
     if CheckFlag=true then
     begin
      CheckFlag:=False;
      if CheckSymbol<>ReadBuffer1[ReadCount-1] then
      begin
           DisplayErrorMessage;
      end;
     end
     else
     begin
          for i:=0 to (ReadCount-1) do
          begin
               ReadBuffer[ReadBufferPointer]:=ReadBuffer1[i];
               ReadBufferPointer:=ReadBufferPointer+1;
          end;
     end;
     DisplayBuffer;
     DisplayCounter;
end;

function TForm1.ByteToHex(Symbol:char):string;
var TempResult: string;
    h,l:integer;
begin
    TempResult:='';
    h:=ord(symbol);
    l:=(h shr 4) and 15;
    if l<=9 then TempResult:=TempResult+chr(ord('0')+l)
    else TempResult:=TempResult+chr(ord('A')-10+l);
    l:=h and 15;
    if l<=9 then TempResult:=TempResult+chr(ord('0')+l)
    else TempResult:=TempResult+chr(ord('A')-10+l);
    ByteToHex:=TempResult;
end;

procedure TForm1.DisplayBuffer;
Const
     DisplayCommandLength=4;
     DisplayDataLength=32;
var i:integer;
begin
{Prepare Result text}
    ResultText:='';
    for i:=0 to DisplayCommandLength-1 do
    begin
     ResultText:=ResultText+ByteToHex(ReadBuffer[i])+' ';
    end;
    DisplayCommandBox.Text:=ResultText;

    ResultText:='';
    for i:=DisplayCommandLength to DisplayCommandLength+DisplayDataLength-1 do
    begin
     ResultText:=ResultText+ByteToHex(ReadBuffer[i])+' ';
    end;
    DisplayDataBox1.Text:=ResultText;

    ResultText:='';
    for i:=DisplayCommandLength+DisplayDataLength to DisplayCommandLength+2*DisplayDataLength-1 do
    begin
     ResultText:=ResultText+ByteToHex(ReadBuffer[i])+' ';
    end;
    DisplayDataBox2.Text:=ResultText;
end;

procedure TForm1.DisplayCounter;
begin
     RxByteCounterBox.Text:=IntToStr(ReadBufferPointer);
end;

procedure TForm1.ClearBuffer;
var i:integer;
begin
     for i:=0 to BufferLength do
     begin
      ReadBuffer[i]:=chr(0);
     end;
  ReadBufferPointer:=0;
  ResultText:='';
end;

procedure TForm1.ClearClick(Sender: TObject);
begin
     ClearBuffer;
     DisplayBuffer;
     DisplayCounter;
end;

procedure TForm1.FormActivate(Sender: TObject);
begin
     ComPortNumber:=1;
     Comm1.Open;
     ReadBufferPointer:=0;
     DisplayBuffer;
     DisplayCounter;
     DelayValue:=20;
     SkipValue:=0;
     GetDelayValueBox.Text:=IntTostr(DelayValue);
     GetDelayValueBox.Text:=IntTostr(SkipValue);
     CheckFlag:=false;
     AssignFile(ResultsFile,'results.txt');
     Rewrite(ResultsFile);
end;

procedure TForm1.GetDataHighButtonClick(Sender: TObject);
var Buff: array[0..3] of char;
    Count:integer;
begin
     ClearBuffer;
     Buff:='UH';
     Buff[2]:=chr(DelayValue);
     Buff[3]:=chr(SkipValue);
     Count:=4;{StrLen(Buff);}
     Comm1.Write(Buff,Count);
     DisplayBuffer;
     DisplayCounter;
end;

procedure TForm1.GetDataLowButtonClick(Sender: TObject);
var Buff: Array[0..3] of char;
    Count:integer;
begin
     ClearBuffer;
     Buff:='UL';
     Buff[2]:=chr(DelayValue);
     Buff[3]:=chr(SkipValue);
     Count:=4; {StrLen(Buff);}
     Comm1.Write(Buff,Count);
     DisplayBuffer;
     DisplayCounter;
end;

procedure TForm1.GetDataProcButtonClick(Sender: TObject);
var Buff: Array[0..3] of char;
    Count:integer;
begin
     ClearBuffer;
     Buff:='EH';
     Buff[2]:=chr(DelayValue);
     Buff[3]:=chr(SkipValue);
     Count:=4;{StrLen(Buff);}
     Comm1.Write(Buff,Count);
     DisplayBuffer;
     DisplayCounter;
end;

procedure TForm1.DisplayErrorMessage;
Begin
    DisplayDataBox1.Text:='Error: sent and received data mismatch';
End;

procedure TAboutBox.Button1Click(Sender: TObject);
begin
     Close;
end;

procedure TForm1.Exit1Click(Sender: TObject);
begin
     CloseFile(ResultsFile);
     Close;
end;

procedure TForm1.GetDelayValueBoxExit(Sender: TObject);
begin
     DelayValue:=StrToInt(GetDelayValueBox.Text);
     if DelayValue<1 then
     Begin
          DelayValue:=1;
          GetDelayValueBox.Text:=IntTostr(DelayValue);
          Beep;
     End
     else
     if DelayValue>255 then
     Begin
          DelayValue:=255;
          GetDelayValueBox.Text:=IntTostr(DelayValue);
          Beep;
     End;
end;

procedure TForm1.SkipNumberBoxExit(Sender: TObject);
begin
     SkipValue:=StrToInt(SkipNumberBox.Text);
     if SkipValue<0 then
     Begin
          SkipValue:=0;
          SkipNumberBox.Text:=IntTostr(SkipValue);
          Beep;
     End
     else
     if SkipValue>255 then
     Begin
          SkipValue:=255;
          SkipNumberBox.Text:=IntTostr(SkipValue);
          Beep;
     End;
end;

end.

