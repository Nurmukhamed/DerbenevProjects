unit Unit3;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Placemnt, Unit5;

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
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    { Private declarations }
    FDevice: TDevice;
    procedure OnRead(A: array of byte);
  public
    { Public declarations }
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
  with FDevice do
    if Active then
    begin
      OnReadBlock := OnRead;
      Write(StartRead, 1);
    end;
end;

procedure TfrmProgram.OnRead(A: array of byte);
var
  frm: TfrmFile;
  I, K: Integer;
  str: string;
begin
  FDevice.OnReadBlock := nil;
  frm := frmMain.CreateMDIChild('Noname1');
  I := 0;
  while I < SizeOf(A) do
  begin
    K := 0;
    str := '';
    while (K < 16) and (I < SizeOf(A)) do
    begin
      str := str + IntToHex(A[I], 2) + ' ';
      Inc(K);
      Inc(I);
    end;
    frm.mmHex.Lines.Add(str);
  end;
end;

procedure TfrmProgram.FormCreate(Sender: TObject);
begin
  FDevice := TDevice.Create;
end;

procedure TfrmProgram.FormDestroy(Sender: TObject);
begin
  FDevice.Destroy;
end;

end.
