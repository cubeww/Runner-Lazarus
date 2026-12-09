unit Extension_Class;

{$mode delphi}

interface

uses
  SysUtils, Classes, Support_Stream, Support_File;

type
  CExtensionConstant = class
  public
    s_name: string;
    s_value: string;

    constructor Create;
    procedure Clear;
    function LoadFromExeStream(s: CStream): Boolean;
    destructor Destroy; override;

    property name: string read s_name write s_name;
    property value: string read s_value write s_value;
  end;

  CExtensionFunction = class
  public
    s_name: string;
    s_extname: string;
    s_kind: Integer;
    s_id: Integer;
    s_argcount: Integer;
    s_argtype: array[0..16] of Integer;
    s_returntype: Integer;
    s_script: string;

    function GetArgType(i: Integer): Integer;
    constructor Create;
    procedure Clear;
    function LoadFromExeStream(s: CStream): Boolean;
    destructor Destroy; override;

    property name: string read s_name write s_name;
    property extname: string read s_extname write s_extname;
    property kind: Integer read s_kind write s_kind;
    property id: Integer read s_id write s_id;
    property argcount: Integer read s_argcount write s_argcount;
    property argtype[i: Integer]: Integer read GetArgType;
    property returntype: Integer read s_returntype write s_returntype;
    property script: string read s_script write s_script;
  end;

  CExtensionFile = class
  public
    s_filename: string;
    s_kind: Integer;
    s_init: string;
    s_final: string;
    s_functions: array of CExtensionFunction;
    s_cfunctions: Integer;
    s_constants: array of CExtensionConstant;
    s_cconstants: Integer;

    function GetFunction(i: Integer): CExtensionFunction;
    procedure SetCFunctions(n: Integer);
    function GetConstant(i: Integer): CExtensionConstant;
    procedure SetCConstants(n: Integer);
    constructor Create;
    procedure Clear;
    function LoadFromExeStream(s: CStream): Boolean;
    function FunctionFindName(name: string): CExtensionFunction;
    function FunctionFindId(id: Integer): CExtensionFunction;
    procedure CreateScripts(ms: TMemoryStream);
    destructor Destroy; override;

    property filename: string read s_filename write s_filename;
    property kind: Integer read s_kind write s_kind;
    property init: string read s_init write s_init;
    property final: string read s_final write s_final;
    property functions[i: Integer]: CExtensionFunction read GetFunction;
    property cfunctions: Integer read s_cfunctions write SetCFunctions;
    property constants[i: Integer]: CExtensionConstant read GetConstant;
    property cconstants: Integer read s_cconstants write SetCConstants;
  end;

  CExtensionPackage = class
  public
    s_name: string;
    s_folder: string;
    s_includes: array of CExtensionFile;
    s_cincludes: Integer;

    function GetIncludes(i: Integer): CExtensionFile;
    procedure SetCIncludes(n: Integer);
    constructor Create;
    procedure Clear;
    function LoadFromExeStream(s: CStream): Boolean;
    function FunctionFindName(name: string): CExtensionFunction;
    function FunctionFindId(id: Integer): CExtensionFunction;
    destructor Destroy; override;

    property name: string read s_name write s_name;
    property folder: string read s_folder write s_folder;
    property includes[i: Integer]: CExtensionFile read GetIncludes;
    property cincludes: Integer read s_cincludes write SetCIncludes;
  end;

implementation

{ CExtensionConstant }

constructor CExtensionConstant.Create;
begin
  Clear;
end;

procedure CExtensionConstant.Clear;
begin
  s_name := '';
  s_value := '';
end;

function CExtensionConstant.LoadFromExeStream(s: CStream): Boolean;
begin
  Result := False;
  Clear;
  if s.ReadInteger = 700 then
  begin
    s_name := s.ReadString;
    s_value := s.ReadString;
    Result := True;
  end;
end;

destructor CExtensionConstant.Destroy;
begin
  inherited Destroy;
end;

{ CExtensionFunction }

function CExtensionFunction.GetArgType(i: Integer): Integer;
begin
  if (i >= 0) and (i < 16) then
    Result := s_argtype[i]
  else
    Result := 2;
end;

constructor CExtensionFunction.Create;
begin
  Clear;
end;

procedure CExtensionFunction.Clear;
var
  i: Integer;
begin
  s_name := '';
  s_extname := '';
  s_kind := 0;
  s_argcount := -1;
  for i := 0 to 16 do
    s_argtype[i] := 2;
  s_returntype := 2;
  s_script := '';
end;

function CExtensionFunction.LoadFromExeStream(s: CStream): Boolean;
var
  i: Integer;
begin
  Result := False;
  Clear;
  if s.ReadInteger = 700 then
  begin
    s_name := s.ReadString;
    s_extname := s.ReadString;
    s_kind := s.ReadInteger;
    s_id := s.ReadInteger;
    s_argcount := s.ReadInteger;
    for i := 0 to 16 do
      s_argtype[i] := s.ReadInteger;
    s_returntype := s.ReadInteger;
    if (s_returntype < 1) or (s_returntype > 2) then
      s_returntype := 2;
    Result := True;
  end;
end;

destructor CExtensionFunction.Destroy;
begin
  inherited Destroy;
end;

{ CExtensionFile }

function CExtensionFile.GetFunction(i: Integer): CExtensionFunction;
begin
  if (i >= 0) and (i < s_cfunctions) then
    Result := s_functions[i]
  else
    Result := nil;
end;

procedure CExtensionFile.SetCFunctions(n: Integer);
var
  i: Integer;
begin
  if n < 0 then
    n := 0;
  if s_cfunctions > n then
    for i := n to s_cfunctions - 1 do
      s_functions[i].Free;
  SetLength(s_functions, n);
  if s_cfunctions < n then
    for i := s_cfunctions to n - 1 do
      s_functions[i] := CExtensionFunction.Create;
  s_cfunctions := n;
end;

function CExtensionFile.GetConstant(i: Integer): CExtensionConstant;
begin
  if (i >= 0) and (i < s_cconstants) then
    Result := s_constants[i]
  else
    Result := nil;
end;

procedure CExtensionFile.SetCConstants(n: Integer);
var
  i: Integer;
begin
  if n < 0 then
    n := 0;
  if s_cconstants > n then
    for i := n to s_cconstants - 1 do
      s_constants[i].Free;
  SetLength(s_constants, n);
  if s_cconstants < n then
    for i := s_cconstants to n - 1 do
      s_constants[i] := CExtensionConstant.Create;
  s_cconstants := n;
end;

constructor CExtensionFile.Create;
begin
  Clear;
  SetLength(s_functions, 0);
  s_cfunctions := 0;
  SetLength(s_constants, 0);
  s_cconstants := 0;
end;

procedure CExtensionFile.Clear;
begin
  s_filename := '';
  s_kind := 0;
  s_init := '';
  s_final := '';
  SetCFunctions(0);
  SetCConstants(0);
end;

function CExtensionFile.LoadFromExeStream(s: CStream): Boolean;
var
  i: Integer;
begin
  Result := False;
  Clear;
  if s.ReadInteger = 700 then
  begin
    s_filename := s.ReadString;
    s_kind := s.ReadInteger;
    s_init := s.ReadString;
    s_final := s.ReadString;
    SetCFunctions(s.ReadInteger);
    for i := 0 to s_cfunctions - 1 do
      s_functions[i].LoadFromExeStream(s);
    SetCConstants(s.ReadInteger);
    for i := 0 to s_cconstants - 1 do
      s_constants[i].LoadFromExeStream(s);
    Result := True;
  end;
end;

function CExtensionFile.FunctionFindName(name: string): CExtensionFunction;
var
  i: Integer;
begin
  for i := 0 to s_cfunctions - 1 do
  begin
    if s_functions[i].s_name = name then
    begin
      Result := s_functions[i];
      Exit;
    end;
  end;
  Result := nil;
end;

function CExtensionFile.FunctionFindId(id: Integer): CExtensionFunction;
var
  i: Integer;
begin
  for i := 0 to s_cfunctions - 1 do
  begin
    if s_functions[i].s_id = id then
    begin
      Result := s_functions[i];
      Exit;
    end;
  end;
  Result := nil;
end;

procedure CExtensionFile.CreateScripts(ms: TMemoryStream);
var
  i, ind: Integer;
  sl: TStringList;
  line, fname, script: string;
  p: PChar;
  ch: Char;
begin
  for i := 0 to s_cfunctions - 1 do
    s_functions[i].s_script := '';
  if s_kind = 2 then
  begin
    sl := TStringList.Create;
    line := '';
    p := PChar(ms.Memory);
    for i := 0 to ms.Size - 1 do
    begin
      ch := p[i];
      if ch = #13 then
      begin
        sl.Add(line);
        line := '';
      end
      else if ch <> #10 then
        line := line + ch;
    end;
    ind := 0;
    while (ind < sl.Count) and (Pos('#define', sl[ind]) <> 1) do
      Inc(ind);
    while ind < sl.Count do
    begin
      fname := Trim(Copy(sl[ind], 8, 100000));
      script := '';
      Inc(ind);
      while ind < sl.Count do
      begin
        if Pos('#define', sl[ind]) = 1 then
          Break;
        if script <> '' then
          script := script + #13 + #10;
        script := script + sl[ind];
        Inc(ind);
      end;
      for i := 0 to s_cfunctions - 1 do
      begin
        if s_functions[i].s_extname = fname then
          s_functions[i].s_script := script;
      end;
    end;
    sl.Free;
  end;
end;

destructor CExtensionFile.Destroy;
begin
  Clear;
  inherited Destroy;
end;

{ CExtensionPackage }

function CExtensionPackage.GetIncludes(i: Integer): CExtensionFile;
begin
  if (i >= 0) and (i < s_cincludes) then
    Result := s_includes[i]
  else
    Result := nil;
end;

procedure CExtensionPackage.SetCIncludes(n: Integer);
var
  i: Integer;
begin
  if n < 0 then
    n := 0;
  if s_cincludes > n then
    for i := n to s_cincludes - 1 do
      s_includes[i].Free;
  SetLength(s_includes, n);
  if s_cincludes < n then
    for i := s_cincludes to n - 1 do
      s_includes[i] := CExtensionFile.Create;
  s_cincludes := n;
end;

constructor CExtensionPackage.Create;
begin
  SetLength(s_includes, 0);
  s_cincludes := 0;
  Clear;
end;

procedure CExtensionPackage.Clear;
begin
  s_name := '';
  s_folder := 'temp' + IntToStr(Random(999));
  SetCIncludes(0);
end;

function CExtensionPackage.LoadFromExeStream(s: CStream): Boolean;
var
  i, j, k, seed: Integer;
  fn: CExtensionFunction;
  dir: string;
  ms: TMemoryStream;
  cs: CStream;
begin
  Result := False;
  Clear;
  if s.ReadInteger = 700 then
  begin
    s_name := s.ReadString;
    s_folder := s.ReadString;
    SetCIncludes(s.ReadInteger);
    for i := 0 to s_cincludes - 1 do
      s_includes[i].LoadFromExeStream(s);
    for i := 0 to s_cincludes - 1 do
    begin
      for j := 0 to s_includes[i].s_cfunctions - 1 do
      begin
        fn := s_includes[i].s_functions[j];
        fn.s_name := Trim(fn.s_name);
        fn.s_extname := Trim(fn.s_extname);
        if fn.s_extname = '' then
          fn.s_extname := fn.s_name;
        if fn.s_argcount > 4 then
          for k := 0 to 16 do
            fn.s_argtype[k] := 2;
      end;
    end;
    dir := File_TempDir + PathDelim + s_folder;
    ms := s.ReadStream;
    cs := CStream.Create;
    cs.CopyFrom(ms, 0);
    cs.Position := 0;
    ms.Free;
    seed := cs.ReadInteger;
    cs.Decrypt(seed, cs.Position + 1, 0);
    ForceDirectories(dir);
    for i := 0 to s_cincludes - 1 do
    begin
      if s_includes[i].s_kind <> 3 then
        ms := cs.ReadStreamC;
      if (s_includes[i].s_kind = 1) or (s_includes[i].s_kind = 4) then
        ms.SaveToFile(dir + PathDelim + s_includes[i].s_filename)
      else if s_includes[i].s_kind = 2 then
        s_includes[i].CreateScripts(ms);
      if s_includes[i].s_kind <> 3 then
        ms.Free;
    end;
    cs.Free;
    Result := True;
  end;
end;

function CExtensionPackage.FunctionFindName(name: string): CExtensionFunction;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to s_cincludes - 1 do
  begin
    Result := s_includes[i].FunctionFindName(name);
    if Result <> nil then
      Break;
  end;
end;

function CExtensionPackage.FunctionFindId(id: Integer): CExtensionFunction;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to s_cincludes - 1 do
  begin
    Result := s_includes[i].FunctionFindId(id);
    if Result <> nil then
      Break;
  end;
end;

destructor CExtensionPackage.Destroy;
begin
  Clear;
  inherited Destroy;
end;

initialization
  Randomize;

end.
