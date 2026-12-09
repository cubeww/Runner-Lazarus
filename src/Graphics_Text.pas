unit Graphics_Text;

{$mode delphi}

interface

uses
  Graphics, Font_Class;

function GR_Default_Font: CFont;
function GR_Current_Font: CFont;
procedure GR_Set_Font(f: CFont);

procedure GR_Text_Set_Font(fid: Integer);
procedure GR_Text_Set_HAlign(align: Integer);
procedure GR_Text_Set_VAlign(align: Integer);

function GR_Text_Width(str: string; sep, w: Integer): Integer;
function GR_Text_Height(str: string; sep, w: Integer): Integer;
function GR_Font_Text_Width(f: CFont; str: string; sep, w: Integer): Integer;
function GR_Font_Text_Height(f: CFont; str: string; sep, w: Integer): Integer;

procedure GR_Text_Draw(x, y: Real; str: string; sep, w: Integer);
procedure GR_Font_Text_Draw(f: CFont; x, y: Real; str: string; sep, w: Integer);
procedure GR_Text_Draw_Transformed(x, y: Real; str: string; sep, w: Integer; xscale, yscale, angle: Real);
procedure GR_Text_Draw_Color(x, y: Real; str: string; sep, w: Integer; c1, c2, c3, c4: TColor; alpha: Real);
procedure GR_Text_Draw_Transformed_Color(x, y: Real; str: string; sep, w: Integer; xscale, yscale, angle: Real; c1, c2, c3, c4: TColor; alpha: Real);

implementation

uses
  Classes, Math, Font_Main, Support_Various, Graphics_Draw;

var
  DefFont: CFont = nil;
  TheFont: CFont = nil;
  FontId: Integer = -1;
  DefFontId: Integer = -1;
  HAlign: Integer = 0;
  VAlign: Integer = 0;

procedure MakeDefaultFont;
begin
  if DefFont = nil then
  begin
    DefFontId := Font_Add('Arial', 12, False, False, 32, 127);
    FontId := DefFontId;
    DefFont := Font_Data(DefFontId);
  end;
end;

function GetFont: CFont;
begin
  if Font_Exists(FontId) then
    Result := Font_Data(FontId)
  else
  begin
    if DefFont = nil then
      MakeDefaultFont;
    Result := DefFont;
  end;
end;

procedure SetFont;
begin
  TheFont := GetFont;
end;

function GR_Default_Font: CFont;
begin
  if DefFont = nil then
    MakeDefaultFont;
  Result := DefFont;
end;

function GR_Current_Font: CFont;
begin
  Result := TheFont;
end;

procedure GR_Set_Font(f: CFont);
begin
  TheFont := f;
end;

procedure Split_Font_TextBlock(f: CFont; str: string; w: Integer; var list: TStringList);
var
  p, len, i, j: Integer;
  sub, line, wrd: string;
begin
  list.Clear;
  TheFont := f;
  str := String_Replace_Hash(str);
  p := 1;
  len := Length(str);
  while p <= len do
  begin
    i := p;
    while (i <= len) and (str[i] <> #13) and (str[i] <> #10) do
      Inc(i);
    sub := Copy(str, p, i - p);
    if w >= 0 then
    begin
      while Length(sub) > 0 do
      begin
        j := 1;
        while (j <= Length(sub)) and (sub[j] <> ' ') and (sub[j] <> '-') do
          Inc(j);
        line := Copy(sub, 1, j - 1);
        if j <= Length(sub) then
          line := line + sub[j];
        Delete(sub, 1, j);
        while (TheFont.TextWidth(line) < w) and (Length(sub) > 0) do
        begin
          j := 1;
          while (j <= Length(sub)) and (sub[j] <> ' ') and (sub[j] <> '-') do
            Inc(j);
          wrd := Copy(sub, 1, j - 1);
          if j <= Length(sub) then
            wrd := wrd + sub[j];
          if TheFont.TextWidth(line) + TheFont.TextWidth(wrd) > w then
            Break;
          line := line + wrd;
          Delete(sub, 1, j);
        end;
        list.Add(line);
      end;
    end
    else
      list.Add(sub);
    p := i + 1;
  end;
end;

procedure Split_TextBlock(str: string; w: Integer; var list: TStringList);
begin
  Split_Font_TextBlock(GetFont, str, w, list);
end;

procedure GR_Text_Set_Font(fid: Integer);
begin
  if Font_Exists(fid) then
    FontId := fid
  else
  begin
    if DefFont = nil then
      MakeDefaultFont;
    FontId := -1;
  end;
end;

procedure GR_Text_Set_HAlign(align: Integer);
begin
  case align of
    0: HAlign := 0;
    1: HAlign := 1;
    2: HAlign := 2;
  else
    HAlign := 0;
  end;
end;

procedure GR_Text_Set_VAlign(align: Integer);
begin
  case align of
    0: VAlign := 0;
    1: VAlign := 1;
    2: VAlign := 2;
  else
    VAlign := 0;
  end;
end;

function GR_Text_Width(str: string; sep, w: Integer): Integer;
begin
  Result := GR_Font_Text_Width(GetFont, str, sep, w);
end;

function GR_Text_Height(str: string; sep, w: Integer): Integer;
begin
  Result := GR_Font_Text_Height(GetFont, str, sep, w);
end;

function GR_Font_Text_Width(f: CFont; str: string; sep, w: Integer): Integer;
var
  list: TStringList;
  i: Integer;
begin
  TheFont := f;
  Result := 1;
  list := TStringList.Create;
  Split_Font_TextBlock(TheFont, str, w, list);
  for i := 0 to list.Count - 1 do
    Result := Max(Result, TheFont.TextWidth(list[i]));
  list.Free;
end;

function GR_Font_Text_Height(f: CFont; str: string; sep, w: Integer): Integer;
var
  list: TStringList;
begin
  TheFont := f;
  Result := 1;
  list := TStringList.Create;
  Split_Font_TextBlock(TheFont, str, w, list);
  if sep < 0 then
    sep := TheFont.TextHeight('W') + 1;
  if list.Count > 0 then
    Result := sep * (list.Count - 1) + TheFont.TextHeight('W') + 1;
  list.Free;
end;

procedure GR_Text_Draw(x, y: Real; str: string; sep, w: Integer);
begin
  GR_Font_Text_Draw(GetFont, x, y, str, sep, w);
end;

procedure GR_Font_Text_Draw(f: CFont; x, y: Real; str: string; sep, w: Integer);
var
  list: TStringList;
  i: Integer;
  dx, dy: Real;
begin
  TheFont := f;
  list := TStringList.Create;
  Split_Font_TextBlock(f, str, w, list);
  if sep < 0 then
    sep := TheFont.TextHeight('W') + 1;
  if VAlign = 1 then
    y := y - (sep * list.Count) div 2;
  if VAlign = 2 then
    y := y - sep * list.Count;
  for i := 0 to list.Count - 1 do
  begin
    dx := 0.0;
    dy := 0.0;
    if HAlign = 1 then
      dx := -(TheFont.TextWidth(list[i]) div 2);
    if HAlign = 2 then
      dx := -TheFont.TextWidth(list[i]);
    TheFont.Draw_String(x + dx, y + dy, list[i], GR_Draw_Get_Color, GR_Draw_Get_Alpha);
    y := y + sep;
  end;
  list.Free;
end;

procedure GR_Text_Draw_Transformed(x, y: Real; str: string; sep, w: Integer; xscale, yscale, angle: Real);
var
  list: TStringList;
  i: Integer;
  ss, cc, sx, sy, dx, dy: Real;
begin
  SetFont;
  list := TStringList.Create;
  Split_TextBlock(str, w, list);
  ss := Sin(angle * Pi / 180.0);
  cc := Cos(angle * Pi / 180.0);
  if sep < 0 then
    sep := TheFont.TextHeight('W') + 1;
  sx := sep * yscale * ss;
  sy := sep * yscale * cc;
  if VAlign = 1 then
  begin
    y := y - Round(list.Count * sy / 2.0);
    x := x - Round(list.Count * sx / 2.0);
  end;
  if VAlign = 2 then
  begin
    y := y - Round(list.Count * sy);
    x := x - Round(list.Count * sx);
  end;
  for i := 0 to list.Count - 1 do
  begin
    dx := 0.0;
    dy := 0.0;
    if HAlign = 1 then
      dx := -Round(TheFont.TextWidth(list[i]) * xscale / 2.0);
    if HAlign = 2 then
      dx := -Round(TheFont.TextWidth(list[i]) * xscale);
    TheFont.Draw_String_Transformed(
      x + dx * cc + dy * ss,
      y - dx * ss + dy * cc,
      list[i], xscale, yscale, angle,
      GR_Draw_Get_Color, GR_Draw_Get_Alpha);
    x := x + sx;
    y := y + sy;
  end;
  list.Free;
end;

procedure GR_Text_Draw_Color(x, y: Real; str: string; sep, w: Integer; c1, c2, c3, c4: TColor; alpha: Real);
var
  list: TStringList;
  i: Integer;
  dx, dy: Real;
begin
  SetFont;
  list := TStringList.Create;
  Split_TextBlock(str, w, list);
  if sep < 0 then
    sep := TheFont.TextHeight('W') + 1;
  if VAlign = 1 then
    y := y - (sep * list.Count) div 2;
  if VAlign = 2 then
    y := y - sep * list.Count;
  for i := 0 to list.Count - 1 do
  begin
    dx := 0.0;
    dy := 0.0;
    if HAlign = 1 then
      dx := -(TheFont.TextWidth(list[i]) div 2);
    if HAlign = 2 then
      dx := -TheFont.TextWidth(list[i]);
    TheFont.Draw_String_Color(x + dx, y + dy, list[i], c1, c2, c3, c4, alpha);
    y := y + sep;
  end;
  list.Free;
end;

procedure GR_Text_Draw_Transformed_Color(x, y: Real; str: string; sep, w: Integer; xscale, yscale, angle: Real; c1, c2, c3, c4: TColor; alpha: Real);
var
  list: TStringList;
  i: Integer;
  ss, cc, sx, sy, dx, dy: Real;
begin
  SetFont;
  list := TStringList.Create;
  Split_TextBlock(str, w, list);
  ss := Sin(angle * Pi / 180.0);
  cc := Cos(angle * Pi / 180.0);
  if sep < 0 then
    sep := TheFont.TextHeight('W') + 1;
  sx := sep * yscale * ss;
  sy := sep * yscale * cc;
  if VAlign = 1 then
  begin
    y := y - Round(list.Count * sy / 2.0);
    x := x - Round(list.Count * sx / 2.0);
  end;
  if VAlign = 2 then
  begin
    y := y - Round(list.Count * sy);
    x := x - Round(list.Count * sx);
  end;
  for i := 0 to list.Count - 1 do
  begin
    dx := 0.0;
    dy := 0.0;
    if HAlign = 1 then
      dx := -Round(TheFont.TextWidth(list[i]) * xscale / 2.0);
    if HAlign = 2 then
      dx := -Round(TheFont.TextWidth(list[i]) * xscale);
    TheFont.Draw_String_Transformed_Color(
      x + dx * cc + dy * ss,
      y - dx * ss + dy * cc,
      list[i], xscale, yscale, angle,
      c1, c2, c3, c4, alpha);
    x := x + sx;
    y := y + sy;
  end;
  list.Free;
end;

end.
