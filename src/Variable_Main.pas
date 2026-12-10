unit Variable_Main;

{$mode delphi}

interface

uses
  SysUtils, Code_Main, Variable_Class, Support_Stream, Instance_Class;

type
  TGetVarRoutine = function(inst: CInstance; ind: Integer; var val: RValue): Boolean;
  TSetVarRoutine = function(inst: CInstance; ind: Integer; val: RValue): Boolean;
  TGetVariable = TGetVarRoutine;
  TSetVariable = TSetVarRoutine;

  RBuiltInVariable = record
    name: string[64];
    getroutine: TGetVarRoutine;
    setroutine: TSetVarRoutine;
    canwrite: Boolean;
  end;

var
  Variable_Global: CVariableList = nil;
  BuiltIn_Variables: array[0..500] of RBuiltInVariable;
  BuiltIn_Numb: Integer = 0;

procedure Variable_Global_Init;
procedure Variable_Global_Declare(ind: Integer);
function Variable_Global_Declared(ind: Integer): Boolean;
procedure Variable_Global_SetVar(ind, arrind: Integer; val: RValue);
function Variable_Global_GetVar(ind, arrind: Integer; var val: RValue): Boolean;
procedure Variable_Global_SaveToStream(s: CStream);
procedure Variable_Global_LoadFromStream(s: CStream);

function Variable_BuiltIn_Add(name: string; getr: TGetVarRoutine; setr: TSetVarRoutine; canw: Boolean): Integer;
function Variable_BuiltIn_Find(name: string): Integer;
function Variable_BuiltIn_Find_Name(ind: Integer): string;

function Variable_GetValue_Direct(inst: CInstance; ind, arrind: Integer; var val: RValue): Boolean;
function Variable_SetValue_Direct(inst: CInstance; ind, arrind: Integer; val: RValue): Boolean;
function Variable_GetValue(id, ind, arrind: Integer; var val: RValue): Boolean;
function Variable_SetValue(id, ind, arrind: Integer; val: RValue): Boolean;

implementation

uses
  Dialogs, Run_Global, Room_Class;

var
  globdecl: array of Boolean;
  lastind1: Integer = 0;
  lastind2: Integer = 0;

procedure Variable_Global_Init;
var
  i: Integer;
begin
  if Variable_Global <> nil then
    Variable_Global.Free;
  Variable_Global := CVariableList.Create;
  SetLength(globdecl, 10000);
  for i := 0 to Length(globdecl) - 1 do
    globdecl[i] := False;
end;

procedure Variable_Global_Declare(ind: Integer);
var
  idx, oldlen, i: Integer;
begin
  idx := ind - 100000;
  if idx < 0 then
    Exit;
  if idx >= Length(globdecl) then
  begin
    oldlen := Length(globdecl);
    SetLength(globdecl, idx + 1000);
    for i := oldlen to Length(globdecl) - 1 do
      globdecl[i] := False;
  end;
  globdecl[idx] := True;
  Variable_Global.Init(ind);
end;

function Variable_Global_Declared(ind: Integer): Boolean;
var
  idx: Integer;
begin
  Result := False;
  idx := ind - 100000;
  if (idx >= 0) and (idx < Length(globdecl)) then
    Result := globdecl[idx];
end;

procedure Variable_Global_SetVar(ind, arrind: Integer; val: RValue);
begin
  Variable_Global.SetVar(ind, arrind, val);
end;

function Variable_Global_GetVar(ind, arrind: Integer; var val: RValue): Boolean;
begin
  Result := Variable_Global.GetVar(ind, arrind, val);
end;

procedure Variable_Global_SaveToStream(s: CStream);
var
  i: Integer;
begin
  s.WriteInteger(700);
  Variable_Global.SaveToStream(s);
  s.WriteInteger(Length(globdecl));
  for i := 0 to Length(globdecl) - 1 do
    s.WriteBoolean(globdecl[i]);
end;

procedure Variable_Global_LoadFromStream(s: CStream);
var
  n, i: Integer;
begin
  if s.ReadInteger = 700 then
  begin
    Variable_Global.LoadFromStream(s);
    n := s.ReadInteger;
    SetLength(globdecl, n);
    for i := 0 to n - 1 do
      globdecl[i] := s.ReadBoolean;
  end;
end;

function Variable_BuiltIn_Add(name: string; getr: TGetVarRoutine; setr: TSetVarRoutine; canw: Boolean): Integer;
begin
  Result := -1;
  if BuiltIn_Numb = 500 then
  begin
    ShowMessage('INTERNAL ERROR: Adding too many variables');
    Exit;
  end;
  Inc(BuiltIn_Numb);
  BuiltIn_Variables[BuiltIn_Numb - 1].name := name;
  BuiltIn_Variables[BuiltIn_Numb - 1].getroutine := getr;
  BuiltIn_Variables[BuiltIn_Numb - 1].setroutine := setr;
  BuiltIn_Variables[BuiltIn_Numb - 1].canwrite := canw;
  Result := BuiltIn_Numb - 1;
end;

function Variable_BuiltIn_Find(name: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to BuiltIn_Numb - 1 do
  begin
    if BuiltIn_Variables[i].name = name then
    begin
      Result := i;
      Exit;
    end;
  end;
end;

function Variable_BuiltIn_Find_Name(ind: Integer): string;
begin
  if (ind >= 0) and (ind < BuiltIn_Numb) then
    Result := BuiltIn_Variables[ind].name
  else
    Result := '<unknown built-in variable>';
end;

function Variable_GetValue_Direct(inst: CInstance; ind, arrind: Integer; var val: RValue): Boolean;
begin
  if ind < 10000 then
    Result := BuiltIn_Variables[ind].getroutine(inst, arrind, val)
  else
    Result := inst.i_vars.GetVar(ind, arrind, val);
end;

function Variable_SetValue_Direct(inst: CInstance; ind, arrind: Integer; val: RValue): Boolean;
begin
  if ind < 10000 then
  begin
    if not BuiltIn_Variables[ind].canwrite then
      Result := False
    else
      Result := BuiltIn_Variables[ind].setroutine(inst, arrind, val);
  end
  else
  begin
    Result := True;
    inst.i_vars.SetVar(ind, arrind, val);
  end;
end;

function Variable_GetValue(id, ind, arrind: Integer; var val: RValue): Boolean;
var
  i: Integer;
  inst: CInstance;
begin
  Result := False;
  if id = -3 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      inst := Run_Room.GetInstance(i);
      if not inst.i_marked then
      begin
        Result := Variable_GetValue_Direct(inst, ind, arrind, val);
        Exit;
      end;
    end;
  end
  else if id < 0 then
  begin
    Result := False;
    Exit;
  end
  else if id < 100000 then
  begin
    for i := 0 to Run_Room.Obj_Number_Recursive(id) - 1 do
    begin
      inst := Run_Room.Obj_Instance_Recursive(id, i);
      if not inst.i_marked then
      begin
        Result := Variable_GetValue_Direct(inst, ind, arrind, val);
        Exit;
      end;
    end;
  end
  else
  begin
    inst := nil;
    if (lastind1 < Run_Room.r_inumb) and
       (Run_Room.GetInstance(lastind1).i_id = id) and
       (not Run_Room.GetInstance(lastind1).i_marked) then
    begin
      inst := Run_Room.GetInstance(lastind1);
    end
    else if (lastind2 < Run_Room.r_inumb) and
            (Run_Room.GetInstance(lastind2).i_id = id) and
            (not Run_Room.GetInstance(lastind2).i_marked) then
    begin
      inst := Run_Room.GetInstance(lastind2);
    end
    else
    begin
      lastind2 := lastind1;
      for i := Run_Room.r_inumb - 1 downto 0 do
      begin
        inst := Run_Room.GetInstance(i);
        if inst.i_id = id then
        begin
          lastind1 := i;
          Break;
        end;
        inst := nil;
      end;
    end;
    if (inst <> nil) and (not inst.i_marked) then
      Result := Variable_GetValue_Direct(inst, ind, arrind, val);
  end;
end;

function Variable_SetValue(id, ind, arrind: Integer; val: RValue): Boolean;
var
  i: Integer;
  inst: CInstance;
begin
  Result := True;
  if id = -3 then
  begin
    for i := 0 to Run_Room.r_inumb - 1 do
    begin
      inst := Run_Room.GetInstance(i);
      if not inst.i_marked then
        Result := Variable_SetValue_Direct(inst, ind, arrind, val);
    end;
  end
  else if id < 0 then
  begin
    Result := False;
    Exit;
  end
  else if id < 100000 then
  begin
    for i := 0 to Run_Room.Obj_Number_Recursive(id) - 1 do
    begin
      inst := Run_Room.Obj_Instance_Recursive(id, i);
      if not inst.i_marked then
        Result := Variable_SetValue_Direct(inst, ind, arrind, val);
    end;
  end
  else
  begin
    inst := nil;
    if (lastind1 < Run_Room.r_inumb) and
       (Run_Room.GetInstance(lastind1).i_id = id) then
    begin
      inst := Run_Room.GetInstance(lastind1);
    end
    else if (lastind2 < Run_Room.r_inumb) and
            (Run_Room.GetInstance(lastind2).i_id = id) then
    begin
      inst := Run_Room.GetInstance(lastind2);
    end
    else
    begin
      lastind2 := lastind1;
      for i := Run_Room.r_inumb - 1 downto 0 do
      begin
        inst := Run_Room.GetInstance(i);
        if inst.i_id = id then
        begin
          lastind1 := i;
          Break;
        end;
        inst := nil;
      end;
    end;
    if (inst <> nil) and (not inst.i_marked) then
      Result := Variable_SetValue_Direct(inst, ind, arrind, val);
  end;
end;

initialization
  Variable_Global_Init;

end.
