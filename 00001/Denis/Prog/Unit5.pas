unit Unit5;

interface

uses
  CommInt, ExtCtrls, Classes, Unit2, syncobjs;


const
  TimeOut = 300;

type
  CommandStr = array[0..2] of char;

const
  spVersion: CommandStr = 'VI'#13;
  spEchoOn: CommandStr = 'E1'#13;
  spEchoOff: CommandStr = 'E0'#13;
  spReadProg: CommandStr = 'RP'#13;
  spWriteProg: CommandStr = 'PC'#13;
  spReadData: CommandStr = 'RD'#13;
  spWriteData: CommandStr = 'PD'#13;

type
  Command = (cmEmpty, cmVersion, cmEchoOn, cmEchoOff,
    cmReadProg, cmWriteProg, cmReadData, cmWriteData);

  TBuffer = array[0..65535] of byte;
  PBuffer = ^TBuffer;

  TEchoBuffer = record
    Command: array[0..2] of char;
    Buffer: TBuffer;
  end;

  TDataBlock = record
    Size: Word;
    Sum: Byte;
    Buffer: TBuffer;
  end;
  PDataBlock = ^TDataBlock;

  TOnReadBlock = procedure(A: array of byte; Count: Integer) of object;

  TBaseProtocolMode = (pmIdle, pmRead, pmEchoCheck, pmWrite);

  TReadMode = (rmData, rmBuffer);

  TBaseProtocol = class
  private
    m_CommPort: TComm;
    m_Timer: TTimer;
    m_CriticalSection: TCriticalSection;
    m_Buffer: array of byte;
    m_Offset: Integer;
    m_WriteBuffer: array of byte;
    m_WriteOffset: Integer;
    m_WriteCount: Integer;
    m_EchoMode: Boolean;
    m_Mode: TBaseProtocolMode;
    m_ReadMode: TReadMode;
    m_ReadFlag: Integer;
    m_OnReadBlock: TOnReadBlock;
    procedure OnRXChar(Sender: TObject; Count: Integer);
    procedure OnTimer(Sender: TObject);
    procedure _WriteByte;
  public
    constructor Create;
    destructor Destroy; override;
    procedure InitDevice;
    procedure UpdateEchoMode;
    procedure TerminateRead;
    function WriteBlock(var Block; Count: Integer): Boolean;
    property Port: TComm read m_CommPort;
    property EchoMode: Boolean read m_EchoMode;
    property ReadMode: TReadMode read m_ReadMode write m_ReadMode;
    property OnReadBlock: TOnReadBlock read m_OnReadBlock write m_OnReadBlock;
  end;


  TProgrammer = class
  private
    m_Device: TBaseProtocol;
    m_LastCommand: Command;
    m_CurrentFrm: TfrmFile;
    m_CurrentStream: TStream;
    m_LastWord: word;
    m_WriteCount: Integer;
    m_Sum: word;
    procedure OnReadBlock(A: array of byte; Count: Integer);
    procedure ProcVersion(A: array of byte; Count: Integer);
    procedure ProcEchoOn(A: array of byte; Count: Integer);
    procedure ProcEchoOff(A: array of byte; Count: Integer);
    procedure ProcReadProg(A: array of byte; Count: Integer);
    procedure ProcWriteProg(A: array of byte; Count: Integer);
    procedure ProcReadData(A: array of byte; Count: Integer);
    procedure ProcWriteData(A: array of byte; Count: Integer);
  public
    constructor Create;
    destructor Destroy; override;
    procedure _WriteWord;
    function DoReadProgram: Boolean;
    function DoWriteProgram(frm: TfrmFile): Boolean;
    function DoReadData: Boolean;
    function DoWriteData(frm: TfrmFile): Boolean;
    function DoVersion: Boolean;
    function DoEchoOff: Boolean;
    function DoEchoOn: Boolean;
    property Protocol: TBaseProtocol read m_Device;
  end;

procedure LoadHexFromFile(FileName: string; Strs: TStrings);
procedure LoadBinFromFile(FileName: string; Strs: TStrings);
procedure SaveHexToFile(FileName: string; Strs: TStrings; FileType: TFileType);
procedure SaveBinToFile(FileName: string; Strs: TStrings; FileType: TFileType);
procedure ConvertBinToHex(Sour, Dest: TStrings);
procedure ConvertHexToBin(Sour, Dest: TStrings);
procedure _BinFromStream(S: TStream; Strs: TStrings);
procedure _BinToStream(S: TStream; Strs: TStrings);
procedure _InitProgressBar(Max: Integer);
procedure _UpdateProgressBar(Pos: Integer);

implementation

uses Unit1, Unit4, SysUtils, Dialogs;

constructor TBaseProtocol.Create;
begin
  inherited Create;
  m_CriticalSection := TCriticalSection.Create;
  m_Timer := TTimer.Create(nil);
  m_Timer.Enabled := False;
  m_CommPort := TComm.Create(nil);
  m_CommPort.ReadTimeout := TimeOut;
  m_CommPort.WriteTimeout := TimeOut;
  SetLength(m_Buffer, 65535);
  SetLength(m_WriteBuffer, 65535);
  m_Offset := 0;
  m_ReadFlag := 0;
  m_Mode := pmIdle;
  m_CommPort.OnRXChar := OnRXChar;
  m_Timer.OnTimer := OnTimer;
//  Инициализировать порт
  InitDevice;
end;

destructor TBaseProtocol.Destroy;
begin
  m_WriteBuffer := nil;
  m_Buffer := nil;
  m_Timer.Destroy;
  m_CommPort.Destroy;
  m_CriticalSection.Destroy;
  inherited Destroy;
end;

procedure TBaseProtocol.InitDevice;
var
  frm: TfrmOptions;
begin
  frm := TfrmOptions.Create(nil);
  try
    if frm.rbComm1.Checked then
    begin
      m_CommPort.Close;
      m_CommPort.DeviceName := 'Com1';
      m_CommPort.Open;
    end
    else
      if frm.rbComm2.Checked then
      begin
        m_CommPort.Close;
        m_CommPort.DeviceName := 'Com2';
        m_CommPort.Open;
      end;
  finally
    frm.Free;
  end;
end;

procedure TBaseProtocol._WriteByte;
begin
  m_CriticalSection.Enter;
  try
    if m_Mode = pmWrite then
      if m_WriteOffset < m_WriteCount then
      begin
        Port.Write(m_WriteBuffer[m_WriteOffset], 1);
        Inc(m_WriteOffset);
      end
      else m_Mode := pmRead;
  finally
    m_CriticalSection.Leave;
  end;
end;

procedure TBaseProtocol.UpdateEchoMode;
const
  spEcho: array[0..0] of char = #13;
begin
  m_CriticalSection.Enter;
  try
    Port.Write(spEcho, SizeOf(spEcho));
    m_Mode := pmEchoCheck;
  finally
    m_CriticalSection.Leave;
  end;
end;

procedure TBaseProtocol.TerminateRead;
begin
  m_CriticalSection.Enter;
  try
    if m_Timer.Enabled then OnTimer(m_Timer);
    m_Mode := pmIdle;
  finally
    m_CriticalSection.Leave;
  end;
end;

function TBaseProtocol.WriteBlock(var Block; Count: Integer): Boolean;
begin
  Result := True;
  m_CriticalSection.Enter;
  try
    if m_EchoMode then
    begin
      Move(Block, m_WriteBuffer[0], Count);
      m_WriteCount := Count;
      m_WriteOffset := 0;
      m_Mode := pmWrite;
      _WriteByte;
    end
    else
    begin
      m_Mode := pmWrite;
      Port.Write(Block, Count);
      m_Mode := pmRead;
    end;
  finally
    m_CriticalSection.Leave;
  end;
end;

procedure TBaseProtocol.OnRXChar(Sender: TObject; Count: Integer);
label
  rep;
var
  W: Word;
  I: Integer;
begin
  m_CommPort.Read(m_Buffer[m_Offset], Count);
rep:
  case m_Mode of
    pmEchoCheck:
      begin
        m_EchoMode := m_Buffer[m_Offset] = 13;
        m_Mode := pmIdle;
        m_Offset := 0;
      end;
    pmWrite:
      begin
        if m_EchoMode then
        begin
          if m_WriteBuffer[m_WriteOffset - 1] <> m_Buffer[m_Offset] then
            raise Exception.Create('Получен неверный ответ на посылку в режиме "Эха"');
          Move(m_Buffer[m_Offset + 1], m_Buffer[m_Offset], Count - 1);
          Dec(Count);
          if m_Buffer[m_Offset] = 13 then for I := 0 to 20000000 do;
          _WriteByte;
          if (m_Mode = pmRead) and (Count > 0) then goto rep;
        end
        else raise Exception.Create('Некоректное состояние протокола');
      end;
    pmRead:
      begin
        Inc(m_Offset, Count);
        if m_ReadMode = rmBuffer then
        begin
          if (m_Offset > 1) and (m_ReadFlag = 0) then
          begin
            W := m_Buffer[0] + m_Buffer[1] shl 8;
            frmMain.StatusBar.Panels[0].Text := 'прием данных от программатора';
            _InitProgressBar(W * 2);
            Move(m_Buffer[m_Offset - Count + 2], m_Buffer[m_Offset - Count], Count - 2);
            Dec(m_Offset, 2);
            Dec(Count, 2);
            m_ReadFlag := 1;
          end;
          _UpdateProgressBar(m_Offset);
        end;
        m_Timer.Enabled := False;
        m_Timer.Interval := TimeOut;
        m_Timer.Enabled := True;
      end;
    pmIdle:
  end;
end;

procedure TBaseProtocol.OnTimer(Sender: TObject);
var
  K: Integer;
begin
  frmMain.StatusBar.Panels[0].Text := '';
  m_Timer.Enabled := False;
  K := m_Offset;
  if (m_Buffer[K-2] = $4F) and (m_Buffer[K-1] = $6B) then Dec(K, 2);
  m_Offset := 0;
  if Assigned(m_OnReadBlock) then m_OnReadBlock(m_Buffer, K);
  FillChar(PBuffer(m_Buffer)^, 65535, #0);
//  _InitProgressBar(0);
  m_ReadFlag := 0;
end;

  {  TProgrammer  }

procedure TProgrammer.OnReadBlock(A: array of byte; Count: Integer);
begin
  case m_LastCommand of
    cmVersion: ProcVersion(A, Count);
    cmEchoOn: ProcEchoOn(A, Count);
    cmEchoOff: ProcEchoOff(A, Count);
    cmReadProg: ProcReadProg(A, Count);
    cmWriteProg: ProcWriteProg(A, Count);
    cmReadData: ProcReadData(A, Count);
    cmWriteData: ProcWriteData(A, Count);
//    else raise Exception.Create('Ошибка при приеме данных');
  end;
end;

constructor TProgrammer.Create;
begin
  inherited Create;
  m_Device := TBaseProtocol.Create;
  m_Device.Port.BaudRate := br2400;
  m_Device.OnReadBlock := OnReadBlock;
  m_Device.UpdateEchoMode;
  m_CurrentStream := TMemoryStream.Create;
  m_Device.ReadMode := rmData;
end;

destructor TProgrammer.Destroy;
begin
  m_CurrentStream.Destroy;
  m_Device.Destroy;
  inherited Destroy;
end;

procedure TProgrammer._WriteWord;
var
  W: word;
begin
  with m_CurrentStream do
    if Position < Size then
    begin
      W := 0;
      Read(W, SizeOf(W));
      m_LastWord := W;
      Inc(m_Sum, W);
      m_Device.WriteBlock(W, SizeOf(W));
    end;
end;

procedure TProgrammer.ProcVersion(A: array of byte; Count: Integer);
var
  str: string;
  I: Integer;
begin
  str := '';
  I := 0;
  while I < Count do
  begin
    str := str + char(A[I]);
    Inc(I);
  end;
  ShowMessage(str);
  m_LastCommand := cmEmpty;
end;

procedure TProgrammer.ProcEchoOn(A: array of byte; Count: Integer);
begin
  m_Device.m_EchoMode := True;
  m_LastCommand := cmEmpty;
end;

procedure TProgrammer.ProcEchoOff(A: array of byte; Count: Integer);
begin
  m_Device.m_EchoMode := False;
  m_LastCommand := cmEmpty;
end;

procedure TProgrammer.ProcReadProg(A: array of byte; Count: Integer);
begin
  m_CurrentStream.Size := 0;
  m_CurrentStream.Write(A, Count);
  m_CurrentStream.Seek(0, soFromBeginning);
  _BinFromStream(m_CurrentStream, m_CurrentFrm.mmHex.Lines);
  m_LastCommand := cmEmpty;
end;

procedure TProgrammer.ProcWriteProg(A: array of byte; Count: Integer);
const
  msg = 'Произошла ошибка при записи слова "%d" по адресу "%d"';
  msg1 = 'Запись произведена успешно';
begin
  if not ((Count = 1) and (A[0] = 0)) then
    raise Exception.Create(Format(msg, [m_LastWord, m_CurrentStream.Position]));
  if m_CurrentStream.Position < m_CurrentStream.Size then
  begin
    _WriteWord;
    Inc(m_WriteCount);
    _UpdateProgressBar(m_WriteCount);
  end
  else
  //  посылаем контрольную сумму
  begin
    m_Device.WriteBlock(m_Sum, SizeOf(m_Sum));
    _InitProgressBar(0);
    m_LastCommand := cmEmpty;
    ShowMessage(msg1);
  end;
end;

procedure TProgrammer.ProcReadData(A: array of byte; Count: Integer);
begin
  m_CurrentStream.Size := 0;
  m_CurrentStream.Write(A, Count);
  m_CurrentStream.Seek(0, soFromBeginning);
  _BinFromStream(m_CurrentStream, m_CurrentFrm.mmHex.Lines);
  m_LastCommand := cmEmpty;
end;

procedure TProgrammer.ProcWriteData(A: array of byte; Count: Integer);
const
  msg = 'Произошла ошибка при записи слова "%d" по адресу "%d"';
  msg1 = 'Запись произведена успешно';
begin
  if not ((Count = 1) and (A[0] = 0)) then
    raise Exception.Create(Format(msg, [m_LastWord, m_CurrentStream.Position]));
  if m_CurrentStream.Position < m_CurrentStream.Size then
  begin
    _WriteWord;
    Inc(m_WriteCount);
    _UpdateProgressBar(m_WriteCount);
  end
  else
  //  посылаем контрольную сумму
  begin
    m_Device.WriteBlock(m_Sum, SizeOf(m_Sum));
    _InitProgressBar(0);
    m_LastCommand := cmEmpty;
    ShowMessage(msg1);
  end;
end;

function TProgrammer.DoReadProgram: Boolean;
begin
  m_Device.TerminateRead;
  m_LastCommand := cmReadProg;
  m_Device.ReadMode := rmBuffer;
  m_Device.WriteBlock(spReadProg, SizeOf(spReadProg));
  m_CurrentFrm := frmMain.CreateMDIChild('aaa');
end;

function TProgrammer.DoWriteProgram(frm: TfrmFile): Boolean;
var
  W: Word;
  Buf: array of byte;
  I: Integer;
begin
  m_Device.TerminateRead;
  m_LastCommand := cmWriteProg;
  //  преобразовать текстовый BIN файл в бинарный
  m_CurrentStream.Size := 0;
  _BinToStream(m_CurrentStream, frm.mmHex.Lines);
  m_CurrentStream.Position := 0;
  //  подготовить данные к записи в КОМ порт
  SetLength(Buf, 1024);
  try
    I := 0;
    Move(spWriteProg, Buf[I], SizeOf(spWriteProg));
    Inc(I, SizeOf(spWriteProg));
    W := m_CurrentStream.Size div 2;
    _InitProgressBar(W);
    Move(W, Buf[I], SizeOf(W));
    Inc(I, SizeOf(W));
    with m_CurrentStream do
      if Position < Size then
      begin
        W := 0;
        Read(W, SizeOf(W));
        m_LastWord := W;
        m_Sum := W;
        Move(W, Buf[I], SizeOf(W));
        Inc(I, SizeOf(W));
      end;
  //  произвести запись данных в КОМ порт
  //  1. комманда записи
  //  2. число слов
  //  3. первое слово
    m_Device.ReadMode := rmData;
    m_Device.WriteBlock(Buf[0], I);
    m_WriteCount := 1;
    _UpdateProgressBar(m_WriteCount);
  finally
    Buf := 0;
  end;
end;

function TProgrammer.DoReadData: Boolean;
begin
  m_Device.TerminateRead;
  m_LastCommand := cmReadData;
  m_Device.ReadMode := rmBuffer;
  m_Device.WriteBlock(spReadData, SizeOf(spReadData));
  m_CurrentFrm := frmMain.CreateMDIChild('aaa');
end;

function TProgrammer.DoWriteData(frm: TfrmFile): Boolean;
var
  W: Word;
  Buf: array of byte;
  I: Integer;
begin
  m_Device.TerminateRead;
  m_LastCommand := cmWriteData;
  //  преобразовать текстовый BIN файл в бинарный
  m_CurrentStream.Size := 0;
  _BinToStream(m_CurrentStream, frm.mmHex.Lines);
  m_CurrentStream.Position := 0;
  //  подготовить данные к записи в КОМ порт
  SetLength(Buf, 1024);
  try
    I := 0;
    Move(spWriteData, Buf[I], SizeOf(spWriteData));
    Inc(I, SizeOf(spWriteData));
    W := m_CurrentStream.Size div 2;
    _InitProgressBar(W);
    Move(W, Buf[I], SizeOf(W));
    Inc(I, SizeOf(W));
    with m_CurrentStream do
      if Position < Size then
      begin
        W := 0;
        Read(W, SizeOf(W));
        m_LastWord := W;
        m_Sum := W;
        Move(W, Buf[I], SizeOf(W));
        Inc(I, SizeOf(W));
      end;
  //  произвести запись данных в КОМ порт
  //  1. комманда записи
  //  2. число слов
  //  3. первое слово
    m_Device.ReadMode := rmData;
    m_Device.WriteBlock(Buf[0], I);
    m_WriteCount := 1;
    _UpdateProgressBar(m_WriteCount);
  finally
    Buf := 0;
  end;
end;

function TProgrammer.DoVersion: Boolean;
begin
  m_Device.TerminateRead;
  m_LastCommand := cmVersion;
  m_Device.ReadMode := rmData;
  m_Device.WriteBlock(spVersion, SizeOf(spVersion));
end;

function TProgrammer.DoEchoOff: Boolean;
begin
  m_Device.TerminateRead;
  m_LastCommand := cmEchoOff;
  m_Device.ReadMode := rmData;
  m_Device.WriteBlock(spEchoOff, SizeOf(spEchoOff));
end;

function TProgrammer.DoEchoOn: Boolean;
begin
  m_Device.TerminateRead;
  m_LastCommand := cmEchoOn;
  m_Device.ReadMode := rmData;
  m_Device.WriteBlock(spEchoOn, SizeOf(spEchoOn));
end;

{  Процедуры по обработке hex и bin файлов  }

procedure _InitProgressBar(Max: Integer);
begin
  frmMain.StatusBar.ProgressMin := 0;
  frmMain.StatusBar.ProgressMax := Max;
  frmMain.StatusBar.ProgressPos := 0;
  frmMain.StatusBar.ProgressBar.Update;
end;

procedure _UpdateProgressBar(Pos: Integer);
begin
  frmMain.StatusBar.ProgressPos := Pos;
  frmMain.StatusBar.ProgressBar.Update;
end;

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
  _InitProgressBar(S.Size);
  frmMain.StatusBar.Panels[0].Text := 'преобразование данных в BIN формат';
  Strs.BeginUpdate;
  try
    C := S.Read(B, SizeOf(B));
    while C > 0 do
    begin
      _UpdateProgressBar(S.Position);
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
    _InitProgressBar(0);
    frmMain.StatusBar.Panels[0].Text := '';
  end;
end;

procedure _BinToStream(S: TStream; Strs: TStrings);
const
  Count = 16;
var
  I, J: Integer;
  By: Byte;
begin
  _InitProgressBar(Strs.Count);
  frmMain.StatusBar.Panels[0].Text := 'преобразование данных из BIN в пром. формат';
  Strs.BeginUpdate;
  try
    for I := 0 to Strs.Count - 1 do
    begin
      _UpdateProgressBar(I);
      J := 1;
      while J <= Length(Strs[I]) do
      begin
        _ReadByte(Strs[I], J, By);
        S.Write(By, SizeOf(By));
      end;
    end;
  finally
    Strs.EndUpdate;
    _InitProgressBar(0);
    frmMain.StatusBar.Panels[0].Text := '';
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
  _InitProgressBar(Sour.Count);
  frmMain.StatusBar.Panels[0].Text := 'преобразование данных из HEX в BIN формат';
  FillChar(Empty, SizeOf(Empty), #0);
  Result := TMemoryStream.Create;
  for I := 0 to Sour.Count - 1 do
  begin
    _UpdateProgressBar(I);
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
  _InitProgressBar(0);
  frmMain.StatusBar.Panels[0].Text := '';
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
  _InitProgressBar(Sour.Count);
  frmMain.StatusBar.Panels[0].Text := 'преобразование данных из BIN в HEX формат';
  Dest.BeginUpdate;
  try
    Address := 0;
    for I := 0 to Sour.Count - 1 do
    begin
      _UpdateProgressBar(I);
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
    _InitProgressBar(0);
    frmMain.StatusBar.Panels[0].Text := '';
  end;
end;

end.
