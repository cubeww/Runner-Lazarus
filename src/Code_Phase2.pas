unit Code_Phase2;

{$mode delphi}

interface

uses
  SysUtils, Code_Main, Code_Phase1;

type
  RToken2 = record
    kind: Integer;
    ind: Integer;
    val: RValue;
    pos: Integer;
  end;

  RTokenList2 = record
    numb: Integer;
    tokens: array of RToken2;
  end;

function Code_Convert2(code: CCode; var list1: RTokenList1; var list2: RTokenList2): Boolean;

implementation

uses
  Code_Function, Code_Constant, Code_Variable, Code_Error, Run_Global;

function CreateNormalToken(code: CCode; tok: RToken1): RToken2;
begin
  Result.kind := tok.kind;
  Result.pos := tok.pos;
end;

function CreateFunctionToken(code: CCode; tok: RToken1): RToken2;
var
  ind: Integer;
begin
  if Code_Function_Find(tok.str, ind) then
  begin
    Result.kind := 6;
    Result.ind := ind;
  end
  else
  begin
    Code_Report_Error(code, tok.pos, 'Unknown function or script: ' + tok.str + ' :: CreateFunctionToken');
    G_Code_Error_Occured := True;
    Result.kind := -1;
  end;
  Result.pos := tok.pos;
end;

function CreateNameToken(code: CCode; tok: RToken1): RToken2;
var
  val: RValue;
begin
  if Code_Constant_Find(tok.str, val) then
  begin
    Result.kind := 5;
    Result.ind := 0;
    Result.val := val;
  end
  else
  begin
    Result.kind := 7;
    Result.ind := Code_Variable_Find(tok.str);
  end;
  Result.pos := tok.pos;
end;

function CreateValueToken(code: CCode; tok: RToken1): RToken2;
var
  v: Real;
  factor: Real;
  hasdot: Boolean;
  ishex: Boolean;
  i: Integer;
begin
  Result.kind := 5;
  v := 0.0;
  factor := 1.0;
  hasdot := False;
  ishex := False;
  for i := 1 to Length(tok.str) do
  begin
    if tok.str[i] = '$' then
      ishex := True
    else if tok.str[i] = '.' then
      hasdot := True
    else if ishex and (tok.str[i] >= 'A') and (tok.str[i] <= 'F') then
      v := v * 16.0 + 10.0 + Ord(tok.str[i]) - 65.0
    else if ishex and (tok.str[i] >= 'a') and (tok.str[i] <= 'f') then
      v := v * 16.0 + 10.0 + Ord(tok.str[i]) - 97.0
    else if ishex then
      v := v * 16.0 + Ord(tok.str[i]) - 48.0
    else if hasdot then
    begin
      factor := factor / 10.0;
      v := v + (Ord(tok.str[i]) - 48) * factor;
    end
    else
      v := v * 10.0 + Ord(tok.str[i]) - 48.0;
  end;
  Result.val.kind := VALUE_REAL;
  Result.val.val := v;
  Result.pos := tok.pos;
end;

function CreateStringToken(code: CCode; tok: RToken1): RToken2;
begin
  Result.kind := 5;
  Result.val.kind := VALUE_STRING;
  Result.val.str := tok.str;
  Result.pos := tok.pos;
end;

function Code_Convert2(code: CCode; var list1: RTokenList1; var list2: RTokenList2): Boolean;
var
  i: Integer;
begin
  G_Code_Error_Occured := False;
  Result := False;
  list2.numb := list1.numb;
  SetLength(list2.tokens, Length(list1.tokens));
  for i := 0 to list1.numb - 1 do
  begin
    if (list1.tokens[i].kind = 0) and (list1.tokens[i + 1].kind = 106) then
      list2.tokens[i] := CreateFunctionToken(code, list1.tokens[i])
    else if list1.tokens[i].kind = 0 then
      list2.tokens[i] := CreateNameToken(code, list1.tokens[i])
    else if list1.tokens[i].kind = 1 then
      list2.tokens[i] := CreateValueToken(code, list1.tokens[i])
    else if list1.tokens[i].kind = 2 then
      list2.tokens[i] := CreateStringToken(code, list1.tokens[i])
    else
      list2.tokens[i] := CreateNormalToken(code, list1.tokens[i]);
    if G_Code_Error_Occured then
      Exit;
  end;
  Result := True;
end;

end.
