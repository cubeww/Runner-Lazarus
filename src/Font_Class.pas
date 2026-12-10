unit Font_Class;

{$mode delphi}
{$pointermath on}

interface

uses
  {$IFDEF WINDOWS}Windows,{$ENDIF}
  SysUtils, Classes, Graphics, sdl, Support_Stream;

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
    s_surf: PSDL_Surface;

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
    procedure BeginTexParams;
    procedure EndTexParams;
    procedure Draw_String(x, y: Real; str: string; col: TColor; alpha: Real);
    procedure Draw_String_Transformed(x, y: Real; str: string; xscale, yscale, angle: Real; col: TColor; alpha: Real);
    procedure Draw_String_Color(x, y: Real; str: string; c1, c2, c3, c4: TColor; alpha: Real);
    procedure Draw_String_Transformed_Color(x, y: Real; str: string; xscale, yscale, angle: Real; c1, c2, c3, c4: TColor; alpha: Real);
    function TextWidth(str: string): Integer;
    function TextHeight(str: string): Integer;
    function GetSDLSurface: PSDL_Surface;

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
    property surf: PSDL_Surface read s_surf;
  end;

implementation

uses
  Types, Math, GraphType, IntfGraphics, GL,
  Graphics_Bitmap32, Graphics_Texture, Graphics_OpenGL, Graphics_SDL,
  Sprite_Class, Sprite_Main, Support_Color, logger;

procedure CFont.CreateIt;
var
  bmp: TBitmap;
  f: TFont;
  c: TCanvas;
  intf: TLazIntfImage;
  p: PByte;
  xx, yy, hh, i, j: Integer;
begin
  bmp := TBitmap.Create;
  bmp.PixelFormat := pf24bit;
  f := GetFont;
  if s_antialias = 0 then
    f.Quality := fqNonAntialiased
  else
    f.Quality := fqAntialiased;
  bmp.Canvas.Font.Assign(f);
  f.Free;
  c := bmp.Canvas;

  s_bw := 64;
  repeat
    s_bw := s_bw * 2;
    xx := 0;
    yy := 0;
    hh := c.TextHeight('W');
    s_maxheight := hh;
    for i := s_first to s_last do
    begin
      d_w[i] := c.TextWidth(Chr(i));
      if s_italic then
        d_w[i] := d_w[i] + (hh div 2) + 1;
      d_shift[i] := d_w[i];
      d_offset[i] := 0;
      d_h[i] := hh;
      if (xx > 0) and (xx + d_w[i] >= s_bw) then
      begin
        xx := 0;
        yy := yy + hh;
      end;
      d_x[i] := xx;
      d_y[i] := yy;
      xx := xx + d_w[i] + 1;
    end;
    s_bh := yy + hh;
  until s_bh <= s_bw;

  SetLength(s_bytes, s_bw * s_bh);
  bmp.Width := s_bw;
  bmp.Height := s_bh;

  { First pass: white text on black background }
  bmp.Canvas.Brush.Color := clBlack;
  bmp.Canvas.Brush.Style := bsSolid;
  bmp.Canvas.FillRect(bmp.Canvas.ClipRect);
  bmp.Canvas.Font.Color := clWhite;
  bmp.Canvas.Brush.Style := bsClear;
  for i := s_first to s_last do
    bmp.Canvas.TextOut(d_x[i], d_y[i], Chr(i));

  intf := bmp.CreateIntfImage;
  if intf.DataDescription.BitsPerPixel = 24 then
  begin
    for j := 0 to s_bh - 1 do
    begin
      p := PByte(intf.GetDataLineStart(j));
      for i := 0 to s_bw - 1 do
        s_bytes[j * s_bw + i] := (Integer(p[3 * i]) + Integer(p[3 * i + 1]) + Integer(p[3 * i + 2])) div 3;
    end;
  end
  else if intf.DataDescription.ByteOrder = riboMSBFirst then
  begin
    for j := 0 to s_bh - 1 do
    begin
      p := PByte(intf.GetDataLineStart(j));
      for i := 0 to s_bw - 1 do
        s_bytes[j * s_bw + i] := (Integer(p[4 * i + 1]) + Integer(p[4 * i + 2]) + Integer(p[4 * i + 3])) div 3;
    end;
  end
  else
  begin
    for j := 0 to s_bh - 1 do
    begin
      p := PByte(intf.GetDataLineStart(j));
      for i := 0 to s_bw - 1 do
        s_bytes[j * s_bw + i] := (Integer(p[4 * i]) + Integer(p[4 * i + 1]) + Integer(p[4 * i + 2])) div 3;
    end;
  end;
  intf.Free;

  { Second pass: black text on white background }
  bmp.Canvas.Brush.Color := clWhite;
  bmp.Canvas.Brush.Style := bsSolid;
  bmp.Canvas.FillRect(bmp.Canvas.ClipRect);
  bmp.Canvas.Font.Color := clBlack;
  bmp.Canvas.Brush.Style := bsClear;
  for i := s_first to s_last do
    bmp.Canvas.TextOut(d_x[i], d_y[i], Chr(i));

  intf := bmp.CreateIntfImage;
  if intf.DataDescription.BitsPerPixel = 24 then
  begin
    for j := 0 to s_bh - 1 do
    begin
      p := PByte(intf.GetDataLineStart(j));
      for i := 0 to s_bw - 1 do
        s_bytes[j * s_bw + i] := (Integer(s_bytes[j * s_bw + i]) + 255 -
          ((Integer(p[3 * i]) + Integer(p[3 * i + 1]) + Integer(p[3 * i + 2])) div 3)) div 2;
    end;
  end
  else if intf.DataDescription.ByteOrder = riboMSBFirst then
  begin
    for j := 0 to s_bh - 1 do
    begin
      p := PByte(intf.GetDataLineStart(j));
      for i := 0 to s_bw - 1 do
        s_bytes[j * s_bw + i] := (Integer(s_bytes[j * s_bw + i]) + 255 -
          ((Integer(p[4 * i + 1]) + Integer(p[4 * i + 2]) + Integer(p[4 * i + 3])) div 3)) div 2;
    end;
  end
  else
  begin
    for j := 0 to s_bh - 1 do
    begin
      p := PByte(intf.GetDataLineStart(j));
      for i := 0 to s_bw - 1 do
        s_bytes[j * s_bw + i] := (Integer(s_bytes[j * s_bw + i]) + 255 -
          ((Integer(p[4 * i]) + Integer(p[4 * i + 1]) + Integer(p[4 * i + 2])) div 3)) div 2;
    end;
  end;
  intf.Free;

  bmp.Free;
end;

function CFont.GetFont: TFont;
begin
  Result := TFont.Create;
  Result.Name := s_name;
  Result.Size := s_size;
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
{$IFDEF WINDOWS}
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
{$ELSE}
begin
  Result := AnsiString(str);
end;
{$ENDIF}

function CFont.IsSpriteFont: Boolean;
begin
  Result := s_spr >= 0;
end;

constructor CFont.Create;
begin
  inherited Create;
  s_tex := -1;
  s_surf := nil;
  Clear;
end;

constructor CFont.CreateFont(aname: string; asize: Integer; abold, aitalic: Boolean; afirst, alast: Integer);
begin
  inherited Create;
  s_tex := -1;
  s_surf := nil;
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
  s_surf := nil;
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
  begin
    s_tex := GR_Texture_Create_Bytes(s_bw, s_bh, s_bytes);
    s_surf := GetSDLSurface;
  end;
end;

procedure CFont.FreeTexture;
begin
  if s_tex >= 0 then
    GR_Texture_Free(s_tex);
  s_tex := -1;
  try
    if s_surf <> nil then
    begin
      SDL_FreeSurface(s_surf);
      s_surf := nil;
    end;
  except
  end;
end;

procedure CFont.BeginTexParams;
begin
  glEnable(GL_BLEND);
  glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
  GR_D3D_Set_Texture_Interpolation(GR_D3D_Get_Texture_Interpolation);
end;

procedure CFont.EndTexParams;
begin
  glDisable(GL_BLEND);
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
  BeginTexParams;
  for i := 1 to Length(astr) do
  begin
    Draw_Char(astr[i]);
    x := x + GetShift(astr[i]);
  end;
  EndTexParams;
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
  BeginTexParams;
  ss := Sin(angle * Pi / 180.0);
  cc := Cos(angle * Pi / 180.0);
  for i := 1 to Length(astr) do
  begin
    Draw_Char(astr[i]);
    x := x + GetShift(astr[i]) * cc * xscale;
    y := y - GetShift(astr[i]) * ss * xscale;
  end;
  EndTexParams;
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
  BeginTexParams;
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
  EndTexParams;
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
  BeginTexParams;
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
  EndTexParams;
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

function CFont.GetSDLSurface: PSDL_Surface;
var
  bits: PDWordArray;
  i, j: Integer;
begin
  Result := nil;
  try
    GetMem(bits, s_bw * s_bh * 4);
    for j := 0 to s_bh - 1 do
      for i := 0 to s_bw - 1 do
        bits^[j * s_bw + i] := (LongWord(s_bytes[j * s_bw + i]) shl 24) + $FFFFFF;
    Result := Graphics_CreateSDLSurfaceFromWordArray(bits, s_bw, s_bh, True);
    FreeMem(bits);
  except
    on E: Exception do
      Log.LogError('Failed to Convert SDL Surface. Error' + E.Message, 'CFont.GetSDLSurface');
  end;
end;

end.
