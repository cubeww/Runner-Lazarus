unit Graphics_Texture;

{$mode delphi}
{$pointermath on}

interface

uses
  Windows, Graphics, Direct3D8, Graphics_Bitmap32;

type
  RTexture = record
    tex: IDirect3DTexture8;
    w: Integer;
    h: Integer;
    texW: Integer;
    texH: Integer;
    used: Boolean;
  end;

function GetPowerOf2(val: Integer): Integer;

function GR_Texture_Create_Empty(w, h: Integer; renderTarget: Boolean): Integer;
function GR_Texture_Create_And_Fill(w, h: Integer; bits: PDWordArray): Integer;
function GR_Texture_Fill(ind: Integer; data: PDWordArray): Boolean;
procedure GR_Texture_Init;
function GR_Is_Texture_Inited: Boolean;
function GR_Texture_Exists(ind: Integer): Boolean;
function GR_Texture_Create_Direct(bmp: CBitmap32): Integer;
function GR_Texture_Create_Bytes(w, h: Integer; const bytes: array of Byte): Integer;
procedure GR_Texture_Free(ind: Integer);
function GR_Texture_Get_Width(ind: Integer): Real;
function GR_Texture_Get_Height(ind: Integer): Real;
function GR_Texture_Get_ActualWidth(ind: Integer): Real;
function GR_Texture_Get_ActualHeight(ind: Integer): Real;
procedure GR_Texture_Preload(ind: Integer);
procedure GR_Texture_Set_Priority(ind, prio: Integer);
procedure GR_Texture_Set(ind: Integer);
function GR_Texture_Get_Surface(ind: Integer; out surf: IDirect3DSurface8): Boolean;

procedure GR_Texture_Draw_Simple(ind: Integer; x, y: Real);
procedure GR_Texture_Draw(ind: Integer; xorig, yorig, x, y, xscale, yscale, rot: Real; col: TColor; alpha: Real);
procedure GR_Texture_Draw_Pos(ind: Integer; x1, y1, x2, y2, x3, y3, x4, y4, alpha: Real);
procedure GR_Texture_Draw_Part(ind: Integer; left, top, width, height, x, y, xscale, yscale, rot: Real; col: TColor; alpha: Real);
procedure GR_Texture_Draw_Part_Color(ind: Integer; left, top, width, height, x, y, xscale, yscale, rot: Real; col1, col2, col3, col4: TColor; alpha: Real);
procedure GR_Texture_Draw_Tiled(ind: Integer; xorig, yorig, x, y, xscale, yscale: Real; htile, vtile: Boolean; rx, ry, rw, rh: Real; col: TColor; alpha: Real);

implementation

uses
  SysUtils, Math,
  Graphics_3D, Graphics_Direct3D, Graphics_Support;

const
  D3DFVF_TEX2D = D3DFVF_XYZ or D3DFVF_DIFFUSE or D3DFVF_TEX1; { 322 }

type
  TTexVertex = packed record
    x, y, z: Single;
    col: TD3DColor;
    u, v: Single;
  end;

var
  Tex_Numb: Integer = 0;
  Tex_Inited: Boolean = False;
  Tex_Textures: array of RTexture;
  VVV: array[0..3] of TTexVertex;

function GetPowerOf2(val: Integer): Integer;
begin
  Result := 1;
  while Result < val do
    Result := Result * 2;
end;

procedure GR_Texture_Init;
var
  i: Integer;
begin
  for i := 0 to Tex_Numb - 1 do
    Tex_Textures[i].tex := nil;
  SetLength(Tex_Textures, 0);
  Tex_Numb := 0;
  Tex_Inited := True;
end;

function GR_Is_Texture_Inited: Boolean;
begin
  Result := Tex_Inited;
end;

function GR_Texture_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < Tex_Numb) and Tex_Textures[ind].used;
end;

function GR_Texture_Create_Empty(w, h: Integer; renderTarget: Boolean): Integer;
var
  i: Integer;
  tw, th, mips: UINT;
  usage, fmt, pool: DWORD;
begin
  Result := -1;
  if (GR_D3D_Device = nil) or (w <= 0) or (h <= 0) then Exit;

  i := 0;
  while (i < Tex_Numb) and Tex_Textures[i].used do
    Inc(i);
  if i = Tex_Numb then
  begin
    SetLength(Tex_Textures, Tex_Numb + 1);
    Tex_Textures[i].tex := nil;
    Tex_Textures[i].used := False;
    Inc(Tex_Numb);
  end;

  tw := UINT(w);
  th := UINT(h);
  mips := 1;
  if renderTarget then
  begin
    usage := D3DUSAGE_RENDERTARGET;
    pool := D3DPOOL_DEFAULT;
  end
  else
  begin
    usage := 0;
    pool := D3DPOOL_MANAGED;
  end;
  fmt := D3DFMT_A8R8G8B8;

  if Failed(D3DXCheckTextureRequirements(GR_D3D_Device, tw, th, mips, usage, fmt, pool)) then
    Exit;

  Tex_Textures[i].tex := nil;
  if Failed(D3DXCreateTexture(GR_D3D_Device, tw, th, 1, usage, D3DFMT_A8R8G8B8, pool, Tex_Textures[i].tex)) then
    Exit;

  Tex_Textures[i].used := True;
  Tex_Textures[i].w := w;
  Tex_Textures[i].h := h;
  Tex_Textures[i].texW := Integer(tw);
  Tex_Textures[i].texH := Integer(th);
  Result := i;
end;

function GR_Texture_Fill(ind: Integer; data: PDWordArray): Boolean;
var
  locked: TD3DLockedRect;
  y, copyW, copyH, tw, th: Integer;
  pDstRow, pSrcRow: PByte;
begin
  Result := False;
  if (not GR_Texture_Exists(ind)) or (Tex_Textures[ind].tex = nil) or (data = nil) then
    Exit;

  FillChar(locked, SizeOf(locked), 0);
  if Failed(Tex_Textures[ind].tex.LockRect(0, locked, nil, 0)) then
    Exit;
  try
    tw := Tex_Textures[ind].texW;
    th := Tex_Textures[ind].texH;
    copyW := Min(Tex_Textures[ind].w, tw);
    copyH := Min(Tex_Textures[ind].h, th);
    for y := 0 to th - 1 do
    begin
      pDstRow := PByte(locked.pBits) + y * locked.Pitch;
      if y < copyH then
      begin
        pSrcRow := PByte(data) + y * Tex_Textures[ind].w * 4;
        Move(pSrcRow^, pDstRow^, copyW * 4);
        if copyW < tw then
          FillChar((pDstRow + copyW * 4)^, (tw - copyW) * 4, 0);
      end
      else
        FillChar(pDstRow^, tw * 4, 0);
    end;
  finally
    Tex_Textures[ind].tex.UnlockRect(0);
  end;
  Result := True;
end;

function GR_Texture_Create_And_Fill(w, h: Integer; bits: PDWordArray): Integer;
begin
  Result := GR_Texture_Create_Empty(w, h, False);
  if Result >= 0 then
  begin
    if not GR_Texture_Fill(Result, bits) then
    begin
      GR_Texture_Free(Result);
      Result := -1;
    end;
  end;
end;

function GR_Texture_Create_Direct(bmp: CBitmap32): Integer;
begin
  if (bmp <> nil) and bmp.exist and (bmp.bits <> nil) then
    Result := GR_Texture_Create_And_Fill(bmp.width, bmp.height, bmp.bits)
  else
    Result := -1;
end;

function GR_Texture_Create_Bytes(w, h: Integer; const bytes: array of Byte): Integer;
var
  buf: PDWordArray;
  i, total: Integer;
begin
  Result := -1;
  if (w <= 0) or (h <= 0) then Exit;
  total := w * h;
  GetMem(buf, total * 4);
  try
    for i := 0 to total - 1 do
    begin
      if i <= High(bytes) then
        buf^[i] := $00FFFFFF or (LongWord(bytes[i]) shl 24)
      else
        buf^[i] := $00FFFFFF;
    end;
    Result := GR_Texture_Create_And_Fill(w, h, buf);
  finally
    FreeMem(buf);
  end;
end;

procedure GR_Texture_Free(ind: Integer);
begin
  if GR_Texture_Exists(ind) then
  begin
    Tex_Textures[ind].tex := nil;
    Tex_Textures[ind].used := False;
  end;
end;

function GR_Texture_Get_Width(ind: Integer): Real;
begin
  Result := 1.0;
  if GR_Texture_Exists(ind) and (Tex_Textures[ind].texW > 0) then
    Result := Tex_Textures[ind].w / Tex_Textures[ind].texW;
end;

function GR_Texture_Get_Height(ind: Integer): Real;
begin
  Result := 1.0;
  if GR_Texture_Exists(ind) and (Tex_Textures[ind].texH > 0) then
    Result := Tex_Textures[ind].h / Tex_Textures[ind].texH;
end;

function GR_Texture_Get_ActualWidth(ind: Integer): Real;
begin
  Result := 0.0;
  if GR_Texture_Exists(ind) then
    Result := Tex_Textures[ind].w;
end;

function GR_Texture_Get_ActualHeight(ind: Integer): Real;
begin
  Result := 0.0;
  if GR_Texture_Exists(ind) then
    Result := Tex_Textures[ind].h;
end;

procedure GR_Texture_Preload(ind: Integer);
begin
  if GR_Texture_Exists(ind) and (Tex_Textures[ind].tex <> nil) then
    Tex_Textures[ind].tex.PreLoad;
end;

procedure GR_Texture_Set_Priority(ind, prio: Integer);
begin
  if GR_Texture_Exists(ind) and (Tex_Textures[ind].tex <> nil) then
    Tex_Textures[ind].tex.SetPriority(DWORD(prio));
end;

procedure GR_Texture_Set(ind: Integer);
begin
  if GR_D3D_Device = nil then Exit;
  if GR_Texture_Exists(ind) then
    GR_D3D_Device.SetTexture(0, Tex_Textures[ind].tex)
  else
    GR_D3D_Device.SetTexture(0, nil);
end;

function GR_Texture_Get_Surface(ind: Integer; out surf: IDirect3DSurface8): Boolean;
begin
  surf := nil;
  Result := False;
  if GR_Texture_Exists(ind) and (Tex_Textures[ind].tex <> nil) then
  begin
    if Succeeded(Tex_Textures[ind].tex.GetSurfaceLevel(0, surf)) then
      Result := True
    else
      surf := nil;
  end;
end;

{ Low-level D3D8 textured quad helpers matching gm81.exe sub_621348 / sub_6214A8 / sub_621608 }

procedure DrawRectQuad(tex: IDirect3DTexture8; x1, y1, x2, y2, u1, v1, u2, v2: Real; col: TD3DColor);
begin
  if GR_D3D_Device = nil then Exit;
  VVV[0].x := x1; VVV[0].y := y1; VVV[0].z := GR_Depth; VVV[0].col := col; VVV[0].u := u1; VVV[0].v := v1;
  VVV[1].x := x2; VVV[1].y := y1; VVV[1].z := GR_Depth; VVV[1].col := col; VVV[1].u := u2; VVV[1].v := v1;
  VVV[2].x := x2; VVV[2].y := y2; VVV[2].z := GR_Depth; VVV[2].col := col; VVV[2].u := u2; VVV[2].v := v2;
  VVV[3].x := x1; VVV[3].y := y2; VVV[3].z := GR_Depth; VVV[3].col := col; VVV[3].u := u1; VVV[3].v := v2;
  GR_D3D_Device.SetTextureStageState(0, D3DTSS_ADDRESSU, D3DTADDRESS_CLAMP);
  GR_D3D_Device.SetTextureStageState(0, D3DTSS_ADDRESSV, D3DTADDRESS_CLAMP);
  GR_D3D_Device.SetTexture(0, tex);
  GR_D3D_Device.SetVertexShader(D3DFVF_TEX2D);
  GR_D3D_Device.DrawPrimitiveUP(D3DPT_TRIANGLEFAN, 2, @VVV[0], SizeOf(TTexVertex));
end;

procedure DrawPosQuad(tex: IDirect3DTexture8; x1, y1, x2, y2, x3, y3, x4, y4, u1, v1, u2, v2: Real; col: TD3DColor);
begin
  if GR_D3D_Device = nil then Exit;
  VVV[0].x := x1; VVV[0].y := y1; VVV[0].z := GR_Depth; VVV[0].col := col; VVV[0].u := u1; VVV[0].v := v1;
  VVV[1].x := x2; VVV[1].y := y2; VVV[1].z := GR_Depth; VVV[1].col := col; VVV[1].u := u2; VVV[1].v := v1;
  VVV[2].x := x3; VVV[2].y := y3; VVV[2].z := GR_Depth; VVV[2].col := col; VVV[2].u := u2; VVV[2].v := v2;
  VVV[3].x := x4; VVV[3].y := y4; VVV[3].z := GR_Depth; VVV[3].col := col; VVV[3].u := u1; VVV[3].v := v2;
  GR_D3D_Device.SetTextureStageState(0, D3DTSS_ADDRESSU, D3DTADDRESS_CLAMP);
  GR_D3D_Device.SetTextureStageState(0, D3DTSS_ADDRESSV, D3DTADDRESS_CLAMP);
  GR_D3D_Device.SetTexture(0, tex);
  GR_D3D_Device.SetVertexShader(D3DFVF_TEX2D);
  GR_D3D_Device.DrawPrimitiveUP(D3DPT_TRIANGLEFAN, 2, @VVV[0], SizeOf(TTexVertex));
end;

procedure DrawPosQuadColor(tex: IDirect3DTexture8; x1, y1, x2, y2, x3, y3, x4, y4, u1, v1, u2, v2: Real;
  c1, c2, c3, c4: TD3DColor);
begin
  if GR_D3D_Device = nil then Exit;
  VVV[0].x := x1; VVV[0].y := y1; VVV[0].z := GR_Depth; VVV[0].col := c1; VVV[0].u := u1; VVV[0].v := v1;
  VVV[1].x := x2; VVV[1].y := y2; VVV[1].z := GR_Depth; VVV[1].col := c2; VVV[1].u := u2; VVV[1].v := v1;
  VVV[2].x := x3; VVV[2].y := y3; VVV[2].z := GR_Depth; VVV[2].col := c3; VVV[2].u := u2; VVV[2].v := v2;
  VVV[3].x := x4; VVV[3].y := y4; VVV[3].z := GR_Depth; VVV[3].col := c4; VVV[3].u := u1; VVV[3].v := v2;
  GR_D3D_Device.SetTextureStageState(0, D3DTSS_ADDRESSU, D3DTADDRESS_CLAMP);
  GR_D3D_Device.SetTextureStageState(0, D3DTSS_ADDRESSV, D3DTADDRESS_CLAMP);
  GR_D3D_Device.SetTexture(0, tex);
  GR_D3D_Device.SetVertexShader(D3DFVF_TEX2D);
  GR_D3D_Device.DrawPrimitiveUP(D3DPT_TRIANGLEFAN, 2, @VVV[0], SizeOf(TTexVertex));
end;

procedure GR_Texture_Draw_Simple(ind: Integer; x, y: Real);
begin
  if not GR_Texture_Exists(ind) then Exit;
  with Tex_Textures[ind] do
    DrawRectQuad(tex,
      x - 0.5, y - 0.5, x + w - 0.5, y + h - 0.5,
      0.0, 0.0, w / texW, h / texH,
      $FFFFFFFF);
end;

procedure GR_Texture_Draw_Pos(ind: Integer; x1, y1, x2, y2, x3, y3, x4, y4, alpha: Real);
var
  col: TD3DColor;
begin
  if not GR_Texture_Exists(ind) then Exit;
  col := GR_Color_To_D3DColor(clWhite, alpha);
  with Tex_Textures[ind] do
    DrawPosQuad(tex,
      x1 - 0.5, y1 - 0.5, x2 - 0.5, y2 - 0.5, x3 - 0.5, y3 - 0.5, x4 - 0.5, y4 - 0.5,
      0.0, 0.0, w / texW, h / texH,
      col);
end;

procedure GR_Texture_Draw(ind: Integer; xorig, yorig, x, y, xscale, yscale, rot: Real; col: TColor; alpha: Real);
var
  d3dcol: TD3DColor;
  xl, xr, yt, yb, ss, cc: Real;
begin
  if not GR_Texture_Exists(ind) then Exit;
  d3dcol := GR_Color_To_D3DColor(col, alpha);
  with Tex_Textures[ind] do
  begin
    xl := -xorig * xscale - 0.5;
    yt := -yorig * yscale - 0.5;
    xr := xl + w * xscale;
    yb := yt + h * yscale;
    if Abs(rot) >= 0.0001 then
    begin
      ss := Sin(rot);
      cc := Cos(rot);
      DrawPosQuad(tex,
        x + xl * cc + yt * ss, y + yt * cc - xl * ss,
        x + xr * cc + yt * ss, y + yt * cc - xr * ss,
        x + xr * cc + yb * ss, y + yb * cc - xr * ss,
        x + xl * cc + yb * ss, y + yb * cc - xl * ss,
        0.0, 0.0, w / texW, h / texH,
        d3dcol);
    end
    else
    begin
      DrawRectQuad(tex,
        x + xl, y + yt, x + xr, y + yb,
        0.0, 0.0, w / texW, h / texH,
        d3dcol);
    end;
  end;
end;

procedure GR_Texture_Draw_Part(ind: Integer; left, top, width, height, x, y, xscale, yscale, rot: Real; col: TColor; alpha: Real);
var
  d3dcol: TD3DColor;
  xl, xr, yt, yb, ss, cc, u1, v1, u2, v2: Real;
begin
  if not GR_Texture_Exists(ind) then Exit;
  d3dcol := GR_Color_To_D3DColor(col, alpha);
  with Tex_Textures[ind] do
  begin
    if left < 0 then
    begin
      width := width + left;
      x := x - left * xscale;
      left := 0;
    end;
    if top < 0 then
    begin
      height := height + top;
      y := y - top * yscale;
      top := 0;
    end;
    if left + width > w then width := w - left;
    if top + height > h then height := h - top;
    if (width <= 0) or (height <= 0) then Exit;

    u1 := left / texW;
    v1 := top / texH;
    u2 := (left + width) / texW;
    v2 := (top + height) / texH;
    xl := -0.5;
    yt := -0.5;
    xr := width * xscale - 0.5;
    yb := height * yscale - 0.5;
    if Abs(rot) >= 0.0001 then
    begin
      ss := Sin(rot);
      cc := Cos(rot);
      DrawPosQuad(tex,
        x + xl * cc + yt * ss, y + yt * cc - xl * ss,
        x + xr * cc + yt * ss, y + yt * cc - xr * ss,
        x + xr * cc + yb * ss, y + yb * cc - xr * ss,
        x + xl * cc + yb * ss, y + yb * cc - xl * ss,
        u1, v1, u2, v2, d3dcol);
    end
    else
    begin
      DrawRectQuad(tex,
        x + xl, y + yt, x + xr, y + yb,
        u1, v1, u2, v2, d3dcol);
    end;
  end;
end;

procedure GR_Texture_Draw_Part_Color(ind: Integer; left, top, width, height, x, y, xscale, yscale, rot: Real;
  col1, col2, col3, col4: TColor; alpha: Real);
var
  c1, c2, c3, c4: TD3DColor;
  xl, xr, yt, yb, ss, cc, u1, v1, u2, v2: Real;
begin
  if not GR_Texture_Exists(ind) then Exit;
  c1 := GR_Color_To_D3DColor(col1, alpha);
  c2 := GR_Color_To_D3DColor(col2, alpha);
  c3 := GR_Color_To_D3DColor(col3, alpha);
  c4 := GR_Color_To_D3DColor(col4, alpha);
  with Tex_Textures[ind] do
  begin
    if left < 0 then
    begin
      width := width + left;
      x := x - left * xscale;
      left := 0;
    end;
    if top < 0 then
    begin
      height := height + top;
      y := y - top * yscale;
      top := 0;
    end;
    if left + width > w then width := w - left;
    if top + height > h then height := h - top;
    if (width <= 0) or (height <= 0) then Exit;

    u1 := left / texW;
    v1 := top / texH;
    u2 := (left + width) / texW;
    v2 := (top + height) / texH;
    xl := -0.5;
    yt := -0.5;
    xr := width * xscale - 0.5;
    yb := height * yscale - 0.5;
    if Abs(rot) >= 0.0001 then
    begin
      ss := Sin(rot);
      cc := Cos(rot);
      DrawPosQuadColor(tex,
        x + xl * cc + yt * ss, y + yt * cc - xl * ss,
        x + xr * cc + yt * ss, y + yt * cc - xr * ss,
        x + xr * cc + yb * ss, y + yb * cc - xr * ss,
        x + xl * cc + yb * ss, y + yb * cc - xl * ss,
        u1, v1, u2, v2, c1, c2, c3, c4);
    end
    else
    begin
      DrawPosQuadColor(tex,
        x + xl, y + yt,
        x + xr, y + yt,
        x + xr, y + yb,
        x + xl, y + yb,
        u1, v1, u2, v2, c1, c2, c3, c4);
    end;
  end;
end;

procedure GR_Texture_Draw_Tiled(ind: Integer; xorig, yorig, x, y, xscale, yscale: Real;
  htile, vtile: Boolean; rx, ry, rw, rh: Real; col: TColor; alpha: Real);
var
  d3dcol: TD3DColor;
  sw, sh, xx, yy, xstart, ystart, xend, yend, tw, th: Real;
begin
  if not GR_Texture_Exists(ind) then Exit;
  if (xscale = 0.0) or (yscale = 0.0) then Exit;
  d3dcol := GR_Color_To_D3DColor(col, alpha);
  with Tex_Textures[ind] do
  begin
    sw := Abs(w * xscale);
    sh := Abs(h * yscale);
    if (sw <= 0.0) or (sh <= 0.0) then Exit;

    xstart := x - xorig * xscale;
    ystart := y - yorig * yscale;

    if htile then
    begin
      xstart := rx + (xstart - rx) - Floor((xstart - rx) / sw) * sw;
      if xstart > rx then xstart := xstart - sw;
      xend := rx + rw;
    end
    else
      xend := xstart + sw;

    if vtile then
    begin
      ystart := ry + (ystart - ry) - Floor((ystart - ry) / sh) * sh;
      if ystart > ry then ystart := ystart - sh;
      yend := ry + rh;
    end
    else
      yend := ystart + sh;

    tw := w / texW;
    th := h / texH;

    yy := ystart;
    while yy < yend do
    begin
      xx := xstart;
      while xx < xend do
      begin
        if (xscale < 0) or (yscale < 0) then
          DrawRectQuad(tex,
            xx + IfThen(xscale < 0, sw, 0) - 0.5,
            yy + IfThen(yscale < 0, sh, 0) - 0.5,
            xx + IfThen(xscale < 0, 0, sw) - 0.5,
            yy + IfThen(yscale < 0, 0, sh) - 0.5,
            0.0, 0.0, tw, th, d3dcol)
        else
          DrawRectQuad(tex,
            xx - 0.5, yy - 0.5, xx + sw - 0.5, yy + sh - 0.5,
            0.0, 0.0, tw, th, d3dcol);
        xx := xx + sw;
        if not htile then Break;
      end;
      yy := yy + sh;
      if not vtile then Break;
    end;
  end;
end;

finalization
  GR_Texture_Init;

end.
