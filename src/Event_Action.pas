unit Event_Action;

{$mode delphi}

interface

uses
  Action_Class, Instance_Class, Support_Stream;

procedure Perform_Action_Normal(inst, other: CInstance; act: CAction);
function Perform_Action_Question(inst, other: CInstance; act: CAction): Boolean;
function Library_Load_InitCode(s: CStream): Boolean;
function Library_Execute_InitCode: Boolean;

implementation

uses
  SysUtils, Code_Main, Code_Exec, Code_Function, Code_Error,
  Script_Main, Extension_Main, Run_Global;

var
  LibNumb: Integer = 0;
  LibCode: array of string;

procedure Perform_Action_Normal_Code(inst, other: CInstance; act: CAction);
var
  oldArgs: array[0..7] of RValue;
  oldRel: Boolean;
  res: RValue;
  i: Integer;
begin
  if act.exe_type <> EXE_CODE then
    Exit;

  for i := 0 to act.arg_numb - 1 do
    oldArgs[i] := argument[i];

  oldRel := argument_relative;
  if act.use_relative then
    argument_relative := act.relative
  else
    argument_relative := False;

  for i := 0 to act.arg_numb - 1 do
  begin
    if act.arg_kind[i] = -1 then
      argument[i] := act.arg_val[i]
    else
      Code_Execute(inst, other, act.arg_code[i], argument[i]);
  end;

  Code_Execute(inst, other, act.comp_code, res);

  for i := 0 to act.arg_numb - 1 do
    argument[i] := oldArgs[i];
  argument_relative := oldRel;
end;

function Perform_Action_Question_Code(inst, other: CInstance; act: CAction): Boolean;
var
  oldArgs: array[0..7] of RValue;
  oldRel: Boolean;
  res: RValue;
  i: Integer;
begin
  Result := False;
  if act.exe_type <> EXE_CODE then
    Exit;

  for i := 0 to act.arg_numb - 1 do
    oldArgs[i] := argument[i];

  oldRel := argument_relative;
  if act.use_relative then
    argument_relative := act.relative
  else
    argument_relative := False;

  for i := 0 to act.arg_numb - 1 do
  begin
    if act.arg_kind[i] = -1 then
      argument[i] := act.arg_val[i]
    else
      Code_Execute(inst, other, act.arg_code[i], argument[i]);
  end;

  res.kind := VALUE_REAL;
  res.val := 0.0;
  res.str := '';
  Code_Execute(inst, other, act.comp_code, res);

  Result := res.val >= 0.5;
  if act.is_not then
    Result := res.val < 0.5;

  for i := 0 to act.arg_numb - 1 do
    argument[i] := oldArgs[i];
  argument_relative := oldRel;
end;

procedure Perform_Action_Normal(inst, other: CInstance; act: CAction);
var
  args: array[0..7] of RValue;
  res: RValue;
  i: Integer;
begin
  if act.exe_type = EXE_FUNCTION then
  begin
    if act.use_relative then
      argument_relative := act.relative
    else
      argument_relative := False;

    for i := 0 to act.arg_numb - 1 do
    begin
      if act.arg_kind[i] = -1 then
        args[i] := act.arg_val[i]
      else
        Code_Execute(inst, other, act.arg_code[i], args[i]);
    end;

    if act.func_id >= 500000 then
      Extension_Function_Perform(act.func_id - 500000, inst, other, act.arg_numb, args, res)
    else if act.func_id >= 100000 then
      Script_Perform(act.func_id - 100000, inst, other, act.arg_numb, args, res)
    else
    begin
      if (not Registered_Mode) and The_Functions[act.func_id].reg then
        Error_Show_Action('This action is only available in the Pro Edition.', False)
      else
        res := The_Functions[act.func_id].func(inst, other, act.arg_numb, args);
    end;
  end
  else
    Perform_Action_Normal_Code(inst, other, act);
end;

function Perform_Action_Question(inst, other: CInstance; act: CAction): Boolean;
var
  args: array[0..7] of RValue;
  res: RValue;
  i: Integer;
begin
  if act.exe_type = EXE_FUNCTION then
  begin
    if act.use_relative then
      argument_relative := act.relative
    else
      argument_relative := False;

    for i := 0 to act.arg_numb - 1 do
    begin
      if act.arg_kind[i] = -1 then
        args[i] := act.arg_val[i]
      else
        Code_Execute(inst, other, act.arg_code[i], args[i]);
    end;

    res.kind := VALUE_REAL;
    res.val := 0.0;
    res.str := '';

    if act.func_id >= 500000 then
      Extension_Function_Perform(act.func_id - 500000, inst, other, act.arg_numb, args, res)
    else if act.func_id >= 100000 then
      Script_Perform(act.func_id - 100000, inst, other, act.arg_numb, args, res)
    else
    begin
      if (not Registered_Mode) and The_Functions[act.func_id].reg then
        Error_Show_Action('This action is only available in the Pro Edition.', False)
      else
        res := The_Functions[act.func_id].func(inst, other, act.arg_numb, args);
    end;

    Result := res.val >= 0.5;
    if act.is_not then
      Result := res.val < 0.5;
  end
  else
    Result := Perform_Action_Question_Code(inst, other, act);
end;

function Library_Load_InitCode(s: CStream): Boolean;
var
  i: Integer;
begin
  Result := False;
  if s.ReadInteger = 500 then
  begin
    LibNumb := s.ReadInteger;
    SetLength(LibCode, LibNumb);
    for i := 0 to LibNumb - 1 do
      LibCode[i] := s.ReadString;
    Result := True;
  end;
end;

function Library_Execute_InitCode: Boolean;
var
  i: Integer;
  code: CCode;
  inst: CInstance;
  res: RValue;
begin
  Result := False;
  for i := 0 to LibNumb - 1 do
  begin
    if LibCode[i] <> '' then
    begin
      code := CCode.Create(LibCode[i], False);
      try
        if code.Compile then
        begin
          inst := CInstance.Create(0.0, 0.0, 0, 0);
          try
            Code_Execute(inst, inst, code, res);
          finally
            inst.Free;
          end;
        end
        else
          Error_Show('COMPILATION ERROR in library initialization code'#13 + Code_Error_String, True);
      finally
        code.Free;
      end;
    end;
  end;
  Result := True;
end;

end.
