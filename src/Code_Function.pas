unit Code_Function;

{$mode delphi}

interface

uses
  SysUtils, Code_Main, Instance_Class;

type
  TRoutine = function(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

  RFunction = record
    name: string[64];
    func: TRoutine;
    numb: Integer;
    reg: Boolean;
  end;

var
  The_Functions: array of RFunction = nil;
  The_Numb: Integer = 0;

procedure Function_Add(name: string; func: TRoutine; numb: Integer; reg: Boolean);
function Function_GetArguments(ind: Integer): Integer;
function Code_Function_Find(name: string; var ind: Integer): Boolean;

implementation

uses
  Script_Main, Extension_Main;

procedure Function_Add(name: string; func: TRoutine; numb: Integer; reg: Boolean);
begin
  if Length(The_Functions) <= The_Numb then
    SetLength(The_Functions, The_Numb + 10);
  The_Functions[The_Numb].name := name;
  The_Functions[The_Numb].func := func;
  The_Functions[The_Numb].numb := numb;
  The_Functions[The_Numb].reg := reg;
  Inc(The_Numb);
end;

function Function_GetArguments(ind: Integer): Integer;
begin
  if ind >= 500000 then
    Result := Extension_Function_GetArguments(ind - 500000)
  else if ind >= 100000 then
    Result := -1
  else if (ind >= 0) and (ind < The_Numb) then
    Result := The_Functions[ind].numb
  else
    Result := -100;
end;

function Code_Function_Find(name: string; var ind: Integer): Boolean;
var
  i: Integer;
begin
  Result := True;
  ind := Script_Find(name) + 100000;
  if ind >= 100000 then Exit;

  ind := Extension_Function_GetID(name) + 500000;
  if ind >= 500000 then Exit;

  ind := -1;
  for i := 0 to The_Numb - 1 do
  begin
    if The_Functions[i].name = name then
    begin
      ind := i;
      Exit;
    end;
  end;
  Result := False;
end;

end.
