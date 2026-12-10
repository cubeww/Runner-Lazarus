unit Graphics_Texture;

{$mode delphi}
{$pointermath on}

interface

uses
  Graphics, sdl, GL, Graphics_Bitmap32;

type
  RTexture = record
    glTex: Integer;
    renderTarget: Boolean;
    fbo: GLuint;
    depthBuf: GLuint;
    w: Integer;
    h: Integer;
    texW: Integer;
    texH: Integer;
    used: Boolean;
  end;

  TGLTextureData = record
    pData: Pointer;
    buf: array of Byte;
  end;

procedure MyBindTexture(tex: Integer);
function GetPowerOf2(val: Integer): Integer;
function GetGLTextureTarget(w, h: Integer): Integer;

function GR_Texture_Create_Empty(w, h: Integer; renderTarget: Boolean): Integer;
function GR_Texture_Fill(ind: Integer; surf: PSDL_Surface): Boolean; overload;
function GR_Texture_Fill(ind: Integer; data: PDWordArray): Boolean; overload;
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

procedure GR_Texture_Draw_Simple(ind: Integer; x, y: Real); overload;
procedure GR_Texture_Draw_Simple(surf: PSDL_Surface; x, y: Real); overload;
procedure GR_Texture_Draw_Stretched(surf: PSDL_Surface; x, y, w, h: Real; col: TColor; alpha: Real);
procedure GR_Texture_Draw(ind: Integer; xorig, yorig, x, y, xscale, yscale, rot: Real; col: TColor; alpha: Real);
procedure GR_Texture_Draw_Pos(ind: Integer; x1, y1, x2, y2, x3, y3, x4, y4, alpha: Real);
procedure GR_Texture_Draw_Part(ind: Integer; left, top, width, height, x, y, xscale, yscale, rot: Real; col: TColor; alpha: Real);
procedure GR_Texture_Draw_Part_Color(ind: Integer; left, top, width, height, x, y, xscale, yscale, rot: Real; col1, col2, col3, col4: TColor; alpha: Real);
procedure GR_Texture_Draw_Tiled(ind: Integer; xorig, yorig, x, y, xscale, yscale: Real; htile, vtile: Boolean; rx, ry, rw, rh: Real; col: TColor; alpha: Real);

function GR_D3D_SetRenderTarget(ind: Integer): Boolean;
function GR_D3D_GetRenderTarget: Integer;

implementation

uses
  SysUtils, Math, GLU, GLext, logger,
  Run_Global, Graphics_3D, Graphics_OpenGL, Graphics_Support;

type
  TTexVertex = packed record
    x, y, z: Single;
    col: LongWord;
    u, v: Single;
  end;

var
  Tex_Numb: Integer = 0;
  Tex_Inited: Boolean = False;
  G_CurrentTex: Integer = 0;
  Tex_Textures: array of RTexture;
  VVV: array[0..3] of TTexVertex;

procedure MyBindTexture(tex: Integer);
begin
  G_CurrentTex := tex;
  glBindTexture(GL_TEXTURE_2D, GLuint(tex));
end;

function GetPowerOf2(val: Integer): Integer;
begin
  Result := 1;
  while Result < val do
    Result := Result * 2;
end;

function GetGLTextureTarget(w, h: Integer): Integer;
begin
  Result := GL_TEXTURE_RECTANGLE_ARB;
end;

function GR_Texture_Create_Empty(w, h: Integer; renderTarget: Boolean): Integer;
var
  i, ww, hh: Integer;
  err, status: GLenum;
  errStr: string;
begin
  Result := -1;
  try
    i := 0;
    while (i < Tex_Numb) and Tex_Textures[i].used do
      Inc(i);
    if i = Tex_Numb then
    begin
      SetLength(Tex_Textures, Tex_Numb + 1);
      Inc(Tex_Numb);
    end;

    ww := GetPowerOf2(w);
    hh := GetPowerOf2(h);

    glGenTextures(1, @Tex_Textures[i].glTex);
    err := glGetError;
    if err <> GL_NO_ERROR then
      Log.LogWarning(
        'Error Calling glGenTextures : ' + string(PChar(gluErrorString(err))) +
        ' Texture ID : ' + IntToStr(Tex_Textures[i].glTex),
        'GR_Texture_Create_Empty');

    MyBindTexture(Tex_Textures[i].glTex);
    err := glGetError;
    if err <> GL_NO_ERROR then
      Log.LogWarning(
        'Error Calling glBindTexture : ' + string(PChar(gluErrorString(err))) +
        'Texture ID : ' + IntToStr(Tex_Textures[i].glTex),
        'GR_Texture_Create_Empty');

    Tex_Textures[i].renderTarget := renderTarget;
    if renderTarget and g_Supports_GL_EXT_framebuffer_object then
    begin
      glGenFramebuffersEXT(1, @Tex_Textures[i].fbo);
      glBindFramebufferEXT(GL_FRAMEBUFFER_EXT, Tex_Textures[i].fbo);
      glGenRenderbuffersEXT(1, @Tex_Textures[i].depthBuf);
      glBindRenderbufferEXT(GL_RENDERBUFFER_EXT, Tex_Textures[i].depthBuf);
      glRenderbufferStorageEXT(GL_RENDERBUFFER_EXT, GL_DEPTH_COMPONENT, ww, hh);

      glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, ww, hh, 0, GL_RGBA, GL_UNSIGNED_BYTE, nil);
      Log.LogStatus(
        '####### ww=' + IntToStr(ww) + ' hh=' + IntToStr(hh) + ' memsize=' + IntToStr(ww * hh * 4),
        'RenderTarget alloc');

      glTexParameterf(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
      glTexParameterf(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
      glTexParameterf(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
      glTexParameterf(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);

      glFramebufferTexture2DEXT(
        GL_FRAMEBUFFER_EXT, GL_COLOR_ATTACHMENT0_EXT,
        GL_TEXTURE_2D, GLuint(Tex_Textures[i].glTex), 0);
      glFramebufferRenderbufferEXT(
        GL_FRAMEBUFFER_EXT, GL_DEPTH_ATTACHMENT_EXT,
        GL_RENDERBUFFER_EXT, Tex_Textures[i].depthBuf);

      status := glCheckFramebufferStatusEXT(GL_FRAMEBUFFER_EXT);
      if status <> GL_FRAMEBUFFER_COMPLETE_EXT then
      begin
        errStr := '';
        case status of
          GL_FRAMEBUFFER_INCOMPLETE_ATTACHMENT_EXT: errStr := 'Incomplete Attachment';
          GL_FRAMEBUFFER_INCOMPLETE_MISSING_ATTACHMENT_EXT: errStr := 'Missing Attachment';
          GL_FRAMEBUFFER_INCOMPLETE_DUPLICATE_ATTACHMENT_EXT: errStr := 'Duplicate Attachment';
          GL_FRAMEBUFFER_INCOMPLETE_DIMENSIONS_EXT: errStr := 'Dimensions Invalid';
          GL_FRAMEBUFFER_INCOMPLETE_FORMATS_EXT: errStr := 'Fromat Invalid';
          GL_FRAMEBUFFER_INCOMPLETE_DRAW_BUFFER_EXT: errStr := 'Incomplete Draw Buffer';
          GL_FRAMEBUFFER_INCOMPLETE_READ_BUFFER_EXT: errStr := 'Incomplete Read buffer';
          GL_INVALID_FRAMEBUFFER_OPERATION_EXT: errStr := 'Invalid buffer Operation';
        end;
        Log.LogWarning('Framebuffer setup not complete' + errStr, 'InitRenderTarget');
      end;
    end;

    Tex_Textures[i].used := True;
    Tex_Textures[i].w := w;
    Tex_Textures[i].h := h;
    Tex_Textures[i].texW := ww;
    Tex_Textures[i].texH := hh;
    Result := i;
  except
    on E: Exception do
    begin
      Log.LogError(Format('Width : %d. Height : %d. Error - %s', [w, h, E.Message]), 'GR_Surface_Create');
      Result := -1;
    end;
  end;
end;

procedure UpdateGLTexData(const tex: RTexture; srcData: Pointer; hasAlpha: Boolean; var texData: TGLTextureData); overload;
var
  bpp, x, y: Integer;
  rowSrc, rowDst: PByte;
  pSrc, pDst: PLongWord;
begin
  if (tex.h = tex.texH) and (tex.w = tex.texW) then
  begin
    texData.pData := srcData;
  end
  else
  begin
    if hasAlpha then
      bpp := 4
    else
      bpp := 3;
    SetLength(texData.buf, tex.texW * tex.texH * bpp);
    texData.pData := Pointer(texData.buf);
    rowSrc := PByte(srcData);
    rowDst := PByte(texData.pData);
    for y := 0 to tex.h - 1 do
    begin
      pDst := PLongWord(rowDst);
      pSrc := PLongWord(rowSrc);
      for x := 0 to tex.w - 1 do
      begin
        pDst^ := pSrc^;
        Inc(pDst);
        Inc(pSrc);
      end;
      Inc(rowSrc, bpp * tex.w);
      Inc(rowDst, bpp * tex.texW);
    end;
  end;
end;

procedure UpdateGLTexData(const tex: RTexture; surf: PSDL_Surface; var texData: TGLTextureData); overload;
begin
  UpdateGLTexData(tex, surf^.pixels, surf^.format^.BitsPerPixel = 32, texData);
end;

procedure SetDefaultGLTexParams(target: Integer);
begin
  glTexParameteri(target, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
  glTexParameteri(target, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
  glTexParameteri(target, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
  glTexParameteri(target, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
end;

function GR_Texture_Fill(ind: Integer; surf: PSDL_Surface): Boolean;
var
  texData: TGLTextureData;
begin
  Result := False;
  if GR_Texture_Exists(ind) then
  begin
    texData.pData := nil;
    UpdateGLTexData(Tex_Textures[ind], surf, texData);
    if surf^.format^.BitsPerPixel = 32 then
      glTexImage2D(
        GL_TEXTURE_2D, 0, GL_RGBA8,
        Tex_Textures[ind].texW, Tex_Textures[ind].texH, 0,
        GL_RGBA, GL_UNSIGNED_BYTE, texData.pData)
    else
      glTexImage2D(
        GL_TEXTURE_2D, 0, 3,
        Tex_Textures[ind].texW, Tex_Textures[ind].texH, 0,
        GL_BGR, GL_UNSIGNED_BYTE, texData.pData);
    Result := glGetError = GL_NO_ERROR;
    SetDefaultGLTexParams(GL_TEXTURE_2D);
  end;
end;

function GR_Texture_Fill(ind: Integer; data: PDWordArray): Boolean;
var
  texData: TGLTextureData;
begin
  Result := False;
  if GR_Texture_Exists(ind) then
  begin
    texData.pData := nil;
    UpdateGLTexData(Tex_Textures[ind], data, True, texData);
    glTexImage2D(
      GL_TEXTURE_2D, 0, GL_RGBA,
      Tex_Textures[ind].texW, Tex_Textures[ind].texH, 0,
      GL_RGBA, GL_UNSIGNED_BYTE, texData.pData);
    Log.LogStatus(
      '####### ww=' + IntToStr(Tex_Textures[ind].texW) +
      ' hh=' + IntToStr(Tex_Textures[ind].texH) +
      ' memsize=' + IntToStr(4 * Tex_Textures[ind].texH * Tex_Textures[ind].texW),
      'TextureAlloc');
    Result := glGetError = GL_NO_ERROR;
    SetDefaultGLTexParams(GL_TEXTURE_2D);
  end;
end;

procedure GR_Texture_Init;
begin
  if not GR_Is_Texture_Inited then
  begin
    SetLength(Tex_Textures, 0);
    Tex_Numb := 0;
    Tex_Inited := True;
  end;
end;

function GR_Is_Texture_Inited: Boolean;
begin
  Result := Tex_Inited;
end;

function GR_Texture_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < Tex_Numb) and Tex_Textures[ind].used;
end;

function GR_Texture_Create_Direct(bmp: CBitmap32): Integer;
begin
  if bmp = nil then
  begin
    Result := -1;
    Exit;
  end;
  Result := GR_Texture_Create_Empty(bmp.width, bmp.height, False);
  if (Result <> -1) and (not GR_Texture_Fill(Result, bmp.surface)) then
  begin
    GR_Texture_Free(Result);
    Result := -1;
  end;
end;

function GR_Texture_Create_Bytes(w, h: Integer; const bytes: array of Byte): Integer;
var
  buf: PDWordArray;
  x, y, idx: Integer;
begin
  GetMem(buf, w * h * 4);
  for y := 0 to h - 1 do
    for x := 0 to w - 1 do
    begin
      idx := x + y * w;
      buf^[idx] := (LongWord(bytes[idx]) shl 24) + $00FFFFFF;
    end;
  Result := GR_Texture_Create_Empty(w, h, False);
  if not GR_Texture_Fill(Result, buf) then
  begin
    GR_Texture_Free(Result);
    Result := -1;
  end;
  FreeMem(buf);
end;

procedure GR_Texture_Free(ind: Integer);
begin
  if GR_Texture_Exists(ind) then
  begin
    Log.LogStatus(
      '@@@@@@@@@@@ ww=' + IntToStr(Tex_Textures[ind].texW) +
      ' hh=' + IntToStr(Tex_Textures[ind].texH) +
      ' memsize=' + IntToStr(4 * Tex_Textures[ind].texW * Tex_Textures[ind].texH),
      'TextureFree');

    glDeleteTextures(1, @Tex_Textures[ind].glTex);
    Tex_Textures[ind].glTex := -1;
    if Tex_Textures[ind].renderTarget then
    begin
      if g_Supports_GL_EXT_framebuffer_object then
      begin
        glDeleteRenderbuffersEXT(1, @Tex_Textures[ind].depthBuf);
        glDeleteFramebuffersEXT(1, @Tex_Textures[ind].fbo);
      end;
      Tex_Textures[ind].renderTarget := False;
    end;
    Tex_Textures[ind].used := False;
  end;
end;

function GR_Texture_Get_Width(ind: Integer): Real;
begin
  Result := 1.0;
  if GR_Texture_Exists(ind) then
    Result := 1.0;
end;

function GR_Texture_Get_Height(ind: Integer): Real;
begin
  Result := 1.0;
  if GR_Texture_Exists(ind) then
    Result := 1.0;
end;

function GR_Texture_Get_ActualWidth(ind: Integer): Real;
begin
  Result := 1.0;
  if GR_Texture_Exists(ind) then
    Result := Tex_Textures[ind].w;
end;

function GR_Texture_Get_ActualHeight(ind: Integer): Real;
begin
  Result := 1.0;
  if GR_Texture_Exists(ind) then
    Result := Tex_Textures[ind].h;
end;

procedure GR_Texture_Preload(ind: Integer);
begin
  GR_Texture_Exists(ind);
end;

procedure GR_Texture_Set_Priority(ind, prio: Integer);
begin
  GR_Texture_Exists(ind);
end;

procedure GR_Texture_Set(ind: Integer);
begin
  if not GR_Texture_Exists(ind) then
  begin
    MyBindTexture(0);
    Exit;
  end;
  glEnable(GL_TEXTURE_2D);
  MyBindTexture(Tex_Textures[ind].glTex);
  GR_D3D_Set_Texture_Repeat(GR_D3D_Get_Texture_Repeat);
  GR_D3D_Set_Texture_Interpolation(GR_D3D_Get_Texture_Interpolation);
end;

procedure DrawIt_Simple(ind: Integer; x1, y1, x2, y2, u1, v1, u2, v2: Real; col: TColor);
var
  i: Integer;
begin
  VVV[0].x := x1;
  VVV[0].y := y1;
  VVV[0].z := GR_Depth;
  VVV[0].col := LongWord(col);
  VVV[0].u := u1;
  VVV[0].v := v1;

  VVV[1].x := x2;
  VVV[1].y := y1;
  VVV[1].z := GR_Depth;
  VVV[1].col := LongWord(col);
  VVV[1].u := u2;
  VVV[1].v := v1;

  VVV[2].x := x2;
  VVV[2].y := y2;
  VVV[2].z := GR_Depth;
  VVV[2].col := LongWord(col);
  VVV[2].u := u2;
  VVV[2].v := v2;

  VVV[3].x := x1;
  VVV[3].y := y2;
  VVV[3].z := GR_Depth;
  VVV[3].col := LongWord(col);
  VVV[3].u := u1;
  VVV[3].v := v2;

  glBegin(GL_TRIANGLE_FAN);
  for i := 0 to 3 do
  begin
    if VVV[i].col = $FFFFFFFF then
      glColor3ub(255, 255, 255)
    else
      glColor4ub(
        VVV[i].col and $FF,
        (VVV[i].col shr 8) and $FF,
        (VVV[i].col shr 16) and $FF,
        (VVV[i].col shr 24) and $FF);
    glTexCoord2f(VVV[i].u, VVV[i].v);
    glVertex3f(VVV[i].x, VVV[i].y, VVV[i].z);
  end;
  glEnd;
end;

procedure DrawIt_Rot(ind: Integer; x1, y1, x2, y2, x3, y3, x4, y4, u1, v1, u2, v2: Real; col: TColor);
var
  i: Integer;
begin
  VVV[0].x := x1;
  VVV[0].y := y1;
  VVV[0].z := GR_Depth;
  VVV[0].col := LongWord(col);
  VVV[0].u := u1;
  VVV[0].v := v1;

  VVV[1].x := x2;
  VVV[1].y := y2;
  VVV[1].z := GR_Depth;
  VVV[1].col := LongWord(col);
  VVV[1].u := u2;
  VVV[1].v := v1;

  VVV[2].x := x3;
  VVV[2].y := y3;
  VVV[2].z := GR_Depth;
  VVV[2].col := LongWord(col);
  VVV[2].u := u2;
  VVV[2].v := v2;

  VVV[3].x := x4;
  VVV[3].y := y4;
  VVV[3].z := GR_Depth;
  VVV[3].col := LongWord(col);
  VVV[3].u := u1;
  VVV[3].v := v2;

  glBegin(GL_TRIANGLE_FAN);
  for i := 0 to 3 do
  begin
    if VVV[i].col = $FFFFFFFF then
      glColor3ub(255, 255, 255)
    else
      glColor4ub(
        VVV[i].col and $FF,
        (VVV[i].col shr 8) and $FF,
        (VVV[i].col shr 16) and $FF,
        (VVV[i].col shr 24) and $FF);
    glTexCoord2f(VVV[i].u, VVV[i].v);
    glVertex3f(VVV[i].x, VVV[i].y, VVV[i].z);
  end;
  glEnd;
end;

procedure DrawIt_Color(ind: Integer; x1, y1, x2, y2, x3, y3, x4, y4, u1, v1, u2, v2: Real; col1, col2, col3, col4: TColor);
var
  i: Integer;
begin
  VVV[0].x := x1;
  VVV[0].y := y1;
  VVV[0].z := GR_Depth;
  VVV[0].col := LongWord(col1);
  VVV[0].u := u1;
  VVV[0].v := v1;

  VVV[1].x := x2;
  VVV[1].y := y2;
  VVV[1].z := GR_Depth;
  VVV[1].col := LongWord(col2);
  VVV[1].u := u2;
  VVV[1].v := v1;

  VVV[2].x := x3;
  VVV[2].y := y3;
  VVV[2].z := GR_Depth;
  VVV[2].col := LongWord(col3);
  VVV[2].u := u2;
  VVV[2].v := v2;

  VVV[3].x := x4;
  VVV[3].y := y4;
  VVV[3].z := GR_Depth;
  VVV[3].col := LongWord(col4);
  VVV[3].u := u1;
  VVV[3].v := v2;

  glBegin(GL_TRIANGLE_FAN);
  for i := 0 to 3 do
  begin
    if VVV[i].col = $FFFFFFFF then
      glColor3ub(255, 255, 255)
    else
      glColor4ub(
        VVV[i].col and $FF,
        (VVV[i].col shr 8) and $FF,
        (VVV[i].col shr 16) and $FF,
        (VVV[i].col shr 24) and $FF);
    glTexCoord2f(VVV[i].u, VVV[i].v);
    glVertex3f(VVV[i].x, VVV[i].y, VVV[i].z);
  end;
  glEnd;
end;

procedure GR_Texture_Draw_Simple(ind: Integer; x, y: Real);
begin
  if not GR_Texture_Exists(ind) then
    Exit;
  glEnable(GL_TEXTURE_2D);
  MyBindTexture(Tex_Textures[ind].glTex);
  if Tex_Textures[ind].renderTarget then
    DrawIt_Simple(
      ind, x, y, x + Tex_Textures[ind].w, y + Tex_Textures[ind].h,
      0.0, Tex_Textures[ind].h / Tex_Textures[ind].texH,
      Tex_Textures[ind].w / Tex_Textures[ind].texW, 0.0,
      TColor($FFFFFFFF))
  else
    DrawIt_Simple(
      ind, x, y, x + Tex_Textures[ind].w, y + Tex_Textures[ind].h,
      0.0, 0.0,
      Tex_Textures[ind].w / Tex_Textures[ind].texW,
      Tex_Textures[ind].h / Tex_Textures[ind].texH,
      TColor($FFFFFFFF));
end;

procedure GR_Texture_Draw_Simple(surf: PSDL_Surface; x, y: Real);
var
  target: Integer;
  tex: GLuint;
begin
  target := GetGLTextureTarget(surf^.w, surf^.h);
  glPushAttrib(GL_TEXTURE_BIT);
  glEnable(target);
  glGenTextures(1, @tex);
  try
    MyBindTexture(Integer(tex));
    glTexParameteri(target, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    glTexParameteri(target, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    glTexParameteri(target, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(target, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    if surf^.format^.BitsPerPixel = 32 then
      glTexImage2D(target, 0, GL_RGBA8, surf^.w, surf^.h, 0, GL_RGBA, GL_UNSIGNED_BYTE, surf^.pixels)
    else
      glTexImage2D(target, 0, 3, surf^.w, surf^.h, 0, GL_BGR, GL_UNSIGNED_BYTE, surf^.pixels);
    DrawIt_Simple(-1, x, y, x + surf^.w, y + surf^.h, 0.0, 0.0, surf^.w, surf^.h, TColor($FFFFFFFF));
  finally
    glDeleteTextures(1, @tex);
  end;
  glPopAttrib;
end;

procedure GR_Texture_Draw_Stretched(surf: PSDL_Surface; x, y, w, h: Real; col: TColor; alpha: Real);
var
  target: Integer;
  tex: GLuint;
begin
  target := GetGLTextureTarget(surf^.w, surf^.h);
  glPushAttrib(GL_TEXTURE_BIT);
  glEnable(target);
  glGenTextures(1, @tex);
  try
    MyBindTexture(Integer(tex));
    glTexParameteri(target, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(target, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(target, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(target, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    if surf^.format^.BitsPerPixel = 32 then
      glTexImage2D(target, 0, GL_RGBA8, surf^.w, surf^.h, 0, GL_RGBA, GL_UNSIGNED_BYTE, surf^.pixels)
    else
      glTexImage2D(target, 0, 3, surf^.w, surf^.h, 0, GL_BGR, GL_UNSIGNED_BYTE, surf^.pixels);
    DrawIt_Simple(-1, x, y, x + w, y + h, 0.0, 0.0, surf^.w, surf^.h, TColor($FFFFFFFF));
  finally
    glDeleteTextures(1, @tex);
  end;
  glPopAttrib;
end;

procedure GR_Texture_Draw(ind: Integer; xorig, yorig, x, y, xscale, yscale, rot: Real; col: TColor; alpha: Real);
var
  a: Integer;
  c: TColor;
  xl, yt, xr, yb, s, co: Real;
begin
  if not GR_Texture_Exists(ind) then
    Exit;
  a := Round(Min(255.0, Max(0.0, alpha * 255.0)));
  c := TColor((LongWord(col) and $00FFFFFF) or (LongWord(a) shl 24));

  xl := -xscale * xorig;
  yt := -yscale * yorig;
  xr := xl + Tex_Textures[ind].w * xscale;
  yb := yt + Tex_Textures[ind].h * yscale;

  glEnable(GL_TEXTURE_2D);
  MyBindTexture(Tex_Textures[ind].glTex);

  if Abs(rot) >= 0.01 then
  begin
    s := Sin(rot);
    co := Cos(rot);
    DrawIt_Rot(
      ind,
      x + co * xl + s * yt, y - s * xl + co * yt,
      x + co * xr + s * yt, y - s * xr + co * yt,
      x + co * xr + s * yb, y - s * xr + co * yb,
      x + co * xl + s * yb, y - s * xl + co * yb,
      0.0, 0.0,
      Tex_Textures[ind].w / Tex_Textures[ind].texW,
      Tex_Textures[ind].h / Tex_Textures[ind].texH,
      c);
  end
  else if Tex_Textures[ind].renderTarget then
  begin
    DrawIt_Simple(
      ind, x + xl, y + yt, x + xr, y + yb,
      0.0, Tex_Textures[ind].h / Tex_Textures[ind].texH,
      Tex_Textures[ind].w / Tex_Textures[ind].texW, 0.0,
      c);
  end
  else
  begin
    DrawIt_Simple(
      ind, x + xl, y + yt, x + xr, y + yb,
      0.0, 0.0,
      Tex_Textures[ind].w / Tex_Textures[ind].texW,
      Tex_Textures[ind].h / Tex_Textures[ind].texH,
      c);
  end;
end;

procedure GR_Texture_Draw_Part(ind: Integer; left, top, width, height, x, y, xscale, yscale, rot: Real; col: TColor; alpha: Real);
var
  a: Integer;
  c: TColor;
  xl, yt, xr, yb, s, co: Real;
  u1, v1, u2, v2: Real;
begin
  if not GR_Texture_Exists(ind) then
    Exit;
  a := Round(Min(255.0, Max(0.0, alpha * 255.0)));
  c := TColor((LongWord(col) and $00FFFFFF) or (LongWord(a) shl 24));

  xl := 0.0;
  yt := 0.0;
  xr := xl + width * xscale;
  yb := yt + height * yscale;

  u1 := left / Tex_Textures[ind].texW;
  v1 := top / Tex_Textures[ind].texH;
  u2 := (left + width) / Tex_Textures[ind].texW;
  v2 := (top + height) / Tex_Textures[ind].texH;

  glEnable(GL_TEXTURE_2D);
  MyBindTexture(Tex_Textures[ind].glTex);

  if Abs(rot) >= 0.01 then
  begin
    s := Sin(rot);
    co := Cos(rot);
    DrawIt_Rot(
      ind,
      x + co * xl + s * yt, y - s * xl + co * yt,
      x + co * xr + s * yt, y - s * xr + co * yt,
      x + co * xr + s * yb, y - s * xr + co * yb,
      x + co * xl + s * yb, y - s * xl + co * yb,
      u1, v1, u2, v2, c);
  end
  else
  begin
    DrawIt_Simple(ind, x + xl, y + yt, x + xr, y + yb, u1, v1, u2, v2, c);
  end;
end;

procedure GR_Texture_Draw_Part_Color(ind: Integer; left, top, width, height, x, y, xscale, yscale, rot: Real; col1, col2, col3, col4: TColor; alpha: Real);
var
  a: Integer;
  c1, c2, c3, c4: TColor;
  xl, yt, xr, yb, s, co: Real;
  u1, v1, u2, v2: Real;
begin
  if not GR_Texture_Exists(ind) then
    Exit;
  a := Round(Min(255.0, Max(0.0, alpha * 255.0)));
  c1 := TColor((LongWord(col1) and $00FFFFFF) or (LongWord(a) shl 24));
  c2 := TColor((LongWord(col2) and $00FFFFFF) or (LongWord(a) shl 24));
  c3 := TColor((LongWord(col3) and $00FFFFFF) or (LongWord(a) shl 24));
  c4 := TColor((LongWord(col4) and $00FFFFFF) or (LongWord(a) shl 24));

  xl := 0.0;
  yt := 0.0;
  xr := xl + width * xscale;
  yb := yt + height * yscale;

  u1 := left / Tex_Textures[ind].texW;
  v1 := top / Tex_Textures[ind].texH;
  u2 := (left + width) / Tex_Textures[ind].texW;
  v2 := (top + height) / Tex_Textures[ind].texH;

  glEnable(GL_TEXTURE_2D);
  MyBindTexture(Tex_Textures[ind].glTex);

  if Abs(rot) >= 0.01 then
  begin
    s := Sin(rot);
    co := Cos(rot);
    DrawIt_Color(
      ind,
      x + co * xl + s * yt, y - s * xl + co * yt,
      x + co * xr + s * yt, y - s * xr + co * yt,
      x + co * xr + s * yb, y - s * xr + co * yb,
      x + co * xl + s * yb, y - s * xl + co * yb,
      u1, v1, u2, v2, c1, c2, c3, c4);
  end
  else
  begin
    DrawIt_Color(
      ind,
      x + xl, y + yt,
      x + xr, y + yt,
      x + xr, y + yb,
      x + xl, y + yb,
      u1, v1, u2, v2, c1, c2, c3, c4);
  end;
end;

procedure GR_Texture_Draw_Pos(ind: Integer; x1, y1, x2, y2, x3, y3, x4, y4, alpha: Real);
var
  c: TColor;
  u2, v1, v2: Real;
begin
  if not GR_Texture_Exists(ind) then
    Exit;
  glEnable(GL_TEXTURE_2D);
  MyBindTexture(Tex_Textures[ind].glTex);
  c := TColor(GR_Color_To_D3DColor($FFFFFF, alpha));
  u2 := Tex_Textures[ind].w / Tex_Textures[ind].texW;
  if Tex_Textures[ind].renderTarget then
  begin
    v1 := Tex_Textures[ind].h / Tex_Textures[ind].texH;
    v2 := 0.0;
  end
  else
  begin
    v1 := 0.0;
    v2 := Tex_Textures[ind].h / Tex_Textures[ind].texH;
  end;
  DrawIt_Color(ind, x1, y1, x2, y2, x3, y3, x4, y4, 0.0, v1, u2, v2, c, c, c, c);
end;

procedure GR_Texture_Draw_Tiled(ind: Integer; xorig, yorig, x, y, xscale, yscale: Real; htile, vtile: Boolean; rx, ry, rw, rh: Real; col: TColor; alpha: Real);
var
  tw, th, xx, yy, i: Integer;
  alphaByte: Byte;
  xl, yt, xr, yb: Real;
  v: array[0..3] of TTexVertex;
begin
  if not GR_Texture_Exists(ind) then
    Exit;

  tw := Round(Tex_Textures[ind].w * xscale);
  th := Round(Tex_Textures[ind].h * yscale);
  if (tw <= 0) or (th <= 0) then
    Exit;

  glEnable(GL_TEXTURE_2D);
  MyBindTexture(Tex_Textures[ind].glTex);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);

  alphaByte := Byte(Trunc(255.0 * alpha));

  xl := -xscale * xorig;
  yt := -yscale * yorig;
  xr := xl + Tex_Textures[ind].w * xscale;
  yb := yt + Tex_Textures[ind].h * yscale;

  v[0].z := GR_Depth;
  v[0].col := GR_Color_To_D3DColor(col, alpha);
  v[0].u := 0.0;
  v[0].v := 0.0;

  v[1].z := GR_Depth;
  v[1].col := GR_Color_To_D3DColor(col, alpha);
  v[1].u := Tex_Textures[ind].w / Tex_Textures[ind].texW;
  v[1].v := 0.0;

  v[2].z := GR_Depth;
  v[2].col := GR_Color_To_D3DColor(col, alpha);
  v[2].u := Tex_Textures[ind].w / Tex_Textures[ind].texW;
  v[2].v := Tex_Textures[ind].h / Tex_Textures[ind].texH;

  v[3].z := GR_Depth;
  v[3].col := GR_Color_To_D3DColor(col, alpha);
  v[3].u := 0.0;
  v[3].v := Tex_Textures[ind].h / Tex_Textures[ind].texH;

  xx := Round(x);
  if htile then
  begin
    xx := xx mod tw;
    if xx > 0 then
      xx := xx - tw;
    while xx + tw < rx do
      xx := xx + tw;
  end;

  while xx < rx + rw do
  begin
    yy := Round(y);
    if vtile then
    begin
      yy := yy mod th;
      if yy > 0 then
        yy := yy - th;
      while yy + th < ry do
        yy := yy + th;
    end;

    while yy < ry + rh do
    begin
      v[0].x := xx + xl;
      v[0].y := yy + yt;
      v[1].x := xx + xr;
      v[1].y := v[0].y;
      v[2].x := v[1].x;
      v[2].y := yy + yb;
      v[3].x := v[0].x;
      v[3].y := v[2].y;

      glBegin(GL_TRIANGLE_FAN);
      for i := 0 to 3 do
      begin
        glColor4ub(
          v[i].col and $FF,
          (v[i].col shr 8) and $FF,
          (v[i].col shr 16) and $FF,
          alphaByte);
        glTexCoord2f(v[i].u, v[i].v);
        glVertex3f(v[i].x, v[i].y, v[i].z);
      end;
      glEnd;

      if not vtile then
        Break;
      yy := yy + th;
    end;

    if not htile then
      Break;
    xx := xx + tw;
  end;
end;

function GR_D3D_SetRenderTarget(ind: Integer): Boolean;
begin
  Result := False;
  if g_Supports_GL_EXT_framebuffer_object then
  begin
    if ind = -1 then
      glBindFramebufferEXT(GL_FRAMEBUFFER_EXT, 0)
    else if Tex_Textures[ind].renderTarget then
      glBindFramebufferEXT(GL_FRAMEBUFFER_EXT, Tex_Textures[ind].fbo);
    Result := True;
  end;
end;

function GR_D3D_GetRenderTarget: Integer;
begin
  Result := 0;
end;

end.
