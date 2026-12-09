unit Support_Stream;

{$mode delphi}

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
    function ReadStreamC: TMemoryStream;
    function ReadBitmap: TBitmap;
    procedure Decrypt(seed, start, len: Integer);
    procedure Decrypt2(seed, start, len: Integer);
    function ConvertToString: string;
    procedure ConvertFromString(str: string);
  end;

implementation

var
  map1: array[0..255] of Byte;
  map2: array[0..255] of Byte;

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
  ReadBuffer(Result, 4);
end;

function CStream.ReadReal: Real;
begin
  ReadBuffer(Result, 8);
end;

function CStream.ReadString: string;
var
  len, i: Integer;
  ch: AnsiChar;
begin
  Result := '';
  len := ReadInteger;
  for i := 1 to len do
  begin
    ReadBuffer(ch, 1);
    Result := Result + ch;
  end;
end;

function CStream.ReadBoolean: Boolean;
var
  v: Integer;
begin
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
var
  i: Integer;
  ch: AnsiChar;
begin
  WriteInteger(Length(str));
  for i := 1 to Length(str) do
  begin
    ch := str[i];
    WriteBuffer(ch, 1);
  end;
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

function CStream.ReadStreamC: TMemoryStream;
var
  len: Integer;
  tmp: TMemoryStream;
begin
  Result := TMemoryStream.Create;
  len := ReadInteger;
  if len <> 0 then
  begin
    tmp := TMemoryStream.Create;
    tmp.CopyFrom(Self, len);
    tmp.Position := 0;
    ZDecompressStream(tmp, Result);
    tmp.Free;
    Result.Position := 0;
  end;
end;

function CStream.ReadBitmap: TBitmap;
var
  ms: TMemoryStream;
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

end.
