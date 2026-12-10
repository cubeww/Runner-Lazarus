unit Graphics_Support;

{$mode delphi}

interface

uses
  Graphics;

function GR_Color_To_D3DColor(col: TColor; alpha: Real): LongWord;
function GR_D3DColor_Change_Alpha(col: LongWord; alpha: Real): LongWord;
function GR_D3DColor_To_Color(col: LongWord): TColor;
function GR_Color_Merge(col1, col2: TColor; val: Real): TColor;

implementation

function GR_Color_To_D3DColor(col: TColor; alpha: Real): LongWord;
var
  c, a: LongWord;
  af: Real;
begin
  { Convert low 24-bit BGR COLORREF to D3DCOLOR (0xAARRGGBB) without ColorToRGB
    system-color lookup (so -1 / 0xFFFFFFFF maps to 0xFFFFFF), matching gm81.exe sub_56382C }
  c := LongWord(col);
  af := alpha * 255.0;
  if af < 0.0 then af := 0.0;
  if af > 255.0 then af := 255.0;
  a := LongWord(Round(af)) and $FF;
  Result := ((c and $FF0000) shr 16) or (c and $00FF00) or ((c and $0000FF) shl 16) or (a shl 24);
end;

function GR_D3DColor_Change_Alpha(col: LongWord; alpha: Real): LongWord;
var
  a: LongWord;
  af: Real;
begin
  af := alpha * 255.0;
  if af < 0.0 then af := 0.0;
  if af > 255.0 then af := 255.0;
  a := LongWord(Round(af)) and $FF;
  Result := (col and $00FFFFFF) or (a shl 24);
end;

function GR_D3DColor_To_Color(col: LongWord): TColor;
begin
  { Convert D3DCOLOR (0xAARRGGBB) back to Win32 COLORREF (0x00BBGGRR) matching gm81.exe sub_56396C }
  Result := TColor(((col and $FF0000) shr 16) or (col and $00FF00) or ((col and $0000FF) shl 16));
end;

function GR_Color_Merge(col1, col2: TColor; val: Real): TColor;
var
  c1, c2: LongWord;
  r, g, b: Byte;
begin
  c1 := LongWord(col1);
  c2 := LongWord(col2);
  r := Byte(Round((1.0 - val) * (c1 and $FF) + val * (c2 and $FF)));
  g := Byte(Round((1.0 - val) * ((c1 shr 8) and $FF) + val * ((c2 shr 8) and $FF)));
  b := Byte(Round((1.0 - val) * ((c1 shr 16) and $FF) + val * ((c2 shr 16) and $FF)));
  Result := TColor(LongWord(r) + (LongWord(g) shl 8) + (LongWord(b) shl 16));
end;

end.
