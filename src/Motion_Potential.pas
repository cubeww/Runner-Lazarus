unit Motion_Potential;

{$mode delphi}

interface

uses
  Instance_Class, Path_Class;

function Motion_Linear_Step(inst: CInstance; x, y, stepsize: Real; obj: Integer; checkall: Boolean): Boolean;
function Motion_Linear_Path(inst: CInstance; path: CPath; xgoal, ygoal, stepsize: Real; obj: Integer; checkall: Boolean): Boolean;
procedure Motion_Potential_Settings(maxrot, rotstep, ahead: Real; onspot: Boolean);
function Motion_Potential_Step(inst: CInstance; x, y, stepsize: Real; obj: Integer; checkall: Boolean): Boolean;
function Motion_Potential_Path(inst: CInstance; path: CPath; xgoal, ygoal, stepsize, factor: Real; obj: Integer; checkall: Boolean): Boolean;

implementation

uses
  Math, Run_Command;

var
  Pot_MaxRot: Real = 30.0;
  Pot_Step: Real = 10.0;
  Pot_Ahead: Real = 3.0;
  Pot_OnSpot: Boolean = True;

function TestFree(inst: CInstance; x, y: Real; obj: Integer; checkall: Boolean): Boolean;
begin
  if obj = -3 then
  begin
    if checkall then
      Result := Command_IsEmpty(inst, x, y)
    else
      Result := Command_IsFree(inst, x, y);
  end
  else
    Result := not Command_IsMeeting(inst, obj, x, y);
end;

function ComputeDir(x1, y1, x2, y2: Real): Real;
var
  dx, dy, d: Real;
begin
  dx := x2 - x1;
  dy := y2 - y1;
  if dx = 0.0 then
  begin
    if dy > 0.0 then
      Result := 270.0
    else if dy < 0.0 then
      Result := 90.0
    else
      Result := 0.0;
  end
  else
  begin
    d := ArcTan2(dy, dx) * 180.0 / Pi;
    if d > 0.0 then
      Result := 360.0 - d
    else
      Result := -d;
  end;
end;

function DiffDir(d1, d2: Real): Real;
var
  diff: Real;
begin
  while d1 < 0.0 do
    d1 := d1 + 360.0;
  while d1 >= 360.0 do
    d1 := d1 - 360.0;
  while d2 < 0.0 do
    d2 := d2 + 360.0;
  while d2 >= 360.0 do
    d2 := d2 - 360.0;
  diff := d2 - d1;
  if diff < 0.0 then
    diff := -diff;
  if diff > 180.0 then
    Result := 360.0 - diff
  else
    Result := diff;
end;

function Motion_Linear_Step(inst: CInstance; x, y, stepsize: Real; obj: Integer; checkall: Boolean): Boolean;
var
  dist, nx, ny, dir: Real;
begin
  if (inst.i_x = x) and (inst.i_y = y) then
  begin
    Result := True;
    Exit;
  end;

  dist := Sqrt((inst.i_x - x) * (inst.i_x - x) + (inst.i_y - y) * (inst.i_y - y));
  if dist <= stepsize then
  begin
    nx := x;
    ny := y;
    Result := True;
  end
  else
  begin
    nx := inst.i_x + (x - inst.i_x) * stepsize / dist;
    ny := inst.i_y + (y - inst.i_y) * stepsize / dist;
    Result := False;
  end;

  if TestFree(inst, nx, ny, obj, checkall) then
  begin
    dir := ComputeDir(inst.i_x, inst.i_y, nx, ny);
    inst.Set_Direction(dir);
    inst.SetPosition(nx, ny);
  end;
end;

function Motion_Linear_Path(inst: CInstance; path: CPath; xgoal, ygoal, stepsize: Real; obj: Integer; checkall: Boolean): Boolean;
var
  ox, oy, odir: Real;
  px, py: Real;
begin
  Result := False;
  if path = nil then
    Exit;
  if stepsize <= 0.0 then
    Exit;

  ox := inst.i_x;
  oy := inst.i_y;
  odir := inst.i_direction;

  path.Clear;
  path.SetKind(0);
  path.SetClosed(False);
  path.AddPoint(inst.i_x, inst.i_y, 100.0);

  Result := True;
  while True do
  begin
    px := inst.i_x;
    py := inst.i_y;
    if Motion_Linear_Step(inst, xgoal, ygoal, stepsize, obj, checkall) then
      Break;
    if (inst.i_x = px) and (inst.i_y = py) then
    begin
      Result := False;
      Break;
    end;
    path.AddPoint(inst.i_x, inst.i_y, 100.0);
  end;

  if Result then
    path.AddPoint(xgoal, ygoal, 100.0);

  inst.SetPosition(ox, oy);
  inst.Set_Direction(odir);
end;

procedure Motion_Potential_Settings(maxrot, rotstep, ahead: Real; onspot: Boolean);
begin
  Pot_MaxRot := Max(1.0, maxrot);
  Pot_Step := Max(1.0, rotstep);
  Pot_Ahead := Max(1.0, ahead);
  Pot_OnSpot := onspot;
end;

function Motion_Potential_Step(inst: CInstance; x, y, stepsize: Real; obj: Integer; checkall: Boolean): Boolean;
var
  dist, goaldir, dd, dir: Real;

  function TryDir(d: Real): Boolean;
  var
    nx, ny: Real;
  begin
    Result := False;
    if DiffDir(d, inst.i_direction) > Pot_MaxRot then
      Exit;
    if not TestFree(inst,
        inst.i_x + Pot_Ahead * stepsize * Cos(d * Pi / 180.0),
        inst.i_y - Pot_Ahead * stepsize * Sin(d * Pi / 180.0),
        obj, checkall) then
      Exit;
    nx := inst.i_x + stepsize * Cos(d * Pi / 180.0);
    ny := inst.i_y - stepsize * Sin(d * Pi / 180.0);
    if TestFree(inst, nx, ny, obj, checkall) then
    begin
      inst.Set_Direction(d);
      inst.SetPosition(nx, ny);
      Result := True;
    end;
  end;

begin
  if (inst.i_x = x) and (inst.i_y = y) then
  begin
    Result := True;
    Exit;
  end;

  dist := Sqrt((inst.i_x - x) * (inst.i_x - x) + (inst.i_y - y) * (inst.i_y - y));
  if dist <= stepsize then
  begin
    if TestFree(inst, x, y, obj, checkall) then
    begin
      dir := ComputeDir(inst.i_x, inst.i_y, x, y);
      inst.Set_Direction(dir);
      inst.SetPosition(x, y);
    end;
    Result := True;
    Exit;
  end;

  goaldir := ComputeDir(inst.i_x, inst.i_y, x, y);
  dd := 0.0;
  Result := False;
  while dd < 180.0 do
  begin
    if TryDir(goaldir - dd) or TryDir(goaldir + dd) then
      Exit;
    dd := dd + Pot_Step;
  end;

  if Pot_OnSpot then
    inst.Set_Direction(inst.i_direction + Pot_MaxRot);
end;

function Motion_Potential_Path(inst: CInstance; path: CPath; xgoal, ygoal, stepsize, factor: Real; obj: Integer; checkall: Boolean): Boolean;
var
  maxdist: Real;
  ox, oy, odir: Real;
begin
  Result := False;
  if path = nil then
    Exit;
  if factor < 1.0 then
    Exit;
  if stepsize <= 0.0 then
    Exit;

  maxdist := factor * Sqrt((xgoal - inst.i_x) * (xgoal - inst.i_x) + (ygoal - inst.i_y) * (ygoal - inst.i_y));
  ox := inst.i_x;
  oy := inst.i_y;
  odir := inst.i_direction;

  path.Clear;
  path.SetKind(0);
  path.SetClosed(False);
  path.AddPoint(inst.i_x, inst.i_y, 100.0);

  Result := True;
  while not Motion_Potential_Step(inst, xgoal, ygoal, stepsize, obj, checkall) do
  begin
    path.AddPoint(inst.i_x, inst.i_y, 100.0);
    if path.i_length > maxdist then
    begin
      Result := False;
      Break;
    end;
  end;

  if Result then
    path.AddPoint(xgoal, ygoal, 100.0);

  inst.SetPosition(ox, oy);
  inst.Set_Direction(odir);
end;

end.
