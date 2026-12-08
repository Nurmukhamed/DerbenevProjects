unit Unit2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ComCtrls, ActnList, Menus;

type

  TFileType = (ftBin, ftHex);

  TfrmFile = class(TForm)
    StatusBar1: TStatusBar;
    mmHex: TRichEdit;
    MainMenu1: TMainMenu;
    ActionList1: TActionList;
    aWriteProg: TAction;
    aWriteData: TAction;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private declarations }
    m_FileType: TFileType;
  public
    { Public declarations }
    property FileType: TFileType read m_FileType write m_FileType;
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
