unit Graphics_OpenGL;

{$mode delphi}
{$pointermath on}

interface

uses
  Graphics;

function GR_D3D_Cap_Fog: Integer;
procedure GR_D3D_Set_Synchronization(sync: Boolean);
procedure GR_D3D_Set_Perspective(persp: Boolean);
procedure GR_D3D_Set_ZBuffer(zbuf: Boolean);
procedure GR_D3D_Set_ZWriteEnable(enable: Boolean);
procedure GR_D3D_Set_AlphaBlend(enable: Boolean);
function GR_D3D_Get_AA: Integer;
procedure GR_D3D_Set_Lighting(light: Boolean);
procedure GR_D3D_Set_Shading(smooth: Boolean);
procedure GR_D3D_Set_Fog(fog: Boolean; col: TColor; fnear, ffar: Single);
procedure GR_D3D_Set_Blend_ExtInt(sblend, dblend: Integer);
procedure GR_D3D_Set_Blend(blend: Integer);
function GMBlendModeToGLBlendMode(mode: Integer): Integer;
procedure GR_D3D_Set_Blend_Ext(sblend, dblend: Integer);
procedure GR_D3D_Set_Culling(cull: Boolean);
procedure GR_D3D_Set_Texture_Interpolation(linear: Boolean);
procedure GR_D3D_Set_Texture_Blending(blend: Boolean);
procedure GR_D3D_Set_Texture_Repeat(rep: Boolean);
function GR_D3D_Get_Texture_Repeat: Boolean;
function GR_D3D_Get_Texture_Interpolation: Boolean;
procedure GR_D3D_Settings_Init;
function GR_D3D_Init(winhandle, width, height: Integer; sync: Boolean): Boolean;
function GR_D3D_Reset: Boolean;
procedure GR_D3D_Set_Region(width, height: Integer);
procedure GR_D3D_Get_Region(var width, height: Integer);
procedure GR_D3D_Set_View_Port(x, y, w, h: Integer);
procedure GR_D3D_Set_View_Area(x, y, w, h, angle: Real);
function GR_D3D_Start_Frame: Boolean;
function GR_D3D_Finish_Frame: Boolean;
function GR_D3D_Refresh: Boolean;
function GR_D3D_Screenshot_Part(x, y, w, h: Integer): TBitmap;
function GR_D3D_Screenshot_Full: TBitmap;
function GR_D3D_GetPixel(x, y: Integer): TColor;
procedure GR_D3D_Reset_BlendMode;

implementation

uses
  Math, GraphType, GL, GLext,
  Graphics_3D, Graphics_Display, Graphics_SDL,
  Graphics_Surface, Graphics_Texture;

var
  Region_Width: Integer = 640;
  Region_Height: Integer = 480;
  Set_TexLinear: Boolean = True;
  Set_TexBlend: Boolean = True;
  Set_TexRepeat: Boolean = False;
  Set_Sync: Boolean = False;
  Set_ZBuffer: Boolean = True;
  Set_ZWrite: Boolean = True;
  Set_AlphaBlend: Boolean = True;
  Set_Perspective: Boolean = True;
  Set_Lighting: Boolean = False;
  Set_Smooth: Boolean = True;
  Set_Fog: Boolean = False;
  Set_Fog_Color: TColor = 0;
  Set_Fog_Near: Single = 0.0;
  Set_Fog_Far: Single = 1.0;
  Set_SBlend: Integer = GL_SRC_ALPHA;
  Set_DBlend: Integer = GL_ONE_MINUS_SRC_ALPHA;
  Set_Cull: Boolean = False;

function GR_D3D_Cap_Fog: Integer;
begin
  Result := 2;
end;

procedure GR_D3D_Set_Synchronization(sync: Boolean);
begin
  if sync <> Set_Sync then
    Set_Sync := sync;
end;

procedure GR_D3D_Set_Perspective(persp: Boolean);
begin
  Set_Perspective := persp;
end;

procedure GR_D3D_Set_ZBuffer(zbuf: Boolean);
begin
  Set_ZBuffer := zbuf;
  if GR_3DMode and Set_ZBuffer then
  begin
    glEnable(GL_DEPTH_TEST);
    glEnable(GL_ALPHA_TEST);
    glAlphaFunc(GL_GREATER, 0.0);
  end
  else
  begin
    glDisable(GL_DEPTH_TEST);
    glDisable(GL_ALPHA_TEST);
  end;
end;

procedure GR_D3D_Set_ZWriteEnable(enable: Boolean);
begin
  Set_ZWrite := enable;
  if enable then
    glDepthMask(GL_TRUE)
  else
    glDepthMask(GL_FALSE);
end;

procedure GR_D3D_Set_AlphaBlend(enable: Boolean);
begin
  Set_AlphaBlend := enable;
  if enable then
    glEnable(GL_BLEND)
  else
    glDisable(GL_BLEND);
end;

function GR_D3D_Get_AA: Integer;
begin
  Result := 0;
end;

procedure GR_D3D_Set_Lighting(light: Boolean);
begin
  Set_Lighting := light;
  if light then
    glEnable(GL_LIGHTING)
  else
    glDisable(GL_LIGHTING);
end;

procedure GR_D3D_Set_Shading(smooth: Boolean);
begin
  Set_Smooth := smooth;
  if smooth then
    glShadeModel(GL_SMOOTH)
  else
    glShadeModel(GL_FLAT);
end;

procedure GR_D3D_Set_Fog(fog: Boolean; col: TColor; fnear, ffar: Single);
var
  fogColor: array[0..3] of Single;
begin
  Set_Fog := fog;
  Set_Fog_Color := col;
  Set_Fog_Near := fnear;
  Set_Fog_Far := ffar;

  fogColor[0] := (LongWord(col) and $FF) / 255.0;
  fogColor[1] := ((LongWord(col) shr 8) and $FF) / 255.0;
  fogColor[2] := ((LongWord(col) shr 16) and $FF) / 255.0;
  fogColor[3] := ((LongWord(col) shr 24) and $FF) / 255.0;

  if not Set_Fog then
  begin
    glDisable(GL_FOG);
    Exit;
  end;

  glFogi(GL_FOG_MODE, GL_EXP);
  if GR_D3D_Cap_Fog = 1 then
    glFogi(GL_FOG_MODE, GL_EXP2);
  if GR_D3D_Cap_Fog = 2 then
    glFogi(GL_FOG_MODE, GL_LINEAR);

  glFogfv(GL_FOG_COLOR, @fogColor[0]);
  glFogf(GL_FOG_DENSITY, 0.015);
  glHint(GL_FOG_HINT, GL_DONT_CARE);
  glFogf(GL_FOG_START, Set_Fog_Near);
  glFogf(GL_FOG_END, Set_Fog_Far);
  glEnable(GL_FOG);
end;

procedure GR_D3D_Set_Blend_ExtInt(sblend, dblend: Integer);
begin
  Set_SBlend := sblend;
  Set_DBlend := dblend;
  glBlendFunc(sblend, dblend);
  glEnable(GL_BLEND);
end;

procedure GR_D3D_Set_Blend(blend: Integer);
begin
  case blend of
    1: GR_D3D_Set_Blend_ExtInt(GL_SRC_ALPHA, GL_ONE);
    2: GR_D3D_Set_Blend_ExtInt(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_COLOR);
    3: GR_D3D_Set_Blend_ExtInt(GL_ZERO, GL_ONE_MINUS_SRC_COLOR);
    4: GR_D3D_Set_Blend_ExtInt(GL_SRC_ALPHA, GL_SRC_COLOR);
  else
    GR_D3D_Set_Blend_ExtInt(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
  end;
end;

function GMBlendModeToGLBlendMode(mode: Integer): Integer;
const
  GMtoGL: array[1..11] of Integer = (
    GL_ZERO,
    GL_ONE,
    GL_SRC_COLOR,
    GL_ONE_MINUS_SRC_COLOR,
    GL_SRC_ALPHA,
    GL_ONE_MINUS_SRC_ALPHA,
    GL_DST_ALPHA,
    GL_ONE_MINUS_DST_ALPHA,
    GL_DST_COLOR,
    GL_ONE_MINUS_DST_COLOR,
    GL_SRC_ALPHA_SATURATE
  );
begin
  if (mode < 1) or (mode > 11) then
    Result := GL_SRC_ALPHA
  else
    Result := GMtoGL[mode];
end;

procedure GR_D3D_Set_Blend_Ext(sblend, dblend: Integer);
begin
  Set_SBlend := GMBlendModeToGLBlendMode(sblend);
  Set_DBlend := GMBlendModeToGLBlendMode(dblend);
  GR_D3D_Set_Blend_ExtInt(Set_SBlend, Set_DBlend);
end;

procedure GR_D3D_Set_Culling(cull: Boolean);
begin
  Set_Cull := cull;
  if not cull then
    glDisable(GL_CULL_FACE)
  else
  begin
    glEnable(GL_CULL_FACE);
    glFrontFace(GL_CW);
  end;
end;

procedure GR_D3D_Set_Texture_Interpolation(linear: Boolean);
begin
  Set_TexLinear := linear;
  if linear then
  begin
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
  end
  else
  begin
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
  end;
end;

procedure GR_D3D_Set_Texture_Blending(blend: Boolean);
begin
  Set_TexBlend := blend;
  if blend then
    glEnable(GL_TEXTURE_2D)
  else
    glDisable(GL_TEXTURE_2D);
end;

procedure GR_D3D_Set_Texture_Repeat(rep: Boolean);
begin
  Set_TexRepeat := rep;
  if rep then
  begin
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_REPEAT);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_REPEAT);
  end
  else
  begin
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
  end;
end;

function GR_D3D_Get_Texture_Repeat: Boolean;
begin
  Result := Set_TexRepeat;
end;

function GR_D3D_Get_Texture_Interpolation: Boolean;
begin
  Result := Set_TexLinear;
end;

procedure GR_D3D_Settings_Init;
begin
  glEnable(GL_BLEND);
  GR_D3D_Set_Culling(Set_Cull);
  GR_D3D_Reset_BlendMode;
  GR_D3D_Set_Lighting(Set_Lighting);
  GR_D3D_Set_Shading(Set_Smooth);
  GR_D3D_Set_ZBuffer(Set_ZBuffer);
  GR_D3D_Set_ZWriteEnable(Set_ZWrite);
  GR_D3D_Set_AlphaBlend(Set_AlphaBlend);
  GR_D3D_Set_Fog(Set_Fog, Set_Fog_Color, Set_Fog_Near, Set_Fog_Far);
  GR_D3D_Set_Texture_Interpolation(Set_TexLinear);
  GR_D3D_Set_Texture_Blending(Set_TexBlend);
  GR_D3D_Set_Texture_Repeat(Set_TexRepeat);
end;

function GR_D3D_Init(winhandle, width, height: Integer; sync: Boolean): Boolean;
begin
  Set_Sync := sync;
  Region_Width := Min(width, GR_Display_Get_Width);
  Region_Height := Min(height, GR_Display_Get_Height);

  glClearColor(0.0, 0.0, 0.0, 0.0);
  glClear(GL_COLOR_BUFFER_BIT or GL_DEPTH_BUFFER_BIT);
  glDisable(GL_CULL_FACE);
  glFrontFace(GL_CW);

  GR_D3D_Set_View_Port(0, 0, Region_Width, Region_Height);
  GR_D3D_Set_View_Area(0, 0, Region_Width, Region_Height, 0);
  GR_Texture_Init;
  GR_D3D_Settings_Init;
  Result := True;
end;

function GR_D3D_Reset: Boolean;
begin
  GR_Surface_FreeAll;
  glClearColor(0.0, 0.0, 0.0, 0.0);
  glClear(GL_COLOR_BUFFER_BIT or GL_DEPTH_BUFFER_BIT);
  GR_D3D_Settings_Init;
  Result := True;
end;

procedure GR_D3D_Set_Region(width, height: Integer);
var
  w, h: Integer;
begin
  w := Min(width, GR_Display_Get_Width);
  h := Min(height, GR_Display_Get_Height);
  if (w <> Region_Width) or (h <> Region_Height) then
  begin
    Region_Width := w;
    Region_Height := h;
    GR_D3D_Set_View_Port(0, 0, Region_Width, Region_Height);
    GR_D3D_Set_View_Area(0, 0, Region_Width, Region_Height, 0);
  end;
end;

procedure GR_D3D_Get_Region(var width, height: Integer);
begin
  width := Region_Width;
  height := Region_Height;
end;

procedure GR_D3D_Set_View_Port(x, y, w, h: Integer);
begin
  glViewport(x, y, w, h);
  glScissor(x, y, w, h);
end;

procedure GR_D3D_Set_View_Area(x, y, w, h, angle: Real);
var
  vEye, vAt, vUp: TVector;
  glmat: TGLMatrix;
begin
  if GR_3DMode and Set_Perspective then
  begin
    glEnable(GL_TEXTURE_2D);
    glClearColor(0.0, 0.0, 0.0, 0.0);
    glClearDepth(1.0);
    glDepthFunc(GL_LEQUAL);
    glEnable(GL_BLEND);
    glEnable(GL_DEPTH_TEST);
    glHint(GL_PERSPECTIVE_CORRECTION_HINT, GL_NICEST);

    glMatrixMode(GL_PROJECTION);
    glLoadIdentity;
    Projection := BuildProjectionMatrixPerspectiveLH(w / w, h / w, 1.0, 32000.0);
    glmat := CreateGLMatrix(Projection);
    glmat[12] := -1.0 * glmat[12];
    glLoadMatrixf(@glmat[0]);

    glMatrixMode(GL_MODELVIEW);
    vUp := Vector(Sin(-angle * Pi / 180.0), Cos(-angle * Pi / 180.0), 0.0, 1.0);
    vAt := Vector(x + w / 2.0, y + h / 2.0, 0.0, 1.0);
    vEye := Vector(x + w / 2.0, y + h / 2.0, -w, 1.0);
    View := BuildLookAtMatrixLH(vEye, vAt, vUp);
    World := IdentityMatrix;
    glmat := CreateGLMatrix(MatrixMultiply(View, World));
    glmat[12] := -1.0 * glmat[12];
    glLoadMatrixf(@glmat[0]);
  end
  else
  begin
    glEnable(GL_TEXTURE_2D);
    glShadeModel(GL_SMOOTH);
    glClearColor(0.0, 0.0, 0.0, 0.0);
    glClearDepth(1.0);

    glMatrixMode(GL_PROJECTION);
    glLoadIdentity;
    glEnable(GL_DEPTH_TEST);
    glDepthFunc(GL_LEQUAL);

    glMatrixMode(GL_PROJECTION);
    Projection := BuildOrthographicMatrixLH(w, -h, 1.0, 32000.0);
    glmat := CreateGLMatrix(Projection);
    glmat[12] := -1.0 * glmat[12];
    glLoadMatrixf(@glmat[0]);

    glMatrixMode(GL_MODELVIEW);
    vUp := Vector(Sin(-angle * Pi / 180.0), Cos(-angle * Pi / 180.0), 0.0, 1.0);
    vAt := Vector(x + w / 2.0, y + h / 2.0, 0.0, 1.0);
    vEye := Vector(x + w / 2.0, y + h / 2.0, -16000.0, 1.0);
    View := BuildLookAtMatrixLH(vEye, vAt, vUp);
    World := IdentityMatrix;
    glmat := CreateGLMatrix(MatrixMultiply(View, World));
    glLoadMatrixf(@glmat[0]);
  end;
end;

function GR_D3D_Start_Frame: Boolean;
begin
  glEnable(GL_SCISSOR_TEST);
  GR_Surface_Set_Current_Target;
  Result := True;
end;

function GR_D3D_Finish_Frame: Boolean;
begin
  glDisable(GL_SCISSOR_TEST);
  Graphics_Flip_SDL;
  Result := True;
end;

function GR_D3D_Refresh: Boolean;
begin
  Graphics_Flip_SDL;
  Result := True;
end;

function GR_D3D_Screenshot_Part(x, y, w, h: Integer): TBitmap;
begin
  Result := Graphics_Screenshot_SDL(x, Region_Height - (y + h), w, h);
end;

function GR_D3D_Screenshot_Full: TBitmap;
begin
  Result := Graphics_Screenshot_SDL(0, 0, Region_Width, Region_Height);
end;

function GR_D3D_GetPixel(x, y: Integer): TColor;
var
  bmp: TBitmap;
  rawImg: TRawImage;
  p: PByte;
begin
  Result := 0;
  bmp := GR_D3D_Screenshot_Part(x, y, 1, 1);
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

procedure GR_D3D_Reset_BlendMode;
begin
  glBlendFunc(Set_SBlend, Set_DBlend);
end;

end.
