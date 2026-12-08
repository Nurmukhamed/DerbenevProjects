unit Unit2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ComCtrls;

type

  TFileType = (ftBin, ftHex);

  TfrmFile = class(TForm)
    StatusBar1: TStatusBar;
    mmHex: TRichEdit;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private declarations }
    FFileType: TFileType;
  public
    { Public declarations }
    property FileType: TFileType read FFileType write FFileType;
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
