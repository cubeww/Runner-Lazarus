unit Graphics_Support;

{$mode delphi}

interface

uses
  Graphics;

function GR_Color_To_D3DColor(col: TColor; alpha: Real): LongWord;
function GR_D3DColor_Change_Alpha(col: LongWord; alpha: Real): LongWord;
function GR_Color_Merge(col1, col2: TColor; val: Real): TColor;

implementation

function GR_Color_To_D3DColor(col: TColor; alpha: Real): LongWord;
var
  a: Real;
begin
  a := alpha * 255.0;
  if a < 0.0 then a := 0.0;
  if a > 255.0 then a := 255.0;
  Result := (LongWord(col) and $FFFFFF) or (LongWord(Round(a)) shl 24);
end;

function GR_D3DColor_Change_Alpha(col: LongWord; alpha: Real): LongWord;
var
  a: Real;
begin
  a := alpha * 255.0;
  if a < 0.0 then a := 0.0;
  if a > 255.0 then a := 255.0;
  Result := (col and $FFFFFF) or (LongWord(Round(a)) shl 24);
end;

function GR_Color_Merge(col1, col2: TColor; val: Real): TColor;
var
  r, g, b: Byte;
begin
  r := Round((1.0 - val) * (col1 and $FF) + val * (col2 and $FF));
  g := Round((1.0 - val) * ((col1 shr 8) and $FF) + val * ((col2 shr 8) and $FF));
  b := Round((1.0 - val) * ((col1 shr 16) and $FF) + val * ((col2 shr 16) and $FF));
  Result := TColor(r + (Integer(g) shl 8) + (Integer(b) shl 16));
end;

end.
