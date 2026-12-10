unit Trigger_Class;

{$mode delphi}

interface

uses
  SysUtils, Support_Stream, Code_Main;

type
  CTrigger = class
  public
    name: string;
    condition: string;
    code: CCode;
    constname: string;
    moment: Integer; // 0 = Step, 1 = Begin Step, 2 = End Step
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function LoadFromStream(s: CStream): Boolean;
    function Compile: Boolean;
  end;

implementation

uses
  Code_Error;

constructor CTrigger.Create;
begin
  inherited Create;
  code := nil;
  Clear;
end;

destructor CTrigger.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure CTrigger.Clear;
begin
  if code <> nil then
    code.Free;
  code := nil;
  name := '';
  condition := '';
  moment := 1;
  constname := '';
end;

function CTrigger.LoadFromStream(s: CStream): Boolean;
begin
  Result := False;
  Clear;
  if s.ReadInteger = 800 then
  begin
    name := s.ReadString;
    condition := s.ReadString;
    moment := s.ReadInteger;
    constname := s.ReadString;
    Result := True;
  end;
end;

function CTrigger.Compile: Boolean;
begin
  Result := False;
  if code <> nil then
    FreeAndNil(code);
  code := CCode.Create(condition, True);
  if code.Compile then
    Result := True
  else
    Error_Show('COMPILATION ERROR in condition of trigger ' + name + #13 + Code_Error_String, True);
end;

end.
