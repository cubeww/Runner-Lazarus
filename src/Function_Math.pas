unit Function_Math;

{$mode delphi}

interface

procedure InitMathFunctions;

implementation

uses
  {$IFDEF WINDOWS}Windows,{$ENDIF}
  SysUtils, Math,
  Code_Main, Code_Function, Code_Error, Instance_Class,
  Font_Class, Graphics_Text;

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

function F_RandomRange(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  lo, hi, t: Real;
begin
  Result.kind := VALUE_REAL;
  lo := args[0].val;
  hi := args[1].val;
  if hi < lo then
  begin
    t := lo;
    lo := hi;
    hi := t;
  end;
  Result.val := lo + Random * (hi - lo);
end;

function F_IRandom(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  n: Integer;
begin
  Result.kind := VALUE_REAL;
  n := Math.Floor(args[0].val) + 1;
  if n > 0 then
    Result.val := Random(n)
  else
    Result.val := 0;
end;

function F_IRandomRange(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  lo, hi, t: Integer;
begin
  Result.kind := VALUE_REAL;
  lo := Math.Floor(args[0].val);
  hi := Math.Floor(args[1].val);
  if lo > hi then
  begin
    t := lo;
    lo := hi;
    hi := t;
  end;
  Result.val := lo + Random(hi - lo + 1);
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
  { Matches gm81.exe sub_633CB4 (1e-13 zero tolerance) }
  if args[0].val > -1e-13 then
  begin
    if args[0].val < 1e-13 then
      Result.val := 0
    else
      Result.val := 1;
  end
  else
    Result.val := -1;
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

function F_Clamp(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  v: Real;
begin
  Result.kind := VALUE_REAL;
  v := args[0].val;
  if numb = 3 then
  begin
    if v < args[1].val then
      v := args[1].val;
    if v > args[2].val then
      v := args[2].val;
  end;
  Result.val := v;
end;

function F_Lerp(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  v: Real;
begin
  Result.kind := VALUE_REAL;
  v := args[0].val;
  if numb = 3 then
    v := v + (args[1].val - args[0].val) * args[2].val;
  Result.val := v;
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
var
  b: Byte;
  {$IFDEF WINDOWS}
  ch: AnsiChar;
  wc: WideChar;
  cp: LongWord;
  {$ENDIF}
begin
  Result.kind := VALUE_STRING;
  b := Byte(Round(args[0].val));
  if b < 128 then
  begin
    Result.str := Chr(b);
    Exit;
  end;
  {$IFDEF WINDOWS}
  if (GR_Current_Font <> nil) and (not GR_Current_Font.IsSpriteFont) then
  begin
    case GR_Current_Font.s_charset of
      128: cp := 932;
      129: cp := 949;
      130: cp := 1361;
      134: cp := 936;
      136: cp := 950;
      161: cp := 1253;
      162: cp := 1254;
      163: cp := 1258;
      177: cp := 1255;
      178: cp := 1256;
      186: cp := 1257;
      204: cp := 1251;
      222: cp := 874;
      238: cp := 1250;
    else
      cp := 1252;
    end;
    ch := AnsiChar(b);
    wc := #0;
    if MultiByteToWideChar(cp, 0, @ch, 1, @wc, 1) > 0 then
    begin
      Result.str := UTF8Encode(UnicodeString(wc));
      Exit;
    end;
  end;
  {$ENDIF}
  Result.str := UTF8Encode(UnicodeString(WideChar(b)));
end;

function F_AnsiChar(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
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
var
  s: string;
  i, len, cnt: Integer;
  b: Byte;
begin
  Result.kind := VALUE_REAL;
  s := args[0].str;
  len := Length(s);
  cnt := 0;
  i := 1;
  while i <= len do
  begin
    b := Byte(s[i]);
    if (b >= $C2) and (b <= $FD) then
    begin
      if (b and $E0) = $C0 then Inc(i, 2)
      else if (b and $F0) = $E0 then Inc(i, 3)
      else if (b and $F8) = $F0 then Inc(i, 4)
      else if (b and $FC) = $F8 then Inc(i, 5)
      else if (b and $FE) = $FC then Inc(i, 6)
      else Inc(i);
    end
    else
      Inc(i);
    Inc(cnt);
  end;
  Result.val := cnt;
end;

function F_StringByteLength(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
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
var
  idx: Integer;
  us: UnicodeString;
begin
  Result.kind := VALUE_STRING;
  Result.str := '';
  if args[0].kind <> VALUE_STRING then
    Exit;
  idx := Round(args[1].val);
  if idx <= 0 then
    Exit;
  us := UTF8Decode(args[0].str);
  if idx <= Length(us) then
    Result.str := UTF8Encode(UnicodeString(us[idx]));
end;

function F_StringByteAt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  idx: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  idx := Round(args[1].val);
  if (idx >= 1) and (idx <= Length(args[0].str)) then
    Result.val := Byte(args[0].str[idx]);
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

function F_PointDistance3D(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Sqrt(
    Sqr(args[3].val - args[0].val) +
    Sqr(args[4].val - args[1].val) +
    Sqr(args[5].val - args[2].val));
end;

function F_DotProduct(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  len1, len2: Real;
begin
  // GM 8.1 dot_product returns the normalized dot product
  Result.kind := VALUE_REAL;
  len1 := Sqrt(Sqr(args[0].val) + Sqr(args[1].val));
  len2 := Sqrt(Sqr(args[2].val) + Sqr(args[3].val));
  if (len1 * len2) <> 0.0 then
    Result.val := (args[0].val * args[2].val + args[1].val * args[3].val) / (len1 * len2)
  else
    Result.val := 0.0;
end;

function F_DotProduct3D(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  len1, len2: Real;
begin
  // GM 8.1 dot_product_3d returns the normalized 3D dot product
  Result.kind := VALUE_REAL;
  len1 := Sqrt(Sqr(args[0].val) + Sqr(args[1].val) + Sqr(args[2].val));
  len2 := Sqrt(Sqr(args[3].val) + Sqr(args[4].val) + Sqr(args[5].val));
  if (len1 * len2) <> 0.0 then
    Result.val := (args[0].val * args[3].val + args[1].val * args[4].val + args[2].val * args[5].val) / (len1 * len2)
  else
    Result.val := 0.0;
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
  Function_Add('random_range', F_RandomRange, 2, False);
  Function_Add('irandom', F_IRandom, 1, False);
  Function_Add('irandom_range', F_IRandomRange, 2, False);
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
  Function_Add('clamp', F_Clamp, 3, True);
  Function_Add('lerp', F_Lerp, 3, True);
  Function_Add('real', F_Real, 1, False);
  Function_Add('string', F_String, 1, False);
  Function_Add('string_format', F_StringFormat, 3, False);
  Function_Add('chr', F_Chr, 1, False);
  Function_Add('ansi_char', F_AnsiChar, 1, False);
  Function_Add('ord', F_Ord, 1, False);
  Function_Add('string_length', F_StringLength, 1, False);
  Function_Add('string_byte_length', F_StringByteLength, 1, False);
  Function_Add('string_pos', F_StringPos, 2, False);
  Function_Add('string_copy', F_StringCopy, 3, False);
  Function_Add('string_char_at', F_StringCharAt, 2, False);
  Function_Add('string_byte_at', F_StringByteAt, 2, False);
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
  Function_Add('point_distance_3d', F_PointDistance3D, 6, True);
  Function_Add('point_direction', F_PointDirection, 4, False);
  Function_Add('dot_product', F_DotProduct, 4, True);
  Function_Add('dot_product_3d', F_DotProduct3D, 6, True);
  Function_Add('lengthdir_x', F_LengthDirX, 2, False);
  Function_Add('lengthdir_y', F_LengthDirY, 2, False);
end;

initialization
  InitMathFunctions;

end.
