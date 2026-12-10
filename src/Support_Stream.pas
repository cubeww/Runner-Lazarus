unit Support_Stream;

{$mode delphi}
{$pointermath on}

interface

uses
  SysUtils, Classes, Graphics, ZLibEx, logger;

type
  CStream = class(TMemoryStream)
  public
    function ReadInteger: Integer;
    function ReadReal: Real;
    function ReadString: string;
    function ReadBoolean: Boolean;
    procedure WriteInteger(val: Integer);
    procedure WriteReal(val: Real);
    procedure WriteString(str: string);
    procedure WriteBoolean(val: Boolean);
    function ReadStream: TMemoryStream;
    procedure WriteStream(ms: TMemoryStream);
    function ReadStreamC: CStream;
    procedure WriteStreamC(ms: TMemoryStream);
    function ReadStreamE: CStream;
    procedure WriteStreamE(ms: TMemoryStream);
    function ReadBitmap: TBitmap;
    procedure WriteBitmap(bmp: TBitmap);
    procedure Encrypt(seed, start, len: Integer);
    procedure Decrypt(seed, start, len: Integer);
    procedure Encrypt2(seed, start, len: Integer);
    procedure Decrypt2(seed, start, len: Integer);
    function CheckSum: Integer;
    function ConvertToString: string;
    procedure ConvertFromString(str: string);
    class procedure InitFastCRC;
    class function CalcCRC(len: Integer; buf: PByte): LongWord;
    class function LocalRandom(var s1, s2: LongWord): LongWord;
    function DecryptWad(offset: Integer): Boolean;
  end;

implementation

var
  map1: array[0..255] of Byte;
  map2: array[0..255] of Byte;
  FastCRCTable: array[0..255] of LongWord;
  FastCRCReady: Boolean = False;

procedure SetKey(seed: Integer);
var
  a, b, i, j: Integer;
  t: Byte;
begin
  a := 6 + (seed mod 250);
  if a < 0 then Inc(a, 256);
  b := seed div 250;
  if b < 0 then Inc(b, 256);
  for i := 0 to 255 do map1[i] := i;
  for i := 0 to 255 do map2[i] := i;
  for i := 1 to 10000 do
  begin
    j := 1 + ((i * a + b) mod 254);
    t := map1[j];
    map1[j] := map1[j + 1];
    map1[j + 1] := t;
  end;
  for i := 1 to 255 do
    map2[map1[i]] := i;
end;

function CStream.ReadInteger: Integer;
begin
  Result := 0;
  ReadBuffer(Result, 4);
end;

function CStream.ReadReal: Real;
begin
  Result := 0.0;
  ReadBuffer(Result, 8);
end;

function CStream.ReadString: string;
var
  len: Integer;
begin
  Result := '';
  len := ReadInteger;
  if len > 0 then
  begin
    SetLength(Result, len);
    ReadBuffer(Result[1], len);
  end;
end;

function CStream.ReadBoolean: Boolean;
var
  v: Integer;
begin
  v := 0;
  ReadBuffer(v, 4);
  Result := v > 0;
end;

procedure CStream.WriteInteger(val: Integer);
begin
  WriteBuffer(val, 4);
end;

procedure CStream.WriteReal(val: Real);
begin
  WriteBuffer(val, 8);
end;

procedure CStream.WriteString(str: string);
begin
  WriteInteger(Length(str));
  if Length(str) > 0 then
    WriteBuffer(str[1], Length(str));
end;

procedure CStream.WriteBoolean(val: Boolean);
var
  v: Integer;
begin
  if val then v := 1 else v := 0;
  WriteBuffer(v, 4);
end;

function CStream.ReadStream: TMemoryStream;
var
  len: Integer;
begin
  Result := TMemoryStream.Create;
  len := ReadInteger;
  if len <> 0 then
    Result.CopyFrom(Self, len);
  Result.Position := 0;
end;

procedure CStream.WriteStream(ms: TMemoryStream);
var
  oldPos: Int64;
begin
  oldPos := ms.Position;
  ms.Position := 0;
  WriteInteger(ms.Size);
  if ms.Size > 0 then
    CopyFrom(ms, ms.Size);
  ms.Position := oldPos;
end;

function CStream.ReadStreamC: CStream;
var
  len: Integer;
  tmp: TMemoryStream;
begin
  Result := CStream.Create;
  len := ReadInteger;
  if len <> 0 then
  begin
    tmp := TMemoryStream.Create;
    try
      tmp.CopyFrom(Self, len);
      tmp.Position := 0;
      ZDecompressStream(tmp, Result);
      Result.Position := 0;
    finally
      tmp.Free;
    end;
  end;
end;

procedure CStream.WriteStreamC(ms: TMemoryStream);
var
  oldPos: Int64;
  tmp: TMemoryStream;
begin
  oldPos := ms.Position;
  ms.Position := 0;
  tmp := TMemoryStream.Create;
  try
    ZCompressStream(ms, tmp);
    tmp.Position := 0;
    WriteInteger(tmp.Size);
    if tmp.Size > 0 then
      CopyFrom(tmp, tmp.Size);
  finally
    tmp.Free;
  end;
  ms.Position := oldPos;
end;

function CStream.ReadStreamE: CStream;
var
  n1, n2, i, j, len: Integer;
  table: array[0..255] of Byte;
  inv: array[0..255] of Byte;
  p: PByte;
  t: Byte;
begin
  n1 := ReadInteger;
  n2 := ReadInteger;
  for i := 0 to n1 - 1 do
    ReadInteger;
  ReadBuffer(table[0], 256);
  for i := 0 to n2 - 1 do
    ReadInteger;

  for i := 0 to 255 do
    inv[table[i]] := Byte(i);

  Result := CStream.Create;
  len := ReadInteger;
  if len > 0 then
  begin
    Result.CopyFrom(Self, len);
    p := PByte(Result.Memory);
    for i := len - 1 downto 1 do
      p[i] := Byte(Integer(inv[p[i]]) - Integer(p[i - 1]) - i);
    for i := len - 1 downto 0 do
    begin
      j := i - Integer(table[i mod 256]);
      if j < 0 then
        j := 0;
      t := p[i];
      p[i] := p[j];
      p[j] := t;
    end;
  end;
  Result.Position := 0;
end;

procedure CStream.WriteStreamE(ms: TMemoryStream);
var
  i, j, n1, n2, len: Integer;
  table: array[0..255] of Byte;
  t: Byte;
  p: PByte;
begin
  Randomize;
  for i := 0 to 255 do
    table[i] := Byte(i);
  for i := 0 to 255 do
  begin
    j := Random(256);
    t := table[i];
    table[i] := table[j];
    table[j] := t;
  end;
  n1 := Random(100) + 100;
  n2 := Random(100) + 100;
  WriteInteger(n1);
  WriteInteger(n2);
  for i := 0 to n1 - 1 do
    WriteInteger(Random(1000000));
  WriteBuffer(table[0], 256);
  for i := 0 to n2 - 1 do
    WriteInteger(Random(1000000));

  ms.Position := 0;
  len := ms.Size;
  p := PByte(ms.Memory);
  for i := 0 to len - 1 do
  begin
    j := i - Integer(table[i mod 256]);
    if j < 0 then
      j := 0;
    t := p[i];
    p[i] := p[j];
    p[j] := t;
  end;
  for i := 1 to len - 1 do
    p[i] := table[(i + Integer(p[i - 1]) + Integer(p[i])) mod 256];

  ms.Position := 0;
  WriteInteger(len);
  if len > 0 then
    CopyFrom(ms, len);
end;

function CStream.ReadBitmap: TBitmap;
var
  ms: CStream;
begin
  Result := nil;
  if ReadBoolean then
  begin
    Result := TBitmap.Create;
    ms := ReadStreamC;
    try
      Result.LoadFromStream(ms);
    except
      on E: Exception do
      begin
        Log.LogError('Failed to LoadFromStream :' + E.Message, 'CStream.ReadBitmap');
        Result.Free;
        Result := nil;
      end;
    end;
    ms.Free;
  end;
end;

procedure CStream.WriteBitmap(bmp: TBitmap);
var
  ms: TMemoryStream;
begin
  WriteBoolean(bmp <> nil);
  if bmp <> nil then
  begin
    ms := TMemoryStream.Create;
    try
      bmp.SaveToStream(ms);
      WriteStreamC(ms);
    finally
      ms.Free;
    end;
  end;
end;

procedure CStream.Encrypt(seed, start, len: Integer);
var
  i: Integer;
  p: PByte;
begin
  SetKey(seed);
  if len <= 0 then
    len := Size - start;
  p := PByte(Memory);
  for i := start to start + len - 1 do
    p[i] := map1[p[i]];
end;

procedure CStream.Decrypt(seed, start, len: Integer);
var
  i: Integer;
  p: PByte;
begin
  SetKey(seed);
  if len <= 0 then
    len := Size - start;
  p := PByte(Memory);
  for i := start to start + len - 1 do
    p[i] := map2[p[i]];
end;

procedure CStream.Encrypt2(seed, start, len: Integer);
var
  i: Integer;
  p: PByte;
begin
  SetKey(seed);
  if len <= 0 then
    len := Size - start;
  p := PByte(Memory);
  for i := start to start + len - 1 do
    p[i] := map1[(i + Integer(p[i])) mod 256];
end;

procedure CStream.Decrypt2(seed, start, len: Integer);
var
  i: Integer;
  p: PByte;
begin
  SetKey(seed);
  if len <= 0 then
    len := Size - start;
  p := PByte(Memory);
  for i := start to start + len - 1 do
    p[i] := Byte(map2[p[i]] - (i mod 256));
end;

function CStream.CheckSum: Integer;
var
  i: Integer;
  p: PByte;
begin
  Result := 0;
  p := PByte(Memory);
  for i := 0 to Size - 1 do
    Result := (Result + p[i]) mod 1000000;
end;

function CStream.ConvertToString: string;
var
  i: Integer;
  p: PByte;
begin
  Result := '';
  p := PByte(Memory);
  for i := 0 to Size - 1 do
    Result := Result + IntToHex(p[i], 2);
end;

procedure CStream.ConvertFromString(str: string);
var
  i: Integer;
  b: Byte;
begin
  Clear;
  for i := 1 to Length(str) div 2 do
  begin
    b := Byte(StrToInt('$' + str[2 * i - 1] + str[2 * i]));
    WriteBuffer(b, 1);
  end;
  Position := 0;
end;

class procedure CStream.InitFastCRC;
var
  i, j: Integer;
  c: LongWord;
begin
  for i := 0 to 255 do
  begin
    c := LongWord(i);
    for j := 0 to 7 do
    begin
      if (c and 1) <> 0 then
        c := (c shr 1) xor $EDB88320
      else
        c := c shr 1;
    end;
    FastCRCTable[i] := c;
  end;
  FastCRCReady := True;
end;

class function CStream.CalcCRC(len: Integer; buf: PByte): LongWord;
var
  i: Integer;
begin
  if not FastCRCReady then
    InitFastCRC;
  Result := $FFFFFFFF;
  for i := 0 to len - 1 do
    Result := FastCRCTable[buf[i] xor Byte(Result)] xor (Result shr 8);
end;

class function CStream.LocalRandom(var s1, s2: LongWord): LongWord;
begin
  s2 := (s2 shr 16) + 36969 * (s2 and $FFFF);
  s1 := (s1 shr 16) + 18000 * (s1 and $FFFF);
  Result := (s1 and $FFFF) + (s2 shl 16);
end;

function CStream.DecryptWad(offset: Integer): Boolean;
var
  base, payload: PByte;
  payloadLen, i: Integer;
  seed, expectedCrc, s1, s2, dw: LongWord;
  keyW: UnicodeString;
begin
  Result := False;
  if not FastCRCReady then
    InitFastCRC;
  if (offset < 0) or (Size - offset < 12) then
    Exit;

  base := PByte(Memory) + offset;
  payloadLen := Size - offset - 12;
  seed := PLongWord(base)^;
  keyW := '_MJD' + UnicodeString(IntToStr(seed)) + '#RWK';
  s1 := CalcCRC(Length(keyW) * 2, PByte(PWideChar(keyW)));

  expectedCrc := PLongWord(base + 4)^;
  s2 := expectedCrc;
  payload := base + 12;

  i := Integer(Byte(s1)) + 6;
  while i < payloadLen - 5 do
  begin
    dw := PLongWord(payload + i)^;
    PLongWord(payload + i)^ := LocalRandom(s1, s2) xor dw;
    Inc(i, 4);
  end;

  Result := CalcCRC(payloadLen, payload) = expectedCrc;
end;

end.
