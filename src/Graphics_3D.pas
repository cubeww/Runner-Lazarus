unit Graphics_3D;

{$mode delphi}

interface

uses
  Math;

const
  MAX_VERTICES = 1000;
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

implementation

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

end.
