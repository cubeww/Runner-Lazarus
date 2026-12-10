unit Code_Phase4;

{$mode delphi}

interface

uses
  SysUtils, Code_Main;

function Code_Optimize(code: CCode; var tok: RToken): Boolean;

implementation

uses
  Code_Error, Code_Operator, Variable_BuiltIn, Run_Global;

var
  LocVar: array[0..10000] of Integer;
  LocNumb: Integer = 0;

procedure Add_Local(code: CCode; var tok: RToken);
var
  i: Integer;
begin
  if tok.kind = 29 then
  begin
    for i := 0 to tok.numb - 1 do
    begin
      LocVar[LocNumb] := tok.subs^[i].ind;
      Inc(LocNumb);
    end;
  end;
end;

function Is_Local(ind: Integer): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to LocNumb - 1 do
  begin
    if LocVar[i] = ind then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

procedure Check_Local(code: CCode; var tok: RToken);
begin
  if (tok.kind = 7) and
     (tok.subs^[0].kind = 5) and
     (tok.subs^[0].val.kind = VALUE_REAL) and
     (tok.subs^[0].val.val = -6.0) and
     Is_Local(tok.ind) then
  begin
    tok.subs^[0].val.kind := VALUE_REAL;
    tok.subs^[0].val.val := -7.0;
  end;
end;

procedure Init_Local;
begin
  LocNumb := 0;
end;

procedure Optimize_Variable(code: CCode; var tok: RToken);
begin
  if (tok.kind = 7) and (tok.subs^[0].kind = 5) and (tok.numb <= 1) then
  begin
    if tok.subs^[0].val.kind <> VALUE_REAL then
      Code_Report_Error(code, tok.subs^[0].pos, 'Left hand side must be a real value.')
    else
    begin
      tok.kind := 8;
      tok.ind2 := Round(tok.subs^[0].val.val);
    end;
  end;
end;

procedure Optimize_Unary(code: CCode; var tok: RToken);
begin
  if (tok.kind = 1010) and (tok.subs^[0].kind = 5) then
  begin
    tok.kind := 5;
    tok.val := tok.subs^[0].val;
    PerformUnaryOperation(code, tok.subs^[0].pos, tok.ind, tok.val);
    SetLength(tok.subs^, 0);
    Finalize(tok.subs^);
    FreeMem(tok.subs);
    tok.subs := nil;
    tok.numb := 0;
  end;
end;

procedure Optimize_Binary(code: CCode; var tok: RToken);
var
  val1, val2: RValue;
begin
  if (tok.kind = 1011) and (tok.subs^[0].kind = 5) and (tok.subs^[1].kind = 5) then
  begin
    val1 := tok.subs^[0].val;
    val2 := tok.subs^[1].val;
    if PerformBinaryOperation(code, tok.subs^[1].pos, tok.ind, val1, val2) then
    begin
      tok.kind := 5;
      tok.val := val1;
      SetLength(tok.subs^, 0);
      Finalize(tok.subs^);
      FreeMem(tok.subs);
      tok.subs := nil;
      tok.numb := 0;
    end;
  end;
end;

procedure Optimize_Token(code: CCode; var tok: RToken);
var
  i: Integer;
begin
  for i := 0 to tok.numb - 1 do
  begin
    Optimize_Token(code, tok.subs^[i]);
    if G_Code_Error_Occured then
      Exit;
  end;
  if tok.kind = 29 then
    Add_Local(code, tok);
  if tok.kind = 7 then
    Check_Local(code, tok);
  if tok.kind = 7 then
    Optimize_Variable(code, tok);
  if (tok.kind = 7) or (tok.kind = 8) then
  begin
    if (tok.ind >= Var_Argument0) and (tok.ind <= Var_Argument15) then
    begin
      if tok.ind - Var_Argument0 > Code_MaxArg then
        Code_MaxArg := tok.ind - Var_Argument0;
    end
    else if tok.ind = Var_ArgumentArray then
      Code_VarArgs := True;
  end;
  if tok.kind = 1010 then
    Optimize_Unary(code, tok);
  if tok.kind = 1011 then
    Optimize_Binary(code, tok);
end;

function Code_Optimize(code: CCode; var tok: RToken): Boolean;
begin
  Init_Local;
  G_Code_Error_Occured := False;
  Optimize_Token(code, tok);
  Result := not G_Code_Error_Occured;
end;

end.
