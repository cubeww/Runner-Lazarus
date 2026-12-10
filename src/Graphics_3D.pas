unit Graphics_3D;

{$mode delphi}

interface

uses
  Math, Graphics, Direct3D8;

const
  MAX_VERTICES = 32000;
  MAX_MATRIX_STACK = 1000;
  D3DFVF_3DVERTEX = D3DFVF_XYZ or D3DFVF_NORMAL or D3DFVF_DIFFUSE or D3DFVF_TEX1; { 338 }

type
  D3DVertex = packed record
    x, y, z: Single;
    nx, ny, nz: Single;
    col: TD3DColor;
    tu, tv: Single;
  end;
  PD3DVertex = ^D3DVertex;

  T3DRecorderCallback = procedure(primType: Integer; count: Integer; verts: PD3DVertex) of object;

var
  GR_3DMode: Boolean = False;
  GR_Depth: Real = 0.0;
  GR_3D_RecorderProc: T3DRecorderCallback = nil;

function GR_3D_Set_Mode(mode: Boolean): Boolean;
function GR_3D_Get_Mode: Boolean;
procedure GR_3D_Clear_Z;
procedure GR_3D_Set_Depth(depth: Real);

procedure GR_3D_Projection_LookAt(xfrom, yfrom, zfrom, xto, yto, zto, xup, yup, zup: Real);
procedure GR_3D_Projection_LookAt_Ext(xfrom, yfrom, zfrom, xto, yto, zto, xup, yup, zup, angle, aspect, znear, zfar: Real);
procedure GR_3D_Projection_Ortho(x, y, w, h, angle: Real);
procedure GR_3D_Projection_Perspective(x, y, w, h, angle: Real);

procedure GR_3D_Transform_Set_Identity;
procedure GR_3D_Transform_Set_Translation(x, y, z: Real);
procedure GR_3D_Transform_Set_Scaling(x, y, z: Real);
procedure GR_3D_Transform_Set_Rotation_X(angle: Real);
procedure GR_3D_Transform_Set_Rotation_Y(angle: Real);
procedure GR_3D_Transform_Set_Rotation_Z(angle: Real);
procedure GR_3D_Transform_Set_Rotation_Axis(x, y, z, angle: Real);

procedure GR_3D_Transform_Add_Translation(x, y, z: Real);
procedure GR_3D_Transform_Add_Scaling(x, y, z: Real);
procedure GR_3D_Transform_Add_Rotation_X(angle: Real);
procedure GR_3D_Transform_Add_Rotation_Y(angle: Real);
procedure GR_3D_Transform_Add_Rotation_Z(angle: Real);
procedure GR_3D_Transform_Add_Rotation_Axis(x, y, z, angle: Real);

procedure GR_3D_Transform_Stack_Clear;
function GR_3D_Transform_Stack_Empty: Boolean;
function GR_3D_Transform_Stack_Push: Boolean;
function GR_3D_Transform_Stack_Pop: Boolean;
function GR_3D_Transform_Stack_Top: Boolean;
function GR_3D_Transform_Stack_Discard: Boolean;

procedure GR_3D_Light_Define_Ambient(col: TColor);
procedure GR_3D_Light_Define_Direction(ind: Integer; dx, dy, dz: Real; col: TColor);
procedure GR_3D_Light_Define_Point(ind: Integer; x, y, z, range: Real; col: TColor);
procedure GR_3D_Light_Enable(ind: Integer; enable: Boolean);

procedure GR_3D_Primitive_Begin(kind, tex: Integer);
procedure GR_3D_Vertex(x, y, z: Real);
procedure GR_3D_Vertex_Color(x, y, z: Real; col: TColor; alpha: Real);
procedure GR_3D_Vertex_Texture(x, y, z, u, v: Real);
procedure GR_3D_Vertex_Texture_Color(x, y, z, u, v: Real; col: TColor; alpha: Real);
procedure GR_3D_Vertex_N(x, y, z, nx, ny, nz: Real);
procedure GR_3D_Vertex_N_Color(x, y, z, nx, ny, nz: Real; col: TColor; alpha: Real);
procedure GR_3D_Vertex_N_Texture(x, y, z, nx, ny, nz, u, v: Real);
procedure GR_3D_Vertex_N_Texture_Color(x, y, z, nx, ny, nz, u, v: Real; col: TColor; alpha: Real);
procedure GR_3D_Primitive_End;

procedure GR_3D_Draw_Block(x1, y1, z1, x2, y2, z2: Real; tex: Integer; hrepeat, vrepeat: Real);
procedure GR_3D_Draw_Cylinder(x1, y1, z1, x2, y2, z2: Real; tex: Integer; hrepeat, vrepeat: Real; closed: Boolean; steps: Integer);
procedure GR_3D_Draw_Cone(x1, y1, z1, x2, y2, z2: Real; tex: Integer; hrepeat, vrepeat: Real; closed: Boolean; steps: Integer);
procedure GR_3D_Draw_Ellipsoid(x1, y1, z1, x2, y2, z2: Real; tex: Integer; hrepeat, vrepeat: Real; steps: Integer);
procedure GR_3D_Draw_Wall(x1, y1, z1, x2, y2, z2: Real; tex: Integer; hrepeat, vrepeat: Real);
procedure GR_3D_Draw_Floor(x1, y1, z1, x2, y2, z2: Real; tex: Integer; hrepeat, vrepeat: Real);

implementation

uses
  Windows, Graphics_Support, Graphics_Direct3D, Graphics_Texture, Graphics_Draw;

var
  MStack: array[0..MAX_MATRIX_STACK - 1] of TD3DMatrix;
  MStackTop: Integer = -1;
  Prim_Numb: Integer = 0;
  Prim_Kind: Integer = 0;
  Prim_Tex: Integer = -1;
  Prim_V: array[0..MAX_VERTICES - 1] of D3DVertex;
  AmbientColor: TColor = 0;

function GR_3D_Set_Mode(mode: Boolean): Boolean;
begin
  Result := True;
  if mode <> GR_3DMode then
  begin
    GR_3DMode := mode;
    GR_D3D_Set_Perspective(mode);
    GR_D3D_Set_ZBuffer(GR_3DMode);
  end;
end;

function GR_3D_Get_Mode: Boolean;
begin
  Result := GR_3DMode;
end;

procedure GR_3D_Clear_Z;
begin
  if GR_3DMode and (GR_D3D_Device <> nil) then
    GR_D3D_Device.Clear(0, nil, D3DCLEAR_ZBUFFER, 0, 1.0, 0);
end;

procedure GR_3D_Set_Depth(depth: Real);
begin
  if GR_3DMode then
    GR_Depth := Math.Min(16000.0, Math.Max(-16000.0, depth))
  else
    GR_Depth := 0.0;
end;

procedure GR_3D_Projection_LookAt(xfrom, yfrom, zfrom, xto, yto, zto, xup, yup, zup: Real);
var
  vEye, vAt, vUp: TD3DVector;
  mat: TD3DMatrix;
begin
  if GR_D3D_Device = nil then Exit;
  vEye := D3DXVector3(xfrom, yfrom, zfrom);
  vAt := D3DXVector3(xto, yto, zto);
  vUp := D3DXVector3(xup, yup, zup);
  D3DXMatrixLookAtLH(mat, vEye, vAt, vUp);
  GR_D3D_Device.SetTransform(D3DTS_VIEW, mat);
end;

procedure GR_3D_Projection_LookAt_Ext(xfrom, yfrom, zfrom, xto, yto, zto, xup, yup, zup, angle, aspect, znear, zfar: Real);
var
  vEye, vAt, vUp: TD3DVector;
  mat: TD3DMatrix;
begin
  if GR_D3D_Device = nil then Exit;
  vEye := D3DXVector3(xfrom, yfrom, zfrom);
  vAt := D3DXVector3(xto, yto, zto);
  vUp := D3DXVector3(xup, yup, zup);
  D3DXMatrixLookAtLH(mat, vEye, vAt, vUp);
  GR_D3D_Device.SetTransform(D3DTS_VIEW, mat);
  if znear <> zfar then
  begin
    D3DXMatrixPerspectiveFovLH(mat, angle * Pi / 180.0, aspect, znear, zfar);
    GR_D3D_Device.SetTransform(D3DTS_PROJECTION, mat);
  end;
end;

procedure GR_3D_Projection_Ortho(x, y, w, h, angle: Real);
var
  vEye, vAt, vUp: TD3DVector;
  mat: TD3DMatrix;
  rad: Real;
begin
  if GR_D3D_Device = nil then Exit;
  rad := -angle * Pi / 180.0;
  vUp := D3DXVector3(Sin(rad), Cos(rad), 0.0);
  vAt := D3DXVector3(x + w / 2.0, y + h / 2.0, 0.0);
  vEye := D3DXVector3(x + w / 2.0, y + h / 2.0, -16000.0);
  D3DXMatrixLookAtLH(mat, vEye, vAt, vUp);
  GR_D3D_Device.SetTransform(D3DTS_VIEW, mat);
  D3DXMatrixOrthoLH(mat, w, -h, 1.0, 32000.0);
  GR_D3D_Device.SetTransform(D3DTS_PROJECTION, mat);
end;

procedure GR_3D_Projection_Perspective(x, y, w, h, angle: Real);
var
  vEye, vAt, vUp: TD3DVector;
  mat: TD3DMatrix;
  rad: Real;
begin
  if GR_D3D_Device = nil then Exit;
  rad := -angle * Pi / 180.0;
  vUp := D3DXVector3(Sin(rad), Cos(rad), 0.0);
  vAt := D3DXVector3(x + w / 2.0, y + h / 2.0, 0.0);
  vEye := D3DXVector3(x + w / 2.0, y + h / 2.0, -w);
  D3DXMatrixLookAtLH(mat, vEye, vAt, vUp);
  GR_D3D_Device.SetTransform(D3DTS_VIEW, mat);
  if w = 0.0 then w := 1.0;
  D3DXMatrixPerspectiveLH(mat, 1.0, h / w, 1.0, 32000.0);
  GR_D3D_Device.SetTransform(D3DTS_PROJECTION, mat);
end;

procedure GR_3D_Transform_Set_Identity;
var
  mat: TD3DMatrix;
begin
  if GR_D3D_Device = nil then Exit;
  D3DXMatrixIdentity(mat);
  GR_D3D_Device.SetTransform(D3DTS_WORLD, mat);
end;

procedure GR_3D_Transform_Set_Translation(x, y, z: Real);
var
  mat: TD3DMatrix;
begin
  if GR_D3D_Device = nil then Exit;
  D3DXMatrixTranslation(mat, x, y, z);
  GR_D3D_Device.SetTransform(D3DTS_WORLD, mat);
end;

procedure GR_3D_Transform_Set_Scaling(x, y, z: Real);
var
  mat: TD3DMatrix;
begin
  if GR_D3D_Device = nil then Exit;
  D3DXMatrixScaling(mat, x, y, z);
  GR_D3D_Device.SetTransform(D3DTS_WORLD, mat);
end;

procedure GR_3D_Transform_Set_Rotation_X(angle: Real);
var
  mat: TD3DMatrix;
begin
  if GR_D3D_Device = nil then Exit;
  D3DXMatrixRotationX(mat, -angle * Pi / 180.0);
  GR_D3D_Device.SetTransform(D3DTS_WORLD, mat);
end;

procedure GR_3D_Transform_Set_Rotation_Y(angle: Real);
var
  mat: TD3DMatrix;
begin
  if GR_D3D_Device = nil then Exit;
  D3DXMatrixRotationY(mat, -angle * Pi / 180.0);
  GR_D3D_Device.SetTransform(D3DTS_WORLD, mat);
end;

procedure GR_3D_Transform_Set_Rotation_Z(angle: Real);
var
  mat: TD3DMatrix;
begin
  if GR_D3D_Device = nil then Exit;
  D3DXMatrixRotationZ(mat, -angle * Pi / 180.0);
  GR_D3D_Device.SetTransform(D3DTS_WORLD, mat);
end;

procedure GR_3D_Transform_Set_Rotation_Axis(x, y, z, angle: Real);
var
  mat: TD3DMatrix;
  v: TD3DVector;
begin
  if GR_D3D_Device = nil then Exit;
  v := D3DXVector3(x, y, z);
  D3DXMatrixRotationAxis(mat, v, -angle * Pi / 180.0);
  GR_D3D_Device.SetTransform(D3DTS_WORLD, mat);
end;

procedure MultiplyWorld(const m: TD3DMatrix);
var
  cur, res: TD3DMatrix;
begin
  if GR_D3D_Device = nil then Exit;
  D3DXMatrixIdentity(cur);
  GR_D3D_Device.GetTransform(D3DTS_WORLD, cur);
  D3DXMatrixMultiply(res, cur, m);
  GR_D3D_Device.SetTransform(D3DTS_WORLD, res);
end;

procedure GR_3D_Transform_Add_Translation(x, y, z: Real);
var
  m: TD3DMatrix;
begin
  D3DXMatrixTranslation(m, x, y, z);
  MultiplyWorld(m);
end;

procedure GR_3D_Transform_Add_Scaling(x, y, z: Real);
var
  m: TD3DMatrix;
begin
  D3DXMatrixScaling(m, x, y, z);
  MultiplyWorld(m);
end;

procedure GR_3D_Transform_Add_Rotation_X(angle: Real);
var
  m: TD3DMatrix;
begin
  D3DXMatrixRotationX(m, -angle * Pi / 180.0);
  MultiplyWorld(m);
end;

procedure GR_3D_Transform_Add_Rotation_Y(angle: Real);
var
  m: TD3DMatrix;
begin
  D3DXMatrixRotationY(m, -angle * Pi / 180.0);
  MultiplyWorld(m);
end;

procedure GR_3D_Transform_Add_Rotation_Z(angle: Real);
var
  m: TD3DMatrix;
begin
  D3DXMatrixRotationZ(m, -angle * Pi / 180.0);
  MultiplyWorld(m);
end;

procedure GR_3D_Transform_Add_Rotation_Axis(x, y, z, angle: Real);
var
  m: TD3DMatrix;
  v: TD3DVector;
begin
  v := D3DXVector3(x, y, z);
  D3DXMatrixRotationAxis(m, v, -angle * Pi / 180.0);
  MultiplyWorld(m);
end;

procedure GR_3D_Transform_Stack_Clear;
begin
  MStackTop := -1;
end;

function GR_3D_Transform_Stack_Empty: Boolean;
begin
  Result := MStackTop < 0;
end;

function GR_3D_Transform_Stack_Push: Boolean;
begin
  Result := False;
  if (GR_D3D_Device <> nil) and (MStackTop < MAX_MATRIX_STACK - 1) then
  begin
    Inc(MStackTop);
    D3DXMatrixIdentity(MStack[MStackTop]);
    GR_D3D_Device.GetTransform(D3DTS_WORLD, MStack[MStackTop]);
    Result := True;
  end;
end;

function GR_3D_Transform_Stack_Pop: Boolean;
begin
  Result := False;
  if (GR_D3D_Device <> nil) and (MStackTop >= 0) then
  begin
    GR_D3D_Device.SetTransform(D3DTS_WORLD, MStack[MStackTop]);
    Dec(MStackTop);
    Result := True;
  end;
end;

function GR_3D_Transform_Stack_Top: Boolean;
begin
  Result := False;
  if (GR_D3D_Device <> nil) and (MStackTop >= 0) then
  begin
    GR_D3D_Device.SetTransform(D3DTS_WORLD, MStack[MStackTop]);
    Result := True;
  end;
end;

function GR_3D_Transform_Stack_Discard: Boolean;
begin
  Result := False;
  if MStackTop >= 0 then
  begin
    Dec(MStackTop);
    Result := True;
  end;
end;

procedure GR_3D_Light_Define_Ambient(col: TColor);
var
  mat: TD3DMaterial8;
  c: LongWord;
begin
  AmbientColor := col;
  if GR_D3D_Device = nil then Exit;
  FillChar(mat, SizeOf(mat), 0);
  mat.Diffuse.r := 1.0; mat.Diffuse.g := 1.0; mat.Diffuse.b := 1.0; mat.Diffuse.a := 1.0;
  mat.Ambient.r := 1.0; mat.Ambient.g := 1.0; mat.Ambient.b := 1.0; mat.Ambient.a := 1.0;
  mat.Specular.r := 1.0; mat.Specular.g := 1.0; mat.Specular.b := 1.0; mat.Specular.a := 1.0;
  mat.Power := 1.0;
  GR_D3D_Device.SetMaterial(mat);
  c := LongWord(ColorToRGB(col));
  GR_D3D_Device.SetRenderState(D3DRS_AMBIENT,
    ((c and $FF0000) shr 16) or (c and $00FF00) or ((c and $0000FF) shl 16));
end;

procedure GR_3D_Light_Define_Direction(ind: Integer; dx, dy, dz: Real; col: TColor);
var
  light: TD3DLight8;
  c: LongWord;
begin
  if GR_D3D_Device = nil then Exit;
  c := LongWord(ColorToRGB(col));
  FillChar(light, SizeOf(light), 0);
  light._Type := D3DLIGHT_DIRECTIONAL;
  light.Diffuse.r := Byte(c) / 255.0;
  light.Diffuse.g := Byte(c shr 8) / 255.0;
  light.Diffuse.b := Byte(c shr 16) / 255.0;
  light.Direction := D3DXVector3(dx, dy, dz);
  GR_D3D_Device.SetLight(DWORD(ind), light);
end;

procedure GR_3D_Light_Define_Point(ind: Integer; x, y, z, range: Real; col: TColor);
var
  light: TD3DLight8;
  c: LongWord;
begin
  if GR_D3D_Device = nil then Exit;
  c := LongWord(ColorToRGB(col));
  FillChar(light, SizeOf(light), 0);
  light._Type := D3DLIGHT_POINT;
  light.Diffuse.r := Byte(c) / 255.0;
  light.Diffuse.g := Byte(c shr 8) / 255.0;
  light.Diffuse.b := Byte(c shr 16) / 255.0;
  light.Position := D3DXVector3(x, y, z);
  light.Range := range;
  light.Attenuation0 := 1.0;
  if range > 0.0 then
    light.Attenuation1 := 4.0 / range;
  GR_D3D_Device.SetLight(DWORD(ind), light);
end;

procedure GR_3D_Light_Enable(ind: Integer; enable: Boolean);
begin
  if GR_D3D_Device = nil then Exit;
  GR_D3D_Device.LightEnable(DWORD(ind), enable);
end;

procedure GR_3D_Primitive_Begin(kind, tex: Integer);
begin
  Prim_Numb := 0;
  Prim_Kind := kind;
  Prim_Tex := tex;
end;

procedure GR_3D_Vertex(x, y, z: Real);
begin
  if Prim_Numb < MAX_VERTICES then
  begin
    Prim_V[Prim_Numb].x := x;
    Prim_V[Prim_Numb].y := y;
    Prim_V[Prim_Numb].z := z;
    Prim_V[Prim_Numb].nx := 0.0;
    Prim_V[Prim_Numb].ny := 0.0;
    Prim_V[Prim_Numb].nz := 0.0;
    Prim_V[Prim_Numb].col := GR_Draw_Get_D3DColor and $FFFFFFFE;
    Prim_V[Prim_Numb].tu := 0.0;
    Prim_V[Prim_Numb].tv := 0.0;
    Inc(Prim_Numb);
  end;
end;

procedure GR_3D_Vertex_Color(x, y, z: Real; col: TColor; alpha: Real);
begin
  if Prim_Numb < MAX_VERTICES then
  begin
    Prim_V[Prim_Numb].x := x;
    Prim_V[Prim_Numb].y := y;
    Prim_V[Prim_Numb].z := z;
    Prim_V[Prim_Numb].nx := 0.0;
    Prim_V[Prim_Numb].ny := 0.0;
    Prim_V[Prim_Numb].nz := 0.0;
    Prim_V[Prim_Numb].col := GR_Color_To_D3DColor(col, alpha) or 1;
    Prim_V[Prim_Numb].tu := 0.0;
    Prim_V[Prim_Numb].tv := 0.0;
    Inc(Prim_Numb);
  end;
end;

procedure GR_3D_Vertex_Texture(x, y, z, u, v: Real);
begin
  if Prim_Numb < MAX_VERTICES then
  begin
    Prim_V[Prim_Numb].x := x;
    Prim_V[Prim_Numb].y := y;
    Prim_V[Prim_Numb].z := z;
    Prim_V[Prim_Numb].nx := 0.0;
    Prim_V[Prim_Numb].ny := 0.0;
    Prim_V[Prim_Numb].nz := 0.0;
    Prim_V[Prim_Numb].col := GR_Draw_Get_D3DColor and $FFFFFFFE;
    Prim_V[Prim_Numb].tu := u;
    Prim_V[Prim_Numb].tv := v;
    Inc(Prim_Numb);
  end;
end;

procedure GR_3D_Vertex_Texture_Color(x, y, z, u, v: Real; col: TColor; alpha: Real);
begin
  if Prim_Numb < MAX_VERTICES then
  begin
    Prim_V[Prim_Numb].x := x;
    Prim_V[Prim_Numb].y := y;
    Prim_V[Prim_Numb].z := z;
    Prim_V[Prim_Numb].nx := 0.0;
    Prim_V[Prim_Numb].ny := 0.0;
    Prim_V[Prim_Numb].nz := 0.0;
    Prim_V[Prim_Numb].col := GR_Color_To_D3DColor(col, alpha) or 1;
    Prim_V[Prim_Numb].tu := u;
    Prim_V[Prim_Numb].tv := v;
    Inc(Prim_Numb);
  end;
end;

procedure GR_3D_Vertex_N(x, y, z, nx, ny, nz: Real);
begin
  if Prim_Numb < MAX_VERTICES then
  begin
    Prim_V[Prim_Numb].x := x;
    Prim_V[Prim_Numb].y := y;
    Prim_V[Prim_Numb].z := z;
    Prim_V[Prim_Numb].nx := nx;
    Prim_V[Prim_Numb].ny := ny;
    Prim_V[Prim_Numb].nz := nz;
    Prim_V[Prim_Numb].col := GR_Draw_Get_D3DColor and $FFFFFFFE;
    Prim_V[Prim_Numb].tu := 0.0;
    Prim_V[Prim_Numb].tv := 0.0;
    Inc(Prim_Numb);
  end;
end;

procedure GR_3D_Vertex_N_Color(x, y, z, nx, ny, nz: Real; col: TColor; alpha: Real);
begin
  if Prim_Numb < MAX_VERTICES then
  begin
    Prim_V[Prim_Numb].x := x;
    Prim_V[Prim_Numb].y := y;
    Prim_V[Prim_Numb].z := z;
    Prim_V[Prim_Numb].nx := nx;
    Prim_V[Prim_Numb].ny := ny;
    Prim_V[Prim_Numb].nz := nz;
    Prim_V[Prim_Numb].col := GR_Color_To_D3DColor(col, alpha) or 1;
    Prim_V[Prim_Numb].tu := 0.0;
    Prim_V[Prim_Numb].tv := 0.0;
    Inc(Prim_Numb);
  end;
end;

procedure GR_3D_Vertex_N_Texture(x, y, z, nx, ny, nz, u, v: Real);
begin
  if Prim_Numb < MAX_VERTICES then
  begin
    Prim_V[Prim_Numb].x := x;
    Prim_V[Prim_Numb].y := y;
    Prim_V[Prim_Numb].z := z;
    Prim_V[Prim_Numb].nx := nx;
    Prim_V[Prim_Numb].ny := ny;
    Prim_V[Prim_Numb].nz := nz;
    Prim_V[Prim_Numb].col := GR_Draw_Get_D3DColor and $FFFFFFFE;
    Prim_V[Prim_Numb].tu := u;
    Prim_V[Prim_Numb].tv := v;
    Inc(Prim_Numb);
  end;
end;

procedure GR_3D_Vertex_N_Texture_Color(x, y, z, nx, ny, nz, u, v: Real; col: TColor; alpha: Real);
begin
  if Prim_Numb < MAX_VERTICES then
  begin
    Prim_V[Prim_Numb].x := x;
    Prim_V[Prim_Numb].y := y;
    Prim_V[Prim_Numb].z := z;
    Prim_V[Prim_Numb].nx := nx;
    Prim_V[Prim_Numb].ny := ny;
    Prim_V[Prim_Numb].nz := nz;
    Prim_V[Prim_Numb].col := GR_Color_To_D3DColor(col, alpha) or 1;
    Prim_V[Prim_Numb].tu := u;
    Prim_V[Prim_Numb].tv := v;
    Inc(Prim_Numb);
  end;
end;

procedure GR_3D_Primitive_End;
var
  pt: DWORD;
  pc: Integer;
begin
  if (Prim_Kind < 1) or (Prim_Kind > 6) then Exit;
  case Prim_Kind of
    1: begin pt := D3DPT_POINTLIST; pc := Prim_Numb; end;
    2: begin pt := D3DPT_LINELIST; pc := Prim_Numb div 2; end;
    3: begin pt := D3DPT_LINESTRIP; pc := Prim_Numb - 1; end;
    4: begin pt := D3DPT_TRIANGLELIST; pc := Prim_Numb div 3; end;
    5: begin pt := D3DPT_TRIANGLESTRIP; pc := Prim_Numb - 2; end;
    6: begin pt := D3DPT_TRIANGLEFAN; pc := Prim_Numb - 2; end;
  else
    Exit;
  end;
  if pc <= 0 then Exit;
  if Assigned(GR_3D_RecorderProc) then
  begin
    GR_3D_RecorderProc(Integer(pt), Prim_Numb, @Prim_V[0]);
    Exit;
  end;
  if GR_D3D_Device = nil then Exit;
  GR_Texture_Set(Prim_Tex);
  GR_D3D_Device.SetVertexShader(D3DFVF_3DVERTEX);
  GR_D3D_Device.DrawPrimitiveUP(pt, DWORD(pc), @Prim_V[0], SizeOf(D3DVertex));
  GR_Texture_Set(-1);
end;

procedure GR_3D_Draw_Block(x1, y1, z1, x2, y2, z2: Real; tex: Integer; hrepeat, vrepeat: Real);
var
  oldrep: Boolean;
begin
  oldrep := GR_D3D_Get_Texture_Repeat;
  GR_D3D_Set_Texture_Repeat(True);

  GR_3D_Primitive_Begin(6, tex);
  GR_3D_Vertex_N_Texture(x1, y1, z1, 0.0, 0.0, -1.0, 0.0, 0.0);
  GR_3D_Vertex_N_Texture(x1, y2, z1, 0.0, 0.0, -1.0, 0.0, vrepeat);
  GR_3D_Vertex_N_Texture(x2, y2, z1, 0.0, 0.0, -1.0, hrepeat, vrepeat);
  GR_3D_Vertex_N_Texture(x2, y1, z1, 0.0, 0.0, -1.0, hrepeat, 0.0);
  GR_3D_Primitive_End;

  GR_3D_Primitive_Begin(6, tex);
  GR_3D_Vertex_N_Texture(x1, y1, z2, 0.0, 0.0, 1.0, 0.0, 0.0);
  GR_3D_Vertex_N_Texture(x2, y1, z2, 0.0, 0.0, 1.0, hrepeat, 0.0);
  GR_3D_Vertex_N_Texture(x2, y2, z2, 0.0, 0.0, 1.0, hrepeat, vrepeat);
  GR_3D_Vertex_N_Texture(x1, y2, z2, 0.0, 0.0, 1.0, 0.0, vrepeat);
  GR_3D_Primitive_End;

  GR_3D_Primitive_Begin(6, tex);
  GR_3D_Vertex_N_Texture(x1, y2, z1, 0.0, 1.0, 0.0, 0.0, 0.0);
  GR_3D_Vertex_N_Texture(x1, y2, z2, 0.0, 1.0, 0.0, 0.0, vrepeat);
  GR_3D_Vertex_N_Texture(x2, y2, z2, 0.0, 1.0, 0.0, hrepeat, vrepeat);
  GR_3D_Vertex_N_Texture(x2, y2, z1, 0.0, 1.0, 0.0, hrepeat, 0.0);
  GR_3D_Primitive_End;

  GR_3D_Primitive_Begin(6, tex);
  GR_3D_Vertex_N_Texture(x2, y2, z1, 1.0, 0.0, 0.0, 0.0, 0.0);
  GR_3D_Vertex_N_Texture(x2, y2, z2, 1.0, 0.0, 0.0, 0.0, vrepeat);
  GR_3D_Vertex_N_Texture(x2, y1, z2, 1.0, 0.0, 0.0, hrepeat, vrepeat);
  GR_3D_Vertex_N_Texture(x2, y1, z1, 1.0, 0.0, 0.0, hrepeat, 0.0);
  GR_3D_Primitive_End;

  GR_3D_Primitive_Begin(6, tex);
  GR_3D_Vertex_N_Texture(x2, y1, z1, 0.0, -1.0, 0.0, 0.0, 0.0);
  GR_3D_Vertex_N_Texture(x2, y1, z2, 0.0, -1.0, 0.0, 0.0, vrepeat);
  GR_3D_Vertex_N_Texture(x1, y1, z2, 0.0, -1.0, 0.0, hrepeat, vrepeat);
  GR_3D_Vertex_N_Texture(x1, y1, z1, 0.0, -1.0, 0.0, hrepeat, 0.0);
  GR_3D_Primitive_End;

  GR_3D_Primitive_Begin(6, tex);
  GR_3D_Vertex_N_Texture(x1, y1, z1, -1.0, 0.0, 0.0, 0.0, 0.0);
  GR_3D_Vertex_N_Texture(x1, y1, z2, -1.0, 0.0, 0.0, 0.0, vrepeat);
  GR_3D_Vertex_N_Texture(x1, y2, z2, -1.0, 0.0, 0.0, hrepeat, vrepeat);
  GR_3D_Vertex_N_Texture(x1, y2, z1, -1.0, 0.0, 0.0, hrepeat, 0.0);
  GR_3D_Primitive_End;

  GR_D3D_Set_Texture_Repeat(oldrep);
end;

procedure GR_3D_Draw_Cylinder(x1, y1, z1, x2, y2, z2: Real; tex: Integer; hrepeat, vrepeat: Real; closed: Boolean; steps: Integer);
var
  oldrep: Boolean;
  i: Integer;
  cc, ss: array[0..128] of Real;
  mx, my, rx, ry: Real;
begin
  oldrep := GR_D3D_Get_Texture_Repeat;
  GR_D3D_Set_Texture_Repeat(True);
  if steps < 3 then steps := 3;
  if steps > 128 then steps := 128;
  for i := 0 to 128 do begin cc[i] := 0.0; ss[i] := 0.0; end;
  for i := 0 to steps do
  begin
    cc[i] := Cos(2 * i * Pi / steps);
    ss[i] := Sin(2 * i * Pi / steps);
  end;
  mx := (x1 + x2) / 2.0;
  my := (y1 + y2) / 2.0;
  rx := (x2 - x1) / 2.0;
  ry := (y2 - y1) / 2.0;

  if closed then
  begin
    GR_3D_Primitive_Begin(6, tex);
    GR_3D_Vertex_N_Texture(mx, my, z2, 0.0, 0.0, 1.0, 0.0, vrepeat);
    for i := 0 to steps do
      GR_3D_Vertex_N_Texture(mx + cc[i] * rx, my + ss[i] * ry, z2, 0.0, 0.0, 1.0, 0.0, vrepeat);
    GR_3D_Primitive_End;
  end;

  GR_3D_Primitive_Begin(5, tex);
  for i := 0 to steps do
  begin
    GR_3D_Vertex_N_Texture(mx + cc[i] * rx, my + ss[i] * ry, z2, cc[i], ss[i], 0.0, i * hrepeat / steps, vrepeat);
    GR_3D_Vertex_N_Texture(mx + cc[i] * rx, my + ss[i] * ry, z1, cc[i], ss[i], 0.0, i * hrepeat / steps, 0.0);
  end;
  GR_3D_Primitive_End;

  if closed then
  begin
    GR_3D_Primitive_Begin(6, tex);
    GR_3D_Vertex_N_Texture(mx, my, z1, 0.0, 0.0, -1.0, 0.0, 0.0);
    for i := steps downto 0 do
      GR_3D_Vertex_N_Texture(mx + cc[i] * rx, my + ss[i] * ry, z1, 0.0, 0.0, -1.0, 0.0, 0.0);
    GR_3D_Primitive_End;
  end;

  GR_D3D_Set_Texture_Repeat(oldrep);
end;

procedure GR_3D_Draw_Cone(x1, y1, z1, x2, y2, z2: Real; tex: Integer; hrepeat, vrepeat: Real; closed: Boolean; steps: Integer);
var
  oldrep: Boolean;
  i: Integer;
  cc, ss: array[0..128] of Real;
  mx, my, rx, ry: Real;
begin
  oldrep := GR_D3D_Get_Texture_Repeat;
  GR_D3D_Set_Texture_Repeat(True);
  if steps < 3 then steps := 3;
  if steps > 128 then steps := 128;
  for i := 0 to 128 do begin cc[i] := 0.0; ss[i] := 0.0; end;
  for i := 0 to steps do
  begin
    cc[i] := Cos(2 * i * Pi / steps);
    ss[i] := Sin(2 * i * Pi / steps);
  end;
  mx := (x1 + x2) / 2.0;
  my := (y1 + y2) / 2.0;
  rx := (x2 - x1) / 2.0;
  ry := (y2 - y1) / 2.0;

  GR_3D_Primitive_Begin(5, tex);
  for i := 0 to steps do
  begin
    GR_3D_Vertex_N_Texture(mx, my, z2, 0.0, 0.0, 1.0, i * hrepeat / steps, vrepeat);
    GR_3D_Vertex_N_Texture(mx + cc[i] * rx, my + ss[i] * ry, z1, cc[i], ss[i], 0.0, i * hrepeat / steps, 0.0);
  end;
  GR_3D_Primitive_End;

  if closed then
  begin
    GR_3D_Primitive_Begin(6, tex);
    GR_3D_Vertex_N_Texture(mx, my, z1, 0.0, 0.0, -1.0, 0.0, 0.0);
    for i := steps downto 0 do
      GR_3D_Vertex_N_Texture(mx + cc[i] * rx, my + ss[i] * ry, z1, 0.0, 0.0, -1.0, 0.0, 0.0);
    GR_3D_Primitive_End;
  end;

  GR_D3D_Set_Texture_Repeat(oldrep);
end;

procedure GR_3D_Draw_Ellipsoid(x1, y1, z1, x2, y2, z2: Real; tex: Integer; hrepeat, vrepeat: Real; steps: Integer);
var
  oldrep: Boolean;
  i, j, rows: Integer;
  cc, ss: array[0..128] of Real;
  mx, my, mz, rx, ry, rz: Real;
  rh1, rd1, rh2, rd2: Real;
begin
  oldrep := GR_D3D_Get_Texture_Repeat;
  GR_D3D_Set_Texture_Repeat(True);
  if steps < 3 then steps := 3;
  if steps > 128 then steps := 128;
  for i := 0 to 128 do begin cc[i] := 0.0; ss[i] := 0.0; end;
  for i := 0 to steps do
  begin
    cc[i] := Cos(2 * i * Pi / steps);
    ss[i] := Sin(2 * i * Pi / steps);
  end;
  mx := (x1 + x2) / 2.0;
  my := (y1 + y2) / 2.0;
  mz := (z1 + z2) / 2.0;
  rx := (x2 - x1) / 2.0;
  ry := (y2 - y1) / 2.0;
  rz := (z2 - z1) / 2.0;

  rows := (steps + 1) div 2;
  for j := 0 to rows - 1 do
  begin
    rh1 := Cos(j * Pi / rows);
    rd1 := Sin(j * Pi / rows);
    rh2 := Cos((j + 1) * Pi / rows);
    rd2 := Sin((j + 1) * Pi / rows);
    GR_3D_Primitive_Begin(5, tex);
    for i := 0 to steps do
    begin
      GR_3D_Vertex_N_Texture(
        mx + rx * rd1 * cc[i], my + ry * rd1 * ss[i], mz + rz * rh1,
        rd1 * cc[i], rd1 * ss[i], rh1,
        i * hrepeat / steps, j * vrepeat / rows);
      GR_3D_Vertex_N_Texture(
        mx + rx * rd2 * cc[i], my + ry * rd2 * ss[i], mz + rz * rh2,
        rd2 * cc[i], rd2 * ss[i], rh2,
        i * hrepeat / steps, (j + 1) * vrepeat / rows);
    end;
    GR_3D_Primitive_End;
  end;

  GR_D3D_Set_Texture_Repeat(oldrep);
end;

procedure GR_3D_Draw_Wall(x1, y1, z1, x2, y2, z2: Real; tex: Integer; hrepeat, vrepeat: Real);
var
  oldrep: Boolean;
  len, nx, ny: Real;
begin
  oldrep := GR_D3D_Get_Texture_Repeat;
  GR_D3D_Set_Texture_Repeat(True);
  len := Sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1));
  if len = 0.0 then Exit;
  nx := (y2 - y1) / len;
  ny := -(x2 - x1) / len;

  GR_3D_Primitive_Begin(6, tex);
  GR_3D_Vertex_N_Texture(x1, y1, z1, nx, ny, 0.0, 0.0, 0.0);
  GR_3D_Vertex_N_Texture(x2, y2, z1, nx, ny, 0.0, hrepeat, 0.0);
  GR_3D_Vertex_N_Texture(x2, y2, z2, nx, ny, 0.0, hrepeat, vrepeat);
  GR_3D_Vertex_N_Texture(x1, y1, z2, nx, ny, 0.0, 0.0, vrepeat);
  GR_3D_Primitive_End;

  GR_D3D_Set_Texture_Repeat(oldrep);
end;

procedure GR_3D_Draw_Floor(x1, y1, z1, x2, y2, z2: Real; tex: Integer; hrepeat, vrepeat: Real);
var
  oldrep: Boolean;
begin
  oldrep := GR_D3D_Get_Texture_Repeat;
  GR_D3D_Set_Texture_Repeat(True);

  GR_3D_Primitive_Begin(6, tex);
  GR_3D_Vertex_N_Texture(x1, y1, z1, 0.0, 0.0, 1.0, 0.0, 0.0);
  GR_3D_Vertex_N_Texture(x1, y2, z1, 0.0, 0.0, 1.0, 0.0, vrepeat);
  GR_3D_Vertex_N_Texture(x2, y2, z2, 0.0, 0.0, 1.0, hrepeat, vrepeat);
  GR_3D_Vertex_N_Texture(x2, y1, z2, 0.0, 0.0, 1.0, hrepeat, 0.0);
  GR_3D_Primitive_End;

  GR_D3D_Set_Texture_Repeat(oldrep);
end;

end.
