unit Event_Name;

{$mode delphi}

interface

uses
  SysUtils;

function StepToStr(numb: Integer): string;
function KeyToStr(numb: Integer): string;
function MouseToStr(numb: Integer): string;
function OtherToStr(numb: Integer): string;
function Get_Event_Name(evtype, evnumb: Integer): string;

implementation

uses
  Trigger_Main;

function StepToStr(numb: Integer): string;
begin
  Result := '<unknown>';
  case numb of
    0: Result := '';
    1: Result := 'Begin';
    2: Result := 'End';
  end;
end;

function KeyToStr(numb: Integer): string;
begin
  Result := '<unknown>';
  if numb < 0 then Exit;
  if numb = 0 then
  begin
    Result := '<no key>';
    Exit;
  end;
  case numb of
    1: Result := '<any key>';
    8: Result := '<Backspace>';
    9: Result := '<Tab>';
    13: Result := '<Enter>';
    16: Result := '<Shift>';
    17: Result := '<Ctrl>';
    18: Result := '<Alt>';
    27: Result := '<Escape>';
    32: Result := '<Space>';
    33: Result := '<Page Up>';
    34: Result := '<Page Down>';
    35: Result := '<End>';
    36: Result := '<Home>';
    37: Result := '<Left>';
    38: Result := '<Up>';
    39: Result := '<Right>';
    40: Result := '<Down>';
    45: Result := '<Insert>';
    46: Result := '<Delete>';
    48..57, 65..90: Result := Chr(numb) + '-key';
    96..105: Result := 'Keypad ' + IntToStr(numb - 96);
    106: Result := 'Keypad *';
    107: Result := 'Keypad +';
    109: Result := 'Keypad -';
    110: Result := 'Keypad .';
    111: Result := 'Keypad /';
    112..123: Result := 'F' + IntToStr(numb - 111);
  end;
end;

function MouseToStr(numb: Integer): string;
begin
  Result := '<unknown>';
  case numb of
    0: Result := 'Left Button';
    1: Result := 'Right Button';
    2: Result := 'Middle Button';
    3: Result := 'No Button';
    4: Result := 'Left Pressed';
    5: Result := 'Right Pressed';
    6: Result := 'Middle Pressed';
    7: Result := 'Left Released';
    8: Result := 'Right Released';
    9: Result := 'Middle Released';
    10: Result := 'Mouse Enter';
    11: Result := 'Mouse Leave';
    16: Result := 'Joystick 1 Left';
    17: Result := 'Joystick 1 Right';
    18: Result := 'Joystick 1 Up';
    19: Result := 'Joystick 1 Down';
    21: Result := 'Joystick 1 Button 1';
    22: Result := 'Joystick 1 Button 2';
    23: Result := 'Joystick 1 Button 3';
    24: Result := 'Joystick 1 Button 4';
    25: Result := 'Joystick 1 Button 5';
    26: Result := 'Joystick 1 Button 6';
    27: Result := 'Joystick 1 Button 7';
    28: Result := 'Joystick 1 Button 8';
    31: Result := 'Joystick 2 Left';
    32: Result := 'Joystick 2 Right';
    33: Result := 'Joystick 2 Up';
    34: Result := 'Joystick 2 Down';
    36: Result := 'Joystick 2 Button 1';
    37: Result := 'Joystick 2 Button 2';
    38: Result := 'Joystick 2 Button 3';
    39: Result := 'Joystick 2 Button 4';
    40: Result := 'Joystick 2 Button 5';
    41: Result := 'Joystick 2 Button 6';
    42: Result := 'Joystick 2 Button 7';
    43: Result := 'Joystick 2 Button 8';
    50: Result := 'Glob Left Button';
    51: Result := 'Glob Right Button';
    52: Result := 'Glob Middle Button';
    53: Result := 'Glob Left Pressed';
    54: Result := 'Glob Right Pressed';
    55: Result := 'Glob Middle Pressed';
    56: Result := 'Glob Left Released';
    57: Result := 'Glob Right Released';
    58: Result := 'Glob Middle Released';
    60: Result := 'Mouse Wheel Up';
    61: Result := 'Mouse Wheel Down';
  end;
end;

function OtherToStr(numb: Integer): string;
begin
  Result := '<unknown>';
  case numb of
    0: Result := 'Outside Room';
    1: Result := 'Intersect Boundary';
    2: Result := 'Game Start';
    3: Result := 'Game End';
    4: Result := 'Room Start';
    5: Result := 'Room End';
    6: Result := 'No More Lives';
    7: Result := 'Animation End';
    8: Result := 'End Of Path';
    9: Result := 'No More Health';
    10: Result := 'User Defined 0';
    11: Result := 'User Defined 1';
    12: Result := 'User Defined 2';
    13: Result := 'User Defined 3';
    14: Result := 'User Defined 4';
    15: Result := 'User Defined 5';
    16: Result := 'User Defined 6';
    17: Result := 'User Defined 7';
    18: Result := 'User Defined 8';
    19: Result := 'User Defined 9';
    20: Result := 'User Defined 10';
    21: Result := 'User Defined 11';
    22: Result := 'User Defined 12';
    23: Result := 'User Defined 13';
    24: Result := 'User Defined 14';
    25: Result := 'User Defined 15';
    30: Result := 'Close Button';
    40: Result := 'Outside View 0';
    41: Result := 'Outside View 1';
    42: Result := 'Outside View 2';
    43: Result := 'Outside View 3';
    44: Result := 'Outside View 4';
    45: Result := 'Outside View 5';
    46: Result := 'Outside View 6';
    47: Result := 'Outside View 7';
    50: Result := 'Boundary View 0';
    51: Result := 'Boundary View 1';
    52: Result := 'Boundary View 2';
    53: Result := 'Boundary View 3';
    54: Result := 'Boundary View 4';
    55: Result := 'Boundary View 5';
    56: Result := 'Boundary View 6';
    57: Result := 'Boundary View 7';
  end;
end;

function Get_Event_Name(evtype, evnumb: Integer): string;
begin
  Result := '<Unknown Event>';
  case evtype of
    0: Result := 'Create Event';
    1: Result := 'Destroy Event';
    2: Result := 'Alarm Event for alarm ' + IntToStr(evnumb);
    3: Result := StepToStr(evnumb) + ' Step Event';
    4: Result := 'Collision Event with object ' + IntToStr(evnumb);
    5: Result := 'Keyboard Event for ' + KeyToStr(evnumb) + ' Key';
    6: Result := 'Mouse Event for ' + MouseToStr(evnumb);
    7: Result := 'Other Event: ' + OtherToStr(evnumb);
    8: Result := 'Draw Event';
    9: Result := 'Key Press Event for ' + KeyToStr(evnumb) + ' Key';
    10: Result := 'Key Release Event for ' + KeyToStr(evnumb) + ' Key';
    11: Result := 'Trigger Event: ' + Trigger_Name(evnumb);
  end;
end;

end.
