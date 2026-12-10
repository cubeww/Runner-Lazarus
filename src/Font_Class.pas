unit Font_Class;

{$mode delphi}
{$pointermath on}

interface

uses
  Windows, SysUtils, Classes, Graphics, Support_Stream;

type
  CFont = class
  public
    s_name: string;
    s_size: Integer;
    s_bold: Boolean;
    s_italic: Boolean;
    s_charset: Integer;
    s_antialias: Integer;
    s_first: Integer;
    s_last: Integer;
    s_spr: Integer;
    d_x: array[0..255] of Integer;
    d_y: array[0..255] of Integer;
    d_w: array[0..255] of Integer;
    d_h: array[0..255] of Integer;
    d_shift: array[0..255] of Integer;
    d_offset: array[0..255] of Integer;
    s_bw: Integer;
    s_bh: Integer;
    s_bytes: array of Byte;
    s_tex: Integer;
    s_maxheight: Integer;

    procedure CreateIt;
    function GetFont: TFont;
    function GetShift(ch: Char): Integer;
    function ConvertToAnsi(const str: string): AnsiString;
    function IsSpriteFont: Boolean;
    constructor Create;
    constructor CreateFont(aname: string; asize: Integer; abold, aitalic: Boolean; afirst, alast: Integer);
    constructor CreateFromSprite(spr, afirst: Integer; prop: Boolean; sep: Integer);
    procedure Clear;
    function LoadFromStream(str: CStream): Boolean;
    destructor Destroy; override;
    procedure InitTexture;
    procedure FreeTexture;
    procedure Draw_String(x, y: Real; str: string; col: TColor; alpha: Real);
    procedure Draw_String_Transformed(x, y: Real; str: string; xscale, yscale, angle: Real; col: TColor; alpha: Real);
    procedure Draw_String_Color(x, y: Real; str: string; c1, c2, c3, c4: TColor; alpha: Real);
    procedure Draw_String_Transformed_Color(x, y: Real; str: string; xscale, yscale, angle: Real; c1, c2, c3, c4: TColor; alpha: Real);
    function TextWidth(str: string): Integer;
    function TextHeight(str: string): Integer;

    property name: string read s_name write s_name;
    property size: Integer read s_size write s_size;
    property bold: Boolean read s_bold write s_bold;
    property italic: Boolean read s_italic write s_italic;
    property first: Integer read s_first write s_first;
    property last: Integer read s_last write s_last;
    property spr: Integer read s_spr write s_spr;
    property bw: Integer read s_bw;
    property bh: Integer read s_bh;
    property tex: Integer read s_tex;
  end;

implementation

uses
  Types, Math,
  Graphics_Bitmap32, Graphics_Texture, Graphics_Direct3D,
  Sprite_Class, Sprite_Main, Support_Color;

const
  GGO_GRAY8_BITMAP_VAL = 6;

procedure CFont.CreateIt;
var
  bmp: TBitmap;
  f: TFont;
  hdc: Windows.HDC;
  tm: TTextMetricW;
  mat2: TMat2;
  gm: TGlyphMetrics;
  order: array of Integer;
  orderCount, i, j, k, ch, tmp: Integer;
  bufSize, needed: DWORD;
  spaceIncX, xOff: LongInt;
  pvBuffer: PByte;
  testW, testH, bestW, bestH: Integer;
  xx, yy, rowH: Integer;
  shrinkW: Boolean;
  srcPitch, dstY, dstX, val: Integer;
  pSrcRow, pDstRow: PByte;
begin
  bmp := TBitmap.Create;
  try
    bmp.PixelFormat := pf24bit;
    f := GetFont;
    try
      bmp.Canvas.Font.Assign(f);
    finally
      f.Free;
    end;
    hdc := bmp.Canvas.Handle;
    FillChar(tm, SizeOf(tm), 0);
    if not GetTextMetricsW(hdc, @tm) then
      Exit;

    FillChar(mat2, SizeOf(mat2), 0);
    mat2.eM11.value := 1;
    mat2.eM22.value := 1;

    bufSize := $100000;
    spaceIncX := 99999;
    s_maxheight := -1;

    for ch := s_first to s_last do
    begin
      FillChar(gm, SizeOf(gm), 0);
      needed := GetGlyphOutlineW(hdc, UINT(ch), GGO_GRAY8_BITMAP_VAL, @gm, 0, nil, @mat2);
      if (needed <> GDI_ERROR) and (needed > bufSize) then
        bufSize := needed;
      if ch = 32 then
      begin
        if gm.gmCellIncX <> 0 then
          spaceIncX := gm.gmCellIncX
        else if tm.tmMaxCharWidth <= tm.tmAveCharWidth then
          spaceIncX := tm.tmMaxCharWidth
        else
          spaceIncX := tm.tmAveCharWidth;
      end;
      d_w[ch] := Integer(gm.gmBlackBoxX);
      d_h[ch] := Integer(gm.gmBlackBoxY) + tm.tmAscent - gm.gmptGlyphOrigin.y;
      if d_h[ch] < 0 then d_h[ch] := 0;
      if gm.gmptGlyphOrigin.x >= 0 then
        xOff := 0
      else
        xOff := gm.gmptGlyphOrigin.x;
      d_shift[ch] := gm.gmCellIncX - xOff;
      d_offset[ch] := gm.gmptGlyphOrigin.x;
      d_x[ch] := 0;
      d_y[ch] := 0;
      if d_h[ch] > s_maxheight then
        s_maxheight := d_h[ch];
      if (needed = 0) or (needed = GDI_ERROR) then
      begin
        d_shift[ch] := 0;
        d_offset[ch] := 0;
        d_w[ch] := 0;
        d_h[ch] := 0;
      end;
    end;

    if d_h[32] = 0 then
      d_h[32] := tm.tmHeight;
    if d_w[32] = 0 then
    begin
      if (spaceIncX = 0) or (spaceIncX = 99999) then
      begin
        FillChar(gm, SizeOf(gm), 0);
        GetGlyphOutlineW(hdc, 32, GGO_GRAY8_BITMAP_VAL, @gm, 0, nil, @mat2);
        if gm.gmCellIncX <> 0 then
          spaceIncX := gm.gmCellIncX
        else if tm.tmMaxCharWidth <= tm.tmAveCharWidth then
          spaceIncX := tm.tmMaxCharWidth
        else
          spaceIncX := tm.tmAveCharWidth;
      end;
      d_w[32] := spaceIncX;
      d_shift[32] := spaceIncX;
    end;
    if s_maxheight <= 0 then
      s_maxheight := tm.tmHeight;

    { Sort characters by glyph area descending (matches gm81.exe sub_57DEDC / sub_57DEA4) }
    SetLength(order, s_last - s_first + 1);
    orderCount := 0;
    for ch := s_first to s_last do
    begin
      order[orderCount] := ch;
      Inc(orderCount);
    end;
    for i := 0 to orderCount - 2 do
      for j := i + 1 to orderCount - 1 do
        if (d_w[order[j]] * d_h[order[j]]) > (d_w[order[i]] * d_h[order[i]]) then
        begin
          tmp := order[i];
          order[i] := order[j];
          order[j] := tmp;
        end;

    { Compute tightest power-of-two atlas dimensions (matches gm81.exe sub_57DA44) }
    testW := 2048;
    testH := 2048;
    bestW := 2048;
    bestH := 2048;
    shrinkW := False;
    while (testW >= 16) and (testH >= 16) do
    begin
      xx := 0;
      yy := 0;
      rowH := 0;
      for i := 0 to orderCount - 1 do
      begin
        ch := order[i];
        if xx + d_w[ch] >= testW then
        begin
          xx := 0;
          yy := yy + rowH + 2;
          rowH := 0;
        end;
        if d_h[ch] > rowH then
          rowH := d_h[ch];
        xx := xx + d_w[ch] + 2;
      end;
      if yy + rowH > testH then
        Break;
      bestW := testW;
      bestH := testH;
      if shrinkW then
      begin
        testW := testW shr 1;
        shrinkW := False;
      end
      else
      begin
        testH := testH shr 1;
        shrinkW := True;
      end;
    end;

    s_bw := bestW;
    s_bh := bestH;
    SetLength(s_bytes, s_bw * s_bh);
    if s_bw * s_bh > 0 then
      FillChar(s_bytes[0], s_bw * s_bh, 0);

    GetMem(pvBuffer, bufSize);
    try
      xx := 0;
      yy := 0;
      rowH := 0;
      for i := 0 to orderCount - 1 do
      begin
        ch := order[i];
        if xx + d_w[ch] >= s_bw then
        begin
          xx := 0;
          yy := yy + rowH + 2;
          rowH := 0;
        end;
        FillChar(pvBuffer^, bufSize, 0);
        FillChar(gm, SizeOf(gm), 0);
        needed := GetGlyphOutlineW(hdc, UINT(ch), GGO_GRAY8_BITMAP_VAL, @gm, bufSize, pvBuffer, @mat2);
        if d_h[ch] > rowH then
          rowH := d_h[ch];
        d_x[ch] := xx;
        d_y[ch] := yy;
        if (ch <> 32) and (needed <> 0) and (needed <> GDI_ERROR) then
        begin
          srcPitch := (Integer(gm.gmBlackBoxX) + 3) and (not 3);
          for j := 0 to Integer(gm.gmBlackBoxY) - 1 do
          begin
            dstY := yy + tm.tmAscent - gm.gmptGlyphOrigin.y + j;
            if (dstY >= 0) and (dstY < s_bh) then
            begin
              pSrcRow := pvBuffer + j * srcPitch;
              pDstRow := @s_bytes[dstY * s_bw];
              for k := 0 to Integer(gm.gmBlackBoxX) - 1 do
              begin
                dstX := xx + k;
                if (dstX >= 0) and (dstX < s_bw) then
                begin
                  val := Integer(pSrcRow[k]) * 4;
                  if val > 255 then val := 255;
                  pDstRow[dstX] := Byte(val);
                end;
              end;
            end;
          end;
        end;
        xx := xx + d_w[ch] + 2;
      end;
    finally
      FreeMem(pvBuffer);
    end;
  finally
    bmp.Free;
  end;
end;

function CFont.GetFont: TFont;
begin
  Result := TFont.Create;
  Result.Name := s_name;
  Result.Size := s_size;
  Result.CharSet := TFontCharSet(s_charset);
  Result.Style := [];
  if s_bold then
    Result.Style := Result.Style + [fsBold];
  if s_italic then
    Result.Style := Result.Style + [fsItalic];
end;

function CFont.GetShift(ch: Char): Integer;
begin
  if (Ord(ch) >= s_first) and (Ord(ch) <= s_last) then
    Result := d_shift[Ord(ch)]
  else if (32 >= s_first) and (32 <= s_last) then
    Result := d_shift[32]
  else
    Result := d_shift[s_first];
end;

function CFont.ConvertToAnsi(const str: string): AnsiString;
var
  ws: UnicodeString;
  cp, needed: Integer;
begin
  if str = '' then
  begin
    Result := '';
    Exit;
  end;
  case s_charset of
    0: cp := 1252;
    128: cp := 932;
    129: cp := 949;
    130: cp := 1361;
    134: cp := 936;
    136: cp := 950;
    161: cp := 1253;
    162: cp := 1254;
    163: cp := 1258;
    177: cp := 1255;
    178: cp := 1256;
    186: cp := 1257;
    204: cp := 1251;
    222: cp := 874;
    238: cp := 1250;
  else
    cp := GetACP;
  end;
  ws := UTF8Decode(str);
  if ws = '' then
  begin
    Result := AnsiString(str);
    Exit;
  end;
  needed := WideCharToMultiByte(cp, 0, PWideChar(ws), Length(ws), nil, 0, nil, nil);
  if needed <= 0 then
  begin
    Result := AnsiString(str);
    Exit;
  end;
  SetLength(Result, needed);
  WideCharToMultiByte(cp, 0, PWideChar(ws), Length(ws), PAnsiChar(Result), needed, nil, nil);
end;

function CFont.IsSpriteFont: Boolean;
begin
  Result := s_spr >= 0;
end;

constructor CFont.Create;
begin
  inherited Create;
  s_tex := -1;
  Clear;
end;

constructor CFont.CreateFont(aname: string; asize: Integer; abold, aitalic: Boolean; afirst, alast: Integer);
begin
  inherited Create;
  s_tex := -1;
  Clear;
  s_name := aname;
  s_size := asize;
  s_bold := abold;
  s_italic := aitalic;
  s_first := Max(0, afirst);
  s_last := Min(255, alast);
  CreateIt;
  InitTexture;
end;

constructor CFont.CreateFromSprite(spr, afirst: Integer; prop: Boolean; sep: Integer);
var
  s: CSprite;
  i: Integer;
  r: TRect;
begin
  inherited Create;
  s_tex := -1;
  Clear;
  if Sprite_Exists(spr) then
  begin
    s := Sprite_Data(spr);
    s_spr := spr;
    s_antialias := 0;
    s_first := Max(0, Min(255, afirst));
    s_last := Min(255, s_first + s.i_numb - 1);
    s_maxheight := s.i_h;
    for i := s_first to s_last do
    begin
      if prop then
        r := s.GetBoundingBoxImg(i - s_first)
      else
        r := Rect(0, 0, s.i_w, s.i_h);
      d_h[i] := s.i_h;
      d_shift[i] := r.Right - r.Left + sep;
      d_offset[i] := -r.Left;
    end;
  end;
end;

procedure CFont.Clear;
begin
  s_name := '';
  s_size := 12;
  s_bold := False;
  s_italic := False;
  s_charset := 1;
  s_antialias := 3;
  s_first := 32;
  s_last := 128;
  s_spr := -1;
  s_maxheight := 0;
  SetLength(s_bytes, 0);
  FreeTexture;
  s_tex := -1;
end;

function CFont.LoadFromStream(str: CStream): Boolean;
var
  ver, raw, cs, aa, i: Integer;
  ms: TMemoryStream;
begin
  Result := False;
  Clear;
  ver := str.ReadInteger;
  if ver = 800 then
  begin
    s_name := str.ReadString;
    s_size := str.ReadInteger;
    s_bold := str.ReadBoolean;
    s_italic := str.ReadBoolean;
    s_charset := 1;
    s_antialias := 3;
    raw := str.ReadInteger;
    s_first := raw and $FFFF;
    cs := (raw shr 16) and $FF;
    if cs <> 0 then
      s_charset := cs;
    aa := (raw shr 24) and $FF;
    if aa <> 0 then
      s_antialias := aa - 1;
    s_last := str.ReadInteger;
    s_maxheight := -1;
    for i := 0 to 255 do
    begin
      d_x[i] := str.ReadInteger;
      d_y[i] := str.ReadInteger;
      d_w[i] := str.ReadInteger;
      d_h[i] := str.ReadInteger;
      if d_h[i] > s_maxheight then
        s_maxheight := d_h[i];
      d_shift[i] := str.ReadInteger;
      d_offset[i] := str.ReadInteger;
    end;
    s_bw := str.ReadInteger;
    s_bh := str.ReadInteger;
    ms := str.ReadStream;
    try
      SetLength(s_bytes, s_bw * s_bh);
      if s_bw * s_bh > 0 then
        ms.ReadBuffer(s_bytes[0], s_bw * s_bh);
    finally
      ms.Free;
    end;
    Result := True;
  end;
end;

destructor CFont.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure CFont.InitTexture;
begin
  FreeTexture;
  if (s_spr < 0) and (s_name <> '') then
    s_tex := GR_Texture_Create_Bytes(s_bw, s_bh, s_bytes);
end;

procedure CFont.FreeTexture;
begin
  if s_tex >= 0 then
    GR_Texture_Free(s_tex);
  s_tex := -1;
end;

procedure CFont.Draw_String(x, y: Real; str: string; col: TColor; alpha: Real);
var
  i: Integer;
  s: CSprite;
  astr: AnsiString;

  procedure Draw_Char(ch: Char);
  begin
    if (Ord(ch) >= s_first) and (Ord(ch) <= s_last) then
    begin
      if s_spr < 0 then
      begin
        if s_tex >= 0 then
          GR_Texture_Draw_Part(
            s_tex,
            d_x[Ord(ch)], d_y[Ord(ch)], d_w[Ord(ch)], d_h[Ord(ch)],
            x + d_offset[Ord(ch)], y,
            1.0, 1.0, 0.0, col, alpha);
      end
      else if Sprite_Exists(s_spr) then
      begin
        s := Sprite_Data(s_spr);
        s.Draw(
          Ord(ch) - s_first,
          x + d_offset[Ord(ch)], y,
          1.0, 1.0, 0.0, LongWord(col), alpha);
      end;
    end;
  end;

begin
  astr := ConvertToAnsi(str);
  for i := 1 to Length(astr) do
  begin
    Draw_Char(astr[i]);
    x := x + GetShift(astr[i]);
  end;
end;

procedure CFont.Draw_String_Transformed(x, y: Real; str: string; xscale, yscale, angle: Real; col: TColor; alpha: Real);
var
  i: Integer;
  ss, cc: Real;
  s: CSprite;
  astr: AnsiString;

  procedure Draw_Char(ch: Char);
  begin
    if (Ord(ch) >= s_first) and (Ord(ch) <= s_last) then
    begin
      if s_spr < 0 then
      begin
        if s_tex >= 0 then
          GR_Texture_Draw_Part(
            s_tex,
            d_x[Ord(ch)], d_y[Ord(ch)], d_w[Ord(ch)], d_h[Ord(ch)],
            x + d_offset[Ord(ch)] * cc * xscale,
            y - d_offset[Ord(ch)] * ss * xscale,
            xscale, yscale, angle * Pi / 180.0, col, alpha);
      end
      else if Sprite_Exists(s_spr) then
      begin
        s := Sprite_Data(s_spr);
        s.Draw(
          Ord(ch) - s_first,
          x + d_offset[Ord(ch)] * cc * xscale,
          y - d_offset[Ord(ch)] * ss * xscale,
          xscale, yscale, angle, LongWord(col), alpha);
      end;
    end;
  end;

begin
  astr := ConvertToAnsi(str);
  ss := Sin(angle * Pi / 180.0);
  cc := Cos(angle * Pi / 180.0);
  for i := 1 to Length(astr) do
  begin
    Draw_Char(astr[i]);
    x := x + GetShift(astr[i]) * cc * xscale;
    y := y - GetShift(astr[i]) * ss * xscale;
  end;
end;

procedure CFont.Draw_String_Color(x, y: Real; str: string; c1, c2, c3, c4: TColor; alpha: Real);
var
  i, tw: Integer;
  pos: Real;
  cc1, cc2, cc3, cc4: TColor;
  s: CSprite;
  astr: AnsiString;

  procedure Draw_Char(ch: Char; col1, col2, col3, col4: TColor);
  begin
    if (Ord(ch) >= s_first) and (Ord(ch) <= s_last) then
    begin
      if s_spr < 0 then
      begin
        if s_tex >= 0 then
          GR_Texture_Draw_Part_Color(
            s_tex,
            d_x[Ord(ch)], d_y[Ord(ch)], d_w[Ord(ch)], d_h[Ord(ch)],
            x + d_offset[Ord(ch)], y,
            1.0, 1.0, 0.0, col1, col2, col3, col4, alpha);
      end
      else if Sprite_Exists(s_spr) then
      begin
        s := Sprite_Data(s_spr);
        s.DrawGeneral(
          Ord(ch) - s_first,
          0.0, 0.0, s.i_w, s.i_h,
          x + d_offset[Ord(ch)], y,
          1.0, 1.0, 0.0, col1, col2, col3, col4, alpha);
      end;
    end;
  end;

begin
  astr := ConvertToAnsi(str);
  tw := TextWidth(str);
  if tw = 0 then tw := 1;
  pos := 0.0;
  for i := 1 to Length(astr) do
  begin
    cc2 := Support_Color.Color_Merge(c1, c2, (pos + GetShift(astr[i])) / tw);
    cc3 := Support_Color.Color_Merge(c4, c3, (pos + GetShift(astr[i])) / tw);
    cc4 := Support_Color.Color_Merge(c4, c3, pos / tw);
    cc1 := Support_Color.Color_Merge(c1, c2, pos / tw);
    Draw_Char(astr[i], cc1, cc2, cc3, cc4);
    x := x + GetShift(astr[i]);
    pos := pos + GetShift(astr[i]);
  end;
end;

procedure CFont.Draw_String_Transformed_Color(x, y: Real; str: string; xscale, yscale, angle: Real; c1, c2, c3, c4: TColor; alpha: Real);
var
  i, tw: Integer;
  pos, ss, cc: Real;
  cc1, cc2, cc3, cc4: TColor;
  s: CSprite;
  astr: AnsiString;

  procedure Draw_Char(ch: Char; col1, col2, col3, col4: TColor);
  begin
    if (Ord(ch) >= s_first) and (Ord(ch) <= s_last) then
    begin
      if s_spr < 0 then
      begin
        if s_tex >= 0 then
          GR_Texture_Draw_Part_Color(
            s_tex,
            d_x[Ord(ch)], d_y[Ord(ch)], d_w[Ord(ch)], d_h[Ord(ch)],
            x + d_offset[Ord(ch)] * cc * xscale,
            y - d_offset[Ord(ch)] * ss * xscale,
            xscale, yscale, angle * Pi / 180.0, col1, col2, col3, col4, alpha);
      end
      else if Sprite_Exists(s_spr) then
      begin
        s := Sprite_Data(s_spr);
        s.DrawGeneral(
          Ord(ch) - s_first,
          0.0, 0.0, s.i_w, s.i_h,
          x + d_offset[Ord(ch)], y,
          xscale, yscale, angle, col1, col2, col3, col4, alpha);
      end;
    end;
  end;

begin
  astr := ConvertToAnsi(str);
  tw := TextWidth(str);
  if tw = 0 then tw := 1;
  pos := 0.0;
  ss := Sin(angle * Pi / 180.0);
  cc := Cos(angle * Pi / 180.0);
  for i := 1 to Length(astr) do
  begin
    cc2 := Support_Color.Color_Merge(c1, c2, (pos + GetShift(astr[i])) / tw);
    cc3 := Support_Color.Color_Merge(c4, c3, (pos + GetShift(astr[i])) / tw);
    cc4 := Support_Color.Color_Merge(c4, c3, pos / tw);
    cc1 := Support_Color.Color_Merge(c1, c2, pos / tw);
    Draw_Char(astr[i], cc1, cc2, cc3, cc4);
    x := x + GetShift(astr[i]) * cc * xscale;
    y := y - GetShift(astr[i]) * ss * xscale;
    pos := pos + GetShift(astr[i]);
  end;
end;

function CFont.TextWidth(str: string): Integer;
var
  i: Integer;
  astr: AnsiString;
begin
  astr := ConvertToAnsi(str);
  Result := 0;
  for i := 1 to Length(astr) do
    Result := Result + GetShift(astr[i]);
end;

function CFont.TextHeight(str: string): Integer;
begin
  if s_maxheight > 0 then
    Result := s_maxheight
  else
    Result := d_h[s_first];
end;

end.
