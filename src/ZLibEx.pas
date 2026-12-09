unit ZLibEx;

{$mode delphi}

interface

uses
  Classes, zstream;

procedure ZCompressStream(inStream, outStream: TStream);
procedure ZDecompressStream(inStream, outStream: TStream);

implementation

procedure ZCompressStream(inStream, outStream: TStream);
var
  cs: TCompressionStream;
  buf: array[0..8191] of Byte;
  cnt: LongInt;
begin
  cs := TCompressionStream.Create(clDefault, outStream);
  try
    repeat
      cnt := inStream.Read(buf, SizeOf(buf));
      if cnt > 0 then
        cs.WriteBuffer(buf, cnt);
    until cnt = 0;
  finally
    cs.Free;
  end;
end;

procedure ZDecompressStream(inStream, outStream: TStream);
var
  ds: TDecompressionStream;
  buf: array[0..8191] of Byte;
  cnt: LongInt;
begin
  ds := TDecompressionStream.Create(inStream);
  try
    repeat
      cnt := ds.Read(buf, SizeOf(buf));
      if cnt > 0 then
        outStream.WriteBuffer(buf, cnt);
    until cnt = 0;
  finally
    ds.Free;
  end;
end;

end.
