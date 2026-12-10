unit Variable_BuiltIn;

{$mode delphi}

interface

uses
  SysUtils, Code_Main, Instance_Class;

var
  Var_Argument0: Integer = 0;
  Var_Argument15: Integer = 0;
  Var_ArgumentArray: Integer = -1;
  OS_Type: Integer = {$IFDEF WINDOWS}0{$ELSE}{$IFDEF DARWIN}2{$ELSE}6{$ENDIF}{$ENDIF};
  OS_Device: Integer = 0;

{ Global built-in variable getters }
function GV_ArgumentRelative(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ArgumentCount(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument0(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument1(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument2(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument3(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument4(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument5(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument6(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument7(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument8(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument9(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument10(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument11(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument12(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument13(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument14(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Argument15(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Room(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_RoomFirst(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_RoomLast(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_TransitionKind(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_TransitionSteps(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Score(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Lives(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Health(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_GameId(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ProgramDirectory(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_WorkingDirectory(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_TempDirectory(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_InstanceCount(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_InstanceId(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_RoomWidth(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_RoomHeight(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_RoomCaption(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_RoomSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_RoomPersistent(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundColor(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundShowColor(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundVisible(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundForeground(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundIndex(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundX(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundY(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundWidth(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundHeight(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundHTiled(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundVTiled(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundXScale(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundYScale(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundHSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundVSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundBlend(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BackgroundAlpha(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewEnabled(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewCurrent(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewVisible(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewXView(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewYView(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewWView(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewHView(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewXPort(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewYPort(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewWPort(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewHPort(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewAngle(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewHBorder(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewVBorder(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewHSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewVSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ViewObject(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_MouseX(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_MouseY(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_MouseButton(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_MouseLastButton(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_KeyboardKey(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_KeyboardLastKey(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_KeyboardLastChar(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_KeyboardString(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ShowScore(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ShowLives(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ShowHealth(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_CaptionScore(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_CaptionLives(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_CaptionHealth(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_CursorSprite(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_FPS(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_CurrentTime(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_CurrentYear(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_CurrentMonth(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_CurrentDay(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_CurrentWeekday(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_CurrentHour(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_CurrentMinute(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_CurrentSecond(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_EventType(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_EventNumber(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_EventObject(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_EventAction(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_SecureMode(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_DebugMode(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ErrorOccurred(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ErrorLast(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_GameMakerRegistered(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_GameMakerVersion(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_OSType(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_OSDevice(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_OSBrowser(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_OSVersion(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BrowserWidth(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BrowserHeight(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_DisplayAA(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_AsyncLoad(inst: CInstance; ind: Integer; var val: RValue): Boolean;

{ Global built-in variable setters }
function SV_Argument(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Argument0(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Argument1(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Argument2(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Argument3(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Argument4(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Argument5(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Argument6(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Argument7(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Argument8(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Argument9(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Argument10(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Argument11(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Argument12(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Argument13(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Argument14(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Argument15(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Room(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_TransitionKind(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_TransitionSteps(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Score(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Lives(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Health(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_RoomCaption(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_RoomSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_RoomPersistent(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_BackgroundColor(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_BackgroundShowColor(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_BackgroundVisible(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_BackgroundForeground(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_BackgroundIndex(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_BackgroundX(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_BackgroundY(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_BackgroundHTiled(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_BackgroundVTiled(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_BackgroundXScale(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_BackgroundYScale(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_BackgroundHSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_BackgroundVSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_BackgroundBlend(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_BackgroundAlpha(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ViewEnabled(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ViewVisible(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ViewXView(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ViewYView(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ViewWView(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ViewHView(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ViewXPort(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ViewYPort(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ViewWPort(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ViewHPort(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ViewAngle(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ViewHBorder(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ViewVBorder(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ViewHSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ViewVSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ViewObject(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_MouseLastButton(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_MouseButton(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_KeyboardLastKey(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_KeyboardKey(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_KeyboardLastChar(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_KeyboardString(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ShowScore(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ShowLives(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ShowHealth(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_CaptionScore(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_CaptionLives(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_CaptionHealth(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_CursorSprite(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ErrorOccurred(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ErrorLast(inst: CInstance; ind: Integer; val: RValue): Boolean;

{ Local (instance) built-in variable getters }
function GV_X(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Y(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_XPrevious(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_YPrevious(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_XStart(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_YStart(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_HSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_VSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Direction(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Speed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Friction(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Gravity(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_GravityDir(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Id(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Alarm(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Solid(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Visible(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Persistent(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ObjectIndex(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_Depth(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BBL(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BBR(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BBB(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_BBT(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_SpriteIndex(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ImageIndex(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ImageSingle(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ImageNumber(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_SpriteWidth(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_SpriteHeight(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_SpriteXOffset(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_SpriteYOffset(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ImageXScale(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ImageYScale(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ImageAngle(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ImageAlpha(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ImageBlend(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_ImageSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_MaskIndex(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_PathIndex(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_PathPosition(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_PathPositionPrevious(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_PathSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_PathScale(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_PathOrientation(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_PathEndAction(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_TimeLineIndex(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_TimeLinePosition(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_TimeLineSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_TimeLineRunning(inst: CInstance; ind: Integer; var val: RValue): Boolean;
function GV_TimeLineLoop(inst: CInstance; ind: Integer; var val: RValue): Boolean;

{ Local (instance) built-in variable setters }
function SV_X(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Y(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_XPrevious(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_YPrevious(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_XStart(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_YStart(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_HSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_VSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Direction(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Speed(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Friction(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Gravity(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_GravityDir(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Alarm(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Solid(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Visible(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Persistent(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_Depth(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_SpriteIndex(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ImageIndex(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ImageSingle(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ImageXScale(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ImageYScale(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ImageAngle(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ImageAlpha(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ImageBlend(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_ImageSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_MaskIndex(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_PathPosition(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_PathPositionPrevious(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_PathSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_PathScale(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_PathOrientation(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_PathEndAction(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_TimeLineIndex(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_TimeLinePosition(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_TimeLineSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_TimeLineRunning(inst: CInstance; ind: Integer; val: RValue): Boolean;
function SV_TimeLineLoop(inst: CInstance; ind: Integer; val: RValue): Boolean;

procedure InitGlobalVariables;
procedure InitLocalVariables;
procedure Variable_BuiltIn_Init;

implementation

uses
  Windows, Forms,
  Room_Class, Room_Main, Run_Global, Run_Command, IO_Main, Event_Main, Option_Main,
  Graphics_Window, Graphics_Direct3D, Graphics_Transition, Sprite_Class, Sprite_Main,
  Background_Class, Background_Main, Support_File, Code_Error, Variable_Main;

{ ========================================================================= }
{ Global Built-In Variable Getters                                          }
{ ========================================================================= }

function GV_ArgumentRelative(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Ord(argument_relative);
  Result := True;
end;

function GV_Argument(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  Result := True;
  if (ind < 0) or (ind > 15) then
    ind := 0;
  if Option_ArgumentErrors and (ind >= argument_count) then
  begin
    Error_Show('Trying to access argument[' + IntToStr(ind) + '], but only ' +
      IntToStr(argument_count) + ' arguments have been supplied.', False);
    Result := False;
  end;
  val := argument[ind];
end;

function GV_ArgumentCount(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := argument_count;
  Result := True;
end;

function GV_Argument0(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val := argument[0];
  Result := True;
end;

function GV_Argument1(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val := argument[1];
  Result := True;
end;

function GV_Argument2(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val := argument[2];
  Result := True;
end;

function GV_Argument3(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val := argument[3];
  Result := True;
end;

function GV_Argument4(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val := argument[4];
  Result := True;
end;

function GV_Argument5(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val := argument[5];
  Result := True;
end;

function GV_Argument6(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val := argument[6];
  Result := True;
end;

function GV_Argument7(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val := argument[7];
  Result := True;
end;

function GV_Argument8(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val := argument[8];
  Result := True;
end;

function GV_Argument9(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val := argument[9];
  Result := True;
end;

function GV_Argument10(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val := argument[10];
  Result := True;
end;

function GV_Argument11(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val := argument[11];
  Result := True;
end;

function GV_Argument12(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val := argument[12];
  Result := True;
end;

function GV_Argument13(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val := argument[13];
  Result := True;
end;

function GV_Argument14(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val := argument[14];
  Result := True;
end;

function GV_Argument15(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val := argument[15];
  Result := True;
end;

function GV_Room(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Current_Room;
  Result := True;
end;

function GV_RoomFirst(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Room_First;
  Result := True;
end;

function GV_RoomLast(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Room_Last;
  Result := True;
end;

function GV_TransitionKind(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Transition_Kind;
  Result := True;
end;

function GV_TransitionSteps(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := GR_Transition_GetSteps;
  Result := True;
end;

function GV_Score(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Score;
  Result := True;
end;

function GV_Lives(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Lives;
  Result := True;
end;

function GV_Health(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Health;
  Result := True;
end;

function GV_GameId(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Game_Id;
  Result := True;
end;

function GV_ProgramDirectory(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_STRING;
  val.str := ExtractFilePath(Application.ExeName);
  if (Length(val.str) > 0) and ((val.str[Length(val.str)] = '\') or (val.str[Length(val.str)] = '/')) then
    val.str := Copy(val.str, 1, Length(val.str) - 1);
  Result := True;
end;

function GV_WorkingDirectory(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_STRING;
  val.str := GetCurrentDir;
  Result := True;
end;

function GV_TempDirectory(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_STRING;
  val.str := File_TempDir;
  Result := True;
end;

function GV_InstanceCount(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Run_Room.r_inumb;
  Result := True;
end;

function GV_InstanceId(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := -4.0;
  if (ind >= 0) and (ind < Run_Room.r_inumb) then
    val.val := Run_Room.GetInstance(ind).i_id;
  Result := True;
end;

function GV_RoomWidth(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Run_Room.r_width;
  Result := True;
end;

function GV_RoomHeight(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Run_Room.r_height;
  Result := True;
end;

function GV_RoomCaption(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_STRING;
  val.str := Run_Room.r_caption;
  Result := True;
end;

function GV_RoomSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Run_Room.r_speed;
  Result := True;
end;

function GV_RoomPersistent(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Ord(Run_Room.r_persistent);
  Result := True;
end;

function GV_BackgroundColor(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Run_Room.r_color;
  Result := True;
end;

function GV_BackgroundShowColor(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Ord(Run_Room.r_showcolor);
  Result := True;
end;

function GV_BackgroundVisible(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Ord(Run_Room.GetBackground(ind).visible);
  Result := True;
end;

function GV_BackgroundForeground(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Ord(Run_Room.GetBackground(ind).foreground);
  Result := True;
end;

function GV_BackgroundIndex(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetBackground(ind).index;
  Result := True;
end;

function GV_BackgroundX(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetBackground(ind).x;
  Result := True;
end;

function GV_BackgroundY(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetBackground(ind).y;
  Result := True;
end;

function GV_BackgroundWidth(inst: CInstance; ind: Integer; var val: RValue): Boolean;
var
  bg: Integer;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := 0.0;
  bg := Run_Room.GetBackground(ind).index;
  if Background_Exists(bg) then
    val.val := Background_Data(bg).i_w;
  Result := True;
end;

function GV_BackgroundHeight(inst: CInstance; ind: Integer; var val: RValue): Boolean;
var
  bg: Integer;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := 0.0;
  bg := Run_Room.GetBackground(ind).index;
  if Background_Exists(bg) then
    val.val := Background_Data(bg).i_h;
  Result := True;
end;

function GV_BackgroundHTiled(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Ord(Run_Room.GetBackground(ind).htiled);
  Result := True;
end;

function GV_BackgroundVTiled(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Ord(Run_Room.GetBackground(ind).vtiled);
  Result := True;
end;

function GV_BackgroundXScale(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetBackground(ind).xscale;
  Result := True;
end;

function GV_BackgroundYScale(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetBackground(ind).yscale;
  Result := True;
end;

function GV_BackgroundHSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetBackground(ind).hspeed;
  Result := True;
end;

function GV_BackgroundVSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetBackground(ind).vspeed;
  Result := True;
end;

function GV_BackgroundBlend(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetBackground(ind).blend;
  Result := True;
end;

function GV_BackgroundAlpha(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetBackground(ind).alpha;
  Result := True;
end;

function GV_ViewEnabled(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Ord(Run_Room.r_enableviews);
  Result := True;
end;

function GV_ViewCurrent(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Current_View;
  Result := True;
end;

function GV_ViewVisible(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Ord(Run_Room.GetView(ind).visible);
  Result := True;
end;

function GV_ViewXView(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetView(ind).xview;
  Result := True;
end;

function GV_ViewYView(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetView(ind).yview;
  Result := True;
end;

function GV_ViewWView(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetView(ind).wview;
  Result := True;
end;

function GV_ViewHView(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetView(ind).hview;
  Result := True;
end;

function GV_ViewXPort(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetView(ind).xport;
  Result := True;
end;

function GV_ViewYPort(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetView(ind).yport;
  Result := True;
end;

function GV_ViewWPort(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetView(ind).wport;
  Result := True;
end;

function GV_ViewHPort(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetView(ind).hport;
  Result := True;
end;

function GV_ViewAngle(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetView(ind).angle;
  Result := True;
end;

function GV_ViewHBorder(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetView(ind).hborder;
  Result := True;
end;

function GV_ViewVBorder(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetView(ind).vborder;
  Result := True;
end;

function GV_ViewHSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetView(ind).hspeed;
  Result := True;
end;

function GV_ViewVSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetView(ind).vspeed;
  Result := True;
end;

function GV_ViewObject(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := Run_Room.GetView(ind).index;
  Result := True;
end;

function GV_MouseX(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := GR_Window_Views_Mouse_Get_X;
  Result := True;
end;

function GV_MouseY(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := GR_Window_Views_Mouse_Get_Y;
  Result := True;
end;

function GV_MouseButton(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := IO_Button_Current_Get;
  Result := True;
end;

function GV_MouseLastButton(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := IO_Button_Last_Get;
  Result := True;
end;

function GV_KeyboardKey(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := IO_Key_Current_Get;
  Result := True;
end;

function GV_KeyboardLastKey(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := IO_Key_Last_Get;
  Result := True;
end;

function GV_KeyboardLastChar(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_STRING;
  val.str := IO_Char_Last_Get;
  Result := True;
end;

function GV_KeyboardString(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_STRING;
  val.str := IO_String_Get;
  Result := True;
end;

function GV_ShowScore(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Ord(Score_ShowCaption);
  Result := True;
end;

function GV_ShowLives(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Ord(Lives_ShowCaption);
  Result := True;
end;

function GV_ShowHealth(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Ord(Health_ShowCaption);
  Result := True;
end;

function GV_CaptionScore(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_STRING;
  val.str := Score_Caption;
  Result := True;
end;

function GV_CaptionLives(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_STRING;
  val.str := Lives_Caption;
  Result := True;
end;

function GV_CaptionHealth(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_STRING;
  val.str := Health_Caption;
  Result := True;
end;

function GV_CursorSprite(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Cursor_Sprite;
  Result := True;
end;

function GV_FPS(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := FPS;
  Result := True;
end;

function GV_CurrentTime(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := GetTickCount;
  Result := True;
end;

function GV_CurrentYear(inst: CInstance; ind: Integer; var val: RValue): Boolean;
var
  y, m, d: Word;
begin
  DecodeDate(Date + 0.01, y, m, d);
  val.kind := VALUE_REAL;
  val.val := y;
  Result := True;
end;

function GV_CurrentMonth(inst: CInstance; ind: Integer; var val: RValue): Boolean;
var
  y, m, d: Word;
begin
  DecodeDate(Date + 0.01, y, m, d);
  val.kind := VALUE_REAL;
  val.val := m;
  Result := True;
end;

function GV_CurrentDay(inst: CInstance; ind: Integer; var val: RValue): Boolean;
var
  y, m, d: Word;
begin
  DecodeDate(Date + 0.01, y, m, d);
  val.kind := VALUE_REAL;
  val.val := d;
  Result := True;
end;

function GV_CurrentWeekday(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := DayOfWeek(Date + 0.01);
  Result := True;
end;

function GV_CurrentHour(inst: CInstance; ind: Integer; var val: RValue): Boolean;
var
  h, m, s, ms: Word;
begin
  DecodeTime(Time, h, m, s, ms);
  val.kind := VALUE_REAL;
  val.val := h;
  Result := True;
end;

function GV_CurrentMinute(inst: CInstance; ind: Integer; var val: RValue): Boolean;
var
  h, m, s, ms: Word;
begin
  DecodeTime(Time, h, m, s, ms);
  val.kind := VALUE_REAL;
  val.val := m;
  Result := True;
end;

function GV_CurrentSecond(inst: CInstance; ind: Integer; var val: RValue): Boolean;
var
  h, m, s, ms: Word;
begin
  DecodeTime(Time, h, m, s, ms);
  val.kind := VALUE_REAL;
  val.val := s;
  Result := True;
end;

{ ========================================================================= }
{ Global Built-In Variable Setters                                          }
{ ========================================================================= }

function SV_Argument(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 15) then
    ind := 0;
  argument[ind] := val;
  Result := True;
end;

function SV_Argument0(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  argument[0] := val;
  Result := True;
end;

function SV_Argument1(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  argument[1] := val;
  Result := True;
end;

function SV_Argument2(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  argument[2] := val;
  Result := True;
end;

function SV_Argument3(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  argument[3] := val;
  Result := True;
end;

function SV_Argument4(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  argument[4] := val;
  Result := True;
end;

function SV_Argument5(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  argument[5] := val;
  Result := True;
end;

function SV_Argument6(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  argument[6] := val;
  Result := True;
end;

function SV_Argument7(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  argument[7] := val;
  Result := True;
end;

function SV_Argument8(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  argument[8] := val;
  Result := True;
end;

function SV_Argument9(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  argument[9] := val;
  Result := True;
end;

function SV_Argument10(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  argument[10] := val;
  Result := True;
end;

function SV_Argument11(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  argument[11] := val;
  Result := True;
end;

function SV_Argument12(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  argument[12] := val;
  Result := True;
end;

function SV_Argument13(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  argument[13] := val;
  Result := True;
end;

function SV_Argument14(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  argument[14] := val;
  Result := True;
end;

function SV_Argument15(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  argument[15] := val;
  Result := True;
end;

function SV_Room(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Command_GotoRoom(Round(val.val), Transition_Kind);
  Result := True;
end;

function SV_TransitionKind(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Transition_Kind := Round(val.val);
  Result := True;
end;

function SV_TransitionSteps(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  GR_Transition_SetSteps(Round(val.val));
  Result := True;
end;

function SV_Score(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Score := Round(val.val);
  Result := True;
end;

function SV_Lives(inst: CInstance; ind: Integer; val: RValue): Boolean;
var
  oldl: Integer;
begin
  oldl := Lives;
  Lives := Round(val.val);
  if (oldl > 0) and (Lives <= 0) then
    Perform_Event_All(7, 6);
  Result := True;
end;

function SV_Health(inst: CInstance; ind: Integer; val: RValue): Boolean;
var
  oldh: Real;
begin
  oldh := Health;
  Health := val.val;
  if (oldh > 0.0) and (Health <= 0.0) then
    Perform_Event_All(7, 9);
  Result := True;
end;

function SV_RoomCaption(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Run_Room.r_caption := val.str;
  Result := True;
end;

function SV_RoomSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if Round(val.val) <= 0 then
  begin
    Error_Show('Trying to set the room speed to a value <= 0.', False);
    Result := False;
  end
  else
  begin
    Run_Room.r_speed := Round(val.val);
    Result := True;
  end;
end;

function SV_RoomPersistent(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Run_Room.r_persistent := Round(val.val) > 0.5;
  Result := True;
end;

function SV_BackgroundColor(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Run_Room.r_color := Round(val.val);
  Result := True;
end;

function SV_BackgroundShowColor(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Run_Room.r_showcolor := Round(val.val) > 0.5;
  Result := True;
end;

function SV_BackgroundVisible(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetBackground(ind).visible := Round(val.val) > 0.5;
  Result := True;
end;

function SV_BackgroundForeground(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetBackground(ind).foreground := Round(val.val) > 0.5;
  Result := True;
end;

function SV_BackgroundIndex(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetBackground(ind).index := Round(val.val);
  Result := True;
end;

function SV_BackgroundX(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetBackground(ind).x := val.val;
  Result := True;
end;

function SV_BackgroundY(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetBackground(ind).y := val.val;
  Result := True;
end;

function SV_BackgroundHTiled(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetBackground(ind).htiled := Round(val.val) > 0.5;
  Result := True;
end;

function SV_BackgroundVTiled(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetBackground(ind).vtiled := Round(val.val) > 0.5;
  Result := True;
end;

function SV_BackgroundXScale(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetBackground(ind).xscale := val.val;
  Result := True;
end;

function SV_BackgroundYScale(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetBackground(ind).yscale := val.val;
  Result := True;
end;

function SV_BackgroundHSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetBackground(ind).hspeed := val.val;
  Result := True;
end;

function SV_BackgroundVSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetBackground(ind).vspeed := val.val;
  Result := True;
end;

function SV_BackgroundBlend(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  if Registered_Mode then
    Run_Room.GetBackground(ind).blend := Round(val.val)
  else
    Error_Show('background_blend: This variable is only available in the Pro Edition.', False);
  Result := True;
end;

function SV_BackgroundAlpha(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetBackground(ind).alpha := val.val;
  Result := True;
end;

function SV_ViewEnabled(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Run_Room.r_enableviews := Round(val.val) > 0.5;
  Result := True;
end;

function SV_ViewVisible(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetView(ind).visible := Round(val.val) > 0.5;
  Result := True;
end;

function SV_ViewXView(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetView(ind).xview := Round(val.val);
  Result := True;
end;

function SV_ViewYView(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetView(ind).yview := Round(val.val);
  Result := True;
end;

function SV_ViewWView(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetView(ind).wview := Round(val.val);
  Result := True;
end;

function SV_ViewHView(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetView(ind).hview := Round(val.val);
  Result := True;
end;

function SV_ViewXPort(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetView(ind).xport := Round(val.val);
  Result := True;
end;

function SV_ViewYPort(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetView(ind).yport := Round(val.val);
  Result := True;
end;

function SV_ViewWPort(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetView(ind).wport := Round(val.val);
  Result := True;
end;

function SV_ViewHPort(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetView(ind).hport := Round(val.val);
  Result := True;
end;

function SV_ViewAngle(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetView(ind).angle := val.val;
  Result := True;
end;

function SV_ViewHBorder(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetView(ind).hborder := Round(val.val);
  Result := True;
end;

function SV_ViewVBorder(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetView(ind).vborder := Round(val.val);
  Result := True;
end;

function SV_ViewHSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetView(ind).hspeed := Round(val.val);
  Result := True;
end;

function SV_ViewVSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetView(ind).vspeed := Round(val.val);
  Result := True;
end;

function SV_ViewObject(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 7) then
    ind := 0;
  Run_Room.GetView(ind).index := Round(val.val);
  Result := True;
end;

function SV_MouseLastButton(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  IO_Button_Last_Set(Round(val.val));
  Result := True;
end;

function SV_MouseButton(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  IO_Button_Current_Set(Round(val.val));
  Result := True;
end;

function SV_KeyboardLastKey(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  IO_Key_Last_Set(Round(val.val));
  Result := True;
end;

function SV_KeyboardKey(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  IO_Key_Current_Set(Round(val.val));
  Result := True;
end;

function SV_KeyboardLastChar(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if Length(val.str) > 0 then
    IO_Char_Last_Set(val.str[1]);
  Result := True;
end;

function SV_KeyboardString(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  IO_String_Set(val.str);
  Result := True;
end;

function SV_ShowScore(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Score_ShowCaption := Round(val.val) > 0.5;
  Score_ShowCaptionSet := True;
  Result := True;
end;

function SV_ShowLives(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Lives_ShowCaption := Round(val.val) > 0.5;
  Result := True;
end;

function SV_ShowHealth(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Health_ShowCaption := Round(val.val) > 0.5;
  Result := True;
end;

function SV_CaptionScore(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Score_Caption := val.str;
  Result := True;
end;

function SV_CaptionLives(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Lives_Caption := val.str;
  Result := True;
end;

function SV_CaptionHealth(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Health_Caption := val.str;
  Result := True;
end;

function SV_CursorSprite(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Cursor_Sprite := Round(val.val);
  Result := True;
end;

function GV_EventType(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Current_Event_Type;
  Result := True;
end;

function GV_EventNumber(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Current_Event_Number;
  Result := True;
end;

function GV_EventObject(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Current_Object;
  Result := True;
end;

function GV_EventAction(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Current_Action_Index;
  Result := True;
end;

function GV_SecureMode(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Ord(Secure_Mode);
  Result := True;
end;

function GV_DebugMode(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Ord(DebugMode);
  Result := True;
end;

function GV_ErrorOccurred(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := 0.0;
  Result := True;
end;

function SV_ErrorOccurred(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Result := True;
end;

function GV_ErrorLast(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_STRING;
  val.str := '';
  Result := True;
end;

function SV_ErrorLast(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  Result := True;
end;

function GV_GameMakerRegistered(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Ord(Registered_Mode);
  Result := True;
end;

function GV_GameMakerVersion(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := 810.0;
  Result := True;
end;

function GV_OSType(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := OS_Type;
  Result := True;
end;

function GV_OSDevice(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := OS_Device;
  Result := True;
end;

function GV_OSBrowser(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := -1.0;
  Result := True;
end;

function GV_OSVersion(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := -1.0;
  Result := True;
end;

function GV_BrowserWidth(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := -1.0;
  Result := True;
end;

function GV_BrowserHeight(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := -1.0;
  Result := True;
end;

function GV_DisplayAA(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := GR_D3D_Get_AA;
  Result := True;
end;

function GV_AsyncLoad(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := -1.0;
  Result := True;
end;

procedure InitGlobalVariables;
begin
  Variable_BuiltIn_Add('argument_relative', GV_ArgumentRelative, nil, False);
  Var_Argument0 := Variable_BuiltIn_Add('argument0', GV_Argument0, SV_Argument0, True);
  Variable_BuiltIn_Add('argument1', GV_Argument1, SV_Argument1, True);
  Variable_BuiltIn_Add('argument2', GV_Argument2, SV_Argument2, True);
  Variable_BuiltIn_Add('argument3', GV_Argument3, SV_Argument3, True);
  Variable_BuiltIn_Add('argument4', GV_Argument4, SV_Argument4, True);
  Variable_BuiltIn_Add('argument5', GV_Argument5, SV_Argument5, True);
  Variable_BuiltIn_Add('argument6', GV_Argument6, SV_Argument6, True);
  Variable_BuiltIn_Add('argument7', GV_Argument7, SV_Argument7, True);
  Variable_BuiltIn_Add('argument8', GV_Argument8, SV_Argument8, True);
  Variable_BuiltIn_Add('argument9', GV_Argument9, SV_Argument9, True);
  Variable_BuiltIn_Add('argument10', GV_Argument10, SV_Argument10, True);
  Variable_BuiltIn_Add('argument11', GV_Argument11, SV_Argument11, True);
  Variable_BuiltIn_Add('argument12', GV_Argument12, SV_Argument12, True);
  Variable_BuiltIn_Add('argument13', GV_Argument13, SV_Argument13, True);
  Variable_BuiltIn_Add('argument14', GV_Argument14, SV_Argument14, True);
  Var_Argument15 := Variable_BuiltIn_Add('argument15', GV_Argument15, SV_Argument15, True);
  Var_ArgumentArray := Variable_BuiltIn_Add('argument', GV_Argument, SV_Argument, True);
  Variable_BuiltIn_Add('argument_count', GV_ArgumentCount, nil, False);
  Variable_BuiltIn_Add('room', GV_Room, SV_Room, True);
  Variable_BuiltIn_Add('room_first', GV_RoomFirst, nil, False);
  Variable_BuiltIn_Add('room_last', GV_RoomLast, nil, False);
  Variable_BuiltIn_Add('transition_kind', GV_TransitionKind, SV_TransitionKind, True);
  Variable_BuiltIn_Add('transition_steps', GV_TransitionSteps, SV_TransitionSteps, True);
  Variable_BuiltIn_Add('score', GV_Score, SV_Score, True);
  Variable_BuiltIn_Add('lives', GV_Lives, SV_Lives, True);
  Variable_BuiltIn_Add('health', GV_Health, SV_Health, True);
  Variable_BuiltIn_Add('game_id', GV_GameId, nil, False);
  Variable_BuiltIn_Add('working_directory', GV_WorkingDirectory, nil, False);
  Variable_BuiltIn_Add('temp_directory', GV_TempDirectory, nil, False);
  Variable_BuiltIn_Add('program_directory', GV_ProgramDirectory, nil, False);
  Variable_BuiltIn_Add('instance_count', GV_InstanceCount, nil, False);
  Variable_BuiltIn_Add('instance_id', GV_InstanceId, nil, False);
  Variable_BuiltIn_Add('room_width', GV_RoomWidth, nil, False);
  Variable_BuiltIn_Add('room_height', GV_RoomHeight, nil, False);
  Variable_BuiltIn_Add('room_caption', GV_RoomCaption, SV_RoomCaption, True);
  Variable_BuiltIn_Add('room_speed', GV_RoomSpeed, SV_RoomSpeed, True);
  Variable_BuiltIn_Add('room_persistent', GV_RoomPersistent, SV_RoomPersistent, True);
  Variable_BuiltIn_Add('background_color', GV_BackgroundColor, SV_BackgroundColor, True);
  Variable_BuiltIn_Add('background_showcolor', GV_BackgroundShowColor, SV_BackgroundShowColor, True);
  Variable_BuiltIn_Add('background_visible', GV_BackgroundVisible, SV_BackgroundVisible, True);
  Variable_BuiltIn_Add('background_foreground', GV_BackgroundForeground, SV_BackgroundForeground, True);
  Variable_BuiltIn_Add('background_index', GV_BackgroundIndex, SV_BackgroundIndex, True);
  Variable_BuiltIn_Add('background_x', GV_BackgroundX, SV_BackgroundX, True);
  Variable_BuiltIn_Add('background_y', GV_BackgroundY, SV_BackgroundY, True);
  Variable_BuiltIn_Add('background_width', GV_BackgroundWidth, nil, False);
  Variable_BuiltIn_Add('background_height', GV_BackgroundHeight, nil, False);
  Variable_BuiltIn_Add('background_htiled', GV_BackgroundHTiled, SV_BackgroundHTiled, True);
  Variable_BuiltIn_Add('background_vtiled', GV_BackgroundVTiled, SV_BackgroundVTiled, True);
  Variable_BuiltIn_Add('background_xscale', GV_BackgroundXScale, SV_BackgroundXScale, True);
  Variable_BuiltIn_Add('background_yscale', GV_BackgroundYScale, SV_BackgroundYScale, True);
  Variable_BuiltIn_Add('background_hspeed', GV_BackgroundHSpeed, SV_BackgroundHSpeed, True);
  Variable_BuiltIn_Add('background_vspeed', GV_BackgroundVSpeed, SV_BackgroundVSpeed, True);
  Variable_BuiltIn_Add('background_blend', GV_BackgroundBlend, SV_BackgroundBlend, True);
  Variable_BuiltIn_Add('background_alpha', GV_BackgroundAlpha, SV_BackgroundAlpha, True);
  Variable_BuiltIn_Add('view_enabled', GV_ViewEnabled, SV_ViewEnabled, True);
  Variable_BuiltIn_Add('view_current', GV_ViewCurrent, nil, False);
  Variable_BuiltIn_Add('view_visible', GV_ViewVisible, SV_ViewVisible, True);
  Variable_BuiltIn_Add('view_xview', GV_ViewXView, SV_ViewXView, True);
  Variable_BuiltIn_Add('view_yview', GV_ViewYView, SV_ViewYView, True);
  Variable_BuiltIn_Add('view_wview', GV_ViewWView, SV_ViewWView, True);
  Variable_BuiltIn_Add('view_hview', GV_ViewHView, SV_ViewHView, True);
  Variable_BuiltIn_Add('view_xport', GV_ViewXPort, SV_ViewXPort, True);
  Variable_BuiltIn_Add('view_yport', GV_ViewYPort, SV_ViewYPort, True);
  Variable_BuiltIn_Add('view_wport', GV_ViewWPort, SV_ViewWPort, True);
  Variable_BuiltIn_Add('view_hport', GV_ViewHPort, SV_ViewHPort, True);
  Variable_BuiltIn_Add('view_angle', GV_ViewAngle, SV_ViewAngle, True);
  Variable_BuiltIn_Add('view_hborder', GV_ViewHBorder, SV_ViewHBorder, True);
  Variable_BuiltIn_Add('view_vborder', GV_ViewVBorder, SV_ViewVBorder, True);
  Variable_BuiltIn_Add('view_hspeed', GV_ViewHSpeed, SV_ViewHSpeed, True);
  Variable_BuiltIn_Add('view_vspeed', GV_ViewVSpeed, SV_ViewVSpeed, True);
  Variable_BuiltIn_Add('view_object', GV_ViewObject, SV_ViewObject, True);
  Variable_BuiltIn_Add('mouse_x', GV_MouseX, nil, False);
  Variable_BuiltIn_Add('mouse_y', GV_MouseY, nil, False);
  Variable_BuiltIn_Add('mouse_button', GV_MouseButton, SV_MouseButton, True);
  Variable_BuiltIn_Add('mouse_lastbutton', GV_MouseLastButton, SV_MouseLastButton, True);
  Variable_BuiltIn_Add('keyboard_key', GV_KeyboardKey, SV_KeyboardKey, True);
  Variable_BuiltIn_Add('keyboard_lastkey', GV_KeyboardLastKey, SV_KeyboardLastKey, True);
  Variable_BuiltIn_Add('keyboard_lastchar', GV_KeyboardLastChar, SV_KeyboardLastChar, True);
  Variable_BuiltIn_Add('keyboard_string', GV_KeyboardString, SV_KeyboardString, True);
  Variable_BuiltIn_Add('cursor_sprite', GV_CursorSprite, SV_CursorSprite, True);
  Variable_BuiltIn_Add('show_score', GV_ShowScore, SV_ShowScore, True);
  Variable_BuiltIn_Add('show_lives', GV_ShowLives, SV_ShowLives, True);
  Variable_BuiltIn_Add('show_health', GV_ShowHealth, SV_ShowHealth, True);
  Variable_BuiltIn_Add('caption_score', GV_CaptionScore, SV_CaptionScore, True);
  Variable_BuiltIn_Add('caption_lives', GV_CaptionLives, SV_CaptionLives, True);
  Variable_BuiltIn_Add('caption_health', GV_CaptionHealth, SV_CaptionHealth, True);
  Variable_BuiltIn_Add('fps', GV_FPS, nil, False);
  Variable_BuiltIn_Add('current_time', GV_CurrentTime, nil, False);
  Variable_BuiltIn_Add('current_year', GV_CurrentYear, nil, False);
  Variable_BuiltIn_Add('current_month', GV_CurrentMonth, nil, False);
  Variable_BuiltIn_Add('current_day', GV_CurrentDay, nil, False);
  Variable_BuiltIn_Add('current_weekday', GV_CurrentWeekday, nil, False);
  Variable_BuiltIn_Add('current_hour', GV_CurrentHour, nil, False);
  Variable_BuiltIn_Add('current_minute', GV_CurrentMinute, nil, False);
  Variable_BuiltIn_Add('current_second', GV_CurrentSecond, nil, False);
  Variable_BuiltIn_Add('event_type', GV_EventType, nil, False);
  Variable_BuiltIn_Add('event_number', GV_EventNumber, nil, False);
  Variable_BuiltIn_Add('event_object', GV_EventObject, nil, False);
  Variable_BuiltIn_Add('event_action', GV_EventAction, nil, False);
  Variable_BuiltIn_Add('secure_mode', GV_SecureMode, nil, False);
  Variable_BuiltIn_Add('debug_mode', GV_DebugMode, nil, False);
  Variable_BuiltIn_Add('error_occurred', GV_ErrorOccurred, SV_ErrorOccurred, True);
  Variable_BuiltIn_Add('error_last', GV_ErrorLast, SV_ErrorLast, True);
  Variable_BuiltIn_Add('gamemaker_registered', GV_GameMakerRegistered, nil, False);
  Variable_BuiltIn_Add('gamemaker_pro', GV_GameMakerRegistered, nil, False);
  Variable_BuiltIn_Add('gamemaker_version', GV_GameMakerVersion, nil, False);
  Variable_BuiltIn_Add('os_type', GV_OSType, nil, False);
  Variable_BuiltIn_Add('os_device', GV_OSDevice, nil, False);
  Variable_BuiltIn_Add('os_browser', GV_OSBrowser, nil, False);
  Variable_BuiltIn_Add('os_version', GV_OSVersion, nil, False);
  Variable_BuiltIn_Add('browser_width', GV_BrowserWidth, nil, False);
  Variable_BuiltIn_Add('browser_height', GV_BrowserHeight, nil, False);
  Variable_BuiltIn_Add('display_aa', GV_DisplayAA, nil, False);
  Variable_BuiltIn_Add('async_load', GV_AsyncLoad, nil, False);
end;

{ ========================================================================= }
{ Local (Instance) Built-In Variable Getters                                }
{ ========================================================================= }

function GV_X(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_x;
  Result := True;
end;

function GV_Y(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_y;
  Result := True;
end;

function GV_XPrevious(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_xprevious;
  Result := True;
end;

function GV_YPrevious(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_yprevious;
  Result := True;
end;

function GV_XStart(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_xstart;
  Result := True;
end;

function GV_YStart(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_ystart;
  Result := True;
end;

function GV_HSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_hspeed;
  Result := True;
end;

function GV_VSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_vspeed;
  Result := True;
end;

function GV_Direction(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_direction;
  Result := True;
end;

function GV_Speed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_speed;
  Result := True;
end;

function GV_Friction(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_friction;
  Result := True;
end;

function GV_Gravity(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_gravity;
  Result := True;
end;

function GV_GravityDir(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_gravitydir;
  Result := True;
end;

function GV_Id(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_id;
  Result := True;
end;

function GV_Alarm(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 11) then
    ind := 0;
  val.kind := VALUE_REAL;
  val.val := inst.Get_Timer(ind);
  Result := True;
end;

function GV_Solid(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Ord(inst.i_solid);
  Result := True;
end;

function GV_Visible(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Ord(inst.i_visible);
  Result := True;
end;

function GV_Persistent(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Ord(inst.i_persistent);
  Result := True;
end;

function GV_ObjectIndex(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_objectindex;
  Result := True;
end;

function GV_Depth(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_depth;
  Result := True;
end;

function GV_BBL(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_bbox.Left;
  Result := True;
end;

function GV_BBR(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_bbox.Right;
  Result := True;
end;

function GV_BBB(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_bbox.Bottom;
  Result := True;
end;

function GV_BBT(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_bbox.Top;
  Result := True;
end;

function GV_SpriteIndex(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_spriteindex;
  Result := True;
end;

function GV_ImageIndex(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_imageindex;
  Result := True;
end;

function GV_ImageSingle(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  if inst.i_imagespeed = 0.0 then
    val.val := inst.i_imageindex
  else
    val.val := -1.0;
  Result := True;
end;

function GV_ImageNumber(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.Get_ImageNumber;
  Result := True;
end;

function GV_SpriteWidth(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  if Sprite_Exists(inst.i_spriteindex) then
    val.val := Sprite_Data(inst.i_spriteindex).i_w * inst.i_imagescalex
  else
    val.val := 0.0;
  Result := True;
end;

function GV_SpriteHeight(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  if Sprite_Exists(inst.i_spriteindex) then
    val.val := Sprite_Data(inst.i_spriteindex).i_h * inst.i_imagescaley
  else
    val.val := 0.0;
  Result := True;
end;

function GV_SpriteXOffset(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  if Sprite_Exists(inst.i_spriteindex) then
    val.val := Sprite_Data(inst.i_spriteindex).i_xorig * inst.i_imagescalex
  else
    val.val := 0.0;
  Result := True;
end;

function GV_SpriteYOffset(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  if Sprite_Exists(inst.i_spriteindex) then
    val.val := Sprite_Data(inst.i_spriteindex).i_yorig * inst.i_imagescaley
  else
    val.val := 0.0;
  Result := True;
end;

function GV_ImageXScale(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_imagescalex;
  Result := True;
end;

function GV_ImageYScale(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_imagescaley;
  Result := True;
end;

function GV_ImageAngle(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_imageangle;
  Result := True;
end;

function GV_ImageAlpha(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_imagealpha;
  Result := True;
end;

function GV_ImageBlend(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_imageblend;
  Result := True;
end;

function GV_ImageSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_imagespeed;
  Result := True;
end;

function GV_MaskIndex(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_maskindex;
  Result := True;
end;

function GV_PathIndex(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_pathindex;
  Result := True;
end;

function GV_PathPosition(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_pathposition;
  Result := True;
end;

function GV_PathPositionPrevious(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_pathpositionprevious;
  Result := True;
end;

function GV_PathSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_pathspeed;
  Result := True;
end;

function GV_PathScale(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_pathscale;
  Result := True;
end;

function GV_PathOrientation(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_pathorientation;
  Result := True;
end;

function GV_PathEndAction(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_pathend;
  Result := True;
end;

function GV_TimeLineIndex(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_timelineindex;
  Result := True;
end;

function GV_TimeLinePosition(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_timelineposition;
  Result := True;
end;

function GV_TimeLineSpeed(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := inst.i_timelinespeed;
  Result := True;
end;

function GV_TimeLineRunning(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Ord(inst.i_timeline_running);
  Result := True;
end;

function GV_TimeLineLoop(inst: CInstance; ind: Integer; var val: RValue): Boolean;
begin
  val.kind := VALUE_REAL;
  val.val := Ord(inst.i_timeline_loop);
  Result := True;
end;

{ ========================================================================= }
{ Local (Instance) Built-In Variable Setters                                }
{ ========================================================================= }

function SV_X(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.SetPosition(val.val, inst.i_y);
  Result := True;
end;

function SV_Y(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.SetPosition(inst.i_x, val.val);
  Result := True;
end;

function SV_XPrevious(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_xprevious := val.val;
  Result := True;
end;

function SV_YPrevious(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_yprevious := val.val;
  Result := True;
end;

function SV_XStart(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_xstart := val.val;
  Result := True;
end;

function SV_YStart(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_ystart := val.val;
  Result := True;
end;

function SV_HSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.Set_HSpeed(val.val);
  Result := True;
end;

function SV_VSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.Set_VSpeed(val.val);
  Result := True;
end;

function SV_Direction(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.Set_Direction(val.val);
  Result := True;
end;

function SV_Speed(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.Set_Speed(val.val);
  Result := True;
end;

function SV_Friction(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_friction := val.val;
  Result := True;
end;

function SV_Gravity(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_gravity := val.val;
  Result := True;
end;

function SV_GravityDir(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_gravitydir := val.val;
  Result := True;
end;

function SV_Alarm(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if (ind < 0) or (ind > 11) then
    ind := 0;
  inst.Set_Timer(ind, Round(val.val));
  Result := True;
end;

function SV_Solid(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_solid := Round(val.val) > 0.5;
  Result := True;
end;

function SV_Visible(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_visible := Round(val.val) > 0.5;
  Result := True;
end;

function SV_Persistent(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_persistent := Round(val.val) > 0.5;
  Result := True;
end;

function SV_Depth(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_depth := val.val;
  Result := True;
end;

function SV_SpriteIndex(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.Set_SpriteIndex(Round(val.val));
  Result := True;
end;

function SV_ImageIndex(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_imageindex := val.val;
  Result := True;
end;

function SV_ImageSingle(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if val.val >= 0.0 then
  begin
    inst.i_imageindex := val.val;
    inst.i_imagespeed := 0.0;
  end
  else
  begin
    inst.i_imagespeed := 1.0;
  end;
  Result := True;
end;

function SV_ImageXScale(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.Set_ImageScaleX(val.val);
  Result := True;
end;

function SV_ImageYScale(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.Set_ImageScaleY(val.val);
  Result := True;
end;

function SV_ImageAngle(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if Registered_Mode then
    inst.Set_ImageAngle(val.val)
  else
    Error_Show('image_angle: This variable is only available in the Pro Edition.', False);
  Result := True;
end;

function SV_ImageAlpha(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_imagealpha := val.val;
  Result := True;
end;

function SV_ImageBlend(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  if Registered_Mode then
    inst.i_imageblend := Round(val.val)
  else
    Error_Show('image_blend: This variable is only available in the Pro Edition.', False);
  Result := True;
end;

function SV_ImageSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_imagespeed := val.val;
  Result := True;
end;

function SV_MaskIndex(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.Set_MaskIndex(Round(val.val));
  Result := True;
end;

function SV_PathPosition(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.Set_PathPosition(val.val);
  Result := True;
end;

function SV_PathPositionPrevious(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.Set_PathPositionPrevious(val.val);
  Result := True;
end;

function SV_PathSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.Set_PathSpeed(val.val);
  Result := True;
end;

function SV_PathScale(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_pathscale := val.val;
  Result := True;
end;

function SV_PathOrientation(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_pathorientation := val.val;
  Result := True;
end;

function SV_PathEndAction(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_pathend := Round(val.val);
  Result := True;
end;

function SV_TimeLineIndex(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_timelineindex := Round(val.val);
  Result := True;
end;

function SV_TimeLinePosition(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_timelineposition := val.val;
  Result := True;
end;

function SV_TimeLineSpeed(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_timelinespeed := val.val;
  Result := True;
end;

function SV_TimeLineRunning(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_timeline_running := Round(val.val) > 0.5;
  Result := True;
end;

function SV_TimeLineLoop(inst: CInstance; ind: Integer; val: RValue): Boolean;
begin
  inst.i_timeline_loop := Round(val.val) > 0.5;
  Result := True;
end;

procedure InitLocalVariables;
begin
  Variable_BuiltIn_Add('x', GV_X, SV_X, True);
  Variable_BuiltIn_Add('y', GV_Y, SV_Y, True);
  Variable_BuiltIn_Add('xprevious', GV_XPrevious, SV_XPrevious, True);
  Variable_BuiltIn_Add('yprevious', GV_YPrevious, SV_YPrevious, True);
  Variable_BuiltIn_Add('xstart', GV_XStart, SV_XStart, True);
  Variable_BuiltIn_Add('ystart', GV_YStart, SV_YStart, True);
  Variable_BuiltIn_Add('hspeed', GV_HSpeed, SV_HSpeed, True);
  Variable_BuiltIn_Add('vspeed', GV_VSpeed, SV_VSpeed, True);
  Variable_BuiltIn_Add('direction', GV_Direction, SV_Direction, True);
  Variable_BuiltIn_Add('speed', GV_Speed, SV_Speed, True);
  Variable_BuiltIn_Add('friction', GV_Friction, SV_Friction, True);
  Variable_BuiltIn_Add('gravity', GV_Gravity, SV_Gravity, True);
  Variable_BuiltIn_Add('gravity_direction', GV_GravityDir, SV_GravityDir, True);
  Variable_BuiltIn_Add('object_index', GV_ObjectIndex, nil, False);
  Variable_BuiltIn_Add('id', GV_Id, nil, False);
  Variable_BuiltIn_Add('alarm', GV_Alarm, SV_Alarm, True);
  Variable_BuiltIn_Add('solid', GV_Solid, SV_Solid, True);
  Variable_BuiltIn_Add('visible', GV_Visible, SV_Visible, True);
  Variable_BuiltIn_Add('persistent', GV_Persistent, SV_Persistent, True);
  Variable_BuiltIn_Add('depth', GV_Depth, SV_Depth, True);
  Variable_BuiltIn_Add('bbox_left', GV_BBL, nil, False);
  Variable_BuiltIn_Add('bbox_right', GV_BBR, nil, False);
  Variable_BuiltIn_Add('bbox_top', GV_BBT, nil, False);
  Variable_BuiltIn_Add('bbox_bottom', GV_BBB, nil, False);
  Variable_BuiltIn_Add('sprite_index', GV_SpriteIndex, SV_SpriteIndex, True);
  Variable_BuiltIn_Add('image_index', GV_ImageIndex, SV_ImageIndex, True);
  Variable_BuiltIn_Add('image_single', GV_ImageSingle, SV_ImageSingle, True);
  Variable_BuiltIn_Add('image_number', GV_ImageNumber, nil, False);
  Variable_BuiltIn_Add('sprite_width', GV_SpriteWidth, nil, False);
  Variable_BuiltIn_Add('sprite_height', GV_SpriteHeight, nil, False);
  Variable_BuiltIn_Add('sprite_xoffset', GV_SpriteXOffset, nil, False);
  Variable_BuiltIn_Add('sprite_yoffset', GV_SpriteYOffset, nil, False);
  Variable_BuiltIn_Add('image_xscale', GV_ImageXScale, SV_ImageXScale, True);
  Variable_BuiltIn_Add('image_yscale', GV_ImageYScale, SV_ImageYScale, True);
  Variable_BuiltIn_Add('image_angle', GV_ImageAngle, SV_ImageAngle, True);
  Variable_BuiltIn_Add('image_alpha', GV_ImageAlpha, SV_ImageAlpha, True);
  Variable_BuiltIn_Add('image_blend', GV_ImageBlend, SV_ImageBlend, True);
  Variable_BuiltIn_Add('image_speed', GV_ImageSpeed, SV_ImageSpeed, True);
  Variable_BuiltIn_Add('mask_index', GV_MaskIndex, SV_MaskIndex, True);
  Variable_BuiltIn_Add('path_index', GV_PathIndex, nil, False);
  Variable_BuiltIn_Add('path_position', GV_PathPosition, SV_PathPosition, True);
  Variable_BuiltIn_Add('path_positionprevious', GV_PathPositionPrevious, SV_PathPositionPrevious, True);
  Variable_BuiltIn_Add('path_speed', GV_PathSpeed, SV_PathSpeed, True);
  Variable_BuiltIn_Add('path_scale', GV_PathScale, SV_PathScale, True);
  Variable_BuiltIn_Add('path_orientation', GV_PathOrientation, SV_PathOrientation, True);
  Variable_BuiltIn_Add('path_endaction', GV_PathEndAction, SV_PathEndAction, True);
  Variable_BuiltIn_Add('timeline_index', GV_TimeLineIndex, SV_TimeLineIndex, True);
  Variable_BuiltIn_Add('timeline_position', GV_TimeLinePosition, SV_TimeLinePosition, True);
  Variable_BuiltIn_Add('timeline_speed', GV_TimeLineSpeed, SV_TimeLineSpeed, True);
  Variable_BuiltIn_Add('timeline_running', GV_TimeLineRunning, SV_TimeLineRunning, True);
  Variable_BuiltIn_Add('timeline_loop', GV_TimeLineLoop, SV_TimeLineLoop, True);
end;

procedure Variable_BuiltIn_Init;
begin
  InitLocalVariables;
  InitGlobalVariables;
end;

initialization
  Variable_BuiltIn_Init;

end.
