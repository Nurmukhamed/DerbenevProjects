unit PICprog;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Menus, ExtCtrls,ComCtrls, CommInt, StdCtrls;

type
  TPICprogrammer = class(TForm)
    Comm1: TComm;
    OpenDialog1: TOpenDialog;
    MainMenu1: TMainMenu;
    FileMenu: TMenuItem;
    HelpMenu: TMenuItem;
    AboutMenu: TMenuItem;
    StatusBar1: TStatusBar;
    OpenMenu: TMenuItem;
    SaveAsMenu: TMenuItem;
    ExitMenu: TMenuItem;
    ReadFromPICbutton: TButton;
    ProgramPICButton: TButton;
    ProgramMemoryCheckBox: TCheckBox;
    EEPROMmemoryCheckBox: TCheckBox;
    SaveDialog1: TSaveDialog;
    COM1button: TRadioButton;
    COM2button: TRadioButton;
    procedure AboutMenuClick(Sender: TObject);
    procedure ExitMenuClick(Sender: TObject);
    procedure OpenMenuClick(Sender: TObject);
    procedure ReadFromPICbuttonClick(Sender: TObject);
    procedure COM1buttonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure COM2buttonClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  PICprogrammer: TPICprogrammer;

implementation
uses about;

{$R *.DFM}

procedure TPICprogrammer.AboutMenuClick(Sender: TObject);
var
  AboutBox: TAboutBox;
begin
  AboutBox := TAboutBox.Create(Self);
  try
    AboutBox.ShowModal;
  finally
    AboutBox.Free;
  end;

end;


procedure TPICprogrammer.ExitMenuClick(Sender: TObject);
begin
     Close;
end;

procedure TPICprogrammer.OpenMenuClick(Sender: TObject);
begin
  if OpenDialog1.Execute then
  Begin
    StatusBar1.SimpleText:=OpenDialog1.FileName;
    ProgramPICbutton.Enabled:=true;
  End;

end;

procedure TPICprogrammer.ReadFromPICbuttonClick(Sender: TObject);
Var
  Buff: Array[0..3] of char;
  Count:integer;
begin
  FillChar(Buff, SizeOf(Buff), #0);
  Count := 3;{StrLen(Buff);}
  Comm1.Write(Buff, Count);
{     DisplayCounter;}
     SaveAsMenu.Enabled:=true;

end;

procedure TPICprogrammer.COM1buttonClick(Sender: TObject);
begin
  Comm1.Close;
  Comm1.DeviceName:='Com1';
  Comm1.Open;
end;

procedure TPICprogrammer.FormCreate(Sender: TObject);
begin
  if Com1button.Checked then Com1button.OnClick(Com1button)
                        else Com2button.OnClick(Com2button);

end;

procedure TPICprogrammer.COM2buttonClick(Sender: TObject);
begin
  Comm1.Close;
  Comm1.DeviceName:='Com2';
  Comm1.Open;
end;

end.
