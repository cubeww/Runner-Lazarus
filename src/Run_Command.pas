unit Run_Command;

{$mode delphi}

interface

uses
  Instance_Class;

function Command_CollisionPoint(inst: CInstance; x, y: Real; obj: Integer; prec, notme: Boolean): CInstance;
function Command_CollisionRectangle(inst: CInstance; x1, y1, x2, y2: Real; obj: Integer; prec, notme: Boolean): CInstance;
function Command_CollisionEllipse(inst: CInstance; x1, y1, x2, y2: Real; obj: Integer; prec, notme: Boolean): CInstance;
function Command_CollisionLine(inst: CInstance; x1, y1, x2, y2: Real; obj: Integer; prec, notme: Boolean): CInstance;

function Command_InstanceNumber(obj: Integer): Integer;
function Command_InstancePosition(x, y: Real; obj: Integer): CInstance;
function Command_InstanceNearest(x, y: Real; obj: Integer): CInstance;
function Command_InstanceFurthest(x, y: Real; obj: Integer): CInstance;
function Command_InstancePlace(inst: CInstance; x, y: Real; obj: Integer): CInstance;

function Command_IsEmpty(inst: CInstance; x, y: Real): Boolean;
function Command_IsFree(inst: CInstance; x, y: Real): Boolean;
function Command_IsMeeting(inst: CInstance; obj: Integer; x, y: Real): Boolean;

procedure Command_Snap(inst: CInstance; hsnap, vsnap: Real);
procedure Command_Wrap(inst: CInstance; hor, vert: Boolean);
procedure Command_MoveTowards(inst: CInstance; x, y, sp: Real);
procedure Command_MoveContact(inst: CInstance; dir, maxdist: Real; all: Boolean);
procedure Command_MoveOutside(inst: CInstance; dir, maxdist: Real; all: Boolean);
procedure Command_Bounce(inst: CInstance; adv, all: Boolean);

function Command_Create(obj: Integer; x, y: Real): CInstance;
procedure Command_Destroy(inst: CInstance);
procedure Command_Change(inst: CInstance; obj: Integer; perf: Boolean);
procedure Command_DestroyAt(x, y: Real);
procedure Command_ChangeAt(x, y: Real; obj: Integer; perf: Boolean);
function Command_ObjectAt(x, y: Real; obj: Integer): Boolean;
procedure Command_SetSprite(inst: CInstance; spr: Integer);

procedure Command_GotoRoom(rm, trans: Integer);
procedure Command_PreviousRoom(trans: Integer);
procedure Command_NextRoom(trans: Integer);
procedure Command_CurrentRoom(trans: Integer);
procedure Command_EndGame;
procedure Command_RestartGame;
procedure Command_LoadGame(fname: string);
procedure Command_SaveGame(fname: string);
procedure Command_Screenshot(fname: string);

implementation

uses
  SysUtils, Graphics, Math, logger,
  Run_Global, Room_Class, Room_Main, Room_Draw,
  Object_Main, Sprite_Class, Sprite_Main,
  Event_Main, Code_Error, Support_Stream, Variable_Main,
  Graphics_Direct3D, Graphics_Bitmap32;

function Command_CollisionPoint(inst: CInstance; x, y: Real; obj: Integer; prec, notme: Boolean): CInstance;
var
  i: Integer;
begin
  Result := nil;
  if obj = -3 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      if ((not notme) or (Run_Room.GetInstance(i) <> inst)) and
         (not Run_Room.GetInstance(i).i_marked) then
      begin
        if Run_Room.GetInstance(i).Collision_Point(x, y, prec) then
        begin
          Result := Run_Room.GetInstance(i);
          Exit;
        end;
      end;
    end;
  end
  else if obj >= 100000 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      if ((not notme) or (Run_Room.GetInstance(i) <> inst)) and
         (not Run_Room.GetInstance(i).i_marked) and
         (Run_Room.GetInstance(i).i_id = obj) then
      begin
        if Run_Room.GetInstance(i).Collision_Point(x, y, prec) then
        begin
          Result := Run_Room.GetInstance(i);
          Exit;
        end;
      end;
    end;
  end
  else
  begin
    for i := 0 to Run_Room.Obj_Number_Recursive(obj) - 1 do
    begin
      if ((not notme) or (Run_Room.Obj_Instance_Recursive(obj, i) <> inst)) and
         (not Run_Room.Obj_Instance_Recursive(obj, i).i_marked) then
      begin
        if Run_Room.Obj_Instance_Recursive(obj, i).Collision_Point(x, y, prec) then
        begin
          Result := Run_Room.Obj_Instance_Recursive(obj, i);
          Exit;
        end;
      end;
    end;
  end;
end;

function Command_CollisionRectangle(inst: CInstance; x1, y1, x2, y2: Real; obj: Integer; prec, notme: Boolean): CInstance;
var
  i: Integer;
begin
  Result := nil;
  if obj = -3 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      if ((not notme) or (Run_Room.GetInstance(i) <> inst)) and
         (not Run_Room.GetInstance(i).i_marked) then
      begin
        if Run_Room.GetInstance(i).Collision_Rectangle(x1, y1, x2, y2, prec) then
        begin
          Result := Run_Room.GetInstance(i);
          Exit;
        end;
      end;
    end;
  end
  else if obj >= 100000 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      if ((not notme) or (Run_Room.GetInstance(i) <> inst)) and
         (not Run_Room.GetInstance(i).i_marked) and
         (Run_Room.GetInstance(i).i_id = obj) then
      begin
        if Run_Room.GetInstance(i).Collision_Rectangle(x1, y1, x2, y2, prec) then
        begin
          Result := Run_Room.GetInstance(i);
          Exit;
        end;
      end;
    end;
  end
  else
  begin
    for i := 0 to Run_Room.Obj_Number_Recursive(obj) - 1 do
    begin
      if ((not notme) or (Run_Room.Obj_Instance_Recursive(obj, i) <> inst)) and
         (not Run_Room.Obj_Instance_Recursive(obj, i).i_marked) then
      begin
        if Run_Room.Obj_Instance_Recursive(obj, i).Collision_Rectangle(x1, y1, x2, y2, prec) then
        begin
          Result := Run_Room.Obj_Instance_Recursive(obj, i);
          Exit;
        end;
      end;
    end;
  end;
end;

function Command_CollisionEllipse(inst: CInstance; x1, y1, x2, y2: Real; obj: Integer; prec, notme: Boolean): CInstance;
var
  i: Integer;
begin
  Result := nil;
  if obj = -3 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      if ((not notme) or (Run_Room.GetInstance(i) <> inst)) and
         (not Run_Room.GetInstance(i).i_marked) then
      begin
        if Run_Room.GetInstance(i).Collision_Ellipse(x1, y1, x2, y2, prec) then
        begin
          Result := Run_Room.GetInstance(i);
          Exit;
        end;
      end;
    end;
  end
  else if obj >= 100000 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      if ((not notme) or (Run_Room.GetInstance(i) <> inst)) and
         (not Run_Room.GetInstance(i).i_marked) and
         (Run_Room.GetInstance(i).i_id = obj) then
      begin
        if Run_Room.GetInstance(i).Collision_Ellipse(x1, y1, x2, y2, prec) then
        begin
          Result := Run_Room.GetInstance(i);
          Exit;
        end;
      end;
    end;
  end
  else
  begin
    for i := 0 to Run_Room.Obj_Number_Recursive(obj) - 1 do
    begin
      if ((not notme) or (Run_Room.Obj_Instance_Recursive(obj, i) <> inst)) and
         (not Run_Room.Obj_Instance_Recursive(obj, i).i_marked) then
      begin
        if Run_Room.Obj_Instance_Recursive(obj, i).Collision_Ellipse(x1, y1, x2, y2, prec) then
        begin
          Result := Run_Room.Obj_Instance_Recursive(obj, i);
          Exit;
        end;
      end;
    end;
  end;
end;

function Command_CollisionLine(inst: CInstance; x1, y1, x2, y2: Real; obj: Integer; prec, notme: Boolean): CInstance;
var
  i: Integer;
begin
  Result := nil;
  if obj = -3 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      if ((not notme) or (Run_Room.GetInstance(i) <> inst)) and
         (not Run_Room.GetInstance(i).i_marked) then
      begin
        if Run_Room.GetInstance(i).Collision_Line(x1, y1, x2, y2, prec) then
        begin
          Result := Run_Room.GetInstance(i);
          Exit;
        end;
      end;
    end;
  end
  else if obj >= 100000 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      if ((not notme) or (Run_Room.GetInstance(i) <> inst)) and
         (not Run_Room.GetInstance(i).i_marked) and
         (Run_Room.GetInstance(i).i_id = obj) then
      begin
        if Run_Room.GetInstance(i).Collision_Line(x1, y1, x2, y2, prec) then
        begin
          Result := Run_Room.GetInstance(i);
          Exit;
        end;
      end;
    end;
  end
  else
  begin
    for i := 0 to Run_Room.Obj_Number_Recursive(obj) - 1 do
    begin
      if ((not notme) or (Run_Room.Obj_Instance_Recursive(obj, i) <> inst)) and
         (not Run_Room.Obj_Instance_Recursive(obj, i).i_marked) then
      begin
        if Run_Room.Obj_Instance_Recursive(obj, i).Collision_Line(x1, y1, x2, y2, prec) then
        begin
          Result := Run_Room.Obj_Instance_Recursive(obj, i);
          Exit;
        end;
      end;
    end;
  end;
end;

function Command_InstanceNumber(obj: Integer): Integer;
var
  i: Integer;
begin
  Result := 0;
  if obj = -3 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
      if not Run_Room.GetInstance(i).i_marked then
        Inc(Result);
  end
  else if obj >= 100000 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      if (not Run_Room.GetInstance(i).i_marked) and
         (Run_Room.GetInstance(i).i_id = obj) then
      begin
        Result := 1;
        Exit;
      end;
    end;
  end
  else
  begin
    for i := 0 to Run_Room.Obj_Number_Recursive(obj) - 1 do
      if not Run_Room.Obj_Instance_Recursive(obj, i).i_marked then
        Inc(Result);
  end;
end;

function Command_InstancePosition(x, y: Real; obj: Integer): CInstance;
var
  i: Integer;
begin
  Result := nil;
  if obj = -3 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      if not Run_Room.GetInstance(i).i_marked then
      begin
        if Run_Room.GetInstance(i).Collision_Point(x, y, True) then
        begin
          Result := Run_Room.GetInstance(i);
          Exit;
        end;
      end;
    end;
  end
  else if obj >= 100000 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      if (not Run_Room.GetInstance(i).i_marked) and
         (Run_Room.GetInstance(i).i_id = obj) then
      begin
        if Run_Room.GetInstance(i).Collision_Point(x, y, True) then
        begin
          Result := Run_Room.GetInstance(i);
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
      begin
        if Run_Room.Obj_Instance_Recursive(obj, i).Collision_Point(x, y, True) then
        begin
          Result := Run_Room.Obj_Instance_Recursive(obj, i);
          Exit;
        end;
      end;
    end;
  end;
end;

function Command_InstanceNearest(x, y: Real; obj: Integer): CInstance;
var
  i: Integer;
  d: Real;
  inst: CInstance;
begin
  Result := nil;
  d := 10000000000.0;
  if obj = -3 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      inst := Run_Room.GetInstance(i);
      if not inst.i_marked then
      begin
        if Sqr(inst.i_x - x) + Sqr(inst.i_y - y) < d then
        begin
          d := Sqr(inst.i_x - x) + Sqr(inst.i_y - y);
          Result := inst;
        end;
      end;
    end;
  end
  else if obj < 100000 then
  begin
    for i := 0 to Run_Room.Obj_Number_Recursive(obj) - 1 do
    begin
      inst := Run_Room.Obj_Instance_Recursive(obj, i);
      if not inst.i_marked then
      begin
        if Sqr(inst.i_x - x) + Sqr(inst.i_y - y) < d then
        begin
          d := Sqr(inst.i_x - x) + Sqr(inst.i_y - y);
          Result := inst;
        end;
      end;
    end;
  end;
end;

function Command_InstanceFurthest(x, y: Real; obj: Integer): CInstance;
var
  i: Integer;
  d: Real;
  inst: CInstance;
begin
  Result := nil;
  d := -1.0;
  if obj = -3 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      inst := Run_Room.GetInstance(i);
      if not inst.i_marked then
      begin
        if Sqr(inst.i_x - x) + Sqr(inst.i_y - y) > d then
        begin
          d := Sqr(inst.i_x - x) + Sqr(inst.i_y - y);
          Result := inst;
        end;
      end;
    end;
  end
  else if obj < 100000 then
  begin
    for i := 0 to Run_Room.Obj_Number_Recursive(obj) - 1 do
    begin
      inst := Run_Room.Obj_Instance_Recursive(obj, i);
      if not inst.i_marked then
      begin
        if Sqr(inst.i_x - x) + Sqr(inst.i_y - y) > d then
        begin
          d := Sqr(inst.i_x - x) + Sqr(inst.i_y - y);
          Result := inst;
        end;
      end;
    end;
  end;
end;

function Command_InstancePlace(inst: CInstance; x, y: Real; obj: Integer): CInstance;
var
  xx, yy: Real;
  i: Integer;
begin
  xx := inst.i_x;
  yy := inst.i_y;
  Result := nil;
  inst.SetPosition(x, y);
  if obj = -3 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      if not Run_Room.GetInstance(i).i_marked then
      begin
        if Run_Room.GetInstance(i).Collision_Instance(inst, True) then
        begin
          Result := Run_Room.GetInstance(i);
          Break;
        end;
      end;
    end;
  end
  else if obj >= 100000 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      if (not Run_Room.GetInstance(i).i_marked) and
         (Run_Room.GetInstance(i).i_id = obj) then
      begin
        if Run_Room.GetInstance(i).Collision_Instance(inst, True) then
        begin
          Result := Run_Room.GetInstance(i);
          Break;
        end;
      end;
    end;
  end
  else
  begin
    for i := 0 to Run_Room.Obj_Number_Recursive(obj) - 1 do
    begin
      if not Run_Room.Obj_Instance_Recursive(obj, i).i_marked then
      begin
        if Run_Room.Obj_Instance_Recursive(obj, i).Collision_Instance(inst, True) then
        begin
          Result := Run_Room.Obj_Instance_Recursive(obj, i);
          Break;
        end;
      end;
    end;
  end;
  inst.SetPosition(xx, yy);
end;

function Command_IsEmpty(inst: CInstance; x, y: Real): Boolean;
var
  xx, yy: Real;
  i: Integer;
begin
  xx := inst.i_x;
  yy := inst.i_y;
  inst.SetPosition(x, y);
  Result := True;
  for i := 0 to Run_Room.r_inumb - 1 do
  begin
    if Run_Room.GetInstance(i).Collision_Instance(inst, True) then
    begin
      Result := False;
      Break;
    end;
  end;
  inst.SetPosition(xx, yy);
end;

function Command_IsFree(inst: CInstance; x, y: Real): Boolean;
var
  xx, yy: Real;
  i: Integer;
begin
  xx := inst.i_x;
  yy := inst.i_y;
  inst.SetPosition(x, y);
  Result := True;
  for i := 0 to Run_Room.r_inumb - 1 do
  begin
    if Run_Room.GetInstance(i).i_solid then
    begin
      if Run_Room.GetInstance(i).Collision_Instance(inst, True) then
      begin
        Result := False;
        Break;
      end;
    end;
  end;
  inst.SetPosition(xx, yy);
end;

function Command_IsMeeting(inst: CInstance; obj: Integer; x, y: Real): Boolean;
begin
  Result := Command_InstancePlace(inst, x, y, obj) <> nil;
end;

procedure Command_Snap(inst: CInstance; hsnap, vsnap: Real);
var
  xx, yy: Real;
begin
  xx := inst.i_x;
  yy := inst.i_y;
  if hsnap > 0.0 then
    xx := Round(inst.i_x / hsnap) * hsnap;
  if vsnap > 0.0 then
    yy := Round(inst.i_y / vsnap) * vsnap;
  inst.SetPosition(xx, yy);
end;

procedure Command_Wrap(inst: CInstance; hor, vert: Boolean);
var
  w, h: Real;
begin
  if Sprite_Exists(inst.i_spriteindex) then
  begin
    w := Sprite_Data(inst.i_spriteindex).i_w * inst.i_imagescalex;
    h := Sprite_Data(inst.i_spriteindex).i_h * inst.i_imagescaley;
  end
  else
  begin
    w := 0.0;
    h := 0.0;
  end;

  if hor then
  begin
    if (inst.i_hspeed < 0.0) and (inst.i_x < 0.0) then
      inst.SetPosition(inst.i_x + Run_Room.r_width + w, inst.i_y);
    if (inst.i_hspeed > 0.0) and (inst.i_x >= Run_Room.r_width) then
      inst.SetPosition(inst.i_x - Run_Room.r_width - w, inst.i_y);
  end;

  if vert then
  begin
    if (inst.i_vspeed < 0.0) and (inst.i_y < 0.0) then
      inst.SetPosition(inst.i_x, inst.i_y + Run_Room.r_height + h);
    if (inst.i_vspeed > 0.0) and (inst.i_y >= Run_Room.r_height) then
      inst.SetPosition(inst.i_x, inst.i_y - Run_Room.r_height - h);
  end;
end;

procedure Command_MoveTowards(inst: CInstance; x, y, sp: Real);
begin
  inst.Set_HSpeed(x - inst.i_x);
  inst.Set_VSpeed(y - inst.i_y);
  inst.Set_Speed(sp);
end;

function Contact_TestFree(inst: CInstance; x, y: Real; all: Boolean): Boolean;
begin
  if all then
    Result := Command_IsEmpty(inst, x, y)
  else
    Result := Command_IsFree(inst, x, y);
end;

procedure Command_MoveContact(inst: CInstance; dir, maxdist: Real; all: Boolean);
var
  md, i: Integer;
  dx, dy: Real;
begin
  if maxdist <= 0.0 then
    md := 1000
  else
    md := Round(maxdist);
  dx := Cos(dir * Pi / 180.0);
  dy := -Sin(dir * Pi / 180.0);
  if Contact_TestFree(inst, inst.i_x, inst.i_y, all) then
  begin
    for i := 1 to md do
    begin
      if not Contact_TestFree(inst, inst.i_x + dx, inst.i_y + dy, all) then
        Exit;
      inst.SetPosition(inst.i_x + dx, inst.i_y + dy);
    end;
  end;
end;

procedure Command_MoveOutside(inst: CInstance; dir, maxdist: Real; all: Boolean);
var
  md, i: Integer;
  dx, dy: Real;
begin
  if maxdist <= 0.0 then
    md := 1000
  else
    md := Round(maxdist);
  dx := Cos(dir * Pi / 180.0);
  dy := -Sin(dir * Pi / 180.0);
  if not Contact_TestFree(inst, inst.i_x, inst.i_y, all) then
  begin
    for i := 1 to md do
    begin
      inst.SetPosition(inst.i_x + dx, inst.i_y + dy);
      if Contact_TestFree(inst, inst.i_x, inst.i_y, all) then
        Exit;
    end;
  end;
end;

function Bounce_Test(inst: CInstance; x, y: Real; all: Boolean): Boolean;
begin
  if all then
    Result := Command_IsEmpty(inst, x, y)
  else
    Result := Command_IsFree(inst, x, y);
end;

procedure Command_Bounce(inst: CInstance; adv, all: Boolean);
var
  collided: Boolean;
  xx, yy, dd, d1, d2, nx, ny: Real;
  n, i: Integer;
  b1, b2, b3: Boolean;
begin
  collided := False;
  if not Bounce_Test(inst, inst.i_x, inst.i_y, all) then
  begin
    inst.SetPosition(inst.i_xprevious, inst.i_yprevious);
    collided := True;
  end;
  xx := inst.i_x;
  yy := inst.i_y;
  if adv then
  begin
    n := 18;
    dd := Int64(10) * Round(inst.i_direction / 10.0);
    d1 := dd;
    d2 := dd;
    for i := 1 to 2 * n - 1 do
    begin
      d1 := d1 - 180.0 / n;
      nx := xx + Cos(d1 * Pi / 180.0) * inst.i_speed;
      ny := yy - Sin(d1 * Pi / 180.0) * inst.i_speed;
      if Bounce_Test(inst, nx, ny, all) then
        Break;
      collided := True;
    end;
    for i := 1 to 2 * n - 1 do
    begin
      d2 := d2 + 180.0 / n;
      nx := xx + Cos(d2 * Pi / 180.0) * inst.i_speed;
      ny := yy - Sin(d2 * Pi / 180.0) * inst.i_speed;
      if Bounce_Test(inst, nx, ny, all) then
        Break;
      collided := True;
    end;
    if collided then
      inst.Set_Direction(d1 + d2 + 180.0 - dd);
  end
  else
  begin
    b1 := not Bounce_Test(inst, inst.i_x + inst.i_hspeed, inst.i_y, all);
    b2 := not Bounce_Test(inst, inst.i_x, inst.i_y + inst.i_vspeed, all);
    b3 := not Bounce_Test(inst, inst.i_x + inst.i_hspeed, inst.i_y + inst.i_vspeed, all);
    if b1 and b2 then
    begin
      inst.Set_HSpeed(-inst.i_hspeed);
      inst.Set_VSpeed(-inst.i_vspeed);
    end
    else if (not b1) and (not b2) and b3 then
    begin
      inst.Set_HSpeed(-inst.i_hspeed);
      inst.Set_VSpeed(-inst.i_vspeed);
    end
    else if b1 then
      inst.Set_HSpeed(-inst.i_hspeed)
    else if b2 then
      inst.Set_VSpeed(-inst.i_vspeed);
  end;
end;

function Command_Create(obj: Integer; x, y: Real): CInstance;
begin
  if not Object_Exists(obj) then
  begin
    Error_Show_Action('Creating instance for non-existing object: ' + IntToStr(obj), False);
    Result := nil;
    Exit;
  end;
  Result := Run_Room.AddInstance(x, y, obj);
  Perform_Event(Result, Result, 0, 0);
end;

procedure Command_Destroy(inst: CInstance);
begin
  Perform_Event(inst, inst, 1, 0);
  inst.i_marked := True;
end;

procedure Command_Change(inst: CInstance; obj: Integer; perf: Boolean);
var
  ninst: CInstance;
begin
  if not Object_Exists(obj) then
  begin
    Error_Show_Action('Asking to change into non-existing object: ' + IntToStr(obj), False);
    Exit;
  end;
  if perf then
    Perform_Event(inst, inst, 1, 0);
  ninst := Run_Room.AddInstance(inst.i_x, inst.i_y, obj);
  ninst.Assign(inst);
  ninst.Set_ObjectIndex(obj);
  inst.i_marked := True;
  if perf then
    Perform_Event(ninst, ninst, 0, 0);
end;

procedure Command_DestroyAt(x, y: Real);
var
  i: Integer;
begin
  for i := 0 to Run_Room.r_inumb - 1 do
  begin
    if Run_Room.GetInstance(i).Collision_Point(x, y, True) then
      Command_Destroy(Run_Room.GetInstance(i));
  end;
end;

procedure Command_ChangeAt(x, y: Real; obj: Integer; perf: Boolean);
var
  i: Integer;
begin
  if not Object_Exists(obj) then
  begin
    Error_Show_Action('Asking to change into non-existing object: ' + IntToStr(obj), False);
    Exit;
  end;
  for i := 0 to Run_Room.r_inumb - 1 do
  begin
    if Run_Room.GetInstance(i).Collision_Point(x, y, True) then
      Command_Change(Run_Room.GetInstance(i), obj, perf);
  end;
end;

function Command_ObjectAt(x, y: Real; obj: Integer): Boolean;
begin
  Result := Command_InstancePosition(x, y, obj) <> nil;
end;

procedure Command_SetSprite(inst: CInstance; spr: Integer);
begin
  if not Sprite_Exists(spr) then
  begin
    Error_Show_Action('Setting instance to non-existing sprite: ' + IntToStr(spr), False);
    Exit;
  end;
  inst.Set_SpriteIndex(spr);
end;

procedure Command_GotoRoom(rm, trans: Integer);
begin
  New_Room := rm;
  Transition_Kind := trans;
  if not Room_Exists(rm) then
  begin
    Error_Show_Action('Unexisting room number: ' + IntToStr(New_Room), True);
    New_Room := -400;
  end;
end;

procedure Command_PreviousRoom(trans: Integer);
begin
  if Current_Room = Room_First then
  begin
    Error_Show_Action('Moving to previous room before the first room.', True);
    New_Room := -400;
  end
  else
    Command_GotoRoom(Room_Previous(Current_Room), trans);
end;

procedure Command_NextRoom(trans: Integer);
begin
  if Current_Room = Room_Last then
  begin
    Error_Show_Action('Moving to next room after the last room.', True);
    New_Room := -400;
  end
  else
    Command_GotoRoom(Room_Next(Current_Room), trans);
end;

procedure Command_CurrentRoom(trans: Integer);
begin
  Command_GotoRoom(Current_Room, trans);
end;

procedure Command_EndGame;
begin
  New_Room := -100;
end;

procedure Command_RestartGame;
begin
  New_Room := -200;
end;

procedure Command_LoadGame(fname: string);
var
  s: CStream;
  ver, gid, n, i: Integer;
begin
  Log.LogStatus('Entering Command_LoadGame fname=' + fname, 'Command_Load_Game');
  if not FileExists(fname) then
    Exit;
  try
    s := CStream.Create;
    Log.LogStatus('Load From File', 'Command_Load_Game');
    s.LoadFromFile(fname);
  except
    Error_Show_Action('Failed to load game from file ' + fname, False);
    Exit;
  end;

  ver := 0;
  Log.LogStatus('Reding integer sizeoffile=' + IntToStr(ver), 'Command_Load_Game');
  ver := s.ReadInteger;
  if ver <> 540 then
  begin
    Error_Show_Action('Cannot load game saved with other version.', False);
    s.Free;
    Exit;
  end;

  gid := s.ReadInteger;
  if gid <> Game_ID then
  begin
    Error_Show_Action('This is a save file for a different game!', False);
    s.Free;
    Exit;
  end;

  Current_Room := s.ReadInteger;
  Transition_Kind := s.ReadInteger;
  Score := s.ReadInteger;
  Lives := s.ReadInteger;
  Health := s.ReadReal;
  Cursor_Sprite := s.ReadInteger;
  Cursor_SubImage := s.ReadInteger;
  Draw_Automatic := s.ReadBoolean;

  Log.LogStatus('Load variables from stream', 'Command_Load_Game');
  Variable_Global_LoadFromStream(s);

  Log.LogStatus('Load room_list', 'Command_Load_Game');
  n := s.ReadInteger;
  SetLength(Run_Room_List, n);
  for i := 0 to n - 1 do
  begin
    Run_Room_List[i].Free;
    Run_Room_List[i] := nil;
    if s.ReadBoolean then
    begin
      Run_Room_List[i] := CRoom.Create;
      Run_Room_List[i].LoadGameFromStream(s);
    end;
  end;

  Run_Room := Run_Room_List[Current_Room];
  Room_MaxId := s.ReadInteger;
  Room_MaxTileId := s.ReadInteger;
  s.Free;

  Log.LogStatus('Set the size of the room', 'Command_Load_Game');
  Draw_Room_SetSize;
  Log.LogStatus('Finished Loading Game', 'Command_Load_Game');
end;

procedure Command_SaveGame(fname: string);
var
  s: CStream;
  i: Integer;
begin
  if Secure_Mode and ((Pos('\', fname) > 0) or (Pos('/', fname) > 0)) then
  begin
    Error_Show_Action('In secure mode you cannot save game to file ' + fname, False);
    Exit;
  end;

  s := CStream.Create;
  s.WriteInteger(540);
  s.WriteInteger(Game_ID);
  s.WriteInteger(Current_Room);
  s.WriteInteger(Transition_Kind);
  s.WriteInteger(Score);
  s.WriteInteger(Lives);
  s.WriteReal(Health);
  s.WriteInteger(Cursor_Sprite);
  s.WriteInteger(Cursor_SubImage);
  s.WriteBoolean(Draw_Automatic);
  Variable_Global_SaveToStream(s);

  s.WriteInteger(Length(Run_Room_List));
  for i := 0 to Length(Run_Room_List) - 1 do
  begin
    s.WriteBoolean(Run_Room_List[i] <> nil);
    if Run_Room_List[i] <> nil then
      Run_Room_List[i].SaveGameToStream(s);
  end;
  s.WriteInteger(Room_MaxId);
  s.WriteInteger(Room_MaxTileId);

  try
    s.SaveToFile(fname);
  except
    Error_Show_Action('Failed to save game to file ' + fname, False);
    s.Free;
    Exit;
  end;
  s.Free;
end;

procedure Command_Screenshot(fname: string);
var
  bmp: TBitmap;
  bmp32: CBitmap32;
begin
  if fname = '' then
  begin
    Error_Show_Action('Trying to save screen to empty image file name.', False);
    Exit;
  end;
  bmp := GR_D3D_Screenshot_Full;
  if bmp <> nil then
  begin
    try
      if CompareText(ExtractFileExt(fname), '.png') = 0 then
      begin
        bmp32 := CBitmap32.CreateFromBitmap(bmp, False, False);
        try
          bmp32.SetOpaque;
          bmp32.SaveToFile(fname);
        finally
          bmp32.Free;
        end;
      end
      else
        bmp.SaveToFile(fname);
    except
    end;
    bmp.Free;
  end;
end;

end.
