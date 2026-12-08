unit Unit1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, Placemnt, ImgList, StdActns, ActnList, About, Menus, WinList,
  ExtCtrls, DBCtrls, ToolWin, Unit2, CommInt, MRUList, XStatusBar, Unit5;

{$UNDEF Gauge}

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
    N1: TMenuItem;
    N2: TMenuItem;
    aOpen: TAction;
    OpenDialog: TOpenDialog;
    aWriteProg: TAction;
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
    StatusBar: TXStatusBar;
    aReadProg: TAction;
    N9: TMenuItem;
    aReadData: TAction;
    N10: TMenuItem;
    aVersion: TAction;
    aVersion1: TMenuItem;
    aWriteData: TAction;
    N11: TMenuItem;
    procedure aExitExecute(Sender: TObject);
    procedure aAboutDialogExecute(Sender: TObject);
    procedure aOpenExecute(Sender: TObject);
    procedure aWriteProgExecute(Sender: TObject);
    procedure aOptionsExecute(Sender: TObject);
    procedure aHexExecute(Sender: TObject);
    procedure aBinExecute(Sender: TObject);
    procedure aSaveExecute(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure aReadProgExecute(Sender: TObject);
    procedure aReadDataExecute(Sender: TObject);
    procedure aVersionExecute(Sender: TObject);
    procedure aWriteDataExecute(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    m_Programmer: TProgrammer;
    function CreateMDIChild(const Name: string): TfrmFile;
  end;


var
  frmMain: TfrmMain;

implementation

uses
  Unit3, Unit4;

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

procedure TfrmMain.aWriteProgExecute(Sender: TObject);
begin
  WriteProgram(Screen.ActiveForm as TfrmFile);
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
      frm1.FileType := ftHex;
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
      frm1.FileType := ftBin;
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

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  m_Programmer := TProgrammer.Create;
end;

procedure TfrmMain.FormDestroy(Sender: TObject);
begin
  m_Programmer.Destroy;
end;

procedure TfrmMain.aReadProgExecute(Sender: TObject);
begin
  m_Programmer.DoReadProgram;
end;

procedure TfrmMain.aReadDataExecute(Sender: TObject);
begin
  m_Programmer.DoReadData;
end;

procedure TfrmMain.aVersionExecute(Sender: TObject);
begin
  m_Programmer.DoVersion;
end;

procedure TfrmMain.aWriteDataExecute(Sender: TObject);
begin
  WriteData(Screen.ActiveForm as TfrmFile);
end;

end.

