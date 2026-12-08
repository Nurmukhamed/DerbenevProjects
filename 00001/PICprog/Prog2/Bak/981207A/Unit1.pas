unit Unit1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, Placemnt, ImgList, StdActns, ActnList, About, Menus, WinList,
  ExtCtrls, DBCtrls, ToolWin, Unit2, CommInt, MRUList;

type

  TfrmMain = class(TForm)
    ControlBar1: TControlBar;
    ToolBar1: TToolBar;
    ToolButton2: TToolButton;
    ToolButton5: TToolButton;
    ToolButton3: TToolButton;
    ToolButton4: TToolButton;
    MDIWinList1: TMDIWinList;
    MainMenu1: TMainMenu;
    File1: TMenuItem;
    N3: TMenuItem;
    N4: TMenuItem;
    Quit1: TMenuItem;
    Dictionaries1: TMenuItem;
    Windows1: TMenuItem;
    Arrange2: TMenuItem;
    Cascade2: TMenuItem;
    MinimizeAll2: TMenuItem;
    TileHorizontally2: TMenuItem;
    TileVertically2: TMenuItem;
    Help1: TMenuItem;
    About1: TMenuItem;
    AboutBox1: TAboutBox;
    ActionList1: TActionList;
    aExit: TAction;
    aAboutDialog: TAction;
    aOptions: TAction;
    Arrange1: TWindowArrange;
    Cascade1: TWindowCascade;
    Close1: TWindowClose;
    MinimizeAll1: TWindowMinimizeAll;
    TileHorizontally1: TWindowTileHorizontal;
    TileVertically1: TWindowTileVertical;
    dcThemes: TAction;
    dcStyles: TAction;
    dcWords: TAction;
    dcCrosswords: TAction;
    ImageList1: TImageList;
    FormPlacement1: TFormPlacement;
    StatusBar: TStatusBar;
    N1: TMenuItem;
    N2: TMenuItem;
    aOpen: TAction;
    OpenDialog: TOpenDialog;
    aProgram: TAction;
    N5: TMenuItem;
    aHex: TAction;
    aBin: TAction;
    aHex1: TMenuItem;
    aBin1: TMenuItem;
    MRUManager1: TMRUManager;
    N6: TMenuItem;
    N7: TMenuItem;
    SaveDialog: TSaveDialog;
    aSave: TAction;
    N8: TMenuItem;
    procedure aExitExecute(Sender: TObject);
    procedure aAboutDialogExecute(Sender: TObject);
    procedure aOpenExecute(Sender: TObject);
    procedure aProgramExecute(Sender: TObject);
    procedure aOptionsExecute(Sender: TObject);
    procedure aHexExecute(Sender: TObject);
    procedure aBinExecute(Sender: TObject);
    procedure aSaveExecute(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    function CreateMDIChild(const Name: string): TfrmFile;
  end;


var
  frmMain: TfrmMain;

implementation

uses
  Unit3, Unit4, Unit5;

{$R *.DFM}

procedure TfrmMain.aExitExecute(Sender: TObject);
begin
  Close;
end;

procedure TfrmMain.aAboutDialogExecute(Sender: TObject);
begin
  AboutBox1.ShowAbout('Дьяков Д. С., Дербенев Ж.', '',  1, 1, 1998);
end;

function TfrmMain.CreateMDIChild(const Name: string): TfrmFile;
begin
  { create a new MDI child window }
  Result := TfrmFile.Create(Application);
  Result.Caption := Name;
  if FileExists(Name) then
  begin
    if ExtractFileExt(Name) = '.hex' then
    begin
      LoadHexFromFile(Name, Result.mmHex.Lines);
      Result.FileType := ftHex;
    end
    else
      if ExtractFileExt(Name) = '.bin' then
      begin
        LoadBinFromFile(Name, Result.mmHex.Lines);
        Result.FileType := ftBin;
      end
      else
        if MessageDlg('Открыть файл как бинарный ?', mtInformation,
          [mbYes, mbNo], 0) = mrYes then
        begin
          LoadBinFromFile(Name, Result.mmHex.Lines);
          Result.FileType := ftBin;
        end
        else
        begin
          LoadHexFromFile(Name, Result.mmHex.Lines);
          Result.FileType := ftHex;
        end;
  end;
end;

procedure TfrmMain.aOpenExecute(Sender: TObject);
begin
  if OpenDialog.Execute then
  begin
    CreateMDIChild(OpenDialog.FileName);
    MRUManager1.Add(OpenDialog.FileName, 0);
  end;
end;

procedure TfrmMain.aProgramExecute(Sender: TObject);
var
  frm: TfrmProgram;
begin
  frm := TfrmProgram.Create(nil);
  try
    frm.ShowModal;
  finally
    frm.Free;
  end;
end;

procedure TfrmMain.aOptionsExecute(Sender: TObject);
var
  frm: TfrmOptions;
begin
  frm := TfrmOptions.Create(nil);
  try
    frm.ShowModal;
  finally
    frm.Free;
  end;
end;

procedure TfrmMain.aHexExecute(Sender: TObject);
var
  frm: TfrmFile;
  frm1: TfrmFile;
begin
  frm := Screen.ActiveForm as TFrmFile;
  if Assigned(frm) and (frm is TfrmFile) then
  begin
    if frm.FileType = ftBin then
    begin
      frm1 := CreateMDIChild('Noname1.hex');
      ConvertBinToHex((frm as TfrmFile).mmHex.Lines, frm1.mmHex.Lines);
    end
    else
      ShowMessage('Не могу преобразовать из формата Hex в формат Hex.');
  end;
end;

procedure TfrmMain.aBinExecute(Sender: TObject);
var
  frm: TfrmFile;
  frm1: TfrmFile;
begin
  frm := Screen.ActiveForm as TfrmFile;
  if Assigned(frm) and (frm is TfrmFile) then
  begin
    if frm.FileType = ftHex then
    begin
      frm1 := CreateMDIChild('Noname1.bin');
      ConvertHexToBin((frm as TfrmFile).mmHex.Lines, frm1.mmHex.Lines);
    end
    else
      ShowMessage('Не могу преобразовать из формата Bin в формат Bin.');
  end;
end;

procedure TfrmMain.aSaveExecute(Sender: TObject);
var
  frm: TfrmFile;
begin
  frm := Screen.ActiveForm as TfrmFile;
  if Assigned(frm) and (frm is TfrmFile) and SaveDialog.Execute then
  begin
    if ExtractFileExt(SaveDialog.FileName) = '.hex' then
      SaveHexToFile(SaveDialog.FileName, frm.mmHex.Lines, frm.FileType)
    else
      SaveBinToFile(SaveDialog.FileName, frm.mmHex.Lines, frm.FileType);
  end;
end;

end.
