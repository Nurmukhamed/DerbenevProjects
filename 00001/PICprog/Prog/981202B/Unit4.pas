unit Unit4;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Placemnt, StdCtrls, Buttons;

type
  TfrmOptions = class(TForm)
    GroupBox1: TGroupBox;
    rbComm1: TRadioButton;
    rbComm2: TRadioButton;
    btnOk: TBitBtn;
    btnCancel: TBitBtn;
    FormStorage1: TFormStorage;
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
  frmMain.CommPort.Open;
  FormStorage1.SaveFormPlacement;
end;

procedure TfrmOptions.FormCreate(Sender: TObject);
begin
  frmMain.CommPort.Close;
  FormStorage1.RestoreFormPlacement;
end;

end.
