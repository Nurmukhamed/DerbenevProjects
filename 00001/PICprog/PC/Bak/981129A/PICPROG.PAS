unit picprog;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, CommInt,
  Menus, ComCtrls, StdCtrls, Buttons;

type
  TPICmain = class(TForm)
    MainMenu1: TMainMenu;
    FileOpen: TMenuItem;
    Help1: TMenuItem;
    About1: TMenuItem;
    OpenFileMenu: TMenuItem;
    ExitFromMain: TMenuItem;
    StatusBar1: TStatusBar;
    StaticText1: TStaticText;
    ReadButton: TButton;
    ProgramPICbutton: TButton;
    CheckBox1: TCheckBox;
    CheckBox2: TCheckBox;
    OpenDialog1: TOpenDialog;
    SaveAs1: TMenuItem;
    COM1: TRadioButton;
    COM2: TRadioButton;
    StaticText2: TStaticText;
    RxByteCounter: TStaticText;
    RxByteCounterBox: TStaticText;
    Comm1: TComm;
    procedure OpenFileMenuClick(Sender: TObject);
    procedure ReadButtonClick(Sender: TObject);
    procedure COM1Click(Sender: TObject);
    procedure COM2Click(Sender: TObject);
    procedure Comm1RxChar(Sender: TObject; Count: Integer);
    procedure DisplayCounter;
//    procedure ClearBuffer;
    procedure ExitFromMainClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);

  private
    { Private declarations }
  public
    { Public declarations }
  end;

const
  BufferLength=4096;

var
  PICmain: TPICmain;
  ComPortNumber: integer;
  ReadCount: integer;
  ReadBufferPointer:            integer;
  ReadBuffer, ReadBuffer1:    Array[0..32767] of char;
  SourceFile: string;

implementation

{$R *.DFM}

procedure TPICmain.OpenFileMenuClick(Sender: TObject);
begin
  if OpenDialog1.Execute then
  Begin
    StatusBar1.SimpleText:=OpenDialog1.FileName;
    ProgramPICbutton.Enabled:=true;
  End;
end;

procedure TPICmain.ReadButtonClick(Sender: TObject);
var
  Buff: Array[0..3] of char;
  Count:integer;
{  R: Boolean;}
begin
  FillChar(Buff, SizeOf(Buff), #0);
  Count := 1;{StrLen(Buff);}
  Comm1.Write(Buff, Count);
{     DisplayCounter;}
     SaveAs1.Enabled:=true;
end;

procedure TPICmain.COM1Click(Sender: TObject);
begin
  Comm1.Close;
  Comm1.DeviceName:='Com1';
  Comm1.Open;
  ComPortNumber:=1;
end;

procedure TPICmain.COM2Click(Sender: TObject);
begin
  Comm1.Close;
  Comm1.DeviceName:='Com2';
  Comm1.Open;
  ComPortNumber:=2;
end;

procedure TPICmain.Comm1RxChar(Sender: TObject; Count: Integer);
var
  i: integer;
begin
  ReadCount := Count;
  if ReadCount > 0 then Comm1.Read(ReadBuffer1,ReadCount);
    for i := 0 to ReadCount - 1 do
    begin
      ReadBuffer[ReadBufferPointer] := ReadBuffer1[i];
      ReadBufferPointer := ReadBufferPointer + 1;
    end;
{  DisplayBuffer;}
  DisplayCounter;
end;
procedure TPICmain.DisplayCounter;
begin
  RxByteCounterBox.Caption:=IntToStr(ReadBufferPointer);
end;

procedure TPICmain.ExitFromMainClick(Sender: TObject);
begin
  Comm1.Close;
  Close;
end;

procedure TPICmain.FormCreate(Sender: TObject);
begin
  if Com1.Checked then Com1.OnClick(Com1)
                  else Com2.OnClick(Com2);
end;


end.
