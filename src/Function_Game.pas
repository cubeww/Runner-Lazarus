unit Function_Game;

{$mode delphi}

interface

procedure InitGameFunctions;

implementation

uses
  SysUtils, Types, Math,
  Code_Main, Code_Function, Code_Error,
  Instance_Class, Object_Class, Sprite_Main, Path_Main,
  Room_Class, Room_Main, Event_Main, Run_Global, Run_Command,
  Motion_Potential, Motion_Grid, Graphics_Transition, Support_Various,
  Variable_BuiltIn, Graphics_Direct3D;

function F_MoveRandom(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  x1, x2, y1, y2, hsnap, vsnap, tries: Integer;
  xx, yy: Real;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  x1 := 0;
  x2 := Run_Room.r_width;
  y1 := 0;
  y2 := Run_Room.r_height;
  if Sprite_Exists(inst.i_spriteindex) or Sprite_Exists(inst.i_maskindex) then
  begin
    x1 := Round(inst.i_x - inst.i_bbox.Left);
    x2 := Round(x2 + inst.i_x - inst.i_bbox.Right);
    y1 := Round(inst.i_y - inst.i_bbox.Top);
    y2 := Round(y2 + inst.i_y - inst.i_bbox.Bottom);
  end;
  hsnap := Round(args[0].val);
  vsnap := Round(args[1].val);
  tries := 0;
  while tries < 100 do
  begin
    Inc(tries);
    xx := x1 + Random(x2 - x1);
    if hsnap > 0 then
      xx := hsnap * Floor(xx / hsnap);
    yy := y1 + Random(y2 - y1);
    if vsnap > 0 then
      yy := vsnap * Floor(yy / vsnap);
    if Command_IsFree(inst, xx, yy) then
    begin
      inst.SetPosition(xx, yy);
      Exit;
    end;
  end;
end;

function F_PlaceEmpty(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(Command_IsEmpty(inst, args[0].val, args[1].val));
end;

function F_PlaceFree(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(Command_IsFree(inst, args[0].val, args[1].val));
end;

function F_PlaceMeeting(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  obj: Integer;
begin
  Result.kind := VALUE_REAL;
  obj := Round(args[2].val);
  if (obj = -1) and (inst <> nil) then
    obj := inst.i_id;
  if (obj = -2) and (other <> nil) then
    obj := other.i_id;
  Result.val := Ord(Command_IsMeeting(inst, obj, args[0].val, args[1].val));
end;

function F_PlaceSnapped(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if ((args[0].val <= 0.0) or (Abs(inst.i_x - Round(inst.i_x / args[0].val) * args[0].val) < 0.001)) and
     ((args[1].val <= 0.0) or (Abs(inst.i_y - Round(inst.i_y / args[1].val) * args[1].val) < 0.001)) then
    Result.val := 1.0;
end;

function F_MoveSnap(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_Snap(inst, args[0].val, args[1].val);
end;

function F_MoveTowardsPoint(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_MoveTowards(inst, args[0].val, args[1].val, args[2].val);
end;

function F_MoveBounceSolid(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_Bounce(inst, args[0].val >= 0.5, False);
end;

function F_MoveBounceAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_Bounce(inst, args[0].val >= 0.5, True);
end;

function F_MoveContact(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Command_IsFree(inst, inst.i_x, inst.i_y) then
    Command_MoveContact(inst, args[0].val, -1.0, False)
  else
    Command_MoveOutside(inst, args[0].val, -1.0, False);
end;

function F_MoveContactSolid(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_MoveContact(inst, args[0].val, args[1].val, False);
end;

function F_MoveContactAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_MoveContact(inst, args[0].val, args[1].val, True);
end;

function F_MoveOutsideSolid(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_MoveOutside(inst, args[0].val, args[1].val, False);
end;

function F_MoveOutsideAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_MoveOutside(inst, args[0].val, args[1].val, True);
end;

function F_MoveWrap(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if args[0].val >= 0.5 then
  begin
    if inst.i_x < -args[2].val then
      inst.SetPosition(inst.i_x + Run_Room.r_width + 2.0 * args[2].val, inst.i_y);
    if inst.i_x > Run_Room.r_width + args[2].val then
      inst.SetPosition(inst.i_x - Run_Room.r_width - 2.0 * args[2].val, inst.i_y);
  end;
  if args[1].val >= 0.5 then
  begin
    if inst.i_y < -args[2].val then
      inst.SetPosition(inst.i_x, inst.i_y + Run_Room.r_height + 2.0 * args[2].val);
    if inst.i_y > Run_Room.r_height + args[2].val then
      inst.SetPosition(inst.i_x, inst.i_y - Run_Room.r_height - 2.0 * args[2].val);
  end;
end;

function F_MotionSet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  inst.Set_Direction(args[0].val);
  inst.Set_Speed(args[1].val);
end;

function F_MotionAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  inst.AddTo_Speed(args[0].val, args[1].val);
end;

function F_DistanceToPoint(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  dx, dy: Real;
begin
  Result.kind := VALUE_REAL;
  dx := 0.0;
  dy := 0.0;
  if args[0].val > inst.i_bbox.Right then
    dx := args[0].val - inst.i_bbox.Right;
  if args[0].val < inst.i_bbox.Left then
    dx := args[0].val - inst.i_bbox.Left;
  if args[1].val > inst.i_bbox.Bottom then
    dy := args[1].val - inst.i_bbox.Bottom;
  if args[1].val < inst.i_bbox.Top then
    dy := args[1].val - inst.i_bbox.Top;
  Result.val := Sqrt(dx * dx + dy * dy);
end;

function F_DistanceToObject(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  obj, i: Integer;
  d: Real;

  function FindDist(ii: CInstance): Real;
  var
    dx, dy: Real;
  begin
    if (ii = nil) or (ii = inst) or ii.i_marked then
    begin
      Result := 1000000.0;
      Exit;
    end;
    dx := 0.0;
    dy := 0.0;
    if ii.i_bbox.Left > inst.i_bbox.Right then
      dx := ii.i_bbox.Left - inst.i_bbox.Right;
    if ii.i_bbox.Right < inst.i_bbox.Left then
      dx := ii.i_bbox.Right - inst.i_bbox.Left;
    if ii.i_bbox.Top > inst.i_bbox.Bottom then
      dy := ii.i_bbox.Top - inst.i_bbox.Bottom;
    if ii.i_bbox.Bottom < inst.i_bbox.Top then
      dy := ii.i_bbox.Bottom - inst.i_bbox.Top;
    Result := Sqrt(dx * dx + dy * dy);
  end;

begin
  Result.kind := VALUE_REAL;
  Result.val := 1000000.0;
  obj := Round(args[0].val);
  if obj = -2 then
  begin
    d := FindDist(other);
    if d < Result.val then
      Result.val := d;
  end
  else if obj = -3 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      d := FindDist(Run_Room.GetInstance(i));
      if d < Result.val then
        Result.val := d;
    end;
  end
  else if obj >= 100000 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      if Run_Room.GetInstance(i).i_id = obj then
      begin
        d := FindDist(Run_Room.GetInstance(i));
        if d < Result.val then
          Result.val := d;
        Exit;
      end;
    end;
  end
  else
  begin
    for i := 0 to Run_Room.Obj_Number_Recursive(obj) - 1 do
    begin
      d := FindDist(Run_Room.Obj_Instance_Recursive(obj, i));
      if d < Result.val then
        Result.val := d;
    end;
  end;
end;

function F_PathStart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  inst.Assign_Path(Round(args[0].val), args[1].val, 1.0, 0.0, args[3].val < 0.5, Round(args[2].val));
end;

function F_PathEnd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  inst.Assign_Path(-1, 0.0, 1.0, 0.0, False, 0);
end;

function F_MPLinearStep(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(Motion_Linear_Step(inst, args[0].val, args[1].val, args[2].val, -3, args[3].val >= 0.5));
end;

function F_MPPotentialStep(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(Motion_Potential_Step(inst, args[0].val, args[1].val, args[2].val, -3, args[3].val >= 0.5));
end;

function F_MPLinearStepObject(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(Motion_Linear_Step(inst, args[0].val, args[1].val, args[2].val, Round(args[3].val), True));
end;

function F_MPPotentialStepObject(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(Motion_Potential_Step(inst, args[0].val, args[1].val, args[2].val, Round(args[3].val), True));
end;

function F_MPPotentialSettings(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Motion_Potential_Settings(args[0].val, args[1].val, args[2].val, args[3].val >= 0.5);
end;

function F_MPLinearPath(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if not Path_Exists(Round(args[0].val)) then
  begin
    Error_Show_Action('Trying to assign to a non-existing path.', False);
    Exit;
  end;
  Result.val := Ord(Motion_Linear_Path(
    inst, Path_Data(Round(args[0].val)),
    args[1].val, args[2].val, args[3].val,
    -3, args[4].val >= 0.5));
end;

function F_MPPotentialPath(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if not Path_Exists(Round(args[0].val)) then
  begin
    Error_Show_Action('Trying to assign to a non-existing path.', False);
    Exit;
  end;
  Result.val := Ord(Motion_Potential_Path(
    inst, Path_Data(Round(args[0].val)),
    args[1].val, args[2].val, args[3].val, args[4].val,
    -3, args[5].val >= 0.5));
end;

function F_MPLinearPathObject(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if not Path_Exists(Round(args[0].val)) then
  begin
    Error_Show_Action('Trying to assign to a non-existing path.', False);
    Exit;
  end;
  Result.val := Ord(Motion_Linear_Path(
    inst, Path_Data(Round(args[0].val)),
    args[1].val, args[2].val, args[3].val,
    Round(args[4].val), True));
end;

function F_MPPotentialPathObject(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if not Path_Exists(Round(args[0].val)) then
  begin
    Error_Show_Action('Trying to assign to a non-existing path.', False);
    Exit;
  end;
  Result.val := Ord(Motion_Potential_Path(
    inst, Path_Data(Round(args[0].val)),
    args[1].val, args[2].val, args[3].val, args[4].val,
    Round(args[5].val), True));
end;

function F_MPGridCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Motion_Grid_Create(
    Round(args[0].val), Round(args[1].val),
    Round(args[2].val), Round(args[3].val),
    Round(args[4].val), Round(args[5].val));
end;

function F_MPGridDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Motion_Grid_Destroy(Round(args[0].val));
end;

function F_MPGridClearAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Motion_Grid_ClearAll(Round(args[0].val));
end;

function F_MPGridClearCell(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Motion_Grid_ClearCell(Round(args[0].val), Round(args[1].val), Round(args[2].val));
end;

function F_MPGridClearRectangle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Motion_Grid_ClearRectangle(
    Round(args[0].val), Round(args[1].val), Round(args[2].val),
    Round(args[3].val), Round(args[4].val));
end;

function F_MPGridAddCell(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Motion_Grid_AddCell(Round(args[0].val), Round(args[1].val), Round(args[2].val));
end;

function F_MPGridAddRectangle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Motion_Grid_AddRectangle(
    Round(args[0].val), Round(args[1].val), Round(args[2].val),
    Round(args[3].val), Round(args[4].val));
end;

function F_MPGridAddInstances(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  obj, i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  obj := Round(args[1].val);
  case obj of
    -1:
      Motion_Grid_AddInstance(Round(args[0].val), inst, args[2].val >= 0.5);
    -2:
      Motion_Grid_AddInstance(Round(args[0].val), other, args[2].val >= 0.5);
    -3:
      for i := 0 to Run_Room.r_inumb - 1 do
        Motion_Grid_AddInstance(Round(args[0].val), Run_Room.GetInstance(i), args[2].val >= 0.5);
  else
    if obj >= 100000 then
    begin
      for i := 0 to Run_Room.r_inumb - 1 do
      begin
        if Run_Room.GetInstance(i).i_id = obj then
        begin
          Motion_Grid_AddInstance(Round(args[0].val), Run_Room.GetInstance(i), args[2].val >= 0.5);
          Exit;
        end;
      end;
    end
    else
    begin
      for i := 0 to Run_Room.Obj_Number_Recursive(obj) - 1 do
        Motion_Grid_AddInstance(Round(args[0].val), Run_Room.Obj_Instance_Recursive(obj, i), args[2].val >= 0.5);
    end;
  end;
end;

function F_MPGridPath(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if not Path_Exists(Round(args[1].val)) then
  begin
    Error_Show_Action('Trying to assign to a non-existing path.', False);
    Exit;
  end;
  Result.val := Ord(Motion_Grid_Path(
    Round(args[0].val), Path_Data(Round(args[1].val)),
    Round(args[2].val), Round(args[3].val),
    Round(args[4].val), Round(args[5].val),
    args[6].val >= 0.5));
end;

function F_MPGridDraw(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Motion_Grid_Draw(Round(args[0].val));
end;

function F_CollisionPoint(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  res: CInstance;
begin
  res := Command_CollisionPoint(
    inst, args[0].val, args[1].val,
    Round(args[2].val), args[3].val >= 0.5, args[4].val >= 0.5);
  Result.kind := VALUE_REAL;
  if res <> nil then
    Result.val := res.i_id
  else
    Result.val := -4.0;
end;

function F_CollisionRectangle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  res: CInstance;
begin
  res := Command_CollisionRectangle(
    inst, args[0].val, args[1].val, args[2].val, args[3].val,
    Round(args[4].val), args[5].val >= 0.5, args[6].val >= 0.5);
  Result.kind := VALUE_REAL;
  if res <> nil then
    Result.val := res.i_id
  else
    Result.val := -4.0;
end;

function F_CollisionEllipse(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  res: CInstance;
begin
  res := Command_CollisionEllipse(
    inst, args[0].val, args[1].val, args[2].val, args[3].val,
    Round(args[4].val), args[5].val >= 0.5, args[6].val >= 0.5);
  Result.kind := VALUE_REAL;
  if res <> nil then
    Result.val := res.i_id
  else
    Result.val := -4.0;
end;

function F_CollisionCircle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  res: CInstance;
begin
  res := Command_CollisionEllipse(
    inst,
    args[0].val - args[2].val, args[1].val - args[2].val,
    args[0].val + args[2].val, args[1].val + args[2].val,
    Round(args[3].val), args[4].val >= 0.5, args[5].val >= 0.5);
  Result.kind := VALUE_REAL;
  if res <> nil then
    Result.val := res.i_id
  else
    Result.val := -4.0;
end;

function F_CollisionLine(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  res: CInstance;
begin
  res := Command_CollisionLine(
    inst, args[0].val, args[1].val, args[2].val, args[3].val,
    Round(args[4].val), args[5].val >= 0.5, args[6].val >= 0.5);
  Result.kind := VALUE_REAL;
  if res <> nil then
    Result.val := res.i_id
  else
    Result.val := -4.0;
end;

function F_InstanceFind(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  obj, n, count, i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -4.0;
  obj := Round(args[0].val);
  n := Round(args[1].val);
  count := -1;
  if obj = -3 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      if not Run_Room.GetInstance(i).i_marked then
        Inc(count);
      if count = n then
      begin
        Result.val := Run_Room.GetInstance(i).i_id;
        Exit;
      end;
    end;
  end
  else if obj >= 100000 then
  begin
    if n = 0 then
    begin
      for i := 0 to Run_Room.r_inumb - 1 do
      begin
        if (not Run_Room.GetInstance(i).i_marked) and (Run_Room.GetInstance(i).i_id = obj) then
        begin
          Result.val := Run_Room.GetInstance(i).i_id;
          Exit;
        end;
      end;
    end;
  end
  else
  begin
    for i := 0 to Run_Room.Obj_Number_Recursive(obj) - 1 do
    begin
      if not Run_Room.Obj_Instance_Recursive(obj, i).i_marked then
        Inc(count);
      if count = n then
      begin
        Result.val := Run_Room.Obj_Instance_Recursive(obj, i).i_id;
        Exit;
      end;
    end;
  end;
end;

function F_InstanceExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  obj, i: Integer;
begin
  Result.kind := VALUE_REAL;
  obj := Round(args[0].val);
  if obj = -1 then
    Result.val := Ord((inst <> nil) and (not inst.i_marked))
  else if obj = -2 then
    Result.val := Ord((other <> nil) and (not other.i_marked))
  else
  begin
    Result.val := 0.0;
    if obj = -3 then
    begin
      for i := 0 to Run_Room.r_inumb - 1 do
      begin
        if not Run_Room.GetInstance(i).i_marked then
        begin
          Result.val := 1.0;
          Exit;
        end;
      end;
    end
    else if obj >= 100000 then
    begin
      for i := 0 to Run_Room.r_inumb - 1 do
      begin
        if (not Run_Room.GetInstance(i).i_marked) and (Run_Room.GetInstance(i).i_id = obj) then
        begin
          Result.val := 1.0;
          Exit;
        end;
      end;
    end
    else
    begin
      for i := 0 to Run_Room.Obj_Number_Recursive(obj) - 1 do
      begin
        if not Run_Room.Obj_Instance_Recursive(obj, i).i_marked then
        begin
          Result.val := 1.0;
          Exit;
        end;
      end;
    end;
  end;
end;

function F_InstanceNumber(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  obj: Integer;
begin
  Result.kind := VALUE_REAL;
  obj := Round(args[0].val);
  if obj = -1 then
    Result.val := Ord((inst <> nil) and (not inst.i_marked))
  else if obj = -2 then
    Result.val := Ord((other <> nil) and (not other.i_marked))
  else
    Result.val := Command_InstanceNumber(obj);
end;

function F_InstancePosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  res: CInstance;
begin
  res := Command_InstancePosition(args[0].val, args[1].val, Round(args[2].val));
  Result.kind := VALUE_REAL;
  if res <> nil then
    Result.val := res.i_id
  else
    Result.val := -4.0;
end;

function F_InstanceNearest(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  res: CInstance;
begin
  res := Command_InstanceNearest(args[0].val, args[1].val, Round(args[2].val));
  Result.kind := VALUE_REAL;
  if res <> nil then
    Result.val := res.i_id
  else
    Result.val := -4.0;
end;

function F_InstanceFurthest(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  res: CInstance;
begin
  res := Command_InstanceFurthest(args[0].val, args[1].val, Round(args[2].val));
  Result.kind := VALUE_REAL;
  if res <> nil then
    Result.val := res.i_id
  else
    Result.val := -4.0;
end;

function F_InstancePlace(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  res: CInstance;
begin
  res := Command_InstancePlace(inst, args[0].val, args[1].val, Round(args[2].val));
  Result.kind := VALUE_REAL;
  if res <> nil then
    Result.val := res.i_id
  else
    Result.val := -4.0;
end;

function F_InstanceCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  res: CInstance;
begin
  Result.kind := VALUE_REAL;
  res := Command_Create(Round(args[2].val), args[0].val, args[1].val);
  if res <> nil then
    Result.val := res.i_id
  else
    Result.val := -4.0;
end;

function F_InstanceCopy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ninst: CInstance;
  nid: Integer;
begin
  ninst := Run_Room.AddInstance(inst.i_x, inst.i_y, inst.i_objectindex);
  nid := ninst.i_id;
  ninst.Assign(inst);
  ninst.i_id := nid;
  if args[0].val >= 0.5 then
    Perform_Event(ninst, ninst, 0, 0);
  Result.kind := VALUE_REAL;
  Result.val := ninst.i_id;
end;

function F_InstanceDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_Destroy(inst);
end;

function F_InstanceChange(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_Change(inst, Round(args[0].val), args[1].val >= 0.5);
end;

function F_InstanceSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_SetSprite(inst, Round(args[0].val));
end;

function F_PositionDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_DestroyAt(args[0].val, args[1].val);
end;

function F_PositionChange(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_ChangeAt(args[0].val, args[1].val, Round(args[2].val), args[3].val >= 0.5);
end;

function F_PositionEmpty(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(not Command_ObjectAt(args[0].val, args[1].val, -3));
end;

function F_PositionMeeting(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  obj: Integer;
begin
  Result.kind := VALUE_REAL;
  obj := Round(args[2].val);
  if (obj = -1) and (inst <> nil) then
    obj := inst.i_id;
  if (obj = -2) and (other <> nil) then
    obj := other.i_id;
  Result.val := Ord(Command_ObjectAt(args[0].val, args[1].val, obj));
end;

function F_InstanceDeactivateAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  for i := 0 to Run_Room.r_inumb - 1 do
    Run_Room.GetInstance(i).i_deactivated := True;
  if (inst <> nil) and (args[0].val >= 0.5) then
    inst.i_deactivated := False;
  Run_Room.UpdateActive;
end;

function F_InstanceDeactivateObject(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  obj, i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  obj := Round(args[0].val);
  case obj of
    -1:
      if inst <> nil then
        inst.i_deactivated := True;
    -2:
      if other <> nil then
        other.i_deactivated := True;
    -3:
      for i := 0 to Run_Room.r_inumb - 1 do
        Run_Room.GetInstance(i).i_deactivated := True;
  else
    if obj >= 100000 then
    begin
      for i := 0 to Run_Room.r_inumb - 1 do
        if Run_Room.GetInstance(i).i_id = obj then
          Run_Room.GetInstance(i).i_deactivated := True;
    end
    else
    begin
      for i := 0 to Run_Room.Obj_Number_Recursive(obj) - 1 do
        Run_Room.Obj_Instance_Recursive(obj, i).i_deactivated := True;
    end;
  end;
  Run_Room.UpdateActive;
end;

function F_InstanceDeactivateRegion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  inside, outside: Boolean;
  i: Integer;
  ii: CInstance;
  bbox: TRect;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  inside := args[4].val >= 0.5;
  for i := 0 to Run_Room.r_inumb - 1 do
  begin
    ii := Run_Room.GetInstance(i);
    outside := False;
    if Sprite_Exists(ii.i_spriteindex) or Sprite_Exists(ii.i_maskindex) then
    begin
      bbox := ii.i_bbox;
      if args[0].val > bbox.Right then
        outside := True;
      if bbox.Left > args[0].val + args[2].val then
        outside := True;
      if args[1].val > bbox.Bottom then
        outside := True;
      if bbox.Top > args[1].val + args[3].val then
        outside := True;
    end
    else
    begin
      if ii.i_x < args[0].val then
        outside := True;
      if ii.i_x > args[0].val + args[2].val then
        outside := True;
      if ii.i_y < args[1].val then
        outside := True;
      if ii.i_y > args[1].val + args[3].val then
        outside := True;
    end;
    if outside <> inside then
      ii.i_deactivated := True;
  end;
  if (inst <> nil) and (args[5].val >= 0.5) then
    inst.i_deactivated := False;
  Run_Room.UpdateActive;
end;

function F_InstanceActivateAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  for i := 0 to Run_Room.r_inumbdeact - 1 do
    Run_Room.GetInstanceDeact(i).i_deactivated := False;
  Run_Room.UpdateActive;
end;

function F_InstanceActivateObject(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  obj, i: Integer;
  ii: CInstance;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  obj := Round(args[0].val);
  case obj of
    -1:
      if inst <> nil then
        inst.i_deactivated := False;
    -2:
      if other <> nil then
        other.i_deactivated := False;
    -3:
      for i := 0 to Run_Room.r_inumbdeact - 1 do
        Run_Room.GetInstanceDeact(i).i_deactivated := False;
  else
    if obj >= 100000 then
    begin
      for i := 0 to Run_Room.r_inumbdeact - 1 do
        if Run_Room.GetInstanceDeact(i).i_id = obj then
          Run_Room.GetInstanceDeact(i).i_deactivated := False;
    end
    else
    begin
      for i := 0 to Run_Room.r_inumbdeact - 1 do
      begin
        ii := Run_Room.GetInstanceDeact(i);
        if (ii.i_objectindex = obj) or CObject(ii.i_obj).IsDecendentOf(obj) then
          ii.i_deactivated := False;
      end;
    end;
  end;
  Run_Room.UpdateActive;
end;

function F_InstanceActivateRegion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  inside, outside: Boolean;
  i: Integer;
  ii: CInstance;
  bbox: TRect;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  inside := args[4].val >= 0.5;
  for i := 0 to Run_Room.r_inumbdeact - 1 do
  begin
    ii := Run_Room.GetInstanceDeact(i);
    outside := False;
    if Sprite_Exists(ii.i_spriteindex) or Sprite_Exists(ii.i_maskindex) then
    begin
      bbox := ii.i_bbox;
      if args[0].val > bbox.Right then
        outside := True;
      if bbox.Left > args[0].val + args[2].val then
        outside := True;
      if args[1].val > bbox.Bottom then
        outside := True;
      if bbox.Top > args[1].val + args[3].val then
        outside := True;
    end
    else
    begin
      if ii.i_x < args[0].val then
        outside := True;
      if ii.i_x > args[0].val + args[2].val then
        outside := True;
      if ii.i_y < args[1].val then
        outside := True;
      if ii.i_y > args[1].val + args[3].val then
        outside := True;
    end;
    if outside <> inside then
      ii.i_deactivated := False;
  end;
  Run_Room.UpdateActive;
end;

function F_RoomGoto(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_GotoRoom(Round(args[0].val), Transition_Kind);
end;

function F_RoomGotoPrevious(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_PreviousRoom(Transition_Kind);
end;

function F_RoomGotoNext(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_NextRoom(Transition_Kind);
end;

function F_RoomPrevious(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  rm: Integer;
begin
  Result.kind := VALUE_REAL;
  rm := Round(args[0].val);
  if Room_Exists(rm) and (Room_First <> rm) then
    Result.val := Room_Previous(rm)
  else
    Result.val := -1.0;
end;

function F_RoomNext(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  rm: Integer;
begin
  Result.kind := VALUE_REAL;
  rm := Round(args[0].val);
  if Room_Exists(rm) and (Room_Last <> rm) then
    Result.val := Room_Next(rm)
  else
    Result.val := -1.0;
end;

function F_RoomRestart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_CurrentRoom(Transition_Kind);
end;

function F_GameEnd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_EndGame;
end;

function F_GameRestart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_RestartGame;
end;

function F_GameLoad(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Load_GameName := args[0].str;
  New_Room := -300;
end;

function F_GameSave(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Command_SaveGame(args[0].str);
end;

function F_TransitionDefine(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(GR_Transition_Define(Round(args[0].val), args[1].str));
end;

function F_TransitionExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(GR_Transition_Exists(Round(args[0].val)));
end;

function F_Sleep(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Timing_Sleep(Round(1000.0 * args[0].val));
end;

function F_YoYoGetPlatform(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := OS_Type;
end;

function F_YoYoGetDevice(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := OS_Device;
end;

function F_YoYoOpenURL(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
end;

function F_YoYoOpenURLExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
end;

function F_YoYoOpenURLFull(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
end;

function F_YoYoGetDomain(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := 'unknown';
end;

function F_YoYoGetTimer(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
end;

function F_YoYoAddVirtualKey(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
end;

function F_YoYoDeleteVirtualKey(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
end;

function F_YoYoShowVirtualKey(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
end;

function F_YoYoHideVirtualKey(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
end;

function F_YoYoEnableAlphaBlend(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if (numb = 1) and (args[0].kind = VALUE_REAL) then
    GR_D3D_Set_AlphaBlend(args[0].val > 0.5);
end;

procedure InitGameFunctions;
begin
  Function_Add('move_random', F_MoveRandom, 2, False);
  Function_Add('place_free', F_PlaceFree, 2, False);
  Function_Add('place_empty', F_PlaceEmpty, 2, False);
  Function_Add('place_meeting', F_PlaceMeeting, 3, False);
  Function_Add('place_snapped', F_PlaceSnapped, 2, False);
  Function_Add('move_snap', F_MoveSnap, 2, False);
  Function_Add('move_towards_point', F_MoveTowardsPoint, 3, False);
  Function_Add('move_contact', F_MoveContact, 1, False);
  Function_Add('move_contact_solid', F_MoveContactSolid, 2, False);
  Function_Add('move_contact_all', F_MoveContactAll, 2, False);
  Function_Add('move_outside_solid', F_MoveOutsideSolid, 2, False);
  Function_Add('move_outside_all', F_MoveOutsideAll, 2, False);
  Function_Add('move_bounce', F_MoveBounceSolid, 1, False);
  Function_Add('move_bounce_solid', F_MoveBounceSolid, 1, False);
  Function_Add('move_bounce_all', F_MoveBounceAll, 1, False);
  Function_Add('move_wrap', F_MoveWrap, 3, False);
  Function_Add('motion_set', F_MotionSet, 2, False);
  Function_Add('motion_add', F_MotionAdd, 2, False);
  Function_Add('distance_to_point', F_DistanceToPoint, 2, False);
  Function_Add('distance_to_object', F_DistanceToObject, 1, False);
  Function_Add('path_start', F_PathStart, 4, False);
  Function_Add('path_end', F_PathEnd, 0, False);
  Function_Add('mp_linear_step', F_MPLinearStep, 4, False);
  Function_Add('mp_linear_path', F_MPLinearPath, 5, True);
  Function_Add('mp_linear_step_object', F_MPLinearStepObject, 4, False);
  Function_Add('mp_linear_path_object', F_MPLinearPathObject, 5, True);
  Function_Add('mp_potential_settings', F_MPPotentialSettings, 4, False);
  Function_Add('mp_potential_step', F_MPPotentialStep, 4, False);
  Function_Add('mp_potential_path', F_MPPotentialPath, 6, True);
  Function_Add('mp_potential_step_object', F_MPPotentialStepObject, 4, False);
  Function_Add('mp_potential_path_object', F_MPPotentialPathObject, 6, True);
  Function_Add('mp_grid_create', F_MPGridCreate, 6, True);
  Function_Add('mp_grid_destroy', F_MPGridDestroy, 1, True);
  Function_Add('mp_grid_clear_all', F_MPGridClearAll, 1, True);
  Function_Add('mp_grid_clear_cell', F_MPGridClearCell, 3, True);
  Function_Add('mp_grid_clear_rectangle', F_MPGridClearRectangle, 5, True);
  Function_Add('mp_grid_add_cell', F_MPGridAddCell, 3, True);
  Function_Add('mp_grid_add_rectangle', F_MPGridAddRectangle, 5, True);
  Function_Add('mp_grid_add_instances', F_MPGridAddInstances, 3, True);
  Function_Add('mp_grid_path', F_MPGridPath, 7, True);
  Function_Add('mp_grid_draw', F_MPGridDraw, 1, True);
  Function_Add('collision_point', F_CollisionPoint, 5, False);
  Function_Add('collision_rectangle', F_CollisionRectangle, 7, False);
  Function_Add('collision_circle', F_CollisionCircle, 6, False);
  Function_Add('collision_ellipse', F_CollisionEllipse, 7, False);
  Function_Add('collision_line', F_CollisionLine, 7, False);
  Function_Add('instance_find', F_InstanceFind, 2, False);
  Function_Add('instance_exists', F_InstanceExists, 1, False);
  Function_Add('instance_number', F_InstanceNumber, 1, False);
  Function_Add('instance_position', F_InstancePosition, 3, False);
  Function_Add('instance_nearest', F_InstanceNearest, 3, False);
  Function_Add('instance_furthest', F_InstanceFurthest, 3, False);
  Function_Add('instance_place', F_InstancePlace, 3, False);
  Function_Add('instance_create', F_InstanceCreate, 3, False);
  Function_Add('instance_copy', F_InstanceCopy, 1, False);
  Function_Add('instance_change', F_InstanceChange, 2, False);
  Function_Add('instance_destroy', F_InstanceDestroy, 0, False);
  Function_Add('instance_sprite', F_InstanceSprite, 1, False);
  Function_Add('position_empty', F_PositionEmpty, 2, False);
  Function_Add('position_meeting', F_PositionMeeting, 3, False);
  Function_Add('position_destroy', F_PositionDestroy, 2, False);
  Function_Add('position_change', F_PositionChange, 4, False);
  Function_Add('instance_deactivate_all', F_InstanceDeactivateAll, 1, False);
  Function_Add('instance_deactivate_object', F_InstanceDeactivateObject, 1, False);
  Function_Add('instance_deactivate_region', F_InstanceDeactivateRegion, 6, False);
  Function_Add('instance_activate_all', F_InstanceActivateAll, 0, False);
  Function_Add('instance_activate_object', F_InstanceActivateObject, 1, False);
  Function_Add('instance_activate_region', F_InstanceActivateRegion, 5, False);
  Function_Add('room_goto', F_RoomGoto, 1, False);
  Function_Add('room_goto_previous', F_RoomGotoPrevious, 0, False);
  Function_Add('room_goto_next', F_RoomGotoNext, 0, False);
  Function_Add('room_previous', F_RoomPrevious, 1, False);
  Function_Add('room_next', F_RoomNext, 1, False);
  Function_Add('room_restart', F_RoomRestart, 0, False);
  Function_Add('game_end', F_GameEnd, 0, False);
  Function_Add('game_restart', F_GameRestart, 0, False);
  Function_Add('game_load', F_GameLoad, 1, False);
  Function_Add('game_save', F_GameSave, 1, False);
  Function_Add('transition_define', F_TransitionDefine, 2, True);
  Function_Add('transition_exists', F_TransitionExists, 1, True);
  Function_Add('sleep', F_Sleep, 1, False);

  Function_Add('YoYo_GetPlatform', F_YoYoGetPlatform, 0, False);
  Function_Add('YoYo_GetDevice', F_YoYoGetDevice, 0, False);
  Function_Add('YoYo_OpenURL', F_YoYoOpenURL, 1, False);
  Function_Add('YoYo_OpenURL_ext', F_YoYoOpenURLExt, 2, False);
  Function_Add('YoYo_OpenURL_full', F_YoYoOpenURLFull, 3, False);
  Function_Add('YoYo_GetDomain', F_YoYoGetDomain, 0, False);
  Function_Add('YoYo_GetTimer', F_YoYoGetTimer, 0, False);
  Function_Add('YoYo_AddVirtualKey', F_YoYoAddVirtualKey, 5, False);
  Function_Add('YoYo_DeleteVirtualKey', F_YoYoDeleteVirtualKey, 1, False);
  Function_Add('YoYo_ShowVirtualKey', F_YoYoShowVirtualKey, 1, False);
  Function_Add('YoYo_HideVirtualKey', F_YoYoHideVirtualKey, 1, False);
  Function_Add('YoYo_EnableAlphaBlend', F_YoYoEnableAlphaBlend, 1, False);
end;

initialization
  InitGameFunctions;

end.
