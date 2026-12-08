uses dos, crt, objects;

{$S-}

const
  Acknlg   = 1;
  PageEnd  = 2;
  Select   = 4;
  Error    = 8;
  Busy     = 16;

var
   F: Text;
   BasAdr: word;

{$F-}

procedure Init;
begin
  BasAdr := MemW[$40:8];  { получаем базовый адрес }
  Port[BasAdr+2] := 12;
  Delay(50);
  Port[BasAdr+2] := 8;
end;

procedure SetStrobe;
begin
  Port[BasAdr+2] := 13;
end;

procedure ResetStrobe;
begin
  Port[BasAdr+2] := 12;
end;

function GetPortStatus: byte;
var
  A: Byte;
begin
  A := Not Port[BasAdr+1];
  asm
    mov  al,A
    mov  ah,0
    shl  al,1
    rcl  ah,1
    mov  cl,5
    shr  al,cl
    rcl  ah,1
    shr  al,1
    rcl  ah,1
    shr  al,1
    rcl  ah,1
    shr  al,1
    rcl  ah,1
    mov  A,ah
  end;
  GetPortStatus := A;
  if KeyPressed then
  begin
    ReadKey;
    Halt;
  end;
end;

procedure CopyByteToPRN(b: byte);
begin
  Port[BasAdr] := b;
  SetStrobe;
  while (GetPortStatus And Error) = 0 do;
  ResetStrobe;
end;

procedure WaitForDevice;
var
  T: Boolean;
const
  SecurityKey: char = 'D';
begin
  repeat
    CopyByteToPrn(Byte(SecurityKey));
    if KeyPressed then
    begin
      ReadKey;
      Halt;
    end;
  until (GetPortStatus and 15) = 4;
end;

function ReadPair: byte;
var
  A: Byte;
begin
  while (GetPortStatus And Error) = 0 do;
  A := GetPortStatus and (PageEnd or Acknlg);
  SetStrobe;
  while (GetPortStatus And Error) <> 0 do;
  ResetStrobe;
  ReadPair := A;
end;

function PrivateReadByte: byte;
var
  S,I: byte;
begin
  S := 0;
  for i:=0 to 3 do
  begin
    S := S + ReadPair SHL (2*i);
  end;
  PrivateReadByte := S;
end;

function ReadByte: byte;
var
  A, R: byte;
begin
  repeat
    A := PrivateReadByte;
    CopyByteToPrn(A);
    R := ReadPair;
    if R <> 3 then
    begin
      Mem[$b000:2*39] := 1;
    end;
  until R = 3;
  Mem[$b000:2*40] := 1;
  ReadByte := A
end;

procedure ReadBlock(var Rec; Count: Word);
type
  ByteArray = array[0..60000] of byte;
var
  I: Integer;
begin
  For I:=1 to Count do
  begin
    ByteArray(Rec)[I-1] := ReadByte;
  end;
end;

procedure Handle;
const
  RowNumber = 50;
  DeviceNumber = 32;
var
  a: byte;
  E, k, i, j: Integer;
  Data: array[0..50, 0..64-1] of byte;
  F: text;
begin
  Assign(F, 'Statistic');
  ReWrite(F);
  WriteLn('Start');
  WriteLn(F, 'Statistic: ');
  ReadBlock(Data, DeviceNumber*64);
  WriteLn(F, 'Test of Paper:');
  for i := 0 to DeviceNumber do
  begin
    for j := 0 to 63 do
    begin
      Write(F, Data[i][j]:4);
    end;
    WriteLn(F);
  end;
  WriteLn(F);
  Close(F);
end;

begin
  Init;
  clrscr;
  Handle;
end.