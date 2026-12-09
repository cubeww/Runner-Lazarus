unit Background_Class;

{$mode delphi}

interface

uses
  SysUtils, Classes, Graphics, Support_Stream, Graphics_Bitmap32;

type
  CBackground = class
  public
    i_w: Integer;
    i_h: Integer;
    i_bitmap: CBitmap32;
    i_transp: Boolean;
    i_smooth: Boolean;
    i_preload: Boolean;
    i_tex: Integer;

    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(back: CBackground);
    function GetBitmap24: TBitmap;
    function LoadFromStream(s: CStream): Boolean;

    function LoadGifFromFile(fname: string; transp, smooth: Boolean): Boolean;
    function LoadFromFile(fname: string; transp, smooth, preload, alpha: Boolean): Boolean;
    procedure CreateFromBitmap(bmp: TBitmap; transp, smooth, preload, alpha: Boolean);
    procedure CreateColor(w, h: Integer; col: TColor; preload: Boolean);
    procedure CreateGradient(w, h: Integer; col1, col2: TColor; kind: Integer; preload: Boolean);
    procedure SetAlphaFromBackground(back: CBackground);

    procedure InitTexture;
    procedure FreeTexture;
    function GetTexture: Integer;
    procedure BeginTexParams;
    procedure EndTexParams;

    procedure DrawSimple(x, y: Real);
    procedure Draw(x, y, xscale, yscale, rot: Real; col: LongWord; alpha: Real);
    procedure DrawStretched(x, y, w, h: Real; col: LongWord; alpha: Real);
    procedure DrawPart(left, top, w, h, x, y, xscale, yscale: Real; col: LongWord; alpha: Real);
    procedure DrawGeneral(left, top, w, h, x, y, xscale, yscale, rot: Real;
      c1, c2, c3, c4: LongWord; alpha: Real);
    procedure DrawTiled(x, y, xscale, yscale: Real; htiled, vtiled: Boolean;
      regx, regy, regw, regh: Real; col: LongWord; alpha: Real);

    property width: Integer read i_w write i_w;
    property height: Integer read i_h write i_h;
    property transparent: Boolean read i_transp write i_transp;
    property smooth: Boolean read i_smooth write i_smooth;
    property preload: Boolean read i_preload write i_preload;
    property bitmap: CBitmap32 read i_bitmap write i_bitmap;
    property tex: Integer read i_tex write i_tex;
  end;

implementation

uses
  GL, GIFReader, Graphics_OpenGL, Graphics_SDL, Graphics_Texture, logger;

function CBackground.LoadGifFromFile(fname: string; transp, smooth: Boolean): Boolean;

  function LoadBBBFromGif(gif: TGifImage): CBitmap32;
  begin
    Result := CBitmap32.CreateFromGIF(gif, i_transp, i_smooth);
  end;

var
  reader: TFPReaderGif;
  fs: TFileStream;
  gifImg: TGifImage;
begin
  Result := False;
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
        gifImg := nil;
        reader.InternalRead(fs, gifImg);
        if gifImg = nil then
        begin
          Result := False;
          Exit;
        end;
        i_w := gifImg.Width;
        i_h := gifImg.Height;
        i_bitmap := LoadBBBFromGif(gifImg);
        gifImg.Free;
        Result := True;
      finally
        fs.Free;
      end;
    except
      Result := False;
    end;
  finally
    reader.Free;
  end;
end;

function CBackground.LoadFromFile(fname: string; transp, smooth, preload, alpha: Boolean): Boolean;
var
  pic: TPicture;
begin
  Result := False;
  fname := StringReplace(fname, '\', PathDelim, [rfReplaceAll]);
  fname := ExpandFileName(fname);
  if not FileExists(fname) then
    Exit;

  if CompareText(ExtractFileExt(fname), '.gif') = 0 then
  begin
    Clear;
    i_transp := transp;
    i_smooth := smooth;
    i_preload := preload;
    if not LoadGifFromFile(fname, transp, smooth) then
      Exit;
  end
  else
  begin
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
    i_preload := preload;
    i_w := pic.Width;
    i_h := pic.Height;
    if alpha then
      i_bitmap := CBitmap32.CreateFromBitmap32(pic.Bitmap, False, False)
    else
      i_bitmap := CBitmap32.CreateFromBitmap32(pic.Bitmap, i_transp, i_smooth);
    pic.Free;
  end;

  InitTexture;
  Result := True;
end;

procedure CBackground.CreateFromBitmap(bmp: TBitmap; transp, smooth, preload, alpha: Boolean);
begin
  Clear;
  i_transp := transp;
  i_smooth := smooth;
  i_preload := preload;
  i_w := bmp.Width;
  i_h := bmp.Height;
  if alpha then
    i_bitmap := CBitmap32.CreateFromBitmap32(bmp, i_transp, i_smooth)
  else
    i_bitmap := CBitmap32.CreateFromBitmap(bmp, i_transp, i_smooth);
  InitTexture;
end;

procedure CBackground.CreateColor(w, h: Integer; col: TColor; preload: Boolean);
begin
  Clear;
  i_transp := False;
  i_smooth := False;
  i_preload := preload;
  i_w := w;
  i_h := h;
  i_bitmap := CBitmap32.CreateColor(w, h, col);
  InitTexture;
end;

procedure CBackground.CreateGradient(w, h: Integer; col1, col2: TColor; kind: Integer; preload: Boolean);
begin
  Clear;
  i_transp := False;
  i_smooth := False;
  i_preload := preload;
  i_w := w;
  i_h := h;
  i_bitmap := CBitmap32.CreateGradient(w, h, col1, col2, kind);
  InitTexture;
end;

procedure CBackground.SetAlphaFromBackground(back: CBackground);
begin
  if (i_bitmap <> nil) and (back <> nil) then
    i_bitmap.SetAlphaFromBitmap(back.i_bitmap);
  InitTexture;
end;

procedure CBackground.InitTexture;
begin
  FreeTexture;
  if i_bitmap <> nil then
  begin
    if i_bitmap.surface = nil then
      i_bitmap.surface := Graphics_CreateSDLSurfaceFromWordArray(
        i_bitmap.bits, i_w, i_h, i_transp);
    i_tex := GR_Texture_Create_Direct(i_bitmap);
    if i_tex = -1 then
      Log.LogWarning('Could not init texture', 'CBackground.InitTexture');
    if i_preload then
      GR_Texture_Preload(i_tex);
  end;
end;

procedure CBackground.FreeTexture;
begin
  if i_tex >= 0 then
    GR_Texture_Free(i_tex);
  i_tex := -1;
end;

function CBackground.GetTexture: Integer;
begin
  Result := i_tex;
end;

procedure CBackground.BeginTexParams;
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

procedure CBackground.EndTexParams;
begin
end;

procedure CBackground.DrawSimple(x, y: Real);
begin
  BeginTexParams;
  GR_Texture_Draw_Simple(i_tex, x, y);
  EndTexParams;
end;

procedure CBackground.Draw(x, y, xscale, yscale, rot: Real; col: LongWord; alpha: Real);
begin
  BeginTexParams;
  GR_Texture_Draw(i_tex, 0.0, 0.0, x, y, xscale, yscale,
    rot * Pi / 180.0, TColor(col), alpha);
  EndTexParams;
end;

procedure CBackground.DrawStretched(x, y, w, h: Real; col: LongWord; alpha: Real);
begin
  if (w > 0.0) and (h > 0.0) and (i_w > 0) and (i_h > 0) then
  begin
    BeginTexParams;
    GR_Texture_Draw(i_tex, 0.0, 0.0, x, y, w / i_w, h / i_h,
      0.0, TColor(col), alpha);
    EndTexParams;
  end;
end;

procedure CBackground.DrawPart(left, top, w, h, x, y, xscale, yscale: Real;
  col: LongWord; alpha: Real);
begin
  BeginTexParams;
  GR_Texture_Draw_Part(i_tex, left, top, w, h, x, y, xscale, yscale,
    0.0, TColor(col), alpha);
  EndTexParams;
end;

procedure CBackground.DrawGeneral(left, top, w, h, x, y, xscale, yscale, rot: Real;
  c1, c2, c3, c4: LongWord; alpha: Real);
begin
  BeginTexParams;
  GR_Texture_Draw_Part_Color(i_tex, left, top, w, h, x, y, xscale, yscale,
    rot * Pi / 180.0, TColor(c1), TColor(c2), TColor(c3), TColor(c4), alpha);
  EndTexParams;
end;

procedure CBackground.DrawTiled(x, y, xscale, yscale: Real; htiled, vtiled: Boolean;
  regx, regy, regw, regh: Real; col: LongWord; alpha: Real);
begin
  BeginTexParams;
  GR_Texture_Draw_Tiled(i_tex, 0.0, 0.0, x, y, xscale, yscale,
    htiled, vtiled, regx, regy, regw, regh, TColor(col), alpha);
  EndTexParams;
end;

constructor CBackground.Create;
begin
  inherited Create;
  i_bitmap := nil;
  i_tex := -1;
  Clear;
end;

procedure CBackground.Clear;
begin
  if i_bitmap <> nil then
    i_bitmap.Free;
  i_bitmap := nil;
  i_w := 0;
  i_h := 0;
  i_transp := False;
  i_smooth := False;
  i_preload := False;
  FreeTexture;
  i_tex := -1;
end;

procedure CBackground.Assign(back: CBackground);
begin
  Clear;
  i_w := back.i_w;
  i_h := back.i_h;
  i_transp := back.i_transp;
  i_smooth := back.i_smooth;
  i_preload := back.i_preload;
  if back.i_bitmap <> nil then
    i_bitmap := CBitmap32.CreateDuplicate(back.i_bitmap);
  InitTexture;
end;

function CBackground.GetBitmap24: TBitmap;
begin
  Result := nil;
  if i_bitmap <> nil then
    Result := i_bitmap.CreateBitmap24;
end;

function CBackground.LoadFromStream(s: CStream): Boolean;
begin
  Result := False;
  Clear;
  if s.ReadInteger = 543 then
  begin
    i_w := s.ReadInteger;
    i_h := s.ReadInteger;
    i_transp := s.ReadBoolean;
    i_smooth := s.ReadBoolean;
    i_preload := s.ReadBoolean;
    i_bitmap := nil;
    if s.ReadBoolean then
      i_bitmap := CBitmap32.CreateFromStream(s);
    Result := True;
  end;
end;

destructor CBackground.Destroy;
begin
  Clear;
  inherited Destroy;
end;

end.
