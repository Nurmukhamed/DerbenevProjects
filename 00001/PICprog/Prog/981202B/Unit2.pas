unit Unit2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ComCtrls;

type
  TfrmFile = class(TForm)
    StatusBar1: TStatusBar;
    mmHex: TRichEdit;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmFile: TfrmFile;

implementation

{$R *.DFM}

procedure TfrmFile.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

end.
