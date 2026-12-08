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
    Label1: TLabel;
    GetDataHighButton: TButton;
    GetDataLowButton: TButton;
    GetDataProcButton: TButton;
    MainMenu2: TMainMenu;
    File1: TMenuItem;
    Exit1: TMenuItem;
    Preferences1: TMenuItem;
    SelectPort1: TMenuItem;
    BaudRate1: TMenuItem;
    procedure ButtonCOM1Click(Sender: TObject);
    procedure ButtonCOM2Click(Sender: TObject);
    procedure Comm1RxChar(Sender: TObject; Count: Integer);
    procedure ClearClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure DisplayBuffer;
    procedure DisplayCounter;
    procedure ClearBuffer;
    procedure GetDataHighButtonClick(Sender: TObject);
    function ByteToHex(Symbol:char): string;
    procedure GetDataLowButtonClick(Sender: TObject);
    procedure GetDataProcButtonClick(Sender: TObject);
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

  Form1: TForm1;
  ComPortNumber: integer;
  ReadBuffer:    Array[0..4096] of char;
  ReadBufferPointer:            integer;
  ReadBuffer1:    Array[0..4096] of char;
  ResultText: string;

  ReadCount:     integer;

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
     Comm1.Read(ReadBuffer1,ReadCount);
     for i:=0 to (ReadCount-1) do
     begin
      ReadBuffer[ReadBufferPointer]:=ReadBuffer1[i];
      ReadBufferPointer:=ReadBufferPointer+1;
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
Const DisplayDataLength=32;
var i:integer;
begin
{Prepare Result text}
    ResultText:='';
    for i:=0 to DisplayDataLength-1 do
    begin
     ResultText:=ResultText+ByteToHex(ReadBuffer[i])+' ';
    end;
    DisplayDataBox1.Text:=ResultText;

    ResultText:='';
    for i:=DisplayDataLength to 2*DisplayDataLength-1 do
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
end;

procedure TForm1.GetDataHighButtonClick(Sender: TObject);
var Buff: pchar;
    Count:integer;
begin
     ClearBuffer;
     Buff:='H';
     Count:=StrLen(Buff);
     Comm1.Write(Buff,Count);
     DisplayBuffer;
     DisplayCounter;
end;

procedure TForm1.GetDataLowButtonClick(Sender: TObject);
var Buff: pchar;
    Count:integer;
begin
     ClearBuffer;
     Buff:='L';
     Count:=StrLen(Buff);
     Comm1.Write(Buff,Count);
     DisplayBuffer;
     DisplayCounter;
end;

procedure TForm1.GetDataProcButtonClick(Sender: TObject);
var Buff: pchar;
    Count:integer;
begin
     ClearBuffer;
     Buff:='P';
     Count:=StrLen(Buff);
     Comm1.Write(Buff,Count);
     DisplayBuffer;
     DisplayCounter;
end;

procedure TAboutBox.Button1Click(Sender: TObject);
begin
     Close;
end;

end.

