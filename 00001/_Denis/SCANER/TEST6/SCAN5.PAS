uses dos, crt, objects;

const STROBE = 8;
const cmGetError  = $FF;
const cmGetData   = $FE;
const cmTerminate = $FD;
var
   F: Text;

{$L scan.obj}

function ReadByte: byte; external;

{
function GetPort: byte; assembler;
asm
  mov  ah,2
  mov  dx,0
  push bp
  push ds
  int  17h
  pop  ds
  pop  bp
  mov  bl,0
  mov  al,ah
  xor  al,30h
  shr  al,1
  shr  al,1
  shr  al,1
  shr  al,1
  rcl  bl,1
  shr  al,1
  rcl  bl,1
  shr  al,1
  rcl  bl,1
  shr  al,1
  rcl  bl,1
  mov  al,bl
end;

function ReadBit: byte;
var
  i: byte;
begin
  i := GetPort AND 7;
  case i of
  0,1,2,4:
    i := 0;
  3,5,6,7:
    i := 255;
  end;
  ReadBit := i;
end;

function ReadByte: byte;
var
  r: byte;
  s: word;
  Limit: word;
begin
  r := 0;
  s := 1;
  repeat
    while (GetPort AND STROBE) = 0 do
    begin
      if KeyPressed then
      begin
        ReadKey;
        Halt(0);
      end;
    end;
    r := r OR s AND ReadBit;
    while (GetPort AND STROBE) = STROBE do
    begin
      if KeyPressed then
      begin
        ReadKey;
        Halt(0);
      end;
    end;
    s := s SHL 1;
  until s = 256;
  ReadByte := r;
  WriteLn('1. ',r);
end;
}

procedure Handle;
var
  a: byte;
  i: Integer;
begin
  WriteLn(F, 'Statistic: ');
  for i := 0 to 32 do
  begin
    a := ReadByte;
    Write(F, a, '  ');
  end;
  WriteLn(F);
end;

begin
  clrscr;
  Assign(F, 'statis.txt');
  Rewrite(F);
  Handle;
  Close(F);
end.