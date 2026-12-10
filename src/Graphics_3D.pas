unit Graphics_3D;

{$mode delphi}

interface

uses
  Math, Graphics;

const
  MAX_VERTICES = 32000;
  MAX_MATRIX_STACK = 1000;

type
  TVector = record
    x, y, z, w: Single;
  end;
  PVector = ^TVector;

  TMatrix = array[0..3, 0..3] of Single;
  PMatrix = ^TMatrix;

  TGLMatrix = array[0..15] of Single;
  PGLMatrix = ^TGLMatrix;

  D3DVertex = packed record
    x, y, z: Single;
    nx, ny, nz: Single;
    col: LongWord;
    tu, tv: Single;
  end;

const
  NullVector: TVector = (x: 0.0; y: 0.0; z: 0.0; w: 0.0);
  IdentityMatrix: TMatrix = (
    (1.0, 0.0, 0.0, 0.0),
    (0.0, 1.0, 0.0, 0.0),
    (0.0, 0.0, 1.0, 0.0),
    (0.0, 0.0, 0.0, 1.0)
  );

var
  GR_3DMode: Boolean = False;
  GR_Depth: Real = 0.0;
  Projection: TMatrix;
  World: TMatrix;
  View: TMatrix;
  MStack: array[0..MAX_MATRIX_STACK - 1] of TMatrix;
  MStackTop: Integer = -1;
  Prim_Numb: Integer = 0;
  Prim_Kind: Integer = 0;
  Prim_Tex: Integer = -1;
  Prim_V: array[0..MAX_VERTICES - 1] of D3DVertex;
  Prim_Tex_W: Real;
  Prim_Tex_H: Real;

function CreateGLMatrix(mat: TMatrix): TGLMatrix;
function BuildOrthographicMatrixLH(w, h, zn, zf: Single): TMatrix;
function BuildProjectionMatrixPerspectiveFovLH(fovy, aspect, zn, zf: Single): TMatrix;
function BuildProjectionMatrixPerspectiveLH(w, h, zn, zf: Single): TMatrix;
function VectorSubtract(v1, v2: TVector): TVector;
function VectorDotProduct(v1, v2: TVector): Single;
function VectorLength(v: PVector): Single;
procedure VectorNormalize(v: PVector);
function VectorCrossProduct(v1, v2: TVector): TVector;
function BuildLookAtMatrixLH(eye, at, up: TVector): TMatrix;
function Vector(x, y, z, w: Single): TVector;
function MatrixMultiply(m1, m2: TMatrix): TMatrix;
procedure MatrixTranslate(x, y, z: Single; var mat: TMatrix);
procedure MatrixScale(x, y, z: Single; var mat: TMatrix);
procedure MatrixRotateX(angle: Single; var mat: TMatrix);
procedure MatrixRotateY(angle: Single; var mat: TMatrix);
procedure MatrixRotateZ(angle: Single; var mat: TMatrix);
procedure MatrixRotate(x, y, z, angle: Single; var mat: TMatrix);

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
  Dialogs, GL, Graphics_Support, Graphics_OpenGL, Graphics_Texture, Graphics_Draw;

function CreateGLMatrix(mat: TMatrix): TGLMatrix;
var
  i: Integer;
  p: PSingle;
begin
  p := @mat[0, 0];
  for i := 0 to 15 do
    Result[i] := p[i];
end;

function BuildOrthographicMatrixLH(w, h, zn, zf: Single): TMatrix;
begin
  Result[0, 0] := 2.0 / w;
  Result[0, 1] := 0.0;
  Result[0, 2] := 0.0;
  Result[0, 3] := 0.0;
  Result[1, 0] := 0.0;
  Result[1, 1] := 2.0 / h;
  Result[1, 2] := 0.0;
  Result[1, 3] := 0.0;
  Result[2, 0] := 0.0;
  Result[2, 1] := 0.0;
  Result[2, 2] := 1.0 / (zf - zn);
  Result[2, 3] := 0.0;
  Result[3, 0] := 0.0;
  Result[3, 1] := 0.0;
  Result[3, 2] := zn / (zn - zf);
  Result[3, 3] := 1.0;
end;

function BuildProjectionMatrixPerspectiveFovLH(fovy, aspect, zn, zf: Single): TMatrix;
var
  yScale, xScale: Single;
begin
  yScale := 1.0 / Tan(DegToRad(fovy / 2.0));
  xScale := yScale / aspect;
  Result[0, 0] := xScale;
  Result[0, 1] := 0.0;
  Result[0, 2] := 0.0;
  Result[0, 3] := 0.0;
  Result[1, 0] := 0.0;
  Result[1, 1] := yScale;
  Result[1, 2] := 0.0;
  Result[1, 3] := 0.0;
  Result[2, 0] := 0.0;
  Result[2, 1] := 0.0;
  Result[2, 2] := zf / (zf - zn);
  Result[2, 3] := 1.0;
  Result[3, 0] := 0.0;
  Result[3, 1] := 0.0;
  Result[3, 2] := (zf * zn) / (zn - zf);
  Result[3, 3] := 0.0;
end;

function BuildProjectionMatrixPerspectiveLH(w, h, zn, zf: Single): TMatrix;
begin
  Result[0, 0] := (2.0 * zn) / w;
  Result[0, 1] := 0.0;
  Result[0, 2] := 0.0;
  Result[0, 3] := 0.0;
  Result[1, 0] := 0.0;
  Result[1, 1] := (2.0 * zn) / h;
  Result[1, 2] := 0.0;
  Result[1, 3] := 0.0;
  Result[2, 0] := 0.0;
  Result[2, 1] := 0.0;
  Result[2, 2] := zf / (zf - zn);
  Result[2, 3] := 1.0;
  Result[3, 0] := 0.0;
  Result[3, 1] := 0.0;
  Result[3, 2] := (zf * zn) / (zn - zf);
  Result[3, 3] := 0.0;
end;

function VectorSubtract(v1, v2: TVector): TVector;
begin
  Result := NullVector;
  Result.x := v1.x - v2.x;
  Result.y := v1.y - v2.y;
  Result.z := v1.z - v2.z;
end;

function VectorDotProduct(v1, v2: TVector): Single;
begin
  Result := v2.x * v1.x + v2.y * v1.y + v2.z * v1.z;
end;

function VectorLength(v: PVector): Single;
begin
  Result := Sqrt(v^.x * v^.x + v^.y * v^.y + v^.z * v^.z);
end;

procedure VectorNormalize(v: PVector);
var
  len: Single;
begin
  len := VectorLength(v);
  if len <> 0.0 then
  begin
    v^.x := v^.x / len;
    v^.y := v^.y / len;
    v^.z := v^.z / len;
  end;
end;

function VectorCrossProduct(v1, v2: TVector): TVector;
begin
  Result := NullVector;
  Result.x := v2.z * v1.y - v2.y * v1.z;
  Result.y := v2.x * v1.z - v2.z * v1.x;
  Result.z := v2.y * v1.x - v2.x * v1.y;
end;

function BuildLookAtMatrixLH(eye, at, up: TVector): TMatrix;
var
  zaxis, xaxis, yaxis: TVector;
begin
  zaxis := VectorSubtract(at, eye);
  VectorNormalize(@zaxis);
  xaxis := VectorCrossProduct(up, zaxis);
  VectorNormalize(@xaxis);
  yaxis := VectorCrossProduct(zaxis, xaxis);

  Result[0, 0] := xaxis.x;
  Result[0, 1] := yaxis.x;
  Result[0, 2] := zaxis.x;
  Result[0, 3] := 0.0;

  Result[1, 0] := xaxis.y;
  Result[1, 1] := yaxis.y;
  Result[1, 2] := zaxis.y;
  Result[1, 3] := 0.0;

  Result[2, 0] := xaxis.z;
  Result[2, 1] := yaxis.z;
  Result[2, 2] := zaxis.z;
  Result[2, 3] := 0.0;

  Result[3, 0] := -VectorDotProduct(xaxis, eye);
  Result[3, 1] := -VectorDotProduct(yaxis, eye);
  Result[3, 2] := -VectorDotProduct(zaxis, eye);
  Result[3, 3] := 1.0;
end;

function Vector(x, y, z, w: Single): TVector;
begin
  Result.x := x;
  Result.y := y;
  Result.z := z;
  Result.w := w;
end;

function MatrixMultiply(m1, m2: TMatrix): TMatrix;
var
  i, j: Integer;
begin
  Result := IdentityMatrix;
  for i := 0 to 3 do
    for j := 0 to 3 do
      Result[i, j] := m2[i, 0] * m1[0, j] + m2[i, 1] * m1[1, j] +
                      m2[i, 2] * m1[2, j] + m2[i, 3] * m1[3, j];
end;

procedure MatrixTranslate(x, y, z: Single; var mat: TMatrix);
begin
  mat := IdentityMatrix;
  mat[3, 0] := x;
  mat[3, 1] := y;
  mat[3, 2] := z;
end;

procedure MatrixScale(x, y, z: Single; var mat: TMatrix);
begin
  mat := IdentityMatrix;
  mat[0, 0] := x;
  mat[1, 1] := y;
  mat[2, 2] := z;
end;

procedure MatrixRotateX(angle: Single; var mat: TMatrix);
var
  s, c: Extended;
begin
  SinCos(angle, s, c);
  mat := IdentityMatrix;
  mat[1, 1] := c;
  mat[1, 2] := s;
  mat[2, 1] := -s;
  mat[2, 2] := c;
end;

procedure MatrixRotateY(angle: Single; var mat: TMatrix);
var
  s, c: Extended;
begin
  SinCos(angle, s, c);
  mat := IdentityMatrix;
  mat[0, 0] := c;
  mat[0, 2] := -s;
  mat[2, 0] := s;
  mat[2, 2] := c;
end;

procedure MatrixRotateZ(angle: Single; var mat: TMatrix);
var
  s, c: Extended;
begin
  SinCos(angle, s, c);
  mat := IdentityMatrix;
  mat[0, 0] := c;
  mat[0, 1] := s;
  mat[1, 0] := -s;
  mat[1, 1] := c;
end;

procedure MatrixRotate(x, y, z, angle: Single; var mat: TMatrix);
var
  s, c: Extended;
  v: TVector;
begin
  SinCos(angle, s, c);
  v.x := x;
  v.y := y;
  v.z := z;
  v.w := 0.0;
  VectorNormalize(@v);
  mat := IdentityMatrix;
  mat[0, 0] := (1.0 - c) * v.x * v.x + c;
  mat[0, 1] := (1.0 - c) * v.y * v.x - v.z * s;
  mat[0, 2] := (1.0 - c) * v.z * v.x + v.y * s;
  mat[1, 0] := (1.0 - c) * v.x * v.y + v.z * s;
  mat[1, 1] := (1.0 - c) * v.y * v.y + c;
  mat[1, 2] := (1.0 - c) * v.z * v.y - v.x * s;
  mat[2, 0] := (1.0 - c) * v.x * v.z - v.y * s;
  mat[2, 1] := (1.0 - c) * v.y * v.z + v.x * s;
  mat[2, 2] := (1.0 - c) * v.z * v.z + c;
  mat[3, 3] := 1.0;
end;

function GR_3D_Set_Mode(mode: Boolean): Boolean;
begin
  Result := True;
  if mode <> GR_3DMode then
  begin
    GR_3DMode := mode;
    GR_D3D_Set_Perspective(mode);
    GR_D3D_Set_ZBuffer(GR_3DMode);
    if not GR_D3D_Reset then
    begin
      ShowMessage('Failed to use 3D mode.');
      GR_3DMode := False;
      GR_D3D_Reset;
      Result := False;
    end;
  end;
end;

function GR_3D_Get_Mode: Boolean;
begin
  Result := GR_3DMode;
end;

procedure GR_3D_Clear_Z;
begin
  glClear(GL_DEPTH_BUFFER_BIT);
end;

procedure GR_3D_Set_Depth(depth: Real);
begin
  if GR_3DMode then
    GR_Depth := Min(16000.0, Max(-16000.0, depth))
  else
    GR_Depth := 0.0;
end;

procedure GR_3D_Projection_LookAt(xfrom, yfrom, zfrom, xto, yto, zto, xup, yup, zup: Real);
var
  vEye, vAt, vUp: TVector;
  mv: TMatrix;
  glmat: TGLMatrix;
begin
  World := IdentityMatrix;
  vUp := Vector(xup, yup, zup, 1.0);
  vAt := Vector(xto, yto, zto, 1.0);
  vEye := Vector(xfrom, yfrom, zfrom, 1.0);
  View := BuildLookAtMatrixLH(vEye, vAt, vUp);
  glMatrixMode(GL_MODELVIEW);
  World := IdentityMatrix;
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glLoadMatrixf(@glmat[0]);
end;

procedure GR_3D_Projection_LookAt_Ext(xfrom, yfrom, zfrom, xto, yto, zto, xup, yup, zup, angle, aspect, znear, zfar: Real);
var
  vEye, vAt, vUp: TVector;
  mv: TMatrix;
  glmat: TGLMatrix;
begin
  vUp := Vector(xup, yup, zup, 1.0);
  vAt := Vector(xto, yto, zto, 1.0);
  vEye := Vector(xfrom, yfrom, zfrom, 1.0);
  View := BuildLookAtMatrixLH(vEye, vAt, vUp);
  World := IdentityMatrix;
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glMatrixMode(GL_MODELVIEW);
  glLoadMatrixf(@glmat[0]);
  Projection := BuildProjectionMatrixPerspectiveFovLH(angle, aspect, znear, zfar);
  glmat := CreateGLMatrix(Projection);
  glMatrixMode(GL_PROJECTION);
  glLoadMatrixf(@glmat[0]);
end;

procedure GR_3D_Projection_Ortho(x, y, w, h, angle: Real);
var
  vEye, vAt, vUp: TVector;
  mv: TMatrix;
  glmat: TGLMatrix;
begin
  glMatrixMode(GL_PROJECTION);
  Projection := BuildOrthographicMatrixLH(w, -h, 0.0, 32000.0);
  glmat := CreateGLMatrix(Projection);
  glLoadMatrixf(@glmat[0]);
  glMatrixMode(GL_MODELVIEW);
  vUp := Vector(Sin(-angle * Pi / 180.0), Cos(-angle * Pi / 180.0), 0.0, 1.0);
  vAt := Vector(x + w / 2.0, y + h / 2.0, 0.0, 1.0);
  vEye := Vector(x + w / 2.0, y + h / 2.0, -16000.0, 1.0);
  View := BuildLookAtMatrixLH(vEye, vAt, vUp);
  World := IdentityMatrix;
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glLoadMatrixf(@glmat[0]);
  GR_3D_Set_Depth(-16000.0);
end;

procedure GR_3D_Projection_Perspective(x, y, w, h, angle: Real);
var
  vEye, vAt, vUp: TVector;
  mv: TMatrix;
  glmat: TGLMatrix;
begin
  glMatrixMode(GL_PROJECTION);
  { Faithful 1:1 with original YoYo70 binary: passes w / w and h / h }
  Projection := BuildProjectionMatrixPerspectiveLH(w / w, h / h, 1.0, 32000.0);
  glmat := CreateGLMatrix(Projection);
  glLoadMatrixf(@glmat[0]);
  glMatrixMode(GL_MODELVIEW);
  vUp := Vector(Sin(-angle * Pi / 180.0), Cos(-angle * Pi / 180.0), 0.0, 1.0);
  vAt := Vector(x + w / 2.0, y + h / 2.0, 0.0, 1.0);
  vEye := Vector(x + w / 2.0, y + h / 2.0, -w, 1.0);
  View := BuildLookAtMatrixLH(vEye, vAt, vUp);
  World := IdentityMatrix;
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glLoadMatrixf(@glmat[0]);
end;

procedure GR_3D_Transform_Set_Identity;
var
  mv: TMatrix;
  glmat: TGLMatrix;
begin
  World := IdentityMatrix;
  glMatrixMode(GL_MODELVIEW);
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glLoadMatrixf(@glmat[0]);
end;

procedure GR_3D_Transform_Set_Translation(x, y, z: Real);
var
  mv: TMatrix;
  glmat: TGLMatrix;
begin
  World := IdentityMatrix;
  MatrixTranslate(x, y, z, World);
  glMatrixMode(GL_MODELVIEW);
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glLoadMatrixf(@glmat[0]);
end;

procedure GR_3D_Transform_Set_Scaling(x, y, z: Real);
var
  mv: TMatrix;
  glmat: TGLMatrix;
begin
  World := IdentityMatrix;
  MatrixScale(x, y, z, World);
  glMatrixMode(GL_MODELVIEW);
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glLoadMatrixf(@glmat[0]);
end;

procedure GR_3D_Transform_Set_Rotation_X(angle: Real);
var
  mv: TMatrix;
  glmat: TGLMatrix;
begin
  World := IdentityMatrix;
  MatrixRotateX(-angle * Pi / 180.0, World);
  glMatrixMode(GL_MODELVIEW);
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glLoadMatrixf(@glmat[0]);
end;

procedure GR_3D_Transform_Set_Rotation_Y(angle: Real);
var
  mv: TMatrix;
  glmat: TGLMatrix;
begin
  World := IdentityMatrix;
  MatrixRotateY(-angle * Pi / 180.0, World);
  glMatrixMode(GL_MODELVIEW);
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glLoadMatrixf(@glmat[0]);
end;

procedure GR_3D_Transform_Set_Rotation_Z(angle: Real);
var
  mv: TMatrix;
  glmat: TGLMatrix;
begin
  World := IdentityMatrix;
  MatrixRotateZ(-angle * Pi / 180.0, World);
  glMatrixMode(GL_MODELVIEW);
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glLoadMatrixf(@glmat[0]);
end;

procedure GR_3D_Transform_Set_Rotation_Axis(x, y, z, angle: Real);
var
  mv: TMatrix;
  glmat: TGLMatrix;
begin
  World := IdentityMatrix;
  MatrixRotate(x, y, z, -angle * Pi / 180.0, World);
  glMatrixMode(GL_MODELVIEW);
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glLoadMatrixf(@glmat[0]);
end;

procedure GR_3D_Transform_Add_Translation(x, y, z: Real);
var
  m, mv: TMatrix;
  glmat: TGLMatrix;
begin
  m := IdentityMatrix;
  MatrixTranslate(x, y, z, m);
  World := MatrixMultiply(m, World);
  glMatrixMode(GL_MODELVIEW);
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glLoadMatrixf(@glmat[0]);
end;

procedure GR_3D_Transform_Add_Scaling(x, y, z: Real);
var
  m, mv: TMatrix;
  glmat: TGLMatrix;
begin
  m := IdentityMatrix;
  MatrixScale(x, y, z, m);
  World := MatrixMultiply(m, World);
  glMatrixMode(GL_MODELVIEW);
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glLoadMatrixf(@glmat[0]);
end;

procedure GR_3D_Transform_Add_Rotation_X(angle: Real);
var
  m, mv: TMatrix;
  glmat: TGLMatrix;
begin
  m := IdentityMatrix;
  MatrixRotateX(-angle * Pi / 180.0, m);
  World := MatrixMultiply(m, World);
  glMatrixMode(GL_MODELVIEW);
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glLoadMatrixf(@glmat[0]);
end;

procedure GR_3D_Transform_Add_Rotation_Y(angle: Real);
var
  m, mv: TMatrix;
  glmat: TGLMatrix;
begin
  m := IdentityMatrix;
  MatrixRotateY(-angle * Pi / 180.0, m);
  World := MatrixMultiply(m, World);
  glMatrixMode(GL_MODELVIEW);
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glLoadMatrixf(@glmat[0]);
end;

procedure GR_3D_Transform_Add_Rotation_Z(angle: Real);
var
  m, mv: TMatrix;
  glmat: TGLMatrix;
begin
  m := IdentityMatrix;
  MatrixRotateZ(-angle * Pi / 180.0, m);
  World := MatrixMultiply(m, World);
  glMatrixMode(GL_MODELVIEW);
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glLoadMatrixf(@glmat[0]);
end;

procedure GR_3D_Transform_Add_Rotation_Axis(x, y, z, angle: Real);
var
  m, mv: TMatrix;
  glmat: TGLMatrix;
begin
  m := IdentityMatrix;
  { Faithful 1:1 with original YoYo70 binary: positive angle (unlike Set_Rotation_Axis) }
  MatrixRotate(x, y, z, angle * Pi / 180.0, m);
  World := MatrixMultiply(m, World);
  glMatrixMode(GL_MODELVIEW);
  mv := MatrixMultiply(View, World);
  glmat := CreateGLMatrix(mv);
  glLoadMatrixf(@glmat[0]);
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
  if MStackTop < MAX_MATRIX_STACK - 1 then
  begin
    Inc(MStackTop);
    MStack[MStackTop] := World;
    Result := True;
  end;
end;

function GR_3D_Transform_Stack_Pop: Boolean;
begin
  Result := False;
  if MStackTop >= 0 then
  begin
    World := MStack[MStackTop];
    Dec(MStackTop);
    Result := True;
  end;
end;

function GR_3D_Transform_Stack_Top: Boolean;
begin
  Result := False;
  if MStackTop >= 0 then
  begin
    World := MStack[MStackTop];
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
  c: array[0..3] of Single;
begin
  c[0] := Byte(col) / 255.0;
  c[1] := Byte(col shr 8) / 255.0;
  c[2] := Byte(col shr 16) / 255.0;
  c[3] := 1.0;
  glLightModelfv(GL_LIGHT_MODEL_AMBIENT, @c[0]);
end;

procedure GR_3D_Light_Define_Direction(ind: Integer; dx, dy, dz: Real; col: TColor);
var
  pos: array[0..3] of Single;
  c: array[0..3] of Single;
begin
  pos[0] := dx;
  pos[1] := dy;
  pos[2] := dz;
  pos[3] := 0.0;
  glLightfv(GL_LIGHT0 + ind, GL_POSITION, @pos[0]);
  c[0] := Byte(col) / 255.0;
  c[1] := Byte(col shr 8) / 255.0;
  c[2] := Byte(col shr 16) / 255.0;
  c[3] := Byte(col shr 24) / 255.0;
  glLightfv(GL_LIGHT0 + ind, GL_DIFFUSE, @c[0]);
end;

procedure GR_3D_Light_Define_Point(ind: Integer; x, y, z, range: Real; col: TColor);
var
  pos: array[0..3] of Single;
  c: array[0..3] of Single;
begin
  pos[0] := x;
  pos[1] := y;
  pos[2] := z;
  pos[3] := 1.0;
  glLightfv(GL_LIGHT0 + ind, GL_POSITION, @pos[0]);
  c[0] := Byte(col) / 255.0;
  c[1] := Byte(col shr 8) / 255.0;
  c[2] := Byte(col shr 16) / 255.0;
  c[3] := Byte(col shr 24) / 255.0;
  glLightfv(GL_LIGHT0 + ind, GL_DIFFUSE, @c[0]);
end;

procedure GR_3D_Light_Enable(ind: Integer; enable: Boolean);
begin
  if enable then
    glEnable(GL_LIGHT0 + ind)
  else
    glDisable(GL_LIGHT0 + ind);
end;

procedure GR_3D_Primitive_Begin(kind, tex: Integer);
begin
  Prim_Numb := 0;
  Prim_Kind := kind;
  Prim_Tex := tex;
  Prim_Tex_W := GR_Texture_Get_ActualWidth(tex);
  Prim_Tex_H := GR_Texture_Get_ActualHeight(Prim_Tex);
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
    Prim_V[Prim_Numb].col := GR_Draw_Get_D3DColor;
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
    Prim_V[Prim_Numb].col := GR_Color_To_D3DColor(col, alpha);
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
    Prim_V[Prim_Numb].col := GR_Draw_Get_D3DColor;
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
    Prim_V[Prim_Numb].col := GR_Color_To_D3DColor(col, alpha);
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
    Prim_V[Prim_Numb].col := GR_Draw_Get_D3DColor;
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
    Prim_V[Prim_Numb].col := GR_Color_To_D3DColor(col, alpha);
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
    Prim_V[Prim_Numb].col := GR_Draw_Get_D3DColor;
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
    Prim_V[Prim_Numb].col := GR_Color_To_D3DColor(col, alpha);
    Prim_V[Prim_Numb].tu := u;
    Prim_V[Prim_Numb].tv := v;
    Inc(Prim_Numb);
  end;
end;

procedure GR_3D_Primitive_End;
var
  mode: GLenum;
  i: Integer;
begin
  if (Prim_Kind < 1) or (Prim_Kind > 6) then Exit;
  case Prim_Kind of
    1: mode := GL_POINTS;
    2: mode := GL_LINES;
    3: mode := GL_LINE_STRIP;
    4: mode := GL_TRIANGLES;
    5: mode := GL_TRIANGLE_STRIP;
    6: mode := GL_TRIANGLE_FAN;
  else
    mode := GL_POINTS;
  end;
  GR_Texture_Set(Prim_Tex);
  glBegin(mode);
  for i := 0 to Prim_Numb - 1 do
  begin
    glColor4ub(
      Byte(Prim_V[i].col and $FF),
      Byte((Prim_V[i].col shr 8) and $FF),
      Byte((Prim_V[i].col shr 16) and $FF),
      Byte((Prim_V[i].col shr 24) and $FF));
    glNormal3fv(@Prim_V[i].nx);
    glTexCoord2f(Prim_V[i].tu, Prim_V[i].tv);
    glVertex3f(Prim_V[i].x, Prim_V[i].y, Prim_V[i].z);
  end;
  glEnd;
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
  for i := 0 to 128 do
  begin
    cc[i] := 0.0;
    ss[i] := 0.0;
  end;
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
  for i := 0 to 128 do
  begin
    cc[i] := 0.0;
    ss[i] := 0.0;
  end;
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
  for i := 0 to 128 do
  begin
    cc[i] := 0.0;
    ss[i] := 0.0;
  end;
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
