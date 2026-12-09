unit Run_Score;

{$mode delphi}

interface

uses
  Graphics;

var
  HighScore_Background: Integer = -1;
  HighScore_BackColor: TColor = clCream; // $00F0FBFF
  HighScore_Color1: TColor = clRed;      // $000000FF
  HighScore_Color2: TColor = clBlack;    // $00000000
  HighScore_FontName: string = 'Times New Roman';
  HighScore_FontSize: Integer = 12;
  HighScore_FontStyle: TFontStyles = [];
  HighScore_Border: Boolean = True;
  HighScore_Caption: string = 'Top Ten Players';
  HighScore_Nobody: string = '<nobody>';
  HighScore_Esc: string = 'press <Escape> to close';

procedure HighScore_Show(numb: Integer);
procedure HighScore_Clear;
function HighScore_Value(place: Integer): Integer;
function HighScore_Name(place: Integer): string;
procedure HighScore_Add(str: string; numb: Integer);

implementation

uses
  SysUtils, Registry, GL, sdl, sdlutils,
  Run_Global, Background_Main,
  Graphics_OpenGL, Graphics_Texture, Graphics_Draw, Graphics_Text, Graphics_SDL;

var
  reg: TRegistry = nil;
  mainkey: string = '\Software\Game Maker\Scores\';
  NewInd: Integer;
  NewName: string;

function EncodeScore(name: string; val: Integer): string;
var
  a: array[1..1024] of Integer;
  i: Integer;
begin
  FillChar(a, SizeOf(a), 0);
  for i := 1 to 16 do
  begin
    a[i] := val mod 256;
    val := val div 256;
  end;
  for i := 1 to Length(name) do
    a[16 + i] := Ord(name[i]);
  for i := 1 to 1024 do
    a[i] := (a[i] + i + Game_ID) mod 256;
  Result := '';
  for i := 1 to Length(name) + 16 do
    Result := Result + Chr(65 + (a[i] div 16)) + Chr(65 + (a[i] mod 16));
end;

procedure DecodeScore(str: string; var name: string; var val: Integer);
var
  a: array[1..256] of Integer;
  i, m: Integer;
begin
  FillChar(a, SizeOf(a), 0);
  for i := 1 to Length(str) div 2 do
    a[i] := 16 * (Ord(str[2 * i - 1]) - 65) + (Ord(str[2 * i]) - 65);
  for i := 1 to 256 do
  begin
    a[i] := (a[i] - i - Game_ID) mod 256;
    if a[i] < 0 then
      a[i] := a[i] + 256;
  end;
  val := 0;
  m := 1;
  for i := 1 to 16 do
  begin
    val := val + m * a[i];
    m := m shl 8;
  end;
  name := '';
  for i := 17 to Length(str) div 2 do
    name := name + Chr(a[i]);
end;

procedure GetAll(place: Integer; var name: string; var val: Integer);
begin
  name := HighScore_Nobody;
  val := 0;
  if reg = nil then
    reg := TRegistry.Create;
  if reg.KeyExists(mainkey + IntToStr(Game_ID)) then
  begin
    reg.OpenKey(mainkey + IntToStr(Game_ID), True);
    if reg.ValueExists('Rank' + IntToStr(place)) then
      DecodeScore(reg.ReadString('Rank' + IntToStr(place)), name, val);
    reg.CloseKey;
  end;
end;

function GetName(place: Integer): string;
var
  val: Integer;
begin
  Result := '';
  GetAll(place, Result, val);
end;

function GetScore(place: Integer): Integer;
var
  name: string;
begin
  GetAll(place, name, Result);
end;

procedure SetAll(place: Integer; name: string; val: Integer);
begin
  if reg = nil then
    reg := TRegistry.Create;
  reg.OpenKey(mainkey + IntToStr(Game_ID), True);
  reg.WriteString('Rank' + IntToStr(place), EncodeScore(name, val));
  reg.CloseKey;
end;

procedure HighScore_Show(numb: Integer);
var
  i, j: Integer;
  x, y, w, h: Integer;
  tx, ty: Integer;
  mx, my: Integer;
  r: TSDL_Rect;
  backSurf: PSDL_Surface;
  event: TSDL_Event;
  done: Boolean;
  caretPos, tick: Integer;
  lastChar: Char;
  dispName: string;
  col: TColor;
begin
  NewInd := -1;
  for i := 1 to 10 do
  begin
    if GetScore(i) < numb then
    begin
      NewInd := i;
      for j := 9 downto i do
        SetAll(j + 1, GetName(j), GetScore(j));
      SetAll(i, '', numb);
      Break;
    end;
  end;

  GR_D3D_Set_View_Area(0.0, 0.0, G_Screen^.w, G_Screen^.h, 0.0);
  GR_Text_Set_HAlign(0);
  GR_Text_Set_VAlign(0);

  w := 366;
  h := 400;
  x := (G_Screen^.w - w) div 2;
  y := (G_Screen^.h - h) div 2;
  r := SDLRect(x, y, w, h);

  SDL_EnableUNICODE(1);
  NewName := '';
  caretPos := 1;
  tick := 0;
  lastChar := #0;
  mx := 0;
  my := 0;

  try
    backSurf := nil;
    if Background_Exists(HighScore_Background) then
      backSurf := Background_Data(HighScore_Background).i_bitmap.surface;
    done := False;
    while not done do
    begin
      while SDL_PollEvent(@event) <> 0 do
      begin
        case event.type_ of
          SDL_MOUSEBUTTONDOWN:
            begin
              mx := event.button.x;
              my := event.button.y;
            end;
          SDL_KEYDOWN:
            begin
              case event.key.keysym.sym of
                SDLK_RETURN, SDLK_ESCAPE:
                  done := True;
                SDLK_LEFT:
                  if caretPos > 1 then
                    Dec(caretPos);
                SDLK_RIGHT:
                  if Length(NewName) >= caretPos then
                    Inc(caretPos);
                SDLK_BACKSPACE:
                  if caretPos > 1 then
                  begin
                    Delete(NewName, caretPos - 1, 1);
                    Dec(caretPos);
                  end;
                SDLK_DELETE:
                  if Length(NewName) >= caretPos then
                    Delete(NewName, caretPos, 1);
              else
                if event.key.keysym.unicode > 0 then
                  lastChar := Chr(event.key.keysym.unicode and $FF)
                else
                  lastChar := #0;
              end;
            end;
          SDL_KEYUP:
            begin
              if lastChar <> #0 then
              begin
                Insert(string(lastChar), NewName, caretPos);
                lastChar := #0;
                Inc(caretPos);
              end;
            end;
          SDL_QUITEV:
            done := True;
        end;
      end;

      if NewInd > 0 then
      begin
        dispName := Copy(NewName, 1, Length(NewName));
        Insert('|', dispName, caretPos);
        SetAll(NewInd, dispName, GetScore(NewInd));
      end;
      Inc(tick);

      glClearColor(HighScore_BackColor, HighScore_BackColor, HighScore_BackColor, 1.0);
      glClear(GL_COLOR_BUFFER_BIT or GL_DEPTH_BUFFER_BIT);
      if backSurf <> nil then
        GR_Texture_Draw_Stretched(backSurf, r.x, r.y, r.w, r.h, $FFFFFF, 0.0);

      GR_Draw_Set_Color($FFFFFF);
      GR_Text_Draw((x + w - Length(HighScore_Caption)) div 2, y + 4, HighScore_Caption, -1, -1);

      GR_Draw_Set_Color(HighScore_Color2);
      GR_Text_Draw((x + w - Length(HighScore_Esc)) div 2, y + h - 20, HighScore_Esc, -1, -1);

      tx := x + 15;
      ty := y + 45;
      for i := 1 to 10 do
      begin
        if i = NewInd then
          col := HighScore_Color1
        else
          col := HighScore_Color2;
        GR_Draw_Set_Color(col);
        GR_Text_Draw(tx, ty, IntToStr(i), -1, -1);
        GR_Text_Draw(tx + 50, ty, GetName(i), -1, -1);
        GR_Text_Draw(tx + 250, ty, IntToStr(GetScore(i)), -1, -1);
        Inc(ty, 30);
      end;

      Graphics_Flip_SDL;
    end;
  finally
  end;

  SDL_EnableUNICODE(0);
  if NewInd > 0 then
    SetAll(NewInd, NewName, GetScore(NewInd));
end;

procedure HighScore_Clear;
var
  i: Integer;
begin
  for i := 1 to 10 do
    SetAll(i, HighScore_Nobody, 0);
end;

function HighScore_Value(place: Integer): Integer;
begin
  Result := GetScore(place);
end;

function HighScore_Name(place: Integer): string;
begin
  Result := GetName(place);
end;

procedure HighScore_Add(str: string; numb: Integer);
var
  i, j: Integer;
begin
  for i := 1 to 10 do
  begin
    if GetScore(i) < numb then
    begin
      for j := 9 downto i do
        SetAll(j + 1, GetName(j), GetScore(j));
      SetAll(i, str, numb);
      Exit;
    end;
  end;
end;

end.
