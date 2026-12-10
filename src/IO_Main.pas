unit IO_Main;

{$mode delphi}

interface

uses
  SysUtils, Types, sdl, SDLInput;

type
  TCallback = class
  public
    procedure KeyDownEvent(var Key: TSDLKey; Shift: TSDLMod; unicode: UInt16);
    procedure KeyPressEvent(var Key: TSDLKey; Shift: TSDLMod; unicode: UInt16);
    procedure KeyUpEvent(var Key: TSDLKey; Shift: TSDLMod; unicode: UInt16);
    procedure MouseButtonDown(Button: Integer; Shift: TSDLMod; MousePos: TPoint);
    procedure MouseButtonUp(Button: Integer; Shift: TSDLMod; MousePos: TPoint);
    procedure MouseMoveEvent(Shift: TSDLMod; CurrentPos: TPoint; RelativePos: TPoint);
    procedure MouseWheelEvent(WheelDelta: Integer; Shift: TSDLMod; MousePos: TPoint);
  end;

procedure IO_Init;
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
  Run_Global;

const
  SDLK_TO_VK: array[0..321] of Integer = (
      0,   1,   2,   3,   4,   5,   6,   7,   8,   9,  10,  11,  12,  13,  14,  15,  // 0..15
     16,  17,  18,  19,  20,  21,  22,  23,  24,  25,  26,  27,  28,  29,  30,  31,  // 16..31
     32,  33,  34,  35,  36,  37,  38,  39,  40,  41,  42,  43,  44,  45,  46,  47,  // 32..47
     48,  49,  50,  51,  52,  53,  54,  55,  56,  57,  58,  59,  60,  61,  62,  63,  // 48..63
     64,  65,  66,  67,  68,  69,  70,  71,  72,  73,  74,  75,  76,  77,  78,  79,  // 64..79
     80,  81,  82,  83,  84,  85,  86,  87,  88,  89,  90,  91,  92,  93,  94,  95,  // 80..95
     96,  65,  66,  67,  68,  69,  70,  71,  72,  73,  74,  75,  76,  77,  78,  79,  // 96..111
     80,  81,  82,  83,  84,  85,  86,  87,  88,  89,  90, 123, 124, 125, 126,  46,  // 112..127
    128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143,  // 128..143
    144, 145, 146, 147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159,  // 144..159
    160, 161, 162, 163, 164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 175,  // 160..175
    176, 177, 178, 179, 180, 181, 182, 183, 184, 185, 186, 187, 188, 189, 190, 191,  // 176..191
    192, 193, 194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 207,  // 192..207
    208, 209, 210, 211, 212, 213, 214, 215, 216, 217, 218, 219, 220, 221, 222, 223,  // 208..223
    224, 225, 226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238, 239,  // 224..239
    240, 241, 242, 243, 244, 245, 246, 247, 248, 249, 250, 251, 252, 253, 254, 255,  // 240..255
     96,  97,  98,  99, 100, 101, 102, 103, 104, 105, 110, 111, 106, 109, 107,  13,  // 256..271
    272,  38,  40,  39,  37,  45,  36,  35,  33,  34, 112, 113, 114, 115, 116, 117,  // 272..287
    118, 119, 120, 121, 122, 123, 124, 125, 126, 297, 298, 299, 144, 301, 145, 161,  // 288..303
    160, 163, 162, 165, 164,  91,  92, 311, 312, 313, 314, 315, 316, 317, 318, 319,  // 304..319
    320, 321                                                                         // 320..321
  );

var
  _Callback: TCallback = nil;

  _IO_LastChar: Char;
  _IO_InputString: string;
  _IO_LastKey: Integer;
  _IO_CurrentKey: Integer;
  _IO_KeyDown: array[0..255] of Boolean;
  _IO_KeyReleased: array[0..255] of Boolean;
  _IO_KeyPressed: array[0..255] of Boolean;

  _IO_LastButton: Integer;
  _IO_CurrentButton: Integer;
  _IO_ButtonDown: array[1..3] of Boolean;
  _IO_ButtonReleased: array[1..3] of Boolean;
  _IO_ButtonPressed: array[1..3] of Boolean;
  _IO_WheelUp: Boolean;
  _IO_WheelDown: Boolean;

  L_IO_LastKey: Integer;
  L_IO_CurrentKey: Integer;
  L_IO_KeyDown: array[0..255] of Boolean;
  L_IO_KeyReleased: array[0..255] of Boolean;
  L_IO_KeyPressed: array[0..255] of Boolean;

  L_IO_LastButton: Integer;
  L_IO_CurrentButton: Integer;
  L_IO_ButtonDown: array[1..3] of Boolean;
  L_IO_ButtonReleased: array[1..3] of Boolean;
  L_IO_ButtonPressed: array[1..3] of Boolean;
  L_IO_WheelUp: Boolean;
  L_IO_WheelDown: Boolean;

  _IO_KeyMap: array[0..255] of Integer;

procedure IO_Init;
begin
  if _Callback = nil then
    _Callback := TCallback.Create;
  G_InputManager.KeyBoard.OnKeyDown := _Callback.KeyDownEvent;
  G_InputManager.KeyBoard.OnKeyPress := _Callback.KeyPressEvent;
  G_InputManager.KeyBoard.OnKeyUp := _Callback.KeyUpEvent;
  G_InputManager.Mouse.OnMouseDown := _Callback.MouseButtonDown;
  G_InputManager.Mouse.OnMouseUp := _Callback.MouseButtonUp;
  G_InputManager.Mouse.OnMouseMove := _Callback.MouseMoveEvent;
  G_InputManager.Mouse.OnMouseWheel := _Callback.MouseWheelEvent;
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
  _IO_LastKey := L_IO_LastKey;
  _IO_CurrentKey := L_IO_CurrentKey;
  for i := 0 to 255 do
  begin
    _IO_KeyDown[i] := L_IO_KeyDown[i];
    _IO_KeyPressed[i] := False;
    _IO_KeyReleased[i] := False;
    if L_IO_KeyPressed[i] then
      _IO_KeyPressed[i] := True;
    if L_IO_KeyReleased[i] then
      _IO_KeyReleased[i] := True;
    L_IO_KeyPressed[i] := False;
    L_IO_KeyReleased[i] := False;
  end;
  L_IO_LastKey := 0;

  _IO_LastButton := L_IO_LastButton;
  _IO_CurrentButton := L_IO_CurrentButton;
  _IO_WheelUp := L_IO_WheelUp;
  _IO_WheelDown := L_IO_WheelDown;
  L_IO_WheelUp := False;
  L_IO_WheelDown := False;
  L_IO_LastButton := 0;
  for i := 1 to 3 do
  begin
    _IO_ButtonDown[i] := L_IO_ButtonDown[i];
    _IO_ButtonPressed[i] := False;
    _IO_ButtonReleased[i] := False;
    if L_IO_ButtonPressed[i] then
      _IO_ButtonPressed[i] := True;
    if L_IO_ButtonReleased[i] then
      _IO_ButtonReleased[i] := True;
    L_IO_ButtonPressed[i] := False;
    L_IO_ButtonReleased[i] := False;
  end;
  L_IO_WheelUp := False;
  L_IO_WheelDown := False;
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
  begin
    _IO_LastKey := key;
    L_IO_LastKey := key;
  end;
end;

procedure IO_Key_Current_Set(key: Integer);
begin
  if (key >= 0) and (key <= 255) then
  begin
    _IO_CurrentKey := key;
    L_IO_CurrentKey := key;
  end;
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
  L_IO_LastKey := 0;
  L_IO_CurrentKey := 0;
  for i := 0 to 255 do
  begin
    _IO_KeyDown[i] := False;
    L_IO_KeyDown[i] := False;
  end;
  for i := 0 to 255 do
  begin
    _IO_KeyPressed[i] := False;
    L_IO_KeyPressed[i] := False;
  end;
  for i := 0 to 255 do
  begin
    _IO_KeyReleased[i] := False;
    L_IO_KeyReleased[i] := False;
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
  begin
    _IO_LastButton := but;
    L_IO_LastButton := but;
  end;
end;

procedure IO_Button_Current_Set(but: Integer);
begin
  if (but >= 1) and (but <= 3) then
  begin
    _IO_CurrentButton := but;
    L_IO_CurrentButton := but;
  end;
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
  L_IO_LastButton := 0;
  L_IO_CurrentButton := 0;
  for i := 1 to 3 do
  begin
    _IO_ButtonDown[i] := False;
    L_IO_ButtonDown[i] := False;
  end;
  for i := 1 to 3 do
  begin
    _IO_ButtonPressed[i] := False;
    L_IO_ButtonPressed[i] := False;
  end;
  for i := 1 to 3 do
  begin
    _IO_ButtonReleased[i] := False;
    L_IO_ButtonReleased[i] := False;
  end;
  _IO_WheelUp := False;
  _IO_WheelDown := False;
  L_IO_WheelUp := False;
  L_IO_WheelDown := False;
end;

function IO_KeyMap_Get(key: Integer): Integer;
begin
  if (key >= 0) and (key <= 321) then
    Result := SDLK_TO_VK[key]
  else
    Result := key;
  if (Result >= 0) and (Result <= 255) then
    Result := _IO_KeyMap[Result];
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

procedure TCallback.KeyDownEvent(var Key: TSDLKey; Shift: TSDLMod; unicode: UInt16);
var
  k: Integer;
begin
  k := IO_KeyMap_Get(Integer(Key));
  if (Key = 113) and ((Shift and $C00) <> 0) then
  begin
    L_IO_KeyDown[43] := True;
    L_IO_CurrentKey := 43;
    L_IO_LastKey := 43;
  end
  else
  begin
    if (k < 0) or (k > 255) then
      Exit;
    L_IO_LastKey := k;
    L_IO_CurrentKey := k;
    if not L_IO_KeyDown[k] then
      L_IO_KeyPressed[k] := True;
    L_IO_KeyDown[k] := True;
  end;

  _IO_LastChar := #0;
  if Key = 8 then
  begin
    if Length(_IO_InputString) > 0 then
      Delete(_IO_InputString, Length(_IO_InputString), 1);
  end
  else
  begin
    if (string(Chr(Byte(unicode))) <> '') and (unicode <> 13) and (unicode <> 10) then
    begin
      _IO_LastChar := Chr(Byte(unicode));
      if Length(_IO_InputString) < 1024 then
        _IO_InputString := _IO_InputString + _IO_LastChar;
    end;
  end;
end;

procedure TCallback.KeyPressEvent(var Key: TSDLKey; Shift: TSDLMod; unicode: UInt16);
var
  k: Integer;
begin
  k := IO_KeyMap_Get(Integer(Key));
  if (k >= 0) and (k <= 255) then
  begin
    if k = L_IO_CurrentKey then
    begin
      L_IO_CurrentKey := 0;
      L_IO_KeyPressed[k] := True;
    end;
    L_IO_KeyDown[k] := False;
    L_IO_KeyReleased[k] := True;
  end;
end;

procedure TCallback.KeyUpEvent(var Key: TSDLKey; Shift: TSDLMod; unicode: UInt16);
var
  k: Integer;
begin
  k := IO_KeyMap_Get(Integer(Key));
  if (k >= 0) and (k <= 255) then
  begin
    if k = L_IO_CurrentKey then
      L_IO_CurrentKey := 0;
    L_IO_KeyPressed[k] := False;
    L_IO_KeyDown[k] := False;
    L_IO_KeyReleased[k] := True;
  end;
end;

procedure TCallback.MouseButtonDown(Button: Integer; Shift: TSDLMod; MousePos: TPoint);
var
  b: Integer;
begin
  if Button = 3 then
    b := 2
  else if Button = 2 then
    b := 3
  else
    b := 1;
  L_IO_LastButton := b;
  L_IO_CurrentButton := b;
  L_IO_ButtonDown[b] := True;
  L_IO_ButtonPressed[b] := True;
end;

procedure TCallback.MouseButtonUp(Button: Integer; Shift: TSDLMod; MousePos: TPoint);
var
  b: Integer;
begin
  if Button = 3 then
    b := 2
  else if Button = 2 then
    b := 3
  else
    b := 1;
  L_IO_CurrentButton := 0;
  L_IO_ButtonDown[b] := False;
  L_IO_ButtonReleased[b] := True;
end;

procedure TCallback.MouseMoveEvent(Shift: TSDLMod; CurrentPos: TPoint; RelativePos: TPoint);
begin
end;

procedure TCallback.MouseWheelEvent(WheelDelta: Integer; Shift: TSDLMod; MousePos: TPoint);
begin
  if WheelDelta = 4 then
    L_IO_WheelUp := True
  else if WheelDelta = 5 then
    L_IO_WheelDown := True;
end;

initialization
  G_InputManager := TSDLInputManager.Create([itJoystick, itKeyBoard, itMouse]);

finalization
  if G_InputManager <> nil then
  begin
    G_InputManager.Free;
    G_InputManager := nil;
  end;
end.
