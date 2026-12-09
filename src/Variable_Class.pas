unit Variable_Class;

{$mode delphi}

interface

uses
  SysUtils, Code_Main, Support_Stream;

type
  RVariable = record
    ind: Integer;
    val: RValue;
    arr: array of array of RValue;
  end;

  CVariableList = class
  public
    vars: array of RVariable;
    numb: Integer;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Assign(vl: CVariableList);
    procedure SetVar(ind, arrind: Integer; val: RValue);
    function GetVar(ind, arrind: Integer; var val: RValue): Boolean;
    procedure Init(ind: Integer);
    procedure SaveToStream(s: CStream);
    procedure LoadFromStream(s: CStream);
  end;

implementation

uses
  Option_Main;

constructor CVariableList.Create;
begin
  inherited Create;
  numb := 0;
end;

destructor CVariableList.Destroy;
begin
  SetLength(vars, 0);
  inherited Destroy;
end;

procedure CVariableList.Clear;
begin
  numb := 0;
  SetLength(vars, 0);
end;

procedure CVariableList.Assign(vl: CVariableList);
var
  i, j, k, len1, len2: Integer;
begin
  Clear;
  numb := vl.numb;
  SetLength(vars, numb);
  for i := 0 to numb - 1 do
  begin
    vars[i].ind := vl.vars[i].ind;
    vars[i].val := vl.vars[i].val;
    len1 := Length(vl.vars[i].arr);
    SetLength(vars[i].arr, len1);
    for j := 0 to len1 - 1 do
    begin
      len2 := Length(vl.vars[i].arr[j]);
      SetLength(vars[i].arr[j], len2);
      for k := 0 to len2 - 1 do
        vars[i].arr[j][k] := vl.vars[i].arr[j][k];
    end;
  end;
end;

procedure CVariableList.SetVar(ind, arrind: Integer; val: RValue);
var
  i, pos, i1, i2: Integer;
begin
  pos := -1;
  for i := numb - 1 downto 0 do
  begin
    if vars[i].ind = ind then
    begin
      pos := i;
      Break;
    end;
  end;
  if pos < 0 then
  begin
    pos := numb;
    Inc(numb);
    SetLength(vars, numb);
    vars[pos].ind := ind;
    SetLength(vars[pos].arr, 0);
    vars[pos].val.kind := VALUE_REAL;
    vars[pos].val.val := 0.0;
    vars[pos].val.str := '';
  end;
  if arrind = 0 then
  begin
    vars[pos].val := val;
  end
  else
  begin
    i1 := arrind div 32000;
    i2 := arrind mod 32000;
    if Length(vars[pos].arr) <= i1 then
      SetLength(vars[pos].arr, i1 + 1);
    if Length(vars[pos].arr[i1]) <= i2 then
      SetLength(vars[pos].arr[i1], i2 + 1);
    vars[pos].arr[i1][i2] := val;
  end;
end;

function CVariableList.GetVar(ind, arrind: Integer; var val: RValue): Boolean;
var
  i, pos, i1, i2: Integer;
begin
  Result := True;
  pos := -1;
  for i := numb - 1 downto 0 do
  begin
    if vars[i].ind = ind then
    begin
      pos := i;
      Break;
    end;
  end;
  if pos >= 0 then
  begin
    if arrind = 0 then
    begin
      val := vars[pos].val;
      Exit;
    end;
    i1 := arrind div 32000;
    i2 := arrind mod 32000;
    if (i1 >= 0) and (i1 < Length(vars[pos].arr)) and
       (i2 >= 0) and (i2 < Length(vars[pos].arr[i1])) then
    begin
      val := vars[pos].arr[i1][i2];
      Exit;
    end;
  end;
  if not Option_VariableErrors then
  begin
    Result := False;
    Exit;
  end;
  val.kind := VALUE_REAL;
  val.val := 0.0;
end;

procedure CVariableList.Init(ind: Integer);
var
  i: Integer;
begin
  for i := numb - 1 downto 0 do
    if vars[i].ind = ind then
      Exit;
  Inc(numb);
  SetLength(vars, numb);
  vars[numb - 1].ind := ind;
  SetLength(vars[numb - 1].arr, 0);
  vars[numb - 1].val.kind := VALUE_REAL;
  vars[numb - 1].val.val := 0.0;
  vars[numb - 1].val.str := '';
end;

procedure CVariableList.SaveToStream(s: CStream);
  procedure WriteValue(st: CStream; v: RValue);
  begin
    st.WriteInteger(v.kind);
    st.WriteReal(v.val);
    st.WriteString(v.str);
  end;
var
  i, j, k: Integer;
begin
  s.WriteInteger(440);
  s.WriteInteger(numb);
  for i := 0 to numb - 1 do
  begin
    s.WriteInteger(vars[i].ind);
    WriteValue(s, vars[i].val);
    s.WriteInteger(Length(vars[i].arr));
    for j := 0 to Length(vars[i].arr) - 1 do
    begin
      s.WriteInteger(Length(vars[i].arr[j]));
      for k := 0 to Length(vars[i].arr[j]) - 1 do
        WriteValue(s, vars[i].arr[j][k]);
    end;
  end;
end;

procedure CVariableList.LoadFromStream(s: CStream);
  function ReadValue(st: CStream): RValue;
  begin
    Result.kind := st.ReadInteger;
    Result.val := st.ReadReal;
    Result.str := st.ReadString;
  end;
var
  i, j, k, len1, len2: Integer;
begin
  Clear;
  if s.ReadInteger = 440 then
  begin
    numb := s.ReadInteger;
    SetLength(vars, numb);
    for i := 0 to numb - 1 do
    begin
      vars[i].ind := s.ReadInteger;
      vars[i].val := ReadValue(s);
      len1 := s.ReadInteger;
      SetLength(vars[i].arr, len1);
      for j := 0 to len1 - 1 do
      begin
        len2 := s.ReadInteger;
        SetLength(vars[i].arr[j], len2);
        for k := 0 to len2 - 1 do
          vars[i].arr[j][k] := ReadValue(s);
      end;
    end;
  end;
end;

end.
