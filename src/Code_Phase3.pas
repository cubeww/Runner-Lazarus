unit Code_Phase3;

{$mode delphi}

interface

uses
  SysUtils, Code_Main, Code_Phase2;

function Code_Convert3_Program(code: CCode; var list: RTokenList2; var tok: RToken): Boolean;
function Code_Convert3_Expression(code: CCode; var list: RTokenList2; var tok: RToken): Boolean;

implementation

uses
  Code_Error, Code_Function, Run_Global;

function Interpret_Expression1(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer; forward;
function Interpret_Variable2(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer; forward;
function Interpret_Statement(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer; forward;

function Interpret_Function(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Code_Token_Init(tok, list.tokens[pos].pos);
  tok.kind := 6;
  if list.tokens[pos].kind <> 6 then
  begin
    Code_Report_Error(code, list.tokens[pos].pos, 'Function name expected.');
    Result := pos;
    Exit;
  end;

  tok.ind := list.tokens[pos].ind;
  Inc(pos);

  if list.tokens[pos].kind <> 106 then
  begin
    Code_Report_Error(code, list.tokens[pos].pos, 'Symbol ( expected.');
    Result := pos;
    Exit;
  end;

  Inc(pos);
  tok.numb := 0;
  New(tok.subs);

  while (list.tokens[pos].kind <> -2) and (list.tokens[pos].kind <> 107) do
  begin
    Inc(tok.numb);
    SetLength(tok.subs^, tok.numb);
    pos := Interpret_Expression1(code, list, pos, tok.subs^[tok.numb - 1]);
    if G_Code_Error_Occured then
    begin
      Result := pos;
      Exit;
    end;
    if list.tokens[pos].kind = 109 then
      Inc(pos)
    else if list.tokens[pos].kind <> 107 then
    begin
      Code_Report_Error(code, list.tokens[pos].pos, 'Symbol , or ) expected.');
      Result := pos;
      Exit;
    end;
  end;

  if list.tokens[pos].kind = -2 then
    Code_Report_Error(code, list.tokens[pos].pos, 'Symbol ) expected.')
  else if (tok.numb <= 16) and
          ((Function_GetArguments(tok.ind) < 0) or (Function_GetArguments(tok.ind) = tok.numb)) then
    Inc(pos)
  else
    Code_Report_Error(code, list.tokens[pos].pos, 'Wrong number of arguments to function or script.');

  Result := pos;
end;

function Interpret_Variable(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Code_Token_Init(tok, list.tokens[pos].pos);
  tok.kind := 7;
  if list.tokens[pos].kind <> 7 then
  begin
    Code_Report_Error(code, list.tokens[pos].pos, 'Variable name expected.');
    Result := pos;
    Exit;
  end;

  tok.ind := list.tokens[pos].ind;
  Inc(pos);
  tok.numb := 1;
  New(tok.subs);
  SetLength(tok.subs^, 1);
  Code_Token_Init(tok.subs^[0], list.tokens[pos].pos);
  tok.subs^[0].kind := 5;
  tok.subs^[0].val.kind := VALUE_REAL;
  tok.subs^[0].val.val := -6.0;

  if list.tokens[pos].kind = 110 then
  begin
    Inc(pos);
    while (list.tokens[pos].kind <> -2) and (list.tokens[pos].kind <> 111) do
    begin
      Inc(tok.numb);
      SetLength(tok.subs^, tok.numb);
      pos := Interpret_Expression1(code, list, pos, tok.subs^[tok.numb - 1]);
      if G_Code_Error_Occured then
      begin
        Result := pos;
        Exit;
      end;
      if list.tokens[pos].kind = 109 then
        Inc(pos)
      else if list.tokens[pos].kind <> 111 then
      begin
        Code_Report_Error(code, list.tokens[pos].pos, 'Symbol , or ] expected.');
        Result := pos;
        Exit;
      end;
    end;

    if list.tokens[pos].kind = -2 then
      Code_Report_Error(code, list.tokens[pos].pos, 'Symbol ] expected.')
    else
    begin
      Inc(pos);
      if tok.numb > 3 then
        Code_Report_Error(code, list.tokens[pos].pos, 'Only 1- and 2-dimensional arrays are supported.');
    end;
  end;

  Result := pos;
end;

function Interpret_Term(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Code_Token_Init(tok, list.tokens[pos].pos);
  case list.tokens[pos].kind of
    5: // constant
      begin
        tok.kind := 5;
        tok.val := list.tokens[pos].val;
        Inc(pos);
      end;
    6: // function call
      begin
        pos := Interpret_Function(code, list, pos, tok);
      end;
    7: // variable
      begin
        pos := Interpret_Variable(code, list, pos, tok);
      end;
    106: // parenthesized expression '('
      begin
        pos := Interpret_Expression1(code, list, pos + 1, tok);
        if not G_Code_Error_Occured then
        begin
          if list.tokens[pos].kind <> 107 then
            Code_Report_Error(code, list.tokens[pos].pos, 'Symbol ) expected.');
          Inc(pos);
        end;
      end;
    203, 210, 211, 220: // unary operators (!/not, +, -, ~)
      begin
        tok.kind := 1010;
        tok.ind := list.tokens[pos].kind;
        tok.numb := 1;
        New(tok.subs);
        SetLength(tok.subs^, 1);
        pos := Interpret_Variable2(code, list, pos + 1, tok.subs^[0]);
      end;
    else
      Code_Report_Error(code, list.tokens[pos].pos, 'Unexpected symbol in expression.');
  end;
  Result := pos;
end;

function Interpret_Variable2(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
var
  tok2: RToken;
begin
  Code_Token_Init(tok, list.tokens[pos].pos);
  pos := Interpret_Term(code, list, pos, tok);
  if not G_Code_Error_Occured then
  begin
    while list.tokens[pos].kind = 112 do
    begin
      tok2 := tok;
      pos := Interpret_Variable(code, list, pos + 1, tok);
      if G_Code_Error_Occured then
        Break;
      tok.subs^[0] := tok2;
    end;
  end;
  Result := pos;
end;

function Interpret_Expression6(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
var
  tok2: RToken;
begin
  Code_Token_Init(tok, list.tokens[pos].pos);
  pos := Interpret_Variable2(code, list, pos, tok);
  while not G_Code_Error_Occured do
  begin
    if (list.tokens[pos].kind < 212) or (list.tokens[pos].kind > 215) then
      Break;
    tok2 := tok;
    tok.kind := 1011;
    tok.numb := 2;
    New(tok.subs);
    SetLength(tok.subs^, 2);
    tok.subs^[0] := tok2;
    tok.ind := list.tokens[pos].kind;
    pos := Interpret_Variable2(code, list, pos + 1, tok.subs^[1]);
  end;
  Result := pos;
end;

function Interpret_Expression5(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
var
  tok2: RToken;
begin
  Code_Token_Init(tok, list.tokens[pos].pos);
  pos := Interpret_Expression6(code, list, pos, tok);
  while not G_Code_Error_Occured do
  begin
    if (list.tokens[pos].kind <> 210) and (list.tokens[pos].kind <> 211) then
      Break;
    tok2 := tok;
    tok.kind := 1011;
    tok.numb := 2;
    New(tok.subs);
    SetLength(tok.subs^, 2);
    tok.subs^[0] := tok2;
    tok.ind := list.tokens[pos].kind;
    pos := Interpret_Expression6(code, list, pos + 1, tok.subs^[1]);
  end;
  Result := pos;
end;

function Interpret_Expression4(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
var
  tok2: RToken;
begin
  Code_Token_Init(tok, list.tokens[pos].pos);
  pos := Interpret_Expression5(code, list, pos, tok);
  while not G_Code_Error_Occured do
  begin
    if (list.tokens[pos].kind <> 221) and (list.tokens[pos].kind <> 222) then
      Break;
    tok2 := tok;
    tok.kind := 1011;
    tok.numb := 2;
    New(tok.subs);
    SetLength(tok.subs^, 2);
    tok.subs^[0] := tok2;
    tok.ind := list.tokens[pos].kind;
    pos := Interpret_Expression5(code, list, pos + 1, tok.subs^[1]);
  end;
  Result := pos;
end;

function Interpret_Expression3(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
var
  tok2: RToken;
begin
  Code_Token_Init(tok, list.tokens[pos].pos);
  pos := Interpret_Expression4(code, list, pos, tok);
  while not G_Code_Error_Occured do
  begin
    if (list.tokens[pos].kind < 217) or (list.tokens[pos].kind > 219) then
      Break;
    tok2 := tok;
    tok.kind := 1011;
    tok.numb := 2;
    New(tok.subs);
    SetLength(tok.subs^, 2);
    tok.subs^[0] := tok2;
    tok.ind := list.tokens[pos].kind;
    pos := Interpret_Expression4(code, list, pos + 1, tok.subs^[1]);
  end;
  Result := pos;
end;

function Interpret_Expression2(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
var
  tok2: RToken;
  k: Integer;
begin
  Code_Token_Init(tok, list.tokens[pos].pos);
  pos := Interpret_Expression3(code, list, pos, tok);
  while not G_Code_Error_Occured do
  begin
    k := list.tokens[pos].kind;
    if (k <> 101) and ((k < 204) or (k > 209)) then
      Break;
    tok2 := tok;
    tok.kind := 1011;
    tok.numb := 2;
    New(tok.subs);
    SetLength(tok.subs^, 2);
    tok.subs^[0] := tok2;
    tok.ind := k;
    pos := Interpret_Expression3(code, list, pos + 1, tok.subs^[1]);
  end;
  Result := pos;
end;

function Interpret_Expression1(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
var
  tok2: RToken;
  k: Integer;
begin
  Code_Token_Init(tok, list.tokens[pos].pos);
  pos := Interpret_Expression2(code, list, pos, tok);
  while not G_Code_Error_Occured do
  begin
    k := list.tokens[pos].kind;
    if (k <> 201) and (k <> 202) and (k <> 216) then
      Break;
    tok2 := tok;
    tok.kind := 1011;
    tok.numb := 2;
    New(tok.subs);
    SetLength(tok.subs^, 2);
    tok.subs^[0] := tok2;
    tok.ind := k;
    pos := Interpret_Expression2(code, list, pos + 1, tok.subs^[1]);
  end;
  Result := pos;
end;

function Interpret_Assignment(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
var
  k: Integer;
begin
  Code_Token_Init(tok, list.tokens[pos].pos);
  tok.kind := 101;
  tok.numb := 2;
  New(tok.subs);
  SetLength(tok.subs^, 2);
  pos := Interpret_Variable2(code, list, pos, tok.subs^[0]);
  if tok.subs^[0].kind <> 7 then
    Code_Report_Error(code, list.tokens[pos].pos, 'Variable name expected.')
  else
  begin
    k := list.tokens[pos].kind;
    if ((k >= 101) and (k <= 105)) or ((k >= 114) and (k <= 116)) then
    begin
      tok.ind := k;
      pos := Interpret_Expression1(code, list, pos + 1, tok.subs^[1]);
    end
    else
      Code_Report_Error(code, list.tokens[pos].pos, 'Assignment operator expected.');
  end;
  Result := pos;
end;

function Interpret_Var(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Inc(pos);
  Code_Token_Init(tok, list.tokens[pos].pos);
  tok.kind := 29;
  tok.numb := 0;
  New(tok.subs);
  while list.tokens[pos].kind = 7 do
  begin
    Inc(tok.numb);
    SetLength(tok.subs^, tok.numb);
    Code_Token_Init(tok.subs^[tok.numb - 1], list.tokens[pos].pos);
    tok.subs^[tok.numb - 1].kind := 5;
    if list.tokens[pos].ind < 100000 then
    begin
      Code_Report_Error(code, list.tokens[pos].pos, 'Cannot redeclare a builtin variable.');
      Result := pos;
      Exit;
    end;
    tok.subs^[tok.numb - 1].ind := list.tokens[pos].ind;
    Inc(pos);
    if list.tokens[pos].kind = 109 then
      Inc(pos);
  end;
  Result := pos;
end;

function Interpret_GlobalVar(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Inc(pos);
  Code_Token_Init(tok, list.tokens[pos].pos);
  tok.kind := 30;
  tok.numb := 0;
  New(tok.subs);
  while list.tokens[pos].kind = 7 do
  begin
    Inc(tok.numb);
    SetLength(tok.subs^, tok.numb);
    Code_Token_Init(tok.subs^[tok.numb - 1], list.tokens[pos].pos);
    tok.subs^[tok.numb - 1].kind := 5;
    if list.tokens[pos].ind < 100000 then
    begin
      Code_Report_Error(code, list.tokens[pos].pos, 'Cannot redeclare a builtin variable.');
      Result := pos;
      Exit;
    end;
    tok.subs^[tok.numb - 1].ind := list.tokens[pos].ind;
    Inc(pos);
    if list.tokens[pos].kind = 109 then
      Inc(pos);
  end;
  Result := pos;
end;

function Interpret_Return(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Inc(pos);
  Code_Token_Init(tok, list.tokens[pos].pos);
  tok.kind := 25;
  tok.numb := 1;
  New(tok.subs);
  SetLength(tok.subs^, 1);
  Result := Interpret_Expression1(code, list, pos, tok.subs^[0]);
end;

function Interpret_If(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Inc(pos);
  Code_Token_Init(tok, list.tokens[pos].pos);
  tok.kind := 13;
  tok.numb := 2;
  New(tok.subs);
  SetLength(tok.subs^, 2);
  pos := Interpret_Expression1(code, list, pos, tok.subs^[0]);
  if not G_Code_Error_Occured then
  begin
    if list.tokens[pos].kind = 14 then
      Inc(pos);
    pos := Interpret_Statement(code, list, pos, tok.subs^[1]);
    if (not G_Code_Error_Occured) and (list.tokens[pos].kind = 15) then
    begin
      Inc(pos);
      tok.numb := 3;
      SetLength(tok.subs^, 3);
      pos := Interpret_Statement(code, list, pos, tok.subs^[2]);
    end;
  end;
  Result := pos;
end;

function Interpret_Case(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Inc(pos);
  Code_Token_Init(tok, list.tokens[pos].pos);
  tok.kind := 27;
  tok.numb := 1;
  New(tok.subs);
  SetLength(tok.subs^, 1);
  pos := Interpret_Expression1(code, list, pos, tok.subs^[0]);
  if list.tokens[pos].kind = 113 then
    Inc(pos)
  else
    Code_Report_Error(code, list.tokens[pos].pos, 'Symbol : expected.');
  Result := pos;
end;

function Interpret_Default(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Inc(pos);
  Code_Token_Init(tok, list.tokens[pos].pos);
  tok.kind := 28;
  if list.tokens[pos].kind = 113 then
    Inc(pos)
  else
    Code_Report_Error(code, list.tokens[pos].pos, 'Symbol : expected.');
  Result := pos;
end;

function Interpret_Switch(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Inc(pos);
  Code_Token_Init(tok, list.tokens[pos].pos);
  tok.kind := 26;
  tok.numb := 1;
  New(tok.subs);
  SetLength(tok.subs^, 1);
  pos := Interpret_Expression1(code, list, pos, tok.subs^[0]);
  if not G_Code_Error_Occured then
  begin
    if list.tokens[pos].kind <> 11 then
      Code_Report_Error(code, list.tokens[pos].pos, 'Symbol { expected.')
    else
    begin
      Inc(pos);
      while (list.tokens[pos].kind <> -2) and (list.tokens[pos].kind <> 12) do
      begin
        Inc(tok.numb);
        SetLength(tok.subs^, tok.numb);
        pos := Interpret_Statement(code, list, pos, tok.subs^[tok.numb - 1]);
        if G_Code_Error_Occured then
        begin
          Result := pos;
          Exit;
        end;
      end;
      if list.tokens[pos].kind = 12 then
        Inc(pos)
      else
        Code_Report_Error(code, list.tokens[pos].pos, 'Symbol } expected.');
    end;
  end;
  Result := pos;
end;

function Interpret_With(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Inc(pos);
  Code_Token_Init(tok, list.tokens[pos].pos);
  tok.kind := 24;
  tok.numb := 2;
  New(tok.subs);
  SetLength(tok.subs^, 2);
  pos := Interpret_Expression1(code, list, pos, tok.subs^[0]);
  if not G_Code_Error_Occured then
  begin
    if list.tokens[pos].kind = 17 then
      Inc(pos);
    pos := Interpret_Statement(code, list, pos, tok.subs^[1]);
  end;
  Result := pos;
end;

function Interpret_For(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Inc(pos);
  Code_Token_Init(tok, list.tokens[pos].pos);
  tok.kind := 18;
  tok.numb := 4;
  New(tok.subs);
  SetLength(tok.subs^, 4);
  if list.tokens[pos].kind <> 106 then
    Code_Report_Error(code, list.tokens[pos].pos, 'Symbol ( expected.')
  else
  begin
    Inc(pos);
    pos := Interpret_Statement(code, list, pos, tok.subs^[0]);
    if not G_Code_Error_Occured then
    begin
      if list.tokens[pos].kind = 108 then
        Inc(pos);
      pos := Interpret_Expression1(code, list, pos, tok.subs^[1]);
      if not G_Code_Error_Occured then
      begin
        if list.tokens[pos].kind = 108 then
          Inc(pos);
        pos := Interpret_Statement(code, list, pos, tok.subs^[2]);
        if not G_Code_Error_Occured then
        begin
          if list.tokens[pos].kind <> 107 then
            Code_Report_Error(code, list.tokens[pos].pos, 'Symbol ) expected.')
          else
          begin
            Inc(pos);
            pos := Interpret_Statement(code, list, pos, tok.subs^[3]);
          end;
        end;
      end;
    end;
  end;
  Result := pos;
end;

function Interpret_While(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Inc(pos);
  Code_Token_Init(tok, list.tokens[pos].pos);
  tok.kind := 16;
  tok.numb := 2;
  New(tok.subs);
  SetLength(tok.subs^, 2);
  pos := Interpret_Expression1(code, list, pos, tok.subs^[0]);
  if not G_Code_Error_Occured then
  begin
    if list.tokens[pos].kind = 17 then
      Inc(pos);
    pos := Interpret_Statement(code, list, pos, tok.subs^[1]);
  end;
  Result := pos;
end;

function Interpret_Do(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Inc(pos);
  Code_Token_Init(tok, list.tokens[pos].pos);
  tok.kind := 17;
  tok.numb := 2;
  New(tok.subs);
  SetLength(tok.subs^, 2);
  pos := Interpret_Statement(code, list, pos, tok.subs^[0]);
  if not G_Code_Error_Occured then
  begin
    if list.tokens[pos].kind <> 19 then
      Code_Report_Error(code, list.tokens[pos].pos, 'Keyword until expected.')
    else
      pos := Interpret_Expression1(code, list, pos + 1, tok.subs^[1]);
  end;
  Result := pos;
end;

function Interpret_Repeat(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Inc(pos);
  Code_Token_Init(tok, list.tokens[pos].pos);
  tok.kind := 20;
  tok.numb := 2;
  New(tok.subs);
  SetLength(tok.subs^, 2);
  pos := Interpret_Expression1(code, list, pos, tok.subs^[0]);
  if not G_Code_Error_Occured then
    pos := Interpret_Statement(code, list, pos, tok.subs^[1]);
  Result := pos;
end;

function Interpret_Block(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Inc(pos);
  Code_Token_Init(tok, list.tokens[pos].pos);
  tok.kind := 1000;
  tok.numb := 0;
  New(tok.subs);
  while (list.tokens[pos].kind <> -2) and (list.tokens[pos].kind <> 12) do
  begin
    Inc(tok.numb);
    SetLength(tok.subs^, tok.numb);
    pos := Interpret_Statement(code, list, pos, tok.subs^[tok.numb - 1]);
    if G_Code_Error_Occured then
    begin
      Result := pos;
      Exit;
    end;
  end;
  if list.tokens[pos].kind = 12 then
    Inc(pos)
  else
    Code_Report_Error(code, list.tokens[pos].pos, 'Symbol } expected.');
  Result := pos;
end;

function Interpret_Statement(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Code_Token_Init(tok, list.tokens[pos].pos);
  case list.tokens[pos].kind of
    -2:
      begin
        Code_Report_Error(code, list.tokens[pos].pos, 'Unexpected end of code reached.');
        G_Code_Error_Occured := True;
      end;
    108: ; // empty statement
    29: pos := Interpret_Var(code, list, pos, tok);
    30: pos := Interpret_GlobalVar(code, list, pos, tok);
    11: pos := Interpret_Block(code, list, pos, tok);
    20: pos := Interpret_Repeat(code, list, pos, tok);
    13: pos := Interpret_If(code, list, pos, tok);
    16: pos := Interpret_While(code, list, pos, tok);
    18: pos := Interpret_For(code, list, pos, tok);
    17: pos := Interpret_Do(code, list, pos, tok);
    24: pos := Interpret_With(code, list, pos, tok);
    26: pos := Interpret_Switch(code, list, pos, tok);
    27: pos := Interpret_Case(code, list, pos, tok);
    28: pos := Interpret_Default(code, list, pos, tok);
    25: pos := Interpret_Return(code, list, pos, tok);
    6:  pos := Interpret_Function(code, list, pos, tok);
    21, 22, 23: // exit, break, continue
      begin
        tok.kind := list.tokens[pos].kind;
        Inc(pos);
      end;
    else
      pos := Interpret_Assignment(code, list, pos, tok);
  end;
  while list.tokens[pos].kind = 108 do
    Inc(pos);
  Result := pos;
end;

function Interpret_Program(code: CCode; var list: RTokenList2; pos: Integer; var tok: RToken): Integer;
begin
  Code_Token_Init(tok, list.tokens[pos].pos);
  if list.tokens[pos].kind = -2 then
    tok.kind := -2
  else if list.tokens[pos].kind = 11 then
  begin
    pos := Interpret_Block(code, list, pos, tok);
    if (not G_Code_Error_Occured) and (list.tokens[pos].kind <> -2) then
    begin
      Code_Report_Error(code, list.tokens[pos].pos, 'Program ends before end of the code.');
      G_Code_Error_Occured := True;
    end;
  end
  else
  begin
    tok.kind := 1000;
    tok.numb := 0;
    New(tok.subs);
    while list.tokens[pos].kind <> -2 do
    begin
      Inc(tok.numb);
      SetLength(tok.subs^, tok.numb);
      pos := Interpret_Statement(code, list, pos, tok.subs^[tok.numb - 1]);
      if G_Code_Error_Occured then
        Break;
    end;
  end;
  Result := pos;
end;

function Code_Convert3_Program(code: CCode; var list: RTokenList2; var tok: RToken): Boolean;
begin
  G_Code_Error_Occured := False;
  Code_Token_Init(tok, list.tokens[0].pos);
  Interpret_Program(code, list, 0, tok);
  Result := not G_Code_Error_Occured;
end;

function Code_Convert3_Expression(code: CCode; var list: RTokenList2; var tok: RToken): Boolean;
begin
  G_Code_Error_Occured := False;
  Code_Token_Init(tok, list.tokens[0].pos);
  if list.tokens[0].kind = -2 then
  begin
    tok.kind := 5;
    tok.val.kind := VALUE_REAL;
    tok.val.val := 0.0;
    Result := True;
  end
  else
  begin
    Interpret_Expression1(code, list, 0, tok);
    Result := not G_Code_Error_Occured;
  end;
end;

end.
