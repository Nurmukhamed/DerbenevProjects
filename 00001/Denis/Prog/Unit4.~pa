unit Unit4;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Placemnt, StdCtrls, Buttons, Unit5;

type
  TfrmOptions = class(TForm)
    GroupBox1: TGroupBox;
    rbComm1: TRadioButton;
    rbComm2: TRadioButton;
    btnOk: TBitBtn;
    btnCancel: TBitBtn;
    FormStorage1: TFormStorage;
    cbEcho: TCheckBox;
    procedure btnOkClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmOptions: TfrmOptions;

implementation

uses Unit1;

{$R *.DFM}

procedure TfrmOptions.btnOkClick(Sender: TObject);
begin
  FormStorage1.SaveFormPlacement;
  frmMain.m_Programmer.Protocol.InitDevice;
  if cbEcho.Checked then
    frmMain.m_Programmer.DoEchoOn
  else
    frmMain.m_Programmer.DoEchoOff;
end;

procedure TfrmOptions.FormCreate(Sender: TObject);
begin
  FormStorage1.RestoreFormPlacement;
//  cbEcho.Checked := frmMain.m_Programmer.Protocol.EchoMode;
end;

end.
