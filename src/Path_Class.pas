unit Path_Class;

{$mode delphi}

interface

uses
  SysUtils, Support_Stream;

type
  RWayPoint = record
    x: Real;
    y: Real;
    speed: Real;
  end;

  RIntPoint = record
    x: Real;
    y: Real;
    speed: Real;
    l: Real;
  end;

  CPath = class
  public
    i_points: array of RWayPoint;
    i_count: Integer;
    i_kind: Integer;
    i_closed: Boolean;
    i_precision: Integer;
    i_intpoints: array of RIntPoint;
    i_intcount: Integer;
    i_length: Real;

    function GetPoint(ind: Integer): RWayPoint;
    procedure SetKind(k: Integer);
    procedure SetClosed(c: Boolean);
    procedure SetPrecision(p: Integer);
    procedure ComputeLength;
    procedure AddInternalPoint(x, y, sp: Real);
    procedure ComputeLinear;
    procedure ComputeCurved;
    procedure ComputeInternal;
    constructor Create;
    procedure Assign(p: CPath);
    procedure Clear;
    destructor Destroy; override;
    function LoadFromStream(str: CStream): Boolean;
    function AddPoint(x, y, sp: Real): Integer;
    procedure InsertPoint(ind: Integer; x, y, sp: Real);
    procedure ChangePoint(ind: Integer; x, y, sp: Real);
    procedure DeletePoint(ind: Integer);
    procedure GetPosition(pos: Real; var x, y, sp: Real);
    function XPosition(pos: Real): Real;
    function YPosition(pos: Real): Real;
    function Speed(pos: Real): Real;
    procedure Center(var x, y: Real);
    procedure Reverse;
    procedure Mirror;
    procedure Flip;
    procedure Rotate(angle: Real);
    procedure Scale(xscale, yscale: Real);
    procedure Shift(xshift, yshift: Real);
    procedure Append(p: CPath);
    procedure Draw(x, y: Real; absolute: Boolean);

    property point[ind: Integer]: RWayPoint read GetPoint;
    property count: Integer read i_count;
    property number: Integer read i_count;
    property kind: Integer read i_kind write SetKind;
    property closed: Boolean read i_closed write SetClosed;
    property precision: Integer read i_precision write SetPrecision;
    property length: Real read i_length;
  end;

implementation

uses
  Math, Graphics_Draw;

function CPath.GetPoint(ind: Integer): RWayPoint;
begin
  if (ind >= 0) and (ind < i_count) then
    Result := i_points[ind]
  else
  begin
    Result.x := 0.0;
    Result.y := 0.0;
    Result.speed := 1.0;
  end;
end;

procedure CPath.SetKind(k: Integer);
begin
  if (k >= 0) and (k <= 1) then
    i_kind := k
  else
    i_kind := 0;
  ComputeInternal;
end;

procedure CPath.SetClosed(c: Boolean);
begin
  i_closed := c;
  ComputeInternal;
end;

procedure CPath.SetPrecision(p: Integer);
begin
  if p < 0 then p := 0;
  if p > 8 then p := 8;
  i_precision := p;
  ComputeInternal;
end;

procedure CPath.ComputeLength;
var
  i: Integer;
  dx, dy: Real;
begin
  i_length := 0.0;
  if i_intcount > 0 then
  begin
    i_intpoints[0].l := 0.0;
    for i := 1 to i_intcount - 1 do
    begin
      dx := i_intpoints[i].x - i_intpoints[i - 1].x;
      dy := i_intpoints[i].y - i_intpoints[i - 1].y;
      i_length := i_length + Sqrt(dx * dx + dy * dy);
      i_intpoints[i].l := i_length;
    end;
  end;
end;

procedure CPath.AddInternalPoint(x, y, sp: Real);
begin
  Inc(i_intcount);
  if System.Length(i_intpoints) < i_intcount then
    SetLength(i_intpoints, i_intcount + 10);
  i_intpoints[i_intcount - 1].x := x;
  i_intpoints[i_intcount - 1].y := y;
  i_intpoints[i_intcount - 1].speed := sp;
end;

procedure CPath.ComputeLinear;
var
  i: Integer;
begin
  i_intcount := 0;
  if i_count > 0 then
  begin
    for i := 0 to i_count - 1 do
      AddInternalPoint(i_points[i].x, i_points[i].y, i_points[i].speed);
    if i_closed then
      AddInternalPoint(i_points[0].x, i_points[0].y, i_points[0].speed);
  end;
end;

procedure CPath.ComputeCurved;
var
  i, n, p0, p1, p2: Integer;

  procedure HandlePiece(depth: Integer; x1, y1, s1, x2, y2, s2, x3, y3, s3: Real);
  var
    mx, my, ms: Real;
  begin
    if depth = 0 then
      Exit;
    mx := (x1 + x2 + x2 + x3) / 4.0;
    my := (y1 + y2 + y2 + y3) / 4.0;
    ms := (s1 + s2 + s2 + s3) / 4.0;
    if (x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1) > 16.0 then
      HandlePiece(depth - 1, x1, y1, s1, (x1 + x2) / 2.0, (y1 + y2) / 2.0, (s1 + s2) / 2.0, mx, my, ms);
    AddInternalPoint(mx, my, ms);
    if (x2 - x3) * (x2 - x3) + (y2 - y3) * (y2 - y3) > 16.0 then
      HandlePiece(depth - 1, mx, my, ms, (x2 + x3) / 2.0, (y2 + y3) / 2.0, (s2 + s3) / 2.0, x3, y3, s3);
  end;

begin
  i_intcount := 0;
  if i_count > 0 then
  begin
    if not i_closed then
      AddInternalPoint(i_points[0].x, i_points[0].y, i_points[0].speed);
    if i_closed then
      n := i_count - 1
    else
      n := i_count - 3;
    for i := 0 to n do
    begin
      p0 := i mod i_count;
      p1 := (i + 1) mod i_count;
      p2 := (i + 2) mod i_count;
      HandlePiece(
        i_precision,
        (i_points[p0].x + i_points[p1].x) / 2.0,
        (i_points[p0].y + i_points[p1].y) / 2.0,
        (i_points[p0].speed + i_points[p1].speed) / 2.0,
        i_points[p1].x,
        i_points[p1].y,
        i_points[p1].speed,
        (i_points[p1].x + i_points[p2].x) / 2.0,
        (i_points[p1].y + i_points[p2].y) / 2.0,
        (i_points[p1].speed + i_points[p2].speed) / 2.0);
    end;
    if i_closed then
    begin
      if i_intcount > 0 then
        AddInternalPoint(i_intpoints[0].x, i_intpoints[0].y, i_intpoints[0].speed);
    end
    else
      AddInternalPoint(i_points[i_count - 1].x, i_points[i_count - 1].y, i_points[i_count - 1].speed);
  end;
end;

procedure CPath.ComputeInternal;
begin
  if i_kind = 1 then
    ComputeCurved
  else
    ComputeLinear;
  ComputeLength;
end;

constructor CPath.Create;
begin
  inherited Create;
  i_count := 0;
  i_points := nil;
  i_intcount := 0;
  i_intpoints := nil;
  i_kind := 0;
  i_closed := True;
  i_precision := 4;
end;

procedure CPath.Assign(p: CPath);
var
  i: Integer;
begin
  i_kind := p.i_kind;
  i_closed := p.i_closed;
  i_precision := p.i_precision;
  SetLength(i_points, p.i_count);
  i_count := p.i_count;
  for i := 0 to i_count - 1 do
    i_points[i] := p.i_points[i];
  ComputeInternal;
end;

procedure CPath.Clear;
begin
  i_count := 0;
  SetLength(i_points, 0);
  i_intcount := 0;
  SetLength(i_intpoints, 0);
end;

destructor CPath.Destroy;
begin
  Clear;
  inherited Destroy;
end;

function CPath.LoadFromStream(str: CStream): Boolean;
var
  i: Integer;
begin
  Result := False;
  if str.ReadInteger = 530 then
  begin
    i_kind := str.ReadInteger;
    i_closed := str.ReadBoolean;
    i_precision := str.ReadInteger;
    i_count := str.ReadInteger;
    SetLength(i_points, i_count);
    for i := 0 to i_count - 1 do
    begin
      i_points[i].x := str.ReadReal;
      i_points[i].y := str.ReadReal;
      i_points[i].speed := str.ReadReal;
    end;
    ComputeInternal;
    Result := True;
  end;
end;

function CPath.AddPoint(x, y, sp: Real): Integer;
begin
  InsertPoint(i_count, x, y, sp);
  Result := i_count - 1;
end;

procedure CPath.InsertPoint(ind: Integer; x, y, sp: Real);
var
  i: Integer;
begin
  if (ind >= 0) and (ind <= i_count) then
  begin
    Inc(i_count);
    if System.Length(i_points) < i_count then
      SetLength(i_points, i_count + 5);
    for i := i_count - 1 downto ind + 1 do
      i_points[i] := i_points[i - 1];
    i_points[ind].x := x;
    i_points[ind].y := y;
    i_points[ind].speed := sp;
    ComputeInternal;
  end;
end;

procedure CPath.ChangePoint(ind: Integer; x, y, sp: Real);
begin
  if (ind >= 0) and (ind < i_count) then
  begin
    i_points[ind].x := x;
    i_points[ind].y := y;
    i_points[ind].speed := sp;
    ComputeInternal;
  end;
end;

procedure CPath.DeletePoint(ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < i_count) then
  begin
    for i := ind to i_count - 2 do
      i_points[i] := i_points[i + 1];
    Dec(i_count);
    ComputeInternal;
  end;
end;

procedure CPath.GetPosition(pos: Real; var x, y, sp: Real);
var
  i: Integer;
  l, d: Real;
begin
  x := 0.0;
  y := 0.0;
  sp := 100.0;
  if i_intcount <= 0 then
    Exit;
  if (i_intcount = 1) or (i_length = 0.0) then
  begin
    x := i_intpoints[0].x;
    y := i_intpoints[0].y;
    sp := i_intpoints[0].speed;
    Exit;
  end;
  if pos < 0.0 then pos := 0.0;
  if pos > 1.0 then pos := 1.0;
  if pos = 0.0 then
  begin
    x := i_intpoints[0].x;
    y := i_intpoints[0].y;
    sp := i_intpoints[0].speed;
  end
  else if pos = 1.0 then
  begin
    x := i_intpoints[i_intcount - 1].x;
    y := i_intpoints[i_intcount - 1].y;
    sp := i_intpoints[i_intcount - 1].speed;
  end
  else
  begin
    l := pos * i_length;
    i := 0;
    while (i < i_intcount - 2) and (i_intpoints[i + 1].l <= l) do
      Inc(i);
    x := i_intpoints[i].x;
    y := i_intpoints[i].y;
    sp := i_intpoints[i].speed;
    l := l - i_intpoints[i].l;
    d := i_intpoints[i + 1].l - i_intpoints[i].l;
    if d <> 0.0 then
    begin
      x := x + l * (i_intpoints[i + 1].x - i_intpoints[i].x) / d;
      y := y + l * (i_intpoints[i + 1].y - i_intpoints[i].y) / d;
      sp := sp + l * (i_intpoints[i + 1].speed - i_intpoints[i].speed) / d;
    end;
  end;
end;

function CPath.XPosition(pos: Real): Real;
var
  x, y, sp: Real;
begin
  GetPosition(pos, x, y, sp);
  Result := x;
end;

function CPath.YPosition(pos: Real): Real;
var
  x, y, sp: Real;
begin
  GetPosition(pos, x, y, sp);
  Result := y;
end;

function CPath.Speed(pos: Real): Real;
var
  x, y, sp: Real;
begin
  GetPosition(pos, x, y, sp);
  Result := sp;
end;

procedure CPath.Center(var x, y: Real);
var
  i: Integer;
  xmin, xmax, ymin, ymax: Real;
begin
  xmin := 100000000.0;
  xmax := -100000000.0;
  ymin := 100000000.0;
  ymax := -100000000.0;
  for i := 0 to i_count - 1 do
  begin
    if i_points[i].x < xmin then xmin := i_points[i].x;
    if i_points[i].x > xmax then xmax := i_points[i].x;
    if i_points[i].y < ymin then ymin := i_points[i].y;
    if i_points[i].y > ymax then ymax := i_points[i].y;
  end;
  x := (xmin + xmax) / 2.0;
  y := (ymin + ymax) / 2.0;
end;

procedure CPath.Reverse;
var
  i: Integer;
  tmp: RWayPoint;
begin
  if i_count > 1 then
  begin
    for i := 0 to (i_count - 1) div 2 do
    begin
      tmp := i_points[i];
      i_points[i] := i_points[i_count - 1 - i];
      i_points[i_count - 1 - i] := tmp;
    end;
    ComputeInternal;
  end;
end;

procedure CPath.Mirror;
var
  cx, cy: Real;
  i: Integer;
begin
  Center(cx, cy);
  Shift(-cx, -cy);
  for i := 0 to i_count - 1 do
    i_points[i].x := -i_points[i].x;
  Shift(cx, cy);
  ComputeInternal;
end;

procedure CPath.Flip;
var
  cx, cy: Real;
  i: Integer;
begin
  Center(cx, cy);
  Shift(-cx, -cy);
  for i := 0 to i_count - 1 do
    i_points[i].y := -i_points[i].y;
  Shift(cx, cy);
  ComputeInternal;
end;

procedure CPath.Rotate(angle: Real);
var
  cx, cy, xx, yy, rad: Real;
  i: Integer;
begin
  Center(cx, cy);
  Shift(-cx, -cy);
  for i := 0 to i_count - 1 do
  begin
    xx := i_points[i].x;
    yy := i_points[i].y;
    rad := angle * Pi / 180.0;
    i_points[i].x := Cos(rad) * xx + Sin(rad) * yy;
    i_points[i].y := Cos(rad) * yy - Sin(rad) * xx;
  end;
  Shift(cx, cy);
  ComputeInternal;
end;

procedure CPath.Scale(xscale, yscale: Real);
var
  cx, cy: Real;
  i: Integer;
begin
  Center(cx, cy);
  Shift(-cx, -cy);
  for i := 0 to i_count - 1 do
  begin
    i_points[i].x := xscale * i_points[i].x;
    i_points[i].y := yscale * i_points[i].y;
  end;
  Shift(cx, cy);
  ComputeInternal;
end;

procedure CPath.Shift(xshift, yshift: Real);
var
  i: Integer;
begin
  for i := 0 to i_count - 1 do
  begin
    i_points[i].x := i_points[i].x + xshift;
    i_points[i].y := i_points[i].y + yshift;
  end;
  ComputeInternal;
end;

procedure CPath.Append(p: CPath);
var
  i: Integer;
begin
  if (p <> nil) and (p.i_count <> 0) then
  begin
    if System.Length(i_points) < i_count + p.i_count then
      SetLength(i_points, i_count + p.i_count);
    for i := 0 to p.i_count - 1 do
      i_points[i_count + i] := p.i_points[i];
    i_count := i_count + p.i_count;
    ComputeInternal;
  end;
end;

procedure CPath.Draw(x, y: Real; absolute: Boolean);
var
  px, py, sp: Real;
  steps, i: Integer;
begin
  GetPosition(0.0, px, py, sp);
  if not absolute then
  begin
    x := x - px;
    y := y - py;
  end;
  steps := Round(i_length / 4.0);
  if steps <> 0 then
  begin
    GR_Draw_Primitive_Begin(3, -1);
    for i := 0 to steps do
    begin
      GetPosition(i / steps, px, py, sp);
      GR_Draw_Vertex(px + x, py + y);
    end;
    GR_Draw_Primitive_End;
  end;
end;

end.
