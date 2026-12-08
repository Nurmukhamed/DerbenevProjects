uses dos, crt, objects;

{$S-}

const
  Acknlg   = 1;
  PageEnd  = 2;
  Select   = 4;
  Error    = 8;
  Busy     = 16;

type

  TLptBinder = object
    constructor Init;
    procedure CopyByteToPRN(b: byte);
    procedure ReadBlock(var Rec; Count: Word);
    procedure Run;
  private
    procedure SetStrobe;
    procedure ResetStrobe;
    function GetPortStatus: byte;
    function ReadPair: byte;
    function PrivateReadByte: byte;
    function ReadByte: byte;
  end;

var
   F: Text;
   BasAdr: word;

{$F-}

constructor TLptBinder.Init;
begin
  BasAdr := MemW[$40:8];  { получаем базовый адрес }
  Port[BasAdr+2] := 12;
  Delay(50);
  Port[BasAdr+2] := 8;
end;

procedure TLptBinder.SetStrobe;
begin
  Port[BasAdr+2] := 13;
end;

procedure TLptBinder.ResetStrobe;
begin
  Port[BasAdr+2] := 12;
end;

function TLptBinder.GetPortStatus: byte;
var
  A: Byte;
const
  Msg: string = 'Error: Execution interrupted by user.';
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
    WriteLn(Msg);
    Halt;
  end;
end;

procedure TLptBinder.CopyByteToPRN(b: byte);
begin
  Port[BasAdr] := b;
  SetStrobe;
  while (GetPortStatus And Error) = 0 do;
  ResetStrobe;
end;

function TLptBinder.ReadPair: byte;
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

function TLptBinder.PrivateReadByte: byte;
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

function TLptBinder.ReadByte: byte;
var
  A, R: byte;
  C: Integer;
const
  ErrCount = 100;
  FatalMsg: string = 'Fatal error: Connection not be able. Execution terminate.';
begin
  C := 0;
  repeat
    A := PrivateReadByte;
    CopyByteToPrn(A);
    R := ReadPair;
    if R <> 3 then
    begin
      Mem[$b000:2*39] := 1;
      if C = ErrCount then
      begin
        WriteLn(FatalMsg);
        Halt(1);
      end;
      Inc(C);
    end;
  until R = 3;
  Mem[$b000:2*40] := 1;
  ReadByte := A
end;

procedure TLptBinder.ReadBlock(var Rec; Count: Word);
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

procedure TLptBinder.Run;
const
  RowNumber = 50;
  DeviceNumber = 32;
var
  a: byte;
  E, k, i, j: Integer;
  Paper: array[0..DeviceNumber] of byte;
  Numbers: array[0..RowNumber-1, 0..DeviceNumber-1] of byte;
  Data: array[0..RowNumber-1, 0..DeviceNumber-1] of byte;
  F: text;
begin
  Assign(F, 'Statistic');
  ReWrite(F);
  WriteLn('Start');
  WriteLn(F, 'Statistic: ');
  ReadBlock(Paper, DeviceNumber+1);
  ReadBlock(Numbers, RowNumber*DeviceNumber);
  ReadBlock(Data, RowNumber*DeviceNumber);
  WriteLn(F, 'Test of Paper:');
  for i := 0 to DeviceNumber do
  begin
    Write(F, Paper[i]:4);
  end;
  WriteLn(F);
  for j := RowNumber-1 downto 0 do
  begin
    for i := 0 to DeviceNumber-1 do
    begin
      Write(F, Numbers[j][i]);
      if (I = 5) or (I = 11) or
         (I = 16) or (I = 21) or
         (I = 26) or (I = 31) then Write(F, ' ');
    end;
    WriteLn(F);
  end;
  WriteLn(F);
  WriteLn(F);
  for j := RowNumber-1 downto 0 do
  begin
    for i := 0 to DeviceNumber-1 do
    begin
      Write(F, Data[j][i]);
      if (I = 5) or (I = 11) or
         (I = 16) or (I = 21) or
         (I = 26) or (I = 31) then Write(F, ' ');
    end;
    WriteLn(F);
  end;
  for j := RowNumber-1 downto 0 do
  begin
    for i := 0 to DeviceNumber-1 do
    begin
      if Data[j][i] >= 3 then Write(F, '-')
                         else Write(F, '+');
      if (I = 5) or (I = 11) or
         (I = 16) or (I = 21) or
         (I = 26) or (I = 31) then Write(F, ' ');
    end;
    WriteLn(F);
  end;
  E := 0;
  for j := RowNumber-1 downto 0 do
  begin
    for i := 0 to DeviceNumber-1 do
    begin
      for k := i+1 to DeviceNumber-1 do
      begin
        if Numbers[j][i] <> Numbers[j][k] then
        begin
          Inc(E);
          break;
        end;
      end;
    end;
  end;
  WriteLn('Errors = ', E);
  Close(F);
  WriteLn('End');
end;

var
  L: TLptBinder;
begin
  L.Init;
  clrscr;
  GotoXY(0,0);
  L.Run;
end.