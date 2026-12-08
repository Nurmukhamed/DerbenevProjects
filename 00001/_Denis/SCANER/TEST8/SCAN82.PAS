uses CRT;

{$S-}

const
  Acknlg   = 1;
  PageEnd  = 2;
  Select   = 4;
  Error    = 8;
  Busy     = 16;
  OffMsg   = #$FA;
  OnMsg    = #$FE;
  
const
  RowNumber = 50;
  DeviceNumber = 32;

type
  TLptBinder = object
    BasAdr: word;
    F: Text;
    ReadCount: LongInt;
    WriteCount: LongInt;
    Paper: array[0..DeviceNumber] of byte;
    Number: array[0..RowNumber-1] of byte;
    PreData: array[0..9, 0..DeviceNumber-1] of byte;
    Data: array[0..RowNumber-1, 0..20, 0..DeviceNumber-1] of byte;
    Decided: array[0..RowNumber-1, 0..DeviceNumber-1] of char;
    Stat: array[0..7] of byte;
    constructor Init;
    destructor Done;
    procedure CopyByteToPRN(b: byte);
    procedure ReadBlock(var Rec; Count: Word);
    procedure Handle;
  private
    procedure SetStrobe;
    procedure ResetStrobe;
    function GetPortStatus: byte;
    function ReadPair: byte;
    function PrivateReadByte: byte;
    function ReadByte: byte;
    procedure DecideData;
    procedure BuildStat(i, j: Integer);
  end;

{$F-}

constructor TLptBinder.Init;
begin
  BasAdr := MemW[$40:8];  { получаем базовый адрес }
  Port[BasAdr+2] := 12;
  Delay(50);
  Port[BasAdr+2] := 8;
  ReadCount := 0;
  WriteCount := 0;
  Assign(F, 'Statistic');
  ReWrite(F);
end;

destructor TLptBinder.Done;
begin
  Close(F);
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
  if WriteCount mod 100 = 0 then
  begin
    GotoXY(40,2);
    WriteLn('Bytes to write = ', WriteCount);
  end;
  Inc(WriteCount);
  Port[BasAdr] := b;
  SetStrobe;
  while (GetPortStatus And Error) = 0 do;
  ResetStrobe;
end;

function TLptBinder.ReadPair: byte;

procedure WaitAccess( Direct: Boolean );
var
  I: Integer;
const
  ControlCount = 20;
begin
  repeat
    while (GetPortStatus And Error) <> (Ord(Direct) * Error) do;
    for I:=0 to ControlCount do;
  until (GetPortStatus And Error) = (Ord(Direct) * Error);
end;
  
var
  A: Byte;
const
  ControlCount = 10;
begin
  WaitAccess( True );
  Mem[$b800:2*30] := 2;
  A := GetPortStatus and (PageEnd or Acknlg);
  SetStrobe;
  WaitAccess( False );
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
  FatalMsg: string = 'Fatal error: Connection not be able. Execution terminated.';
begin
  C := 0;
  repeat
    A := PrivateReadByte;
    CopyByteToPrn(A);
    R := ReadPair;
    if R <> 3 then
    begin
      Mem[$b800:2*39] := 1;
      if C = ErrCount then
      begin
        WriteLn(FatalMsg);
        Halt(1);
      end;
      Inc(C);
    end;
  until R = 3;
  if ReadCount mod 100 = 0 then
  begin
    GotoXY(1,2);
    WriteLn('Bytes to read = ', ReadCount);
  end;
  Inc(ReadCount);
  ReadByte := A;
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

procedure TLptBinder.BuildStat(i, j: Integer);
var
  k: Integer;
begin
  FillChar(Stat, 8, #0);
  for k := 0 to Number[i]-1 do
  begin
    Inc(Stat[Data[i][k][j]]);
  end;
end;

procedure TLptBinder.DecideData;
var
  j, k, i, s: Integer;
begin
  for j := RowNumber-1 downto 0 do
  begin
    for i := 0 to DeviceNumber-1 do
    begin
      BuildStat(j,i);
      if (Stat[0] > 0) or (Stat[1] > 0) or
         (Stat[2] > 0) or (Stat[3] > 0) or
         (Stat[4] > 0) or (Stat[5] > 3) then Write(F, OnMsg)
      else
      if (Stat[0] = 0) and (Stat[1] = 0) and
         (Stat[2] = 0) and (Stat[3] = 0) and
         (Stat[4] = 0) and
         (Stat[5] = 3) then
      begin
        Write(F, 'E');
        Sound(500);
        Delay(50);
        NoSound;
      end
      else
        Write(F, OffMsg);
      if (I = 5) or (I = 11) or
         (I = 16) or (I = 21) or
         (I = 26) or (I = 31) then Write(F, ' ');
    end;
    WriteLn(F);
  end;
end;
  
procedure TLptBinder.Handle;
var
  a: byte;
  E, k, i, j: Integer;
begin
  GotoXY(1,1);
  WriteLn('Waiting...');
  WriteLn(F, 'Statistic: ');
  ReadBlock(Paper, DeviceNumber+1);
  ReadBlock(Number, RowNumber);
  ReadBlock(PreData, DeviceNumber*10);
  WriteLn(F, 'Test of Paper:');
  for i := 0 to DeviceNumber do
  begin
    Write(F, Paper[i]:4);
  end;
  WriteLn(F);
  WriteLn(F, 'Count of rows:');
  for i := 0 to RowNumber-1 do
  begin
    Write(F, Number[i]:4);
  end;
  WriteLn(F);
  WriteLn(F, 'PreData:');
  for j := 0 to 9 do
  begin
    for i := 0 to DeviceNumber-1 do
    begin
      Write(F, PreData[j][i]);
      if (I = 5) or (I = 11) or
         (I = 16) or (I = 21) or
         (I = 26) or (I = 31) then Write(F, ' ');
    end;
    WriteLn(F);
  end;
  WriteLn(F);
  WriteLn(F, 'ScanData:');
  for j := 0 to RowNumber-1 do
  begin
    ReadBlock(Data[j][0][0], Number[j]*DeviceNumber);
    for k := 0 to Number[j]-1 do
    begin
      for i := 0 to DeviceNumber-1 do
      begin
        Write(F, Data[j][k][i]);
        if (I = 5) or (I = 11) or
           (I = 16) or (I = 21) or
           (I = 26) or (I = 31) then Write(F, ' ');
      end;
      WriteLn(F);
    end;
    WriteLn(F);
  end;
  DecideData;
  WriteLn('...done');
end;

var
  L: TLptBinder;
begin
  L.Init;
  clrscr;
  L.Handle;
  L.Done;
end.
