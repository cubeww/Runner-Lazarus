unit Sprite_Class;

{$mode delphi}

interface

uses
  SysUtils, Classes, Types, Graphics, Support_Stream, Graphics_Bitmap32;

type
  CSprite = class
  public
    i_numb: Integer;
    i_bitmaps: array of CBitmap32;
    i_xorig: Integer;
    i_yorig: Integer;
    i_bbox: TRect;
    i_masks: array of TMask;
    i_sepmasks: Boolean;
    i_tex: array of Integer;

    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(spr: CSprite);
    function GetWidth: Integer;
    function GetHeight: Integer;
    function GetBitmap24(numb: Integer): TBitmap;
    function GetBoundingBoxImg(numb: Integer): TRect;
    function GetMask(numb: Integer): TMask;
    function GetMaskBoundingBox(numb: Integer): TRect;
    function LoadFromStream(s: CStream): Boolean;

    procedure ComputeBoundingBox;
    procedure ComputeMask(sepmasks: Boolean; bbmode, tolerance, shape: Integer; bbox: TRect);
    procedure FreeMask;

    function PreciseCollision(numb1: Integer; bb1: TRect; x1, y1: Integer;
      scalex1, scaley1, angle1: Real;
      spr2: CSprite; numb2: Integer; bb2: TRect; x2, y2: Integer;
      scalex2, scaley2, angle2: Real): Boolean;
    function PreciseCollisionPoint(numb: Integer; bb: TRect; x, y: Integer;
      scalex, scaley, angle: Real; px, py: Integer): Boolean;
    function PreciseCollisionRectangle(numb: Integer; bb: TRect; x, y: Integer;
      scalex, scaley, angle: Real; rr: TRect): Boolean;
    function PreciseCollisionEllipse(numb: Integer; bb: TRect; x, y: Integer;
      scalex, scaley, angle: Real; rr: TRect): Boolean;
    function PreciseCollisionLine(numb: Integer; bb: TRect; x, y: Integer;
      scalex, scaley, angle: Real; x1, y1, x2, y2: Integer): Boolean;

    function LoadGifFromFile(fname: string; removeback, smooth: Boolean): Boolean;
    function LoadStripFromFile(fname: string; numb: Integer; removeback, smooth: Boolean): Boolean;
    function LoadFromFile(fname: string; numb: Integer;
      removeback, smooth: Boolean; xorig, yorig: Integer): Boolean;
    function LoadFromSpriteFile(fname: string): Boolean;
    procedure CreateFromBitmap(bmp: TBitmap; removeback_mode: Integer; smooth: Boolean;
      xorig, yorig: Integer);
    procedure AddFromBitmap(bmp: TBitmap; removeback, smooth: Boolean);
    procedure AddFromSprite(spr: CSprite);
    procedure SetAlphaFromSprite(spr: CSprite);
    procedure SaveToFile(numb: Integer; fname: string);
    procedure SaveStripToFile(fname: string);

    procedure InitTexture;
    procedure FreeTexture;
    function GetTexture(numb: Integer): Integer;
    procedure BeginTexParams;
    procedure EndTexParams;

    procedure DrawSimple(numb: Integer; x, y: Real);
    procedure Draw(numb: Integer; x, y, xscale, yscale, rot: Real; col: LongWord; alpha: Real);
    procedure DrawPos(numb: Integer; x1, y1, x2, y2, x3, y3, x4, y4, alpha: Real);
    procedure DrawStretched(numb: Integer; x, y, w, h: Real; col: LongWord; alpha: Real);
    procedure DrawPart(numb: Integer; left, top, w, h, x, y, xscale, yscale: Real;
      col: LongWord; alpha: Real);
    procedure DrawGeneral(numb: Integer; left, top, w, h, x, y, xscale, yscale, rot: Real;
      c1, c2, c3, c4: LongWord; alpha: Real);
    procedure DrawTiled(numb: Integer; x, y, xscale, yscale: Real; htiled, vtiled: Boolean;
      regx, regy, regw, regh: Real; col: LongWord; alpha: Real);

    property i_w: Integer read GetWidth;
    property i_h: Integer read GetHeight;
    property width: Integer read GetWidth;
    property height: Integer read GetHeight;
    property number: Integer read i_numb write i_numb;
    property xorigin: Integer read i_xorig write i_xorig;
    property yorigin: Integer read i_yorig write i_yorig;
    property boundingbox: TRect read i_bbox;
    property sepmasks: Boolean read i_sepmasks write i_sepmasks;
  end;

implementation

uses
  Math, GL, sdl, GIFReader, Graphics_OpenGL, Graphics_SDL, Graphics_Texture, Graphics_3D, logger;

function CSprite.GetWidth: Integer;
begin
  if (i_numb > 0) and (Length(i_bitmaps) > 0) and (i_bitmaps[0] <> nil) and i_bitmaps[0].exist then
    Result := i_bitmaps[0].width
  else
    Result := 1;
end;

function CSprite.GetHeight: Integer;
begin
  if (i_numb > 0) and (Length(i_bitmaps) > 0) and (i_bitmaps[0] <> nil) and i_bitmaps[0].exist then
    Result := i_bitmaps[0].height
  else
    Result := 1;
end;

function CSprite.GetMask(numb: Integer): TMask;
var
  n: Integer;
begin
  Result := nil;
  if (i_numb <= 0) or (Length(i_masks) = 0) then
    Exit;
  if i_sepmasks then
  begin
    n := numb mod i_numb;
    if n < 0 then n := n + i_numb;
    if n < Length(i_masks) then
      Result := i_masks[n];
  end
  else
    Result := i_masks[0];
end;

function CSprite.GetMaskBoundingBox(numb: Integer): TRect;
var
  m: TMask;
begin
  m := GetMask(numb);
  if m <> nil then
    Result := m.bbox
  else
    Result := i_bbox;
end;

procedure CSprite.ComputeBoundingBox;
var
  i: Integer;
begin
  if (i_numb <= 0) or (Length(i_masks) = 0) then
  begin
    i_bbox := Rect(0, 0, 0, 0);
    Exit;
  end;

  if not i_sepmasks then
  begin
    if i_masks[0] <> nil then
      i_bbox := i_masks[0].bbox
    else
      i_bbox := Rect(0, 0, 0, 0);
  end
  else
  begin
    i_bbox := Rect(GetWidth, GetHeight, 0, 0);
    for i := 0 to Length(i_masks) - 1 do
    begin
      if i_masks[i] <> nil then
      begin
        if i_masks[i].bbox.Left < i_bbox.Left then i_bbox.Left := i_masks[i].bbox.Left;
        if i_masks[i].bbox.Right > i_bbox.Right then i_bbox.Right := i_masks[i].bbox.Right;
        if i_masks[i].bbox.Top < i_bbox.Top then i_bbox.Top := i_masks[i].bbox.Top;
        if i_masks[i].bbox.Bottom > i_bbox.Bottom then i_bbox.Bottom := i_masks[i].bbox.Bottom;
      end;
    end;
    if (i_bbox.Left > i_bbox.Right) or (i_bbox.Top > i_bbox.Bottom) then
      i_bbox := Rect(0, 0, 0, 0);
  end;
end;

procedure CSprite.ComputeMask(sepmasks: Boolean; bbmode, tolerance, shape: Integer; bbox: TRect);
var
  i: Integer;
begin
  FreeMask;
  i_sepmasks := sepmasks;
  if i_numb <= 0 then
  begin
    ComputeBoundingBox;
    Exit;
  end;

  if i_sepmasks then
  begin
    SetLength(i_masks, i_numb);
    for i := 0 to i_numb - 1 do
      i_masks[i] := TMask.CreateFromBitmap(i_bitmaps[i], bbmode, tolerance, shape, bbox);
  end
  else
  begin
    SetLength(i_masks, 1);
    i_masks[0] := TMask.CreateFromBitmap(i_bitmaps[0], bbmode, tolerance, shape, bbox);
    for i := 1 to i_numb - 1 do
      i_masks[0].Merge(i_bitmaps[i], bbmode, tolerance, shape, bbox);
  end;
  ComputeBoundingBox;
end;

procedure CSprite.FreeMask;
var
  i: Integer;
begin
  for i := 0 to Length(i_masks) - 1 do
  begin
    i_masks[i].Free;
    i_masks[i] := nil;
  end;
  SetLength(i_masks, 0);
end;

function CSprite.PreciseCollision(numb1: Integer; bb1: TRect; x1, y1: Integer;
  scalex1, scaley1, angle1: Real;
  spr2: CSprite; numb2: Integer; bb2: TRect; x2, y2: Integer;
  scalex2, scaley2, angle2: Real): Boolean;
var
  m1, m2: TMask;
  l, r, t, b: Integer;
  i, j, xx, yy: Integer;
  ss1, cc1, ss2, cc2: Real;
  w1, h1, w2, h2: Integer;
begin
  Result := False;
  if (spr2 = nil) or (i_numb <= 0) or (spr2.i_numb <= 0) then
    Exit;

  m1 := GetMask(numb1);
  m2 := spr2.GetMask(numb2);
  w1 := GetWidth;
  h1 := GetHeight;
  w2 := spr2.GetWidth;
  h2 := spr2.GetHeight;

  l := Max(bb1.Left, bb2.Left);
  r := Min(bb1.Right, bb2.Right);
  t := Max(bb1.Top, bb2.Top);
  b := Min(bb1.Bottom, bb2.Bottom);

  if (scalex1 = 1.0) and (scalex2 = 1.0) and (scaley1 = 1.0) and (scaley2 = 1.0) and
     (angle1 = 0.0) and (angle2 = 0.0) then
  begin
    for i := l to r do
      for j := t to b do
      begin
        xx := i - x1 + i_xorig;
        yy := j - y1 + i_yorig;
        if (xx >= 0) and (xx < w1) and (yy >= 0) and (yy < h1) and
           ((m1 = nil) or m1.GetPixel(xx, yy)) then
        begin
          xx := i - x2 + spr2.i_xorig;
          yy := j - y2 + spr2.i_yorig;
          if (xx >= 0) and (xx < w2) and (yy >= 0) and (yy < h2) and
             ((m2 = nil) or m2.GetPixel(xx, yy)) then
          begin
            Result := True;
            Exit;
          end;
        end;
      end;
  end
  else if (angle1 = 0.0) and (angle2 = 0.0) then
  begin
    if (scalex1 = 0.0) or (scaley1 = 0.0) or (scalex2 = 0.0) or (scaley2 = 0.0) then
      Exit;
    for i := l to r do
      for j := t to b do
      begin
        xx := Floor((i - x1) / scalex1 + i_xorig);
        yy := Floor((j - y1) / scaley1 + i_yorig);
        if (xx >= 0) and (xx < w1) and (yy >= 0) and (yy < h1) and
           ((m1 = nil) or m1.GetPixel(xx, yy)) then
        begin
          xx := Floor((i - x2) / scalex2 + spr2.i_xorig);
          yy := Floor((j - y2) / scaley2 + spr2.i_yorig);
          if (xx >= 0) and (xx < w2) and (yy >= 0) and (yy < h2) and
             ((m2 = nil) or m2.GetPixel(xx, yy)) then
          begin
            Result := True;
            Exit;
          end;
        end;
      end;
  end
  else
  begin
    if (scalex1 = 0.0) or (scaley1 = 0.0) or (scalex2 = 0.0) or (scaley2 = 0.0) then
      Exit;
    ss1 := Sin(-angle1 * Pi / 180.0);
    cc1 := Cos(-angle1 * Pi / 180.0);
    ss2 := Sin(-angle2 * Pi / 180.0);
    cc2 := Cos(-angle2 * Pi / 180.0);
    for i := l to r do
      for j := t to b do
      begin
        xx := Floor(((i - x1) * cc1 + (j - y1) * ss1) / scalex1 + i_xorig);
        yy := Floor(((j - y1) * cc1 - (i - x1) * ss1) / scaley1 + i_yorig);
        if (xx >= 0) and (xx < w1) and (yy >= 0) and (yy < h1) and
           ((m1 = nil) or m1.GetPixel(xx, yy)) then
        begin
          xx := Floor(((i - x2) * cc2 + (j - y2) * ss2) / scalex2 + spr2.i_xorig);
          yy := Floor(((j - y2) * cc2 - (i - x2) * ss2) / scaley2 + spr2.i_yorig);
          if (xx >= 0) and (xx < w2) and (yy >= 0) and (yy < h2) and
             ((m2 = nil) or m2.GetPixel(xx, yy)) then
          begin
            Result := True;
            Exit;
          end;
        end;
      end;
  end;
end;

function CSprite.PreciseCollisionPoint(numb: Integer; bb: TRect; x, y: Integer;
  scalex, scaley, angle: Real; px, py: Integer): Boolean;
var
  m: TMask;
  xx, yy: Integer;
  ss, cc: Real;
begin
  Result := False;
  if (i_numb <= 0) or (scalex = 0.0) or (scaley = 0.0) then
    Exit;
  m := GetMask(numb);
  if m = nil then
  begin
    Result := True;
    Exit;
  end;

  if angle = 0.0 then
  begin
    xx := Floor((px - x) / scalex + i_xorig);
    yy := Floor((py - y) / scaley + i_yorig);
  end
  else
  begin
    ss := Sin(-angle * Pi / 180.0);
    cc := Cos(-angle * Pi / 180.0);
    xx := Floor(((px - x) * cc + (py - y) * ss) / scalex + i_xorig);
    yy := Floor(((py - y) * cc - (px - x) * ss) / scaley + i_yorig);
  end;

  Result := m.GetPixel(xx, yy);
end;

function CSprite.PreciseCollisionRectangle(numb: Integer; bb: TRect; x, y: Integer;
  scalex, scaley, angle: Real; rr: TRect): Boolean;
var
  m: TMask;
  l, r, t, b: Integer;
  i, j, xx, yy: Integer;
  ss, cc: Real;
begin
  Result := False;
  if (i_numb <= 0) or (scalex = 0.0) or (scaley = 0.0) then
    Exit;
  m := GetMask(numb);
  if m = nil then
  begin
    Result := True;
    Exit;
  end;

  l := Max(bb.Left, rr.Left);
  r := Min(bb.Right, rr.Right);
  t := Max(bb.Top, rr.Top);
  b := Min(bb.Bottom, rr.Bottom);

  if (scalex = 1.0) and (scaley = 1.0) and (angle = 0.0) then
  begin
    for i := l to r do
      for j := t to b do
      begin
        xx := i - x + i_xorig;
        yy := j - y + i_yorig;
        if m.GetPixel(xx, yy) then
        begin
          Result := True;
          Exit;
        end;
      end;
  end
  else
  begin
    ss := Sin(-angle * Pi / 180.0);
    cc := Cos(-angle * Pi / 180.0);
    for i := l to r do
      for j := t to b do
      begin
        xx := Floor(((i - x) * cc + (j - y) * ss) / scalex + i_xorig);
        yy := Floor(((j - y) * cc - (i - x) * ss) / scaley + i_yorig);
        if m.GetPixel(xx, yy) then
        begin
          Result := True;
          Exit;
        end;
      end;
  end;
end;

function CSprite.PreciseCollisionEllipse(numb: Integer; bb: TRect; x, y: Integer;
  scalex, scaley, angle: Real; rr: TRect): Boolean;
var
  m: TMask;
  l, r, t, b: Integer;
  i, j, xx, yy: Integer;
  mx, my, rx, ry: Real;
  dx, dy, ss, cc: Real;
begin
  Result := False;
  if (i_numb <= 0) or (scalex = 0.0) or (scaley = 0.0) then
    Exit;
  m := GetMask(numb);
  if m = nil then
  begin
    Result := True;
    Exit;
  end;

  l := Max(bb.Left, rr.Left);
  r := Min(bb.Right, rr.Right);
  t := Max(bb.Top, rr.Top);
  b := Min(bb.Bottom, rr.Bottom);

  mx := (rr.Left + rr.Right) / 2.0;
  my := (rr.Top + rr.Bottom) / 2.0;
  rx := (rr.Right - rr.Left) / 2.0;
  ry := (rr.Bottom - rr.Top) / 2.0;
  if (rx <= 0.0) or (ry <= 0.0) then Exit;

  if (scalex = 1.0) and (scaley = 1.0) and (angle = 0.0) then
  begin
    for i := l to r do
      for j := t to b do
      begin
        dx := (i - mx) / rx;
        dy := (j - my) / ry;
        if dx * dx + dy * dy <= 1.0 then
        begin
          xx := i - x + i_xorig;
          yy := j - y + i_yorig;
          if m.GetPixel(xx, yy) then
          begin
            Result := True;
            Exit;
          end;
        end;
      end;
  end
  else
  begin
    ss := Sin(-angle * Pi / 180.0);
    cc := Cos(-angle * Pi / 180.0);
    for i := l to r do
      for j := t to b do
      begin
        dx := (i - mx) / rx;
        dy := (j - my) / ry;
        if dx * dx + dy * dy <= 1.0 then
        begin
          xx := Floor(((i - x) * cc + (j - y) * ss) / scalex + i_xorig);
          yy := Floor(((j - y) * cc - (i - x) * ss) / scaley + i_yorig);
          if m.GetPixel(xx, yy) then
          begin
            Result := True;
            Exit;
          end;
        end;
      end;
  end;
end;

function CSprite.PreciseCollisionLine(numb: Integer; bb: TRect; x, y: Integer;
  scalex, scaley, angle: Real; x1, y1, x2, y2: Integer): Boolean;
var
  m: TMask;
  tmp: Integer;
  i, j, xx, yy: Integer;
  ss, cc, rc: Real;
  lx, ly: Real;
  rr: TRect;
begin
  Result := False;
  if (i_numb <= 0) or (scalex = 0.0) or (scaley = 0.0) then
    Exit;
  m := GetMask(numb);
  if m = nil then
  begin
    Result := True;
    Exit;
  end;

  if (x1 = x2) or (y1 = y2) then
  begin
    rr := Rect(Min(x1, x2), Min(y1, y2), Max(x1, x2), Max(y1, y2));
    Result := PreciseCollisionRectangle(numb, bb, x, y, scalex, scaley, angle, rr);
    Exit;
  end;

  ss := Sin(-angle * Pi / 180.0);
  cc := Cos(-angle * Pi / 180.0);

  if Abs(x2 - x1) >= Abs(y2 - y1) then
  begin
    if x2 < x1 then
    begin
      tmp := x1; x1 := x2; x2 := tmp;
      tmp := y1; y1 := y2; y2 := tmp;
    end;
    rc := (y2 - y1) / (x2 - x1);
    for i := Max(bb.Left, x1) to Min(bb.Right, x2) do
    begin
      ly := y1 + (i - x1) * rc;
      xx := Floor(((i - x) * cc + (ly - y) * ss) / scalex + i_xorig);
      yy := Floor(((ly - y) * cc - (i - x) * ss) / scaley + i_yorig);
      if m.GetPixel(xx, yy) then
      begin
        Result := True;
        Exit;
      end;
    end;
  end
  else
  begin
    if y2 < y1 then
    begin
      tmp := x1; x1 := x2; x2 := tmp;
      tmp := y1; y1 := y2; y2 := tmp;
    end;
    rc := (x2 - x1) / (y2 - y1);
    for j := Max(bb.Top, y1) to Min(bb.Bottom, y2) do
    begin
      lx := x1 + (j - y1) * rc;
      xx := Floor(((lx - x) * cc + (j - y) * ss) / scalex + i_xorig);
      yy := Floor(((j - y) * cc - (lx - x) * ss) / scaley + i_yorig);
      if m.GetPixel(xx, yy) then
      begin
        Result := True;
        Exit;
      end;
    end;
  end;
end;

function CSprite.LoadGifFromFile(fname: string; removeback, smooth: Boolean): Boolean;
var
  reader: TFPReaderGif;
  fs: TFileStream;
  baseImg, nextImg: TGifImage;
  len: Integer;
begin
  Result := False;
  Clear;
  reader := TFPReaderGif.Create;
  try
    try
      fs := TFileStream.Create(fname, fmOpenRead or fmShareDenyNone);
      try
        if not reader.InternalCheck(fs) then
          Exit;
        baseImg := nil;
        reader.InternalRead(fs, baseImg);
        if baseImg = nil then
          Exit;
        SetLength(i_bitmaps, 1);
        i_bitmaps[0] := CBitmap32.CreateFromGIF(baseImg, removeback, smooth);
        nextImg := nil;
        reader.ReadNext(fs, baseImg, nextImg);
        while nextImg <> nil do
        begin
          len := Length(i_bitmaps);
          SetLength(i_bitmaps, len + 1);
          i_bitmaps[len] := CBitmap32.CreateFromGIF(nextImg, removeback, smooth);
          nextImg.Free;
          nextImg := nil;
          reader.ReadNext(fs, baseImg, nextImg);
        end;
        baseImg.Free;
        i_numb := Length(i_bitmaps);
        Result := True;
      finally
        fs.Free;
      end;
    except
      Result := False;
      i_numb := 0;
    end;
  finally
    reader.Free;
  end;
end;

function CSprite.LoadStripFromFile(fname: string; numb: Integer;
  removeback, smooth: Boolean): Boolean;
var
  bmp: CBitmap32;
  i, fw, fh: Integer;
begin
  Result := False;
  bmp := CBitmap32.CreateFromImageFile(fname, False, False);
  if not bmp.exist then
  begin
    bmp.Free;
    Exit;
  end;

  Clear;
  i_numb := numb;
  if i_numb <= 0 then
    i_numb := 1;
  fw := bmp.width div i_numb;
  fh := bmp.height;
  if (fw <= 0) or (fh <= 0) then
  begin
    bmp.Free;
    i_numb := 0;
    Exit;
  end;

  SetLength(i_bitmaps, i_numb);
  for i := 0 to i_numb - 1 do
  begin
    i_bitmaps[i] := CBitmap32.CreateDuplicatePart(bmp, i * fw, 0, fw, fh);
    if removeback then i_bitmaps[i].RemoveBackground;
    if smooth then i_bitmaps[i].SmoothEdges;
    if removeback then i_bitmaps[i].ImproveBoundary;
  end;
  bmp.Free;
  Result := True;
end;

function CSprite.LoadFromFile(fname: string; numb: Integer;
  removeback, smooth: Boolean; xorig, yorig: Integer): Boolean;
begin
  Result := False;
  fname := StringReplace(fname, '\', PathDelim, [rfReplaceAll]);
  fname := ExpandFileName(fname);
  if not FileExists(fname) then
    Exit;

  if CompareText(ExtractFileExt(fname), '.gif') = 0 then
  begin
    if not LoadGifFromFile(fname, removeback, smooth) then
      Exit;
  end
  else
  begin
    if not LoadStripFromFile(fname, numb, removeback, smooth) then
      Exit;
  end;

  i_xorig := xorig;
  i_yorig := yorig;
  InitTexture;
  ComputeMask(False, 0, 0, 0, Rect(0, 0, 0, 0));
  Result := True;
end;

function CSprite.LoadFromSpriteFile(fname: string): Boolean;
var
  fs, sc: CStream;
  i, shape, tolerance, bbmode: Integer;
  sep: Boolean;
  bb: TRect;
begin
  Result := False;
  fname := StringReplace(fname, '\', PathDelim, [rfReplaceAll]);
  fname := ExpandFileName(fname);
  if not FileExists(fname) then
    Exit;

  fs := CStream.Create;
  try
    try
      fs.LoadFromFile(fname);
      if fs.ReadInteger = 1234321 then
      begin
        sc := fs.ReadStreamC;
        try
          Clear;
          if sc.ReadInteger = 800 then
          begin
            i_xorig := sc.ReadInteger;
            i_yorig := sc.ReadInteger;
            i_numb := sc.ReadInteger;
            SetLength(i_bitmaps, i_numb);
            for i := 0 to i_numb - 1 do
            begin
              i_bitmaps[i] := CBitmap32.CreateFromStream(sc);
              if i_bitmaps[i] <> nil then
                i_bitmaps[i].ImproveBoundary;
            end;
            shape := sc.ReadInteger;
            tolerance := sc.ReadInteger;
            sep := sc.ReadBoolean;
            bbmode := sc.ReadInteger;
            bb.Left := sc.ReadInteger;
            bb.Right := sc.ReadInteger;
            bb.Bottom := sc.ReadInteger;
            bb.Top := sc.ReadInteger;
            InitTexture;
            ComputeMask(sep, bbmode, tolerance, shape, bb);
            Result := True;
          end;
        finally
          sc.Free;
        end;
      end;
    except
      Result := False;
    end;
  finally
    fs.Free;
  end;
end;

procedure CSprite.CreateFromBitmap(bmp: TBitmap; removeback_mode: Integer; smooth: Boolean;
  xorig, yorig: Integer);
begin
  Clear;
  if bmp = nil then Exit;
  i_numb := 1;
  i_xorig := xorig;
  i_yorig := yorig;
  SetLength(i_bitmaps, 1);
  i_bitmaps[0] := CBitmap32.CreateFromBitmap32(bmp, removeback_mode = 1, smooth);
  if removeback_mode = -1 then
    i_bitmaps[0].SetOpaque;
  InitTexture;
  ComputeMask(False, 0, 0, 0, Rect(0, 0, 0, 0));
end;

procedure CSprite.AddFromBitmap(bmp: TBitmap; removeback, smooth: Boolean);
var
  w, h: Integer;
begin
  if bmp = nil then Exit;
  if i_numb = 0 then
  begin
    w := bmp.Width;
    h := bmp.Height;
  end
  else
  begin
    w := GetWidth;
    h := GetHeight;
  end;
  Inc(i_numb);
  SetLength(i_bitmaps, i_numb);
  i_bitmaps[i_numb - 1] := CBitmap32.CreateFromBitmap32(bmp, removeback, smooth);
  i_bitmaps[i_numb - 1].Stretch(w, h);
  InitTexture;
  ComputeMask(i_sepmasks, 0, 0, 0, Rect(0, 0, 0, 0));
end;

procedure CSprite.AddFromSprite(spr: CSprite);
var
  i, w, h: Integer;
begin
  if (spr = nil) or (spr.i_numb <= 0) then Exit;
  if i_numb = 0 then
  begin
    w := spr.GetWidth;
    h := spr.GetHeight;
  end
  else
  begin
    w := GetWidth;
    h := GetHeight;
  end;
  SetLength(i_bitmaps, i_numb + spr.i_numb);
  for i := 0 to spr.i_numb - 1 do
  begin
    i_bitmaps[i_numb + i] := CBitmap32.CreateDuplicate(spr.i_bitmaps[i]);
    i_bitmaps[i_numb + i].Stretch(w, h);
  end;
  i_numb := i_numb + spr.i_numb;
  InitTexture;
  ComputeMask(i_sepmasks, 0, 0, 0, Rect(0, 0, 0, 0));
end;

procedure CSprite.SetAlphaFromSprite(spr: CSprite);
var
  i: Integer;
begin
  if (spr <> nil) and (spr.i_numb > 0) then
  begin
    for i := 0 to i_numb - 1 do
      i_bitmaps[i].SetAlphaFromBitmap(spr.i_bitmaps[i mod spr.i_numb]);
    InitTexture;
  end;
end;

procedure CSprite.SaveToFile(numb: Integer; fname: string);
var
  n: Integer;
begin
  if i_numb <= 0 then Exit;
  n := numb mod i_numb;
  if n < 0 then n := n + i_numb;
  if i_bitmaps[n] <> nil then
    i_bitmaps[n].SaveToFile(fname);
end;

procedure CSprite.SaveStripToFile(fname: string);
var
  strip: CBitmap32;
  w, h, i, x, y: Integer;
begin
  if i_numb <= 0 then Exit;
  w := GetWidth;
  h := GetHeight;
  if (w <= 0) or (h <= 0) then Exit;
  strip := CBitmap32.CreateColor(w * i_numb, h, 0);
  try
    FillChar(strip.bits^, w * i_numb * h * 4, 0);
    for i := 0 to i_numb - 1 do
    begin
      if (i_bitmaps[i] <> nil) and i_bitmaps[i].exist then
      begin
        for y := 0 to Min(h, i_bitmaps[i].height) - 1 do
          for x := 0 to Min(w, i_bitmaps[i].width) - 1 do
            strip.bits^[y * strip.width + i * w + x] := i_bitmaps[i].bits^[y * i_bitmaps[i].width + x];
      end;
    end;
    strip.SaveToFile(fname);
  finally
    strip.Free;
  end;
end;

procedure CSprite.InitTexture;
var
  i: Integer;
begin
  FreeTexture;
  SetLength(i_tex, i_numb);
  for i := 0 to i_numb - 1 do
  begin
    if (i_bitmaps[i] <> nil) and i_bitmaps[i].exist then
    begin
      if i_bitmaps[i].surface <> nil then
      begin
        SDL_FreeSurface(i_bitmaps[i].surface);
        i_bitmaps[i].surface := nil;
      end;
      i_bitmaps[i].surface := Graphics_CreateSDLSurfaceFromWordArray(
        i_bitmaps[i].bits, i_bitmaps[i].width, i_bitmaps[i].height, True);
      i_tex[i] := GR_Texture_Create_Direct(i_bitmaps[i]);
      if i_tex[i] = -1 then
        Log.LogWarning('Could not load sprite', 'CSprite.InitTexture');
    end
    else
      i_tex[i] := -1;
  end;
end;

procedure CSprite.FreeTexture;
var
  i: Integer;
begin
  for i := 0 to Length(i_tex) - 1 do
  begin
    if i_tex[i] >= 0 then
    begin
      GR_Texture_Free(i_tex[i]);
      i_tex[i] := -1;
    end;
  end;
end;

function CSprite.GetTexture(numb: Integer): Integer;
var
  n: Integer;
begin
  if i_numb <= 0 then
  begin
    Result := -1;
    Exit;
  end;
  n := numb mod i_numb;
  if n < 0 then
    n := n + i_numb;
  Result := i_tex[n];
end;

procedure CSprite.BeginTexParams;
begin
  glEnable(GL_BLEND);
  GR_D3D_Reset_BlendMode;
  GR_D3D_Set_Texture_Interpolation(GR_D3D_Get_Texture_Interpolation);
end;

procedure CSprite.EndTexParams;
begin
end;

procedure CSprite.DrawSimple(numb: Integer; x, y: Real);
var
  n: Integer;
begin
  if i_numb <= 0 then Exit;
  n := numb mod i_numb;
  if n < 0 then n := n + i_numb;
  BeginTexParams;
  GR_Texture_Draw_Simple(i_tex[n], x - i_xorig, y - i_yorig);
  EndTexParams;
end;

procedure CSprite.Draw(numb: Integer; x, y, xscale, yscale, rot: Real;
  col: LongWord; alpha: Real);
var
  n: Integer;
begin
  if i_numb <= 0 then Exit;
  n := numb mod i_numb;
  if n < 0 then n := n + i_numb;
  BeginTexParams;
  GR_Texture_Draw(i_tex[n], i_xorig, i_yorig, x, y, xscale, yscale,
    rot * Pi / 180.0, TColor(col), alpha);
  EndTexParams;
end;

procedure CSprite.DrawPos(numb: Integer; x1, y1, x2, y2, x3, y3, x4, y4, alpha: Real);
var
  n: Integer;
begin
  if i_numb <= 0 then Exit;
  n := numb mod i_numb;
  if n < 0 then n := n + i_numb;
  BeginTexParams;
  GR_Texture_Draw_Pos(i_tex[n], x1, y1, x2, y2, x3, y3, x4, y4, alpha);
  EndTexParams;
end;

procedure CSprite.DrawStretched(numb: Integer; x, y, w, h: Real;
  col: LongWord; alpha: Real);
var
  n, sw, sh: Integer;
begin
  sw := GetWidth;
  sh := GetHeight;
  if (i_numb > 0) and (w > 0.0) and (h > 0.0) and (sw > 0) and (sh > 0) then
  begin
    n := numb mod i_numb;
    if n < 0 then n := n + i_numb;
    BeginTexParams;
    GR_Texture_Draw(i_tex[n], 0.0, 0.0, x, y, w / sw, h / sh,
      0.0, TColor(col), alpha);
    EndTexParams;
  end;
end;

procedure CSprite.DrawPart(numb: Integer; left, top, w, h, x, y, xscale, yscale: Real;
  col: LongWord; alpha: Real);
var
  n: Integer;
begin
  if i_numb <= 0 then Exit;
  n := numb mod i_numb;
  if n < 0 then n := n + i_numb;
  BeginTexParams;
  GR_Texture_Draw_Part(i_tex[n], left, top, w, h, x, y, xscale, yscale,
    0.0, TColor(col), alpha);
  EndTexParams;
end;

procedure CSprite.DrawGeneral(numb: Integer; left, top, w, h, x, y, xscale, yscale, rot: Real;
  c1, c2, c3, c4: LongWord; alpha: Real);
var
  n: Integer;
begin
  if i_numb <= 0 then Exit;
  n := numb mod i_numb;
  if n < 0 then n := n + i_numb;
  BeginTexParams;
  GR_Texture_Draw_Part_Color(i_tex[n], left, top, w, h, x, y, xscale, yscale,
    rot * Pi / 180.0, TColor(c1), TColor(c2), TColor(c3), TColor(c4), alpha);
  EndTexParams;
end;

procedure CSprite.DrawTiled(numb: Integer; x, y, xscale, yscale: Real;
  htiled, vtiled: Boolean; regx, regy, regw, regh: Real; col: LongWord; alpha: Real);
var
  n: Integer;
begin
  if i_numb <= 0 then Exit;
  n := numb mod i_numb;
  if n < 0 then n := n + i_numb;
  BeginTexParams;
  GR_Texture_Draw_Tiled(i_tex[n], i_xorig, i_yorig, x, y, xscale, yscale,
    htiled, vtiled, regx, regy, regw, regh, TColor(col), alpha);
  EndTexParams;
end;

constructor CSprite.Create;
begin
  inherited Create;
  i_bitmaps := nil;
  i_numb := 0;
  SetLength(i_tex, 0);
  SetLength(i_masks, 0);
  i_sepmasks := False;
  Clear;
end;

procedure CSprite.Clear;
var
  i: Integer;
begin
  for i := 0 to i_numb - 1 do
  begin
    if i_bitmaps[i] <> nil then
    begin
      i_bitmaps[i].Free;
      i_bitmaps[i] := nil;
    end;
  end;
  FreeTexture;
  i_bitmaps := nil;
  i_numb := 0;
  SetLength(i_tex, 0);
  i_bbox := Rect(0, 0, 0, 0);
  i_xorig := 0;
  i_yorig := 0;
  i_sepmasks := False;
  FreeMask;
end;

procedure CSprite.Assign(spr: CSprite);
var
  i: Integer;
begin
  Clear;
  if spr = nil then Exit;
  i_bbox := spr.i_bbox;
  i_xorig := spr.i_xorig;
  i_yorig := spr.i_yorig;
  i_sepmasks := spr.i_sepmasks;
  i_numb := spr.i_numb;
  SetLength(i_bitmaps, i_numb);
  for i := 0 to i_numb - 1 do
    i_bitmaps[i] := CBitmap32.CreateDuplicate(spr.i_bitmaps[i]);
  SetLength(i_masks, Length(spr.i_masks));
  for i := 0 to Length(spr.i_masks) - 1 do
    i_masks[i] := TMask.CreateDuplicate(spr.i_masks[i]);
  InitTexture;
end;

function CSprite.GetBitmap24(numb: Integer): TBitmap;
begin
  Result := nil;
  if (numb >= 0) and (numb < i_numb) and (i_bitmaps[numb] <> nil) then
    Result := i_bitmaps[numb].CreateBitmap24;
end;

function CSprite.GetBoundingBoxImg(numb: Integer): TRect;
begin
  Result := Rect(0, 0, 0, 0);
  if (numb >= 0) and (numb < i_numb) and (i_bitmaps[numb] <> nil) then
    Result := i_bitmaps[numb].BoundingBox;
end;

function CSprite.LoadFromStream(s: CStream): Boolean;
var
  ver, i, mcount: Integer;
begin
  Result := False;
  Clear;
  ver := s.ReadInteger;
  if (ver = 800) or (ver = 810) then
  begin
    i_xorig := s.ReadInteger;
    i_yorig := s.ReadInteger;
    i_numb := s.ReadInteger;
    SetLength(i_bitmaps, i_numb);
    for i := 0 to i_numb - 1 do
      i_bitmaps[i] := CBitmap32.CreateFromStream(s);
    if ver = 810 then
      s.ReadInteger; // GM 8.1 extra shape int (discarded; masks follow)
    i_sepmasks := s.ReadBoolean;
    if i_numb > 0 then
    begin
      if i_sepmasks then
        mcount := i_numb
      else
        mcount := 1;
      SetLength(i_masks, mcount);
      for i := 0 to mcount - 1 do
      begin
        i_masks[i] := TMask.Create;
        if not i_masks[i].LoadFromStream(s) then
          Exit;
      end;
    end;
    ComputeBoundingBox;
    Result := True;
  end;
end;

destructor CSprite.Destroy;
begin
  Clear;
  inherited Destroy;
end;

end.
