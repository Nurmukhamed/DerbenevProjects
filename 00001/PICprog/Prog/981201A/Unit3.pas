unit Unit3;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Placemnt;

type
  TfrmProgram = class(TForm)
    GroupBox1: TGroupBox;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    cbDevice: TComboBox;
    cbOscillator: TComboBox;
    cbWatchdog: TComboBox;
    cbPowerUp: TComboBox;
    cbCodeProtect: TComboBox;
    btnProgram: TButton;
    btnVerify: TButton;
    FormStorage1: TFormStorage;
    procedure btnProgramClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure OnRead(Sender: TObject);
  end;

var
  frmProgram: TfrmProgram;

implementation

uses Unit1, Unit2;

{$R *.DFM}

procedure TfrmProgram.btnProgramClick(Sender: TObject);
const
  StartRead: Byte = Byte('R');
begin
  with frmMain, frmMain.CommPort do
  if Enabled then
  begin
    BufferOffset := 0;
    OnReadDone := OnRead;
    Write(StartRead, 1);
  end;
end;

procedure TfrmProgram.OnRead(Sender: TObject);
var
  frm: TfrmFile;
  I, K: Integer;
  str: string;
begin
  with frmMain do
  begin
    OnReadDone := nil;
    frm := CreateMDIChild('Noname1');
    I := 0;
    while I < BufferOffset do
    begin
      K := 0;
      str := '';
      while (K < 16) and (I < BufferOffset) do
      begin
        str := str + IntToHex(Buffer[I], 2) + ' ';
        Inc(K);
        Inc(I);
      end;
      frm.mmHex.Lines.Add(str);
    end;
  end;
end;

end.
