unit Graphics_Surface;

{$mode delphi}
{$pointermath on}

interface

uses
  Windows, Graphics;

function GR_Surface_Create(w, h: Integer): Integer;
function GR_Surface_Create_Ext(name: string; handle: Integer): Integer;

function GR_Surface_Exists(ind: Integer): Boolean;
procedure GR_Surface_Free(ind: Integer);
procedure GR_Surface_FreeAll;
procedure GR_Surface_Update;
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
  SysUtils, Classes, GraphType,
  Direct3D8, Graphics_Direct3D, Graphics_Texture;

type
  RSurface = record
    tex: Integer;
    w: Integer;
    h: Integer;
    used: Boolean;
    depthSurf: IDirect3DSurface8;
  end;

  ROldDepthBuffer = record
    surf: IDirect3DSurface8;
    countdown: Integer;
  end;

var
  Surf_Numb: Integer = 0;
  DefaultTarget: IDirect3DSurface8 = nil;
  DefaultDepth: IDirect3DSurface8 = nil;
  CurrentTarget: Integer = -1;
  Surf_Surfaces: array of RSurface;
  OldDepthBuffers: array of ROldDepthBuffer;

function NextPow2Min4(v: Integer): Integer;
begin
  Result := 4;
  while Result < v do
    Result := Result * 2;
end;

function GR_Surface_Create(w, h: Integer): Integer;
var
  i, dw, dh: Integer;
  hr: HResult;
begin
  Result := -1;
  if (GR_D3D_Device = nil) or (w <= 0) or (h <= 0) then Exit;

  i := 0;
  while (i < Surf_Numb) and Surf_Surfaces[i].used do
    Inc(i);
  if i = Surf_Numb then
  begin
    SetLength(Surf_Surfaces, Surf_Numb + 1);
    Surf_Surfaces[i].tex := -1;
    Surf_Surfaces[i].used := False;
    Surf_Surfaces[i].depthSurf := nil;
    Inc(Surf_Numb);
  end;

  Surf_Surfaces[i].tex := GR_Texture_Create_Empty(w, h, True);
  if Surf_Surfaces[i].tex < 0 then
    Exit;

  dw := NextPow2Min4(w);
  dh := NextPow2Min4(h);
  Surf_Surfaces[i].depthSurf := nil;
  hr := GR_D3D_Device.CreateDepthStencilSurface(UINT(dw), UINT(dh), D3DFMT_D24S8, D3DMULTISAMPLE_NONE, Surf_Surfaces[i].depthSurf);
  if Failed(hr) then
    hr := GR_D3D_Device.CreateDepthStencilSurface(UINT(dw), UINT(dh), D3DFMT_D16, D3DMULTISAMPLE_NONE, Surf_Surfaces[i].depthSurf);
  if Failed(hr) then
  begin
    GR_Texture_Free(Surf_Surfaces[i].tex);
    Surf_Surfaces[i].tex := -1;
    Exit;
  end;

  Surf_Surfaces[i].w := w;
  Surf_Surfaces[i].h := h;
  Surf_Surfaces[i].used := True;
  Result := i;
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
var
  n: Integer;
begin
  if GR_Surface_Exists(ind) then
  begin
    if CurrentTarget = ind then
      GR_Surface_Reset_Target;
    if Surf_Surfaces[ind].depthSurf <> nil then
    begin
      n := Length(OldDepthBuffers);
      SetLength(OldDepthBuffers, n + 1);
      OldDepthBuffers[n].surf := Surf_Surfaces[ind].depthSurf;
      OldDepthBuffers[n].countdown := 60;
      Surf_Surfaces[ind].depthSurf := nil;
    end;
    GR_Texture_Free(Surf_Surfaces[ind].tex);
    Surf_Surfaces[ind].tex := -1;
    Surf_Surfaces[ind].used := False;
  end;
end;

procedure GR_Surface_Update;
var
  i, dst: Integer;
begin
  dst := 0;
  for i := 0 to High(OldDepthBuffers) do
  begin
    Dec(OldDepthBuffers[i].countdown);
    if OldDepthBuffers[i].countdown <= 0 then
      OldDepthBuffers[i].surf := nil
    else
    begin
      if dst <> i then
        OldDepthBuffers[dst] := OldDepthBuffers[i];
      Inc(dst);
    end;
  end;
  if dst <> Length(OldDepthBuffers) then
    SetLength(OldDepthBuffers, dst);
end;

procedure GR_Surface_FreeAll;
var
  i: Integer;
begin
  for i := 0 to Surf_Numb - 1 do
    GR_Surface_Free(i);
  { Flush deferred depth buffers immediately (required before D3D8 Device.Reset) }
  for i := 0 to High(OldDepthBuffers) do
    OldDepthBuffers[i].surf := nil;
  SetLength(OldDepthBuffers, 0);
  DefaultTarget := nil;
  DefaultDepth := nil;
  CurrentTarget := -1;
end;

procedure GR_Surface_FreeTextures;
begin
  GR_Surface_FreeAll;
end;

procedure GR_Surface_RestoreTextures;
begin
end;

function GR_Surface_Get_Width(ind: Integer): Integer;
begin
  if GR_Surface_Exists(ind) then
    Result := Surf_Surfaces[ind].w
  else
    Result := -1;
end;

function GR_Surface_Get_Height(ind: Integer): Integer;
begin
  if GR_Surface_Exists(ind) then
    Result := Surf_Surfaces[ind].h
  else
    Result := -1;
end;

function GR_Surface_Get_Texture(ind: Integer): Integer;
begin
  if GR_Surface_Exists(ind) then
    Result := Surf_Surfaces[ind].tex
  else
    Result := -1;
end;

function GR_Surface_Set_Target(ind: Integer): Boolean;
var
  surf: IDirect3DSurface8;
begin
  Result := False;
  if (GR_D3D_Device = nil) or (not GR_Surface_Exists(ind)) then Exit;
  if CurrentTarget = ind then
  begin
    Result := True;
    Exit;
  end;

  surf := nil;
  if not GR_Texture_Get_Surface(Surf_Surfaces[ind].tex, surf) then Exit;

  if CurrentTarget >= 0 then
    GR_Surface_Reset_Target;

  DefaultTarget := nil;
  DefaultDepth := nil;
  if Failed(GR_D3D_Device.GetRenderTarget(DefaultTarget)) then Exit;
  if Failed(GR_D3D_Device.GetDepthStencilSurface(DefaultDepth)) then
  begin
    DefaultTarget := nil;
    Exit;
  end;

  if Succeeded(GR_D3D_Device.SetRenderTarget(surf, Surf_Surfaces[ind].depthSurf)) then
  begin
    GR_D3D_Set_View_Port(0, 0, Surf_Surfaces[ind].w, Surf_Surfaces[ind].h);
    GR_D3D_Set_View_Area(0.0, 0.0, Surf_Surfaces[ind].w, Surf_Surfaces[ind].h, 0.0);
    CurrentTarget := ind;
    Result := True;
  end;
end;

procedure GR_Surface_Set_Current_Target;
begin
  { Direct3D 8 maintains active render target automatically across BeginScene }
end;

procedure GR_Surface_ClipViewPort_ToCurrentSurface(var x, y, w, h: Integer);
var
  sw, sh: Integer;
begin
  if CurrentTarget >= 0 then
  begin
    sw := Surf_Surfaces[CurrentTarget].w;
    sh := Surf_Surfaces[CurrentTarget].h;
    if x < 0 then x := 0;
    if y < 0 then y := 0;
    if x + w > sw then w := sw - x;
    if y + h > sh then h := sh - y;
    if w < 1 then w := 1;
    if h < 1 then h := 1;
  end;
end;

function GR_Surface_Reset_Target: Boolean;
var
  rw, rh: Integer;
begin
  Result := False;
  if (GR_D3D_Device = nil) or (DefaultTarget = nil) then Exit;
  if Succeeded(GR_D3D_Device.SetRenderTarget(DefaultTarget, DefaultDepth)) then
  begin
    rw := 0;
    rh := 0;
    GR_D3D_Get_Region(rw, rh);
    GR_D3D_Set_View_Port(0, 0, rw, rh);
    GR_D3D_Set_View_Area(0.0, 0.0, rw, rh, 0.0);
    DefaultTarget := nil;
    DefaultDepth := nil;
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
    GR_Texture_Draw(Surf_Surfaces[ind].tex, 0.0, 0.0, x, y, xscale, yscale, rot * Pi / 180.0, TColor(col), alpha);
end;

procedure GR_Surface_DrawStretched(ind: Integer; x, y, w, h: Real; col: LongWord; alpha: Real);
begin
  if GR_Surface_Exists(ind) and (w > 0.0) and (h > 0.0) and (Surf_Surfaces[ind].w > 0) and (Surf_Surfaces[ind].h > 0) then
    GR_Texture_Draw(Surf_Surfaces[ind].tex, 0.0, 0.0, x, y, w / Surf_Surfaces[ind].w, h / Surf_Surfaces[ind].h, 0.0, TColor(col), alpha);
end;

procedure GR_Surface_DrawPart(ind: Integer; left, top, w, h, x, y, xscale, yscale: Real; col: LongWord; alpha: Real);
begin
  if GR_Surface_Exists(ind) then
    GR_Texture_Draw_Part(Surf_Surfaces[ind].tex, left, top, w, h, x, y, xscale, yscale, 0.0, TColor(col), alpha);
end;

procedure GR_Surface_DrawGeneral(ind: Integer; left, top, w, h, x, y, xscale, yscale, rot: Real;
  col1, col2, col3, col4: LongWord; alpha: Real);
begin
  if GR_Surface_Exists(ind) then
    GR_Texture_Draw_Part_Color(Surf_Surfaces[ind].tex, left, top, w, h, x, y, xscale, yscale, rot * Pi / 180.0,
      TColor(col1), TColor(col2), TColor(col3), TColor(col4), alpha);
end;

procedure GR_Surface_DrawTiled(ind: Integer; x, y, xscale, yscale: Real; htile, vtile: Boolean;
  rx, ry, rw, rh: Real; col: LongWord; alpha: Real);
begin
  if GR_Surface_Exists(ind) then
    GR_Texture_Draw_Tiled(Surf_Surfaces[ind].tex, 0.0, 0.0, x, y, xscale, yscale, htile, vtile, rx, ry, rw, rh, TColor(col), alpha);
end;

function GR_Surface_Screenshot_Part(ind, x, y, w, h: Integer): TBitmap;
var
  pSrc, pDst: IDirect3DSurface8;
  srcRect: TRect;
  dstPt: TPoint;
  locked: TD3DLockedRect;
  rawImg: TRawImage;
  row: Integer;
  pSrcRow, pDstRow: PByte;
begin
  Result := nil;
  if (GR_D3D_Device = nil) or (not GR_Surface_Exists(ind)) then Exit;

  if x < 0 then x := 0;
  if y < 0 then y := 0;
  if x + w > Surf_Surfaces[ind].w then w := Surf_Surfaces[ind].w - x;
  if y + h > Surf_Surfaces[ind].h then h := Surf_Surfaces[ind].h - y;
  if (w <= 0) or (h <= 0) then Exit;

  pDst := nil;
  if Failed(GR_D3D_Device.CreateImageSurface(UINT(w), UINT(h), D3DFMT_A8R8G8B8, pDst)) then Exit;
  pSrc := nil;
  if not GR_Texture_Get_Surface(Surf_Surfaces[ind].tex, pSrc) then Exit;

  srcRect := Rect(x, y, x + w, y + h);
  dstPt := Point(0, 0);
  if Failed(GR_D3D_Device.CopyRects(pSrc, @srcRect, 1, pDst, @dstPt)) then Exit;

  FillChar(locked, SizeOf(locked), 0);
  if Failed(pDst.LockRect(locked, nil, D3DLOCK_READONLY)) then Exit;
  try
    rawImg.Init;
    rawImg.Description.Init_BPP32_B8G8R8A8_BIO_TTB(w, h);
    rawImg.CreateData(True);
    for row := 0 to h - 1 do
    begin
      pSrcRow := PByte(locked.pBits) + row * locked.Pitch;
      pDstRow := rawImg.GetLineStart(row);
      Move(pSrcRow^, pDstRow^, w * 4);
    end;
    Result := TBitmap.Create;
    Result.LoadFromRawImage(rawImg, True);
  finally
    pDst.UnlockRect;
  end;
end;

function GR_Surface_Screenshot_Full(ind: Integer): TBitmap;
begin
  Result := nil;
  if (GR_D3D_Device <> nil) and GR_Surface_Exists(ind) then
    Result := GR_Surface_Screenshot_Part(ind, 0, 0, Surf_Surfaces[ind].w, Surf_Surfaces[ind].h);
end;

function GR_Surface_GetPixel(ind, x, y: Integer): TColor;
var
  bmp: TBitmap;
begin
  Result := 0;
  bmp := GR_Surface_Screenshot_Part(ind, x, y, 1, 1);
  if bmp <> nil then
  begin
    try
      Result := bmp.Canvas.Pixels[0, 0];
    finally
      bmp.Free;
    end;
  end;
end;

procedure GR_Surface_Copy_Part(dest, x, y, src, left, top, w, h: Integer);
var
  pSrc, pDst: IDirect3DSurface8;
  srcRect: TRect;
  dstPt: TPoint;
begin
  if (GR_D3D_Device = nil) or (not GR_Surface_Exists(dest)) or (not GR_Surface_Exists(src)) then Exit;

  if left < 0 then
  begin
    x := x - left;
    w := w + left;
    left := 0;
  end;
  if top < 0 then
  begin
    y := y - top;
    h := h + top;
    top := 0;
  end;
  if left + w > Surf_Surfaces[src].w then w := Surf_Surfaces[src].w - left;
  if top + h > Surf_Surfaces[src].h then h := Surf_Surfaces[src].h - top;
  if x < 0 then
  begin
    left := left - x;
    w := w + x;
    x := 0;
  end;
  if y < 0 then
  begin
    top := top - y;
    h := h + y;
    y := 0;
  end;
  if x + w > Surf_Surfaces[dest].w then w := Surf_Surfaces[dest].w - x;
  if y + h > Surf_Surfaces[dest].h then h := Surf_Surfaces[dest].h - y;

  if (w > 0) and (h > 0) then
  begin
    srcRect := Rect(left, top, left + w, top + h);
    dstPt := Point(x, y);
    pSrc := nil;
    pDst := nil;
    if GR_Texture_Get_Surface(Surf_Surfaces[src].tex, pSrc) and
       GR_Texture_Get_Surface(Surf_Surfaces[dest].tex, pDst) then
      GR_D3D_Device.CopyRects(pSrc, @srcRect, 1, pDst, @dstPt);
  end;
end;

procedure GR_Surface_Copy(dest, x, y, src: Integer);
begin
  if (GR_D3D_Device <> nil) and GR_Surface_Exists(dest) and GR_Surface_Exists(src) then
    GR_Surface_Copy_Part(dest, x, y, src, 0, 0, Surf_Surfaces[src].w, Surf_Surfaces[src].h);
end;

finalization
  GR_Surface_FreeAll;

end.
