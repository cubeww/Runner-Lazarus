unit Action_Class;

{$mode delphi}

interface

uses
  SysUtils, Code_Main, Support_Stream;

const
  ACT_NORMAL      = 0;
  ACT_BEGIN       = 1;
  ACT_END         = 2;
  ACT_ELSE        = 3;
  ACT_EXIT        = 4;
  ACT_REPEAT      = 5;
  ACT_VARIABLE    = 6;
  ACT_CODE        = 7;
  ACT_PLACEHOLDER = 8;
  ACT_SEPARATOR   = 9;
  ACT_LABEL       = 10;

  EXE_NONE     = 0;
  EXE_FUNCTION = 1;
  EXE_CODE     = 2;

type
  CAction = class
  public
    lib_id: Integer;
    act_id: Integer;
    act_kind: Integer;
    use_relative: Boolean;
    is_question: Boolean;
    use_applyto: Boolean;
    exe_type: Integer;
    func_id: Integer;
    exe_code: string;
    comp_code: CCode;
    arg_numb: Integer;
    arg_kind: array[0..7] of Integer;
    applies_to: Integer;
    relative: Boolean;
    arg_str: array[0..7] of string;
    arg_val: array[0..7] of RValue;
    arg_code: array[0..7] of CCode;
    is_not: Boolean;
    constructor Create(kind: Integer);
    constructor CreateCode(codeStr: string);
    destructor Destroy; override;
    procedure Clear;
    function LoadFromStream(s: CStream): Boolean;
    function Compile: Boolean;
  end;

implementation

uses
  Code_Function, Code_Error, logger;

constructor CAction.Create(kind: Integer);
begin
  inherited Create;
  act_kind := kind;
  Clear;
end;

constructor CAction.CreateCode(codeStr: string);
begin
  inherited Create;
  Clear;
  act_kind := ACT_CODE;
  exe_type := Action_Class.EXE_CODE;
  use_relative := False;
  is_question := False;
  use_applyto := False;
  arg_numb := 0;
  arg_str[0] := codeStr;
end;

destructor CAction.Destroy;
var
  i: Integer;
begin
  for i := 0 to 7 do
    if arg_code[i] <> nil then
      arg_code[i].Free;
  if comp_code <> nil then
    comp_code.Free;
  inherited Destroy;
end;

procedure CAction.Clear;
var
  i: Integer;
begin
  for i := 0 to 7 do
  begin
    arg_str[i] := '';
    arg_code[i] := nil;
  end;
  func_id := -1;
end;

function CAction.LoadFromStream(s: CStream): Boolean;
var
  funcName: string;
  n, i: Integer;
begin
  Result := True;
  Clear;
  if s.ReadInteger = 440 then
  begin
    lib_id := s.ReadInteger;
    act_id := s.ReadInteger;
    act_kind := s.ReadInteger;
    use_relative := s.ReadBoolean;
    is_question := s.ReadBoolean;
    use_applyto := s.ReadBoolean;
    exe_type := s.ReadInteger;
    funcName := s.ReadString;
    Code_Function_Find(funcName, func_id);
    if (exe_type = EXE_FUNCTION) and (func_id < 0) then
      Log.LogError('Failed to locate action function ' + funcName, 'CAction.LoadFromStream');
    exe_code := s.ReadString;
    arg_numb := s.ReadInteger;
    n := s.ReadInteger;
    for i := 0 to n - 1 do
      arg_kind[i] := s.ReadInteger;
    applies_to := s.ReadInteger;
    relative := s.ReadBoolean;
    n := s.ReadInteger;
    for i := 0 to n - 1 do
      arg_str[i] := s.ReadString;
    is_not := s.ReadBoolean;
  end;
end;

function CAction.Compile: Boolean;
var
  i: Integer;
begin
  if act_kind = ACT_VARIABLE then
  begin
    if relative then
      exe_code := arg_str[0] + ' += ' + arg_str[1]
    else
      exe_code := arg_str[0] + ' = ' + arg_str[1];
    act_kind := ACT_NORMAL;
    arg_numb := 0;
  end;

  if act_kind = ACT_CODE then
  begin
    exe_code := arg_str[0];
    act_kind := ACT_NORMAL;
    arg_numb := 0;
  end;

  comp_code := nil;
  if exe_type = Action_Class.EXE_CODE then
  begin
    comp_code := CCode.Create(exe_code, False);
    if not comp_code.Compile then
    begin
      Error_Show_Action('COMPILATION ERROR in code action.'#13 + Code_Error_String, True);
      Result := False;
      Exit;
    end;
  end;

  exe_code := '';
  for i := 0 to 7 do
    arg_code[i] := nil;

  for i := 0 to arg_numb - 1 do
  begin
    if arg_kind[i] = 2 then
    begin
      if (Length(arg_str[i]) > 0) and ((arg_str[i][1] = '''') or (arg_str[i][1] = '"')) then
        arg_kind[i] := 0
      else
        arg_kind[i] := 1;
    end;

    if (arg_kind[i] = 1) or (arg_kind[i] = 15) then
    begin
      arg_val[i].kind := VALUE_STRING;
      arg_val[i].str := arg_str[i];
      arg_kind[i] := -1;
    end;

    if arg_kind[i] <> -1 then
    begin
      arg_kind[i] := 0;
      arg_code[i] := CCode.Create(arg_str[i], True);
      if not arg_code[i].Compile then
      begin
        Error_Show_Action('COMPILATION ERROR in argument : ' + IntToStr(i) + ' ' + Code_Error_String, True);
        Result := False;
        Exit;
      end;
      if arg_code[i].kind = CODE_CONSTANT then
      begin
        arg_val[i] := arg_code[i].val;
        arg_kind[i] := -1;
      end;
    end;

    if (arg_kind[i] = -1) and (arg_code[i] <> nil) then
    begin
      arg_code[i].Free;
      arg_code[i] := nil;
    end;
    arg_str[i] := '';
  end;

  Result := True;
end;

end.
