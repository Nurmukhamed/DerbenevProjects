unit Unit1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, Placemnt, ImgList, StdActns, ActnList, About, Menus, WinList,
  ExtCtrls, DBCtrls, ToolWin, CommInt, Unit2;

type

  TBuffer = array[0..65535] of byte;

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
{    FormPlacement1: TFormPlacement;}
    StatusBar: TStatusBar;
    N1: TMenuItem;
    N2: TMenuItem;
    aOpen: TAction;
    OpenDialog: TOpenDialog;
    aProgram: TAction;
    CommPort: TComm;
    Timer1: TTimer;
    procedure aExitExecute(Sender: TObject);
    procedure aAboutDialogExecute(Sender: TObject);
    procedure aOpenExecute(Sender: TObject);
    procedure aProgramExecute(Sender: TObject);
    procedure aOptionsExecute(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure CommPortRxChar(Sender: TObject; Count: Integer);
    procedure FormDestroy(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    Buffer: TBuffer;
    BufferOffset: Integer;
    OnReadDone: TNotifyEvent;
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
  if FileExists(Name) then Result.mmHex.Lines.LoadFromFile(Name);
end;

procedure TfrmMain.aOpenExecute(Sender: TObject);
begin
  if OpenDialog.Execute then
    CreateMDIChild(OpenDialog.FileName);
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

procedure TfrmMain.FormCreate(Sender: TObject);
var
  frm: TfrmOptions;
begin
  frm := TfrmOptions.Create(nil);
  try
    if frm.rbComm1.Checked then
    begin
      CommPort.DeviceName := 'Com1';
      CommPort.Open;
    end
    else
      if frm.rbComm2.Checked then
      begin
        CommPort.DeviceName := 'Com2';
        CommPort.Open;
      end;
  finally
    frm.Free;
  end;
//  Buffer := nil;
  BufferOffset := 0;
end;

procedure TfrmMain.CommPortRxChar(Sender: TObject; Count: Integer);
begin
//  if Assigned(Buffer) then GetMem(Buffer, SizeOf(TBuffer));
  CommPort.Read(Buffer[BufferOffset], Count);
  Inc(BufferOffset, Count);
  Timer1.Enabled := False;
  Timer1.Interval := 5000;
  Timer1.Enabled := True;
end;

procedure TfrmMain.FormDestroy(Sender: TObject);
begin
//  Dispose(Buffer);
end;

procedure TfrmMain.Timer1Timer(Sender: TObject);
begin
  if Assigned(OnReadDone) then OnReadDone(nil);
end;

end.
