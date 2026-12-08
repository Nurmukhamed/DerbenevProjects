unit Unit5;

interface

uses
  CommInt, ExtCtrls, Classes, Unit2;

const
  TimeOut = 1000;

type

  TBlock = record
    Size: Word;
    Sum: Byte;
    Buffer: array[0..65535] of byte;
  end;
  PBlock = ^TBlock;

  TOnReadBlock = procedure(A: array of byte) of object;

  TDevice = class
  private
    FCommPort: TComm;
    FTimer: TTimer;
    FBuffer: array of byte;
    FBufferOffset: Integer;
    FOnReadBlock: TOnReadBlock;
    procedure OnRXChar(Sender: TObject; Count: Integer);
    procedure OnTimer(Sender: TObject);
    function GetDeviceName: string;
    procedure SetDeviceName(Value: string);
    function GetBaudRate: TBaudRate;
    procedure SetBaudRate(Value: TBaudRate);
  public
    constructor Create;
    destructor Destroy; override;
    procedure Open;
    procedure Close;
    function Active: Boolean;
    property DeviceName: string read GetDeviceName write SetDeviceName;
    property BaudRate: TBaudRate read GetBaudRate write SetBaudRate;
    property OnReadBlock: TOnReadBlock read FOnReadBlock write FOnReadBlock;
  end;

procedure LoadHexFromFile(FileName: string; Strs: TStrings);
procedure LoadBinFromFile(FileName: string; Strs: TStrings);
procedure SaveHexToFile(FileName: string; Strs: TStrings; FileType: TFileType);
procedure SaveBinToFile(FileName: string; Strs: TStrings; FileType: TFileType);
procedure ConvertBinToHex(Sour, Dest: TStrings);
procedure ConvertHexToBin(Sour, Dest: TStrings);

implementation

uses Unit4, SysUtils;

constructor TDevice.Create;
var
  frm: TfrmOptions;
begin
  inherited Create;
  FCommPort := TComm.Create(nil);
  FTimer := TTimer.Create(nil);
  SetLength(FBuffer, 65535);
  FBufferOffset := 0;
//  Инициализировать порт
  frm := TfrmOptions.Create(nil);
  try
    if frm.rbComm1.Checked then
    begin
      DeviceName := 'Com1';
      Open;
    end
    else
      if frm.rbComm2.Checked then
      begin
        DeviceName := 'Com2';
        Open;
      end;
  finally
    frm.Free;
  end;
end;

destructor TDevice.Destroy;
begin
  FBuffer := nil;
  FTimer.Destroy;
  FCommPort.Destroy;
  inherited Destroy;
end;

procedure TDevice.OnRXChar(Sender: TObject; Count: Integer);
begin
  FCommPort.Read(FBuffer[FBufferOffset], Count);
  Inc(FBufferOffset, Count);
  FTimer.Enabled := False;
  FTimer.Interval := TimeOut;
  FTimer.Enabled := True;
end;

procedure TDevice.OnTimer(Sender: TObject);
begin
  FTimer.Enabled := False;
  if Assigned(FOnReadBlock) then
    FOnReadBlock(Slice(PBlock(FBuffer).Buffer, FBufferOffset));
end;

function TDevice.GetDeviceName: string;
begin
  if Assigned(FCommPort) then Result := FCommPort.DeviceName
                         else Result := '';
end;

procedure TDevice.SetDeviceName(Value: string);
begin
  if Assigned(FCommPort) then FCommPort.DeviceName := Value;
end;

function TDevice.GetBaudRate: TBaudRate;
begin
  if Assigned(FCommPort) then Result := FCommPort.BaudRate
                         else Result := br2400;
end;

procedure TDevice.SetBaudRate(Value: TBaudRate);
begin
  if Assigned(FCommPort) then FCommPort.BaudRate := Value;
end;

procedure TDevice.Open;
begin
  if Assigned(FCommPort) then FCommPort.Open;
end;

procedure TDevice.Close;
begin
  if Assigned(FCommPort) then FCommPort.Close;
end;

function TDevice.Active: Boolean;
begin
  if Assigned(FCommPort) then Result := FCommPort.Enabled
                         else Result := False;
end;

{  Процедуры по обработке hex и bin файлов  }

procedure _ReadByte(Str: string; var I: Integer; var Res: Byte);
var
  J: Integer;
  s: string;
begin
  while (I <= Length(Str)) and (Str[I] in [' ']) do Inc(I);
  s := '';
  for J := 0 to SizeOf(Byte) * 2 - 1 do
    if (I + J <= Length(Str)) and not (Str[I + J] in [' ']) then
      s := s + Str[I + J];
  Inc(I, J);
  Res := StrToInt(Format('x%s',[s]));
end;

procedure _ReadWord(Str: string; var I: Integer; var Res: Word);
var
  J: Integer;
  s: string;
begin
  while (I <= Length(Str)) and (Str[I] in [' ']) do Inc(I);
  s := '';
  for J := 0 to SizeOf(Word) * 2 - 1 do
    if (I + J <= Length(Str)) and not (Str[I + J] in [' ']) then
      s := s + Str[I + J];
  Inc(I, J);
  Res := StrToInt(Format('x%s',[s]));
end;

procedure _BinFromStream(S: TStream; Strs: TStrings);
const
  Count = 16;
var
  I, C: Integer;
  B: array[0..Count-1] of byte;
  str: string;
begin
  Strs.BeginUpdate;
  try
    C := S.Read(B, SizeOf(B));
    while C > 0 do
    begin
      str := '';
      for I := 0 to C - 1 do
      begin
        str := str + Format('%.2x', [B[I]]);
        if I < C - 1 then str := str + ' ';
      end;
      Strs.Add(str);
      C := S.Read(B, SizeOf(B));
    end;
  finally
    Strs.EndUpdate;
  end;
end;

procedure _BinToStream(S: TStream; Strs: TStrings);
const
  Count = 16;
var
  I, J: Integer;
  By: Byte;
begin
  Strs.BeginUpdate;
  try
    for I := 0 to Strs.Count - 1 do
    begin
      J := 1;
      while J <= Length(Strs[I]) do
      begin
        _ReadByte(Strs[I], J, By);
        S.Write(By, SizeOf(By));
      end;
    end;
  finally
    Strs.EndUpdate;
  end;
end;

function _ConvertHexToBin(Sour: TStrings): TMemoryStream;
var
  I, J, K: Integer;
  Count: Byte;
  Address: Word;
  Typ: Byte;
  By: Byte;
  str: string;
  Empty: array[0..65535] of byte;
begin
//  : BC AAAA TT HHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHH CC <CR>
//
//  Note: Number of H's varies with data ..... this is example only.
//
//  : Start of record character
//  BC Byte count
//  AAAA Address to load data. (tells receiving device where to load)
//  TT Record type. (00=Data record, 01=End of file. No data in EOF record)
//  HH Each H is one ASCII hex digit. (2 hex digits=1 byte)
//  CC Checksum of all bytes in record ( BC+AAAA+TT+HH......HH+CC=0 )
//  <CR> End of record character. Carriage return, hex 0D
  FillChar(Empty, SizeOf(Empty), #0);
  Result := TMemoryStream.Create;
  for I := 0 to Sour.Count - 1 do
  begin
    str := Sour[I];
    J := 1;
    while (J <= Length(Str)) and not (Str[J] in [':']) do Inc(J);
    Inc(J);
    _ReadByte(Str, J, Count);
    _ReadWord(Str, J, Address);
    _ReadByte(Str, J, Typ);
    while (J <= Length(Str)) and (Str[J] in [' ']) do Inc(J);
    if Address > Result.Position then
      Result.Write(Empty, Address - Result.Position)
    else
      if Address < Result.Position then
        Result.Seek(Address, soFromBeginning);
    for K := 0 to Count-1 do
    begin
      _ReadByte(Str, J, By);
      Result.Write(By, SizeOf(By));
    end;
  end;
end;

procedure LoadHexFromFile(FileName: string; Strs: TStrings);
begin
  Strs.BeginUpdate;
  try
    Strs.LoadFromFile(FileName);
  finally
    Strs.EndUpdate;
  end;
end;

procedure LoadBinFromFile(FileName: string; Strs: TStrings);
const
  Count = 16;
var
  S: TFileStream;
  I, C: Integer;
  B: array[0..Count-1] of byte;
  str: string;
begin
  Strs.BeginUpdate;
  try
    S := TFileStream.Create(FileName, fmOpenRead);
    try
      _BinFromStream(S, Strs);
    finally
      S.Destroy;
    end;
  finally
    Strs.EndUpdate;
  end;
end;

procedure SaveHexToFile(FileName: string; Strs: TStrings; FileType: TFileType);
var
  MS: TMemoryStream;
  Dest: TStrings;
begin
  Strs.BeginUpdate;
  try
    if FileType = ftHex then
      Strs.SaveToFile(FileName)
    else
    begin
      Dest := TStringList.Create;
      try
        ConvertBinToHex(Strs, Dest);
        Dest.SaveToFile(FileName);
      finally
        Dest.Free;
      end;
    end;
finally
    Strs.EndUpdate;
  end;
end;

procedure SaveBinToFile(FileName: string; Strs: TStrings; FileType: TFileType);
var
  MS: TMemoryStream;
begin
  Strs.BeginUpdate;
  try
    if FileType = ftBin then
    begin
      MS := TMemoryStream.Create;
      try
        _BinToStream(MS, Strs);
        MS.SaveToFile(FileName);
      finally
        MS.Free;
      end;
    end
    else
    begin
      MS := _ConvertHexToBin(Strs);
      try
        MS.SaveToFile(FileName);
      finally
        MS.Free;
      end;
    end;
finally
    Strs.EndUpdate;
  end;
end;

procedure ConvertHexToBin(Sour, Dest: TStrings);
var
  S: TMemoryStream;
begin
  S := _ConvertHexToBin(Sour);
  _BinFromStream(S, Dest);
  S.Destroy;
end;

procedure ConvertBinToHex(Sour, Dest: TStrings);
const
  Count = 16;
var
  I, J, C, Address: Integer;
  B: array[0..Count-1] of byte;
  str: string;
  By, X: Byte;
begin
//  : BC AAAA TT HHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHH CC <CR>
//
//  Note: Number of H's varies with data ..... this is example only.
//
//  : Start of record character
//  BC Byte count
//  AAAA Address to load data. (tells receiving device where to load)
//  TT Record type. (00=Data record, 01=End of file. No data in EOF record)
//  HH Each H is one ASCII hex digit. (2 hex digits=1 byte)
//  CC Checksum of all bytes in record ( BC+AAAA+TT+HH......HH+CC=0 )
//  <CR> End of record character. Carriage return, hex 0D
  Dest.BeginUpdate;
  try
    Address := 0;
    for I := 0 to Sour.Count - 1 do
    begin
      J := 1;
      C := 0;
      while J <= Length(Sour[I]) do
      begin
        _ReadByte(Sour[I], J, By);
        B[C] := By;
        Inc(Address);
        Inc(C);
      end;
      str := Format(':%.2x %.4x %.2x ', [C, Address - C, 0]);
      X := - Address div 256 - (Address - Address div 256 * 256);
      for J := 0 to C - 1 do
      begin
        str := str + Format('%.2x', [B[J]]);
        X := X - B[J];
      end;
      str := str + Format(' %.2x', [X]);
      Dest.Add(str);
    end;
    Dest.Add(Format(':%.2x %.4x %.2x %.2x', [0, 0, 1, 255]));
  finally
    Dest.EndUpdate;
  end;
end;

end.
