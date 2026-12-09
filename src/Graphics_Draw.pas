unit Graphics_Draw;

{$mode delphi}

interface

uses
  Graphics;

procedure GR_Draw_Set_Color(col: TColor);
procedure GR_Draw_Set_Alpha(alpha: Real);
function GR_Draw_Get_Color: TColor;
function GR_Draw_Get_Alpha: Real;
function GR_Draw_Get_D3DColor: LongWord;

procedure GR_Draw_Clear(col: TColor);
procedure GR_Draw_Clear_Alpha(col: TColor; alpha: Real);

procedure GR_Draw_Point(x, y: Real);
procedure GR_Draw_Point_Ext(x, y: Real; col: TColor);

procedure GR_Draw_Line(x1, y1, x2, y2: Real);
procedure GR_Draw_Line_Width(x1, y1, x2, y2, w: Real);
procedure GR_Draw_Line_Ext(x1, y1, x2, y2: Real; col1, col2: TColor);
procedure GR_Draw_Line_Width_Ext(x1, y1, x2, y2, w: Real; col1, col2: TColor);

procedure GR_Draw_Triangle(x1, y1, x2, y2, x3, y3: Real; outline: Boolean);
procedure GR_Draw_Triangle_Ext(x1, y1, x2, y2, x3, y3: Real; col1, col2, col3: TColor; outline: Boolean);

procedure GR_Draw_Rectangle(x1, y1, x2, y2: Real; outline: Boolean);
procedure GR_Draw_Rectangle_Ext(x1, y1, x2, y2: Real; col1, col2, col3, col4: TColor; outline: Boolean);

procedure GR_Draw_Circle_Precision(prec: Integer);
procedure GR_Draw_Circle(x, y, r: Real; outline: Boolean);
procedure GR_Draw_Circle_Ext(x, y, r: Real; col1, col2: TColor; outline: Boolean);
procedure GR_Draw_Ellipse(x1, y1, x2, y2: Real; outline: Boolean);
procedure GR_Draw_Ellipse_Ext(x1, y1, x2, y2: Real; col1, col2: TColor; outline: Boolean);

procedure GR_Draw_RoundRect(x1, y1, x2, y2, rx, ry: Real; outline: Boolean);
procedure GR_Draw_RoundRect_Ext(x1, y1, x2, y2, rx, ry: Real; col1, col2: TColor; outline: Boolean);

procedure GR_Draw_Primitive_Begin(kind, tex: Integer);
procedure GR_Draw_Vertex(x, y: Real);
procedure GR_Draw_Vertex_Color(x, y: Real; col: TColor; alpha: Real);
procedure GR_Draw_Vertex_Texture(x, y, u, v: Real);
procedure GR_Draw_Vertex_Texture_Color(x, y, u, v: Real; col: TColor; alpha: Real);
procedure GR_Draw_Primitive_End;

procedure GR_Draw_Arrow(x1, y1, x2, y2, size: Real);
procedure GR_Draw_Button(x1, y1, x2, y2: Real; up: Boolean);
procedure GR_Draw_Healthbar(x1, y1, x2, y2, amount: Real;
  backcol, mincol, midcol, maxcol: TColor; dir: Integer;
  showback, showborder: Boolean);

implementation

uses
  Math, GL, Graphics_Support, Graphics_OpenGL, Graphics_Texture, Graphics_3D_GR;

type
  TDrawVertex = packed record
    x, y, z: Single;
    col: LongWord;
  end;

  TPrimVertex = packed record
    x, y, z: Single;
    col: LongWord;
    tu, tv: Single;
  end;

var
  Draw_Color: LongWord = $FF000000;
  Draw_Alpha: Real = 1.0;
  Prim_Numb: Integer = 0;
  Prim_Kind: Integer = 0;
  Prim_Tex: Integer = -1;
  V: array[0..1000] of TDrawVertex;
  Circ_Steps: Integer;
  Circ_Cos: array[0..64] of Real;
  Circ_Sin: array[0..64] of Real;
  Prim_V: array[0..1000] of TPrimVertex;

procedure GR_Draw_Set_Color(col: TColor);
begin
  Draw_Color := GR_Color_To_D3DColor(col, Draw_Alpha);
end;

procedure GR_Draw_Set_Alpha(alpha: Real);
begin
  Draw_Alpha := Min(1.0, Max(0.0, alpha));
  Draw_Color := GR_D3DColor_Change_Alpha(Draw_Color, Draw_Alpha);
end;

function GR_Draw_Get_Color: TColor;
begin
  Result := TColor(Draw_Color);
end;

function GR_Draw_Get_Alpha: Real;
begin
  Result := Draw_Alpha;
end;

function GR_Draw_Get_D3DColor: LongWord;
begin
  Result := Draw_Color;
end;

procedure GR_Draw_Clear(col: TColor);
begin
  glClearColor(
    (col and $FF) / 255.0,
    ((col and $FF00) shr 8) / 255.0,
    ((col and $FF0000) shr 16) / 255.0,
    255.0);
  glClear(GL_COLOR_BUFFER_BIT or GL_DEPTH_BUFFER_BIT);
end;

procedure GR_Draw_Clear_Alpha(col: TColor; alpha: Real);
begin
  glClearColor(
    (col and $FF) / 255.0,
    ((col and $FF00) shr 8) / 255.0,
    ((col and $FF0000) shr 16) / 255.0,
    alpha);
  glClear(GL_COLOR_BUFFER_BIT or GL_DEPTH_BUFFER_BIT);
end;

procedure BeginTexParams;
begin
  glDisable(GL_TEXTURE_2D);
  glEnable(GL_BLEND);
  GR_D3D_Reset_BlendMode;
end;

procedure EndTexParams;
begin
  glEnable(GL_TEXTURE_2D);
end;

procedure GR_Draw_Point(x, y: Real);
begin
  V[0].x := x;
  V[0].y := y;
  V[0].z := GR_Depth;
  V[0].col := Draw_Color;
  BeginTexParams;
  glBegin(GL_POINTS);
  glColor4ub(
    Byte(V[0].col and $FF),
    Byte((V[0].col shr 8) and $FF),
    Byte((V[0].col shr 16) and $FF),
    Byte((V[0].col shr 24) and $FF));
  glVertex3f(V[0].x, V[0].y, V[0].z);
  glEnd;
  EndTexParams;
end;

procedure GR_Draw_Point_Ext(x, y: Real; col: TColor);
begin
  V[0].x := x;
  V[0].y := y;
  V[0].z := GR_Depth;
  V[0].col := GR_Color_To_D3DColor(col, Draw_Alpha);
  BeginTexParams;
  glBegin(GL_POINTS);
  glColor4ub(
    Byte(V[0].col and $FF),
    Byte((V[0].col shr 8) and $FF),
    Byte((V[0].col shr 16) and $FF),
    Byte((V[0].col shr 24) and $FF));
  glVertex3f(V[0].x, V[0].y, V[0].z);
  glEnd;
  EndTexParams;
end;

procedure GR_Draw_Line(x1, y1, x2, y2: Real);
var
  i: Integer;
begin
  V[0].x := x1;
  V[0].y := y1;
  V[0].z := GR_Depth;
  V[0].col := Draw_Color;
  V[1].x := x2;
  V[1].y := y2;
  V[1].z := GR_Depth;
  V[1].col := Draw_Color;
  BeginTexParams;
  glBegin(GL_LINES);
  for i := 0 to 1 do
  begin
    glColor4ub(
      Byte(V[i].col and $FF),
      Byte((V[i].col shr 8) and $FF),
      Byte((V[i].col shr 16) and $FF),
      Byte((V[i].col shr 24) and $FF));
    glVertex3f(V[i].x, V[i].y, V[i].z);
  end;
  glEnd;
  EndTexParams;
end;

procedure GR_Draw_Line_Width(x1, y1, x2, y2, w: Real);
var
  len, dx, dy: Real;
  i: Integer;
begin
  len := Sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1));
  if len = 0.0 then Exit;
  dx := w * 0.5 * (x2 - x1) / len;
  dy := w * 0.5 * (y2 - y1) / len;
  V[0].x := x1 - dy;
  V[0].y := y1 + dx;
  V[0].z := GR_Depth;
  V[0].col := Draw_Color;
  V[1].x := x2 - dy;
  V[1].y := y2 + dx;
  V[1].z := GR_Depth;
  V[1].col := Draw_Color;
  V[2].x := x2 + dy;
  V[2].y := y2 - dx;
  V[2].z := GR_Depth;
  V[2].col := Draw_Color;
  V[3].x := x1 + dy;
  V[3].y := y1 - dx;
  V[3].z := GR_Depth;
  V[3].col := Draw_Color;
  BeginTexParams;
  glBegin(GL_TRIANGLE_FAN);
  for i := 0 to 3 do
  begin
    glColor4ub(
      Byte(V[i].col and $FF),
      Byte((V[i].col shr 8) and $FF),
      Byte((V[i].col shr 16) and $FF),
      Byte((V[i].col shr 24) and $FF));
    glVertex3f(V[i].x, V[i].y, V[i].z);
  end;
  glEnd;
  EndTexParams;
end;

procedure GR_Draw_Line_Ext(x1, y1, x2, y2: Real; col1, col2: TColor);
var
  i: Integer;
begin
  V[0].x := x1;
  V[0].y := y1;
  V[0].z := GR_Depth;
  V[0].col := GR_Color_To_D3DColor(col1, Draw_Alpha);
  V[1].x := x2;
  V[1].y := y2;
  V[1].z := GR_Depth;
  V[1].col := GR_Color_To_D3DColor(col2, Draw_Alpha);
  BeginTexParams;
  glBegin(GL_LINES);
  for i := 0 to 1 do
  begin
    glColor4ub(
      Byte(V[i].col and $FF),
      Byte((V[i].col shr 8) and $FF),
      Byte((V[i].col shr 16) and $FF),
      Byte((V[i].col shr 24) and $FF));
    glVertex3f(V[i].x, V[i].y, V[i].z);
  end;
  glEnd;
  EndTexParams;
end;

procedure GR_Draw_Line_Width_Ext(x1, y1, x2, y2, w: Real; col1, col2: TColor);
var
  len, dx, dy: Real;
  i: Integer;
begin
  len := Sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1));
  if len = 0.0 then Exit;
  dx := w * 0.5 * (x2 - x1) / len;
  dy := w * 0.5 * (y2 - y1) / len;
  V[0].x := x1 - dy;
  V[0].y := y1 + dx;
  V[0].z := GR_Depth;
  V[0].col := GR_Color_To_D3DColor(col1, Draw_Alpha);
  V[1].x := x2 - dy;
  V[1].y := y2 + dx;
  V[1].z := GR_Depth;
  V[1].col := GR_Color_To_D3DColor(col2, Draw_Alpha);
  V[2].x := x2 + dy;
  V[2].y := y2 - dx;
  V[2].z := GR_Depth;
  V[2].col := GR_Color_To_D3DColor(col2, Draw_Alpha);
  V[3].x := x1 + dy;
  V[3].y := y1 - dx;
  V[3].z := GR_Depth;
  V[3].col := GR_Color_To_D3DColor(col1, Draw_Alpha);
  BeginTexParams;
  glBegin(GL_TRIANGLE_FAN);
  for i := 0 to 3 do
  begin
    glColor4ub(
      Byte(V[i].col and $FF),
      Byte((V[i].col shr 8) and $FF),
      Byte((V[i].col shr 16) and $FF),
      Byte((V[i].col shr 24) and $FF));
    glVertex3f(V[i].x, V[i].y, V[i].z);
  end;
  glEnd;
  EndTexParams;
end;

procedure GR_Draw_Triangle(x1, y1, x2, y2, x3, y3: Real; outline: Boolean);
var
  i: Integer;
begin
  V[0].x := x1;
  V[0].y := y1;
  V[0].z := GR_Depth;
  V[0].col := Draw_Color;
  V[1].x := x2;
  V[1].y := y2;
  V[1].z := GR_Depth;
  V[1].col := Draw_Color;
  V[2].x := x3;
  V[2].y := y3;
  V[2].z := GR_Depth;
  V[2].col := Draw_Color;
  BeginTexParams;
  if outline then
  begin
    V[3] := V[0];
    glBegin(GL_LINE_STRIP);
    { Note: original YoYo70 binary loops 0..2 despite copying V[3] := V[0] }
    for i := 0 to 2 do
    begin
      glColor4ub(
        Byte(V[i].col and $FF),
        Byte((V[i].col shr 8) and $FF),
        Byte((V[i].col shr 16) and $FF),
        Byte((V[i].col shr 24) and $FF));
      glVertex3f(V[i].x, V[i].y, V[i].z);
    end;
  end
  else
  begin
    glBegin(GL_TRIANGLES);
    for i := 0 to 2 do
    begin
      glColor4ub(
        Byte(V[i].col and $FF),
        Byte((V[i].col shr 8) and $FF),
        Byte((V[i].col shr 16) and $FF),
        Byte((V[i].col shr 24) and $FF));
      glVertex3f(V[i].x, V[i].y, V[i].z);
    end;
  end;
  glEnd;
  EndTexParams;
end;

procedure GR_Draw_Triangle_Ext(x1, y1, x2, y2, x3, y3: Real; col1, col2, col3: TColor; outline: Boolean);
var
  i: Integer;
begin
  V[0].x := x1;
  V[0].y := y1;
  V[0].z := GR_Depth;
  V[0].col := GR_Color_To_D3DColor(col1, Draw_Alpha);
  V[1].x := x2;
  V[1].y := y2;
  V[1].z := GR_Depth;
  V[1].col := GR_Color_To_D3DColor(col2, Draw_Alpha);
  V[2].x := x3;
  V[2].y := y3;
  V[2].z := GR_Depth;
  V[2].col := GR_Color_To_D3DColor(col3, Draw_Alpha);
  BeginTexParams;
  if outline then
  begin
    glBegin(GL_LINE_STRIP);
    { Note: original YoYo70 binary loops 0..3 without setting V[3] := V[0] }
    for i := 0 to 3 do
    begin
      glColor4ub(
        Byte(V[i].col and $FF),
        Byte((V[i].col shr 8) and $FF),
        Byte((V[i].col shr 16) and $FF),
        Byte((V[i].col shr 24) and $FF));
      glVertex3f(V[i].x, V[i].y, V[i].z);
    end;
  end
  else
  begin
    glBegin(GL_TRIANGLES);
    for i := 0 to 2 do
    begin
      glColor4ub(
        Byte(V[i].col and $FF),
        Byte((V[i].col shr 8) and $FF),
        Byte((V[i].col shr 16) and $FF),
        Byte((V[i].col shr 24) and $FF));
      glVertex3f(V[i].x, V[i].y, V[i].z);
    end;
  end;
  glEnd;
  EndTexParams;
end;

procedure GR_Draw_Rectangle(x1, y1, x2, y2: Real; outline: Boolean);
var
  t: Real;
  i: Integer;
begin
  if x2 < x1 then
  begin
    t := x2;
    x2 := x1;
    x1 := t;
  end;
  if y2 < y1 then
  begin
    t := y2;
    y2 := y1;
    y1 := t;
  end;
  if x2 = Floor(x2) then x2 := x2 + 0.01;
  if y2 = Floor(y2) then y2 := y2 + 0.01;

  V[0].x := x1;
  V[0].y := y1;
  V[0].z := GR_Depth;
  V[0].col := Draw_Color;
  V[1].x := x2;
  V[1].y := y1;
  V[1].z := GR_Depth;
  V[1].col := Draw_Color;
  V[2].x := x2;
  V[2].y := y2;
  V[2].z := GR_Depth;
  V[2].col := Draw_Color;
  V[3].x := x1;
  V[3].y := y2;
  V[3].z := GR_Depth;
  V[3].col := Draw_Color;

  BeginTexParams;
  if outline then
  begin
    V[4] := V[0];
    glBegin(GL_LINE_STRIP);
    for i := 0 to 4 do
    begin
      glColor4ub(
        Byte(V[i].col and $FF),
        Byte((V[i].col shr 8) and $FF),
        Byte((V[i].col shr 16) and $FF),
        Byte((V[i].col shr 24) and $FF));
      glVertex3f(V[i].x, V[i].y, V[i].z);
    end;
  end
  else
  begin
    glBegin(GL_TRIANGLE_FAN);
    for i := 0 to 3 do
    begin
      glColor4ub(
        Byte(V[i].col and $FF),
        Byte((V[i].col shr 8) and $FF),
        Byte((V[i].col shr 16) and $FF),
        Byte((V[i].col shr 24) and $FF));
      glVertex3f(V[i].x, V[i].y, V[i].z);
    end;
  end;
  glEnd;
  EndTexParams;
end;

procedure GR_Draw_Rectangle_Ext(x1, y1, x2, y2: Real; col1, col2, col3, col4: TColor; outline: Boolean);
var
  t: Real;
  i: Integer;
begin
  if x2 < x1 then
  begin
    t := x2;
    x2 := x1;
    x1 := t;
  end;
  if y2 < y1 then
  begin
    t := y2;
    y2 := y1;
    y1 := t;
  end;
  if x2 = Floor(x2) then x2 := x2 + 0.01;
  if y2 = Floor(y2) then y2 := y2 + 0.01;

  V[0].x := x1;
  V[0].y := y1;
  V[0].z := GR_Depth;
  V[0].col := GR_Color_To_D3DColor(col1, Draw_Alpha);
  V[1].x := x2;
  V[1].y := y1;
  V[1].z := GR_Depth;
  V[1].col := GR_Color_To_D3DColor(col2, Draw_Alpha);
  V[2].x := x2;
  V[2].y := y2;
  V[2].z := GR_Depth;
  V[2].col := GR_Color_To_D3DColor(col3, Draw_Alpha);
  V[3].x := x1;
  V[3].y := y2;
  V[3].z := GR_Depth;
  V[3].col := GR_Color_To_D3DColor(col4, Draw_Alpha);

  BeginTexParams;
  if outline then
  begin
    V[4] := V[0];
    glBegin(GL_LINE_STRIP);
    for i := 0 to 4 do
    begin
      glColor4ub(
        Byte(V[i].col and $FF),
        Byte((V[i].col shr 8) and $FF),
        Byte((V[i].col shr 16) and $FF),
        Byte((V[i].col shr 24) and $FF));
      glVertex3f(V[i].x, V[i].y, V[i].z);
    end;
  end
  else
  begin
    glBegin(GL_TRIANGLE_FAN);
    for i := 0 to 3 do
    begin
      glColor4ub(
        Byte(V[i].col and $FF),
        Byte((V[i].col shr 8) and $FF),
        Byte((V[i].col shr 16) and $FF),
        Byte((V[i].col shr 24) and $FF));
      glVertex3f(V[i].x, V[i].y, V[i].z);
    end;
  end;
  glEnd;
  EndTexParams;
end;

procedure GR_Draw_Circle_Precision(prec: Integer);
var
  i: Integer;
begin
  prec := Min(64, Max(4, prec));
  Circ_Steps := (prec div 4) * 4;
  for i := 0 to Circ_Steps do
  begin
    Circ_Cos[i] := Cos(2 * i * Pi / Circ_Steps);
    Circ_Sin[i] := Sin(2 * i * Pi / Circ_Steps);
  end;
end;

procedure _Draw_Ellipse(x1, y1, x2, y2: Real; col1, col2: TColor; outline: Boolean);
var
  rx, ry: Real;
  i: Integer;
begin
  rx := Abs((x1 - x2) / 2.0);
  ry := Abs((y1 - y2) / 2.0);
  V[0].x := (x2 + x1) / 2.0;
  V[0].y := (y2 + y1) / 2.0;
  V[0].z := GR_Depth;
  V[0].col := LongWord(col1);
  for i := 1 to Circ_Steps + 1 do
  begin
    V[i].x := (x2 + x1) / 2.0 + rx * Circ_Cos[i - 1];
    V[i].y := (y2 + y1) / 2.0 + ry * Circ_Sin[i - 1];
    V[i].z := GR_Depth;
    V[i].col := LongWord(col2);
  end;
  BeginTexParams;
  if outline then
  begin
    V[0] := V[Circ_Steps];
    glBegin(GL_LINE_STRIP);
    for i := 0 to Circ_Steps do
    begin
      glColor4ub(
        Byte(V[i].col and $FF),
        Byte((V[i].col shr 8) and $FF),
        Byte((V[i].col shr 16) and $FF),
        Byte((V[i].col shr 24) and $FF));
      glVertex3f(V[i].x, V[i].y, V[i].z);
    end;
  end
  else
  begin
    glBegin(GL_TRIANGLE_FAN);
    for i := 0 to Circ_Steps + 1 do
    begin
      glColor4ub(
        Byte(V[i].col and $FF),
        Byte((V[i].col shr 8) and $FF),
        Byte((V[i].col shr 16) and $FF),
        Byte((V[i].col shr 24) and $FF));
      glVertex3f(V[i].x, V[i].y, V[i].z);
    end;
  end;
  glEnd;
  EndTexParams;
end;

procedure GR_Draw_Circle(x, y, r: Real; outline: Boolean);
begin
  _Draw_Ellipse(x - r, y - r, x + r, y + r, TColor(Draw_Color), TColor(Draw_Color), outline);
end;

procedure GR_Draw_Circle_Ext(x, y, r: Real; col1, col2: TColor; outline: Boolean);
begin
  _Draw_Ellipse(x - r, y - r, x + r, y + r,
    TColor(GR_Color_To_D3DColor(col1, Draw_Alpha)),
    TColor(GR_Color_To_D3DColor(col2, Draw_Alpha)),
    outline);
end;

procedure GR_Draw_Ellipse(x1, y1, x2, y2: Real; outline: Boolean);
begin
  _Draw_Ellipse(x1, y1, x2, y2, TColor(Draw_Color), TColor(Draw_Color), outline);
end;

procedure GR_Draw_Ellipse_Ext(x1, y1, x2, y2: Real; col1, col2: TColor; outline: Boolean);
begin
  _Draw_Ellipse(x1, y1, x2, y2,
    TColor(GR_Color_To_D3DColor(col1, Draw_Alpha)),
    TColor(GR_Color_To_D3DColor(col2, Draw_Alpha)),
    outline);
end;

procedure _Draw_RoundRect(x1, y1, x2, y2, rx, ry: Real; col1, col2: TColor; outline: Boolean);
var
  cx, cy, dx, dy: Real;
  i: Integer;
begin
  if rx > Abs(x2 - x1) then rx := Abs(x2 - x1);
  if ry > Abs(y2 - y1) then ry := Abs(y2 - y1);
  cx := (x2 + x1) / 2.0;
  cy := (y2 + y1) / 2.0;
  dx := Abs(x2 - x1) / 2.0 - rx / 2.0;
  dy := Abs(y2 - y1) / 2.0 - ry / 2.0;
  V[0].x := cx;
  V[0].y := cy;
  V[0].z := GR_Depth;
  V[0].col := LongWord(col1);

  for i := 0 to Circ_Steps div 4 do
  begin
    V[i + 1].x := cx + dx + rx * Circ_Cos[i] / 2.0;
    V[i + 1].y := cy + dy + ry * Circ_Sin[i] / 2.0;
    V[i + 1].z := GR_Depth;
    V[i + 1].col := LongWord(col2);
  end;
  for i := Circ_Steps div 4 to Circ_Steps div 2 do
  begin
    V[i + 2].x := cx - dx + rx * Circ_Cos[i] / 2.0;
    V[i + 2].y := cy + dy + ry * Circ_Sin[i] / 2.0;
    V[i + 2].z := GR_Depth;
    V[i + 2].col := LongWord(col2);
  end;
  for i := Circ_Steps div 2 to 3 * (Circ_Steps div 4) do
  begin
    V[i + 3].x := cx - dx + rx * Circ_Cos[i] / 2.0;
    V[i + 3].y := cy - dy + ry * Circ_Sin[i] / 2.0;
    V[i + 3].z := GR_Depth;
    V[i + 3].col := LongWord(col2);
  end;
  for i := 3 * (Circ_Steps div 4) to Circ_Steps do
  begin
    V[i + 4].x := cx + dx + rx * Circ_Cos[i] / 2.0;
    V[i + 4].y := cy - dy + ry * Circ_Sin[i] / 2.0;
    V[i + 4].z := GR_Depth;
    V[i + 4].col := LongWord(col2);
  end;

  V[Circ_Steps + 5] := V[1];
  BeginTexParams;
  if outline then
  begin
    V[0] := V[Circ_Steps + 5];
    glBegin(GL_LINE_STRIP);
    for i := 0 to Circ_Steps + 5 do
    begin
      glColor4ub(
        Byte(V[i].col and $FF),
        Byte((V[i].col shr 8) and $FF),
        Byte((V[i].col shr 16) and $FF),
        Byte((V[i].col shr 24) and $FF));
      glVertex3f(V[i].x, V[i].y, V[i].z);
    end;
  end
  else
  begin
    glBegin(GL_TRIANGLE_FAN);
    for i := 0 to Circ_Steps + 5 do
    begin
      glColor4ub(
        Byte(V[i].col and $FF),
        Byte((V[i].col shr 8) and $FF),
        Byte((V[i].col shr 16) and $FF),
        Byte((V[i].col shr 24) and $FF));
      glVertex3f(V[i].x, V[i].y, V[i].z);
    end;
  end;
  glEnd;
  EndTexParams;
end;

procedure GR_Draw_RoundRect(x1, y1, x2, y2, rx, ry: Real; outline: Boolean);
var
  t: Real;
begin
  if x2 < x1 then
  begin
    t := x2;
    x2 := x1;
    x1 := t;
  end;
  if y2 < y1 then
  begin
    t := y2;
    y2 := y1;
    y1 := t;
  end;
  if x2 = Floor(x2) then x2 := x2 + 0.01;
  if y2 = Floor(y2) then y2 := y2 + 0.01;
  _Draw_RoundRect(x1, y1, x2, y2, rx, ry, TColor(Draw_Color), TColor(Draw_Color), outline);
end;

procedure GR_Draw_RoundRect_Ext(x1, y1, x2, y2, rx, ry: Real; col1, col2: TColor; outline: Boolean);
var
  t: Real;
begin
  if x2 < x1 then
  begin
    t := x2;
    x2 := x1;
    x1 := t;
  end;
  if y2 < y1 then
  begin
    t := y2;
    y2 := y1;
    y1 := t;
  end;
  if x2 = Floor(x2) then x2 := x2 + 0.01;
  if y2 = Floor(y2) then y2 := y2 + 0.01;
  _Draw_RoundRect(x1, y1, x2, y2, rx, ry,
    TColor(GR_Color_To_D3DColor(col1, Draw_Alpha)),
    TColor(GR_Color_To_D3DColor(col2, Draw_Alpha)),
    outline);
end;

procedure GR_Draw_Primitive_Begin(kind, tex: Integer);
begin
  Prim_Numb := 0;
  Prim_Kind := kind;
  Prim_Tex := tex;
end;

procedure GR_Draw_Vertex(x, y: Real);
begin
  if Prim_Numb <= 1000 then
  begin
    Prim_V[Prim_Numb].x := x;
    Prim_V[Prim_Numb].y := y;
    Prim_V[Prim_Numb].z := GR_Depth;
    Prim_V[Prim_Numb].col := Draw_Color;
    Prim_V[Prim_Numb].tu := 0.0;
    Prim_V[Prim_Numb].tv := 0.0;
    Inc(Prim_Numb);
  end;
end;

procedure GR_Draw_Vertex_Color(x, y: Real; col: TColor; alpha: Real);
begin
  if Prim_Numb <= 1000 then
  begin
    Prim_V[Prim_Numb].x := x;
    Prim_V[Prim_Numb].y := y;
    Prim_V[Prim_Numb].z := GR_Depth;
    Prim_V[Prim_Numb].col := GR_Color_To_D3DColor(col, alpha);
    Prim_V[Prim_Numb].tu := 0.0;
    Prim_V[Prim_Numb].tv := 0.0;
    Inc(Prim_Numb);
  end;
end;

procedure GR_Draw_Vertex_Texture(x, y, u, v: Real);
begin
  if Prim_Numb <= 1000 then
  begin
    Prim_V[Prim_Numb].x := x;
    Prim_V[Prim_Numb].y := y;
    Prim_V[Prim_Numb].z := GR_Depth;
    Prim_V[Prim_Numb].col := Draw_Color;
    Prim_V[Prim_Numb].tu := u;
    Prim_V[Prim_Numb].tv := v;
    Inc(Prim_Numb);
  end;
end;

procedure GR_Draw_Vertex_Texture_Color(x, y, u, v: Real; col: TColor; alpha: Real);
begin
  if Prim_Numb <= 1000 then
  begin
    Prim_V[Prim_Numb].x := x;
    Prim_V[Prim_Numb].y := y;
    Prim_V[Prim_Numb].z := GR_Depth;
    Prim_V[Prim_Numb].col := GR_Color_To_D3DColor(col, alpha);
    Prim_V[Prim_Numb].tu := u;
    Prim_V[Prim_Numb].tv := v;
    Inc(Prim_Numb);
  end;
end;

procedure GR_Draw_Primitive_End;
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
    glTexCoord2f(Prim_V[i].tu, Prim_V[i].tv);
    glVertex3f(Prim_V[i].x, Prim_V[i].y, Prim_V[i].z);
  end;
  glEnd;
  GR_Texture_Set(-1);
end;

procedure GR_Draw_Arrow(x1, y1, x2, y2, size: Real);
var
  len, dx, dy: Real;
begin
  len := Sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1));
  if len = 0.0 then Exit;
  if size > len then size := len;
  dx := (x2 - x1) * size / len;
  dy := (y2 - y1) * size / len;
  GR_Draw_Line(x1, y1, x2, y2);
  GR_Draw_Triangle(
    x2 - dx - dy / 3.0, y2 - dy + dx / 3.0,
    x2, y2,
    x2 - dx + dy / 3.0, y2 - dy - dx / 3.0,
    False);
end;

procedure GR_Draw_Button(x1, y1, x2, y2: Real; up: Boolean);
begin
  if up then
  begin
    GR_Draw_Triangle_Ext(x1, y1, x2, y1, x1, y2, clWhite, clWhite, clWhite, False);
    GR_Draw_Triangle_Ext(x1, y2, x2, y1, x2, y2, clGray, clGray, clGray, False);
  end
  else
  begin
    GR_Draw_Triangle_Ext(x1, y1, x2, y1, x1, y2, clGray, clGray, clGray, False);
    GR_Draw_Triangle_Ext(x1, y2, x2, y1, x2, y2, clWhite, clWhite, clWhite, False);
  end;
  GR_Draw_Rectangle(x1 + 2.0, y1 + 2.0, x2 - 2.0, y2 - 2.0, False);
end;

procedure GR_Draw_Healthbar(x1, y1, x2, y2, amount: Real;
  backcol, mincol, midcol, maxcol: TColor; dir: Integer;
  showback, showborder: Boolean);
var
  frac, xx1, yy1, xx2, yy2: Real;
  col: TColor;
begin
  if showback then
  begin
    GR_Draw_Rectangle_Ext(x1, y1, x2, y2, backcol, backcol, backcol, backcol, False);
    if showborder then
      GR_Draw_Rectangle_Ext(x1, y1, x2, y2, clBlack, clBlack, clBlack, clBlack, True);
  end;
  if amount < 0.0 then amount := 0.0;
  if amount > 100.0 then amount := 100.0;
  frac := amount / 100.0;
  case dir of
    0:
      begin
        xx1 := x1;
        yy1 := y1;
        xx2 := x1 + frac * (x2 - x1);
        yy2 := y2;
      end;
    1:
      begin
        xx1 := x2 - frac * (x2 - x1);
        yy1 := y1;
        xx2 := x2;
        yy2 := y2;
      end;
    2:
      begin
        xx1 := x1;
        yy1 := y1;
        xx2 := x2;
        yy2 := y1 + frac * (y2 - y1);
      end;
    3:
      begin
        xx1 := x1;
        yy1 := y2 - frac * (y2 - y1);
        xx2 := x2;
        yy2 := y2;
      end;
  else
    xx1 := x1;
    yy1 := y1;
    xx2 := x1 + frac * (x2 - x1);
    yy2 := y2;
  end;
  if amount <= 50.0 then
    col := GR_Color_Merge(mincol, midcol, amount / 50.0)
  else
    col := GR_Color_Merge(midcol, maxcol, (amount - 50.0) / 50.0);
  GR_Draw_Rectangle_Ext(xx1, yy1, xx2, yy2, col, col, col, col, False);
  if showborder then
    GR_Draw_Rectangle_Ext(xx1, yy1, xx2, yy2, clBlack, clBlack, clBlack, clBlack, True);
end;

initialization
  GR_Draw_Circle_Precision(24);

end.
