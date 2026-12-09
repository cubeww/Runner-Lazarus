unit Event_Class;

{$mode delphi}

interface

uses
  SysUtils, Action_Class, Support_Stream;

type
  CEvent = class
  public
    actions: array of CAction;
    numb: Integer;
    constructor Create;
    destructor Destroy; override;
    function GetAction(ind: Integer): CAction;
    procedure AddCodeAction(codeStr: string);
    procedure Clear;
    function LoadFromStream(s: CStream): Boolean;
    function Compile: Boolean;
  end;

implementation

uses
  Run_Global;

function CEvent.GetAction(ind: Integer): CAction;
begin
  Result := nil;
  if (ind >= 0) and (ind < numb) then
    Result := actions[ind];
end;

constructor CEvent.Create;
begin
  inherited Create;
  SetLength(actions, 0);
  numb := 0;
  Clear;
end;

destructor CEvent.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure CEvent.AddCodeAction(codeStr: string);
begin
  if Length(actions) <= numb then
    SetLength(actions, numb + 5);
  Inc(numb);
  actions[numb - 1] := CAction.CreateCode(codeStr);
end;

procedure CEvent.Clear;
var
  i: Integer;
begin
  for i := 0 to numb - 1 do
  begin
    actions[i].Free;
    actions[i] := nil;
  end;
  SetLength(actions, 0);
  numb := 0;
end;

function CEvent.LoadFromStream(s: CStream): Boolean;
var
  n, i: Integer;
begin
  Result := False;
  Clear;
  if s.ReadInteger = 400 then
  begin
    n := s.ReadInteger;
    for i := 0 to n - 1 do
    begin
      if Length(actions) <= numb then
        SetLength(actions, numb + 5);
      Inc(numb);
      actions[numb - 1] := CAction.Create(0);
      actions[numb - 1].LoadFromStream(s);
    end;
    Result := True;
  end;
end;

function CEvent.Compile: Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to numb - 1 do
  begin
    Current_Action_Index := i;
    if not actions[i].Compile then
      Exit;
  end;
  Result := True;
end;

end.
