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
    procedure ButtonCOM1Click(Sender: TObject);
    procedure ButtonCOM2Click(Sender: TObject);
    procedure Comm1RxChar(Sender: TObject; Count: Integer);
    procedure ClearClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;
  ComPortNumber: integer;
  ReadBuffer:    Array[0..4096] of char;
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
begin
     Edit2.Text:=IntToStr(Count);
     ReadCount:=Count;
     Comm1.Read(ReadBuffer,ReadCount);
     Edit1.Text:=chr(ord(ReadBuffer[0])+ord('0'));
end;

procedure TForm1.ClearClick(Sender: TObject);
begin
     Edit1.Text:='';
     Edit2.Text:=IntToStr(0);
end;

procedure TForm1.FormActivate(Sender: TObject);
begin
     ComPortNumber:=1;
     Comm1.Open;
end;

end.
