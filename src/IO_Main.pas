unit IO_Main;

{$mode delphi}

interface

uses
  SysUtils, Classes, Types, Controls, Forms;

type
  TCallback = class
  public
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure FormKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormMouseWheelDown(Sender: TObject; Shift: TShiftState; MousePos: TPoint; var Handled: Boolean);
    procedure FormMouseWheelUp(Sender: TObject; Shift: TShiftState; MousePos: TPoint; var Handled: Boolean);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
  end;

procedure IO_Init(frm: TForm = nil);
procedure IO_Clear;
procedure IO_Start_Step;

function IO_Char_Last_Get: Char;
procedure IO_Char_Last_Set(ch: Char);

function IO_String_Get: string;
procedure IO_String_Set(str: string);
procedure IO_String_Clear;

function IO_Key_Last_Get: Integer;
function IO_Key_Current_Get: Integer;
procedure IO_Key_Last_Set(key: Integer);
procedure IO_Key_Current_Set(key: Integer);
function IO_Key_Down(key: Integer): Boolean;
function IO_Key_Pressed(key: Integer): Boolean;
function IO_Key_Released(key: Integer): Boolean;
procedure IO_Key_Clear(key: Integer);
procedure IO_Key_Clear_All;

function IO_Button_Last_Get: Integer;
function IO_Button_Current_Get: Integer;
procedure IO_Button_Last_Set(but: Integer);
procedure IO_Button_Current_Set(but: Integer);
function IO_Button_Down(but: Integer): Boolean;
function IO_Button_Pressed(but: Integer): Boolean;
function IO_Button_Released(but: Integer): Boolean;
function IO_Wheel_Up: Boolean;
function IO_Wheel_Down: Boolean;
procedure IO_Button_Clear(but: Integer);
procedure IO_Button_Clear_All;

function IO_KeyMap_Get(key: Integer): Integer;
procedure IO_KeyMap_Set(key, newkey: Integer);
procedure IO_KeyMap_Clear;

implementation

uses
  Windows,
  Run_Global, Option_Main, Event_Main, Graphics_Window,
  Help_Main, Support_Message, Debug_Main;

var
  _Callback: TCallback = nil;

  _IO_LastChar: Char = #0;
  _IO_InputString: string = '';
  _IO_LastKey: Integer = 0;
  _IO_CurrentKey: Integer = 0;
  _IO_KeyDown: array[0..255] of Boolean;
  _IO_KeyReleased: array[0..255] of Boolean;
  _IO_KeyPressed: array[0..255] of Boolean;

  _IO_LastButton: Integer = 0;
  _IO_CurrentButton: Integer = 0;
  _IO_ButtonDown: array[1..3] of Boolean;
  _IO_ButtonReleased: array[1..3] of Boolean;
  _IO_ButtonPressed: array[1..3] of Boolean;
  _IO_WheelUp: Boolean = False;
  _IO_WheelDown: Boolean = False;

  _IO_KeyMap: array[0..255] of Integer;

procedure IO_Init(frm: TForm = nil);
begin
  if frm = nil then
    frm := GR_Window_Get_Form;
  if _Callback = nil then
    _Callback := TCallback.Create;
  if frm <> nil then
  begin
    frm.OnKeyDown := _Callback.FormKeyDown;
    frm.OnKeyPress := _Callback.FormKeyPress;
    frm.OnKeyUp := _Callback.FormKeyUp;
    frm.OnMouseDown := _Callback.FormMouseDown;
    frm.OnMouseUp := _Callback.FormMouseUp;
    frm.OnMouseWheelDown := _Callback.FormMouseWheelDown;
    frm.OnMouseWheelUp := _Callback.FormMouseWheelUp;
    frm.OnCloseQuery := _Callback.FormCloseQuery;
  end;
  IO_Clear;
  IO_KeyMap_Clear;
end;

procedure IO_Clear;
begin
  IO_String_Clear;
  IO_Key_Clear_All;
  IO_Button_Clear_All;
end;

procedure IO_Start_Step;
var
  i: Integer;
begin
  for i := 0 to 255 do
  begin
    _IO_KeyPressed[i] := False;
    _IO_KeyReleased[i] := False;
  end;
  for i := 1 to 3 do
  begin
    _IO_ButtonPressed[i] := False;
    _IO_ButtonReleased[i] := False;
  end;
  _IO_WheelUp := False;
  _IO_WheelDown := False;
end;

function IO_Char_Last_Get: Char;
begin
  Result := _IO_LastChar;
end;

procedure IO_Char_Last_Set(ch: Char);
begin
  _IO_LastChar := ch;
end;

function IO_String_Get: string;
begin
  Result := _IO_InputString;
end;

procedure IO_String_Set(str: string);
begin
  _IO_InputString := str;
end;

procedure IO_String_Clear;
begin
  _IO_InputString := '';
end;

function IO_Key_Last_Get: Integer;
begin
  Result := _IO_LastKey;
end;

function IO_Key_Current_Get: Integer;
begin
  Result := _IO_CurrentKey;
end;

procedure IO_Key_Last_Set(key: Integer);
begin
  if (key >= 0) and (key <= 255) then
    _IO_LastKey := key;
end;

procedure IO_Key_Current_Set(key: Integer);
begin
  if (key >= 0) and (key <= 255) then
    _IO_CurrentKey := key;
end;

function IO_Key_Down(key: Integer): Boolean;
begin
  Result := False;
  if (key >= 0) and (key <= 255) then
    Result := _IO_KeyDown[key];
end;

function IO_Key_Pressed(key: Integer): Boolean;
begin
  Result := False;
  if (key >= 0) and (key <= 255) then
    Result := _IO_KeyPressed[key];
end;

function IO_Key_Released(key: Integer): Boolean;
begin
  Result := False;
  if (key >= 0) and (key <= 255) then
    Result := _IO_KeyReleased[key];
end;

procedure IO_Key_Clear(key: Integer);
begin
  if (key >= 0) and (key <= 255) then
  begin
    _IO_KeyDown[key] := False;
    _IO_KeyPressed[key] := False;
    _IO_KeyReleased[key] := False;
  end;
end;

procedure IO_Key_Clear_All;
var
  i: Integer;
begin
  _IO_LastKey := 0;
  _IO_CurrentKey := 0;
  _IO_LastChar := #0;
  for i := 0 to 255 do
  begin
    _IO_KeyDown[i] := False;
    _IO_KeyPressed[i] := False;
    _IO_KeyReleased[i] := False;
  end;
end;

function IO_Button_Last_Get: Integer;
begin
  Result := _IO_LastButton;
end;

function IO_Button_Current_Get: Integer;
begin
  Result := _IO_CurrentButton;
end;

procedure IO_Button_Last_Set(but: Integer);
begin
  if (but >= 1) and (but <= 3) then
    _IO_LastButton := but;
end;

procedure IO_Button_Current_Set(but: Integer);
begin
  if (but >= 1) and (but <= 3) then
    _IO_CurrentButton := but;
end;

function IO_Button_Down(but: Integer): Boolean;
begin
  Result := False;
  if (but >= 1) and (but <= 3) then
    Result := _IO_ButtonDown[but];
end;

function IO_Button_Pressed(but: Integer): Boolean;
begin
  Result := False;
  if (but >= 1) and (but <= 3) then
    Result := _IO_ButtonPressed[but];
end;

function IO_Button_Released(but: Integer): Boolean;
begin
  Result := False;
  if (but >= 1) and (but <= 3) then
    Result := _IO_ButtonReleased[but];
end;

function IO_Wheel_Up: Boolean;
begin
  Result := _IO_WheelUp;
end;

function IO_Wheel_Down: Boolean;
begin
  Result := _IO_WheelDown;
end;

procedure IO_Button_Clear(but: Integer);
begin
  if (but >= 1) and (but <= 3) then
  begin
    _IO_ButtonDown[but] := False;
    _IO_ButtonPressed[but] := False;
    _IO_ButtonReleased[but] := False;
  end;
end;

procedure IO_Button_Clear_All;
var
  i: Integer;
begin
  _IO_LastButton := 0;
  _IO_CurrentButton := 0;
  for i := 1 to 3 do
  begin
    _IO_ButtonDown[i] := False;
    _IO_ButtonPressed[i] := False;
    _IO_ButtonReleased[i] := False;
  end;
  _IO_WheelUp := False;
  _IO_WheelDown := False;
end;

function IO_KeyMap_Get(key: Integer): Integer;
begin
  if (key >= 0) and (key <= 255) then
    Result := _IO_KeyMap[key]
  else
    Result := key;
end;

procedure IO_KeyMap_Set(key, newkey: Integer);
begin
  if (key >= 0) and (key <= 255) then
    _IO_KeyMap[key] := newkey;
end;

procedure IO_KeyMap_Clear;
var
  i: Integer;
begin
  for i := 0 to 255 do
    _IO_KeyMap[i] := i;
end;

procedure TCallback.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  k: Integer;
begin
  if Help_IsVisible then
    Exit;
  if Splash_IsVisible then
    Exit;

  if DebugMode and (DebugForm <> nil) then
  begin
    if (Key = 69) and (GetKeyState(VK_CONTROL) < 0) then
      DebugForm.Action_ExecuteExecute(nil);
    if (Key = 82) and (GetKeyState(VK_CONTROL) < 0) and (GetKeyState(VK_MENU) < 0) then
      DebugForm.Action_RunExecute(nil);
    if (Key = 80) and (GetKeyState(VK_CONTROL) < 0) and (GetKeyState(VK_MENU) < 0) then
      DebugForm.Action_PauseExecute(nil);
    if (Key = 83) and (GetKeyState(VK_CONTROL) < 0) and (GetKeyState(VK_MENU) < 0) then
      DebugForm.Action_StepExecute(nil);
    if (Key = 78) and (GetKeyState(VK_CONTROL) < 0) and (GetKeyState(VK_MENU) < 0) then
      DebugForm.Action_RestartExecute(nil);
  end;

  k := IO_KeyMap_Get(Key);
  if (k >= 0) and (k <= 255) then
  begin
    _IO_LastKey := k;
    _IO_CurrentKey := k;
    if not _IO_KeyDown[k] then
      _IO_KeyPressed[k] := True;
    _IO_KeyDown[k] := True;
  end;
end;

procedure TCallback.FormKeyPress(Sender: TObject; var Key: Char);
begin
  if Help_IsVisible then
    Exit;
  if Splash_IsVisible then
    Exit;

  _IO_LastChar := Key;
  if Length(_IO_InputString) > 1024 then
    Delete(_IO_InputString, 1, Length(_IO_InputString) - 1024);

  if (Key = #8) and (Length(_IO_InputString) > 0) then
    Delete(_IO_InputString, Length(_IO_InputString), 1)
  else if Ord(Key) >= 32 then
    _IO_InputString := _IO_InputString + Key;
end;

procedure TCallback.FormKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  k: Integer;
begin
  if Help_IsVisible then
  begin
    if Key = VK_ESCAPE then
      Help_Close;
    Exit;
  end;
  if Splash_IsVisible then
  begin
    Splash_KeyUp(Key);
    Exit;
  end;

  k := IO_KeyMap_Get(Key);
  if (k >= 0) and (k <= 255) then
  begin
    if k = _IO_CurrentKey then
      _IO_CurrentKey := 0;
    _IO_KeyDown[k] := False;
    _IO_KeyReleased[k] := True;
  end;
end;

procedure TCallback.FormMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  b: Integer;
begin
  if Help_IsVisible then
    Exit;
  if Splash_IsVisible then
    Exit;

  if Button = mbRight then
    b := 2
  else if Button = mbMiddle then
    b := 3
  else
    b := 1;
  _IO_LastButton := b;
  _IO_CurrentButton := b;
  _IO_ButtonDown[b] := True;
  _IO_ButtonPressed[b] := True;
end;

procedure TCallback.FormMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  b: Integer;
begin
  if Help_IsVisible then
    Exit;
  if Splash_IsVisible then
    Exit;

  if Button = mbRight then
    b := 2
  else if Button = mbMiddle then
    b := 3
  else
    b := 1;
  _IO_CurrentButton := 0;
  _IO_ButtonDown[b] := False;
  _IO_ButtonReleased[b] := True;
end;

procedure TCallback.FormMouseWheelUp(Sender: TObject; Shift: TShiftState; MousePos: TPoint; var Handled: Boolean);
begin
  if Help_IsVisible then
    Exit;
  if Splash_IsVisible then
    Exit;

  _IO_WheelUp := True;
  Handled := True;
end;

procedure TCallback.FormMouseWheelDown(Sender: TObject; Shift: TShiftState; MousePos: TPoint; var Handled: Boolean);
begin
  if Help_IsVisible then
    Exit;
  if Splash_IsVisible then
    Exit;

  _IO_WheelDown := True;
  Handled := True;
end;

procedure TCallback.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := False;
  if Help_IsVisible then
  begin
    Help_Close;
    Exit;
  end;
  if Splash_IsVisible then
  begin
    Splash_KeyUp(0);
    Exit;
  end;
  if Option_CloseEsc then
  begin
    _IO_KeyDown[27] := True;
    _IO_CurrentKey := 27;
    _IO_LastKey := 27;
  end
  else
    Perform_Event_All(7, 30);
end;

finalization
  if _Callback <> nil then
  begin
    _Callback.Free;
    _Callback := nil;
  end;

end.
