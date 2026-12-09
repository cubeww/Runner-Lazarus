unit Graphics_Bitmap32;

{$mode delphi}
{$pointermath on}

interface

uses
  SysUtils, Classes, Types, Math, Graphics, GraphType, IntfGraphics, sdl,
  Support_Stream, GIFReader;

type
  TDWordArray = array[0..MaxInt div 4 - 1] of LongWord;
  PDWordArray = ^TDWordArray;

  CBitmap32 = class
  public
    exist: Boolean;
    width: Integer;
    height: Integer;
    bits: PDWordArray;
    surface: PSDL_Surface;
    constructor CreateFromStream(str: CStream);
    constructor CreateDuplicate(bmp: CBitmap32);
    constructor CreateDuplicatePart(bmp: CBitmap32; x, y, w, h: Integer);
    constructor CreateColor(w, h: Integer; col: TColor);
    constructor CreateGradient(w, h: Integer; col1, col2: TColor; kind: Integer);
    constructor CreateFromGraphics(gr: TGraphic; transp, smooth, alpha: Boolean);
    constructor CreateFromBitmap(bmp: TBitmap; transp, smooth: Boolean);
    constructor CreateFromBitmap24(bmp: TBitmap; transp, smooth: Boolean);
    constructor CreateFromGIF(gif: TGifImage; transp, smooth: Boolean);
    constructor CreateFromBitmap32(bmp: TBitmap; transp, smooth: Boolean);
    procedure RemoveBackground;
    procedure SmoothEdges;
    procedure ImproveBoundary;
    procedure SetAlphaFromBitmap(bmp: CBitmap32);
    procedure Stretch(w, h: Integer);
    function BoundingBox: TRect;
    function CreateBitmap24: TBitmap;
    destructor Destroy; override;
  end;

function Color_Merge(col1, col2: TColor; val: Real): TColor;

implementation

function Color_Merge(col1, col2: TColor; val: Real): TColor;
var
  r1, g1, b1, r2, g2, b2, r, g, b: Integer;
begin
  r1 := col1 and $FF;
  g1 := (col1 shr 8) and $FF;
  b1 := (col1 shr 16) and $FF;
  r2 := col2 and $FF;
  g2 := (col2 shr 8) and $FF;
  b2 := (col2 shr 16) and $FF;
  r := Round((1.0 - val) * r1 + val * r2);
  g := Round((1.0 - val) * g1 + val * g2);
  b := Round((1.0 - val) * b1 + val * b2);
  Result := TColor((r and $FF) + ((g and $FF) shl 8) + ((b and $FF) shl 16));
end;

{ CBitmap32 }

constructor CBitmap32.CreateFromStream(str: CStream);
var
  ms: TMemoryStream;
begin
  exist := False;
  surface := nil;
  if str.ReadInteger = 540 then
  begin
    exist := str.ReadBoolean;
    if exist then
    begin
      width := str.ReadInteger;
      height := str.ReadInteger;
      GetMem(bits, width * height * 4);
      ms := str.ReadStreamC;
      ms.ReadBuffer(bits^, width * height * 4);
      ms.Free;
    end;
  end;
end;

constructor CBitmap32.CreateDuplicate(bmp: CBitmap32);
var
  i, j: Integer;
begin
  exist := bmp.exist;
  surface := nil;
  width := bmp.width;
  height := bmp.height;
  if exist then
  begin
    GetMem(bits, width * height * 4);
    for j := 0 to height - 1 do
      for i := 0 to width - 1 do
        bits^[j * width + i] := bmp.bits^[j * width + i];
  end;
end;

constructor CBitmap32.CreateDuplicatePart(bmp: CBitmap32; x, y, w, h: Integer);
var
  i, j: Integer;
begin
  exist := bmp.exist and (x + w <= bmp.width) and (y + h <= bmp.height);
  surface := nil;
  if exist then
  begin
    width := w;
    height := h;
    GetMem(bits, width * height * 4);
    for j := 0 to height - 1 do
      for i := 0 to width - 1 do
        bits^[j * width + i] := bmp.bits^[(j + y) * bmp.width + (i + x)];
  end;
end;

constructor CBitmap32.CreateColor(w, h: Integer; col: TColor);
var
  i: Integer;
  c: LongWord;
begin
  exist := True;
  surface := nil;
  width := Max(1, w);
  height := Max(1, h);
  GetMem(bits, width * height * 4);
  c := $FF000000 or ((LongWord(col) and $FF) shl 16) or
       (LongWord(col) and $FF00) or ((LongWord(col) shr 16) and $FF);
  for i := 0 to width * height - 1 do
    bits^[i] := c;
end;

constructor CBitmap32.CreateGradient(w, h: Integer; col1, col2: TColor; kind: Integer);
var
  bmp: TBitmap;
  i, n: Integer;
  val: Real;
begin
  bmp := TBitmap.Create;
  surface := nil;
  bmp.PixelFormat := pf24bit;
  bmp.Width := Max(1, w);
  bmp.Height := Max(1, h);
  bmp.Canvas.Pen.Width := 1;
  case kind of
    0: { Horizontal }
      for i := 0 to w - 1 do
      begin
        bmp.Canvas.Pen.Color := Color_Merge(col1, col2, i / w);
        bmp.Canvas.MoveTo(i, 0);
        bmp.Canvas.LineTo(i, h);
      end;
    1: { Vertical }
      for i := 0 to h - 1 do
      begin
        bmp.Canvas.Pen.Color := Color_Merge(col1, col2, i / h);
        bmp.Canvas.MoveTo(0, i);
        bmp.Canvas.LineTo(w, i);
      end;
    2: { Rectangle }
      begin
        n := Min(w, h) div 2;
        for i := 0 to n do
        begin
          if n > 0 then val := i / n else val := 0.0;
          bmp.Canvas.Brush.Color := Color_Merge(col1, col2, val);
          bmp.Canvas.Pen.Color := Color_Merge(col1, col2, val);
          bmp.Canvas.Rectangle(i, i, w - i, h - i);
        end;
      end;
    3: { Ellipse }
      begin
        bmp.Canvas.Brush.Color := col1;
        bmp.Canvas.FillRect(bmp.Canvas.ClipRect);
        n := Min(w, h) div 2;
        for i := 0 to n do
        begin
          if n > 0 then val := i / n else val := 0.0;
          bmp.Canvas.Brush.Color := Color_Merge(col1, col2, val);
          bmp.Canvas.Pen.Color := Color_Merge(col1, col2, val);
          bmp.Canvas.Ellipse(i, i, w - i, h - i);
        end;
      end;
    4: { Double horizontal }
      begin
        n := w div 2;
        for i := 0 to n do
        begin
          if n > 0 then val := i / n else val := 0.0;
          bmp.Canvas.Pen.Color := Color_Merge(col1, col2, val);
          bmp.Canvas.MoveTo(i, 0);
          bmp.Canvas.LineTo(i, h);
          bmp.Canvas.MoveTo(w - i, 0);
          bmp.Canvas.LineTo(w - i, h);
        end;
      end;
    5: { Double vertical }
      begin
        n := h div 2;
        for i := 0 to n do
        begin
          if n > 0 then val := i / n else val := 0.0;
          bmp.Canvas.Pen.Color := Color_Merge(col1, col2, val);
          bmp.Canvas.MoveTo(0, i);
          bmp.Canvas.LineTo(w, i);
          bmp.Canvas.MoveTo(0, h - i);
          bmp.Canvas.LineTo(w, h - i);
        end;
      end;
  end;
  CreateFromBitmap24(bmp, False, False);
  bmp.Free;
end;

constructor CBitmap32.CreateFromGraphics(gr: TGraphic; transp, smooth, alpha: Boolean);
var
  bmp: TBitmap;
begin
  bmp := TBitmap.Create;
  surface := nil;
  bmp.PixelFormat := pf32bit;
  bmp.Width := Max(1, gr.Width);
  bmp.Height := Max(1, gr.Height);
  if transp then
  begin
    bmp.Canvas.Brush.Style := bsSolid;
    bmp.Canvas.Brush.Color := TColor($008040);
    bmp.Canvas.FillRect(bmp.Canvas.ClipRect);
  end;
  bmp.Canvas.Draw(0, 0, gr);
  if alpha then
    CreateFromBitmap32(bmp, transp, smooth)
  else
    CreateFromBitmap(bmp, transp, smooth);
  bmp.Free;
end;

constructor CBitmap32.CreateFromBitmap(bmp: TBitmap; transp, smooth: Boolean);
var
  tmp: TBitmap;
begin
  exist := False;
  surface := nil;
  if bmp = nil then Exit;
  if bmp.PixelFormat = pf24bit then
    CreateFromBitmap24(bmp, transp, smooth)
  else if bmp.PixelFormat = pf32bit then
    CreateFromBitmap32(bmp, transp, smooth)
  else
  begin
    tmp := TBitmap.Create;
    tmp.Assign(bmp);
    tmp.PixelFormat := pf24bit;
    CreateFromBitmap24(tmp, transp, smooth);
    tmp.Free;
  end;
end;

constructor CBitmap32.CreateFromBitmap24(bmp: TBitmap; transp, smooth: Boolean);
var
  intf: TLazIntfImage;
  p: PByte;
  i, j: Integer;
begin
  exist := False;
  surface := nil;
  if (bmp = nil) or (bmp.PixelFormat <> pf24bit) then Exit;
  exist := True;
  width := bmp.Width;
  height := bmp.Height;
  GetMem(bits, width * height * 4);
  intf := bmp.CreateIntfImage;
  if intf.DataDescription.BitsPerPixel = 24 then
  begin
    for j := 0 to height - 1 do
    begin
      p := PByte(intf.GetDataLineStart(j));
      for i := 0 to width - 1 do
        bits^[j * width + i] := $FF000000 + (LongWord(p[3 * i + 2]) shl 16) +
          (LongWord(p[3 * i + 1]) shl 8) + LongWord(p[3 * i]);
    end;
  end
  else if intf.DataDescription.ByteOrder = riboMSBFirst then
  begin
    for j := 0 to height - 1 do
    begin
      p := PByte(intf.GetDataLineStart(j));
      for i := 0 to width - 1 do
        bits^[j * width + i] := $FF000000 + (LongWord(p[4 * i + 1]) shl 16) +
          (LongWord(p[4 * i + 2]) shl 8) + LongWord(p[4 * i + 3]);
    end;
  end
  else
  begin
    for j := 0 to height - 1 do
    begin
      p := PByte(intf.GetDataLineStart(j));
      for i := 0 to width - 1 do
        bits^[j * width + i] := $FF000000 + (LongWord(p[4 * i + 2]) shl 16) +
          (LongWord(p[4 * i + 1]) shl 8) + LongWord(p[4 * i]);
    end;
  end;
  intf.Free;
  if transp then RemoveBackground;
  if transp and smooth then SmoothEdges;
end;

constructor CBitmap32.CreateFromGIF(gif: TGifImage; transp, smooth: Boolean);
var
  i, j: Integer;
  dstLine, dst: PByte;
  c: TFColorA;
begin
  exist := False;
  surface := nil;
  if gif = nil then Exit;
  exist := True;
  width := gif.Width;
  height := gif.Height;
  GetMem(bits, width * height * 4);
  dstLine := PByte(bits);
  for j := 0 to height - 1 do
  begin
    dst := dstLine;
    for i := 0 to width - 1 do
    begin
      c := gif.Lines[j][i];
      dst[3] := c.a;
      dst[0] := c.b;
      dst[1] := c.g;
      dst[2] := c.r;
      Inc(dst, 4);
    end;
    Inc(dstLine, 4 * width);
  end;
  if transp then RemoveBackground;
  if transp and smooth then SmoothEdges;
end;

constructor CBitmap32.CreateFromBitmap32(bmp: TBitmap; transp, smooth: Boolean);
var
  raw: TRawImage;
  srcLine, dstLine, src, dst: PByte;
  bpl: LongWord;
  rShift, bShift, gShift, aShift: Integer;
  i, j: Integer;
begin
  exist := False;
  surface := nil;
  if bmp = nil then Exit;
  exist := True;
  width := bmp.Width;
  height := bmp.Height;
  GetMem(bits, width * height * 4);
  bmp.BeginUpdate(False);
  raw := bmp.RawImage;
  srcLine := raw.Data;
  bpl := raw.Description.BytesPerLine;
  dstLine := PByte(bits);
  rShift := raw.Description.RedShift div 8;
  bShift := raw.Description.BlueShift div 8;
  gShift := raw.Description.GreenShift div 8;
  aShift := raw.Description.AlphaShift div 8;
  if raw.Description.ByteOrder = riboMSBFirst then
  begin
    rShift := (24 - raw.Description.RedShift) div 8;
    bShift := (24 - raw.Description.BlueShift) div 8;
    gShift := (24 - raw.Description.GreenShift) div 8;
    aShift := (24 - raw.Description.AlphaShift) div 8;
  end;
  case raw.Description.BitsPerPixel of
    24:
      for j := 0 to height - 1 do
      begin
        src := srcLine;
        dst := dstLine;
        for i := 0 to width - 1 do
        begin
          dst[3] := $FF;
          dst[0] := src[bShift];
          dst[1] := src[gShift];
          dst[2] := src[rShift];
          Inc(src, 3);
          Inc(dst, 4);
        end;
        Inc(srcLine, bpl);
        Inc(dstLine, 4 * width);
      end;
    32:
      for j := 0 to height - 1 do
      begin
        src := srcLine;
        dst := dstLine;
        for i := 0 to width - 1 do
        begin
          if raw.Description.AlphaPrec <> 0 then
            dst[3] := src[aShift]
          else
            dst[3] := $FF;
          dst[0] := src[bShift];
          dst[1] := src[gShift];
          dst[2] := src[rShift];
          Inc(src, 4);
          Inc(dst, 4);
        end;
        Inc(srcLine, bpl);
        Inc(dstLine, 4 * width);
      end;
  end;
  bmp.EndUpdate(False);
  if transp then RemoveBackground;
  if transp and smooth then SmoothEdges;
end;

procedure CBitmap32.RemoveBackground;
var
  col: LongWord;
  i: Integer;
begin
  if not exist then Exit;
  if (height = 0) or (width = 0) then Exit;
  col := bits^[(height - 1) * width] and $FFFFFF;
  for i := 0 to width * height - 1 do
    if (bits^[i] and $FFFFFF) = col then
      bits^[i] := bits^[i] and $FFFFFF;
  ImproveBoundary;
end;

procedure CBitmap32.SmoothEdges;
var
  i, j, k, l: Integer;
begin
  if not exist then Exit;
  if (height = 0) or (width = 0) then Exit;
  for j := 0 to height - 1 do
    for i := 0 to width - 1 do
      if (bits^[j * width + i] and $FF000000) = 0 then
        for l := Max(0, j - 1) to Min(height - 1, j + 1) do
          for k := Max(0, i - 1) to Min(width - 1, i + 1) do
            if bits^[l * width + k] >= $20000000 then
              bits^[l * width + k] := bits^[l * width + k] - $20000000;
end;

procedure CBitmap32.ImproveBoundary;
var
  i, j: Integer;
begin
  if not exist then Exit;
  if (height = 0) or (width = 0) then Exit;
  for j := 0 to height - 1 do
    for i := 0 to width - 1 do
      if (bits^[j * width + i] and $FF000000) = 0 then
      begin
        if (i > 0) and ((bits^[j * width + i - 1] and $FF000000) <> 0) then
          bits^[j * width + i] := bits^[j * width + i - 1] and $FFFFFF
        else if (i < width - 1) and ((bits^[j * width + i + 1] and $FF000000) <> 0) then
          bits^[j * width + i] := bits^[j * width + i + 1] and $FFFFFF
        else if (j > 0) and ((bits^[(j - 1) * width + i] and $FF000000) <> 0) then
          bits^[j * width + i] := bits^[(j - 1) * width + i] and $FFFFFF
        else if (j < height - 1) and ((bits^[(j + 1) * width + i] and $FF000000) <> 0) then
          bits^[j * width + i] := bits^[(j + 1) * width + i] and $FFFFFF;
      end;
end;

procedure CBitmap32.SetAlphaFromBitmap(bmp: CBitmap32);
var
  w, h, i, j: Integer;
  c, a, curA: LongWord;
begin
  if not exist then Exit;
  if bmp = nil then Exit;
  w := Min(width, bmp.width);
  h := Min(height, bmp.height);
  for j := 0 to h - 1 do
    for i := 0 to w - 1 do
    begin
      c := bmp.bits^[j * bmp.width + i];
      a := ((c and $FF) + ((c shr 8) and $FF) + ((c shr 16) and $FF)) div 3;
      curA := bits^[j * width + i] and $FF000000;
      if curA >= (a shl 24) then
        curA := a shl 24;
      bits^[j * width + i] := curA + (bits^[j * width + i] and $FFFFFF);
    end;
end;

procedure CBitmap32.Stretch(w, h: Integer);
var
  newbits: PDWordArray;
  i, j, si, sj: Integer;
begin
  if not exist then Exit;
  newbits := nil;
  if (width = w) and (height = h) then Exit;
  GetMem(newbits, w * h * 4);
  for j := 0 to h - 1 do
    for i := 0 to w - 1 do
    begin
      si := Floor((i * width) / w);
      sj := Floor((j * height) / h);
      if (si < width) and (sj < height) then
        newbits^[j * w + i] := bits^[sj * width + si];
    end;
  FreeMem(bits);
  bits := newbits;
  width := w;
  height := h;
end;

function CBitmap32.BoundingBox: TRect;
var
  i, j: Integer;
begin
  Result := Rect(0, 0, 0, 0);
  if not exist then Exit;
  if (height = 0) or (width = 0) then Exit;
  Result := Rect(width - 1, height - 1, 0, 0);
  for j := 0 to height - 1 do
    for i := 0 to width - 1 do
      if (bits^[j * width + i] and $FF000000) <> 0 then
      begin
        if i < Result.Left then Result.Left := i;
        if i > Result.Right then Result.Right := i;
        if j < Result.Top then Result.Top := j;
        if j > Result.Bottom then Result.Bottom := j;
      end;
end;

function CBitmap32.CreateBitmap24: TBitmap;
var
  raw: TRawImage;
  bpl: LongWord;
  dstLine, srcLine, dst, src: PByte;
  i, j: Integer;
begin
  Result := nil;
  if not exist then Exit;
  Result := TBitmap.Create;
  Result.PixelFormat := pf32bit;
  Result.Width := width;
  Result.Height := height;
  Result.BeginUpdate(False);
  raw := Result.RawImage;
  bpl := raw.Description.BytesPerLine;
  dstLine := raw.Data;
  srcLine := PByte(bits);
  for j := 0 to height - 1 do
  begin
    dst := dstLine;
    src := srcLine;
    for i := 0 to width - 1 do
    begin
      {$IFDEF DARWIN}
      dst[0] := src[3];
      dst[1] := src[0];
      dst[2] := src[1];
      dst[3] := src[2];
      {$ELSE}
      dst[0] := src[0];
      dst[1] := src[1];
      dst[2] := src[2];
      dst[3] := src[3];
      {$ENDIF}
      Inc(dst, 4);
      Inc(src, 4);
    end;
    Inc(dstLine, bpl);
    Inc(srcLine, 4 * width);
  end;
  Result.EndUpdate(False);
end;

destructor CBitmap32.Destroy;
begin
  if exist then
  begin
    FreeMem(bits);
    if surface <> nil then
      SDL_FreeSurface(surface);
  end;
  inherited Destroy;
end;

end.
