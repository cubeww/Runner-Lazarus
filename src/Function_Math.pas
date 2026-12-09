unit Function_Math;

{$mode delphi}

interface

procedure InitMathFunctions;

implementation

uses
  SysUtils, Math,
  Code_Main, Code_Function, Code_Error, Instance_Class;

function F_IsReal(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if args[0].kind = VALUE_REAL then
    Result.val := 1
  else
    Result.val := 0;
end;

function F_IsString(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if args[0].kind = VALUE_STRING then
    Result.val := 1
  else
    Result.val := 0;
end;

function F_Random(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Random * args[0].val;
end;

function F_RandomSetSeed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  RandSeed := Round(args[0].val);
end;

function F_RandomGetSeed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := RandSeed;
end;

function F_Randomize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Randomize;
end;

function F_Abs(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Abs(args[0].val);
end;

function F_Round(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Round(args[0].val);
end;

function F_Floor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Math.Floor(args[0].val);
end;

function F_Ceil(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Math.Ceil(args[0].val);
end;

function F_Sign(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if args[0].val < 0.0 then
    Result.val := -1
  else if args[0].val > 0.0 then
    Result.val := 1
  else
    Result.val := 0;
end;

function F_Frac(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Frac(args[0].val);
end;

function F_Sqrt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  try
    Result.val := Sqrt(args[0].val);
  except
    Error_Show_Action('Cannot apply sqrt to negative number.', False);
  end;
end;

function F_Sqr(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Sqr(args[0].val);
end;

function F_Exp(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  try
    Result.val := Exp(args[0].val);
  except
    Error_Show_Action('Error in function exp().', False);
  end;
end;

function F_Ln(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  try
    Result.val := Ln(args[0].val);
  except
    Error_Show_Action('Error in function ln().', False);
  end;
end;

function F_Log2(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  try
    Result.val := Math.Log2(args[0].val);
  except
    Error_Show_Action('Error in function log2().', False);
  end;
end;

function F_Log10(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  try
    Result.val := Math.Log10(args[0].val);
  except
    Error_Show_Action('Error in function log10().', False);
  end;
end;

function F_Sin(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Sin(args[0].val);
end;

function F_Cos(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Cos(args[0].val);
end;

function F_Tan(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Math.Tan(args[0].val);
end;

function F_ArcSin(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  try
    Result.val := Math.ArcSin(args[0].val);
  except
    Error_Show_Action('Error in function arcsin().', False);
  end;
end;

function F_ArcCos(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  try
    Result.val := Math.ArcCos(args[0].val);
  except
    Error_Show_Action('Error in function arccos().', False);
  end;
end;

function F_ArcTan(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  try
    Result.val := ArcTan(args[0].val);
  except
    Error_Show_Action('Error in function arctan().', False);
  end;
end;

function F_ArcTan2(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  try
    Result.val := Math.ArcTan2(args[0].val, args[1].val);
  except
    Error_Show_Action('Error in function arctan2().', False);
  end;
end;

function F_DegToRad(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Math.DegToRad(args[0].val);
end;

function F_RadToDeg(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Math.RadToDeg(args[0].val);
end;

function F_Power(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  try
    Result.val := Math.Power(args[0].val, args[1].val);
  except
    Error_Show_Action('Error in function power().', False);
  end;
end;

function F_LogN(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  try
    Result.val := Math.LogN(args[0].val, args[1].val);
  except
    Error_Show_Action('Error in function logn().', False);
  end;
end;

function F_Min(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if numb = 0 then Exit;
  Result := args[0];
  for i := 1 to numb - 1 do
  begin
    if (Result.kind = VALUE_REAL) and (args[i].val < Result.val) then
      Result := args[i];
    if (Result.kind = VALUE_STRING) and (CompareStr(args[i].str, Result.str) < 0) then
      Result := args[i];
  end;
end;

function F_Max(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if numb = 0 then Exit;
  Result := args[0];
  for i := 1 to numb - 1 do
  begin
    if (Result.kind = VALUE_REAL) and (args[i].val > Result.val) then
      Result := args[i];
    if (Result.kind = VALUE_STRING) and (CompareStr(args[i].str, Result.str) > 0) then
      Result := args[i];
  end;
end;

function F_Min3(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result := F_Min(inst, other, numb, args);
end;

function F_Max3(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result := F_Max(inst, other, numb, args);
end;

function F_Mean(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  i: Integer;
  sum: Real;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if numb = 0 then Exit;
  sum := 0.0;
  for i := 0 to numb - 1 do
    sum := sum + args[i].val;
  Result.kind := VALUE_REAL;
  Result.val := sum / numb;
end;

function F_Median(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  i, j, nless, nleq: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if numb = 0 then Exit;
  for i := 0 to numb - 1 do
  begin
    nless := 0;
    nleq := 0;
    for j := 0 to numb - 1 do
    begin
      if args[j].val < args[i].val then Inc(nless);
      if args[j].val <= args[i].val then Inc(nleq);
    end;
    if (nless < numb / 2.0) and (nleq >= numb / 2.0) then
    begin
      Result := args[i];
      Exit;
    end;
  end;
end;

function F_Choose(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if numb = 0 then Exit;
  Result := args[Math.Floor(Random(numb))];
end;

function F_Real(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fs: TFormatSettings;
begin
  fs := Default(TFormatSettings);
  fs.DecimalSeparator := '.';
  Result.kind := VALUE_REAL;
  if args[0].kind = VALUE_REAL then
    Result.val := args[0].val
  else
  begin
    if Trim(args[0].str) = '' then
      Result.val := 0.0
    else
    begin
      try
        Result.val := StrToFloat(args[0].str, fs);
      except
        Result.val := 0.0;
        Error_Show_Action('Error in function real().', False);
      end;
    end;
  end;
end;

function F_String(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fs: TFormatSettings;
begin
  fs := Default(TFormatSettings);
  fs.DecimalSeparator := '.';
  Result.kind := VALUE_STRING;
  if args[0].kind = VALUE_STRING then
    Result.str := args[0].str
  else
  begin
    if args[0].val = Round(args[0].val) then
      Result.str := IntToStr(Round(args[0].val))
    else
      Result.str := FloatToStrF(args[0].val, ffFixed, 10, 2, fs);
  end;
end;

function F_StringFormat(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fs: TFormatSettings;
begin
  fs := Default(TFormatSettings);
  fs.DecimalSeparator := '.';
  Result.kind := VALUE_STRING;
  if args[0].kind = VALUE_STRING then
    Result.str := args[0].str
  else
  begin
    Result.str := FloatToStrF(args[0].val, ffFixed, 18, Round(args[2].val), fs);
    while Length(Result.str) < Round(args[1].val) do
      Result.str := ' ' + Result.str;
  end;
end;

function F_Chr(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := Chr(Byte(Round(args[0].val)));
end;

function F_Ord(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if Length(args[0].str) = 0 then
    Result.val := 0.0
  else
    Result.val := Ord(args[0].str[1]);
end;

function F_StringLength(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Length(args[0].str);
end;

function F_StringPos(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Pos(args[0].str, args[1].str);
end;

function F_StringCopy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := Copy(args[0].str, Round(args[1].val), Round(args[2].val));
end;

function F_StringCharAt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := Copy(args[0].str, Round(args[1].val), 1);
end;

function F_StringDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := args[0].str;
  Delete(Result.str, Round(args[1].val), Round(args[2].val));
end;

function F_StringInsert(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := args[1].str;
  Insert(args[0].str, Result.str, Round(args[2].val));
end;

function F_StringLower(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := LowerCase(args[0].str);
end;

function F_StringUpper(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := UpperCase(args[0].str);
end;

function F_StringRepeat(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  i, cnt: Integer;
begin
  Result.kind := VALUE_STRING;
  Result.str := '';
  cnt := Round(args[1].val);
  for i := 1 to cnt do
    Result.str := Result.str + args[0].str;
end;

function F_StringLetters(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  i: Integer;
begin
  Result.kind := VALUE_STRING;
  Result.str := '';
  for i := 1 to Length(args[0].str) do
    if args[0].str[i] in ['A'..'Z', 'a'..'z'] then
      Result.str := Result.str + args[0].str[i];
end;

function F_StringDigits(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  i: Integer;
begin
  Result.kind := VALUE_STRING;
  Result.str := '';
  for i := 1 to Length(args[0].str) do
    if args[0].str[i] in ['0'..'9'] then
      Result.str := Result.str + args[0].str[i];
end;

function F_StringLettersDigits(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  i: Integer;
begin
  Result.kind := VALUE_STRING;
  Result.str := '';
  for i := 1 to Length(args[0].str) do
    if args[0].str[i] in ['A'..'Z', 'a'..'z', '0'..'9'] then
      Result.str := Result.str + args[0].str[i];
end;

function F_StringReplace(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := StringReplace(args[0].str, args[1].str, args[2].str, []);
end;

function F_StringReplaceAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := StringReplace(args[0].str, args[1].str, args[2].str, [rfReplaceAll]);
end;

function F_StringCount(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  s: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if args[0].str = '' then Exit;
  s := args[1].str;
  while Pos(args[0].str, s) > 0 do
  begin
    Result.val := Result.val + 1.0;
    Delete(s, 1, Pos(args[0].str, s) + Length(args[0].str) - 1);
  end;
end;

function F_PointDistance(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Sqrt(Sqr(args[2].val - args[0].val) + Sqr(args[3].val - args[1].val));
end;

function F_PointDirection(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  dx, dy, ang: Real;
begin
  Result.kind := VALUE_REAL;
  dx := args[2].val - args[0].val;
  dy := args[3].val - args[1].val;
  if dx = 0.0 then
  begin
    if dy > 0.0 then
      Result.val := 270.0
    else if dy < 0.0 then
      Result.val := 90.0
    else
      Result.val := 0.0;
  end
  else
  begin
    ang := Math.ArcTan2(dy, dx) * 180.0 / Pi;
    if ang > 0.0 then
      Result.val := 360.0 - ang
    else
      Result.val := -ang;
  end;
end;

function F_LengthDirX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Cos(args[1].val * Pi / 180.0) * args[0].val;
  if Abs(Result.val - Round(Result.val)) < 0.0001 then
    Result.val := Round(Result.val);
end;

function F_LengthDirY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := -Sin(args[1].val * Pi / 180.0) * args[0].val;
  if Abs(Result.val - Round(Result.val)) < 0.0001 then
    Result.val := Round(Result.val);
end;

procedure InitMathFunctions;
begin
  Function_Add('is_real', F_IsReal, 1, False);
  Function_Add('is_string', F_IsString, 1, False);
  Function_Add('random', F_Random, 1, False);
  Function_Add('random_set_seed', F_RandomSetSeed, 1, False);
  Function_Add('random_get_seed', F_RandomGetSeed, 0, False);
  Function_Add('randomize', F_Randomize, 0, False);
  Function_Add('abs', F_Abs, 1, False);
  Function_Add('round', F_Round, 1, False);
  Function_Add('floor', F_Floor, 1, False);
  Function_Add('ceil', F_Ceil, 1, False);
  Function_Add('sign', F_Sign, 1, False);
  Function_Add('frac', F_Frac, 1, False);
  Function_Add('sqrt', F_Sqrt, 1, False);
  Function_Add('sqr', F_Sqr, 1, False);
  Function_Add('exp', F_Exp, 1, False);
  Function_Add('ln', F_Ln, 1, False);
  Function_Add('log2', F_Log2, 1, False);
  Function_Add('log10', F_Log10, 1, False);
  Function_Add('sin', F_Sin, 1, False);
  Function_Add('cos', F_Cos, 1, False);
  Function_Add('tan', F_Tan, 1, False);
  Function_Add('arcsin', F_ArcSin, 1, False);
  Function_Add('arccos', F_ArcCos, 1, False);
  Function_Add('arctan', F_ArcTan, 1, False);
  Function_Add('arctan2', F_ArcTan2, 2, False);
  Function_Add('degtorad', F_DegToRad, 1, False);
  Function_Add('radtodeg', F_RadToDeg, 1, False);
  Function_Add('power', F_Power, 2, False);
  Function_Add('logn', F_LogN, 2, False);
  Function_Add('min', F_Min, -1, False);
  Function_Add('max', F_Max, -1, False);
  Function_Add('min3', F_Min3, 3, False);
  Function_Add('max3', F_Max3, 3, False);
  Function_Add('mean', F_Mean, -1, False);
  Function_Add('median', F_Median, -1, False);
  Function_Add('choose', F_Choose, -1, False);
  Function_Add('real', F_Real, 1, False);
  Function_Add('string', F_String, 1, False);
  Function_Add('string_format', F_StringFormat, 3, False);
  Function_Add('chr', F_Chr, 1, False);
  Function_Add('ord', F_Ord, 1, False);
  Function_Add('string_length', F_StringLength, 1, False);
  Function_Add('string_pos', F_StringPos, 2, False);
  Function_Add('string_copy', F_StringCopy, 3, False);
  Function_Add('string_char_at', F_StringCharAt, 2, False);
  Function_Add('string_delete', F_StringDelete, 3, False);
  Function_Add('string_insert', F_StringInsert, 3, False);
  Function_Add('string_lower', F_StringLower, 1, False);
  Function_Add('string_upper', F_StringUpper, 1, False);
  Function_Add('string_repeat', F_StringRepeat, 2, False);
  Function_Add('string_letters', F_StringLetters, 1, False);
  Function_Add('string_digits', F_StringDigits, 1, False);
  Function_Add('string_lettersdigits', F_StringLettersDigits, 1, False);
  Function_Add('string_replace', F_StringReplace, 3, False);
  Function_Add('string_replace_all', F_StringReplaceAll, 3, False);
  Function_Add('string_count', F_StringCount, 2, False);
  Function_Add('point_distance', F_PointDistance, 4, False);
  Function_Add('point_direction', F_PointDirection, 4, False);
  Function_Add('lengthdir_x', F_LengthDirX, 2, False);
  Function_Add('lengthdir_y', F_LengthDirY, 2, False);
end;

initialization
  InitMathFunctions;

end.
