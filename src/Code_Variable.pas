unit Code_Variable;

{$mode delphi}

interface

uses
  SysUtils;

function Variable_FindName(name: string): Integer;
function Variable_GetName(ind: Integer): string;
function Code_Variable_Find(name: string): Integer;
function Code_Variable_Find_Name(ind: Integer): string;

implementation

uses
  Variable_Main;

var
  VarNames: array of string;
  VarNumb: Integer = 0;

function Variable_FindName(name: string): Integer;
var
  i: Integer;
begin
  for i := 0 to VarNumb - 1 do
  begin
    if VarNames[i] = name then
    begin
      Result := i + 100000;
      Exit;
    end;
  end;

  if Length(VarNames) <= VarNumb then
    SetLength(VarNames, VarNumb + 5);
  Inc(VarNumb);
  VarNames[VarNumb - 1] := name;
  Result := VarNumb - 1 + 100000;
end;

function Variable_GetName(ind: Integer): string;
begin
  Result := '<unknown variable>';
  Dec(ind, 100000);
  if (ind >= 0) and (ind < VarNumb) then
    Result := VarNames[ind];
end;

function Code_Variable_Find(name: string): Integer;
begin
  Result := Variable_Builtin_Find(name);
  if Result < 0 then
    Result := Variable_FindName(name);
end;

function Code_Variable_Find_Name(ind: Integer): string;
begin
  if ind < 100000 then
    Result := Variable_Builtin_Find_Name(ind)
  else
    Result := Variable_GetName(ind);
end;

end.
