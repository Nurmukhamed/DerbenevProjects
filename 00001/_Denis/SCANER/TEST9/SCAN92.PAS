uses CRT, Objects;

{$S-}

const
  Acknlg   = 1;
  PageEnd  = 2;
  Select   = 4;
  Error    = 8;
  Busy     = 16;
  OffMsg   = #$FA;
  OnMsg    = #$FE;
  ErrMsg   = 'E';
  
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
    Data: array[0..RowNumber-1, 0..DeviceNumber-1] of byte;
    Decided: array[0..RowNumber-1, 0..DeviceNumber-1] of char;
    Stat: array[0..7] of byte;
    Smart, Fatal: Integer;
    CCount: Integer;
    constructor Init;
    destructor Done;
    procedure CopyByteToPRN(b: byte);
    procedure ReadBlock(var Rec; Count: Word);
    procedure Handle;
    procedure Compare;
    procedure Create;
  private
    procedure SetStrobe;
    procedure ResetStrobe;
    function GetPortStatus: byte;
    function ReadPair: byte;
    function PrivateReadByte: byte;
    function ReadByte: byte;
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
    Done;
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
begin
  while (GetPortStatus And Error) <> (Ord(Direct) * Error) do;
end;
    
var
  A: Byte;
const
  ControlCount = 10;
begin
  WaitAccess( True );
  Mem[$b800:2*30] := 3;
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

procedure TLptBinder.Handle;
var
  a: byte;
  E, k, i, j: Integer;
begin
  GotoXY(1,1);
  WriteLn('Waiting...');
  ReadBlock(Paper, DeviceNumber+1);
  ReadBlock(Number, RowNumber);
  ReadBlock(Data, DeviceNumber*RowNumber);
  WriteLn(F, '============================================================');
  WriteLn(F, 'Test number ', CCount );
  WriteLn(F, 'Statistic: ');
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
  WriteLn(F, 'ScanData:');
  for j := 0 to RowNumber-1 do
  begin
    for i := 0 to DeviceNumber-1 do
    begin
      if Data[j, i] = 1 then Write(F, OnMsg)
      else
      if Data[j, i] = 0 then Write(F, OffMsg)
      else
      if Data[j, i] = 2 then Write(F, ErrMsg)
      else Write(F, Data[j, i]);
      if (I = 5) or (I = 11) or
         (I = 16) or (I = 21) or
         (I = 26) or (I = 31) then Write(F, ' ');
    end;
    WriteLn(F);
  end;
  WriteLn('...done');
end;

procedure TLptBinder.Create;
var
  S: TDosStream;
begin
  S.Init( 'sheet.dat', stCreate );
  S.Write( Data, DeviceNumber*RowNumber);
  S.Done;
end;

procedure TLptBinder.Compare;
var
  a: byte;
  E, k, i, j: Integer;
  S: TDosStream;
  AData: array[0..RowNumber-1, 0..DeviceNumber-1] of byte;
  T: Boolean;
begin
  S.Init( 'sheet.dat', stOpenRead );
  S.Read( AData, DeviceNumber*RowNumber);
  S.Done;
  T := False;
  for j := 0 to RowNumber-1 do
  begin
    for i := 0 to DeviceNumber-1 do
    begin
      if Data[j, i] <> 2 then
      begin
        if AData[j, i] <> Data[j, i] then
        begin
          Sound(500);
          Delay(80);
          NoSound;
          Inc( Fatal );
        end;
      end
      else
      begin
        T := True;
      end;
    end;
  end;
  if T then Inc( Smart );
  Inc( CCount );
  WriteLn( 'Error = ', Smart );
  WriteLn( 'FatalError = ', Fatal );
  WriteLn( 'Count = ', CCount );
  WriteLn( 'Press any key' );
  repeat until KeyPressed;
  ReadKey;
end;
  
var
  L: TLptBinder;
begin
  L.Init;
  L.Smart := 0;
  L.Fatal := 0;
  L.CCount := 0;
  repeat
    clrscr;
    L.Handle;
    L.Compare;
  until False;
  L.Done;
end.
