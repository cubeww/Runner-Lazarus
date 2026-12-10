unit Run_Main;

{$mode delphi}

interface

uses
  Windows, Messages, Classes, Forms;

type
  TRunnerForm = class(TForm)
  protected
    procedure WMSysCommand(var Msg: TWMSysCommand); message WM_SYSCOMMAND;
    procedure WMEraseBkgnd(var Msg: TWMEraseBkgnd); message WM_ERASEBKGND;
  public
    constructor Create(AOwner: TComponent); override;
  end;

var
  RunnerForm: TRunnerForm = nil;

procedure Run_Start;
procedure Run_Stop;
procedure Run_Pause;
procedure Run_Step;
procedure Run_ProcessMessages;

implementation

uses
  SysUtils, Math, logger,
  Run_Global, Run_Command, Run_Handle,
  Instance_Class, Room_Class, Room_Main, Room_Draw,
  Object_Lists, Event_Main, Event_Action, Extension_Main,
  Variable_Main, Code_Main, Code_Exec, Code_Error,
  IO_Main, Option_Main, Help_Main, Sound_Main, Support_Message,
  Support_Various, Graphics_Window, Graphics_Display, Graphics_Direct3D,
  Graphics_Surface, Graphics_Transition,
  Particle_Main, Particle_Effect, Debug_Main;

var
  PersNumb: Integer = 0;
  PersInst: array of CInstance;

{ TRunnerForm }

constructor TRunnerForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner, 0);
  { LCL Win32 defaults TForm.DoubleBuffered to True, which BitBlts a blank
    COLOR_BTNFACE offscreen buffer over the D3D8 viewport on every WM_PAINT
    (e.g. when the first keypress triggers WM_UPDATEUISTATE). }
  DoubleBuffered := False;
end;

procedure TRunnerForm.WMEraseBkgnd(var Msg: TWMEraseBkgnd);
begin
  { FormPaint draws the letterbox bands and presents the D3D8 backbuffer directly. }
  Msg.Result := 1;
end;

procedure TRunnerForm.WMSysCommand(var Msg: TWMSysCommand);
var
  cmd: Cardinal;
begin
  cmd := Msg.CmdType and $FFF0;
  if Option_DisableScreensaver and
     ((cmd = SC_SCREENSAVE) or (cmd = SC_MONITORPOWER)) then
  begin
    Msg.Result := -1;
    Exit;
  end;
  inherited;
end;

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
      Log.LogError('COMPILATION ERROR in room script', 'StartRoom');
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
  if Run_Room = nil then
    Exit;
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
  frm: TForm;
begin
  if Help_IsVisible or Splash_IsVisible then
    Exit;

  frm := GR_Window_Get_Form;
  if Option_Freeze and (frm <> nil) and (not frm.Active) then
    Exit;

  if HandleSpecialKeys then
    Exit;

  if (frm <> nil) and (not frm.Active) then
    IO_Clear;

  for i := 0 to Run_Room.r_inumb - 1 do
  begin
    inst := Run_Room.GetInstance(i);
    inst.i_xprevious := inst.i_x;
    inst.i_yprevious := inst.i_y;
    inst.Set_PathPositionPrevious(inst.i_pathposition);
  end;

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
  if DebugMode then
    UpdateDebugInfo;
  IO_Start_Step;
  GR_Surface_Update;
  Sound_Update;
end;

procedure DoOneStep;
begin
  Run_ProcessMessages;
  DoAStep;
  if (New_Room = -1) and Draw_Automatic then
  begin
    GR_D3D_Finish_Frame;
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
      LoadGame;
  else
    SwitchRoom(New_Room);
  end;
  Run_ProcessMessages;
end;

procedure MainLoop;
var
  lasttime, curtime, waittime, fpstime: Int64;
  fpscnt: Integer;
begin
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
      LoadGame;
  else
    SwitchRoom(New_Room);
  end;

  Timing_Init;
  lasttime := Timing_Time;
  FPS := 0;
  fpscnt := 0;
  fpstime := lasttime;
  Run_ProcessMessages;

  while Run_Running and (not Run_Paused) do
  begin
    try
      DoAStep;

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
      if (fpstime div 1000000) < (lasttime div 1000000) then
      begin
        FPS := fpscnt;
        fpscnt := 0;
        fpstime := lasttime;
      end;
      Inc(fpscnt);

      if (New_Room = -1) and Draw_Automatic then
      begin
        GR_D3D_Finish_Frame;
        if Display_Reset_Pending then
        begin
          GR_Display_Reset;
          GR_D3D_Reset;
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
          LoadGame;
      else
        SwitchRoom(New_Room);
      end;

      Run_ProcessMessages;
    except
      on E: Exception do
        Log.LogError('Error: ' + E.Message, 'MainLoop');
    end;
  end;
end;

procedure Run_Start;
begin
  if not Run_Running then
  begin
    Run_Running := True;
    StartGame;
  end;
  Run_Running := True;
  Run_Paused := False;
  MainLoop;
  if not Run_Running then
    EndGame;
end;

procedure Run_Stop;
begin
  if Run_Paused then
    EndGame;
  Run_Running := False;
  Run_Paused := False;
end;

procedure Run_Pause;
begin
  Run_Paused := True;
end;

procedure Run_Step;
begin
  if Run_Running and Run_Paused then
    DoOneStep;
end;

procedure Run_ProcessMessages;
var
  Msg: TMsg;
begin
  while PeekMessageW(Msg, 0, 0, 0, PM_REMOVE) do
  begin
    TranslateMessage(Msg);
    DispatchMessageW(Msg);
  end;
end;

end.
