unit Support_Color;

{$mode delphi}

interface

uses
  Graphics, Math;

type
  TRGB = packed record
    b, g, r: Byte;
  end;

  THSV = packed record
    h, s, v: Byte;
  end;

function Color_RGB(r, g, b: Integer): TRGB;
function Color_HSV(h, s, v: Integer): THSV;
function Color_ColorToRGB(col: TColor): TRGB;
function Color_RGBToColor(rgb: TRGB): TColor;
function Color_ColorToHSV(col: TColor): THSV;
function Color_HSVToColor(hsv: THSV): TColor;
function Color_RGBToHSV(rgb: TRGB): THSV;
function Color_HSVToRGB(hsv: THSV): TRGB;
function Color_Merge(col1, col2: TColor; val: Real): TColor;
function Color_MergeRGB(rgb1, rgb2: TRGB; val: Real): TRGB;

implementation

function Color_RGB(r, g, b: Integer): TRGB;
begin
  Result.r := Byte(r mod 256);
  Result.g := Byte(g mod 256);
  Result.b := Byte(b mod 256);
end;

function Color_HSV(h, s, v: Integer): THSV;
begin
  Result.h := Byte(h mod 256);
  Result.s := Byte(s mod 256);
  Result.v := Byte(v mod 256);
end;

function Color_ColorToRGB(col: TColor): TRGB;
begin
  Result.b := Byte((col mod $1000000) div $10000);
  Result.g := Byte((col mod $10000) div $100);
  Result.r := Byte(col mod $100);
end;

function Color_RGBToColor(rgb: TRGB): TColor;
begin
  Result := TColor(Integer(rgb.r) + (Integer(rgb.g) shl 8) + (Integer(rgb.b) shl 16));
end;

function Color_ColorToHSV(col: TColor): THSV;
begin
  Result := Color_RGBToHSV(Color_ColorToRGB(col));
end;

function Color_HSVToColor(hsv: THSV): TColor;
begin
  Result := Color_RGBToColor(Color_HSVToRGB(hsv));
end;

function Color_RGBToHSV(rgb: TRGB): THSV;
var
  r, g, b: Real;
  h, s, v: Real;
  minVal, delta: Real;
begin
  r := rgb.r / 255.0;
  g := rgb.g / 255.0;
  b := rgb.b / 255.0;
  minVal := MinValue([r, g, b]);
  v := MaxValue([r, g, b]);
  delta := v - minVal;
  if v = 0.0 then
    s := 0.0
  else
    s := delta / v;
  if s = 0.0 then
    h := 0.0
  else if r = v then
    h := (g - b) * 60.0 / delta
  else if g = v then
    h := 120.0 + (b - r) * 60.0 / delta
  else
    h := 240.0 + (r - g) * 60.0 / delta;
  if h < 0.0 then
    h := h + 360.0;
  Result.v := Trunc(255.0 * v);
  Result.s := Trunc(255.0 * s);
  Result.h := Trunc(255.0 * h / 360.0);
end;

function Color_HSVToRGB(hsv: THSV): TRGB;
var
  h, s, v: Real;
  r, g, b: Real;
  hf, f, p, q, t: Real;
  sector: Integer;
begin
  h := (360.0 * hsv.h) / 255.0;
  if h = 360.0 then
    h := 0.0;
  s := hsv.s / 255.0;
  v := hsv.v / 255.0;
  if s = 0.0 then
  begin
    r := v;
    g := v;
    b := v;
  end
  else
  begin
    hf := h / 60.0;
    sector := Trunc(hf);
    f := hf - sector;
    p := v * (1.0 - s);
    q := v * (1.0 - s * f);
    t := v * (1.0 - s * (1.0 - f));
    case sector of
      0: begin r := v; g := t; b := p; end;
      1: begin r := q; g := v; b := p; end;
      2: begin r := p; g := v; b := t; end;
      3: begin r := p; g := q; b := v; end;
      4: begin r := t; g := p; b := v; end;
    else
      begin r := v; g := p; b := q; end;
    end;
  end;
  Result.r := Trunc(255.0 * r);
  Result.g := Trunc(255.0 * g);
  Result.b := Trunc(255.0 * b);
end;

function Color_Merge(col1, col2: TColor; val: Real): TColor;
begin
  Result := Color_RGBToColor(Color_MergeRGB(Color_ColorToRGB(col1), Color_ColorToRGB(col2), val));
end;

function Color_MergeRGB(rgb1, rgb2: TRGB; val: Real): TRGB;
begin
  Result.r := Round((1.0 - val) * rgb1.r + val * rgb2.r);
  Result.g := Round((1.0 - val) * rgb1.g + val * rgb2.g);
  Result.b := Round((1.0 - val) * rgb1.b + val * rgb2.b);
end;

end.
