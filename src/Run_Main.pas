unit Run_Main;

{$mode delphi}

interface

procedure Run_Start;
procedure Run_Stop;
procedure Run_Pause;
procedure Run_Step;
procedure Run_ProcessMessages;

implementation

uses
  SysUtils, Math, sdl, logger,
  Run_Global, Run_Command, Run_Handle,
  Instance_Class, Room_Class, Room_Main, Room_Draw,
  Object_Lists, Event_Main, Event_Action, Extension_Main,
  Variable_Main, Code_Main, Code_Exec, Code_Error,
  IO_Main, Option_Main, Help_Main, Sound_Main,
  Support_Various, Graphics_Window, Graphics_Display, Graphics_OpenGL, Graphics_Transition,
  Particle_Main, Particle_Effect;

var
  PersNumb: Integer = 0;
  PersInst: array of CInstance;

function HandleSpecialKeys: Boolean;
var
  i: Integer;
begin
  Result := False;
  if Option_HelpKey and (IO_Key_Last_Get = 112) then
  begin
    IO_Key_Last_Set(0);
    Help_Show;
    IO_Clear;
  end
  else if Option_QuitKey and (IO_Key_Last_Get = 27) then
  begin
    IO_Key_Last_Set(0);
    Command_EndGame;
  end
  else if Option_ScreenKey and (IO_Key_Last_Get = 115) then
  begin
    IO_Key_Last_Set(0);
    GR_Window_Set_FullScreen(not GR_Window_Get_FullScreen);
  end
  else if Option_SaveKey and (IO_Key_Last_Get = 116) then
  begin
    IO_Key_Last_Set(0);
    Command_SaveGame('_save' + IntToStr(Game_ID) + '.sav');
  end
  else if Option_SaveKey and (IO_Key_Last_Get = 117) then
  begin
    IO_Key_Last_Set(0);
    Command_LoadGame('_save' + IntToStr(Game_ID) + '.sav');
  end
  else if Option_ScreenshotKey and (IO_Key_Last_Get = 120) then
  begin
    IO_Key_Last_Set(0);
    i := 100;
    while FileExists('screenshot' + IntToStr(i) + '.png') do
      Inc(i);
    Command_Screenshot('screenshot' + IntToStr(i) + '.png');
  end
  else
  begin
    Result := False;
  end;
end;

procedure StartRoom(rind: Integer; start: Boolean);
var
  i, j, oldlen: Integer;
  alreadyExists: Boolean;
  inst, dummy: CInstance;
  code: CCode;
  res: RValue;
begin
  New_Room := -1;
  IO_Clear;
  Effect_Clear;

  if Length(Run_Room_List) <= rind then
  begin
    oldlen := Length(Run_Room_List);
    SetLength(Run_Room_List, rind + 1);
    for i := oldlen to Length(Run_Room_List) - 1 do
      Run_Room_List[i] := nil;
  end;

  Current_Room := rind;
  Run_Room := Run_Room_List[rind];
  alreadyExists := (Run_Room <> nil);
  if not alreadyExists then
  begin
    Run_Room_List[rind] := CRoom.Create;
    Run_Room_List[rind].Assign(Room_Data(rind));
    Run_Room := Run_Room_List[rind];
  end;

  Draw_Room_SetSize;
  if start then
    GR_Window_Set_Visible(True);

  // Restore persistent instances carried over from previous room
  for i := 0 to PersNumb - 1 do
  begin
    for j := 0 to Run_Room.r_inumb - 1 do
      if Run_Room.GetInstance(j).i_id = PersInst[i].i_id then
        Run_Room.GetInstance(j).i_marked := True;
    inst := Run_Room.AddInstance(PersInst[i].i_x, PersInst[i].i_y, PersInst[i].i_objectindex);
    inst.Assign(PersInst[i]);
    PersInst[i].Free;
  end;

  // Run instance creation code and Create events for newly created room instances
  if not alreadyExists then
  begin
    for i := 0 to Run_Room.r_inumb - PersNumb - 1 do
    begin
      inst := Run_Room.GetInstance(i);
      if (inst <> nil) and (not inst.i_marked) then
      begin
        if Option_CreateBeforeCreationCode then
          Perform_Event_Object(inst, inst, inst.i_objectindex, 0, 0);
        if inst.i_initcode <> '' then
        begin
          code := CCode.Create(inst.i_initcode, False);
          if not code.Compile then
          begin
            Error_Show('COMPILATION ERROR in initialization code for instance'#13 + Code_Error_String, False);
            Log.LogError('COMPILATION ERROR in initialization code for instance', 'StartRoom');
          end
          else
            Code_Execute(inst, inst, code, res);
          code.Free;
        end;
        if not Option_CreateBeforeCreationCode then
          Perform_Event_Object(inst, inst, inst.i_objectindex, 0, 0);
      end;
    end;
  end;
  PersNumb := 0;

  if start then
    Perform_Event_All(7, 2); // Game Start

  // Execute room creation code
  if (not alreadyExists) and (Run_Room.r_code <> '') then
  begin
    code := CCode.Create(Run_Room.r_code, False);
    if not code.Compile then
    begin
      Error_Show('COMPILATION ERROR in room script'#13 + Code_Error_String, False);
      Log.LogError('COMPILATION ERROR in in room script', 'StartRoom');
    end
    else
    begin
      dummy := CInstance.Create(0.0, 0.0, 0, 0);
      Code_Execute(dummy, dummy, code, res);
      dummy.Free;
    end;
    code.Free;
  end;

  Perform_Event_All(7, 4); // Room Start

  if (New_Room = -1) and Draw_Automatic then
  begin
    Draw_Room;
    GR_Transition_Finish;
    GR_D3D_Start_Frame;
    Transition_Kind := 0;
  end;
end;

procedure EndRoom(ending: Boolean);
var
  nr, i: Integer;
  inst: CInstance;
begin
  GR_Transition_Start(Transition_Kind);
  Run_Room.RemoveMarked;
  nr := New_Room;
  New_Room := -1;
  Perform_Event_All(7, 5); // Room End
  if ending then
    Perform_Event_All(7, 3); // Game End
  New_Room := nr;

  PersNumb := 0;
  SetLength(PersInst, 10);
  for i := 0 to Run_Room.r_inumb - 1 do
  begin
    inst := Run_Room.GetInstance(i);
    if (not inst.i_marked) and inst.i_persistent then
    begin
      Inc(PersNumb);
      if Length(PersInst) < PersNumb then
        SetLength(PersInst, PersNumb + 5);
      PersInst[PersNumb - 1] := CInstance.Create(inst.i_x, inst.i_y, inst.i_objectindex, inst.i_id);
      PersInst[PersNumb - 1].Assign(inst);
      inst.i_marked := True;
    end;
  end;

  if not Run_Room.r_persistent then
  begin
    Run_Room_List[Current_Room].Free;
    Run_Room_List[Current_Room] := nil;
  end;
end;

procedure SwitchRoom(rm: Integer);
begin
  EndRoom(False);
  StartRoom(rm, False);
end;

procedure StartGame;
var
  i: Integer;
begin
  Create_Object_Lists;
  Variable_Global_Init;
  Score := 0;
  Lives := -1;
  Cursor_Sprite := -1;
  Cursor_SubImage := 0;
  Transition_Kind := 0;
  Randomize;
  Library_Execute_InitCode;
  if not Extension_Initialize then
    Exit;

  if Option_ShowCursor then
    GR_Window_Set_Cursor(0)
  else
    GR_Window_Set_Cursor(-1);

  SetLength(Run_Room_List, Room_Number);
  for i := 0 to Room_Number - 1 do
    Run_Room_List[i] := nil;
  PersNumb := 0;
  StartRoom(Room_First, True);
end;

procedure EndGame;
var
  i: Integer;
begin
  EndRoom(True);
  for i := 0 to Length(Run_Room_List) - 1 do
    Run_Room_List[i].Free;
  SetLength(Run_Room_List, 0);
  if not Extension_Finalize then
    Exit;
  GR_Window_Set_Cursor(0);
end;

procedure LoadGame;
begin
  New_Room := -1;
  IO_Clear;
  Command_LoadGame(Load_GameName);
end;

procedure DoAStep;
var
  i: Integer;
  inst: CInstance;
begin
  if HandleSpecialKeys then
    Exit;

  for i := 0 to Run_Room.r_inumb - 1 do
  begin
    inst := Run_Room.GetInstance(i);
    inst.i_xprevious := inst.i_x;
    inst.i_yprevious := inst.i_y;
    inst.Set_PathPositionPrevious(inst.i_pathposition);
  end;

  try
    Others_HandleStep(1);
    if New_Room <> -1 then Exit;
    Others_HandleTimeLine;
    if New_Room <> -1 then Exit;
    Others_HandleAlarm;
    if New_Room <> -1 then Exit;
    Interaction_HandleKeyboard;
    if New_Room <> -1 then Exit;
    Interaction_HandleJoystick;
    if New_Room <> -1 then Exit;
    Interaction_HandleMouse;
    if New_Room <> -1 then Exit;
    Others_HandleStep(0);
    if New_Room <> -1 then Exit;
  except
    Exit;
  end;

  for i := 0 to Run_Room.r_inumb - 1 do
  begin
    inst := Run_Room.GetInstance(i);
    inst.Adapt_Speed;
    if inst.Adapt_Path then
      Perform_Event(Run_Room.GetInstance(i), Run_Room.GetInstance(i), 7, 8);
    inst.SetPosition(inst.i_x + inst.i_hspeed, inst.i_y + inst.i_vspeed);
  end;

  Others_HandleOther;
  if New_Room <> -1 then Exit;
  Collision_HandleCollision;
  if New_Room <> -1 then Exit;
  Others_HandleStep(2);
  if New_Room <> -1 then Exit;

  ParticleSystem_UpdateAll;
  Run_Room.RemoveMarked;
  if Draw_Automatic then
    Draw_Room;
  Run_Room.ScrollBackground;

  for i := 0 to Run_Room.r_inumb - 1 do
  begin
    inst := Run_Room.GetInstance(i);
    inst.i_imageindex := inst.i_imageindex + inst.i_imagespeed;
    if Floor(inst.i_imageindex) >= inst.Get_ImageNumber then
    begin
      inst.i_imageindex := inst.i_imageindex - inst.Get_ImageNumber;
      Perform_Event(Run_Room.GetInstance(i), Run_Room.GetInstance(i), 7, 7);
    end;
  end;

  Inc(Cursor_SubImage);
  IO_Start_Step;
  Sound_Update;
end;

procedure MainLoop;
var
  lasttime, curtime, waittime, fpstime: Int64;
  fpscnt: Integer;
begin
  Log.LogStatus('In Mainloop', 'MainLoop');
  case New_Room of
    -1: ;
    -100, -400:
      begin
        Log.LogStatus('EndGame', 'MainLoop');
        Run_Running := False;
        Exit;
      end;
    -200:
      begin
        Log.LogStatus('RestartGame', 'MainLoop');
        EndGame;
        StartGame;
      end;
    -300:
      begin
        Log.LogStatus('LoadGame', 'MainLoop');
        LoadGame;
      end;
  else
    Log.LogStatus('SwitchRoom to ' + IntToStr(New_Room), 'MainLoop');
    SwitchRoom(New_Room);
  end;

  Log.LogStatus('InitTiming', 'MainLoop');
  Timing_Init;
  lasttime := Timing_Time;
  FPS := 0;
  fpscnt := 0;
  fpstime := lasttime;

  while Run_Running do
  begin
    try
      SDL_EnableUNICODE(1);
      while SDL_PollEvent(@G_Event) = 1 do
      begin
        case G_Event.type_ of
          SDL_QUITEV:
            begin
              Perform_Event_All(7, 30);
              Run_Running := False;
            end;
          SDL_ACTIVEEVENT:
            begin
              if G_Event.active.gain = 0 then
              begin
                case G_Event.active.state of
                  SDL_APPMOUSEFOCUS: ;
                  SDL_APPINPUTFOCUS, SDL_APPACTIVE:
                    if Option_Freeze then ;
                  SDL_APPMOUSEFOCUS or SDL_APPINPUTFOCUS: ;
                end;
              end;
            end;
        else
          G_InputManager.UpdateInputs(G_Event);
        end;
      end;
      SDL_PumpEvents;

      curtime := Timing_Time;
      if curtime < lasttime then
        lasttime := curtime;
      if Run_Room.r_speed <= 0 then
        Run_Room.r_speed := 1;
      waittime := (1000000 div Run_Room.r_speed) - (curtime - lasttime);
      if waittime < 0 then
        waittime := 0;
      if waittime >= 1000000 then
        waittime := 1000000;
      Timing_Sleep(waittime);
      lasttime := curtime + waittime;

      if lasttime < fpstime then
        fpstime := lasttime;
      if (lasttime div 1000000) > (fpstime div 1000000) then
      begin
        FPS := fpscnt;
        fpscnt := 0;
        fpstime := lasttime;
      end;
      Inc(fpscnt);

      if not Run_Paused then
      begin
        DoAStep;
        if (New_Room = -1) and Draw_Automatic then
        begin
          GR_D3D_Finish_Frame;
          if Display_Reset_Pending then
          begin
            GR_Display_Reset;
            Display_Reset_Pending := False;
          end;
          GR_D3D_Start_Frame;
        end;

        case New_Room of
          -1: ;
          -100, -400:
            begin
              Run_Running := False;
              Exit;
            end;
          -200:
            begin
              EndGame;
              StartGame;
            end;
          -300:
            begin
              LoadGame;
            end;
        else
          SwitchRoom(New_Room);
        end;

        Run_Paused := Run_DoStep;
        Run_DoStep := False;
      end;
    except
      on E: Exception do
        Log.LogError('Error : ' + E.Message + ' SDL Error : ' + string(SDL_GetError), 'MainLoop');
    end;
  end;
end;

procedure Run_Start;
begin
  if not Run_Running then
  begin
    Run_Running := True;
    Log.LogStatus('Calling StartGame', 'Run_Start');
    StartGame;
  end;
  Run_Paused := False;
  Log.LogStatus('Calling MainLoop', 'Run_Start');
  MainLoop;
  if not Run_Running then
  begin
    Log.LogStatus('Calling EndGame', 'Run_Start');
    EndGame;
  end;
end;

procedure Run_Stop;
begin
  Run_Running := False;
  Run_Paused := False;
end;

procedure Run_Pause;
begin
  Run_DoStep := True;
end;

procedure Run_Step;
begin
  Run_Paused := False;
  Run_DoStep := True;
end;

procedure Run_ProcessMessages;
begin
  while SDL_PollEvent(@G_Event) = 1 do
  begin
    case G_Event.type_ of
      SDL_QUITEV:
        begin
          Perform_Event_All(7, 30);
          Run_Running := False;
        end;
      SDL_ACTIVEEVENT:
        begin
          if G_Event.active.gain = 0 then
          begin
            case G_Event.active.state of
              SDL_APPMOUSEFOCUS: ;
              SDL_APPINPUTFOCUS, SDL_APPACTIVE:
                if Option_Freeze then ;
              SDL_APPMOUSEFOCUS or SDL_APPINPUTFOCUS: ;
            end;
          end;
        end;
    else
      G_InputManager.UpdateInputs(G_Event);
    end;
  end;
  SDL_PumpEvents;
end;

end.
