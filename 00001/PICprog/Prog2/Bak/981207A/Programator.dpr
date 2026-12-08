program Programator;

uses
  Forms,
  Unit1 in 'Unit1.pas' {frmMain},
  Unit2 in 'Unit2.pas' {frmFile},
  Unit3 in 'Unit3.pas' {frmProgram},
  Unit4 in 'Unit4.pas' {frmOptions},
  Unit5 in 'Unit5.pas';

{$R *.RES}

begin
  Application.Initialize;
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
end.
