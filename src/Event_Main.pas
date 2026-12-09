unit Event_Main;

{$mode delphi}

interface

uses
  Instance_Class;

procedure Perform_Event_TimeLine(inst, other: CInstance; tlind, evind: Integer);
procedure Perform_Event_Object(inst, other: CInstance; objind, evtype, evnumb: Integer);
procedure Perform_Event(inst, other: CInstance; evtype, evnumb: Integer);
procedure Perform_Event_All(evtype, evnumb: Integer);

implementation

uses
  Code_Main, Code_Exec, Action_Class, Event_Class, Event_Action,
  Object_Class, Object_Main, Timeline_Class, Timeline_Main,
  Room_Class, Run_Global;

function SkipAction(ev: CEvent; ind: Integer): Integer; forward;
function HandleAction(inst, other: CInstance; ev: CEvent; ind: Integer): Integer; forward;

function SkipBlock(ev: CEvent; ind: Integer): Integer;
begin
  Inc(ind);
  while (ind < ev.numb) and (ev.GetAction(ind).act_kind <> ACT_END) do
    ind := SkipAction(ev, ind);
  Result := ind + 1;
end;

function SkipAction(ev: CEvent; ind: Integer): Integer;
begin
  while True do
  begin
    if ind >= ev.numb then
    begin
      Result := 10000000;
      Exit;
    end;
    if ev.GetAction(ind).act_kind = ACT_BEGIN then
    begin
      Result := SkipBlock(ev, ind);
      Exit;
    end;
    if (not ev.GetAction(ind).is_question) and (ev.GetAction(ind).act_kind <> ACT_REPEAT) then
      Break;
    Inc(ind);
  end;
  Result := ind + 1;
end;

function HandleNormalAction(inst, other: CInstance; ev: CEvent; ind: Integer): Integer;
var
  act: CAction;
  obj, i: Integer;
  target: CInstance;
begin
  if (ind >= ev.numb) or (New_Room <> -1) then
  begin
    Result := 10000000;
    Exit;
  end;

  Current_Action_Index := ind;
  Result := ind + 1;
  act := ev.GetAction(ind);

  if act.act_kind = ACT_EXIT then
  begin
    Result := 10000000;
    Exit;
  end;

  if (not act.use_applyto) or (act.applies_to = -1) then
  begin
    Perform_Action_Normal(inst, other, ev.GetAction(ind));
  end
  else if act.applies_to = -2 then
  begin
    Perform_Action_Normal(other, inst, ev.GetAction(ind));
  end
  else
  begin
    obj := act.applies_to;
    if (obj >= 0) and (obj <= Object_Number) then
    begin
      for i := 0 to Run_Room.Obj_Number_Recursive(obj) - 1 do
      begin
        target := Run_Room.Obj_Instance_Recursive(obj, i);
        if not target.i_marked then
        begin
          Perform_Action_Normal(target, other, ev.GetAction(ind));
          if New_Room <> -1 then
          begin
            Result := 10000000;
            Exit;
          end;
        end;
      end;
    end;
  end;

  if New_Room <> -1 then
    Result := 10000000;
end;

function HandleCondition(inst, other: CInstance; ev: CEvent; ind: Integer): Integer;
var
  act: CAction;
  obj, i, nextInd: Integer;
  target: CInstance;
  ok: Boolean;
begin
  if (ind >= ev.numb) or (New_Room <> -1) then
  begin
    Result := 10000000;
    Exit;
  end;

  Current_Action_Index := ind;
  act := ev.GetAction(ind);

  if (not act.use_applyto) or (act.applies_to = -1) then
  begin
    ok := Perform_Action_Question(inst, other, ev.GetAction(ind));
  end
  else if act.applies_to = -2 then
  begin
    ok := Perform_Action_Question(other, inst, ev.GetAction(ind));
  end
  else
  begin
    ok := True;
    obj := act.applies_to;
    if (obj >= 0) and (obj <= Object_Number) then
    begin
      for i := 0 to Run_Room.Obj_Number_Recursive(obj) - 1 do
      begin
        target := Run_Room.Obj_Instance_Recursive(obj, i);
        if not target.i_marked then
        begin
          if not Perform_Action_Question(target, other, ev.GetAction(ind)) then
          begin
            ok := False;
            Break;
          end;
          if New_Room <> -1 then
          begin
            Result := 10000000;
            Exit;
          end;
        end;
      end;
    end;
  end;

  if ok then
    nextInd := HandleAction(inst, other, ev, ind + 1)
  else
    nextInd := SkipAction(ev, ind + 1);

  if (nextInd < ev.numb) and (ev.GetAction(nextInd).act_kind = ACT_ELSE) then
  begin
    if ok then
      nextInd := SkipAction(ev, nextInd + 1)
    else
      nextInd := HandleAction(inst, other, ev, nextInd + 1);
  end;

  if New_Room <> -1 then
    Result := 10000000
  else
    Result := nextInd;
end;

function HandleRepeat(inst, other: CInstance; ev: CEvent; ind: Integer): Integer;
var
  val: RValue;
  cnt, i: Integer;
begin
  if (ind >= ev.numb) or (New_Room <> -1) then
  begin
    Result := 10000000;
    Exit;
  end;

  Current_Action_Index := ind;
  if ev.GetAction(ind).arg_kind[0] = -1 then
    cnt := Trunc(ev.GetAction(ind).arg_val[0].val)
  else
  begin
    Code_Execute(inst, other, ev.GetAction(ind).arg_code[0], val);
    cnt := Trunc(val.val);
  end;

  if New_Room <> -1 then
  begin
    Result := 10000000;
    Exit;
  end;

  for i := 1 to cnt do
  begin
    if (HandleAction(inst, other, ev, ind + 1) = 10000000) or (New_Room <> -1) then
    begin
      Result := 10000000;
      Exit;
    end;
  end;

  Result := SkipAction(ev, ind + 1);
end;

function HandleBlock(inst, other: CInstance; ev: CEvent; ind: Integer): Integer;
begin
  Inc(ind);
  while (ind < ev.numb) and (ev.GetAction(ind).act_kind <> ACT_END) do
  begin
    ind := HandleAction(inst, other, ev, ind);
    if (ind = 10000000) or (New_Room <> -1) then
    begin
      Result := 10000000;
      Exit;
    end;
  end;
  Result := ind + 1;
end;

function HandleAction(inst, other: CInstance; ev: CEvent; ind: Integer): Integer;
begin
  if (ind < ev.numb) and (New_Room = -1) then
  begin
    if ev.GetAction(ind).act_kind = ACT_BEGIN then
      Result := HandleBlock(inst, other, ev, ind)
    else if ev.GetAction(ind).act_kind = ACT_REPEAT then
      Result := HandleRepeat(inst, other, ev, ind)
    else if ev.GetAction(ind).is_question then
      Result := HandleCondition(inst, other, ev, ind)
    else
      Result := HandleNormalAction(inst, other, ev, ind);
  end
  else
    Result := 10000000;

  if New_Room <> -1 then
    Result := 10000000;
end;

function Find_Event(objind, evtype, evnumb: Integer; var actobj: Integer): CEvent;
var
  obj: CObject;
begin
  Result := nil;
  actobj := objind;
  obj := Object_Data(objind);
  while obj <> nil do
  begin
    Result := obj.GetEventDirect(evtype, evnumb);
    if Result <> nil then
      Exit;
    if (obj.parent < 0) or (not Object_Exists(obj.parent)) then
      Break;
    actobj := obj.parent;
    obj := Object_Data(obj.parent);
  end;

  // For collision events, also search ancestors of the colliding object
  if (evtype = 4) and Object_Exists(evnumb) then
  begin
    while True do
    begin
      evnumb := Object_Data(evnumb).parent;
      if (evnumb < 0) or (not Object_Exists(evnumb)) then
        Break;
      actobj := objind;
      obj := Object_Data(objind);
      while obj <> nil do
      begin
        Result := obj.GetEventDirect(4, evnumb);
        if Result <> nil then
          Exit;
        if (obj.parent < 0) or (not Object_Exists(obj.parent)) then
          Break;
        actobj := obj.parent;
        obj := Object_Data(obj.parent);
      end;
    end;
  end;
end;

procedure Perform_Event_TimeLine(inst, other: CInstance; tlind, evind: Integer);
var
  tl: CTimeLine;
  ev: CEvent;
  oldObj, oldType, oldNumb, ind: Integer;
begin
  if New_Room <> -1 then
    Exit;

  tl := TimeLine_Data(tlind);
  if tl = nil then
    Exit;

  ev := tl.GetEvent(evind);
  if ev = nil then
    Exit;

  oldObj := Current_Object;
  oldType := Current_Event_Type;
  oldNumb := Current_Event_Number;

  Current_Object := tlind;
  Current_Event_Type := 100000;
  Current_Event_Number := tl.GetStep(evind);

  ind := 0;
  while ind < ev.numb do
    ind := HandleAction(inst, other, ev, ind);

  Current_Object := oldObj;
  Current_Event_Type := oldType;
  Current_Event_Number := oldNumb;
end;

procedure Perform_Event_Object(inst, other: CInstance; objind, evtype, evnumb: Integer);
var
  ev: CEvent;
  actobj, oldObj, oldType, oldNumb, ind: Integer;
begin
  if New_Room <> -1 then
    Exit;

  ev := Find_Event(objind, evtype, evnumb, actobj);
  if ev = nil then
    Exit;

  oldObj := Current_Object;
  oldType := Current_Event_Type;
  oldNumb := Current_Event_Number;

  Current_Object := actobj;
  Current_Event_Type := evtype;
  Current_Event_Number := evnumb;

  ind := 0;
  while ind < ev.numb do
    ind := HandleAction(inst, other, ev, ind);

  Current_Object := oldObj;
  Current_Event_Type := oldType;
  Current_Event_Number := oldNumb;
end;

procedure Perform_Event(inst, other: CInstance; evtype, evnumb: Integer);
begin
  if (New_Room = -1) and (inst <> nil) then
    Perform_Event_Object(inst, other, inst.i_objectindex, evtype, evnumb);
end;

procedure Perform_Event_All(evtype, evnumb: Integer);
var
  i: Integer;
  inst: CInstance;
begin
  if New_Room <> -1 then
    Exit;

  for i := 0 to Run_Room.r_inumb - 1 do
  begin
    inst := Run_Room.GetInstance(i);
    if not inst.i_marked then
      Perform_Event_Object(inst, inst, inst.i_objectindex, evtype, evnumb);
  end;
end;

end.
