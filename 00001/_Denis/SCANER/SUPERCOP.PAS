uses crt, dos, objects;

type
    TCopier = object
       BasAdr: word;
       S: TDosStream;
       constructor Init(Str: String);
       procedure CopyByteToPrn(b: byte);
       procedure Execute;
       destructor Done;
    end;


constructor TCopier.Init(Str: String);
begin
  S.Init(Str, stOpenRead);
  BasAdr := MemW[$40:8];  { получаем базовый адрес }
  Port[BasAdr+2] := 12;
  Delay(200);
  Port[BasAdr+2] := 8;
end;


procedure TCopier.CopyByteToPRN(b: byte);
begin
  Port[BasAdr] := b;
  Port[BasAdr+2] := 13;
  Delay(1);
  Port[BasAdr+2] := 12;
  repeat
  until (Port[BasAdr+1] And $80) <> 0;
end;

procedure TCopier.Execute;
var
  A: Array[1..5000] of byte;
  N, I: Integer;
begin
  N := S.GetSize;
  if N > 5000 then Exit;
  WriteLn('File size = ',N);
  S.Read(A, N);
  for I := 1 to N do
  begin
    CopyByteToPrn(A[I]);
  end;
end;

destructor TCopier.Done;
begin
  S.Done;
end;

var
  Copier: TCopier;
begin
  if ParamCount < 1 then Exit;
  Copier.Init(ParamStr(1));
  Copier.Execute;
  Copier.Done;
end.
