unit Code_Exec;

{$mode delphi}

interface

uses
  Code_Main, Instance_Class;

function Code_Execute(inst, other: CInstance; code: CCode; var res: RValue): Boolean;
function Code_Execute_Special(inst, other: CInstance; code: CCode; var res: RValue): Boolean;

implementation

uses
  SysUtils, Code_Function, Code_Operator, Code_Variable, Code_Error,
  Variable_Class, Variable_Main, Option_Main,
  Script_Main, Extension_Main, Room_Class, Run_Global;

type
  REnv = record
    inst: CInstance;
    other: CInstance;
    locals: CVariableList;
    code: CCode;
  end;

function Interpret_Expression(var env: REnv; var tok: RToken; var res: RValue): Integer; forward;
function Interpret_Statement(var env: REnv; var tok: RToken; var res: RValue): Integer; forward;

function Interpret_Function(var env: REnv; var tok: RToken; var res: RValue): Integer;
var
  args: array[0..15] of RValue;
  i: Integer;
begin
  Result := 0;
  for i := 0 to tok.numb - 1 do
  begin
    Result := Interpret_Expression(env, tok.subs^[i], args[i]);
    if Result <> 0 then
      Exit;
  end;

  if tok.ind >= 500000 then
  begin
    if not Extension_Function_Perform(tok.ind - 500000, env.inst, env.other, tok.numb, args, res) then
      Result := -1;
  end
  else if tok.ind >= 100000 then
  begin
    if not Script_Perform(tok.ind - 100000, env.inst, env.other, tok.numb, args, res) then
      Result := -1;
  end
  else
  begin
    if (not Registered_Mode) and The_Functions[tok.ind].reg then
    begin
      Code_Report_Error(env.code, tok.pos, 'This function is only available in the Pro Edition.');
      Result := -1;
    end
    else
      res := The_Functions[tok.ind].func(env.inst, env.other, tok.numb, args);
  end;
end;

function GetVariableInfo(var env: REnv; var tok: RToken; var instind, varind, arrind: Integer): Integer;
var
  val: RValue;
  idx: Int64;
begin
  Result := -1;
  if Interpret_Expression(env, tok.subs^[0], val) <> 0 then
    Exit;
  if val.kind <> VALUE_REAL then
  begin
    Code_Report_Error(env.code, tok.subs^[0].pos, 'Wrong type of variable index');
    Exit;
  end;

  instind := Trunc(val.val);
  varind := tok.ind;
  arrind := 0;

  if tok.numb >= 2 then
  begin
    if Interpret_Expression(env, tok.subs^[1], val) <> 0 then
      Exit;
    if val.kind <> VALUE_REAL then
    begin
      Code_Report_Error(env.code, tok.subs^[1].pos, 'Wrong type of array index');
      Exit;
    end;
    idx := Trunc(val.val);
    if idx < 0 then
    begin
      Code_Report_Error(env.code, tok.subs^[1].pos, 'Negative array index');
      Exit;
    end;
    if idx >= 32000 then
    begin
      Code_Report_Error(env.code, tok.subs^[1].pos, 'Array index >= 32000');
      Exit;
    end;
    arrind := Integer(idx);
  end;

  if tok.numb >= 3 then
  begin
    if Interpret_Expression(env, tok.subs^[2], val) <> 0 then
      Exit;
    if val.kind <> VALUE_REAL then
    begin
      Code_Report_Error(env.code, tok.subs^[2].pos, 'Wrong type of array index');
      Exit;
    end;
    idx := Trunc(val.val);
    if idx < 0 then
    begin
      Code_Report_Error(env.code, tok.subs^[2].pos, 'Negative array index');
      Exit;
    end;
    if idx >= 32000 then
    begin
      Code_Report_Error(env.code, tok.subs^[2].pos, 'Array index >= 32000');
      Exit;
    end;
    arrind := 32000 * arrind + Integer(idx);
  end;

  Result := 0;
end;

function Interpret_Variable(var env: REnv; var tok: RToken; var res: RValue): Integer;
var
  instind, varind, arrind: Integer;
  ok: Boolean;
begin
  Result := 0;
  if tok.kind = 8 then
  begin
    instind := tok.ind2;
    varind := tok.ind;
    arrind := 0;
  end
  else
  begin
    Result := GetVariableInfo(env, tok, instind, varind, arrind);
    if Result <> 0 then
      Exit;
  end;

  case instind of
    -7:
      ok := (env.locals <> nil) and env.locals.GetVar(varind, arrind, res);
    -6:
      if Variable_Global_Declared(varind) then
        ok := Variable_Global_GetVar(varind, arrind, res)
      else
        ok := Variable_GetValue_Direct(env.inst, varind, arrind, res);
    -5:
      ok := Variable_Global_GetVar(varind, arrind, res);
    -4:
      ok := False;
    -2:
      ok := Variable_GetValue_Direct(env.other, varind, arrind, res);
    -1:
      ok := Variable_GetValue_Direct(env.inst, varind, arrind, res);
    else
      ok := Variable_GetValue(instind, varind, arrind, res);
  end;

  if not ok then
  begin
    if Option_VariableErrors then
    begin
      res.kind := VALUE_REAL;
      res.val := 0.0;
    end
    else
    begin
      if arrind <> 0 then
        Code_Report_Error(env.code, tok.pos,
          'Unknown variable ' + Code_Variable_Find_Name(varind) + ' or array index out of bounds')
      else
        Code_Report_Error(env.code, tok.pos,
          'Unknown variable ' + Code_Variable_Find_Name(varind));
      Result := -1;
    end;
  end;
end;

function Interpret_Unary(var env: REnv; var tok: RToken; var res: RValue): Integer;
begin
  Result := Interpret_Expression(env, tok.subs^[0], res);
  if (Result = 0) and (not PerformUnaryOperation(env.code, tok.subs^[0].pos, tok.ind, res)) then
    Result := -1;
end;

function Interpret_Binary(var env: REnv; var tok: RToken; var res: RValue): Integer;
var
  val2: RValue;
begin
  Result := Interpret_Expression(env, tok.subs^[0], res);
  if Result <> 0 then
    Exit;
  Result := Interpret_Expression(env, tok.subs^[1], val2);
  if Result <> 0 then
    Exit;
  if not PerformBinaryOperation(env.code, tok.subs^[1].pos, tok.ind, res, val2) then
    Result := -1;
end;

function Interpret_Expression(var env: REnv; var tok: RToken; var res: RValue): Integer;
begin
  Result := 0;
  case tok.kind of
    5:
      res := tok.val;
    6:
      Result := Interpret_Function(env, tok, res);
    7, 8:
      Result := Interpret_Variable(env, tok, res);
    1010:
      Result := Interpret_Unary(env, tok, res);
    1011:
      Result := Interpret_Binary(env, tok, res);
    else
    begin
      Code_Report_Error(env.code, tok.pos, '(Sub-)expression expected.');
      Result := -1;
    end;
  end;
end;

function Interpret_Assignment(var env: REnv; var tok: RToken; var res: RValue): Integer;
var
  instind, varind, arrind: Integer;
  val2: RValue;
  ok: Boolean;
begin
  if tok.subs^[0].kind = 8 then
  begin
    instind := tok.subs^[0].ind2;
    varind := tok.subs^[0].ind;
    arrind := 0;
  end
  else
  begin
    Result := GetVariableInfo(env, tok.subs^[0], instind, varind, arrind);
    if Result <> 0 then
      Exit;
  end;

  Result := Interpret_Expression(env, tok.subs^[1], val2);
  if Result <> 0 then
    Exit;

  if tok.ind <> 101 then
  begin
    case instind of
      -7:
        ok := (env.locals <> nil) and env.locals.GetVar(varind, arrind, res);
      -6:
        if Variable_Global_Declared(varind) then
          ok := Variable_Global_GetVar(varind, arrind, res)
        else
          ok := Variable_GetValue_Direct(env.inst, varind, arrind, res);
      -5:
        ok := Variable_Global_GetVar(varind, arrind, res);
      -4:
        ok := False;
      -2:
        ok := Variable_GetValue_Direct(env.other, varind, arrind, res);
      -1:
        ok := Variable_GetValue_Direct(env.inst, varind, arrind, res);
      else
        ok := Variable_GetValue(instind, varind, arrind, res);
    end;

    if not ok then
    begin
      if Option_VariableErrors then
      begin
        res.kind := VALUE_REAL;
        res.val := 0.0;
        Exit;
      end
      else
      begin
        if arrind <> 0 then
          Code_Report_Error(env.code, tok.pos,
            'Unknown variable ' + Code_Variable_Find_Name(varind) + ' or array index out of bounds')
        else
          Code_Report_Error(env.code, tok.pos,
            'Unknown variable ' + Code_Variable_Find_Name(varind));
        Result := -1;
        Exit;
      end;
    end;
  end;

  case tok.ind of
    101: res := val2;
    102: PerformBinaryOperation(env.code, tok.pos, 210, res, val2);
    103: PerformBinaryOperation(env.code, tok.pos, 211, res, val2);
    104: PerformBinaryOperation(env.code, tok.pos, 212, res, val2);
    105: PerformBinaryOperation(env.code, tok.pos, 213, res, val2);
    114: PerformBinaryOperation(env.code, tok.pos, 217, res, val2);
    115: PerformBinaryOperation(env.code, tok.pos, 218, res, val2);
    116: PerformBinaryOperation(env.code, tok.pos, 219, res, val2);
  end;

  ok := True;
  case instind of
    -7:
      begin
        if env.locals = nil then
          env.locals := CVariableList.Create;
        env.locals.SetVar(varind, arrind, res);
      end;
    -6:
      if Variable_Global_Declared(varind) then
        Variable_Global_SetVar(varind, arrind, res)
      else
        ok := Variable_SetValue_Direct(env.inst, varind, arrind, res);
    -5:
      Variable_Global_SetVar(varind, arrind, res);
    -4:
      ok := False;
    -2:
      ok := Variable_SetValue_Direct(env.other, varind, arrind, res);
    -1:
      ok := Variable_SetValue_Direct(env.inst, varind, arrind, res);
    else
      ok := Variable_SetValue(instind, varind, arrind, res);
  end;

  if not ok then
  begin
    Code_Report_Error(env.code, tok.pos, 'Cannot assign to the variable');
    Result := -1;
  end;
end;

function Interpret_Repeat(var env: REnv; var tok: RToken; var res: RValue): Integer;
var
  val: RValue;
  i, cnt: Integer;
begin
  Result := Interpret_Expression(env, tok.subs^[0], val);
  if Result <> 0 then
    Exit;
  if val.kind <> VALUE_REAL then
  begin
    Code_Report_Error(env.code, tok.subs^[0].pos, 'Repeat count must be a number');
    Result := -1;
    Exit;
  end;

  cnt := Trunc(val.val);
  for i := 0 to cnt - 1 do
  begin
    Result := Interpret_Statement(env, tok.subs^[1], res);
    if Result = -3 then
    begin
      Result := 0;
      Exit;
    end;
    if (Result <> 0) and (Result <> -4) then
      Exit;
  end;
  if Result = -4 then
    Result := 0;
end;

function Interpret_If(var env: REnv; var tok: RToken; var res: RValue): Integer;
var
  val: RValue;
begin
  Result := Interpret_Expression(env, tok.subs^[0], val);
  if Result <> 0 then
    Exit;
  if val.kind <> VALUE_REAL then
  begin
    Code_Report_Error(env.code, tok.subs^[0].pos, 'Expression expected');
    Result := -1;
    Exit;
  end;

  if val.val > 0.5 then
    Result := Interpret_Statement(env, tok.subs^[1], res)
  else if tok.numb > 2 then
    Result := Interpret_Statement(env, tok.subs^[2], res);
end;

function Interpret_While(var env: REnv; var tok: RToken; var res: RValue): Integer;
var
  val: RValue;
begin
  while True do
  begin
    Result := Interpret_Expression(env, tok.subs^[0], val);
    if Result <> 0 then
      Exit;
    if val.kind <> VALUE_REAL then
    begin
      Code_Report_Error(env.code, tok.subs^[0].pos, 'Boolean expression expected');
      Result := -1;
      Exit;
    end;
    if val.val < 0.5 then
    begin
      Result := 0;
      Exit;
    end;
    Result := Interpret_Statement(env, tok.subs^[1], res);
    if Result = -3 then
    begin
      Result := 0;
      Exit;
    end;
    if (Result <> 0) and (Result <> -4) then
      Exit;
  end;
end;

function Interpret_Do(var env: REnv; var tok: RToken; var res: RValue): Integer;
var
  val: RValue;
begin
  while True do
  begin
    Result := Interpret_Statement(env, tok.subs^[0], res);
    if Result = -3 then
    begin
      Result := 0;
      Exit;
    end;
    if (Result <> 0) and (Result <> -4) then
      Exit;
    Result := Interpret_Expression(env, tok.subs^[1], val);
    if Result <> 0 then
      Exit;
    if val.kind <> VALUE_REAL then
    begin
      Code_Report_Error(env.code, tok.subs^[1].pos, 'Boolean expression expected');
      Result := -1;
      Exit;
    end;
    if val.val >= 0.5 then
    begin
      Result := 0;
      Exit;
    end;
  end;
end;

function Interpret_For(var env: REnv; var tok: RToken; var res: RValue): Integer;
var
  val: RValue;
begin
  Result := Interpret_Statement(env, tok.subs^[0], val);
  if Result <> 0 then
    Exit;

  while True do
  begin
    Result := Interpret_Expression(env, tok.subs^[1], val);
    if Result <> 0 then
      Exit;
    if val.kind <> VALUE_REAL then
    begin
      Code_Report_Error(env.code, tok.subs^[1].pos, 'Expression expected');
      Result := -1;
      Exit;
    end;
    if val.val < 0.5 then
    begin
      Result := 0;
      Exit;
    end;
    Result := Interpret_Statement(env, tok.subs^[3], res);
    if Result = -3 then
    begin
      Result := 0;
      Exit;
    end;
    if (Result <> 0) and (Result <> -4) then
      Exit;
    Result := Interpret_Statement(env, tok.subs^[2], val);
    if Result <> 0 then
      Exit;
  end;
end;

function Do_With(var env: REnv; inst: CInstance; var tok: RToken; var res: RValue): Integer;
var
  oldinst, oldother: CInstance;
begin
  oldinst := env.inst;
  oldother := env.other;
  env.inst := inst;
  env.other := oldinst;
  Result := Interpret_Statement(env, tok, res);
  env.inst := oldinst;
  env.other := oldother;
end;

function Interpret_With(var env: REnv; var tok: RToken; var res: RValue): Integer;
var
  val: RValue;
  id, i: Integer;
  inst: CInstance;
begin
  Result := Interpret_Expression(env, tok.subs^[0], val);
  if Result <> 0 then
    Exit;
  if val.kind <> VALUE_REAL then
  begin
    Code_Report_Error(env.code, tok.subs^[0].pos, 'Object id expected');
    Result := -1;
    Exit;
  end;

  id := Trunc(val.val);
  Result := 0;
  case id of
    -7:
      begin
        Code_Report_Error(env.code, tok.pos, 'Cannot use local in with statement.');
        Result := -1;
      end;
    -5:
      begin
        Code_Report_Error(env.code, tok.pos, 'Cannot use global in with statement.');
        Result := -1;
      end;
    -4:
      begin
        // noone: execute nothing
      end;
    -6, -1:
      Result := Do_With(env, env.inst, tok.subs^[1], res);
    -2:
      Result := Do_With(env, env.other, tok.subs^[1], res);
    -3:
      begin
        for i := 0 to Run_Room.r_inumb - 1 do
        begin
          inst := Run_Room.GetInstance(i);
          if not inst.i_marked then
          begin
            Result := Do_With(env, inst, tok.subs^[1], res);
            if Result = -3 then
            begin
              Result := 0;
              Exit;
            end;
            if (Result <> 0) and (Result <> -4) then
              Exit;
          end;
        end;
      end;
    else
      begin
        if id >= 100000 then
        begin
          for i := 0 to Run_Room.r_inumb - 1 do
          begin
            inst := Run_Room.GetInstance(i);
            if inst.i_id = id then
            begin
              if not inst.i_marked then
                Result := Do_With(env, inst, tok.subs^[1], res);
              Break;
            end;
          end;
        end
        else
        begin
          for i := 0 to Run_Room.Obj_Number_Recursive(id) - 1 do
          begin
            inst := Run_Room.Obj_Instance_Recursive(id, i);
            if not inst.i_marked then
            begin
              Result := Do_With(env, inst, tok.subs^[1], res);
              if Result = -3 then
              begin
                Result := 0;
                Exit;
              end;
              if (Result <> 0) and (Result <> -4) then
                Exit;
            end;
          end;
        end;
      end;
  end;

  if Result = -4 then
    Result := 0;
end;

function Interpret_Switch(var env: REnv; var tok: RToken; var res: RValue): Integer;
var
  val1, val2: RValue;
  i, j: Integer;
begin
  Result := Interpret_Expression(env, tok.subs^[0], val1);
  if Result <> 0 then
    Exit;

  i := 1;
  while (i < tok.numb) and (tok.subs^[i].kind <> 28) do
  begin
    if tok.subs^[i].kind = 27 then
    begin
      Result := Interpret_Expression(env, tok.subs^[i].subs^[0], val2);
      if Result <> 0 then
        Exit;
      if (val1.kind = val2.kind) and
         (((val1.kind = VALUE_REAL) and (val1.val = val2.val)) or
          ((val1.kind = VALUE_STRING) and (val1.str = val2.str))) then
        Break;
    end;
    Inc(i);
  end;

  for j := i + 1 to tok.numb - 1 do
  begin
    if (tok.subs^[j].kind <> 28) and (tok.subs^[j].kind <> 27) then
    begin
      Result := Interpret_Statement(env, tok.subs^[j], res);
      if Result = -3 then
      begin
        Result := 0;
        Break;
      end;
      if Result <> 0 then
        Break;
    end;
  end;
end;

function Interpret_Block(var env: REnv; var tok: RToken; var res: RValue): Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to tok.numb - 1 do
  begin
    Result := Interpret_Statement(env, tok.subs^[i], res);
    if Result <> 0 then
      Break;
  end;
end;

function Interpret_Globalvar(var env: REnv; var tok: RToken; var res: RValue): Integer;
var
  i: Integer;
begin
  for i := 0 to tok.numb - 1 do
    Variable_Global_Declare(tok.subs^[i].ind);
  Result := 0;
end;

function Interpret_Statement(var env: REnv; var tok: RToken; var res: RValue): Integer;
begin
  Result := 0;
  case tok.kind of
    6:
      Result := Interpret_Function(env, tok, res);
    13:
      Result := Interpret_If(env, tok, res);
    16:
      Result := Interpret_While(env, tok, res);
    17:
      Result := Interpret_Do(env, tok, res);
    18:
      Result := Interpret_For(env, tok, res);
    20:
      Result := Interpret_Repeat(env, tok, res);
    21:
      Result := -2; // exit
    22:
      Result := -3; // break
    23:
      Result := -4; // continue
    24:
      Result := Interpret_With(env, tok, res);
    25:
      begin
        Result := Interpret_Expression(env, tok.subs^[0], res);
        if Result <> -1 then
          Result := -2;
      end;
    26:
      Result := Interpret_Switch(env, tok, res);
    27:
      begin
        Code_Report_Error(env.code, tok.pos, 'Case statement only allowed inside switch statement.');
        Result := -1;
      end;
    28:
      begin
        Code_Report_Error(env.code, tok.pos, 'Default statement only allowed inside switch statement.');
        Result := -1;
      end;
    29:
      begin
        // var declaration: handled at compile time
      end;
    30:
      Result := Interpret_Globalvar(env, tok, res);
    101:
      Result := Interpret_Assignment(env, tok, res);
    1000:
      Result := Interpret_Block(env, tok, res);
    else
    begin
      Code_Report_Error(env.code, tok.pos, 'Statement expected.');
      Result := -1;
    end;
  end;
end;

function Interpret_Program(var env: REnv; var tok: RToken; var res: RValue): Integer;
begin
  Result := 0;
  if tok.kind = -2 then
    Exit;
  if tok.kind = 1000 then
    Result := Interpret_Block(env, tok, res)
  else
  begin
    Code_Report_Error(env.code, tok.pos, 'This is not a program.');
    Result := -1;
  end;
end;

function ExecuteIt(inst, other: CInstance; code: CCode; var res: RValue): Boolean;
var
  env: REnv;
  tok: RToken;
begin
  G_Code_Error_Occured := False;
  Result := False;
  if not code.compiled then
  begin
    Code_Report_Error(code, 0, 'Internal Error: Executing non-compiled code.');
    Exit;
  end;

  if code.kind = CODE_CONSTANT then
  begin
    res := code.val;
    Result := True;
    Exit;
  end;

  if (inst = nil) or (other = nil) then
  begin
    Code_Report_Error(code, 0, 'Internal Error: Executing code for nil instance.');
    Exit;
  end;

  env.inst := inst;
  env.other := other;
  env.locals := nil;
  env.code := code;
  tok := code.token;

  if code.kind = CODE_EXPR then
    Result := Interpret_Expression(env, tok, res) <> -1
  else
    Result := Interpret_Program(env, tok, res) <> -1;

  if env.locals <> nil then
    env.locals.Free;
end;

function Code_Execute(inst, other: CInstance; code: CCode; var res: RValue): Boolean;
begin
  Result := ExecuteIt(inst, other, code, res);
  if not Result then
  begin
    Error_Show_Action(Code_Error_String, False);
    G_Code_Error_Occured := False;
  end;
end;

function Code_Execute_Special(inst, other: CInstance; code: CCode; var res: RValue): Boolean;
begin
  Result := ExecuteIt(inst, other, code, res);
  if not Result then
  begin
    res.kind := VALUE_STRING;
    res.str := 'ERROR';
  end;
end;

end.
