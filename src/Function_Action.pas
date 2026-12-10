unit Function_Action;

{$mode delphi}

interface

procedure InitActionFunctions;

implementation

uses
  SysUtils, Math, Graphics,
  Code_Main, Code_Function, Code_Error,
  Instance_Class, Object_Class, Object_Main, Room_Class, Room_Main, Room_Draw,
  Sprite_Class, Sprite_Main, Background_Class, Background_Main, Sound_Class, Sound_Main,
  Script_Main, Event_Main, IO_Main, Help_Main, Option_Main,
  Run_Global, Run_Command, Run_Score,
  Motion_Potential, Particle_Main, Particle_Effect,
  Graphics_Direct3D, Graphics_Window, Graphics_Draw, Graphics_Text,
  Support_CD, Support_File, Support_Message, Support_Various;

var
  Part_Syst: Integer = -1;
  Part_Type: array[0..15] of Integer;
  Part_Emit: array[0..15] of Integer;

function F_ActionUnknown(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Error_Show_Action('This action is no longer valid.', False);
end;

function F_ActionSetSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Command_SetSprite(inst, Round(args[0].val));
  if args[1].val > 0.0 then
  begin
    inst.Set_ImageScaleX(args[1].val);
    inst.Set_ImageScaleY(args[1].val);
  end;
end;

function F_ActionMove(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  i: Integer;
  hasOne: Boolean;
  dirIdx: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Length(args[0].str) = 9 then
  begin
    hasOne := False;
    for i := 1 to 9 do
      if args[0].str[i] = '1' then
        hasOne := True;
    if hasOne then
    begin
      if argument_relative then
        inst.Set_Speed(args[1].val + inst.i_speed)
      else
        inst.Set_Speed(args[1].val);
      repeat
        dirIdx := Random(9) + 1;
      until args[0].str[dirIdx] = '1';
      case dirIdx of
        1: inst.Set_Direction(225.0);
        2: inst.Set_Direction(270.0);
        3: inst.Set_Direction(315.0);
        4: inst.Set_Direction(180.0);
        5: begin
             inst.Set_Direction(0.0);
             inst.Set_Speed(0.0);
           end;
        6: inst.Set_Direction(0.0);
        7: inst.Set_Direction(135.0);
        8: inst.Set_Direction(90.0);
        9: inst.Set_Direction(45.0);
      end;
    end;
  end
  else
    Error_Show_Action('Wrong argument to action_move().', False);
end;

function F_ActionSetMotion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
    inst.AddTo_Speed(args[0].val, args[1].val)
  else
  begin
    inst.Set_Direction(args[0].val);
    inst.Set_Speed(args[1].val);
  end;
end;

function F_ActionSetHSpeed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
    inst.Set_HSpeed(args[0].val + inst.i_hspeed)
  else
    inst.Set_HSpeed(args[0].val);
end;

function F_ActionSetVSpeed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
    inst.Set_VSpeed(args[0].val + inst.i_vspeed)
  else
    inst.Set_VSpeed(args[0].val);
end;

function F_ActionSetGravity(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
  begin
    inst.i_gravitydir := args[0].val + inst.i_gravitydir;
    inst.i_gravity := args[1].val + inst.i_gravity;
  end
  else
  begin
    inst.i_gravitydir := args[0].val;
    inst.i_gravity := args[1].val;
  end;
end;

function F_ActionSetFriction(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
    inst.i_friction := args[0].val + inst.i_friction
  else
    inst.i_friction := args[0].val;
end;

function F_ActionMovePoint(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  tx, ty: Real;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
  begin
    tx := args[0].val + inst.i_x;
    ty := args[1].val + inst.i_y;
  end
  else
  begin
    tx := args[0].val;
    ty := args[1].val;
  end;
  Command_MoveTowards(inst, tx, ty, args[2].val);
end;

function F_ActionMoveTo(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
    inst.SetPosition(args[0].val + inst.i_x, args[1].val + inst.i_y)
  else
    inst.SetPosition(args[0].val, args[1].val);
end;

function F_ActionMoveStart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  inst.SetPosition(inst.i_xstart, inst.i_ystart);
end;

function F_ActionMoveRandom(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  xmin, xmax, ymin, ymax: Integer;
  hsnap, vsnap, tries: Integer;
  xx, yy: Real;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  xmin := 0;
  xmax := Run_Room.r_width;
  ymin := 0;
  ymax := Run_Room.r_height;
  if Sprite_Exists(inst.i_spriteindex) or Sprite_Exists(inst.i_maskindex) then
  begin
    xmin := Round(inst.i_x - inst.i_bbox.Left);
    xmax := Round(xmax + inst.i_x - inst.i_bbox.Right);
    ymin := Round(inst.i_y - inst.i_bbox.Top);
    ymax := Round(ymax + inst.i_y - inst.i_bbox.Bottom);
  end;
  hsnap := Round(args[0].val);
  vsnap := Round(args[1].val);
  tries := 0;
  while True do
  begin
    Inc(tries);
    xx := xmin + Random(xmax - xmin);
    if hsnap > 0 then
      xx := hsnap * Math.Floor(xx / hsnap);
    yy := ymin + Random(ymax - ymin);
    if vsnap > 0 then
      yy := vsnap * Math.Floor(yy / vsnap);
    if Command_IsFree(inst, xx, yy) then
    begin
      inst.SetPosition(xx, yy);
      Exit;
    end;
    if tries >= 100 then
      Exit;
  end;
end;

function F_ActionSnap(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Command_Snap(inst, args[0].val, args[1].val);
end;

function F_ActionWrap(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  dir: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  dir := Round(args[0].val);
  Command_Wrap(inst, (dir = 0) or (dir = 2), (dir = 1) or (dir = 2));
end;

function F_ActionReverseXDir(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  inst.Set_HSpeed(-inst.i_hspeed);
end;

function F_ActionReverseYDir(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  inst.Set_VSpeed(-inst.i_vspeed);
end;

function F_ActionMoveContact(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Command_MoveContact(inst, args[0].val, args[1].val, args[2].val >= 0.5);
end;

function F_ActionBounce(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Command_Bounce(inst, args[0].val >= 0.5, args[1].val = 1.0);
end;

function F_ActionPath(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  inst.Assign_Path(Round(args[0].val), args[1].val, 1.0, 0.0, args[3].val < 0.5, Round(args[2].val));
end;

function F_ActionPathEnd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  inst.Assign_Path(-1, 0.0, 1.0, 0.0, False, 0);
end;

function F_ActionPathPosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
    inst.Set_PathPosition(args[0].val + inst.i_pathposition)
  else
    inst.Set_PathPosition(args[0].val);
end;

function F_ActionPathSpeed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
    inst.Set_PathSpeed(args[0].val + inst.i_pathspeed)
  else
    inst.Set_PathSpeed(args[0].val);
end;

function F_ActionLinearStep(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  tx, ty: Real;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
  begin
    tx := args[0].val + inst.i_x;
    ty := args[1].val + inst.i_y;
  end
  else
  begin
    tx := args[0].val;
    ty := args[1].val;
  end;
  Motion_Linear_Step(inst, tx, ty, args[2].val, -3, args[3].val >= 0.5);
end;

function F_ActionPotentialStep(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  tx, ty: Real;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
  begin
    tx := args[0].val + inst.i_x;
    ty := args[1].val + inst.i_y;
  end
  else
  begin
    tx := args[0].val;
    ty := args[1].val;
  end;
  Motion_Potential_Step(inst, tx, ty, args[2].val, -3, args[3].val >= 0.5);
end;

function F_ActionCreateObject(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  obj: Integer;
  xx, yy: Real;
  ni: CInstance;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  obj := Round(args[0].val);
  if Object_Exists(obj) then
  begin
    if argument_relative then
    begin
      xx := args[1].val + inst.i_x;
      yy := args[2].val + inst.i_y;
    end
    else
    begin
      xx := args[1].val;
      yy := args[2].val;
    end;
    ni := Run_Room.AddInstance(xx, yy, obj);
    Perform_Event(ni, ni, 0, 0);
  end
  else
    Error_Show_Action('Creating instance for non-existing object: ' + IntToStr(obj), False);
end;

function F_ActionCreateObjectMotion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  obj: Integer;
  xx, yy: Real;
  ni: CInstance;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  obj := Round(args[0].val);
  if Object_Exists(obj) then
  begin
    if argument_relative then
    begin
      xx := args[1].val + inst.i_x;
      yy := args[2].val + inst.i_y;
    end
    else
    begin
      xx := args[1].val;
      yy := args[2].val;
    end;
    ni := Run_Room.AddInstance(xx, yy, obj);
    ni.Set_Speed(args[3].val);
    ni.Set_Direction(args[4].val);
    Perform_Event(ni, ni, 0, 0);
  end
  else
    Error_Show_Action('Creating instance for non-existing object: ' + IntToStr(obj), False);
end;

function F_ActionCreateObjectRandom(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  idx: Integer;
  ni: CInstance;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Object_Exists(Round(args[0].val)) or Object_Exists(Round(args[1].val)) or
     Object_Exists(Round(args[2].val)) or Object_Exists(Round(args[3].val)) then
  begin
    repeat
      idx := Random(4);
    until Object_Exists(Round(args[idx].val));
    if argument_relative then
      ni := Run_Room.AddInstance(args[4].val + inst.i_x, args[5].val + inst.i_y, Round(args[idx].val))
    else
      ni := Run_Room.AddInstance(args[4].val, args[5].val, Round(args[idx].val));
    Perform_Event(ni, ni, 0, 0);
  end;
end;

function F_ActionChangeObject(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Command_Change(inst, Round(args[0].val), Round(args[1].val) > 0.5);
end;

function F_ActionKillObject(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Perform_Event(inst, inst, 1, 0);
  inst.i_marked := True;
end;

function F_ActionKillPosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
    Command_DestroyAt(args[0].val + inst.i_x, args[1].val + inst.i_y)
  else
    Command_DestroyAt(args[0].val, args[1].val);
end;

function F_ActionSpriteSet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Command_SetSprite(inst, Round(args[0].val));
  if args[1].val >= 0.0 then
    inst.i_imageindex := args[1].val;
  inst.i_imagespeed := args[2].val;
end;

function F_ActionSpriteTransform(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  inst.Set_ImageScaleX(args[0].val);
  inst.Set_ImageScaleY(args[1].val);
  inst.Set_ImageAngle(args[2].val);
  if (args[3].val = 1.0) or (args[3].val = 3.0) then
    inst.Set_ImageScaleX(-inst.i_imagescalex);
  if (args[3].val = 2.0) or (args[3].val = 3.0) then
    inst.Set_ImageScaleY(-inst.i_imagescaley);
end;

function F_ActionSpriteColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  inst.i_imageblend := Round(args[0].val);
  inst.i_imagealpha := args[1].val;
end;

function F_ActionSound(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  snd := Sound_Data(Round(args[0].val));
  if snd = nil then
    Error_Show_Action('Trying to play non-existing sound.', False)
  else if args[1].val < 0.5 then
    snd.Play(0)
  else
    snd.Play(-1);
end;

function F_ActionEndSound(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  snd := Sound_Data(Round(args[0].val));
  if snd <> nil then
    snd.Stop
  else
    Error_Show_Action('Trying to stop non-existing sound.', False);
end;

function F_ActionIfSound(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  snd := Sound_Data(Round(args[0].val));
  if snd <> nil then
    Result.val := Ord(snd.IsPlaying)
  else
    Result.val := 0.0;
end;

function F_ActionPreviousRoom(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Command_PreviousRoom(Round(args[0].val));
end;

function F_ActionNextRoom(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Command_NextRoom(Round(args[0].val));
end;

function F_ActionCurrentRoom(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Command_CurrentRoom(Round(args[0].val));
end;

function F_ActionAnotherRoom(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Command_GotoRoom(Round(args[0].val), Round(args[1].val));
end;

function F_ActionIfPreviousRoom(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(Room_First <> Current_Room);
end;

function F_ActionIfNextRoom(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(Room_Last <> Current_Room);
end;

function F_ActionSetAlarm(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[1].val);
  if (not argument_relative) or (inst.Get_Timer(ind) < 0) then
    inst.Set_Timer(ind, Round(args[0].val))
  else
    inst.Set_Timer(ind, inst.Get_Timer(ind) + Round(args[0].val));
end;

function F_ActionSleep(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if args[1].val >= 0.5 then
  begin
    Draw_Room;
    GR_D3D_Finish_Frame;
    GR_D3D_Start_Frame;
  end;
  Timing_Sleep(Round(1000.0 * args[0].val));
end;

function F_ActionSetTimeLine(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  inst.i_timelineindex := Round(args[0].val);
  inst.i_timelineposition := Round(args[1].val);
  inst.i_timeline_running := True;
end;

function F_ActionTimeLineSet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  inst.i_timelineindex := Round(args[0].val);
  inst.i_timelineposition := Round(args[1].val);
  inst.i_timeline_running := (Round(args[2].val) = 0);
  inst.i_timeline_loop := (Round(args[3].val) = 1);
end;

function F_ActionTimeLineStart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  inst.i_timeline_running := True;
end;

function F_ActionTimeLinePause(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  inst.i_timeline_running := False;
end;

function F_ActionTimeLineStop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  inst.i_timelineposition := 0.0;
  inst.i_timeline_running := False;
end;

function F_ActionSetTimeLinePosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
    inst.i_timelineposition := Round(args[0].val) + inst.i_timelineposition
  else
    inst.i_timelineposition := Round(args[0].val);
end;

function F_ActionSetTimeLineSpeed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
    inst.i_timelinespeed := inst.i_timelinespeed + args[0].val
  else
    inst.i_timelinespeed := args[0].val;
end;

function F_ActionMessage(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Message_ShowMessage(String_Replace_Hash(RValueToString(args[0])), '', 'OK', '');
  IO_Clear;
end;

function F_ActionShowInfo(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Help_Show;
  IO_Clear;
end;

function F_ActionShowVideo(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  IO_Clear;
end;

function F_ActionSplashVideo(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if not FileExists(args[0].str) then
    Error_Show_Action('Video file not found (or name too long).', False);
  IO_Clear;
end;

function F_ActionSplashText(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if not FileExists(args[0].str) then
    Error_Show_Action('Text file not found.', False);
  IO_Clear;
end;

function F_ActionSplashImage(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if not FileExists(args[0].str) then
    Error_Show_Action('Image file not found.', False);
  IO_Clear;
end;

function F_ActionSplashWeb(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Round(args[1].val) < 0.5 then
  begin
    IO_Clear;
  end
  else
  begin
    if Secure_Mode then
      Error_Show_Action('In secure mode you cannot open webpages.', False)
    else
    begin
      if not File_ShellExecute(args[0].str, '', GetCurrentDir, False) then
        Error_Show_Action('Failed to open the webpage.', False);
      IO_Clear;
    end;
  end;
end;

function F_ActionSplashSettings(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Splash_Caption := args[0].str;
  Splash_Fullscreen := (Round(args[1].val) = 2);
  Splash_Main := (Round(args[1].val) = 0);
  Splash_CloseButton := (Round(args[2].val) = 0);
  Splash_StopKey := (Round(args[3].val) = 0);
  Splash_StopMouse := (Round(args[4].val) = 0);
end;

function F_ActionEndGame(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Command_EndGame;
end;

function F_ActionRestartGame(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Command_RestartGame;
end;

function F_ActionSaveGame(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Command_SaveGame(args[0].str);
end;

function F_ActionLoadGame(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Load_GameName := args[0].str;
  New_Room := -300;
end;

function F_ActionReplaceSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  spr: CSprite;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to replace non-existing resource.', False);
    Exit;
  end;
  if not FileExists(args[1].str) then
  begin
    Error_Show_Action('File does not exist.', False);
    Exit;
  end;
  spr := Sprite_Data(ind);
  Sprite_Replace(ind, args[1].str, Round(args[2].val),
    False, False, spr.i_xorig, spr.i_yorig);
end;

function F_ActionReplaceSound(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Sound_Exists(ind) then
  begin
    Error_Show_Action('Trying to replace non-existing resource.', False);
    Exit;
  end;
  if not FileExists(args[1].str) then
  begin
    Error_Show_Action('File does not exist.', False);
    Exit;
  end;
  snd := Sound_Data(ind);
  Sound_Replace(ind, args[1].str, snd.s_kind, snd.s_preload);
end;

function F_ActionReplaceBackground(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  back: CBackground;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Background_Exists(ind) then
  begin
    Error_Show_Action('Trying to replace non-existing resource.', False);
    Exit;
  end;
  if not FileExists(args[1].str) then
  begin
    Error_Show_Action('File does not exist.', False);
    Exit;
  end;
  back := Background_Data(ind);
  if back <> nil then
    Background_Replace(ind, args[1].str, False, False);
end;

function F_ActionIfEmpty(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  xx, yy: Real;
begin
  Result.kind := VALUE_REAL;
  xx := args[0].val;
  yy := args[1].val;
  if argument_relative then
  begin
    xx := xx + inst.i_x;
    yy := yy + inst.i_y;
  end;
  if Round(args[2].val) <> 0 then
    Result.val := Ord(Command_IsEmpty(inst, xx, yy))
  else
    Result.val := Ord(Command_IsFree(inst, xx, yy));
end;

function F_ActionIfCollision(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  xx, yy: Real;
begin
  Result.kind := VALUE_REAL;
  xx := args[0].val;
  yy := args[1].val;
  if argument_relative then
  begin
    xx := xx + inst.i_x;
    yy := yy + inst.i_y;
  end;
  if Round(args[2].val) <> 0 then
    Result.val := Ord(not Command_IsEmpty(inst, xx, yy))
  else
    Result.val := Ord(not Command_IsFree(inst, xx, yy));
end;

function F_ActionIf(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result := args[0];
end;

function F_ActionIfNumber(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  cnt, op: Integer;
begin
  Result.kind := VALUE_REAL;
  cnt := Command_InstanceNumber(Round(args[0].val));
  op := Round(args[2].val);
  if op = 1 then
    Result.val := Ord(cnt < args[1].val)
  else if op = 2 then
    Result.val := Ord(cnt > args[1].val)
  else
    Result.val := Ord(cnt = args[1].val);
end;

function F_ActionIfObject(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if argument_relative then
    Result.val := Ord(Command_IsMeeting(inst, Round(args[0].val), args[1].val + inst.i_x, args[2].val + inst.i_y))
  else
    Result.val := Ord(Command_IsMeeting(inst, Round(args[0].val), args[1].val, args[2].val));
end;

function F_ActionIfQuestion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  res: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 1.0;
  res := Message_ShowMessage(String_Replace_Hash(RValueToString(args[0])), 'Yes', '', 'No');
  Result.val := Ord(res = 1);
  IO_Clear;
end;

function F_ActionIfDice(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if args[0].val > 1.0 then
    Result.val := Ord(Random(Int64(Round(args[0].val * 1000.0))) <= 1000)
  else
    Result.val := 1.0;
end;

function F_ActionIfMouse(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  case Round(args[0].val) of
    1: Result.val := Ord(IO_Button_Down(1) or IO_Button_Released(1));
    2: Result.val := Ord(IO_Button_Down(2) or IO_Button_Released(2));
    3: Result.val := Ord(IO_Button_Down(3) or IO_Button_Released(3));
  else
    Result.val := Ord(IO_Button_Current_Get = 0);
  end;
end;

function F_ActionIfAligned(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if ((args[0].val <= 0.0) or (Abs(inst.i_x - Round(inst.i_x / args[0].val) * args[0].val) < 0.001)) and
     ((args[1].val <= 0.0) or (Abs(inst.i_y - Round(inst.i_y / args[1].val) * args[1].val) < 0.001)) then
    Result.val := 1.0;
end;

function F_ActionExecuteScript(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  sargs: array[0..4] of RValue;
  res: RValue;
begin
  sargs[0] := args[1];
  sargs[1] := args[2];
  sargs[2] := args[3];
  sargs[3] := args[4];
  sargs[4] := args[5];
  res.kind := VALUE_REAL;
  res.val := 0;
  res.str := '';
  Script_Perform(Round(args[0].val), inst, other, 5, sargs, res, False);
  if G_Code_Error_Occured then
    Error_Show_Action(Code_Error_String, False);
  Result := res;
end;

function F_ActionInherited(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  par: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Object_Exists(Current_Object) then
  begin
    par := Object_Data(Current_Object).parent;
    if Object_Exists(par) then
      Perform_Event_Object(inst, other, par, Current_Event_Type, Current_Event_Number);
  end;
end;

function F_ActionIfVariable(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  diff: Real;
  op: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if args[0].kind <> args[1].kind then
  begin
    Error_Show_Action('Cannot compare arguments.', False);
    Exit;
  end;
  if args[0].kind = VALUE_STRING then
    diff := CompareStr(args[0].str, args[1].str)
  else
    diff := args[0].val - args[1].val;
  op := Round(args[2].val);
  if op = 1 then
    Result.val := Ord(diff < 0.0)
  else if op = 2 then
    Result.val := Ord(diff > 0.0)
  else
    Result.val := Ord(diff = 0.0);
end;

function F_ActionDrawVariable(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  s: string;
  xx, yy: Real;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if args[0].kind <> VALUE_REAL then
    s := args[0].str
  else if args[0].val = Round(args[0].val) then
    s := IntToStr(Int64(Round(args[0].val)))
  else
    s := FloatToStrF(args[0].val, ffFixed, 10, 2);
  if argument_relative then
  begin
    xx := args[1].val + inst.i_x;
    yy := args[2].val + inst.i_y;
  end
  else
  begin
    xx := args[1].val;
    yy := args[2].val;
  end;
  GR_Text_Draw(xx, yy, s, -1, -1);
end;

function F_ActionSetScore(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
    Score := Score + Round(args[0].val)
  else
    Score := Round(args[0].val);
end;

function F_ActionIfScore(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  op: Integer;
begin
  Result.kind := VALUE_REAL;
  op := Round(args[1].val);
  if op = 1 then
    Result.val := Ord(Score < args[0].val)
  else if op = 2 then
    Result.val := Ord(Score > args[0].val)
  else
    Result.val := Ord(Score = args[0].val);
end;

function F_ActionDrawScore(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  s: string;
  xx, yy: Real;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  s := args[2].str + IntToStr(Score);
  if argument_relative then
  begin
    xx := args[0].val + inst.i_x;
    yy := args[1].val + inst.i_y;
  end
  else
  begin
    xx := args[0].val;
    yy := args[1].val;
  end;
  GR_Text_Draw(xx, yy, s, -1, -1);
end;

function F_ActionHighscoreShow(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  f: TFont;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  HighScore_Background := Round(args[0].val);
  HighScore_Border := (Round(args[1].val) = 1);
  HighScore_Color1 := TColor(Round(args[2].val));
  HighScore_Color2 := TColor(Round(args[3].val));
  f := StringToFont(args[4].str);
  HighScore_FontName := f.Name;
  HighScore_FontSize := f.Size;
  HighScore_FontStyle := f.Style;
  f.Free;
  HighScore_Show(Score);
  IO_Clear;
end;

function F_ActionHighscoreClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  HighScore_Clear;
end;

function F_ActionSetLife(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  oldLives: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  oldLives := Lives;
  if argument_relative then
    Lives := Lives + Round(args[0].val)
  else
    Lives := Round(args[0].val);
  if (oldLives > 0) and (Lives <= 0) then
    Perform_Event_All(7, 6);
end;

function F_ActionIfLife(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  op: Integer;
begin
  Result.kind := VALUE_REAL;
  op := Round(args[1].val);
  if op = 1 then
    Result.val := Ord(Lives < args[0].val)
  else if op = 2 then
    Result.val := Ord(Lives > args[0].val)
  else
    Result.val := Ord(Lives = args[0].val);
end;

function F_ActionDrawLife(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  s: string;
  xx, yy: Real;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  s := args[2].str + IntToStr(Lives);
  if argument_relative then
  begin
    xx := args[0].val + inst.i_x;
    yy := args[1].val + inst.i_y;
  end
  else
  begin
    xx := args[0].val;
    yy := args[1].val;
  end;
  GR_Text_Draw(xx, yy, s, -1, -1);
end;

function F_ActionDrawLifeImages(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  sprIdx, w, i: Integer;
  spr: CSprite;
  xx, yy: Real;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  sprIdx := Round(args[2].val);
  if Sprite_Exists(sprIdx) then
  begin
    w := Sprite_Data(sprIdx).i_w;
    for i := 0 to Lives - 1 do
    begin
      spr := Sprite_Data(sprIdx);
      if argument_relative then
      begin
        xx := args[0].val + inst.i_x + (i * w);
        yy := args[1].val + inst.i_y;
      end
      else
      begin
        xx := (i * w) + args[0].val;
        yy := args[1].val;
      end;
      spr.Draw(0, xx, yy, 1.0, 1.0, 0.0, $FFFFFF, 1.0);
    end;
  end;
end;

function F_ActionSetHealth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  oldHealth: Real;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  oldHealth := Health;
  if argument_relative then
    Health := Health + args[0].val
  else
    Health := args[0].val;
  if (oldHealth > 0.0) and (Health <= 0.0) then
    Perform_Event_All(7, 9);
end;

function F_ActionIfHealth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  op: Integer;
begin
  Result.kind := VALUE_REAL;
  op := Round(args[1].val);
  if op = 1 then
    Result.val := Ord(Health < args[0].val)
  else if op = 2 then
    Result.val := Ord(Health > args[0].val)
  else
    Result.val := Ord(Health = args[0].val);
end;

function F_ActionDrawHealth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  bcol, cmin, cmid, cmax: TColor;
  x1, y1, x2, y2: Real;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  bcol := 0;
  case Round(args[4].val) of
    0: bcol := 0;
    1: bcol := 0;
    2: bcol := 8421504;
    3: bcol := 12632256;
    4: bcol := $FFFFFF;
    5: bcol := 128;
    6: bcol := $8000;
    7: bcol := 32896;
    8: bcol := $800000;
    9: bcol := 8388736;
    10: bcol := 8421376;
    11: bcol := 255;
    12: bcol := 65280;
    13: bcol := $FFFF;
    14: bcol := 16711680;
    15: bcol := 16711935;
    16: bcol := 16776960;
  end;

  cmin := 255;
  cmid := $FFFF;
  cmax := 65280;
  case Round(args[5].val) of
    0: begin cmin := 255; cmid := $FFFF; cmax := 65280; end;
    1: begin cmin := 0; cmid := 8421504; cmax := $FFFFFF; end;
    2: cmin := 0;
    3: cmin := 8421504;
    4: cmin := 12632256;
    5: cmin := $FFFFFF;
    6: cmin := 128;
    7: cmin := $8000;
    8: cmin := 32896;
    9: cmin := $800000;
    10: cmin := 8388736;
    11: cmin := 8421376;
    12: cmin := 255;
    13: cmin := 65280;
    14: cmin := $FFFF;
    15: cmin := 16711680;
    16: cmin := 16711935;
    17: cmin := 16776960;
  end;
  if Round(args[5].val) > 1 then
  begin
    cmid := cmin;
    cmax := cmin;
  end;

  if argument_relative then
  begin
    x1 := args[0].val + inst.i_x;
    y1 := args[1].val + inst.i_y;
    x2 := args[2].val + inst.i_x;
    y2 := args[3].val + inst.i_y;
  end
  else
  begin
    x1 := args[0].val;
    y1 := args[1].val;
    x2 := args[2].val;
    y2 := args[3].val;
  end;

  GR_Draw_Healthbar(x1, y1, x2, y2, Health, bcol, cmin, cmid, cmax, 0, args[4].val >= 0.5, True);
end;

function F_ActionSetCaption(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Score_ShowCaptionSet := True;
  Score_ShowCaption := (Round(args[0].val) = 1);
  Score_Caption := args[1].str;
  Lives_ShowCaption := (Round(args[2].val) = 1);
  Lives_Caption := args[3].str;
  Health_ShowCaption := (Round(args[4].val) = 1);
  Health_Caption := args[5].str;
end;

function F_ActionPartSystCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Part_Syst < 0 then
    Part_Syst := ParticleSystem_Create;
  ParticleSystem_Clear(Part_Syst);
  ParticleSystem_Depth(Part_Syst, Round(args[0].val));
  for i := 0 to 15 do
    Part_Type[i] := -1;
  for i := 0 to 15 do
    Part_Emit[i] := -1;
end;

function F_ActionPartSystDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Part_Syst >= 0 then
    ParticleSystem_Destroy(Part_Syst);
  Part_Syst := -1;
end;

function F_ActionPartSystClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Part_Syst >= 0 then
    ParticleSystem_Particles_Clear(Part_Syst);
end;

function F_ActionPartTypeCreateOld(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  idx, pt: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Part_Syst < 0 then
    Part_Syst := ParticleSystem_Create;
  idx := Round(args[0].val);
  if Part_Type[idx] < 0 then
    Part_Type[idx] := ParticleType_Create;
  pt := Part_Type[idx];
  ParticleType_Shape(pt, Round(args[1].val));
  ParticleType_Size(pt, args[2].val, args[3].val, 0.0, 0.0);
  ParticleType_Color2(pt, TColor(Round(args[4].val)), TColor(Round(args[5].val)));
end;

function F_ActionPartTypeCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  idx, pt: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Part_Syst < 0 then
    Part_Syst := ParticleSystem_Create;
  idx := Round(args[0].val);
  if Part_Type[idx] < 0 then
    Part_Type[idx] := ParticleType_Create;
  pt := Part_Type[idx];
  ParticleType_Shape(pt, Round(args[1].val));
  ParticleType_Sprite(pt, Round(args[2].val), True, False, False);
  ParticleType_Size(pt, args[3].val, args[4].val, args[5].val, 0.0);
end;

function F_ActionPartTypeColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  idx, pt: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Part_Syst < 0 then
    Part_Syst := ParticleSystem_Create;
  idx := Round(args[0].val);
  if Part_Type[idx] < 0 then
    Part_Type[idx] := ParticleType_Create;
  pt := Part_Type[idx];
  if Round(args[1].val) <> 0 then
    ParticleType_Color2(pt, TColor(Round(args[2].val)), TColor(Round(args[3].val)))
  else
    ParticleType_Color_Mix(pt, TColor(Round(args[2].val)), TColor(Round(args[3].val)));
  ParticleType_Alpha2(pt, args[4].val, args[5].val);
end;

function F_ActionPartTypeLife(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  idx: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Part_Syst < 0 then
    Part_Syst := ParticleSystem_Create;
  idx := Round(args[0].val);
  if Part_Type[idx] < 0 then
    Part_Type[idx] := ParticleType_Create;
  ParticleType_Life(Part_Type[idx], Round(args[1].val), Round(args[2].val));
end;

function F_ActionPartTypeSpeed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  idx, pt: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Part_Syst < 0 then
    Part_Syst := ParticleSystem_Create;
  idx := Round(args[0].val);
  if Part_Type[idx] < 0 then
    Part_Type[idx] := ParticleType_Create;
  pt := Part_Type[idx];
  ParticleType_Speed(pt, args[1].val, args[2].val, -args[5].val, 0.0);
  ParticleType_Direction(pt, args[3].val, args[4].val, 0.0, 0.0);
end;

function F_ActionPartTypeGravity(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  idx: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Part_Syst < 0 then
    Part_Syst := ParticleSystem_Create;
  idx := Round(args[0].val);
  if Part_Type[idx] < 0 then
    Part_Type[idx] := ParticleType_Create;
  ParticleType_Gravity(Part_Type[idx], args[1].val, args[2].val);
end;

function F_ActionPartTypeSecondary(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  idx, pt: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Part_Syst < 0 then
    Part_Syst := ParticleSystem_Create;
  idx := Round(args[0].val);
  if Part_Type[idx] < 0 then
    Part_Type[idx] := ParticleType_Create;
  pt := Part_Type[idx];
  ParticleType_Step(pt, Round(args[2].val), Part_Type[Round(args[1].val)]);
  ParticleType_Death(pt, Round(args[4].val), Part_Type[Round(args[3].val)]);
end;

function F_ActionPartEmitCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  idx: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Part_Syst < 0 then
    Part_Syst := ParticleSystem_Create;
  idx := Round(args[0].val);
  if Part_Emit[idx] < 0 then
    Part_Emit[idx] := ParticleSystem_Emitter_Create(Part_Syst);
  ParticleSystem_Emitter_Region(Part_Syst, Part_Emit[idx],
    args[2].val, args[3].val, args[4].val, args[5].val, Round(args[1].val), 0);
end;

function F_ActionPartEmitDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  idx: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Part_Syst < 0 then
    Part_Syst := ParticleSystem_Create;
  idx := Round(args[0].val);
  if Part_Emit[idx] >= 0 then
    ParticleSystem_Emitter_Destroy(Part_Syst, Part_Emit[idx]);
end;

function F_ActionPartEmitBurst(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  idx: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Part_Syst < 0 then
    Part_Syst := ParticleSystem_Create;
  idx := Round(args[0].val);
  if Part_Emit[idx] >= 0 then
    ParticleSystem_Emitter_Burst(Part_Syst, Part_Emit[idx], Part_Type[Round(args[1].val)], Round(args[2].val))
  else
    Error_Show_Action('The particle emitter must first be created.', False);
end;

function F_ActionPartEmitStream(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  idx: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Part_Syst < 0 then
    Part_Syst := ParticleSystem_Create;
  idx := Round(args[0].val);
  if Part_Emit[idx] >= 0 then
    ParticleSystem_Emitter_Stream(Part_Syst, Part_Emit[idx], Part_Type[Round(args[1].val)], Round(args[2].val))
  else
    Error_Show_Action('The particle emitter must first be created.', False);
end;

function F_ActionCDPlay(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  CD_Play(Round(args[0].val), Round(args[1].val));
end;

function F_ActionCDStop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  CD_Stop;
end;

function F_ActionCDPause(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  CD_Pause;
end;

function F_ActionCDResume(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  CD_Resume;
end;

function F_ActionCDPresent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(CD_Present);
end;

function F_ActionCDPlaying(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(CD_Playing);
end;

function F_ActionSetCursor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Cursor_Sprite := Round(args[0].val);
  Option_ShowCursor := args[1].val >= 0.5;
  if args[1].val < 0.5 then
    GR_Window_Set_Cursor(-1)
  else
    GR_Window_Set_Cursor(0);
end;

function F_ActionWebpage(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Secure_Mode then
    Error_Show_Action('In secure mode you cannot open webpages.', False)
  else
  begin
    if not File_ShellExecute(args[0].str, '', GetCurrentDir, False) then
      Error_Show_Action('Failed to open the webpage.', False);
  end;
end;

function F_ActionDrawSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  sprIdx: Integer;
  subimg: Real;
  spr: CSprite;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  sprIdx := Round(args[0].val);
  if not Sprite_Exists(sprIdx) then
  begin
    Error_Show_Action('Trying to draw a non-existing sprite.', False);
    Exit;
  end;
  subimg := args[3].val;
  if subimg < 0.0 then
    subimg := inst.i_imageindex;
  spr := Sprite_Data(sprIdx);
  if argument_relative then
    spr.Draw(Math.Floor(subimg), args[1].val + inst.i_x, args[2].val + inst.i_y, 1.0, 1.0, 0.0, $FFFFFF, 1.0)
  else
    spr.Draw(Math.Floor(subimg), args[1].val, args[2].val, 1.0, 1.0, 0.0, $FFFFFF, 1.0);
end;

function F_ActionDrawBackground(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  backIdx: Integer;
  tiled: Boolean;
  back: CBackground;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  backIdx := Round(args[0].val);
  if not Background_Exists(backIdx) then
  begin
    Error_Show_Action('Trying to draw a non-existing background.', False);
    Exit;
  end;
  tiled := args[3].val >= 0.5;
  back := Background_Data(backIdx);
  if argument_relative then
    back.DrawTiled(args[1].val + inst.i_x, args[2].val + inst.i_y, 1.0, 1.0,
      tiled, tiled, 0.0, 0.0, Run_Room.r_width, Run_Room.r_height, $FFFFFF, 1.0)
  else
    back.DrawTiled(args[1].val, args[2].val, 1.0, 1.0,
      tiled, tiled, 0.0, 0.0, Run_Room.r_width, Run_Room.r_height, $FFFFFF, 1.0);
end;

function F_ActionDrawText(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
    GR_Text_Draw(args[1].val + inst.i_x, args[2].val + inst.i_y, args[0].str, -1, -1)
  else
    GR_Text_Draw(args[1].val, args[2].val, args[0].str, -1, -1);
end;

function F_ActionDrawTextTransformed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  xx, yy: Real;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
  begin
    xx := args[1].val + inst.i_x;
    yy := args[2].val + inst.i_y;
  end
  else
  begin
    xx := args[1].val;
    yy := args[2].val;
  end;
  GR_Text_Draw_Transformed(xx, yy, args[0].str, -1, -1, args[3].val, args[4].val, args[5].val);
end;

function F_ActionDrawRectangle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
    GR_Draw_Rectangle(args[0].val + inst.i_x, args[1].val + inst.i_y,
      args[2].val + inst.i_x, args[3].val + inst.i_y, args[4].val >= 0.5)
  else
    GR_Draw_Rectangle(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val >= 0.5);
end;

function F_ActionDrawGradientHor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  c1, c2: TColor;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  c1 := TColor(Round(args[4].val));
  c2 := TColor(Round(args[5].val));
  if argument_relative then
    GR_Draw_Rectangle_Ext(args[0].val + inst.i_x, args[1].val + inst.i_y,
      args[2].val + inst.i_x, args[3].val + inst.i_y, c1, c2, c2, c1, False)
  else
    GR_Draw_Rectangle_Ext(args[0].val, args[1].val, args[2].val, args[3].val, c1, c2, c2, c1, False);
end;

function F_ActionDrawGradientVert(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  c1, c2: TColor;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  c1 := TColor(Round(args[4].val));
  c2 := TColor(Round(args[5].val));
  if argument_relative then
    GR_Draw_Rectangle_Ext(args[0].val + inst.i_x, args[1].val + inst.i_y,
      args[2].val + inst.i_x, args[3].val + inst.i_y, c1, c1, c2, c2, False)
  else
    GR_Draw_Rectangle_Ext(args[0].val, args[1].val, args[2].val, args[3].val, c1, c1, c2, c2, False);
end;

function F_ActionDrawEllipse(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
    GR_Draw_Ellipse(args[0].val + inst.i_x, args[1].val + inst.i_y,
      args[2].val + inst.i_x, args[3].val + inst.i_y, args[4].val >= 0.5)
  else
    GR_Draw_Ellipse(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val >= 0.5);
end;

function F_ActionDrawEllipseGradient(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
    GR_Draw_Ellipse_Ext(args[0].val + inst.i_x, args[1].val + inst.i_y,
      args[2].val + inst.i_x, args[3].val + inst.i_y,
      TColor(Round(args[4].val)), TColor(Round(args[5].val)), False)
  else
    GR_Draw_Ellipse_Ext(args[0].val, args[1].val, args[2].val, args[3].val,
      TColor(Round(args[4].val)), TColor(Round(args[5].val)), False);
end;

function F_ActionDrawLine(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
    GR_Draw_Line(args[0].val + inst.i_x, args[1].val + inst.i_y,
      args[2].val + inst.i_x, args[3].val + inst.i_y)
  else
    GR_Draw_Line(args[0].val, args[1].val, args[2].val, args[3].val);
end;

function F_ActionDrawArrow(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  x1, y1, x2, y2: Real;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
  begin
    x1 := args[0].val + inst.i_x;
    y1 := args[1].val + inst.i_y;
    x2 := args[2].val + inst.i_x;
    y2 := args[3].val + inst.i_y;
  end
  else
  begin
    x1 := args[0].val;
    y1 := args[1].val;
    x2 := args[2].val;
    y2 := args[3].val;
  end;
  GR_Draw_Arrow(x1, y1, x2, y2, args[4].val);
end;

function F_ActionColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Set_Color(TColor(Round(args[0].val)));
end;

function F_ActionFont(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Text_Set_Font(Round(args[0].val));
  GR_Text_Set_HAlign(Round(args[1].val));
end;

function F_ActionFullscreen(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  mode: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  mode := Round(args[0].val);
  if mode = 1 then
    GR_Window_Set_FullScreen(False)
  else if mode = 2 then
    GR_Window_Set_FullScreen(True)
  else
    GR_Window_Set_FullScreen(not GR_Window_Get_FullScreen);
end;

function F_ActionSnapshot(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Command_Screenshot(args[0].str);
end;

function F_ActionEffect(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  xx, yy: Real;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if argument_relative then
  begin
    xx := args[1].val + inst.i_x;
    yy := args[2].val + inst.i_y;
  end
  else
  begin
    xx := args[1].val;
    yy := args[2].val;
  end;
  Effect_Create(args[5].val < 0.5, Round(args[0].val), xx, yy, Round(args[3].val), TColor(Round(args[4].val)));
end;

procedure InitActionFunctions;
begin
  Function_Add('action_path_old', F_ActionUnknown, 3, False);
  Function_Add('action_set_sprite', F_ActionSetSprite, 2, False);
  Function_Add('action_draw_font', F_ActionUnknown, 1, False);
  Function_Add('action_draw_font_old', F_ActionUnknown, 6, False);
  Function_Add('action_fill_color', F_ActionUnknown, 1, False);
  Function_Add('action_line_color', F_ActionUnknown, 1, False);
  Function_Add('action_highscore', F_ActionUnknown, 0, False);

  Function_Add('action_move', F_ActionMove, 2, False);
  Function_Add('action_set_motion', F_ActionSetMotion, 2, False);
  Function_Add('action_set_hspeed', F_ActionSetHSpeed, 1, False);
  Function_Add('action_set_vspeed', F_ActionSetVSpeed, 1, False);
  Function_Add('action_set_gravity', F_ActionSetGravity, 2, False);
  Function_Add('action_set_friction', F_ActionSetFriction, 1, False);
  Function_Add('action_move_point', F_ActionMovePoint, 3, False);
  Function_Add('action_move_to', F_ActionMoveTo, 2, False);
  Function_Add('action_move_start', F_ActionMoveStart, 0, False);
  Function_Add('action_move_random', F_ActionMoveRandom, 2, False);
  Function_Add('action_snap', F_ActionSnap, 2, False);
  Function_Add('action_wrap', F_ActionWrap, 1, False);
  Function_Add('action_reverse_xdir', F_ActionReverseXDir, 0, False);
  Function_Add('action_reverse_ydir', F_ActionReverseYDir, 0, False);
  Function_Add('action_move_contact', F_ActionMoveContact, 3, False);
  Function_Add('action_bounce', F_ActionBounce, 2, False);
  Function_Add('action_path', F_ActionPath, 4, False);
  Function_Add('action_path_end', F_ActionPathEnd, 0, False);
  Function_Add('action_path_position', F_ActionPathPosition, 1, False);
  Function_Add('action_path_speed', F_ActionPathSpeed, 1, False);
  Function_Add('action_linear_step', F_ActionLinearStep, 4, False);
  Function_Add('action_potential_step', F_ActionPotentialStep, 4, False);

  Function_Add('action_kill_object', F_ActionKillObject, 0, False);
  Function_Add('action_create_object', F_ActionCreateObject, 3, False);
  Function_Add('action_create_object_motion', F_ActionCreateObjectMotion, 5, False);
  Function_Add('action_create_object_random', F_ActionCreateObjectRandom, 6, False);
  Function_Add('action_change_object', F_ActionChangeObject, 2, False);
  Function_Add('action_kill_position', F_ActionKillPosition, 2, False);
  Function_Add('action_sprite_set', F_ActionSpriteSet, 3, False);
  Function_Add('action_sprite_transform', F_ActionSpriteTransform, 4, True);
  Function_Add('action_sprite_color', F_ActionSpriteColor, 2, True);

  Function_Add('action_sound', F_ActionSound, 2, False);
  Function_Add('action_end_sound', F_ActionEndSound, 1, False);
  Function_Add('action_if_sound', F_ActionIfSound, 1, False);

  Function_Add('action_another_room', F_ActionAnotherRoom, 2, False);
  Function_Add('action_current_room', F_ActionCurrentRoom, 1, False);
  Function_Add('action_previous_room', F_ActionPreviousRoom, 1, False);
  Function_Add('action_next_room', F_ActionNextRoom, 1, False);
  Function_Add('action_if_previous_room', F_ActionIfPreviousRoom, 0, False);
  Function_Add('action_if_next_room', F_ActionIfNextRoom, 0, False);

  Function_Add('action_set_alarm', F_ActionSetAlarm, 2, False);
  Function_Add('action_sleep', F_ActionSleep, 2, False);
  Function_Add('action_set_timeline', F_ActionSetTimeLine, 2, False);
  Function_Add('action_timeline_set', F_ActionTimeLineSet, 4, False);
  Function_Add('action_timeline_start', F_ActionTimeLineStart, 0, False);
  Function_Add('action_timeline_pause', F_ActionTimeLinePause, 0, False);
  Function_Add('action_timeline_stop', F_ActionTimeLineStop, 0, False);
  Function_Add('action_set_timeline_position', F_ActionSetTimeLinePosition, 1, False);
  Function_Add('action_set_timeline_speed', F_ActionSetTimeLineSpeed, 1, False);
  Function_Add('action_message', F_ActionMessage, 1, False);
  Function_Add('action_show_info', F_ActionShowInfo, 0, False);
  Function_Add('action_show_video', F_ActionShowVideo, 3, True);
  Function_Add('action_splash_video', F_ActionSplashVideo, 2, True);
  Function_Add('action_splash_text', F_ActionSplashText, 1, True);
  Function_Add('action_splash_image', F_ActionSplashImage, 1, True);
  Function_Add('action_splash_web', F_ActionSplashWeb, 2, True);
  Function_Add('action_splash_settings', F_ActionSplashSettings, 5, True);
  Function_Add('action_end_game', F_ActionEndGame, 0, False);
  Function_Add('action_restart_game', F_ActionRestartGame, 0, False);
  Function_Add('action_save_game', F_ActionSaveGame, 1, False);
  Function_Add('action_load_game', F_ActionLoadGame, 1, False);

  Function_Add('action_replace_sprite', F_ActionReplaceSprite, 3, True);
  Function_Add('action_replace_sound', F_ActionReplaceSound, 2, True);
  Function_Add('action_replace_background', F_ActionReplaceBackground, 2, True);

  Function_Add('action_if_empty', F_ActionIfEmpty, 3, False);
  Function_Add('action_if_collision', F_ActionIfCollision, 3, False);
  Function_Add('action_if', F_ActionIf, 1, False);
  Function_Add('action_if_number', F_ActionIfNumber, 3, False);
  Function_Add('action_if_object', F_ActionIfObject, 3, False);
  Function_Add('action_if_question', F_ActionIfQuestion, 1, False);
  Function_Add('action_if_dice', F_ActionIfDice, 1, False);
  Function_Add('action_if_mouse', F_ActionIfMouse, 1, False);
  Function_Add('action_if_aligned', F_ActionIfAligned, 2, False);

  Function_Add('action_execute_script', F_ActionExecuteScript, 6, False);
  Function_Add('action_inherited', F_ActionInherited, 0, False);
  Function_Add('action_if_variable', F_ActionIfVariable, 3, False);
  Function_Add('action_draw_variable', F_ActionDrawVariable, 3, False);

  Function_Add('action_set_score', F_ActionSetScore, 1, False);
  Function_Add('action_if_score', F_ActionIfScore, 2, False);
  Function_Add('action_draw_score', F_ActionDrawScore, 3, False);
  Function_Add('action_highscore_show', F_ActionHighscoreShow, 5, False);
  Function_Add('action_highscore_clear', F_ActionHighscoreClear, 0, False);
  Function_Add('action_set_life', F_ActionSetLife, 1, False);
  Function_Add('action_if_life', F_ActionIfLife, 2, False);
  Function_Add('action_draw_life', F_ActionDrawLife, 3, False);
  Function_Add('action_draw_life_images', F_ActionDrawLifeImages, 3, False);
  Function_Add('action_set_health', F_ActionSetHealth, 1, False);
  Function_Add('action_if_health', F_ActionIfHealth, 2, False);
  Function_Add('action_draw_health', F_ActionDrawHealth, 6, False);
  Function_Add('action_set_caption', F_ActionSetCaption, 6, False);

  Function_Add('action_partsyst_create', F_ActionPartSystCreate, 1, True);
  Function_Add('action_partsyst_destroy', F_ActionPartSystDestroy, 0, True);
  Function_Add('action_partsyst_clear', F_ActionPartSystClear, 0, True);
  Function_Add('action_parttype_create_old', F_ActionPartTypeCreateOld, 6, True);
  Function_Add('action_parttype_create', F_ActionPartTypeCreate, 6, True);
  Function_Add('action_parttype_color', F_ActionPartTypeColor, 6, True);
  Function_Add('action_parttype_life', F_ActionPartTypeLife, 3, True);
  Function_Add('action_parttype_speed', F_ActionPartTypeSpeed, 6, True);
  Function_Add('action_parttype_gravity', F_ActionPartTypeGravity, 3, True);
  Function_Add('action_parttype_secondary', F_ActionPartTypeSecondary, 5, True);
  Function_Add('action_partemit_create', F_ActionPartEmitCreate, 6, True);
  Function_Add('action_partemit_destroy', F_ActionPartEmitDestroy, 1, True);
  Function_Add('action_partemit_burst', F_ActionPartEmitBurst, 3, True);
  Function_Add('action_partemit_stream', F_ActionPartEmitStream, 3, True);

  Function_Add('action_cd_play', F_ActionCDPlay, 2, True);
  Function_Add('action_cd_stop', F_ActionCDStop, 0, True);
  Function_Add('action_cd_pause', F_ActionCDPause, 0, True);
  Function_Add('action_cd_resume', F_ActionCDResume, 0, True);
  Function_Add('action_cd_present', F_ActionCDPresent, 0, True);
  Function_Add('action_cd_playing', F_ActionCDPlaying, 0, True);
  Function_Add('action_set_cursor', F_ActionSetCursor, 2, True);
  Function_Add('action_webpage', F_ActionWebpage, 1, True);

  Function_Add('action_draw_sprite', F_ActionDrawSprite, 4, False);
  Function_Add('action_draw_background', F_ActionDrawBackground, 4, False);
  Function_Add('action_draw_text', F_ActionDrawText, 3, False);
  Function_Add('action_draw_text_transformed', F_ActionDrawTextTransformed, 6, True);
  Function_Add('action_draw_rectangle', F_ActionDrawRectangle, 5, False);
  Function_Add('action_draw_gradient_hor', F_ActionDrawGradientHor, 6, True);
  Function_Add('action_draw_gradient_vert', F_ActionDrawGradientVert, 6, True);
  Function_Add('action_draw_ellipse', F_ActionDrawEllipse, 5, False);
  Function_Add('action_draw_ellipse_gradient', F_ActionDrawEllipseGradient, 6, True);
  Function_Add('action_draw_line', F_ActionDrawLine, 4, False);
  Function_Add('action_draw_arrow', F_ActionDrawArrow, 5, False);
  Function_Add('action_color', F_ActionColor, 1, False);
  Function_Add('action_font', F_ActionFont, 2, False);
  Function_Add('action_fullscreen', F_ActionFullscreen, 1, False);
  Function_Add('action_snapshot', F_ActionSnapshot, 1, True);
  Function_Add('action_effect', F_ActionEffect, 6, True);
end;

initialization
  InitActionFunctions;

end.
