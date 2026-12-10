unit Graphics_Bitmap32;

{$mode delphi}
{$pointermath on}

interface

uses
  SysUtils, Classes, Types, Math, Graphics, GraphType, IntfGraphics, FPimage, sdl,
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
    constructor Create;
    constructor CreateFromStream(str: CStream);
    constructor CreateDuplicate(bmp: CBitmap32);
    constructor CreateDuplicatePart(bmp: CBitmap32; x, y, w, h: Integer);
    constructor CreateColor(w, h: Integer; col: TColor);
    constructor CreateGradient(w, h: Integer; col1, col2: TColor; kind: Integer);
    constructor CreateFromImageFile(fname: string; removeback, smooth: Boolean);
    constructor CreateFromGraphics(gr: TGraphic; transp, smooth, alpha: Boolean);
    constructor CreateFromBitmap(bmp: TBitmap; transp, smooth: Boolean);
    constructor CreateFromBitmap24(bmp: TBitmap; transp, smooth: Boolean);
    constructor CreateFromGIF(gif: TGifImage; transp, smooth: Boolean);
    constructor CreateFromBitmap32(bmp: TBitmap; transp, smooth: Boolean);
    procedure RemoveBackground;
    procedure SmoothEdges;
    procedure ImproveBoundary;
    procedure SetOpaque;
    procedure SetAlphaFromBitmap(bmp: CBitmap32);
    procedure Stretch(w, h: Integer);
    function BoundingBox(tolerance: Integer = 0): TRect;
    function CreateBitmap24: TBitmap;
    procedure SaveToFile(fname: string);
    destructor Destroy; override;
  end;

  TMask = class
  public
    width: Integer;
    height: Integer;
    mask: array of array of Boolean; // column-major: mask[x][y]
    bbox: TRect;
    constructor Create;
    constructor CreateFromBitmap(bmp: CBitmap32; bbmode, tolerance, shape: Integer; abbox: TRect);
    constructor CreateDuplicate(src: TMask);
    destructor Destroy; override;
    procedure Clear;
    function LoadFromStream(s: CStream): Boolean;
    procedure Merge(bmp: CBitmap32; bbmode, tolerance, shape: Integer; abbox: TRect);
    function GetPixel(x, y: Integer): Boolean; inline;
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

constructor CBitmap32.Create;
begin
  inherited Create;
  exist := False;
  width := 0;
  height := 0;
  bits := nil;
  surface := nil;
end;

constructor CBitmap32.CreateFromStream(str: CStream);
var
  ms: TMemoryStream;
  ver: Integer;
begin
  inherited Create;
  exist := False;
  width := 0;
  height := 0;
  bits := nil;
  surface := nil;
  ver := str.ReadInteger;
  if ver = 800 then
  begin
    width := str.ReadInteger;
    height := str.ReadInteger;
    if (width > 0) and (height > 0) then
    begin
      exist := True;
      GetMem(bits, width * height * 4);
      ms := str.ReadStream;
      try
        if ms.Size >= width * height * 4 then
          ms.ReadBuffer(bits^, width * height * 4)
        else
        begin
          FillChar(bits^, width * height * 4, 0);
          if ms.Size > 0 then
            ms.ReadBuffer(bits^, ms.Size);
        end;
      finally
        ms.Free;
      end;
    end;
  end;
end;

constructor CBitmap32.CreateDuplicate(bmp: CBitmap32);
var
  i, j: Integer;
begin
  inherited Create;
  exist := (bmp <> nil) and bmp.exist;
  surface := nil;
  bits := nil;
  if exist then
  begin
    width := bmp.width;
    height := bmp.height;
    GetMem(bits, width * height * 4);
    for j := 0 to height - 1 do
      for i := 0 to width - 1 do
        bits^[j * width + i] := bmp.bits^[j * width + i];
  end
  else
  begin
    width := 0;
    height := 0;
  end;
end;

constructor CBitmap32.CreateDuplicatePart(bmp: CBitmap32; x, y, w, h: Integer);
var
  i, j: Integer;
begin
  inherited Create;
  exist := (bmp <> nil) and bmp.exist and (w > 0) and (h > 0) and
           (x >= 0) and (y >= 0) and (x + w <= bmp.width) and (y + h <= bmp.height);
  surface := nil;
  bits := nil;
  if exist then
  begin
    width := w;
    height := h;
    GetMem(bits, width * height * 4);
    for j := 0 to height - 1 do
      for i := 0 to width - 1 do
        bits^[j * width + i] := bmp.bits^[(j + y) * bmp.width + (i + x)];
  end
  else
  begin
    width := 0;
    height := 0;
  end;
end;

constructor CBitmap32.CreateColor(w, h: Integer; col: TColor);
var
  c: LongWord;
  i: Integer;
begin
  inherited Create;
  exist := False;
  surface := nil;
  bits := nil;
  width := w;
  height := h;
  if (w <= 0) or (h <= 0) then Exit;
  exist := True;
  GetMem(bits, width * height * 4);
  c := $FF000000 +
       ((LongWord(col) and $FF) shl 16) +
       (LongWord(col) and $FF00) +
       ((LongWord(col) and $FF0000) shr 16);
  for i := 0 to width * height - 1 do
    bits^[i] := c;
end;

constructor CBitmap32.CreateGradient(w, h: Integer; col1, col2: TColor; kind: Integer);
var
  i, j: Integer;
  val: Real;
  mc: TColor;
  c: LongWord;
begin
  inherited Create;
  exist := False;
  surface := nil;
  bits := nil;
  width := w;
  height := h;
  if (w <= 0) or (h <= 0) then Exit;
  exist := True;
  GetMem(bits, width * height * 4);
  for j := 0 to height - 1 do
  begin
    for i := 0 to width - 1 do
    begin
      val := 0.0;
      case kind of
        0: if width > 1 then val := i / (width - 1);
        1: if height > 1 then val := j / (height - 1);
        2:
          if (width > 1) and (height > 1) then
            val := Max(Abs((2.0 * i) / (width - 1) - 1.0), Abs((2.0 * j) / (height - 1) - 1.0));
        3:
          if (width > 1) and (height > 1) then
            val := Min(1.0, Sqrt(Sqr((2.0 * i) / (width - 1) - 1.0) + Sqr((2.0 * j) / (height - 1) - 1.0)));
        4: if width > 1 then val := Abs((2.0 * i) / (width - 1) - 1.0);
        5: if height > 1 then val := Abs((2.0 * j) / (height - 1) - 1.0);
      end;
      mc := Color_Merge(col1, col2, val);
      c := $FF000000 +
           ((LongWord(mc) and $FF) shl 16) +
           (LongWord(mc) and $FF00) +
           ((LongWord(mc) and $FF0000) shr 16);
      bits^[j * width + i] := c;
    end;
  end;
end;

constructor CBitmap32.CreateFromImageFile(fname: string; removeback, smooth: Boolean);
var
  pic: TPicture;
  intf: TLazIntfImage;
  c: TFPColor;
  i, j: Integer;
  hasAlpha: Boolean;
begin
  inherited Create;
  exist := False;
  width := 0;
  height := 0;
  bits := nil;
  surface := nil;
  if not FileExists(fname) then Exit;

  pic := TPicture.Create;
  try
    try
      pic.LoadFromFile(fname);
    except
      Exit;
    end;
    if (pic.Width <= 0) or (pic.Height <= 0) then Exit;
    width := pic.Width;
    height := pic.Height;
    exist := True;
    GetMem(bits, width * height * 4);

    if pic.Graphic is TRasterImage then
    begin
      intf := TRasterImage(pic.Graphic).CreateIntfImage;
      try
        hasAlpha := intf.DataDescription.AlphaPrec > 0;
        for j := 0 to height - 1 do
        begin
          for i := 0 to width - 1 do
          begin
            c := intf.Colors[i, j];
            if hasAlpha then
              bits^[j * width + i] :=
                (LongWord(c.alpha shr 8) shl 24) or
                (LongWord(c.red shr 8) shl 16) or
                (LongWord(c.green shr 8) shl 8) or
                LongWord(c.blue shr 8)
            else
              bits^[j * width + i] :=
                $FF000000 or
                (LongWord(c.red shr 8) shl 16) or
                (LongWord(c.green shr 8) shl 8) or
                LongWord(c.blue shr 8);
          end;
        end;
      finally
        intf.Free;
      end;
    end
    else
    begin
      CreateFromBitmap32(pic.Bitmap, False, False);
    end;
  finally
    pic.Free;
  end;

  if exist then
  begin
    if removeback then RemoveBackground;
    if smooth then SmoothEdges;
    if removeback then ImproveBoundary;
  end;
end;

constructor CBitmap32.CreateFromGraphics(gr: TGraphic; transp, smooth, alpha: Boolean);
var
  bmp: TBitmap;
begin
  inherited Create;
  exist := False;
  width := 0;
  height := 0;
  bits := nil;
  surface := nil;
  if gr = nil then Exit;
  bmp := TBitmap.Create;
  if alpha then
    bmp.PixelFormat := pf32bit
  else
    bmp.PixelFormat := pf24bit;
  bmp.Width := gr.Width;
  bmp.Height := gr.Height;
  if transp and (not alpha) then
  begin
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
  bits := nil;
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
  bits := nil;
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
  if smooth then SmoothEdges;
  if transp then ImproveBoundary;
end;

constructor CBitmap32.CreateFromGIF(gif: TGifImage; transp, smooth: Boolean);
var
  i, j: Integer;
  dstLine, dst: PByte;
  c: TFColorA;
begin
  exist := False;
  surface := nil;
  bits := nil;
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
  if smooth then SmoothEdges;
  if transp then ImproveBoundary;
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
  bits := nil;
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
  if smooth then SmoothEdges;
  if transp then ImproveBoundary;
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

procedure CBitmap32.SetOpaque;
var
  i: Integer;
begin
  if not exist then Exit;
  for i := 0 to width * height - 1 do
    bits^[i] := bits^[i] or $FF000000;
end;

procedure CBitmap32.SetAlphaFromBitmap(bmp: CBitmap32);
var
  w, h, i, j: Integer;
  c, a: LongWord;
begin
  if not exist then Exit;
  if (bmp = nil) or (not bmp.exist) then Exit;
  w := Min(width, bmp.width);
  h := Min(height, bmp.height);
  for j := 0 to h - 1 do
    for i := 0 to w - 1 do
    begin
      c := bmp.bits^[j * bmp.width + i];
      a := ((c and $FF) + ((c shr 8) and $FF) + ((c shr 16) and $FF)) div 3;
      bits^[j * width + i] := (a shl 24) or (bits^[j * width + i] and $FFFFFF);
    end;
end;

procedure CBitmap32.Stretch(w, h: Integer);
var
  newbits: PDWordArray;
  i, j, si, sj: Integer;
begin
  if not exist then Exit;
  if (w <= 0) or (h <= 0) then Exit;
  if (width = w) and (height = h) then Exit;
  GetMem(newbits, w * h * 4);
  for j := 0 to h - 1 do
    for i := 0 to w - 1 do
    begin
      si := Floor((i * width) / w);
      sj := Floor((j * height) / h);
      if (si < width) and (sj < height) then
        newbits^[j * w + i] := bits^[sj * width + si]
      else
        newbits^[j * w + i] := 0;
    end;
  FreeMem(bits);
  bits := newbits;
  width := w;
  height := h;
end;

function CBitmap32.BoundingBox(tolerance: Integer): TRect;
var
  i, j: Integer;
  found: Boolean;
begin
  Result := Rect(0, 0, 0, 0);
  if (not exist) or (height <= 0) or (width <= 0) then Exit;
  Result := Rect(width - 1, height - 1, 0, 0);
  found := False;
  for j := 0 to height - 1 do
    for i := 0 to width - 1 do
      if Integer((bits^[j * width + i] shr 24) and $FF) > tolerance then
      begin
        found := True;
        if i < Result.Left then Result.Left := i;
        if i > Result.Right then Result.Right := i;
        if j < Result.Top then Result.Top := j;
        if j > Result.Bottom then Result.Bottom := j;
      end;
  if not found then
    Result := Rect(0, 0, 0, 0);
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

procedure CBitmap32.SaveToFile(fname: string);
var
  png: TPortableNetworkGraphic;
  bmp: TBitmap;
  intf: TLazIntfImage;
  i, j: Integer;
  c: LongWord;
  fpc: TFPColor;
begin
  if (not exist) or (width <= 0) or (height <= 0) then Exit;
  if CompareText(ExtractFileExt(fname), '.bmp') = 0 then
  begin
    bmp := CreateBitmap24;
    if bmp <> nil then
    try
      bmp.SaveToFile(fname);
    finally
      bmp.Free;
    end;
  end
  else
  begin
    png := TPortableNetworkGraphic.Create;
    try
      png.PixelFormat := pf32bit;
      png.SetSize(width, height);
      intf := png.CreateIntfImage;
      try
        for j := 0 to height - 1 do
          for i := 0 to width - 1 do
          begin
            c := bits^[j * width + i];
            fpc.blue := Word(c and $FF) * 257;
            fpc.green := Word((c shr 8) and $FF) * 257;
            fpc.red := Word((c shr 16) and $FF) * 257;
            fpc.alpha := Word((c shr 24) and $FF) * 257;
            intf.Colors[i, j] := fpc;
          end;
        png.LoadFromIntfImage(intf);
      finally
        intf.Free;
      end;
      png.SaveToFile(fname);
    finally
      png.Free;
    end;
  end;
end;

destructor CBitmap32.Destroy;
begin
  if exist then
  begin
    if bits <> nil then
      FreeMem(bits);
    if surface <> nil then
      SDL_FreeSurface(surface);
  end;
  inherited Destroy;
end;

{ TMask }

constructor TMask.Create;
begin
  inherited Create;
  width := 0;
  height := 0;
  bbox := Rect(0, 0, 0, 0);
  SetLength(mask, 0);
end;

constructor TMask.CreateFromBitmap(bmp: CBitmap32; bbmode, tolerance, shape: Integer; abbox: TRect);
var
  x, y: Integer;
begin
  Create;
  if (bmp = nil) or (not bmp.exist) or (bmp.width <= 0) or (bmp.height <= 0) then
    Exit;
  width := bmp.width;
  height := bmp.height;
  SetLength(mask, width);
  for x := 0 to width - 1 do
  begin
    SetLength(mask[x], height);
    for y := 0 to height - 1 do
      mask[x][y] := False;
  end;
  bbox := Rect(width - 1, height - 1, 0, 0);
  Merge(bmp, bbmode, tolerance, shape, abbox);
end;

constructor TMask.CreateDuplicate(src: TMask);
var
  x, y: Integer;
begin
  Create;
  if src = nil then Exit;
  width := src.width;
  height := src.height;
  bbox := src.bbox;
  SetLength(mask, width);
  for x := 0 to width - 1 do
  begin
    SetLength(mask[x], height);
    for y := 0 to height - 1 do
      mask[x][y] := src.mask[x][y];
  end;
end;

destructor TMask.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure TMask.Clear;
var
  x: Integer;
begin
  for x := 0 to Length(mask) - 1 do
    SetLength(mask[x], 0);
  SetLength(mask, 0);
  width := 0;
  height := 0;
  bbox := Rect(0, 0, 0, 0);
end;

function TMask.LoadFromStream(s: CStream): Boolean;
var
  x, y: Integer;
begin
  Result := False;
  Clear;
  if s.ReadInteger = 800 then
  begin
    width := s.ReadInteger;
    height := s.ReadInteger;
    bbox.Left := s.ReadInteger;
    bbox.Right := s.ReadInteger;
    bbox.Bottom := s.ReadInteger;
    bbox.Top := s.ReadInteger;
    if (width > 0) and (height > 0) then
    begin
      SetLength(mask, width);
      for x := 0 to width - 1 do
        SetLength(mask[x], height);
      for y := 0 to height - 1 do
        for x := 0 to width - 1 do
          mask[x][y] := s.ReadBoolean;
    end;
    Result := True;
  end;
end;

procedure TMask.Merge(bmp: CBitmap32; bbmode, tolerance, shape: Integer; abbox: TRect);
var
  r: TRect;
  x, y, l, t, ri, b: Integer;
  mx, my, rx, ry, dx, dy: Real;
  val: Boolean;
begin
  if (bmp = nil) or (not bmp.exist) or (width <= 0) or (height <= 0) then
    Exit;

  if bbmode = 0 then
    r := bmp.BoundingBox(tolerance)
  else if bbmode = 1 then
    r := Rect(0, 0, width - 1, height - 1)
  else
  begin
    r.Left := Max(0, Min(width - 1, abbox.Left));
    r.Right := Max(0, Min(width - 1, abbox.Right));
    r.Top := Max(0, Min(height - 1, abbox.Top));
    r.Bottom := Max(0, Min(height - 1, abbox.Bottom));
  end;

  if r.Left < bbox.Left then bbox.Left := r.Left;
  if r.Right > bbox.Right then bbox.Right := r.Right;
  if r.Top < bbox.Top then bbox.Top := r.Top;
  if r.Bottom > bbox.Bottom then bbox.Bottom := r.Bottom;

  l := Max(0, r.Left);
  ri := Min(width - 1, r.Right);
  t := Max(0, r.Top);
  b := Min(height - 1, r.Bottom);

  mx := (l + ri) / 2.0;
  rx := mx - l + 0.5;
  my := (t + b) / 2.0;
  ry := my - t + 0.5;

  for y := t to b do
  begin
    for x := l to ri do
    begin
      val := False;
      case shape of
        0: // Precise
          if (x < bmp.width) and (y < bmp.height) then
            val := Integer((bmp.bits^[y * bmp.width + x] shr 24) and $FF) > tolerance;
        1: // Rectangle
          val := True;
        2: // Disk / Ellipse
          if (rx > 0.0) and (ry > 0.0) then
          begin
            dx := (x - mx) / rx;
            dy := (y - my) / ry;
            val := (dx * dx + dy * dy) < 1.0;
          end;
        3: // Diamond
          if (rx > 0.0) and (ry > 0.0) then
          begin
            dx := Abs((x - mx) / rx);
            dy := Abs((y - my) / ry);
            val := (dx + dy) < 1.0;
          end;
      else
        val := True;
      end;
      if val then
        mask[x][y] := True;
    end;
  end;
end;

function TMask.GetPixel(x, y: Integer): Boolean;
begin
  Result := (x >= 0) and (x < width) and (y >= 0) and (y < height) and mask[x][y];
end;

end.
