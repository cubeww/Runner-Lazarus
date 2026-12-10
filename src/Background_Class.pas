unit Background_Class;

{$mode delphi}

interface

uses
  SysUtils, Classes, Graphics, Support_Stream, Graphics_Bitmap32;

type
  CBackground = class
  public
    i_bitmap: CBitmap32;
    i_tex: Integer;

    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(back: CBackground);
    function GetWidth: Integer;
    function GetHeight: Integer;
    function GetBitmap24: TBitmap;
    function LoadFromStream(s: CStream): Boolean;
    function LoadFromBackgroundFile(fname: string): Boolean;
    function LoadFromFile(fname: string; removeback, smooth: Boolean): Boolean;
    procedure CreateFromBitmap(bmp: TBitmap; removeback, smooth: Boolean);
    procedure CreateColor(w, h: Integer; col: TColor);
    procedure CreateGradient(w, h: Integer; col1, col2: TColor; kind: Integer);
    procedure SetAlphaFromBackground(back: CBackground);
    procedure SaveToFile(fname: string);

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

    property i_w: Integer read GetWidth;
    property i_h: Integer read GetHeight;
    property width: Integer read GetWidth;
    property height: Integer read GetHeight;
    property bitmap: CBitmap32 read i_bitmap write i_bitmap;
    property tex: Integer read i_tex write i_tex;
  end;

implementation

uses
  GL, sdl, Graphics_OpenGL, Graphics_SDL, Graphics_Texture, logger;

function CBackground.GetWidth: Integer;
begin
  if (i_bitmap <> nil) and i_bitmap.exist then
    Result := i_bitmap.width
  else
    Result := 0;
end;

function CBackground.GetHeight: Integer;
begin
  if (i_bitmap <> nil) and i_bitmap.exist then
    Result := i_bitmap.height
  else
    Result := 0;
end;

function CBackground.LoadFromBackgroundFile(fname: string): Boolean;
var
  fs, sc: CStream;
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
          if sc.ReadInteger = 710 then
          begin
            // Skip tileset editor properties (1 bool + 6 ints)
            sc.ReadBoolean;
            sc.ReadInteger;
            sc.ReadInteger;
            sc.ReadInteger;
            sc.ReadInteger;
            sc.ReadInteger;
            sc.ReadInteger;
            i_bitmap := CBitmap32.CreateFromStream(sc);
            if i_bitmap <> nil then
              i_bitmap.ImproveBoundary;
            InitTexture;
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

function CBackground.LoadFromFile(fname: string; removeback, smooth: Boolean): Boolean;
var
  bmp: CBitmap32;
begin
  Result := False;
  fname := StringReplace(fname, '\', PathDelim, [rfReplaceAll]);
  fname := ExpandFileName(fname);
  if not FileExists(fname) then
    Exit;

  bmp := CBitmap32.CreateFromImageFile(fname, removeback, smooth);
  if not bmp.exist then
  begin
    bmp.Free;
    Exit;
  end;

  Clear;
  i_bitmap := bmp;
  InitTexture;
  Result := True;
end;

procedure CBackground.CreateFromBitmap(bmp: TBitmap; removeback, smooth: Boolean);
begin
  Clear;
  i_bitmap := CBitmap32.CreateFromBitmap32(bmp, removeback, smooth);
  InitTexture;
end;

procedure CBackground.CreateColor(w, h: Integer; col: TColor);
begin
  Clear;
  i_bitmap := CBitmap32.CreateColor(w, h, col);
  InitTexture;
end;

procedure CBackground.CreateGradient(w, h: Integer; col1, col2: TColor; kind: Integer);
begin
  Clear;
  i_bitmap := CBitmap32.CreateGradient(w, h, col1, col2, kind);
  InitTexture;
end;

procedure CBackground.SetAlphaFromBackground(back: CBackground);
begin
  if (i_bitmap <> nil) and (back <> nil) then
    i_bitmap.SetAlphaFromBitmap(back.i_bitmap);
  InitTexture;
end;

procedure CBackground.SaveToFile(fname: string);
begin
  if i_bitmap <> nil then
    i_bitmap.SaveToFile(fname);
end;

procedure CBackground.InitTexture;
begin
  FreeTexture;
  if (i_bitmap <> nil) and i_bitmap.exist then
  begin
    if i_bitmap.surface <> nil then
    begin
      SDL_FreeSurface(i_bitmap.surface);
      i_bitmap.surface := nil;
    end;
    i_bitmap.surface := Graphics_CreateSDLSurfaceFromWordArray(
      i_bitmap.bits, i_bitmap.width, i_bitmap.height, True);
    i_tex := GR_Texture_Create_Direct(i_bitmap);
    if i_tex = -1 then
      Log.LogWarning('Could not init texture', 'CBackground.InitTexture');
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
  GR_D3D_Set_Texture_Interpolation(GR_D3D_Get_Texture_Interpolation);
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
var
  bw, bh: Integer;
begin
  bw := GetWidth;
  bh := GetHeight;
  if (w > 0.0) and (h > 0.0) and (bw > 0) and (bh > 0) then
  begin
    BeginTexParams;
    GR_Texture_Draw(i_tex, 0.0, 0.0, x, y, w / bw, h / bh,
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
  FreeTexture;
  i_tex := -1;
end;

procedure CBackground.Assign(back: CBackground);
begin
  Clear;
  if (back <> nil) and (back.i_bitmap <> nil) then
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
  if s.ReadInteger = 710 then
  begin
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
