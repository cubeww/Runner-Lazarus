unit Code_Main;

{$mode delphi}

interface

uses
  SysUtils;

const
  VALUE_REAL   = 0;
  VALUE_STRING = 1;

  CODE_PROGRAM  = 1;
  CODE_EXPR     = 2;
  CODE_CONSTANT = 3;

  // AST token kinds (matching YoYo70 binary)
  TOKEN_NONE       = -1;
  TOKEN_EOF        = -2;
  TOKEN_CONSTANT   = 5;
  TOKEN_FUNCTION   = 6;
  TOKEN_VARIABLE   = 7;
  TOKEN_OPTVAR     = 8;
  TOKEN_IF         = 13;
  TOKEN_WHILE      = 16;
  TOKEN_DO         = 17;
  TOKEN_FOR        = 18;
  TOKEN_REPEAT     = 20;
  TOKEN_EXIT       = 21;
  TOKEN_BREAK      = 22;
  TOKEN_CONTINUE   = 23;
  TOKEN_WITH       = 24;
  TOKEN_RETURN     = 25;
  TOKEN_SWITCH     = 26;
  TOKEN_CASE       = 27;
  TOKEN_DEFAULT    = 28;
  TOKEN_VAR        = 29;
  TOKEN_GLOBALVAR  = 30;
  TOKEN_ASSIGN     = 101;
  TOKEN_BLOCK      = 1000;
  TOKEN_UNARY      = 1010;
  TOKEN_BINARY     = 1011;

type
  RValue = record
    kind: Integer;
    val: Real;
    str: string;
  end;
  PRValue = ^RValue;

  PRToken = ^RToken;
  PRTokenList = ^RTokenList;

  RToken = record
    kind: Integer;
    ind: Integer;
    ind2: Integer;
    val: RValue;
    numb: Integer;
    subs: PRTokenList;
    pos: Integer;
  end;

  RTokenList = array of RToken;

  CCode = class
  public
    kind: Integer;
    compiled: Boolean;
    text: string;
    token: RToken;
    val: RValue;
    argcount: Integer;
    varargs: Boolean;
    constructor Create(str: string; expr: Boolean);
    destructor Destroy; override;
    function Compile: Boolean;
    function GetText: string;
  end;

var
  argument: array[0..15] of RValue;
  argument_count: Integer = 0;
  argument_relative: Boolean = False;
  Code_MaxArg: Integer = -1;
  Code_VarArgs: Boolean = False;

procedure Str_SetKey(seed: Integer);
function Str_Encrypt(str: string): string;
function Str_Decrypt(str: string): string;
procedure Code_Token_Init(var tok: RToken; p: Integer);
procedure Code_Token_Clear(var tok: RToken);
function RValueToString(const v: RValue): string;

implementation

uses
  Code_Phase1, Code_Phase2, Code_Phase3, Code_Phase4, Code_Error, Run_Global;

var
  map1: array[0..255] of Byte;
  map2: array[0..255] of Byte;

procedure Str_SetKey(seed: Integer);
var
  a, b, i, j: Integer;
  t: Byte;
begin
  a := 6 + (seed mod 250);
  if a < 0 then Inc(a, 256);
  b := seed div 250;
  if b < 0 then Inc(b, 256);
  for i := 0 to 255 do map1[i] := i;
  for i := 0 to 255 do map2[i] := i;
  for i := 1 to 10000 do
  begin
    j := 1 + ((i * a + b) mod 254);
    t := map1[j];
    map1[j] := map1[j + 1];
    map1[j + 1] := t;
  end;
  for i := 1 to 255 do
    map2[map1[i]] := i;
end;

function Str_Encrypt(str: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Length(str) do
    Result := Result + Chr(map1[Ord(str[i])]);
end;

function Str_Decrypt(str: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Length(str) do
    Result := Result + Chr(map2[Ord(str[i])]);
end;

procedure Code_Token_Init(var tok: RToken; p: Integer);
begin
  tok.kind := -1;
  tok.numb := 0;
  tok.subs := nil;
  tok.pos := p;
end;

function RValueToString(const v: RValue): string;
var
  fs: TFormatSettings;
  iv: Int64;
begin
  if v.kind = VALUE_STRING then
    Result := v.str
  else if (v.val >= -9e18) and (v.val <= 9e18) then
  begin
    iv := Round(v.val);
    if v.val = iv then
      Result := IntToStr(iv)
    else
    begin
      fs := Default(TFormatSettings);
      fs.DecimalSeparator := '.';
      Result := FloatToStrF(v.val, ffFixed, 10, 2, fs);
    end;
  end
  else
  begin
    fs := Default(TFormatSettings);
    fs.DecimalSeparator := '.';
    Result := FloatToStrF(v.val, ffFixed, 10, 2, fs);
  end;
end;

procedure Code_Token_Clear(var tok: RToken);
var
  i: Integer;
begin
  for i := 0 to tok.numb - 1 do
    Code_Token_Clear(tok.subs^[i]);
  if tok.numb > 0 then
  begin
    SetLength(tok.subs^, 0);
    Finalize(tok.subs^);
    FreeMem(tok.subs);
    tok.subs := nil;
    tok.numb := 0;
  end;
  tok.kind := -1;
  tok.val.kind := 0;
  tok.val.str := '';
end;

{ CCode }

constructor CCode.Create(str: string; expr: Boolean);
begin
  inherited Create;
  text := Str_Encrypt(str);
  compiled := False;
  argcount := 0;
  varargs := False;
  if expr then
    kind := CODE_EXPR
  else
    kind := CODE_PROGRAM;
end;

destructor CCode.Destroy;
begin
  if compiled then
    Code_Token_Clear(token);
  inherited Destroy;
end;

function CCode.Compile: Boolean;
var
  list1: RTokenList1;
  list2: RTokenList2;
begin
  Result := False;
  Code_MaxArg := -1;
  Code_VarArgs := False;
  if compiled then
  begin
    Code_Report_Error(Self, 0, 'Internal Error: Recompiling compiled code.');
    G_Code_Error_Occured := True;
    Exit;
  end;

  if not Code_Convert1(Self, list1) then
  begin
    Code_Report_Error(Self, 0, 'Code_Convert1 FAILED. :: CCode.Compile');
    Exit;
  end;

  if not Code_Convert2(Self, list1, list2) then
  begin
    Code_Report_Error(Self, 0, 'Code_Convert2 FAILED. :: CCode.Compile');
    Exit;
  end;

  if kind = CODE_PROGRAM then
  begin
    if not Code_Convert3_Program(Self, list2, token) then
    begin
      Code_Report_Error(Self, 0, 'Code_Convert3_Program FAILED. :: CCode.Compile');
      Exit;
    end;
  end
  else
  begin
    if not Code_Convert3_Expression(Self, list2, token) then
    begin
      Code_Report_Error(Self, 0, 'Code_Convert3_Expression FAILED. :: CCode.Compile');
      Exit;
    end;
  end;

  if Code_Optimize(Self, token) then
  begin
    if (kind = CODE_EXPR) and (token.kind = TOKEN_CONSTANT) then
    begin
      val := token.val;
      kind := CODE_CONSTANT;
    end;
    compiled := True;
    argcount := Code_MaxArg + 1;
    varargs := Code_VarArgs;
    SetLength(list1.tokens, 0);
    SetLength(list2.tokens, 0);
    Result := True;
  end
  else
  begin
    Code_Report_Error(Self, 0, 'Code_Optimize FAILED. :: CCode.Compile');
  end;
end;

function CCode.GetText: string;
begin
  Result := Str_Decrypt(text);
end;

initialization
  Str_SetKey(1562);

end.
