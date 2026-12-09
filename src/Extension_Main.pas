unit Extension_Main;

{$mode delphi}

interface

uses
  SysUtils, Code_Main, Extension_Class, Support_Stream;

procedure Extension_Init;
function Extension_Load(s: CStream): Boolean;
function Extension_Prepare: Boolean;
function Extension_Initialize: Boolean;
function Extension_Finalize: Boolean;
function Extension_Function_GetId(name: string): Integer;
function Extension_Function_GetArguments(id: Integer): Integer;
function Extension_Function_GetName(id: Integer): string;
function Extension_Function_Perform(id: Integer; inst, other: TObject; numb: Integer; args: array of RValue; var res: RValue): Boolean;

implementation

uses
  Dialogs, Support_File, Support_DLL, Code_Constant, Code_Exec, Code_Error,
  Instance_Class, Run_Global;

var
  Items: array of CExtensionPackage = nil;
  Number: Integer = 0;
  CallList: array of Integer;
  CallKind: array of Integer;
  CallCode: array of CCode;
  MaxFunction: Integer = 0;

procedure Extension_Init;
var
  i: Integer;
begin
  for i := 0 to Length(Items) - 1 do
    Items[i].Free;
  SetLength(Items, 0);
  Number := 0;
end;

function Extension_Load(s: CStream): Boolean;
var
  i: Integer;
begin
  Result := False;
  Extension_Init;
  if s.ReadInteger = 700 then
  begin
    Number := s.ReadInteger;
    SetLength(Items, Number);
    for i := 0 to Number - 1 do
    begin
      Items[i] := CExtensionPackage.Create;
      if not Items[i].LoadFromExeStream(s) then
      begin
        ShowMessage('Error in loading extension packages.');
        Exit;
      end;
    end;
    Result := True;
  end;
end;

function Extension_Prepare: Boolean;
var
  i, j, k, m: Integer;
  pkg: CExtensionPackage;
  incf: CExtensionFile;
  fn: CExtensionFunction;
  c: CExtensionConstant;
  dir: string;
  atype: array[0..16] of Integer;
  rtype, ctype: Integer;
begin
  Result := False;

  // Register all extension constants
  for i := 0 to Number - 1 do
  begin
    pkg := Items[i];
    for j := 0 to pkg.cincludes - 1 do
    begin
      incf := pkg.GetIncludes(j);
      for k := 0 to incf.cconstants - 1 do
      begin
        c := incf.GetConstant(k);
        Code_Constant_Add(c.name, c.value);
      end;
    end;
  end;

  // Find maximum extension function ID
  MaxFunction := 0;
  for i := 0 to Number - 1 do
  begin
    pkg := Items[i];
    for j := 0 to pkg.cincludes - 1 do
    begin
      incf := pkg.GetIncludes(j);
      for k := 0 to incf.cfunctions - 1 do
      begin
        fn := incf.GetFunction(k);
        if fn.id > MaxFunction then
          MaxFunction := fn.id;
      end;
    end;
  end;

  SetLength(CallList, MaxFunction + 1);
  SetLength(CallKind, MaxFunction + 1);
  SetLength(CallCode, MaxFunction + 1);
  for i := 0 to MaxFunction do
  begin
    CallList[i] := -1;
    CallKind[i] := 0;
    CallCode[i] := nil;
  end;

  // Bind DLL functions and compile GML extension scripts
  for i := 0 to Number - 1 do
  begin
    pkg := Items[i];
    dir := File_TempDir + PathDelim + pkg.folder + PathDelim;
    for j := 0 to pkg.cincludes - 1 do
    begin
      incf := pkg.GetIncludes(j);
      for k := 0 to incf.cfunctions - 1 do
      begin
        fn := incf.GetFunction(k);
        if incf.kind = 1 then
        begin
          // External DLL function
          for m := 0 to 16 do
          begin
            if fn.GetArgType(m) = 1 then
              atype[m] := ty_string
            else
              atype[m] := ty_real;
          end;
          if fn.returntype = 1 then
            rtype := ty_string
          else
            rtype := ty_real;
          if fn.kind = 12 then
            ctype := dll_cdecl
          else
            ctype := dll_stdcall;
          CallList[fn.id] := DLL_Define(dir + incf.filename, fn.extname, ctype, fn.argcount, atype, rtype);
          CallKind[fn.id] := 0;
        end
        else if incf.kind = 2 then
        begin
          // GML script function
          CallCode[fn.id] := nil;
          if fn.script <> '' then
          begin
            CallCode[fn.id] := CCode.Create(fn.script, False);
            fn.script := '';
            if not CallCode[fn.id].Compile then
            begin
              Error_Show('COMPILATION ERROR in extension package ' + pkg.name + #13 + Code_Error_String, True);
              Exit;
            end;
            CallKind[fn.id] := 1;
          end;
        end;
      end;
    end;
  end;

  Result := True;
end;

function Extension_Initialize: Boolean;
var
  i, j, k: Integer;
  pkg: CExtensionPackage;
  incf: CExtensionFile;
  fn: CExtensionFunction;
  inst: CInstance;
  args: array[0..15] of RValue;
  res: RValue;
begin
  Result := False;
  for k := 0 to 15 do
  begin
    args[k].kind := VALUE_REAL;
    args[k].val := 0.0;
    args[k].str := '';
  end;
  for i := 0 to Number - 1 do
  begin
    pkg := Items[i];
    for j := 0 to pkg.cincludes - 1 do
    begin
      incf := pkg.GetIncludes(j);
      if incf.init <> '' then
      begin
        if Secure_Mode then
        begin
          Error_Show('In secure mode you cannot use extension packages.', True);
          Exit;
        end;
        fn := incf.FunctionFindName(incf.init);
        if fn = nil then
        begin
          Error_Show('Could not locate initialization function ' + incf.init, True);
          Exit;
        end;
        inst := CInstance.Create(0.0, 0.0, 0, 0);
        try
          if not Extension_Function_Perform(fn.id, inst, inst, 0, args, res) then
          begin
            Error_Show(Code_Error_String, True);
            Exit;
          end;
        finally
          inst.Free;
        end;
      end;
    end;
  end;
  Result := True;
end;

function Extension_Finalize: Boolean;
var
  i, j, k: Integer;
  pkg: CExtensionPackage;
  incf: CExtensionFile;
  fn: CExtensionFunction;
  inst: CInstance;
  args: array[0..15] of RValue;
  res: RValue;
begin
  Result := False;
  for k := 0 to 15 do
  begin
    args[k].kind := VALUE_REAL;
    args[k].val := 0.0;
    args[k].str := '';
  end;
  for i := 0 to Number - 1 do
  begin
    pkg := Items[i];
    for j := 0 to pkg.cincludes - 1 do
    begin
      incf := pkg.GetIncludes(j);
      if incf.final <> '' then
      begin
        if Secure_Mode then
        begin
          Error_Show('In secure mode you cannot use extension packages.', True);
          Exit;
        end;
        fn := incf.FunctionFindName(incf.final);
        if fn = nil then
        begin
          Error_Show('Could not locate finalization function ' + incf.final, True);
          Exit;
        end;
        inst := CInstance.Create(0.0, 0.0, 0, 0);
        try
          if not Extension_Function_Perform(fn.id, inst, inst, 0, args, res) then
          begin
            Error_Show(Code_Error_String, True);
            Exit;
          end;
        finally
          inst.Free;
        end;
      end;
    end;
  end;
  Result := True;
end;

function Extension_Function_GetId(name: string): Integer;
var
  i: Integer;
  fn: CExtensionFunction;
begin
  Result := -1;
  for i := 0 to Number - 1 do
  begin
    fn := Items[i].FunctionFindName(name);
    if fn <> nil then
    begin
      Result := fn.id;
      if Result >= 0 then
        Exit;
    end;
  end;
end;

function Extension_Function_GetArguments(id: Integer): Integer;
var
  i: Integer;
  fn: CExtensionFunction;
begin
  Result := -100;
  for i := 0 to Number - 1 do
  begin
    fn := Items[i].FunctionFindId(id);
    if fn <> nil then
    begin
      Result := fn.argcount;
      if Result >= 0 then
        Exit;
    end;
  end;
end;

function Extension_Function_GetName(id: Integer): string;
var
  i: Integer;
  fn: CExtensionFunction;
begin
  Result := '';
  for i := 0 to Number - 1 do
  begin
    fn := Items[i].FunctionFindId(id);
    if fn <> nil then
    begin
      Result := fn.name;
      if Result <> '' then
        Exit;
    end;
  end;
end;

function Extension_Function_Perform(id: Integer; inst, other: TObject; numb: Integer; args: array of RValue; var res: RValue): Boolean;
var
  oldArgs: array[0..15] of RValue;
  i: Integer;
begin
  Result := False;
  if (id < 0) or (id > MaxFunction) then
    Exit;

  if Secure_Mode then
  begin
    Code_Error_String := 'In secure mode you cannot use extension packages.';
    Exit;
  end;

  if not Registered_Mode then
  begin
    Code_Error_String := 'Extension packages can only be used in the Pro Edition.';
    Exit;
  end;

  if CallKind[id] = 0 then
  begin
    res := DLL_Call(CallList[id], numb, args);
    Result := True;
  end
  else if CallCode[id] <> nil then
  begin
    for i := 0 to 15 do
      oldArgs[i] := argument[i];

    for i := 0 to numb - 1 do
      if i <= 15 then
        argument[i] := args[i];

    for i := numb to 15 do
    begin
      argument[i].kind := VALUE_REAL;
      argument[i].val := 0.0;
    end;

    Result := Code_Execute_Special(CInstance(inst), CInstance(other), CallCode[id], res);
    if not Result then
      Code_Error_String := 'In extension function ' + Extension_Function_GetName(id) + ':' + #13 + Code_Error_String;

    for i := 0 to 15 do
      argument[i] := oldArgs[i];
  end;
end;

end.
