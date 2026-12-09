unit Sprite_Class;

{$mode delphi}

interface

uses
  SysUtils, Classes, Types, Graphics, Support_Stream, Graphics_Bitmap32;

type
  CMask = array of array of Byte;

  CSprite = class
  public
    i_bboxmode: Integer;
    i_bbox: TRect;
    i_numb: Integer;
    i_w: Integer;
    i_h: Integer;
    i_xorig: Integer;
    i_yorig: Integer;
    i_colcheck: Boolean;
    i_colmask: array of CMask;
    i_maskcreated: Boolean;
    i_bitmaps: array of CBitmap32;
    i_transp: Boolean;
    i_smooth: Boolean;
    i_preload: Boolean;
    i_tex: array of Integer;

    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(spr: CSprite);
    function GetBitmap24(numb: Integer): TBitmap;
    function GetBoundingBoxImg(numb: Integer): TRect;
    function LoadFromStream(s: CStream): Boolean;

    procedure Set_BoundingBox(bbox: TRect);
    procedure Set_BoundingBoxMode(mode: Integer);
    procedure Set_CollisionChecking(colcheck: Boolean);
    procedure ComputeBoundingBox;
    procedure CreateMask;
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

    function LoadGifFromFile(fname: string; transp, smooth: Boolean): Boolean;
    function LoadStripFromFile(fname: string; numb: Integer; transp, smooth, alpha: Boolean): Boolean;
    function LoadFromFile(fname: string; numb: Integer;
      precise, transp, smooth, preload: Boolean;
      xorig, yorig: Integer; alpha: Boolean): Boolean;
    procedure CreateFromBitmap(bmp: TBitmap; precise, transp, smooth, preload: Boolean;
      xorig, yorig: Integer; alpha: Boolean);
    procedure AddFromBitmap(bmp: TBitmap; alpha: Boolean);
    procedure AddFromSprite(spr: CSprite);
    procedure SetAlphaFromSprite(spr: CSprite);

    procedure InitTexture;
    procedure FreeTexture;
    function GetTexture(numb: Integer): Integer;
    procedure BeginTexParams;
    procedure EndTexParams;

    procedure DrawSimple(numb: Integer; x, y: Real);
    procedure Draw(numb: Integer; x, y, xscale, yscale, rot: Real; col: LongWord; alpha: Real);
    procedure DrawStretched(numb: Integer; x, y, w, h: Real; col: LongWord; alpha: Real);
    procedure DrawPart(numb: Integer; left, top, w, h, x, y, xscale, yscale: Real;
      col: LongWord; alpha: Real);
    procedure DrawGeneral(numb: Integer; left, top, w, h, x, y, xscale, yscale, rot: Real;
      c1, c2, c3, c4: LongWord; alpha: Real);
    procedure DrawTiled(numb: Integer; x, y, xscale, yscale: Real; htiled, vtiled: Boolean;
      regx, regy, regw, regh: Real; col: LongWord; alpha: Real);

    property width: Integer read i_w write i_w;
    property height: Integer read i_h write i_h;
    property number: Integer read i_numb write i_numb;
    property xorigin: Integer read i_xorig write i_xorig;
    property yorigin: Integer read i_yorig write i_yorig;
    property transparent: Boolean read i_transp write i_transp;
    property smooth: Boolean read i_smooth write i_smooth;
    property preload: Boolean read i_preload write i_preload;
    property boundingbox: TRect read i_bbox write Set_BoundingBox;
    property boundingboxmode: Integer read i_bboxmode write Set_BoundingBoxMode;
    property collisionchecking: Boolean read i_colcheck write Set_CollisionChecking;
  end;

implementation

uses
  Math, GL, sdl, GIFReader, Graphics_OpenGL, Graphics_SDL, Graphics_Texture, logger;

procedure CSprite.Set_BoundingBox(bbox: TRect);
begin
  if i_bboxmode = 2 then
    i_bbox := bbox;
end;

procedure CSprite.Set_BoundingBoxMode(mode: Integer);
begin
  if (mode >= 0) and (mode <= 2) and (i_bboxmode <> mode) then
  begin
    i_bboxmode := mode;
    ComputeBoundingBox;
  end;
end;

procedure CSprite.Set_CollisionChecking(colcheck: Boolean);
begin
  if i_colcheck <> colcheck then
  begin
    i_colcheck := colcheck;
    CreateMask;
  end;
end;

procedure CSprite.ComputeBoundingBox;
var
  i: Integer;
  r: TRect;
begin
  if i_bboxmode = 2 then
    Exit;

  if (not i_transp) or (i_bboxmode = 1) then
  begin
    i_bbox := Rect(0, 0, i_w - 1, i_h - 1);
  end
  else if i_numb = 0 then
  begin
    i_bbox := Rect(0, 0, 0, 0);
  end
  else
  begin
    i_bbox := Rect(i_w - 1, i_h - 1, 0, 0);
    for i := 0 to i_numb - 1 do
    begin
      r := i_bitmaps[i].BoundingBox;
      if r.Left < i_bbox.Left then i_bbox.Left := r.Left;
      if r.Right > i_bbox.Right then i_bbox.Right := r.Right;
      if r.Top < i_bbox.Top then i_bbox.Top := r.Top;
      if r.Bottom > i_bbox.Bottom then i_bbox.Bottom := r.Bottom;
    end;
  end;
end;

procedure CSprite.CreateMask;
var
  k, x, y: Integer;
begin
  if i_maskcreated then
    FreeMask;

  if i_colcheck and i_transp and (i_numb <> 0) then
  begin
    SetLength(i_colmask, i_numb);
    for k := 0 to i_numb - 1 do
    begin
      SetLength(i_colmask[k], i_w);
      for x := 0 to i_w - 1 do
        SetLength(i_colmask[k][x], i_h);
    end;

    for k := 0 to i_numb - 1 do
    begin
      if (i_bitmaps[k] <> nil) and i_bitmaps[k].exist then
      begin
        for y := 0 to i_h - 1 do
          for x := 0 to i_w - 1 do
            if (i_bitmaps[k].bits^[x + y * i_w] and $FF000000) <> 0 then
              i_colmask[k][x][y] := 1
            else
              i_colmask[k][x][y] := 0;
      end
      else
      begin
        for y := 0 to i_h - 1 do
          for x := 0 to i_w - 1 do
            i_colmask[k][x][y] := 0;
      end;
    end;

    i_maskcreated := True;
  end;
end;

procedure CSprite.FreeMask;
var
  i, j: Integer;
begin
  if i_maskcreated then
  begin
    for i := 0 to Length(i_colmask) - 1 do
    begin
      for j := 0 to Length(i_colmask[i]) - 1 do
        SetLength(i_colmask[i][j], 0);
      SetLength(i_colmask[i], 0);
    end;
    SetLength(i_colmask, 0);
    i_maskcreated := False;
  end;
end;

function CSprite.PreciseCollision(numb1: Integer; bb1: TRect; x1, y1: Integer;
  scalex1, scaley1, angle1: Real;
  spr2: CSprite; numb2: Integer; bb2: TRect; x2, y2: Integer;
  scalex2, scaley2, angle2: Real): Boolean;
var
  n1, n2: Integer;
  l, r, t, b: Integer;
  i, j, xx, yy: Integer;
  ss1, cc1, ss2, cc2: Real;
begin
  Result := False;
  if (spr2 = nil) or (i_numb <= 0) or (spr2.i_numb <= 0) then
    Exit;

  n1 := numb1 mod i_numb;
  if n1 < 0 then
    n1 := n1 + i_numb;
  n2 := numb2 mod spr2.i_numb;
  if n2 < 0 then
    n2 := n2 + spr2.i_numb;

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
        if (xx >= 0) and (xx < i_w) and (yy >= 0) and (yy < i_h) and
           ((not i_maskcreated) or (i_colmask[n1][xx][yy] <> 0)) then
        begin
          xx := i - x2 + spr2.i_xorig;
          yy := j - y2 + spr2.i_yorig;
          if (xx >= 0) and (xx < spr2.i_w) and (yy >= 0) and (yy < spr2.i_h) and
             ((not spr2.i_maskcreated) or (spr2.i_colmask[n2][xx][yy] <> 0)) then
          begin
            Result := True;
            Exit;
          end;
        end;
      end;
  end
  else if (angle1 = 0.0) and (angle2 = 0.0) then
  begin
    for i := l to r do
      for j := t to b do
      begin
        xx := Floor((i - x1) / scalex1 + i_xorig);
        yy := Floor((j - y1) / scaley1 + i_yorig);
        if (xx >= 0) and (xx < i_w) and (yy >= 0) and (yy < i_h) and
           ((not i_maskcreated) or (i_colmask[n1][xx][yy] <> 0)) then
        begin
          xx := Floor((i - x2) / scalex2 + spr2.i_xorig);
          yy := Floor((j - y2) / scaley2 + spr2.i_yorig);
          if (xx >= 0) and (xx < spr2.i_w) and (yy >= 0) and (yy < spr2.i_h) and
             ((not spr2.i_maskcreated) or (spr2.i_colmask[n2][xx][yy] <> 0)) then
          begin
            Result := True;
            Exit;
          end;
        end;
      end;
  end
  else
  begin
    ss1 := Sin(-angle1 * Pi / 180.0);
    cc1 := Cos(-angle1 * Pi / 180.0);
    ss2 := Sin(-angle2 * Pi / 180.0);
    cc2 := Cos(-angle2 * Pi / 180.0);
    for i := l to r do
      for j := t to b do
      begin
        xx := Floor(((i - x1) * cc1 + (j - y1) * ss1) / scalex1 + i_xorig);
        yy := Floor(((j - y1) * cc1 - (i - x1) * ss1) / scaley1 + i_yorig);
        if (xx >= 0) and (xx < i_w) and (yy >= 0) and (yy < i_h) and
           ((not i_maskcreated) or (i_colmask[n1][xx][yy] <> 0)) then
        begin
          xx := Floor(((i - x2) * cc2 + (j - y2) * ss2) / scalex2 + spr2.i_xorig);
          yy := Floor(((j - y2) * cc2 - (i - x2) * ss2) / scaley2 + spr2.i_yorig);
          if (xx >= 0) and (xx < spr2.i_w) and (yy >= 0) and (yy < spr2.i_h) and
             ((not spr2.i_maskcreated) or (spr2.i_colmask[n2][xx][yy] <> 0)) then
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
  n, xx, yy: Integer;
  ss, cc: Real;
begin
  if not i_maskcreated then
  begin
    Result := True;
    Exit;
  end;

  Result := False;
  if i_numb <= 0 then
    Exit;

  n := numb mod i_numb;
  if n < 0 then
    n := n + i_numb;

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

  if (xx >= 0) and (xx < i_w) and (yy >= 0) and (yy < i_h) then
    Result := i_colmask[n][xx][yy] <> 0;
end;

function CSprite.PreciseCollisionRectangle(numb: Integer; bb: TRect; x, y: Integer;
  scalex, scaley, angle: Real; rr: TRect): Boolean;
var
  n, l, r, t, b: Integer;
  i, j, xx, yy: Integer;
  ss, cc: Real;
begin
  if not i_maskcreated then
  begin
    Result := True;
    Exit;
  end;

  Result := False;
  if i_numb <= 0 then
    Exit;

  n := numb mod i_numb;
  if n < 0 then
    n := n + i_numb;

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
        if (xx >= 0) and (xx < i_w) and (yy >= 0) and (yy < i_h) and
           (i_colmask[n][xx][yy] <> 0) then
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
        if (xx >= 0) and (xx < i_w) and (yy >= 0) and (yy < i_h) and
           (i_colmask[n][xx][yy] <> 0) then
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
  n, l, r, t, b: Integer;
  i, j, xx, yy: Integer;
  mx, my, rx, ry: Real;
  dx, dy, ss, cc: Real;
begin
  if not i_maskcreated then
  begin
    Result := True;
    Exit;
  end;

  Result := False;
  if i_numb <= 0 then
    Exit;

  n := numb mod i_numb;
  if n < 0 then
    n := n + i_numb;

  l := Max(bb.Left, rr.Left);
  r := Min(bb.Right, rr.Right);
  t := Max(bb.Top, rr.Top);
  b := Min(bb.Bottom, rr.Bottom);

  mx := (rr.Left + rr.Right) / 2.0;
  my := (rr.Top + rr.Bottom) / 2.0;
  rx := (rr.Right - rr.Left) / 2.0;
  ry := (rr.Bottom - rr.Top) / 2.0;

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
          if (xx >= 0) and (xx < i_w) and (yy >= 0) and (yy < i_h) and
             (i_colmask[n][xx][yy] <> 0) then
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
          if (xx >= 0) and (xx < i_w) and (yy >= 0) and (yy < i_h) and
             (i_colmask[n][xx][yy] <> 0) then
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
  n, tmp: Integer;
  i, j, xx, yy: Integer;
  ss, cc, rc: Real;
  lx, ly: Real;
  rr: TRect;
begin
  if not i_maskcreated then
  begin
    Result := True;
    Exit;
  end;

  Result := False;
  if i_numb <= 0 then
    Exit;

  n := numb mod i_numb;
  if n < 0 then
    n := n + i_numb;

  if (x1 = x2) or (y1 = y2) then
  begin
    rr := Rect(Min(x1, x2), Min(y1, y2), Max(x1, x2), Max(y1, y2));
    Result := PreciseCollisionRectangle(n, bb, x, y, scalex, scaley, angle, rr);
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
      if (xx >= 0) and (xx < i_w) and (yy >= 0) and (yy < i_h) and
         (i_colmask[n][xx][yy] <> 0) then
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
      if (xx >= 0) and (xx < i_w) and (yy >= 0) and (yy < i_h) and
         (i_colmask[n][xx][yy] <> 0) then
      begin
        Result := True;
        Exit;
      end;
    end;
  end;
end;

function CSprite.LoadGifFromFile(fname: string; transp, smooth: Boolean): Boolean;

  function LoadBBBFromGif(gif: TGifImage): CBitmap32;
  begin
    Result := CBitmap32.CreateFromGIF(gif, i_transp, i_smooth);
  end;

var
  reader: TFPReaderGif;
  fs: TFileStream;
  baseImg, nextImg: TGifImage;
  len: Integer;
begin
  Result := False;
  Clear;
  i_transp := transp;
  i_smooth := smooth;
  reader := TFPReaderGif.Create;
  try
    try
      fs := TFileStream.Create(fname, fmOpenRead or fmShareDenyNone);
      try
        if not reader.InternalCheck(fs) then
        begin
          Result := False;
          Exit;
        end;
        baseImg := nil;
        reader.InternalRead(fs, baseImg);
        if baseImg = nil then
        begin
          Result := False;
          Exit;
        end;
        i_w := baseImg.Width;
        i_h := baseImg.Height;
        SetLength(i_bitmaps, 1);
        i_bitmaps[0] := LoadBBBFromGif(baseImg);
        nextImg := nil;
        reader.ReadNext(fs, baseImg, nextImg);
        while nextImg <> nil do
        begin
          len := Length(i_bitmaps);
          SetLength(i_bitmaps, len + 1);
          i_bitmaps[len] := LoadBBBFromGif(nextImg);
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
  ComputeBoundingBox;
end;

function CSprite.LoadStripFromFile(fname: string; numb: Integer;
  transp, smooth, alpha: Boolean): Boolean;
var
  pic: TPicture;
  bmp: CBitmap32;
  i: Integer;
begin
  Result := False;
  pic := TPicture.Create;
  try
    pic.LoadFromFile(fname);
  except
    pic.Free;
    Exit;
  end;

  Clear;
  i_transp := transp;
  i_smooth := smooth;
  i_numb := numb;
  if i_numb <= 0 then
    i_numb := 1;
  i_w := pic.Width div i_numb;
  i_h := pic.Height;

  if alpha then
    bmp := CBitmap32.CreateFromBitmap32(pic.Bitmap, False, False)
  else
    bmp := CBitmap32.CreateFromGraphics(pic.Graphic, i_transp, i_smooth, False);
  pic.Free;

  SetLength(i_bitmaps, i_numb);
  for i := 0 to i_numb - 1 do
    i_bitmaps[i] := CBitmap32.CreateDuplicatePart(bmp, i * i_w, 0, i_w, i_h);
  bmp.Free;
  Result := True;
end;

function CSprite.LoadFromFile(fname: string; numb: Integer;
  precise, transp, smooth, preload: Boolean;
  xorig, yorig: Integer; alpha: Boolean): Boolean;
begin
  Result := False;
  fname := StringReplace(fname, '\', PathDelim, [rfReplaceAll]);
  fname := ExpandFileName(fname);
  if not FileExists(fname) then
    Exit;

  if CompareText(ExtractFileExt(fname), '.gif') = 0 then
  begin
    if not LoadGifFromFile(fname, transp, smooth) then
      Exit;
  end
  else
  begin
    if not LoadStripFromFile(fname, numb, transp, smooth, alpha) then
      Exit;
  end;

  i_bboxmode := 0;
  i_transp := transp;
  i_smooth := smooth;
  i_preload := preload;
  i_colcheck := precise;
  i_xorig := xorig;
  i_yorig := yorig;
  InitTexture;
  ComputeBoundingBox;
  CreateMask;
  Result := True;
end;

procedure CSprite.CreateFromBitmap(bmp: TBitmap; precise, transp, smooth, preload: Boolean;
  xorig, yorig: Integer; alpha: Boolean);
var
  tmp: TBitmap;
begin
  Clear;
  i_numb := 1;
  i_w := bmp.Width;
  i_h := bmp.Height;
  i_bboxmode := 0;
  i_transp := transp;
  i_smooth := smooth;
  i_preload := preload;
  i_colcheck := precise;
  i_xorig := xorig;
  i_yorig := yorig;

  SetLength(i_bitmaps, 1);
  if (bmp.PixelFormat = pf32bit) or (not alpha) then
    tmp := bmp
  else
  begin
    tmp := TBitmap.Create;
    tmp.Assign(bmp);
    tmp.PixelFormat := pf32bit;
  end;

  if alpha then
    i_bitmaps[0] := CBitmap32.CreateFromBitmap32(tmp, i_transp, i_smooth)
  else
    i_bitmaps[0] := CBitmap32.CreateFromBitmap(tmp, i_transp, i_smooth);

  if tmp <> bmp then
    tmp.Free;

  InitTexture;
  ComputeBoundingBox;
  CreateMask;
end;

procedure CSprite.AddFromBitmap(bmp: TBitmap; alpha: Boolean);
begin
  if i_numb = 0 then
  begin
    i_w := bmp.Width;
    i_h := bmp.Height;
  end;
  Inc(i_numb);
  SetLength(i_bitmaps, i_numb);
  if alpha then
    i_bitmaps[i_numb - 1] := CBitmap32.CreateFromBitmap32(bmp, i_transp, i_smooth)
  else
    i_bitmaps[i_numb - 1] := CBitmap32.CreateFromBitmap(bmp, i_transp, i_smooth);
  i_bitmaps[i_numb - 1].Stretch(i_w, i_h);
  InitTexture;
  ComputeBoundingBox;
  CreateMask;
end;

procedure CSprite.AddFromSprite(spr: CSprite);
var
  i: Integer;
begin
  if i_numb = 0 then
  begin
    i_w := spr.i_w;
    i_h := spr.i_h;
  end;
  SetLength(i_bitmaps, i_numb + spr.i_numb);
  for i := 0 to spr.i_numb - 1 do
  begin
    i_bitmaps[i_numb + i] := CBitmap32.CreateDuplicate(spr.i_bitmaps[i]);
    i_bitmaps[i_numb + i].Stretch(i_w, i_h);
  end;
  i_numb := i_numb + spr.i_numb;
  InitTexture;
  ComputeBoundingBox;
  CreateMask;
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

procedure CSprite.InitTexture;
var
  i: Integer;
begin
  FreeTexture;
  SetLength(i_tex, i_numb);
  for i := 0 to i_numb - 1 do
  begin
    if i_bitmaps[i] <> nil then
    begin
      if i_bitmaps[i].surface <> nil then
      begin
        SDL_FreeSurface(i_bitmaps[i].surface);
        i_bitmaps[i].surface := nil;
      end;
      i_bitmaps[i].surface := Graphics_CreateSDLSurfaceFromWordArray(
        i_bitmaps[i].bits, i_w, i_h, i_transp);
      i_tex[i] := GR_Texture_Create_Direct(i_bitmaps[i]);
      if i_tex[i] = -1 then
        Log.LogWarning('Could not load sprite', 'CSprite.InitTexture');
      if i_preload then
        GR_Texture_Preload(i_tex[i]);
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
  if i_smooth then
  begin
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
  end
  else
  begin
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
  end;
end;

procedure CSprite.EndTexParams;
begin
  if i_transp then
    glDisable(GL_BLEND);
end;

procedure CSprite.DrawSimple(numb: Integer; x, y: Real);
var
  n: Integer;
begin
  if i_numb <= 0 then
    Exit;
  n := numb mod i_numb;
  if n < 0 then
    n := n + i_numb;
  BeginTexParams;
  GR_Texture_Draw_Simple(i_tex[n], x - i_xorig, y - i_yorig);
  EndTexParams;
end;

procedure CSprite.Draw(numb: Integer; x, y, xscale, yscale, rot: Real;
  col: LongWord; alpha: Real);
var
  n: Integer;
begin
  if i_numb <= 0 then
    Exit;
  n := numb mod i_numb;
  if n < 0 then
    n := n + i_numb;
  BeginTexParams;
  GR_Texture_Draw(i_tex[n], i_xorig, i_yorig, x, y, xscale, yscale,
    rot * Pi / 180.0, TColor(col), alpha);
  EndTexParams;
end;

procedure CSprite.DrawStretched(numb: Integer; x, y, w, h: Real;
  col: LongWord; alpha: Real);
var
  n: Integer;
begin
  if (i_numb > 0) and (w > 0.0) and (h > 0.0) and (i_w > 0) and (i_h > 0) then
  begin
    n := numb mod i_numb;
    if n < 0 then
      n := n + i_numb;
    BeginTexParams;
    GR_Texture_Draw(i_tex[n], 0.0, 0.0, x, y, w / i_w, h / i_h,
      0.0, TColor(col), alpha);
    EndTexParams;
  end;
end;

procedure CSprite.DrawPart(numb: Integer; left, top, w, h, x, y, xscale, yscale: Real;
  col: LongWord; alpha: Real);
var
  n: Integer;
begin
  if i_numb <= 0 then
    Exit;
  n := numb mod i_numb;
  if n < 0 then
    n := n + i_numb;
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
  if i_numb <= 0 then
    Exit;
  n := numb mod i_numb;
  if n < 0 then
    n := n + i_numb;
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
  if i_numb <= 0 then
    Exit;
  n := numb mod i_numb;
  if n < 0 then
    n := n + i_numb;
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
  i_maskcreated := False;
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
  i_w := 1;
  i_h := 1;
  i_transp := True;
  i_smooth := False;
  i_preload := True;
  i_bboxmode := 0;
  i_colcheck := True;
  i_xorig := 0;
  i_yorig := 0;
  FreeMask;
end;

procedure CSprite.Assign(spr: CSprite);
var
  i: Integer;
begin
  Clear;
  i_w := spr.i_w;
  i_h := spr.i_h;
  i_bbox := spr.i_bbox;
  i_transp := spr.i_transp;
  i_smooth := spr.i_smooth;
  i_preload := spr.i_preload;
  i_bboxmode := spr.i_bboxmode;
  i_colcheck := spr.i_colcheck;
  i_xorig := spr.i_xorig;
  i_yorig := spr.i_yorig;
  i_numb := spr.i_numb;
  SetLength(i_bitmaps, i_numb);
  for i := 0 to i_numb - 1 do
    i_bitmaps[i] := CBitmap32.CreateDuplicate(spr.i_bitmaps[i]);
  InitTexture;
  CreateMask;
end;

function CSprite.GetBitmap24(numb: Integer): TBitmap;
begin
  Result := nil;
  if (numb >= 0) and (numb < i_numb) then
    Result := i_bitmaps[numb].CreateBitmap24;
end;

function CSprite.GetBoundingBoxImg(numb: Integer): TRect;
begin
  Result := Rect(0, 0, 0, 0);
  if (numb >= 0) and (numb < i_numb) then
    Result := i_bitmaps[numb].BoundingBox;
end;

function CSprite.LoadFromStream(s: CStream): Boolean;
var
  i: Integer;
begin
  Result := False;
  Clear;
  if s.ReadInteger = 542 then
  begin
    i_w := s.ReadInteger;
    i_h := s.ReadInteger;
    i_bbox.Left := s.ReadInteger;
    i_bbox.Right := s.ReadInteger;
    i_bbox.Bottom := s.ReadInteger;
    i_bbox.Top := s.ReadInteger;
    i_transp := s.ReadBoolean;
    i_smooth := s.ReadBoolean;
    i_preload := s.ReadBoolean;
    i_bboxmode := s.ReadInteger;
    i_colcheck := s.ReadBoolean;
    i_xorig := s.ReadInteger;
    i_yorig := s.ReadInteger;
    i_numb := s.ReadInteger;
    SetLength(i_bitmaps, i_numb);
    for i := 0 to i_numb - 1 do
      i_bitmaps[i] := CBitmap32.CreateFromStream(s);
    CreateMask;
    Result := True;
  end;
end;

destructor CSprite.Destroy;
begin
  Clear;
  inherited Destroy;
end;

end.
