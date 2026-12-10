unit Function_Misc;

{$mode delphi}

interface

procedure InitMiscFunctions;

implementation

uses
  Windows, SysUtils, DateUtils, Clipbrd, Forms,
  Code_Main, Code_Function, Code_Error, Code_Exec, Code_Variable,
  Variable_Main, Instance_Class, Object_Class, Object_Main,
  Event_Main, Run_Global, Support_DLL, Graphics_Window, Debug_Main;

function F_EventInherited(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  par: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Object_Exists(Current_Object) then
  begin
    par := Object_Data(Current_Object).parent;
    if Object_Exists(par) then
      Perform_Event_Object(inst, other, par, Current_Event_Type, Current_Event_Number);
  end;
end;

function F_EventPerform(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Perform_Event(inst, other, Round(args[0].val), Round(args[1].val));
end;

function F_EventUser(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Perform_Event(inst, other, 7, Round(args[0].val) + 10);
end;

function F_EventObject(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Perform_Event_Object(inst, other, Round(args[0].val), Round(args[1].val), Round(args[2].val));
end;

function F_ExternalDefine(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  anumb, rtype, i: Integer;
  atype: array[0..16] of Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  if (numb < 5) or (numb <> Round(args[4].val) + 5) then
  begin
    Error_Show_Action('Wrong number of arguments to external_define()', False);
    Exit;
  end;
  anumb := Round(args[4].val);
  if anumb > 16 then
  begin
    Error_Show_Action('DLL functions can have at most 16 arguments', False);
    Exit;
  end;
  if anumb > 4 then
  begin
    for i := 0 to anumb - 1 do
    begin
      if Round(args[5 + i].val) <> ty_real then
      begin
        Error_Show_Action('DLL functions with more than 4 arguments cannot have string arguments', False);
        Exit;
      end;
    end;
  end;
  if Round(args[3].val) = 1 then
    rtype := ty_string
  else
    rtype := ty_real;
  for i := 0 to High(atype) do
    atype[i] := ty_real;
  for i := 0 to anumb - 1 do
  begin
    if Round(args[5 + i].val) = 1 then
      atype[i] := ty_string
    else
      atype[i] := ty_real;
  end;
  Result.val := DLL_Define(args[0].str, args[1].str, Round(args[2].val), anumb, atype, rtype);
  if Result.val = -1.0 then
    Error_Show_Action('Error defining an external function.', False);
end;

function F_ExternalCall(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  i: Integer;
  eargs: array[0..16] of RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  for i := 0 to High(eargs) do
  begin
    eargs[i].kind := VALUE_REAL;
    eargs[i].val := 0.0;
    eargs[i].str := '';
  end;
  for i := 0 to numb - 2 do
    eargs[i] := args[i + 1];
  Result := DLL_Call(Round(args[0].val), numb - 1, eargs);
end;

function F_ExternalFree(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
    Error_Show_Action('In secure mode you cannot use DLLs', False)
  else
    DLL_Free(args[0].str);
end;

function F_ExternalDefine0(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  rtype: Integer;
  atype: array[0..16] of Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  FillChar(atype, SizeOf(atype), 0);
  if Round(args[2].val) = 1 then
    rtype := ty_string
  else
    rtype := ty_real;
  Result.val := DLL_Define(args[0].str, args[1].str, dll_cdecl, 0, atype, rtype);
  if Result.val = -1.0 then
    Error_Show_Action('Error defining an external function.', False);
end;

function F_ExternalCall0(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  eargs: array[0..16] of RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  eargs[0].kind := VALUE_REAL;
  eargs[0].val := 0.0;
  Result := DLL_Call(Round(args[0].val), 0, eargs);
end;

function F_ExternalDefine1(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  rtype: Integer;
  atype: array[0..16] of Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  if Round(args[2].val) = 1 then
    atype[0] := ty_string
  else
    atype[0] := ty_real;
  if Round(args[3].val) = 1 then
    rtype := ty_string
  else
    rtype := ty_real;
  Result.val := DLL_Define(args[0].str, args[1].str, dll_cdecl, 1, atype, rtype);
  if Result.val = -1.0 then
    Error_Show_Action('Error defining an external function.', False);
end;

function F_ExternalCall1(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  eargs: array[0..16] of RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  eargs[0] := args[1];
  Result := DLL_Call(Round(args[0].val), 1, eargs);
end;

function F_ExternalDefine2(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  rtype: Integer;
  atype: array[0..16] of Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  if Round(args[2].val) = 1 then atype[0] := ty_string else atype[0] := ty_real;
  if Round(args[3].val) = 1 then atype[1] := ty_string else atype[1] := ty_real;
  if Round(args[4].val) = 1 then rtype := ty_string else rtype := ty_real;
  Result.val := DLL_Define(args[0].str, args[1].str, dll_cdecl, 2, atype, rtype);
  if Result.val = -1.0 then
    Error_Show_Action('Error defining an external function.', False);
end;

function F_ExternalCall2(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  eargs: array[0..16] of RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  eargs[0] := args[1];
  eargs[1] := args[2];
  Result := DLL_Call(Round(args[0].val), 2, eargs);
end;

function F_ExternalDefine3(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  rtype: Integer;
  atype: array[0..16] of Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  if Round(args[2].val) = 1 then atype[0] := ty_string else atype[0] := ty_real;
  if Round(args[3].val) = 1 then atype[1] := ty_string else atype[1] := ty_real;
  if Round(args[4].val) = 1 then atype[2] := ty_string else atype[2] := ty_real;
  if Round(args[5].val) = 1 then rtype := ty_string else rtype := ty_real;
  Result.val := DLL_Define(args[0].str, args[1].str, dll_cdecl, 3, atype, rtype);
  if Result.val = -1.0 then
    Error_Show_Action('Error defining an external function.', False);
end;

function F_ExternalCall3(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  eargs: array[0..16] of RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  eargs[0] := args[1];
  eargs[1] := args[2];
  eargs[2] := args[3];
  Result := DLL_Call(Round(args[0].val), 3, eargs);
end;

function F_ExternalDefine4(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  rtype: Integer;
  atype: array[0..16] of Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  if Round(args[2].val) = 1 then atype[0] := ty_string else atype[0] := ty_real;
  if Round(args[3].val) = 1 then atype[1] := ty_string else atype[1] := ty_real;
  if Round(args[4].val) = 1 then atype[2] := ty_string else atype[2] := ty_real;
  if Round(args[5].val) = 1 then atype[3] := ty_string else atype[3] := ty_real;
  if Round(args[6].val) = 1 then rtype := ty_string else rtype := ty_real;
  Result.val := DLL_Define(args[0].str, args[1].str, dll_cdecl, 4, atype, rtype);
  if Result.val = -1.0 then
    Error_Show_Action('Error defining an external function.', False);
end;

function F_ExternalCall4(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  eargs: array[0..16] of RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  eargs[0] := args[1];
  eargs[1] := args[2];
  eargs[2] := args[3];
  eargs[3] := args[4];
  Result := DLL_Call(Round(args[0].val), 4, eargs);
end;

function F_ExternalDefine5(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  rtype, i: Integer;
  atype: array[0..16] of Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  if Round(args[2].val) = 1 then rtype := ty_string else rtype := ty_real;
  for i := 0 to 16 do
    atype[i] := ty_real;
  Result.val := DLL_Define(args[0].str, args[1].str, dll_cdecl, 5, atype, rtype);
  if Result.val = -1.0 then
    Error_Show_Action('Error defining an external function.', False);
end;

function F_ExternalCall5(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  eargs: array[0..16] of RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  eargs[0] := args[1];
  eargs[1] := args[2];
  eargs[2] := args[3];
  eargs[3] := args[4];
  eargs[4] := args[5];
  Result := DLL_Call(Round(args[0].val), 5, eargs);
end;

function F_ExternalDefine6(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  rtype, i: Integer;
  atype: array[0..16] of Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  if Round(args[2].val) = 1 then rtype := ty_string else rtype := ty_real;
  for i := 0 to 16 do
    atype[i] := ty_real;
  Result.val := DLL_Define(args[0].str, args[1].str, dll_cdecl, 6, atype, rtype);
  if Result.val = -1.0 then
    Error_Show_Action('Error defining an external function.', False);
end;

function F_ExternalCall6(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  eargs: array[0..16] of RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  eargs[0] := args[1];
  eargs[1] := args[2];
  eargs[2] := args[3];
  eargs[3] := args[4];
  eargs[4] := args[5];
  eargs[5] := args[6];
  Result := DLL_Call(Round(args[0].val), 6, eargs);
end;

function F_ExternalDefine7(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  rtype, i: Integer;
  atype: array[0..16] of Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  if Round(args[2].val) = 1 then rtype := ty_string else rtype := ty_real;
  for i := 0 to 16 do
    atype[i] := ty_real;
  Result.val := DLL_Define(args[0].str, args[1].str, dll_cdecl, 7, atype, rtype);
  if Result.val = -1.0 then
    Error_Show_Action('Error defining an external function.', False);
end;

function F_ExternalCall7(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  eargs: array[0..16] of RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  eargs[0] := args[1];
  eargs[1] := args[2];
  eargs[2] := args[3];
  eargs[3] := args[4];
  eargs[4] := args[5];
  eargs[5] := args[6];
  eargs[6] := args[7];
  Result := DLL_Call(Round(args[0].val), 7, eargs);
end;

function F_ExternalDefine8(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  rtype, i: Integer;
  atype: array[0..16] of Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  if Round(args[2].val) = 1 then rtype := ty_string else rtype := ty_real;
  for i := 0 to 16 do
    atype[i] := ty_real;
  Result.val := DLL_Define(args[0].str, args[1].str, dll_cdecl, 8, atype, rtype);
  if Result.val = -1.0 then
    Error_Show_Action('Error defining an external function.', False);
end;

function F_ExternalCall8(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  eargs: array[0..16] of RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Secure_Mode then
  begin
    Error_Show_Action('In secure mode you cannot use DLLs', False);
    Exit;
  end;
  eargs[0] := args[1];
  eargs[1] := args[2];
  eargs[2] := args[3];
  eargs[3] := args[4];
  eargs[4] := args[5];
  eargs[5] := args[6];
  eargs[6] := args[7];
  eargs[7] := args[8];
  Result := DLL_Call(Round(args[0].val), 8, eargs);
end;

function F_ExecuteString(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  n, i, savecnt: Integer;
  savearg: array[0..15] of RValue;
  cc: CCode;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if numb = 0 then
    Exit;
  n := numb;
  if n > 16 then
    n := 16;
  savecnt := argument_count;
  argument_count := n - 1;
  for i := 0 to 15 do
    savearg[i] := argument[i];
  for i := 1 to n - 1 do
    argument[i - 1] := args[i];
  for i := n - 1 to 15 do
  begin
    argument[i].kind := VALUE_REAL;
    argument[i].val := 0.0;
  end;
  cc := CCode.Create(args[0].str, False);
  if cc.Compile then
    Code_Execute(inst, other, cc, Result)
  else
    Error_Show('COMPILATION ERROR in string to be executed'#13 + Code_Error_String, False);
  cc.Free;
  for i := 0 to 15 do
    argument[i] := savearg[i];
  argument_count := savecnt;
end;

function F_ExecuteFile(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  n, i, savecnt: Integer;
  fname, prog, line: string;
  f: TextFile;
  savearg: array[0..15] of RValue;
  cc: CCode;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if numb = 0 then
    Exit;
  n := numb;
  if n > 16 then
    n := 16;
  fname := StringReplace(args[0].str, '\', PathDelim, [rfReplaceAll]);
  fname := ExpandFileName(fname);
  if not FileExists(fname) then
  begin
    Error_Show_Action('Trying to execute non-existing file.', False);
    Exit;
  end;
  AssignFile(f, fname);
  Reset(f);
  prog := '';
  while not Eof(f) do
  begin
    ReadLn(f, line);
    prog := prog + line + #13;
  end;
  CloseFile(f);
  savecnt := argument_count;
  argument_count := n - 1;
  for i := 0 to 15 do
    savearg[i] := argument[i];
  for i := 1 to n - 1 do
    argument[i - 1] := args[i];
  for i := n - 1 to 15 do
  begin
    argument[i].kind := VALUE_REAL;
    argument[i].val := 0.0;
  end;
  cc := CCode.Create(prog, False);
  if cc.Compile then
    Code_Execute(inst, other, cc, Result)
  else
    Error_Show('COMPILATION ERROR in file to be executed'#13 + Code_Error_String, False);
  cc.Free;
  for i := 0 to 15 do
    argument[i] := savearg[i];
  argument_count := savecnt;
end;

function F_GetFunctionAddress(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1.0;
  if Code_Function_Find(args[0].str, ind) and (ind >= 0) and (ind < The_Numb) then
    Result.val := PtrInt(PPointer(@The_Functions[ind].func)^);
end;

function F_SetApplicationTitle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if args[0].kind = VALUE_STRING then
    Application.Title := args[0].str;
end;

function F_WindowHandle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Window_Get_Handle;
end;

function F_ShowDebugMessage(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  AddDebugMessage(RValueToString(args[0]));
end;

function F_SetProgramPriority(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  prio: Integer;
  hThread: THandle;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  prio := Round(args[0].val);
  hThread := GetCurrentThread;
  case prio of
    -3:
      begin
        SetPriorityClass(GetCurrentProcess, IDLE_PRIORITY_CLASS);
        SetThreadPriority(hThread, THREAD_PRIORITY_IDLE);
      end;
    -2:
      begin
        SetPriorityClass(GetCurrentProcess, NORMAL_PRIORITY_CLASS);
        SetThreadPriority(hThread, THREAD_PRIORITY_LOWEST);
      end;
    -1:
      begin
        SetPriorityClass(GetCurrentProcess, NORMAL_PRIORITY_CLASS);
        SetThreadPriority(hThread, THREAD_PRIORITY_BELOW_NORMAL);
      end;
    1:
      begin
        SetPriorityClass(GetCurrentProcess, NORMAL_PRIORITY_CLASS);
        SetThreadPriority(hThread, THREAD_PRIORITY_ABOVE_NORMAL);
      end;
    2:
      begin
        SetPriorityClass(GetCurrentProcess, HIGH_PRIORITY_CLASS);
        SetThreadPriority(hThread, THREAD_PRIORITY_HIGHEST);
      end;
    3:
      begin
        SetPriorityClass(GetCurrentProcess, REALTIME_PRIORITY_CLASS);
        SetThreadPriority(hThread, THREAD_PRIORITY_TIME_CRITICAL);
      end;
  else
    SetPriorityClass(GetCurrentProcess, NORMAL_PRIORITY_CLASS);
    SetThreadPriority(hThread, THREAD_PRIORITY_NORMAL);
  end;
end;

function F_VariableGlobalExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  val: RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(Variable_Global_GetVar(Code_Variable_Find(args[0].str), 0, val));
end;

function F_VariableLocalExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  val: RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(Variable_GetValue_Direct(inst, Code_Variable_Find(args[0].str), 0, val));
end;

function F_VariableGlobalGet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Variable_Global_GetVar(Code_Variable_Find(args[0].str), 0, Result);
end;

function F_VariableGlobalArrayGet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Round(args[1].val) >= 32000 then
  begin
    Error_Show_Action('Array index >= 32000', False);
    Exit;
  end;
  Variable_Global_GetVar(Code_Variable_Find(args[0].str), Round(args[1].val), Result);
end;

function F_VariableGlobalArray2Get(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if (Round(args[1].val) >= 32000) or (Round(args[2].val) >= 32000) then
  begin
    Error_Show_Action('Array index >= 32000', False);
    Exit;
  end;
  Variable_Global_GetVar(Code_Variable_Find(args[0].str), 32000 * Round(args[1].val) + Round(args[2].val), Result);
end;

function F_VariableLocalGet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Variable_GetValue_Direct(inst, Code_Variable_Find(args[0].str), 0, Result);
end;

function F_VariableLocalArrayGet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Round(args[1].val) >= 32000 then
  begin
    Error_Show_Action('Array index >= 32000', False);
    Exit;
  end;
  Variable_GetValue_Direct(inst, Code_Variable_Find(args[0].str), Round(args[1].val), Result);
end;

function F_VariableLocalArray2Get(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if (Round(args[1].val) >= 32000) or (Round(args[2].val) >= 32000) then
  begin
    Error_Show_Action('Array index >= 32000', False);
    Exit;
  end;
  Variable_GetValue_Direct(inst, Code_Variable_Find(args[0].str), 32000 * Round(args[1].val) + Round(args[2].val), Result);
end;

function F_VariableGlobalSet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Variable_Global_SetVar(Code_Variable_Find(args[0].str), 0, args[1]);
end;

function F_VariableGlobalArraySet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Round(args[1].val) >= 32000 then
  begin
    Error_Show_Action('Array index >= 32000', False);
    Exit;
  end;
  Variable_Global_SetVar(Code_Variable_Find(args[0].str), Round(args[1].val), args[2]);
end;

function F_VariableGlobalArray2Set(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if (Round(args[1].val) >= 32000) or (Round(args[2].val) >= 32000) then
  begin
    Error_Show_Action('Array index >= 32000', False);
    Exit;
  end;
  Variable_Global_SetVar(Code_Variable_Find(args[0].str), 32000 * Round(args[1].val) + Round(args[2].val), args[3]);
end;

function F_VariableLocalSet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Variable_SetValue_Direct(inst, Code_Variable_Find(args[0].str), 0, args[1]);
end;

function F_VariableLocalArraySet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Round(args[1].val) >= 32000 then
  begin
    Error_Show_Action('Array index >= 32000', False);
    Exit;
  end;
  Variable_SetValue_Direct(inst, Code_Variable_Find(args[0].str), Round(args[1].val), args[2]);
end;

function F_VariableLocalArray2Set(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if (Round(args[1].val) >= 32000) or (Round(args[2].val) >= 32000) then
  begin
    Error_Show_Action('Array index >= 32000', False);
    Exit;
  end;
  Variable_SetValue_Direct(inst, Code_Variable_Find(args[0].str), 32000 * Round(args[1].val) + Round(args[2].val), args[3]);
end;

function F_ClipboardHasText(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(Clipboard.HasFormat(Clipbrd.CF_Text));
end;

function F_ClipboardGetText(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := '';
  if Clipboard.HasFormat(Clipbrd.CF_Text) then
    Result.str := Clipboard.AsText;
end;

function F_ClipboardSetText(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Clipboard.AsText := args[0].str;
end;

function F_DateCurrentDateTime(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Now;
end;

function F_DateCurrentDate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Date;
end;

function F_DateCurrentTime(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Time;
end;

function F_DateCreateDateTime(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if IsValidDateTime(
    Round(args[0].val), Round(args[1].val), Round(args[2].val),
    Round(args[3].val), Round(args[4].val), Round(args[5].val), 0) then
  begin
    Result.val := EncodeDateTime(
      Round(args[0].val), Round(args[1].val), Round(args[2].val),
      Round(args[3].val), Round(args[4].val), Round(args[5].val), 0);
  end;
end;

function F_DateCreateDate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if IsValidDate(Round(args[0].val), Round(args[1].val), Round(args[2].val)) then
    Result.val := EncodeDate(Round(args[0].val), Round(args[1].val), Round(args[2].val));
end;

function F_DateCreateTime(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if IsValidTime(Round(args[0].val), Round(args[1].val), Round(args[2].val), 0) then
    Result.val := EncodeTime(Round(args[0].val), Round(args[1].val), Round(args[2].val), 0);
end;

function F_DateValidDateTime(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(IsValidDateTime(
    Round(args[0].val), Round(args[1].val), Round(args[2].val),
    Round(args[3].val), Round(args[4].val), Round(args[5].val), 0));
end;

function F_DateValidDate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(IsValidDate(Round(args[0].val), Round(args[1].val), Round(args[2].val)));
end;

function F_DateValidTime(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(IsValidTime(Round(args[0].val), Round(args[1].val), Round(args[2].val), 0));
end;

function F_DateIncYear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := IncYear(args[0].val, Round(args[1].val));
end;

function F_DateIncMonth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := IncMonth(args[0].val, Round(args[1].val));
end;

function F_DateIncWeek(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := IncWeek(args[0].val, Round(args[1].val));
end;

function F_DateIncDay(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := IncDay(args[0].val, Round(args[1].val));
end;

function F_DateIncHour(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := IncHour(args[0].val, Round(args[1].val));
end;

function F_DateIncMinute(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := IncMinute(args[0].val, Round(args[1].val));
end;

function F_DateIncSecond(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := IncSecond(args[0].val, Round(args[1].val));
end;

function F_DateGetYear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  y, m, d: Word;
begin
  DecodeDate(args[0].val, y, m, d);
  Result.kind := VALUE_REAL;
  Result.val := y;
end;

function F_DateGetMonth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  y, m, d: Word;
begin
  DecodeDate(args[0].val, y, m, d);
  Result.kind := VALUE_REAL;
  Result.val := m;
end;

function F_DateGetWeek(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := WeekOfTheYear(args[0].val);
end;

function F_DateGetDay(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  y, m, d: Word;
begin
  DecodeDate(args[0].val, y, m, d);
  Result.kind := VALUE_REAL;
  Result.val := d;
end;

function F_DateGetHour(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  h, m, s, ms: Word;
begin
  DecodeTime(args[0].val, h, m, s, ms);
  Result.kind := VALUE_REAL;
  Result.val := h;
end;

function F_DateGetMinute(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  h, m, s, ms: Word;
begin
  DecodeTime(args[0].val, h, m, s, ms);
  Result.kind := VALUE_REAL;
  Result.val := m;
end;

function F_DateGetSecond(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  h, m, s, ms: Word;
begin
  DecodeTime(args[0].val, h, m, s, ms);
  Result.kind := VALUE_REAL;
  Result.val := s;
end;

function F_DateGetWeekday(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := DayOfWeek(args[0].val);
end;

function F_DateGetDayOfYear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := DayOfTheYear(args[0].val);
end;

function F_DateGetHourOfYear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := HourOfTheYear(args[0].val);
end;

function F_DateGetMinuteOfYear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := MinuteOfTheYear(args[0].val);
end;

function F_DateGetSecondOfYear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := SecondOfTheYear(args[0].val);
end;

function F_DateYearSpan(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := YearSpan(args[0].val, args[1].val);
end;

function F_DateMonthSpan(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := MonthSpan(args[0].val, args[1].val);
end;

function F_DateWeekSpan(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := WeekSpan(args[0].val, args[1].val);
end;

function F_DateDaySpan(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := DaySpan(args[0].val, args[1].val);
end;

function F_DateHourSpan(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := HourSpan(args[0].val, args[1].val);
end;

function F_DateMinuteSpan(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := MinuteSpan(args[0].val, args[1].val);
end;

function F_DateSecondSpan(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := SecondSpan(args[0].val, args[1].val);
end;

function F_DateCompareDateTime(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := CompareDateTime(args[0].val, args[1].val);
end;

function F_DateCompareDate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := CompareDate(args[0].val, args[1].val);
end;

function F_DateCompareTime(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := CompareTime(args[0].val, args[1].val);
end;

function F_DateDateOf(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := DateOf(args[0].val);
end;

function F_DateTimeOf(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := TimeOf(args[0].val);
end;

function F_DateDateTimeString(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := DateTimeToStr(args[0].val);
end;

function F_DateDateString(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := DateToStr(args[0].val);
end;

function F_DateTimeString(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := TimeToStr(args[0].val);
end;

function F_DateDaysInMonth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := DaysInMonth(args[0].val);
end;

function F_DateDaysInYear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := DaysInYear(args[0].val);
end;

function F_DateLeapYear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(IsInLeapYear(args[0].val));
end;

function F_DateIsToday(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(IsToday(args[0].val));
end;

procedure InitMiscFunctions;
begin
  Function_Add('event_inherited', F_EventInherited, 0, False);
  Function_Add('event_perform', F_EventPerform, 2, False);
  Function_Add('event_user', F_EventUser, 1, False);
  Function_Add('event_perform_object', F_EventObject, 3, False);
  Function_Add('external_define', F_ExternalDefine, -1, True);
  Function_Add('external_call', F_ExternalCall, -1, True);
  Function_Add('external_free', F_ExternalFree, 1, True);
  Function_Add('external_define0', F_ExternalDefine0, 3, True);
  Function_Add('external_call0', F_ExternalCall0, 1, True);
  Function_Add('external_define1', F_ExternalDefine1, 4, True);
  Function_Add('external_call1', F_ExternalCall1, 2, True);
  Function_Add('external_define2', F_ExternalDefine2, 5, True);
  Function_Add('external_call2', F_ExternalCall2, 3, True);
  Function_Add('external_define3', F_ExternalDefine3, 6, True);
  Function_Add('external_call3', F_ExternalCall3, 4, True);
  Function_Add('external_define4', F_ExternalDefine4, 7, True);
  Function_Add('external_call4', F_ExternalCall4, 5, True);
  Function_Add('external_define5', F_ExternalDefine5, 3, True);
  Function_Add('external_call5', F_ExternalCall5, 6, True);
  Function_Add('external_define6', F_ExternalDefine6, 3, True);
  Function_Add('external_call6', F_ExternalCall6, 7, True);
  Function_Add('external_define7', F_ExternalDefine7, 3, True);
  Function_Add('external_call7', F_ExternalCall7, 8, True);
  Function_Add('external_define8', F_ExternalDefine8, 3, True);
  Function_Add('external_call8', F_ExternalCall8, 9, True);
  Function_Add('execute_string', F_ExecuteString, -1, False);
  Function_Add('execute_file', F_ExecuteFile, -1, False);
  Function_Add('get_function_address', F_GetFunctionAddress, 1, True);
  Function_Add('set_application_title', F_SetApplicationTitle, 1, False);
  Function_Add('window_handle', F_WindowHandle, 0, False);
  Function_Add('show_debug_message', F_ShowDebugMessage, 1, False);
  Function_Add('set_program_priority', F_SetProgramPriority, 1, False);
  Function_Add('variable_global_exists', F_VariableGlobalExists, 1, False);
  Function_Add('variable_global_get', F_VariableGlobalGet, 1, False);
  Function_Add('variable_global_array_get', F_VariableGlobalArrayGet, 2, False);
  Function_Add('variable_global_array2_get', F_VariableGlobalArray2Get, 3, False);
  Function_Add('variable_global_set', F_VariableGlobalSet, 2, False);
  Function_Add('variable_global_array_set', F_VariableGlobalArraySet, 3, False);
  Function_Add('variable_global_array2_set', F_VariableGlobalArray2Set, 4, False);
  Function_Add('variable_local_exists', F_VariableLocalExists, 1, False);
  Function_Add('variable_local_get', F_VariableLocalGet, 1, False);
  Function_Add('variable_local_array_get', F_VariableLocalArrayGet, 2, False);
  Function_Add('variable_local_array2_get', F_VariableLocalArray2Get, 3, False);
  Function_Add('variable_local_set', F_VariableLocalSet, 2, False);
  Function_Add('variable_local_array_set', F_VariableLocalArraySet, 3, False);
  Function_Add('variable_local_array2_set', F_VariableLocalArray2Set, 4, False);
  Function_Add('clipboard_has_text', F_ClipboardHasText, 0, False);
  Function_Add('clipboard_set_text', F_ClipboardSetText, 1, False);
  Function_Add('clipboard_get_text', F_ClipboardGetText, 0, False);
  Function_Add('date_current_datetime', F_DateCurrentDateTime, 0, False);
  Function_Add('date_current_date', F_DateCurrentDate, 0, False);
  Function_Add('date_current_time', F_DateCurrentTime, 0, False);
  Function_Add('date_create_datetime', F_DateCreateDateTime, 6, False);
  Function_Add('date_create_date', F_DateCreateDate, 3, False);
  Function_Add('date_create_time', F_DateCreateTime, 3, False);
  Function_Add('date_valid_datetime', F_DateValidDateTime, 6, False);
  Function_Add('date_valid_date', F_DateValidDate, 3, False);
  Function_Add('date_valid_time', F_DateValidTime, 3, False);
  Function_Add('date_inc_year', F_DateIncYear, 2, False);
  Function_Add('date_inc_month', F_DateIncMonth, 2, False);
  Function_Add('date_inc_week', F_DateIncWeek, 2, False);
  Function_Add('date_inc_day', F_DateIncDay, 2, False);
  Function_Add('date_inc_hour', F_DateIncHour, 2, False);
  Function_Add('date_inc_minute', F_DateIncMinute, 2, False);
  Function_Add('date_inc_second', F_DateIncSecond, 2, False);
  Function_Add('date_get_year', F_DateGetYear, 1, False);
  Function_Add('date_get_month', F_DateGetMonth, 1, False);
  Function_Add('date_get_week', F_DateGetWeek, 1, False);
  Function_Add('date_get_day', F_DateGetDay, 1, False);
  Function_Add('date_get_hour', F_DateGetHour, 1, False);
  Function_Add('date_get_minute', F_DateGetMinute, 1, False);
  Function_Add('date_get_second', F_DateGetSecond, 1, False);
  Function_Add('date_get_weekday', F_DateGetWeekday, 1, False);
  Function_Add('date_get_day_of_year', F_DateGetDayOfYear, 1, False);
  Function_Add('date_get_hour_of_year', F_DateGetHourOfYear, 1, False);
  Function_Add('date_get_minute_of_year', F_DateGetMinuteOfYear, 1, False);
  Function_Add('date_get_second_of_year', F_DateGetSecondOfYear, 1, False);
  Function_Add('date_year_span', F_DateYearSpan, 2, False);
  Function_Add('date_month_span', F_DateMonthSpan, 2, False);
  Function_Add('date_week_span', F_DateWeekSpan, 2, False);
  Function_Add('date_day_span', F_DateDaySpan, 2, False);
  Function_Add('date_hour_span', F_DateHourSpan, 2, False);
  Function_Add('date_minute_span', F_DateMinuteSpan, 2, False);
  Function_Add('date_second_span', F_DateSecondSpan, 2, False);
  Function_Add('date_compare_datetime', F_DateCompareDateTime, 2, False);
  Function_Add('date_compare_date', F_DateCompareDate, 2, False);
  Function_Add('date_compare_time', F_DateCompareTime, 2, False);
  Function_Add('date_date_of', F_DateDateOf, 1, False);
  Function_Add('date_time_of', F_DateTimeOf, 1, False);
  Function_Add('date_datetime_string', F_DateDateTimeString, 1, False);
  Function_Add('date_date_string', F_DateDateString, 1, False);
  Function_Add('date_time_string', F_DateTimeString, 1, False);
  Function_Add('date_days_in_month', F_DateDaysInMonth, 1, False);
  Function_Add('date_days_in_year', F_DateDaysInYear, 1, False);
  Function_Add('date_leap_year', F_DateLeapYear, 1, False);
  Function_Add('date_is_today', F_DateIsToday, 1, False);
end;

initialization
  InitMiscFunctions;

end.
