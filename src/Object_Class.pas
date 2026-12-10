unit Object_Class;

{$mode delphi}

interface

uses
  SysUtils, Event_Class, Support_Stream;

type
  CObject = class
  public
    sprite_index: Integer;
    solid: Boolean;
    visible: Boolean;
    depth: Integer;
    persistent: Boolean;
    parent: Integer;
    mask: Integer;
    events: array[0..11] of array of CEvent;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function CreateEvent(evtype, evnumb: Integer): CEvent;
    function LoadFromStream(s: CStream): Boolean;
    function Compile: Boolean;
    function GetEventDirect(evtype, evnumb: Integer): CEvent;
    function HasEventDirect(evtype: Integer): Boolean;
    function GetEventRecursive(evtype, evnumb: Integer): CEvent;
    function HasEventRecursive(evtype: Integer): Boolean;
    function IsDecendentOf(par: Integer): Boolean;
  end;

implementation

uses
  Object_Main, Run_Global, logger;

constructor CObject.Create;
var
  i: Integer;
begin
  inherited Create;
  for i := 0 to 11 do
    SetLength(events[i], 0);
  Clear;
end;

destructor CObject.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure CObject.Clear;
var
  i, j: Integer;
begin
  sprite_index := -1;
  solid := False;
  visible := True;
  depth := 0;
  persistent := False;
  parent := -1;
  mask := -1;
  for i := 0 to 11 do
  begin
    for j := 0 to Length(events[i]) - 1 do
    begin
      events[i][j].Free;
      events[i][j] := nil;
    end;
    SetLength(events[i], 0);
  end;
end;

function CObject.CreateEvent(evtype, evnumb: Integer): CEvent;
var
  oldLen, i: Integer;
begin
  Result := nil;
  if (evtype >= 0) and (evtype <= 11) and (evnumb >= 0) then
  begin
    if Length(events[evtype]) <= evnumb then
    begin
      oldLen := Length(events[evtype]);
      SetLength(events[evtype], evnumb + 1);
      for i := oldLen to evnumb do
        events[evtype][i] := CEvent.Create;
    end;
    Result := events[evtype][evnumb];
  end;
end;

function CObject.LoadFromStream(s: CStream): Boolean;
var
  ver, maxType, evtype, evnumb: Integer;
  ev: CEvent;
begin
  Result := False;
  Clear;
  ver := s.ReadInteger;
  if (ver = 400) or (ver = 430) then
  begin
    sprite_index := s.ReadInteger;
    solid := s.ReadBoolean;
    visible := s.ReadBoolean;
    depth := s.ReadInteger;
    persistent := s.ReadBoolean;
    parent := s.ReadInteger;
    mask := s.ReadInteger;
    if ver = 400 then
      maxType := 8
    else
      maxType := s.ReadInteger;
    for evtype := 0 to maxType do
    begin
      repeat
        evnumb := s.ReadInteger;
        if evnumb >= 0 then
        begin
          ev := CreateEvent(evtype, evnumb);
          ev.LoadFromStream(s);
        end;
      until evnumb < 0;
    end;
    Result := True;
  end
  else
  begin
    Log.LogError('INVALID Version No. : ' + IntToStr(ver), 'CObject.LoadFromStream');
  end;
end;

function CObject.Compile: Boolean;
var
  evtype, evnumb: Integer;
begin
  Result := False;
  for evtype := 0 to 11 do
  begin
    Current_Event_Type := evtype;
    for evnumb := 0 to Length(events[evtype]) - 1 do
    begin
      Current_Event_Number := evnumb;
      if not events[evtype][evnumb].Compile then
        Exit;
    end;
  end;
  Result := True;
end;

function CObject.GetEventDirect(evtype, evnumb: Integer): CEvent;
begin
  Result := nil;
  if (evtype >= 0) and (evtype <= 11) and (evnumb >= 0) and (evnumb < Length(events[evtype])) then
  begin
    Result := events[evtype][evnumb];
    if (Result <> nil) and (Result.numb = 0) then
      Result := nil;
  end;
end;

function CObject.HasEventDirect(evtype: Integer): Boolean;
var
  i: Integer;
begin
  Result := False;
  if (evtype >= 0) and (evtype <= 11) then
  begin
    for i := 0 to Length(events[evtype]) - 1 do
    begin
      if (events[evtype][i] <> nil) and (events[evtype][i].numb > 0) then
      begin
        Result := True;
        Exit;
      end;
    end;
  end;
end;

function CObject.GetEventRecursive(evtype, evnumb: Integer): CEvent;
var
  obj: CObject;
  colObj: Integer;
begin
  Result := nil;
  obj := Self;
  while obj <> nil do
  begin
    Result := obj.GetEventDirect(evtype, evnumb);
    if Result <> nil then Exit;
    if (obj.parent < 0) or (not Object_Exists(obj.parent)) then Break;
    obj := Object_Data(obj.parent);
  end;
  if (evtype = 4) and Object_Exists(evnumb) then
  begin
    colObj := evnumb;
    while True do
    begin
      colObj := Object_Data(colObj).parent;
      if (colObj < 0) or (not Object_Exists(colObj)) then Break;
      obj := Self;
      while obj <> nil do
      begin
        Result := obj.GetEventDirect(4, colObj);
        if Result <> nil then Exit;
        if (obj.parent < 0) or (not Object_Exists(obj.parent)) then Break;
        obj := Object_Data(obj.parent);
      end;
    end;
  end;
end;

function CObject.HasEventRecursive(evtype: Integer): Boolean;
var
  obj: CObject;
begin
  Result := False;
  obj := Self;
  while obj <> nil do
  begin
    Result := obj.HasEventDirect(evtype);
    if Result or (obj.parent < 0) or (not Object_Exists(obj.parent)) then Break;
    obj := Object_Data(obj.parent);
  end;
end;

function CObject.IsDecendentOf(par: Integer): Boolean;
var
  obj: CObject;
begin
  Result := False;
  obj := Self;
  while True do
  begin
    if obj.parent < 0 then Exit;
    if obj.parent = par then
    begin
      Result := True;
      Exit;
    end;
    if not Object_Exists(obj.parent) then Exit;
    obj := Object_Data(obj.parent);
  end;
end;

end.
