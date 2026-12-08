unit First;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ActnList, StdCtrls;

type
  TForm1 = class(TForm)
    Button1: TButton;
    Edit1: TEdit;
    Button2: TButton;
    procedure FormDblClick(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;
  OutputDataFile: File of byte;
implementation

{$R *.DFM}
{ TFile}


procedure TForm1.FormDblClick(Sender: TObject);
begin
     Edit1.Text:='Double';
end;

procedure TForm1.Button1Click(Sender: TObject);
begin
     Edit1.Text:='Hello';
end;

procedure TForm1.Button2Click(Sender: TObject);
Var BB:byte;
begin
     Edit1.Text:='OK';
     AssignFile(OutputDataFile,'File1.dta');

     Rewrite(OutputDataFile);
     BB:=20;
     Write(OutputDataFile, BB);
     CloseFile(OutputDataFile);

end;

end.
