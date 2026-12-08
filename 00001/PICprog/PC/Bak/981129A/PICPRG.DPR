program picprg;

uses
  Forms,
  picprog in 'picprog.pas' {PICmain};

{$R *.RES}

begin
  Application.Initialize;
  Application.CreateForm(TPICmain, PICmain);
  Application.Run;
end.
