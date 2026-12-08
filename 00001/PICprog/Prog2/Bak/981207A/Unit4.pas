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
    procedure btnOkClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
    FDevice: TDevice;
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
  FDevice := TDevice.Create;
  FDevice.Free;
  FormStorage1.SaveFormPlacement;
end;

procedure TfrmOptions.FormCreate(Sender: TObject);
begin
  FormStorage1.RestoreFormPlacement;
end;

end.
