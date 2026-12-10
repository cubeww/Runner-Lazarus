unit Code_Operator;

{$mode delphi}

interface

uses
  SysUtils, Code_Main;

function PerformUnaryOperation(code: CCode; pos: Integer; op: Integer; var val: RValue): Boolean;
function PerformBinaryOperation(code: CCode; pos: Integer; op: Integer; var val1: RValue; const val2: RValue): Boolean;

implementation

uses
  Math, Code_Error;

function PerformUnaryOperation(code: CCode; pos: Integer; op: Integer; var val: RValue): Boolean;
begin
  Result := False;
  if val.kind <> VALUE_REAL then
  begin
    Code_Report_Error(code, pos, 'Wrong type of arguments to unary operator.');
    Exit;
  end;

  case op of
    203: // logical not (! / not)
      begin
        if val.val < 0.5 then
          val.val := 1.0
        else
          val.val := 0.0;
        Result := True;
      end;
    210: // unary plus (+)
      begin
        Result := True;
      end;
    211: // unary minus (-)
      begin
        val.val := -val.val;
        Result := True;
      end;
    220: // bitwise not (~)
      begin
        val.val := not Round(val.val);
        Result := True;
      end;
    else
      Code_Report_Error(code, pos, 'Internal error: unknown unary operator.');
  end;
end;

function PerformBinaryOperation(code: CCode; pos: Integer; op: Integer; var val1: RValue; const val2: RValue): Boolean;
var
  i: Integer;
  n: Integer;
  d: Extended;
  diff: Real;
begin
  Result := False;
  case op of
    212: // multiply (*)
      begin
        if (val1.kind = VALUE_REAL) and (val2.kind = VALUE_REAL) then
        begin
          val1.val := val1.val * val2.val;
          Result := True;
        end
        else if (val1.kind = VALUE_REAL) and (val2.kind = VALUE_STRING) then
        begin
          val1.kind := VALUE_STRING;
          val1.str := '';
          n := Round(val1.val);
          for i := 0 to n - 1 do
            val1.str := val1.str + val2.str;
          Result := True;
        end
        else
          Code_Report_Error(code, pos, 'Wrong type of arguments to *.');
      end;

    213: // divide (/)
      begin
        if (val1.kind <> VALUE_REAL) or (val2.kind <> VALUE_REAL) then
          Code_Report_Error(code, pos, 'Wrong type of arguments to /.')
        else if val2.val = 0.0 then
          Code_Report_Error(code, pos, 'Division by 0.')
        else
        begin
          val1.val := val1.val / val2.val;
          Result := True;
        end;
      end;

    214: // integer division (div)
      begin
        if (val1.kind <> VALUE_REAL) or (val2.kind <> VALUE_REAL) then
          Code_Report_Error(code, pos, 'Wrong type of arguments to div.')
        else if val2.val = 0.0 then
          Code_Report_Error(code, pos, 'Division by 0.')
        else
        begin
          d := val1.val / val2.val;
          if d <= 0.0 then
            n := Ceil(d)
          else
            n := Floor(d);
          val1.val := n;
          Result := True;
        end;
      end;

    215: // modulo (mod)
      begin
        if (val1.kind <> VALUE_REAL) or (val2.kind <> VALUE_REAL) then
          Code_Report_Error(code, pos, 'Wrong type of arguments to mod.')
        else if val2.val = 0.0 then
          Code_Report_Error(code, pos, 'Modulo by 0.')
        else
        begin
          d := val1.val / val2.val;
          if d <= 0.0 then
            n := Ceil(d)
          else
            n := Floor(d);
          val1.val := val1.val - val2.val * n;
          Result := True;
        end;
      end;

    210: // add / concatenate (+)
      begin
        if (val1.kind = VALUE_REAL) and (val2.kind = VALUE_REAL) then
        begin
          val1.val := val1.val + val2.val;
          Result := True;
        end
        else if (val1.kind = VALUE_STRING) and (val2.kind = VALUE_STRING) then
        begin
          val1.str := val1.str + val2.str;
          Result := True;
        end
        else
          Code_Report_Error(code, pos, 'Wrong type of arguments to +.');
      end;

    211: // subtract (-)
      begin
        if (val1.kind = VALUE_REAL) and (val2.kind = VALUE_REAL) then
        begin
          val1.val := val1.val - val2.val;
          Result := True;
        end
        else
          Code_Report_Error(code, pos, 'Wrong type of arguments to -.');
      end;

    101, 204, 205, 206, 207, 208, 209: // comparisons (=, <, <=, ==, !=/<>, >=, >)
      begin
        if val1.kind <> val2.kind then
          Code_Report_Error(code, pos, 'Cannot compare arguments.')
        else
        begin
          if val1.kind = VALUE_STRING then
            diff := CompareStr(val1.str, val2.str)
          else
            diff := val1.val - val2.val;
          val1.kind := VALUE_REAL;
          { Exact gm81.exe 1e-13 comparison tolerance (0x573270..0x5733C8) }
          case op of
            204: val1.val := Ord(diff < -1e-13);
            205: val1.val := Ord(diff <= 1e-13);
            101, 206: val1.val := Ord((diff > -1e-13) and (diff < 1e-13));
            207: val1.val := Ord((diff < -1e-13) or (diff > 1e-13));
            208: val1.val := Ord(diff >= -1e-13);
            209: val1.val := Ord(diff > 1e-13);
          end;
          Result := True;
        end;
      end;

    201: // logical and (&& / and)
      begin
        if (val1.kind = VALUE_REAL) and (val2.kind = VALUE_REAL) then
        begin
          val1.val := Ord((val1.val >= 0.5) and (val2.val >= 0.5));
          Result := True;
        end
        else
          Code_Report_Error(code, pos, 'Wrong type of arguments for &&.');
      end;

    202: // logical or (|| / or)
      begin
        if (val1.kind = VALUE_REAL) and (val2.kind = VALUE_REAL) then
        begin
          val1.val := Ord((val1.val >= 0.5) or (val2.val >= 0.5));
          Result := True;
        end
        else
          Code_Report_Error(code, pos, 'Wrong type of arguments for ||.');
      end;

    216: // logical xor (^^ / xor)
      begin
        if (val1.kind = VALUE_REAL) and (val2.kind = VALUE_REAL) then
        begin
          val1.val := Ord((val1.val >= 0.5) xor (val2.val >= 0.5));
          Result := True;
        end
        else
          Code_Report_Error(code, pos, 'Wrong type of arguments for ^^.');
      end;

    217: // bitwise or (|)
      begin
        if (val1.kind = VALUE_REAL) and (val2.kind = VALUE_REAL) then
        begin
          val1.val := Round(val1.val) or Round(val2.val);
          Result := True;
        end
        else
          Code_Report_Error(code, pos, 'Wrong type of arguments for |.');
      end;

    218: // bitwise and (&)
      begin
        if (val1.kind = VALUE_REAL) and (val2.kind = VALUE_REAL) then
        begin
          val1.val := Round(val1.val) and Round(val2.val);
          Result := True;
        end
        else
          Code_Report_Error(code, pos, 'Wrong type of arguments for &.');
      end;

    219: // bitwise xor (^)
      begin
        if (val1.kind = VALUE_REAL) and (val2.kind = VALUE_REAL) then
        begin
          val1.val := Round(val1.val) xor Round(val2.val);
          Result := True;
        end
        else
          Code_Report_Error(code, pos, 'Wrong type of arguments for ^.');
      end;

    221: // shift left (<<)
      begin
        if (val1.kind = VALUE_REAL) and (val2.kind = VALUE_REAL) then
        begin
          val1.val := Round(val1.val) shl Round(val2.val);
          Result := True;
        end
        else
          Code_Report_Error(code, pos, 'Wrong type of arguments for <<.');
      end;

    222: // shift right (>>)
      begin
        if (val1.kind = VALUE_REAL) and (val2.kind = VALUE_REAL) then
        begin
          val1.val := Round(val1.val) shr Round(val2.val);
          Result := True;
        end
        else
          Code_Report_Error(code, pos, 'Wrong type of arguments for >>.');
      end;

    else
      Code_Report_Error(code, pos, 'Internal error: unknown binary operator.');
  end;
end;

end.
