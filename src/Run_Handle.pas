unit Run_Handle;

{$mode delphi}

interface

procedure Collision_HandleCollision;
procedure Interaction_HandleKeyboard;
procedure Interaction_HandleMouse;
procedure Interaction_HandleJoystick;
procedure Others_HandleAlarm;
procedure Others_HandleStep(kind: Integer);
procedure Others_HandleOther;
procedure Others_HandleTimeLine;

implementation

uses
  Windows, MMSystem, SysUtils, logger,
  Run_Global, Instance_Class, Room_Class, Object_Lists,
  Event_Main, IO_Main, Graphics_Window, Sprite_Main,
  Timeline_Class, Timeline_Main,
  Trigger_Class, Trigger_Main, Code_Main, Code_Exec, Code_Error;

var
  Interaction_MouseX: Integer;
  Interaction_MouseY: Integer;
  Interaction_MouseXPrevious: Integer;
  Interaction_MouseYPrevious: Integer;

procedure Collision_HandleCollision;
var
  i, j, k: Integer;
  o1, o2: Integer;
  inst1, inst2: CInstance;
begin
  for i := 0 to Obj_Col_Numb - 1 do
  begin
    o1 := Obj_Col_Pairs[i].o1;
    o2 := Obj_Col_Pairs[i].o2;
    for j := 0 to Run_Room.Obj_Number(o1) - 1 do
    begin
      inst1 := Run_Room.Obj_Instance(o1, j);
      if not inst1.i_marked then
      begin
        for k := 0 to Run_Room.Obj_Number(o2) - 1 do
        begin
          if (o1 <> o2) or (k >= j) then
          begin
            inst2 := Run_Room.Obj_Instance(o2, k);
            if inst1.Collision_Instance(inst2, True) then
            begin
              if inst1.i_solid or inst2.i_solid then
              begin
                inst1.SetPosition(inst1.i_xprevious, inst1.i_yprevious);
                inst1.Set_PathPosition(inst1.i_pathpositionprevious);
                inst2.SetPosition(inst2.i_xprevious, inst2.i_yprevious);
                inst2.Set_PathPosition(inst2.i_pathpositionprevious);
              end;
              Perform_Event(inst1, inst2, 4, inst2.i_objectindex);
              Perform_Event(inst2, inst1, 4, inst1.i_objectindex);
              if inst1.i_solid or inst2.i_solid then
              begin
                inst1.Adapt_Path;
                inst2.Adapt_Path;
                inst1.SetPosition(inst1.i_x + inst1.i_hspeed, inst1.i_y + inst1.i_vspeed);
                inst2.SetPosition(inst2.i_x + inst2.i_hspeed, inst2.i_y + inst2.i_vspeed);
                if inst1.Collision_Instance(inst2, True) then
                begin
                  inst1.SetPosition(inst1.i_xprevious, inst1.i_yprevious);
                  inst1.Set_PathPosition(inst1.i_pathpositionprevious);
                  inst2.SetPosition(inst2.i_xprevious, inst2.i_yprevious);
                  inst2.Set_PathPosition(inst2.i_pathpositionprevious);
                end;
              end;
            end;
          end;
        end;
      end;
    end;
  end;
end;

procedure Interaction_HandleKey(key: Integer);
var
  i, j, obj: Integer;
  inst: CInstance;
begin
  if (key < 0) or (key >= Length(Obj_Numb_Event[5])) then
    Exit;
  for i := 0 to Obj_Numb_Event[5][key] - 1 do
  begin
    obj := Obj_Has_Event[5][key][i];
    for j := 0 to Run_Room.Obj_Number(obj) - 1 do
    begin
      inst := Run_Room.Obj_Instance(obj, j);
      if not inst.i_marked then
        Perform_Event(inst, inst, 5, key);
    end;
  end;
end;

procedure Interaction_HandleKeyPress(key: Integer);
var
  i, j, obj: Integer;
  inst: CInstance;
begin
  if (key < 0) or (key >= Length(Obj_Numb_Event[9])) then
    Exit;
  for i := 0 to Obj_Numb_Event[9][key] - 1 do
  begin
    obj := Obj_Has_Event[9][key][i];
    for j := 0 to Run_Room.Obj_Number(obj) - 1 do
    begin
      inst := Run_Room.Obj_Instance(obj, j);
      if not inst.i_marked then
        Perform_Event(inst, inst, 9, key);
    end;
  end;
end;

procedure Interaction_HandleKeyRelease(key: Integer);
var
  i, j, obj: Integer;
  inst: CInstance;
begin
  if (key < 0) or (key >= Length(Obj_Numb_Event[10])) then
    Exit;
  for i := 0 to Obj_Numb_Event[10][key] - 1 do
  begin
    obj := Obj_Has_Event[10][key][i];
    for j := 0 to Run_Room.Obj_Number(obj) - 1 do
    begin
      inst := Run_Room.Obj_Instance(obj, j);
      if not inst.i_marked then
        Perform_Event(inst, inst, 10, key);
    end;
  end;
end;

procedure Interaction_HandleKeyboard;
var
  nokey, anykey: Boolean;
  i: Integer;
begin
  nokey := True;
  anykey := False;
  for i := 8 to 255 do
  begin
    if IO_Key_Down(i) or IO_Key_Pressed(i) then
    begin
      nokey := False;
      anykey := True;
      Interaction_HandleKey(i);
    end;
  end;
  if nokey then
    Interaction_HandleKey(0);
  if anykey then
    Interaction_HandleKey(1);

  nokey := True;
  anykey := False;
  for i := 8 to 255 do
  begin
    if IO_Key_Pressed(i) then
    begin
      nokey := False;
      anykey := True;
      Interaction_HandleKeyPress(i);
    end;
  end;
  if nokey then
    Interaction_HandleKeyPress(0);
  if anykey then
    Interaction_HandleKeyPress(1);

  nokey := True;
  anykey := False;
  for i := 8 to 255 do
  begin
    if IO_Key_Released(i) then
    begin
      nokey := False;
      anykey := True;
      Interaction_HandleKeyRelease(i);
    end;
  end;
  if nokey then
    Interaction_HandleKeyRelease(0);
  if anykey then
    Interaction_HandleKeyRelease(1);
end;

procedure Interaction_HandleMouseGlobal(ev: Integer);
var
  i, j, obj: Integer;
  inst: CInstance;
begin
  if (ev < 0) or (ev >= Length(Obj_Numb_Event[6])) then
    Exit;
  for i := 0 to Obj_Numb_Event[6][ev] - 1 do
  begin
    obj := Obj_Has_Event[6][ev][i];
    for j := 0 to Run_Room.Obj_Number(obj) - 1 do
    begin
      inst := Run_Room.Obj_Instance(obj, j);
      if not inst.i_marked then
        Perform_Event(inst, inst, 6, ev);
    end;
  end;
end;

procedure Interaction_HandleButton(ev: Integer);
var
  i, j, obj: Integer;
  inst: CInstance;
begin
  if (ev < 0) or (ev >= Length(Obj_Numb_Event[6])) then
    Exit;
  for i := 0 to Obj_Numb_Event[6][ev] - 1 do
  begin
    obj := Obj_Has_Event[6][ev][i];
    for j := 0 to Run_Room.Obj_Number(obj) - 1 do
    begin
      inst := Run_Room.Obj_Instance(obj, j);
      if (not inst.i_marked) and
         inst.Collision_Point(Interaction_MouseX, Interaction_MouseY, True) then
        Perform_Event(inst, inst, 6, ev);
    end;
  end;
end;

procedure Interaction_HandleEnter;
var
  i, j, obj: Integer;
  inst: CInstance;
begin
  // Mouse enter event (6, 10)
  for i := 0 to Obj_Numb_Event[6][10] - 1 do
  begin
    obj := Obj_Has_Event[6][10][i];
    for j := 0 to Run_Room.Obj_Number(obj) - 1 do
    begin
      inst := Run_Room.Obj_Instance(obj, j);
      if (not inst.i_marked) and
         inst.Collision_Point(Interaction_MouseX, Interaction_MouseY, True) and
         (not inst.Collision_Point(Interaction_MouseXPrevious, Interaction_MouseYPrevious, True)) then
        Perform_Event(inst, inst, 6, 10);
    end;
  end;

  // Mouse leave event (6, 11)
  for i := 0 to Obj_Numb_Event[6][11] - 1 do
  begin
    obj := Obj_Has_Event[6][11][i];
    for j := 0 to Run_Room.Obj_Number(obj) - 1 do
    begin
      inst := Run_Room.Obj_Instance(obj, j);
      if (not inst.i_marked) and
         inst.Collision_Point(Interaction_MouseXPrevious, Interaction_MouseYPrevious, True) and
         (not inst.Collision_Point(Interaction_MouseX, Interaction_MouseY, True)) then
        Perform_Event(inst, inst, 6, 11);
    end;
  end;
end;

procedure Interaction_HandleMouse;
var
  nobut: Boolean;
  i: Integer;
begin
  Interaction_MouseXPrevious := Interaction_MouseX;
  Interaction_MouseYPrevious := Interaction_MouseY;
  Interaction_MouseX := GR_Window_Views_Mouse_Get_X;
  Interaction_MouseY := GR_Window_Views_Mouse_Get_Y;

  nobut := True;
  for i := 1 to 3 do
  begin
    if IO_Button_Down(i) or IO_Button_Pressed(i) then
    begin
      Interaction_HandleButton(i - 1);
      Interaction_HandleMouseGlobal(49 + i);
      nobut := False;
    end;
  end;
  if nobut then
    Interaction_HandleButton(3);

  for i := 1 to 3 do
  begin
    if IO_Button_Pressed(i) then
    begin
      Interaction_HandleButton(3 + i);
      Interaction_HandleMouseGlobal(12);
      Interaction_HandleMouseGlobal(52 + i);
    end;
  end;

  for i := 1 to 3 do
  begin
    if IO_Button_Released(i) then
    begin
      Interaction_HandleButton(6 + i);
      Interaction_HandleMouseGlobal(13);
      Interaction_HandleMouseGlobal(55 + i);
    end;
  end;

  Interaction_HandleEnter;

  if IO_Wheel_Up then
    Interaction_HandleMouseGlobal(60);
  if IO_Wheel_Down then
    Interaction_HandleMouseGlobal(61);
end;

procedure Interaction_HandleJoy(ev: Integer);
var
  i, j, obj: Integer;
  inst: CInstance;
begin
  if (ev < 0) or (ev >= Length(Obj_Numb_Event[6])) then
    Exit;
  for i := 0 to Obj_Numb_Event[6][ev] - 1 do
  begin
    obj := Obj_Has_Event[6][ev][i];
    for j := 0 to Run_Room.Obj_Number(obj) - 1 do
    begin
      inst := Run_Room.Obj_Instance(obj, j);
      if not inst.i_marked then
        Perform_Event(inst, inst, 6, ev);
    end;
  end;
end;

procedure Interaction_HandleJoystick;
var
  ji: TJoyInfoEx;
begin
  FillChar(ji, SizeOf(ji), 0);
  ji.dwSize := SizeOf(ji);
  ji.dwFlags := JOY_RETURNALL;
  if joyGetPosEx(JOYSTICKID1, @ji) = JOYERR_NOERROR then
  begin
    if ji.wXpos < $4E20 then Interaction_HandleJoy(16);
    if ji.wXpos > $ABE0 then Interaction_HandleJoy(17);
    if ji.wYpos < $4E20 then Interaction_HandleJoy(18);
    if ji.wYpos > $ABE0 then Interaction_HandleJoy(19);
    if (ji.wButtons and 1) <> 0 then Interaction_HandleJoy(21);
    if (ji.wButtons and 2) <> 0 then Interaction_HandleJoy(22);
    if (ji.wButtons and 4) <> 0 then Interaction_HandleJoy(23);
    if (ji.wButtons and 8) <> 0 then Interaction_HandleJoy(24);
    if (ji.wButtons and $10) <> 0 then Interaction_HandleJoy(25);
    if (ji.wButtons and $20) <> 0 then Interaction_HandleJoy(26);
    if (ji.wButtons and $40) <> 0 then Interaction_HandleJoy(27);
    if (ji.wButtons and $80) <> 0 then Interaction_HandleJoy(28);
  end;

  FillChar(ji, SizeOf(ji), 0);
  ji.dwSize := SizeOf(ji);
  ji.dwFlags := JOY_RETURNALL;
  if joyGetPosEx(JOYSTICKID2, @ji) = JOYERR_NOERROR then
  begin
    if ji.wXpos < $4E20 then Interaction_HandleJoy(31);
    if ji.wXpos > $ABE0 then Interaction_HandleJoy(32);
    if ji.wYpos < $4E20 then Interaction_HandleJoy(33);
    if ji.wYpos > $ABE0 then Interaction_HandleJoy(34);
    if (ji.wButtons and 1) <> 0 then Interaction_HandleJoy(36);
    if (ji.wButtons and 2) <> 0 then Interaction_HandleJoy(37);
    if (ji.wButtons and 4) <> 0 then Interaction_HandleJoy(38);
    if (ji.wButtons and 8) <> 0 then Interaction_HandleJoy(39);
    if (ji.wButtons and $10) <> 0 then Interaction_HandleJoy(40);
    if (ji.wButtons and $20) <> 0 then Interaction_HandleJoy(41);
    if (ji.wButtons and $40) <> 0 then Interaction_HandleJoy(42);
    if (ji.wButtons and $80) <> 0 then Interaction_HandleJoy(43);
  end;
end;

procedure Others_HandleAlarm;
var
  i, j, k, obj: Integer;
  inst: CInstance;
begin
  for i := 0 to 11 do
  begin
    for j := 0 to Obj_Numb_Event[2][i] - 1 do
    begin
      obj := Obj_Has_Event[2][i][j];
      for k := 0 to Run_Room.Obj_Number(obj) - 1 do
      begin
        inst := Run_Room.Obj_Instance(obj, k);
        if not inst.i_marked then
        begin
          if inst.Get_Timer(i) >= 0 then
            inst.Set_Timer(i, inst.Get_Timer(i) - 1);
          if inst.Get_Timer(i) = 0 then
            Perform_Event(inst, inst, 2, i);
        end;
      end;
    end;
  end;
end;

procedure Others_HandleStep(kind: Integer);
var
  t, i, j, obj: Integer;
  inst: CInstance;
  tr: CTrigger;
  res: RValue;
begin
  // Evaluate GM 8.1 triggers bound to this step moment (0=step, 1=begin step, 2=end step)
  for t := 0 to Trigger_Number - 1 do
  begin
    if (t < Length(Obj_Numb_Event[11])) and (Obj_Numb_Event[11][t] > 0) and Trigger_Exists(t) then
    begin
      tr := Trigger_Data(t);
      if (tr <> nil) and (tr.moment = kind) then
      begin
        for i := 0 to Obj_Numb_Event[11][t] - 1 do
        begin
          obj := Obj_Has_Event[11][t][i];
          for j := 0 to Run_Room.Obj_Number(obj) - 1 do
          begin
            inst := Run_Room.Obj_Instance(obj, j);
            if not inst.i_marked then
            begin
              res.kind := VALUE_REAL;
              res.val := 0.0;
              if (tr.code <> nil) and Code_Execute_Special(inst, inst, tr.code, res) then
              begin
                if (res.kind = VALUE_REAL) and (res.val >= 0.5) then
                  Perform_Event(inst, inst, 11, t);
              end
              else
                Error_Show('Error in trigger condition for trigger ' + Trigger_Name(t) + #13 + Code_Error_String, False);
            end;
          end;
        end;
      end;
    end;
  end;

  for i := 0 to Obj_Numb_Event[3][kind] - 1 do
  begin
    obj := Obj_Has_Event[3][kind][i];
    for j := 0 to Run_Room.Obj_Number(obj) - 1 do
    begin
      inst := Run_Room.Obj_Instance(obj, j);
      if not inst.i_marked then
      begin
        try
          Perform_Event(inst, inst, 3, kind);
        except
          on E: Exception do
            Log.LogError(E.Message + ', Event Kind : ' + IntToStr(kind), 'HandleStep');
        end;
      end;
    end;
  end;
end;

procedure Others_HandleOther;
var
  v, i, j, obj: Integer;
  inst: CInstance;
  vw: CView;
begin
  // Outside room (7, 0)
  for i := 0 to Obj_Numb_Event[7][0] - 1 do
  begin
    obj := Obj_Has_Event[7][0][i];
    for j := 0 to Run_Room.Obj_Number(obj) - 1 do
    begin
      inst := Run_Room.Obj_Instance(obj, j);
      if not inst.i_marked then
      begin
        if Sprite_Exists(inst.i_spriteindex) or Sprite_Exists(inst.i_maskindex) then
        begin
          if (inst.i_bbox.Right < 0) or (inst.i_bbox.Left > Run_Room.r_width) or
             (inst.i_bbox.Bottom < 0) or (inst.i_bbox.Top > Run_Room.r_height) then
            Perform_Event(inst, inst, 7, 0);
        end
        else
        begin
          if (inst.i_x < 0.0) or (inst.i_x > Run_Room.r_width) or
             (inst.i_y < 0.0) or (inst.i_y > Run_Room.r_height) then
            Perform_Event(inst, inst, 7, 0);
        end;
      end;
    end;
  end;

  // Intersect boundary (7, 1)
  for i := 0 to Obj_Numb_Event[7][1] - 1 do
  begin
    obj := Obj_Has_Event[7][1][i];
    for j := 0 to Run_Room.Obj_Number(obj) - 1 do
    begin
      inst := Run_Room.Obj_Instance(obj, j);
      if not inst.i_marked then
      begin
        if Sprite_Exists(inst.i_spriteindex) or Sprite_Exists(inst.i_maskindex) then
        begin
          if (inst.i_bbox.Left < 0) or (inst.i_bbox.Right > Run_Room.r_width) or
             (inst.i_bbox.Top < 0) or (inst.i_bbox.Bottom > Run_Room.r_height) then
            Perform_Event(inst, inst, 7, 1);
        end
        else
        begin
          if (inst.i_x < 0.0) or (inst.i_x > Run_Room.r_width) or
             (inst.i_y < 0.0) or (inst.i_y > Run_Room.r_height) then
            Perform_Event(inst, inst, 7, 1);
        end;
      end;
    end;
  end;

  // Outside view 0..7 (7, 40..47)
  for v := 0 to 7 do
  begin
    vw := Run_Room.GetView(v);
    if Run_Room.r_enableviews and vw.visible then
    begin
      for i := 0 to Obj_Numb_Event[7][40 + v] - 1 do
      begin
        obj := Obj_Has_Event[7][40 + v][i];
        for j := 0 to Run_Room.Obj_Number(obj) - 1 do
        begin
          inst := Run_Room.Obj_Instance(obj, j);
          if not inst.i_marked then
          begin
            if Sprite_Exists(inst.i_spriteindex) or Sprite_Exists(inst.i_maskindex) then
            begin
              if (inst.i_bbox.Right < vw.xview) or
                 (inst.i_bbox.Left > vw.xview + vw.wview) or
                 (inst.i_bbox.Bottom < vw.yview) or
                 (inst.i_bbox.Top > vw.yview + vw.hview) then
                Perform_Event(inst, inst, 7, 40 + v);
            end
            else
            begin
              if (inst.i_x < vw.xview) or
                 (inst.i_x > vw.xview + vw.wview) or
                 (inst.i_y < vw.yview) or
                 (inst.i_y > vw.yview + vw.hview) then
                Perform_Event(inst, inst, 7, 40 + v);
            end;
          end;
        end;
      end;
    end;
  end;

  // Boundary view 0..7 (7, 50..57)
  for v := 0 to 7 do
  begin
    vw := Run_Room.GetView(v);
    if Run_Room.r_enableviews and vw.visible then
    begin
      for i := 0 to Obj_Numb_Event[7][50 + v] - 1 do
      begin
        obj := Obj_Has_Event[7][50 + v][i];
        for j := 0 to Run_Room.Obj_Number(obj) - 1 do
        begin
          inst := Run_Room.Obj_Instance(obj, j);
          if not inst.i_marked then
          begin
            if Sprite_Exists(inst.i_spriteindex) or Sprite_Exists(inst.i_maskindex) then
            begin
              if (inst.i_bbox.Left < vw.xview) or
                 (inst.i_bbox.Right > vw.xview + vw.wview) or
                 (inst.i_bbox.Top < vw.yview) or
                 (inst.i_bbox.Bottom > vw.yview + vw.hview) then
                Perform_Event(inst, inst, 7, 50 + v);
            end
            else
            begin
              if (inst.i_x < vw.xview) or
                 (inst.i_x > vw.xview + vw.wview) or
                 (inst.i_y < vw.yview) or
                 (inst.i_y > vw.yview + vw.hview) then
                Perform_Event(inst, inst, 7, 50 + v);
            end;
          end;
        end;
      end;
    end;
  end;
end;

procedure Others_HandleTimeLine;
var
  i, k, tlind, i1, i2: Integer;
  inst: CInstance;
  tl: CTimeLine;
begin
  for i := 0 to Run_Room.r_inumb - 1 do
  begin
    inst := Run_Room.GetInstance(i);
    if not inst.i_marked then
    begin
      tlind := inst.i_timelineindex;
      if tlind >= 0 then
      begin
        tl := TimeLine_Data(tlind);
        if (tl <> nil) and (tl.numb > 0) and inst.i_timeline_running and (inst.i_timelinespeed <> 0.0) then
        begin
          if inst.i_timelinespeed > 0.0 then
          begin
            i1 := tl.FindLarger(inst.i_timelineposition);
            inst.i_timelineposition := inst.i_timelineposition + inst.i_timelinespeed;
            i2 := tl.FindLarger(inst.i_timelineposition);
            for k := i1 to i2 - 1 do
              Perform_Event_TimeLine(Run_Room.GetInstance(i), Run_Room.GetInstance(i), tlind, k);
            if (inst.i_timelineposition > tl.GetStep(tl.numb - 1)) and inst.i_timeline_loop then
              inst.i_timelineposition := 0.0;
          end
          else
          begin
            i1 := tl.FindSmaller(inst.i_timelineposition);
            inst.i_timelineposition := inst.i_timelineposition + inst.i_timelinespeed;
            i2 := tl.FindSmaller(inst.i_timelineposition);
            for k := i1 downto i2 + 1 do
              Perform_Event_TimeLine(Run_Room.GetInstance(i), Run_Room.GetInstance(i), tlind, k);
            if (inst.i_timelineposition < 0.0) and inst.i_timeline_loop then
              inst.i_timelineposition := tl.GetStep(tl.numb - 1);
          end;
        end;
      end;
    end;
  end;
end;

end.
