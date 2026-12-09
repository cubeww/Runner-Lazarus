unit SDLInput;

{$mode delphi}

interface

uses
  SysUtils, Classes, Types, sdl;

type
  TSDLInputType = (itJoystick, itKeyBoard, itMouse);
  TSDLInputTypes = set of TSDLInputType;

  TSDLKeyEvent = procedure(var Key: TSDLKey; Shift: TSDLMod; unicode: UInt16) of object;
  TSDLMouseButtonEvent = procedure(Button: Integer; Shift: TSDLMod; MousePos: TPoint) of object;
  TSDLMouseMoveEvent = procedure(Shift: TSDLMod; CurrentPos: TPoint; RelativePos: TPoint) of object;
  TSDLMouseWheelEvent = procedure(WheelDelta: Integer; Shift: TSDLMod; MousePos: TPoint) of object;
  TSDLJoyAxisEvent = procedure(Which: UInt8; Axis: UInt8; Value: SInt16) of object;
  TSDLJoyBallEvent = procedure(Which: UInt8; Ball: UInt8; RelativePos: TPoint) of object;
  TSDLJoyHatEvent = procedure(Which: UInt8; Hat: UInt8; Value: UInt8) of object;
  TSDLJoyButtonEvent = procedure(Which: UInt8; Button: UInt8; State: UInt8) of object;

  TSDLCustomInput = class
  private
    FActive: Boolean;
  public
    constructor Create;
    function UpdateInput(event: TSDL_Event): Boolean; virtual; abstract;
    property Active: Boolean read FActive write FActive;
  end;

  TSDLKeyBoard = class(TSDLCustomInput)
  private
    FKeys: PUInt8;
    FOnKeyUp: TSDLKeyEvent;
    FOnKeyDown: TSDLKeyEvent;
    FOnKeyPress: TSDLKeyEvent;
  protected
    procedure DoKeyDown(KeySym: PSDL_KeySym);
    procedure DoKeyUp(KeySym: PSDL_KeySym);
  public
    function UpdateInput(event: TSDL_Event): Boolean; override;
    property OnKeyUp: TSDLKeyEvent read FOnKeyUp write FOnKeyUp;
    property OnKeyDown: TSDLKeyEvent read FOnKeyDown write FOnKeyDown;
    property OnKeyPress: TSDLKeyEvent read FOnKeyPress write FOnKeyPress;
  end;

  TSDLMouse = class(TSDLCustomInput)
  private
    FDragging: Boolean;
    FMousePos: TPoint;
    FOnMouseUp: TSDLMouseButtonEvent;
    FOnMouseDown: TSDLMouseButtonEvent;
    FOnMouseMove: TSDLMouseMoveEvent;
    FOnMouseWheel: TSDLMouseWheelEvent;
    function GetMousePosition: TPoint;
    procedure SetMousePosition(const Value: TPoint);
  protected
    procedure DoMouseDown(event: TSDL_Event);
    procedure DoMouseMove(event: TSDL_Event);
    procedure DoMouseUp(event: TSDL_Event);
    procedure DoMouseWheelScroll(event: TSDL_Event);
  public
    destructor Destroy; override;
    function UpdateInput(event: TSDL_Event): Boolean; override;
    property Dragging: Boolean read FDragging;
    property MousePos: TPoint read GetMousePosition write SetMousePosition;
    property OnMouseUp: TSDLMouseButtonEvent read FOnMouseUp write FOnMouseUp;
    property OnMouseDown: TSDLMouseButtonEvent read FOnMouseDown write FOnMouseDown;
    property OnMouseMove: TSDLMouseMoveEvent read FOnMouseMove write FOnMouseMove;
    property OnMouseWheel: TSDLMouseWheelEvent read FOnMouseWheel write FOnMouseWheel;
  end;

  TSDLJoyStick = class(TSDLCustomInput)
  private
    FJoystick: PSDL_Joystick;
    FIndex: Integer;
    FOnAxisMove: TSDLJoyAxisEvent;
    FOnBallMove: TSDLJoyBallEvent;
    FOnHatMove: TSDLJoyHatEvent;
    FOnButtonDown: TSDLJoyButtonEvent;
    FOnButtonUp: TSDLJoyButtonEvent;
  protected
    procedure DoAxisMove(event: TSDL_Event);
    procedure DoBallMove(event: TSDL_Event);
    procedure DoButtonDown(event: TSDL_Event);
    procedure DoButtonUp(event: TSDL_Event);
    procedure DoHatMove(event: TSDL_Event);
  public
    constructor Create(Index: Integer);
    destructor Destroy; override;
    procedure Close;
    function UpdateInput(event: TSDL_Event): Boolean; override;
    property OnAxisMove: TSDLJoyAxisEvent read FOnAxisMove write FOnAxisMove;
    property OnBallMove: TSDLJoyBallEvent read FOnBallMove write FOnBallMove;
    property OnHatMove: TSDLJoyHatEvent read FOnHatMove write FOnHatMove;
    property OnButtonDown: TSDLJoyButtonEvent read FOnButtonDown write FOnButtonDown;
    property OnButtonUp: TSDLJoyButtonEvent read FOnButtonUp write FOnButtonUp;
  end;

  TSDLJoySticks = class
  private
    FNumOfJoySticks: Integer;
    FJoyStickList: TList;
  public
    constructor Create;
    destructor Destroy; override;
    function UpdateInput(event: TSDL_Event): Boolean;
    property NumOfJoySticks: Integer read FNumOfJoySticks;
    property JoyStickList: TList read FJoyStickList;
  end;

  TSDLInputManager = class
  private
    FKeyBoard: TSDLKeyBoard;
    FMouse: TSDLMouse;
    FJoyStick: TSDLJoySticks;
  public
    constructor Create(InitInputs: TSDLInputTypes);
    destructor Destroy; override;
    function UpdateInputs(event: TSDL_Event): Boolean;
    property KeyBoard: TSDLKeyBoard read FKeyBoard write FKeyBoard;
    property Mouse: TSDLMouse read FMouse write FMouse;
    property JoyStick: TSDLJoySticks read FJoyStick write FJoyStick;
  end;

implementation

{ TSDLCustomInput }

constructor TSDLCustomInput.Create;
begin
  inherited Create;
  FActive := True;
end;

{ TSDLJoySticks }

constructor TSDLJoySticks.Create;
var
  i: Integer;
begin
  inherited Create;
  if SDL_WasInit(SDL_INIT_JOYSTICK) = 0 then
    SDL_InitSubSystem(SDL_INIT_JOYSTICK);
  FNumOfJoySticks := SDL_NumJoysticks;
  FJoyStickList := TList.Create;
  for i := 0 to FNumOfJoySticks - 1 do
    FJoyStickList.Add(TSDLJoyStick.Create(i));
end;

destructor TSDLJoySticks.Destroy;
var
  i: Integer;
begin
  if FJoyStickList.Count > 0 then
    for i := 0 to FJoyStickList.Count - 1 do
      TObject(FJoyStickList[i]).Free;
  FJoyStickList.Free;
  SDL_QuitSubSystem(SDL_INIT_JOYSTICK);
  inherited Destroy;
end;

function TSDLJoySticks.UpdateInput(event: TSDL_Event): Boolean;
var
  i: Integer;
begin
  Result := False;
  if FJoyStickList.Count > 0 then
    for i := 0 to FJoyStickList.Count - 1 do
      TSDLJoyStick(FJoyStickList[i]).UpdateInput(event);
end;

{ TSDLKeyBoard }

procedure TSDLKeyBoard.DoKeyDown(KeySym: PSDL_KeySym);
begin
  if Assigned(FOnKeyDown) then
    FOnKeyDown(KeySym^.sym, KeySym^.modifier, KeySym^.unicode);
end;

procedure TSDLKeyBoard.DoKeyUp(KeySym: PSDL_KeySym);
begin
  if Assigned(FOnKeyUp) then
    FOnKeyUp(KeySym^.sym, KeySym^.modifier, KeySym^.unicode);
end;

function TSDLKeyBoard.UpdateInput(event: TSDL_Event): Boolean;
begin
  Result := False;
  if FActive then
  begin
    case event.type_ of
      SDL_KEYDOWN:
        begin
          DoKeyDown(@event.key.keysym);
          Result := True;
        end;
      SDL_KEYUP:
        begin
          DoKeyUp(@event.key.keysym);
          Result := True;
        end;
    end;
  end;
end;

{ TSDLMouse }

destructor TSDLMouse.Destroy;
begin
  inherited Destroy;
end;

procedure TSDLMouse.DoMouseDown(event: TSDL_Event);
var
  pt: TPoint;
begin
  FDragging := True;
  if Assigned(FOnMouseDown) then
  begin
    pt.x := event.button.x;
    pt.y := event.button.y;
    FOnMouseDown(event.button.button, SDL_GetModState, pt);
  end;
end;

procedure TSDLMouse.DoMouseMove(event: TSDL_Event);
var
  curPos, relPos: TPoint;
begin
  if Assigned(FOnMouseMove) then
  begin
    curPos.x := event.motion.x;
    curPos.y := event.motion.y;
    relPos.x := event.motion.xrel;
    relPos.y := event.motion.yrel;
    FOnMouseMove(SDL_GetModState, curPos, relPos);
  end;
end;

procedure TSDLMouse.DoMouseUp(event: TSDL_Event);
var
  pt: TPoint;
begin
  FDragging := False;
  if Assigned(FOnMouseUp) then
  begin
    pt.x := event.button.x;
    pt.y := event.button.y;
    FOnMouseUp(event.button.button, SDL_GetModState, pt);
  end;
end;

procedure TSDLMouse.DoMouseWheelScroll(event: TSDL_Event);
var
  pt: TPoint;
begin
  if Assigned(FOnMouseWheel) then
  begin
    pt.x := event.button.x;
    pt.y := event.button.y;
    if event.button.button = SDL_BUTTON_WHEELUP then
      FOnMouseWheel(SDL_BUTTON_WHEELUP, SDL_GetModState, pt)
    else
      FOnMouseWheel(SDL_BUTTON_WHEELDOWN, SDL_GetModState, pt);
  end;
end;

function TSDLMouse.GetMousePosition: TPoint;
begin
  SDL_PumpEvents;
  SDL_GetMouseState(FMousePos.x, FMousePos.y);
  Result := FMousePos;
end;

procedure TSDLMouse.SetMousePosition(const Value: TPoint);
begin
  SDL_WarpMouse(Value.x, Value.y);
end;

function TSDLMouse.UpdateInput(event: TSDL_Event): Boolean;
begin
  Result := False;
  if FActive then
  begin
    case event.type_ of
      SDL_MOUSEMOTION:
        begin
          DoMouseMove(event);
          Result := True;
        end;
      SDL_MOUSEBUTTONDOWN:
        begin
          if (event.button.button = SDL_BUTTON_WHEELUP) or (event.button.button = SDL_BUTTON_WHEELDOWN) then
            DoMouseWheelScroll(event)
          else
            DoMouseDown(event);
          Result := True;
        end;
      SDL_MOUSEBUTTONUP:
        begin
          DoMouseUp(event);
          Result := True;
        end;
    end;
  end;
end;

{ TSDLInputManager }

constructor TSDLInputManager.Create(InitInputs: TSDLInputTypes);
begin
  inherited Create;
  if itJoystick in InitInputs then
    FJoyStick := TSDLJoySticks.Create;
  if itKeyBoard in InitInputs then
    FKeyBoard := TSDLKeyBoard.Create;
  if itMouse in InitInputs then
    FMouse := TSDLMouse.Create;
end;

destructor TSDLInputManager.Destroy;
begin
  if FJoyStick <> nil then
    FreeAndNil(FJoyStick);
  if FKeyBoard <> nil then
    FreeAndNil(FKeyBoard);
  if FMouse <> nil then
    FreeAndNil(FMouse);
  inherited Destroy;
end;

function TSDLInputManager.UpdateInputs(event: TSDL_Event): Boolean;
begin
  Result := False;
  if FJoyStick <> nil then
    Result := FJoyStick.UpdateInput(event);
  if FKeyBoard <> nil then
    Result := FKeyBoard.UpdateInput(event);
  if FMouse <> nil then
    Result := FMouse.UpdateInput(event);
end;

{ TSDLJoyStick }

constructor TSDLJoyStick.Create(Index: Integer);
begin
  inherited Create;
  FJoystick := nil;
  FIndex := Index;
end;

destructor TSDLJoyStick.Destroy;
begin
  if FJoystick <> nil then
    Close;
  inherited Destroy;
end;

procedure TSDLJoyStick.Close;
begin
  SDL_JoystickClose(FJoystick);
  FJoystick := nil;
end;

procedure TSDLJoyStick.DoAxisMove(event: TSDL_Event);
begin
  if Assigned(FOnAxisMove) then
    FOnAxisMove(event.jaxis.which, event.jaxis.axis, event.jaxis.value);
end;

procedure TSDLJoyStick.DoBallMove(event: TSDL_Event);
var
  pt: TPoint;
begin
  if Assigned(FOnBallMove) then
  begin
    pt.x := event.jball.xrel;
    pt.y := event.jball.yrel;
    FOnBallMove(event.jball.which, event.jball.ball, pt);
  end;
end;

procedure TSDLJoyStick.DoButtonDown(event: TSDL_Event);
begin
  if Assigned(FOnButtonDown) and (event.jbutton.state = SDL_PRESSED) then
    FOnButtonDown(event.jbutton.which, event.jbutton.button, event.jbutton.state);
end;

procedure TSDLJoyStick.DoButtonUp(event: TSDL_Event);
begin
  if Assigned(FOnButtonUp) and (event.jbutton.state = SDL_RELEASED) then
    FOnButtonUp(event.jbutton.which, event.jbutton.button, event.jbutton.state);
end;

procedure TSDLJoyStick.DoHatMove(event: TSDL_Event);
begin
  if Assigned(FOnHatMove) then
    FOnHatMove(event.jhat.which, event.jhat.hat, event.jhat.value);
end;

function TSDLJoyStick.UpdateInput(event: TSDL_Event): Boolean;
begin
  Result := False;
  if FActive then
  begin
    case event.type_ of
      SDL_JOYAXISMOTION:
        begin
          DoAxisMove(event);
          Result := True;
        end;
      SDL_JOYBALLMOTION:
        begin
          DoBallMove(event);
          Result := True;
        end;
      SDL_JOYHATMOTION:
        begin
          DoHatMove(event);
          Result := True;
        end;
      SDL_JOYBUTTONDOWN:
        begin
          DoButtonDown(event);
          Result := True;
        end;
      SDL_JOYBUTTONUP:
        begin
          DoButtonUp(event);
          Result := True;
        end;
    end;
  end;
end;

end.
