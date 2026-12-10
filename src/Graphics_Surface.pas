unit Graphics_Surface;

{$mode delphi}
{$pointermath on}

interface

uses
  Graphics;

function GR_Surface_Create(w, h: Integer): Integer;
function GR_Surface_Create_Ext(name: string; handle: Integer): Integer;

function GR_Surface_Exists(ind: Integer): Boolean;
procedure GR_Surface_Free(ind: Integer);
procedure GR_Surface_FreeAll;
procedure GR_Surface_FreeTextures;
procedure GR_Surface_RestoreTextures;
function GR_Surface_Get_Width(ind: Integer): Integer;
function GR_Surface_Get_Height(ind: Integer): Integer;
function GR_Surface_Get_Texture(ind: Integer): Integer;
function GR_Surface_Set_Target(ind: Integer): Boolean;
procedure GR_Surface_Set_Current_Target;
procedure GR_Surface_ClipViewPort_ToCurrentSurface(var x, y, w, h: Integer);
function GR_Surface_Reset_Target: Boolean;

procedure GR_Surface_DrawSimple(ind: Integer; x, y: Real);
procedure GR_Surface_Draw(ind: Integer; x, y, xscale, yscale, rot: Real; col: LongWord; alpha: Real);
procedure GR_Surface_DrawStretched(ind: Integer; x, y, w, h: Real; col: LongWord; alpha: Real);
procedure GR_Surface_DrawPart(ind: Integer; left, top, w, h, x, y, xscale, yscale: Real; col: LongWord; alpha: Real);
procedure GR_Surface_DrawGeneral(ind: Integer; left, top, w, h, x, y, xscale, yscale, rot: Real; col1, col2, col3, col4: LongWord; alpha: Real);
procedure GR_Surface_DrawTiled(ind: Integer; x, y, xscale, yscale: Real; htile, vtile: Boolean; rx, ry, rw, rh: Real; col: LongWord; alpha: Real);

function GR_Surface_Screenshot_Part(ind, x, y, w, h: Integer): TBitmap;
function GR_Surface_Screenshot_Full(ind: Integer): TBitmap;
function GR_Surface_GetPixel(ind, x, y: Integer): TColor;
procedure GR_Surface_Copy_Part(dest, x, y, src, left, top, w, h: Integer);
procedure GR_Surface_Copy(dest, x, y, src: Integer);

implementation

uses
  SysUtils, GraphType, logger,
  Graphics_OpenGL, Graphics_SDL, Graphics_Texture;

type
  RSurface = record
    tex: Integer;
    w: Integer;
    h: Integer;
    used: Boolean;
  end;

var
  Surf_Numb: Integer = 0;
  DefaultTarget: Integer = -1;
  CurrentTarget: Integer = -1;
  Surf_Surfaces: array of RSurface;

function GR_Surface_Create(w, h: Integer): Integer;
var
  i: Integer;
begin
  Result := -1;
  try
    i := 0;
    while (i < Surf_Numb) and Surf_Surfaces[i].used do
      Inc(i);
    if i = Surf_Numb then
    begin
      SetLength(Surf_Surfaces, Surf_Numb + 1);
      Inc(Surf_Numb);
      Surf_Surfaces[i].used := False;
    end;

    Surf_Surfaces[i].tex := GR_Texture_Create_Empty(w, h, True);
    if Surf_Surfaces[i].tex < 0 then
    begin
      Result := -1;
      Exit;
    end;

    Surf_Surfaces[i].w := w;
    Surf_Surfaces[i].h := h;
    Surf_Surfaces[i].used := True;
    Result := i;
  except
    on E: Exception do
    begin
      Log.LogError(Format('Width : %d. Height : %d. Error - %s', [w, h, E.Message]), 'GR_Surface_Create');
      Result := -1;
    end;
  end;
end;

function GR_Surface_Create_Ext(name: string; handle: Integer): Integer;
begin
  Result := -1;
end;

function GR_Surface_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < Surf_Numb) and Surf_Surfaces[ind].used;
end;

procedure GR_Surface_Free(ind: Integer);
begin
  if GR_Surface_Exists(ind) then
  begin
    if CurrentTarget = ind then
      GR_Surface_Reset_Target;
    GR_Texture_Free(Surf_Surfaces[ind].tex);
    Surf_Surfaces[ind].tex := -1;
    Surf_Surfaces[ind].used := False;
  end;
end;

procedure GR_Surface_FreeAll;
var
  i: Integer;
begin
  for i := 0 to Surf_Numb - 1 do
    GR_Surface_Free(i);
end;

procedure GR_Surface_FreeTextures;
var
  i: Integer;
begin
  for i := 0 to Surf_Numb - 1 do
  begin
    if Surf_Surfaces[i].tex >= 0 then
    begin
      GR_Texture_Free(Surf_Surfaces[i].tex);
      Surf_Surfaces[i].tex := -1;
    end;
  end;
end;

procedure GR_Surface_RestoreTextures;
var
  i: Integer;
begin
  for i := 0 to Surf_Numb - 1 do
  begin
    if Surf_Surfaces[i].used then
      Surf_Surfaces[i].tex := GR_Texture_Create_Empty(Surf_Surfaces[i].w, Surf_Surfaces[i].h, True);
  end;
end;

function GR_Surface_Get_Width(ind: Integer): Integer;
begin
  Result := -1;
  if GR_Surface_Exists(ind) then
    Result := Surf_Surfaces[ind].w;
end;

function GR_Surface_Get_Height(ind: Integer): Integer;
begin
  Result := -1;
  if GR_Surface_Exists(ind) then
    Result := Surf_Surfaces[ind].h;
end;

function GR_Surface_Get_Texture(ind: Integer): Integer;
begin
  Result := -1;
  if GR_Surface_Exists(ind) then
    Result := Surf_Surfaces[ind].tex;
end;

function GR_Surface_Set_Target(ind: Integer): Boolean;
begin
  Result := False;
  if not GR_Surface_Exists(ind) then
    Exit;
  if ind = CurrentTarget then
  begin
    Result := True;
    Exit;
  end;

  DefaultTarget := GR_D3D_GetRenderTarget;
  if CurrentTarget >= 0 then
    GR_Surface_Reset_Target;

  GR_D3D_SetRenderTarget(Surf_Surfaces[ind].tex);
  GR_D3D_Set_View_Port(0, 0, Surf_Surfaces[ind].w, Surf_Surfaces[ind].h);
  GR_D3D_Set_View_Area(0, 0, Surf_Surfaces[ind].w, Surf_Surfaces[ind].h, 0);
  CurrentTarget := ind;
  Result := True;
end;

procedure GR_Surface_Set_Current_Target;
var
  rw, rh: Integer;
begin
  if CurrentTarget = -1 then
  begin
    GR_D3D_SetRenderTarget(-1);
    GR_D3D_Get_Region(rw, rh);
    GR_D3D_Set_View_Port(0, 0, rw, rh);
    GR_D3D_Set_View_Area(0, 0, rw, rh, 0);
  end
  else
  begin
    GR_D3D_SetRenderTarget(Surf_Surfaces[CurrentTarget].tex);
    GR_D3D_Set_View_Port(0, 0, Surf_Surfaces[CurrentTarget].w, Surf_Surfaces[CurrentTarget].h);
    GR_D3D_Set_View_Area(0, 0, Surf_Surfaces[CurrentTarget].w, Surf_Surfaces[CurrentTarget].h, 0);
  end;
end;

procedure GR_Surface_ClipViewPort_ToCurrentSurface(var x, y, w, h: Integer);
begin
  if CurrentTarget <> -1 then
  begin
    if w > Surf_Surfaces[CurrentTarget].w then
      w := Surf_Surfaces[CurrentTarget].w;
    if h > Surf_Surfaces[CurrentTarget].h then
      h := Surf_Surfaces[CurrentTarget].h;
    if x > Surf_Surfaces[CurrentTarget].w then
      x := Surf_Surfaces[CurrentTarget].w;
    if y > Surf_Surfaces[CurrentTarget].h then
      y := Surf_Surfaces[CurrentTarget].h;
  end;
end;

function GR_Surface_Reset_Target: Boolean;
var
  rw, rh: Integer;
begin
  Result := False;
  if GR_D3D_SetRenderTarget(-1) then
  begin
    GR_D3D_Get_Region(rw, rh);
    GR_D3D_Set_View_Port(0, 0, rw, rh);
    GR_D3D_Set_View_Area(0, 0, rw, rh, 0);
    DefaultTarget := -1;
    CurrentTarget := -1;
    Result := True;
  end;
end;

procedure GR_Surface_DrawSimple(ind: Integer; x, y: Real);
begin
  if GR_Surface_Exists(ind) then
    GR_Texture_Draw_Simple(Surf_Surfaces[ind].tex, x, y);
end;

procedure GR_Surface_Draw(ind: Integer; x, y, xscale, yscale, rot: Real; col: LongWord; alpha: Real);
begin
  if GR_Surface_Exists(ind) then
    GR_Texture_Draw(Surf_Surfaces[ind].tex, 0, 0, x, y, xscale, yscale, rot * Pi / 180.0, TColor(col), alpha);
end;

procedure GR_Surface_DrawStretched(ind: Integer; x, y, w, h: Real; col: LongWord; alpha: Real);
begin
  if GR_Surface_Exists(ind) and (w > 0.0) and (h > 0.0) and
     (Surf_Surfaces[ind].w > 0) and (Surf_Surfaces[ind].h > 0) then
    GR_Texture_Draw(
      Surf_Surfaces[ind].tex, 0, 0, x, y,
      w / Surf_Surfaces[ind].w, h / Surf_Surfaces[ind].h,
      0.0, TColor(col), alpha);
end;

procedure GR_Surface_DrawPart(ind: Integer; left, top, w, h, x, y, xscale, yscale: Real; col: LongWord; alpha: Real);
begin
  if GR_Surface_Exists(ind) then
    GR_Texture_Draw_Part(Surf_Surfaces[ind].tex, left, top, w, h, x, y, xscale, yscale, 0.0, TColor(col), alpha);
end;

procedure GR_Surface_DrawGeneral(ind: Integer; left, top, w, h, x, y, xscale, yscale, rot: Real; col1, col2, col3, col4: LongWord; alpha: Real);
begin
  if GR_Surface_Exists(ind) then
    GR_Texture_Draw_Part_Color(
      Surf_Surfaces[ind].tex, left, top, w, h, x, y, xscale, yscale, rot * Pi / 180.0,
      TColor(col1), TColor(col2), TColor(col3), TColor(col4), alpha);
end;

procedure GR_Surface_DrawTiled(ind: Integer; x, y, xscale, yscale: Real; htile, vtile: Boolean; rx, ry, rw, rh: Real; col: LongWord; alpha: Real);
begin
  if GR_Surface_Exists(ind) then
    GR_Texture_Draw_Tiled(
      Surf_Surfaces[ind].tex, 0, 0, x, y, xscale, yscale,
      htile, vtile, rx, ry, rw, rh, TColor(col), alpha);
end;

function GR_Surface_Screenshot_Part(ind, x, y, w, h: Integer): TBitmap;
begin
  Result := nil;
  if not GR_Surface_Exists(ind) then
    Exit;
  if x < 0 then
  begin
    w := w + x;
    x := 0;
  end;
  if y < 0 then
  begin
    h := h + y;
    y := 0;
  end;
  if x + w > Surf_Surfaces[ind].w then
    w := Surf_Surfaces[ind].w - x;
  if y + h > Surf_Surfaces[ind].h then
    h := Surf_Surfaces[ind].h - y;
  if (w > 0) and (h > 0) then
  begin
    GR_D3D_SetRenderTarget(Surf_Surfaces[ind].tex);
    Result := Graphics_Screenshot_SDL(x, y, w, h);
    GR_D3D_SetRenderTarget(-1);
  end;
end;

function GR_Surface_Screenshot_Full(ind: Integer): TBitmap;
begin
  Result := nil;
  if GR_Surface_Exists(ind) then
    Result := GR_Surface_Screenshot_Part(ind, 0, 0, Surf_Surfaces[ind].w, Surf_Surfaces[ind].h);
end;

function GR_Surface_GetPixel(ind, x, y: Integer): TColor;
var
  bmp: TBitmap;
  rawImg: TRawImage;
  p: PByte;
begin
  Result := 0;
  if not GR_Surface_Exists(ind) then
    Exit;
  bmp := GR_Surface_Screenshot_Part(ind, x, Surf_Surfaces[ind].h - y, 1, 1);
  if bmp <> nil then
  begin
    bmp.BeginUpdate(False);
    rawImg := bmp.RawImage;
    p := rawImg.Data;
    Result := TColor(p[1] or (p[2] shl 8) or (p[3] shl 16));
    bmp.EndUpdate(False);
    bmp.Free;
  end;
end;

procedure GR_Surface_Copy_Part(dest, x, y, src, left, top, w, h: Integer);
begin
end;

procedure GR_Surface_Copy(dest, x, y, src: Integer);
begin
end;

end.
