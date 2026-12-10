unit Trigger_Main;

{$mode delphi}

interface

uses
  SysUtils, Support_Stream, Trigger_Class;

procedure Trigger_Clear;
function Trigger_Load(s: CStream): Boolean;
function Trigger_Prepare: Boolean;
function Trigger_Number: Integer;
function Trigger_Exists(ind: Integer): Boolean;
function Trigger_Data(ind: Integer): CTrigger;
function Trigger_Name(ind: Integer): string;
function Trigger_Find(name: string): Integer;

implementation

var
  Triggers: array of CTrigger;
  Trigger_Numb: Integer = 0;

procedure Trigger_Clear;
var
  i: Integer;
begin
  for i := 0 to Trigger_Numb - 1 do
    Triggers[i].Free;
  SetLength(Triggers, 0);
  Trigger_Numb := 0;
end;

function Trigger_Load(s: CStream): Boolean;
var
  i: Integer;
  sc: CStream;
begin
  Result := False;
  Trigger_Clear;
  if s.ReadInteger = 800 then
  begin
    Trigger_Numb := s.ReadInteger;
    SetLength(Triggers, Trigger_Numb);
    for i := 0 to Trigger_Numb - 1 do
    begin
      sc := s.ReadStreamC;
      try
        Triggers[i] := nil;
        if sc.ReadBoolean then
        begin
          Triggers[i] := CTrigger.Create;
          if not Triggers[i].LoadFromStream(sc) then
            Exit;
        end;
      finally
        sc.Free;
      end;
    end;
    Result := True;
  end;
end;

function Trigger_Prepare: Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to Trigger_Numb - 1 do
  begin
    if Triggers[i] <> nil then
    begin
      if not Triggers[i].Compile then
        Exit;
    end;
  end;
  Result := True;
end;

function Trigger_Number: Integer;
begin
  Result := Trigger_Numb;
end;

function Trigger_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < Trigger_Numb) and (Triggers[ind] <> nil);
end;

function Trigger_Data(ind: Integer): CTrigger;
begin
  Result := nil;
  if (ind >= 0) and (ind < Trigger_Numb) then
    Result := Triggers[ind];
end;

function Trigger_Name(ind: Integer): string;
var
  tr: CTrigger;
begin
  tr := Trigger_Data(ind);
  if tr <> nil then
    Result := tr.name
  else
    Result := '<Deleted>';
end;

function Trigger_Find(name: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  if name = '' then
    Exit;
  for i := 0 to Trigger_Numb - 1 do
  begin
    if (Triggers[i] <> nil) and (Triggers[i].constname = name) then
    begin
      Result := i;
      Exit;
    end;
  end;
end;

finalization
  Trigger_Clear;

end.
