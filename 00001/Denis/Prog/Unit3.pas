unit Unit3;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Placemnt, Unit5, Unit2;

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
    m_File: TfrmFile;
    m_WriteProgram: Boolean;
  public
    { Public declarations }
    property WriteProgram: Boolean read m_WriteProgram write m_WriteProgram;
  end;

procedure WriteProgram(frm: TfrmFile);
procedure WriteData(frm: TfrmFile);

implementation

uses Unit1;

{$R *.DFM}

procedure TfrmProgram.btnProgramClick(Sender: TObject);
var
  frm: TfrmFile;
begin
  if m_WriteProgram then
    frmMain.m_Programmer.DoWriteProgram(m_File)
  else
    frmMain.m_Programmer.DoWriteData(m_File);
end;

procedure WriteProgram(frm: TfrmFile);
var
  f: TfrmProgram;
begin
  f := TfrmProgram.Create(nil);
  try
    f.m_File := frm;
    f.m_WriteProgram := True;
    f.ShowModal;
  finally
    f.Destroy;
  end;
end;

procedure WriteData(frm: TfrmFile);
var
  f: TfrmProgram;
begin
  f := TfrmProgram.Create(nil);
  try
    f.m_File := frm;
    f.m_WriteProgram := False;
    f.ShowModal;
  finally
    f.Destroy;
  end;
end;

end.
