unit Timeline_Class;

{$mode delphi}

interface

uses
  SysUtils, Event_Class, Support_Stream;

type
  CTimeLine = class
  public
    events: array of CEvent;
    steps: array of Integer;
    numb: Integer;
    constructor Create;
    destructor Destroy; override;
    function GetEvent(ind: Integer): CEvent;
    function GetStep(ind: Integer): Integer;
    procedure Clear;
    function LoadFromStream(s: CStream): Boolean;
    function Compile: Boolean;
    function Find(step: Integer): Integer;
    function FindLarger(step: Real): Integer;
    function FindSmaller(step: Real): Integer;
    procedure AddMoment(step: Integer);
    procedure DeleteMoment(step: Integer);
  end;

implementation

uses
  Run_Global;

function CTimeLine.GetEvent(ind: Integer): CEvent;
begin
  Result := nil;
  if (ind >= 0) and (ind < numb) then
    Result := events[ind];
end;

function CTimeLine.GetStep(ind: Integer): Integer;
begin
  Result := 0;
  if (ind >= 0) and (ind < numb) then
    Result := steps[ind];
end;

constructor CTimeLine.Create;
begin
  inherited Create;
  numb := 0;
  Clear;
end;

destructor CTimeLine.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure CTimeLine.Clear;
var
  i: Integer;
begin
  for i := 0 to numb - 1 do
    events[i].Free;
  SetLength(events, 0);
  SetLength(steps, 0);
  numb := 0;
end;

function CTimeLine.LoadFromStream(s: CStream): Boolean;
var
  i: Integer;
begin
  Result := False;
  Clear;
  if s.ReadInteger = 500 then
  begin
    numb := s.ReadInteger;
    SetLength(events, numb);
    SetLength(steps, numb);
    for i := 0 to numb - 1 do
    begin
      steps[i] := s.ReadInteger;
      events[i] := CEvent.Create;
      events[i].LoadFromStream(s);
    end;
    Result := True;
  end;
end;

function CTimeLine.Compile: Boolean;
var
  i: Integer;
begin
  Result := False;
  Current_Event_Type := 100000;
  for i := 0 to numb - 1 do
  begin
    Current_Event_Number := steps[i];
    if not events[i].Compile then
      Exit;
  end;
  Result := True;
end;

function CTimeLine.Find(step: Integer): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to numb - 1 do
  begin
    if steps[i] = step then
    begin
      Result := i;
      Exit;
    end;
  end;
end;

function CTimeLine.FindLarger(step: Real): Integer;
var
  i: Integer;
begin
  if numb = 0 then
  begin
    Result := -1;
    Exit;
  end;
  if step > steps[numb - 1] then
  begin
    Result := numb;
    Exit;
  end;
  for i := 0 to numb - 1 do
  begin
    if step <= steps[i] then
    begin
      Result := i;
      Exit;
    end;
  end;
  Result := numb;
end;

function CTimeLine.FindSmaller(step: Real): Integer;
var
  i: Integer;
begin
  if (numb = 0) or (step < steps[0]) then
  begin
    Result := -1;
    Exit;
  end;
  for i := numb - 1 downto 0 do
  begin
    if step >= steps[i] then
    begin
      Result := i;
      Exit;
    end;
  end;
  Result := -1;
end;

procedure CTimeLine.AddMoment(step: Integer);
var
  pos, i: Integer;
begin
  pos := numb;
  for i := 0 to numb - 1 do
  begin
    if steps[i] >= step then
    begin
      pos := i;
      Break;
    end;
  end;
  if (pos < numb) and (steps[pos] = step) then
    Exit;
  Inc(numb);
  SetLength(events, numb);
  SetLength(steps, numb);
  for i := numb - 1 downto pos + 1 do
  begin
    steps[i] := steps[i - 1];
    events[i] := events[i - 1];
  end;
  steps[pos] := step;
  events[pos] := CEvent.Create;
end;

procedure CTimeLine.DeleteMoment(step: Integer);
var
  pos, i: Integer;
begin
  if numb = 0 then Exit;
  pos := numb - 1;
  for i := 0 to numb - 1 do
  begin
    if steps[i] >= step then
    begin
      pos := i;
      Break;
    end;
  end;
  if steps[pos] = step then
  begin
    events[pos].Free;
    Dec(numb);
    for i := pos to numb - 1 do
    begin
      steps[i] := steps[i + 1];
      events[i] := events[i + 1];
    end;
  end;
end;

end.
