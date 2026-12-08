unit connect;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Menus, CommInt;

type
  TForm1 = class(TForm)
    Comm1: TComm;
    MainMenu1: TMainMenu;
    Edit1: TEdit;
    Clear: TButton;
    ButtonCOM1: TRadioButton;
    ButtonCOM2: TRadioButton;
    Edit2: TEdit;
    Label1: TLabel;
    ButtonU: TButton;
    ButtonP: TButton;
    procedure ButtonCOM1Click(Sender: TObject);
    procedure ButtonCOM2Click(Sender: TObject);
    procedure Comm1RxChar(Sender: TObject; Count: Integer);
    procedure ClearClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure DisplayBuffer;
    procedure DisplayCounter;
    procedure ClearBuffer;
    procedure ButtonUClick(Sender: TObject);
    function ByteToHex(Symbol:char): string;
    procedure ButtonPClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

const BufferLength=4096;
var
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
var i:integer;
begin
{Prepare Result text}
    ResultText:='';
    for i:=0 to 33 do
    begin
     ResultText:=ResultText+ByteToHex(ReadBuffer[i])+' ';
    end;
    Edit1.Text:=ResultText;
end;

procedure TForm1.DisplayCounter;
begin
     Edit2.Text:=IntToStr(ReadBufferPointer);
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
end;

procedure TForm1.ButtonUClick(Sender: TObject);
var Buff: char;
    Count:integer;
begin
 ClearBuffer;
 Buff:='u';
 Count:=1;
 Comm1.Write(Buff,Count);
end;

procedure TForm1.ButtonPClick(Sender: TObject);
var Buff: char;
    Count:integer;
begin
 ClearBuffer;
 Buff:='p';
 Count:=1;
 Comm1.Write(Buff,Count);
end;

end.
