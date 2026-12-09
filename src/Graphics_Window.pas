unit Graphics_Window;

{$mode delphi}

interface

uses
  Graphics, Forms;

procedure GR_Window_Init(f: TForm);
function GR_Window_Get_Handle: LongWord;
procedure GR_Window_Set_Visible(val: Boolean);
function GR_Window_Get_Visible: Boolean;
procedure GR_Window_Set_FullScreen(val: Boolean);
function GR_Window_Get_FullScreen: Boolean;
procedure GR_Window_Set_ShowBorder(val: Boolean);
function GR_Window_Get_ShowBorder: Boolean;
procedure GR_Window_Set_ShowIcons(val: Boolean);
function GR_Window_Get_ShowIcons: Boolean;
procedure GR_Window_Set_StayOnTop(val: Boolean);
function GR_Window_Get_StayOnTop: Boolean;
procedure GR_Window_Set_Sizeable(val: Boolean);
function GR_Window_Get_Sizeable: Boolean;
procedure GR_Window_Set_Caption(str: string);
function GR_Window_Get_Caption: string;
procedure GR_Window_Set_Cursor(curs: Integer);
function GR_Window_Get_Cursor: Integer;
procedure GR_Window_Set_Color(col: TColor);
function GR_Window_Get_Color: TColor;
procedure GR_Window_Center;
procedure GR_Window_Default;
procedure GR_Window_Set_Rectangle(x, y, w, h: Integer);
procedure GR_Window_Set_Position(x, y: Integer);
procedure GR_Window_Set_Size(w, h: Integer);
function GR_Window_Get_X: Integer;
function GR_Window_Get_Y: Integer;
function GR_Window_Get_Width: Integer;
function GR_Window_Get_Height: Integer;
procedure GR_Window_Set_Region_Size(w, h: Integer; adaptwindow: Boolean);
function GR_Window_Get_Region_Width: Integer;
function GR_Window_Get_Region_Height: Integer;
procedure GR_Window_Set_Region_Scale(scale: Real; adaptwindow: Boolean);
function GR_Window_Get_Region_Scale: Real;
procedure GR_Window_Region_Convert(x, y: Integer; var rx, ry: Integer);
procedure GR_Window_View_Define(ind: Integer; portx, porty, portw, porth, worldx, worldy, worldw, worldh, worldangle: Real);
procedure GR_Window_View_Undefine(ind: Integer);
procedure GR_View_Undefine_All;
procedure GR_Window_View_Convert(ind, x, y: Integer; var vx, vy: Integer);
function GR_Window_Mouse_Get_X: Integer;
function GR_Window_Mouse_Get_Y: Integer;
procedure GR_Window_Mouse_Set(x, y: Integer);
procedure GR_Window_Region_Mouse_Set(x, y: Integer);
procedure GR_Window_Views_Convert(x, y: Integer; var vx, vy: Integer);
function GR_Window_View_Mouse_Get_X(ind: Integer): Integer;
function GR_Window_View_Mouse_Get_Y(ind: Integer): Integer;
procedure GR_Window_View_Mouse_Set(ind, x, y: Integer);
function GR_Window_Views_Mouse_Get_X: Integer;
function GR_Window_Views_Mouse_Get_Y: Integer;
procedure GR_Window_Views_Mouse_Set(x, y: Integer);

implementation

uses
  Math, sdl, Run_Global, Graphics_SDL;

type
  RView = record
    def: Boolean;
    worldx, worldy, worldw, worldh: Real;
    portx, porty, portw, porth: Real;
    worldangle: Real;
  end;

var
  Wind_Border: Boolean = True;
  Wind_BorderIcons: Boolean = True;
  Wind_FullScreen: Boolean = False;
  Wind_Sizeable: Boolean = True;
  Wind_X: Integer = 100;
  Wind_Y: Integer = 100;
  Wind_Width: Integer = 640;
  Wind_Height: Integer = 480;
  Wind_RegionWidth: Integer = 640;
  Wind_RegionHeight: Integer = 480;
  Wind_RegionScale: Real = 1.0;
  Wind_BusyChanging: Boolean = False;
  _views_count: Integer = 0;
  _views: array[0..31] of RView;

procedure Wind_SaveSize;
begin
  if Wind_FullScreen then
    Exit;
  if Wind_BusyChanging then
    Exit;
end;

procedure Wind_AdaptSize(force: Boolean);
begin
  Wind_BusyChanging := True;
  try
    if Wind_FullScreen then
      g_Video_Flags := g_Video_Flags or SDL_FULLSCREEN
    else
      g_Video_Flags := g_Video_Flags and ($FFFFFFFF xor LongWord(SDL_FULLSCREEN));
    Graphics_Set_Screen_SDL(Wind_Width, Wind_Height, 32, force);
  finally
    Wind_BusyChanging := False;
  end;
end;

procedure GR_Window_Init(f: TForm);
begin
  Wind_AdaptSize(False);
end;

function GR_Window_Get_Handle: LongWord;
begin
  Result := 0;
end;

procedure GR_Window_Set_Visible(val: Boolean);
begin
  Wind_SaveSize;
end;

function GR_Window_Get_Visible: Boolean;
begin
  Result := True;
end;

procedure GR_Window_Set_FullScreen(val: Boolean);
begin
  if val <> Wind_FullScreen then
  begin
    Wind_SaveSize;
    Wind_FullScreen := val;
    Wind_AdaptSize(True);
  end;
end;

function GR_Window_Get_FullScreen: Boolean;
begin
  Result := Wind_FullScreen;
end;

procedure GR_Window_Set_ShowBorder(val: Boolean);
begin
  Wind_SaveSize;
  Wind_Border := val;
  Wind_AdaptSize(False);
end;

function GR_Window_Get_ShowBorder: Boolean;
begin
  Result := Wind_Border;
end;

procedure GR_Window_Set_ShowIcons(val: Boolean);
begin
  Wind_SaveSize;
  Wind_BorderIcons := val;
  Wind_AdaptSize(False);
end;

function GR_Window_Get_ShowIcons: Boolean;
begin
  Result := Wind_BorderIcons;
end;

procedure GR_Window_Set_StayOnTop(val: Boolean);
begin
end;

function GR_Window_Get_StayOnTop: Boolean;
begin
  Result := False;
end;

procedure GR_Window_Set_Sizeable(val: Boolean);
begin
  Wind_SaveSize;
  Wind_Sizeable := val;
  Wind_AdaptSize(False);
end;

function GR_Window_Get_Sizeable: Boolean;
begin
  Result := Wind_Sizeable;
end;

procedure GR_Window_Set_Caption(str: string);
begin
  SDL_WM_SetCaption(PChar(str), nil);
end;

function GR_Window_Get_Caption: string;
var
  title, icon: PChar;
begin
  title := nil;
  icon := nil;
  SDL_WM_GetCaption(title, icon);
  Result := string(title);
end;

procedure GR_Window_Set_Cursor(curs: Integer);
begin
  if curs = -1 then
    SDL_ShowCursor(SDL_DISABLE)
  else
    SDL_ShowCursor(SDL_ENABLE);
end;

function GR_Window_Get_Cursor: Integer;
begin
  Result := SDL_ShowCursor(SDL_QUERY);
end;

procedure GR_Window_Set_Color(col: TColor);
begin
  g_WindowColour := col;
end;

function GR_Window_Get_Color: TColor;
begin
  Result := g_WindowColour;
end;

procedure GR_Window_Center;
begin
  GR_Window_Set_Position(
    (g_Resolution_Width - g_Screen^.clip_rect.w) div 2,
    (g_Resolution_Height - g_Screen^.clip_rect.h) div 2);
end;

procedure GR_Window_Default;
var
  w, h: Integer;
begin
  w := Wind_RegionWidth;
  h := Wind_RegionHeight;
  if Wind_RegionScale > 0.0 then
  begin
    w := Round(Wind_RegionWidth * Wind_RegionScale);
    h := Round(Wind_RegionHeight * Wind_RegionScale);
  end;
  GR_Window_Set_Rectangle(
    (g_Resolution_Width - w) div 2,
    (g_Resolution_Height - h) div 2,
    w, h);
end;

procedure GR_Window_Set_Rectangle(x, y, w, h: Integer);
begin
  Wind_SaveSize;
  Wind_X := x;
  Wind_Y := y;
  Wind_Width := w;
  Wind_Height := h;
  if Wind_RegionScale > 0.0 then
  begin
    Wind_Width := Max(Wind_Width, Integer(Round(Wind_RegionWidth * Wind_RegionScale)));
    Wind_Height := Max(Wind_Height, Integer(Round(Wind_RegionHeight * Wind_RegionScale)));
  end;
  Wind_AdaptSize(False);
end;

procedure GR_Window_Set_Position(x, y: Integer);
begin
  Wind_SaveSize;
  Wind_X := x;
  Wind_Y := y;
  Wind_AdaptSize(False);
end;

procedure GR_Window_Set_Size(w, h: Integer);
begin
  Wind_SaveSize;
  Wind_Width := w;
  Wind_Height := h;
  if Wind_RegionScale > 0.0 then
  begin
    Wind_Width := Max(Wind_Width, Integer(Round(Wind_RegionWidth * Wind_RegionScale)));
    Wind_Height := Max(Wind_Height, Integer(Round(Wind_RegionHeight * Wind_RegionScale)));
  end;
  Wind_AdaptSize(False);
end;

function GR_Window_Get_X: Integer;
begin
  Result := g_Screen^.clip_rect.x;
end;

function GR_Window_Get_Y: Integer;
begin
  Result := g_Screen^.clip_rect.y;
end;

function GR_Window_Get_Width: Integer;
begin
  Result := g_Screen^.w;
end;

function GR_Window_Get_Height: Integer;
begin
  Result := g_Screen^.h;
end;

procedure GR_Window_Set_Region_Size(w, h: Integer; adaptwindow: Boolean);
var
  nw, nh: Integer;
begin
  if w > 0 then
    Wind_RegionWidth := w;
  if h > 0 then
    Wind_RegionHeight := h;
  if Wind_RegionScale > 0.0 then
  begin
    nw := Round(Wind_RegionWidth * Wind_RegionScale);
    nh := Round(Wind_RegionHeight * Wind_RegionScale);
    if adaptwindow then
      GR_Window_Set_Size(nw, nh)
    else if (nw > Wind_Width) or (nh > Wind_Height) then
      GR_Window_Set_Size(Max(nw, Wind_Width), Max(nh, Wind_Height));
  end;
end;

function GR_Window_Get_Region_Width: Integer;
begin
  Result := Wind_RegionWidth;
end;

function GR_Window_Get_Region_Height: Integer;
begin
  Result := Wind_RegionHeight;
end;

procedure GR_Window_Set_Region_Scale(scale: Real; adaptwindow: Boolean);
var
  nw, nh: Integer;
begin
  Wind_RegionScale := scale;
  if Wind_RegionScale > 0.0 then
  begin
    nw := Round(Wind_RegionWidth * Wind_RegionScale);
    nh := Round(Wind_RegionHeight * Wind_RegionScale);
    if adaptwindow then
      GR_Window_Set_Size(nw, nh)
    else if (nw > Wind_Width) or (nh > Wind_Height) then
      GR_Window_Set_Size(Max(nw, Wind_Width), Max(nh, Wind_Height));
  end;
end;

function GR_Window_Get_Region_Scale: Real;
begin
  Result := Wind_RegionScale;
end;

procedure GR_Window_Region_Convert(x, y: Integer; var rx, ry: Integer);
var
  xx, yy, ox, oy: Integer;
  sc: Real;
begin
  xx := x - g_Screen^.clip_rect.x;
  yy := y - g_Screen^.clip_rect.y;
  if Wind_RegionScale = 0.0 then
  begin
    rx := Round((xx * Wind_RegionWidth) / g_Screen^.w);
    ry := Round((yy * Wind_RegionHeight) / g_Screen^.h);
  end
  else
  begin
    sc := Wind_RegionScale;
    if sc < 0.0 then
      sc := Min(g_Screen^.w / Wind_RegionWidth, g_Screen^.h / Wind_RegionHeight);
    if sc = 0.0 then
    begin
      rx := 0;
      ry := 0;
    end
    else
    begin
      ox := (g_Screen^.w - Round(Wind_RegionWidth * sc)) div 2;
      oy := (g_Screen^.h - Round(Wind_RegionHeight * sc)) div 2;
      rx := Round((xx - ox) / sc);
      ry := Round((yy - oy) / sc);
    end;
  end;
end;

procedure GR_Window_View_Define(ind: Integer; portx, porty, portw, porth, worldx, worldy, worldw, worldh, worldangle: Real);
begin
  if (ind < 0) or (ind >= 32) then
    Exit;
  if not _views[ind].def then
    Inc(_views_count);
  _views[ind].def := True;
  _views[ind].portx := portx;
  _views[ind].porty := porty;
  _views[ind].portw := portw;
  _views[ind].porth := porth;
  _views[ind].worldx := worldx;
  _views[ind].worldy := worldy;
  _views[ind].worldw := worldw;
  _views[ind].worldh := worldh;
  _views[ind].worldangle := worldangle;
end;

procedure GR_Window_View_Undefine(ind: Integer);
begin
  if (ind < 0) or (ind >= 32) then
    Exit;
  if _views[ind].def then
    Dec(_views_count);
  _views[ind].def := False;
end;

procedure GR_View_Undefine_All;
var
  i: Integer;
begin
  for i := 0 to 31 do
    _views[i].def := False;
  _views_count := 0;
end;

procedure GR_Window_View_Convert(ind, x, y: Integer; var vx, vy: Integer);
var
  xx, yy, rad: Real;
begin
  GR_Window_Region_Convert(x, y, vx, vy);
  if (ind < 0) or (ind >= 32) then
    Exit;
  if not _views[ind].def then
    Exit;
  if (_views[ind].portw = 0.0) or (_views[ind].porth = 0.0) then
    Exit;

  xx := (vx - _views[ind].portx) * _views[ind].worldw / _views[ind].portw;
  yy := (vy - _views[ind].porty) * _views[ind].worldh / _views[ind].porth;
  if Abs(_views[ind].worldangle) >= 0.01 then
  begin
    xx := xx - _views[ind].worldw / 2.0;
    yy := yy - _views[ind].worldh / 2.0;
    rad := -_views[ind].worldangle * Pi / 180.0;
    vx := Round(_views[ind].worldx + _views[ind].worldw / 2.0 + Cos(rad) * xx + Sin(rad) * yy);
    vy := Round(_views[ind].worldy + _views[ind].worldh / 2.0 - Sin(rad) * xx + Cos(rad) * yy);
  end
  else
  begin
    vx := Round(xx + _views[ind].worldx);
    vy := Round(yy + _views[ind].worldy);
  end;
end;

function GR_Window_Mouse_Get_X: Integer;
begin
  Result := g_InputManager.Mouse.MousePos.X;
end;

function GR_Window_Mouse_Get_Y: Integer;
begin
  Result := g_InputManager.Mouse.MousePos.Y;
end;

procedure GR_Window_Mouse_Set(x, y: Integer);
begin
  SDL_WarpMouse(UInt16(x + g_Screen^.clip_rect.x), UInt16(y + g_Screen^.clip_rect.y));
end;

procedure GR_Window_Region_Mouse_Set(x, y: Integer);
var
  sc: Real;
  mx, my: Integer;
begin
  sc := Wind_RegionScale;
  if sc = 0.0 then
  begin
    mx := Round((x * Wind_RegionWidth) / g_Screen^.w) + g_Screen^.clip_rect.x;
    my := Round((y * Wind_RegionHeight) / g_Screen^.h) + g_Screen^.clip_rect.y;
    SDL_WarpMouse(UInt16(mx), UInt16(my));
    Exit;
  end;
  if sc < 0.0 then
    sc := Min(g_Screen^.clip_rect.w / Wind_RegionWidth, g_Screen^.clip_rect.h / Wind_RegionHeight);
  mx := Round(x * sc) + (g_Screen^.w div 2) - (Round(Wind_RegionWidth * sc) div 2) + g_Screen^.clip_rect.x;
  my := Round(y * sc) + (g_Screen^.h div 2) - (Round(Wind_RegionHeight * sc) div 2) + g_Screen^.clip_rect.y;
  SDL_WarpMouse(UInt16(mx), UInt16(my));
end;

procedure GR_Window_Views_Convert(x, y: Integer; var vx, vy: Integer);
var
  i: Integer;
begin
  if _views_count <> 0 then
  begin
    for i := 31 downto 0 do
    begin
      if _views[i].def then
      begin
        GR_Window_View_Convert(i, x, y, vx, vy);
        if (vx >= _views[i].worldx) and (vx < _views[i].worldx + _views[i].worldw) and
           (vy >= _views[i].worldy) and (vy < _views[i].worldy + _views[i].worldh) then
          Break;
      end;
    end;
  end
  else
    GR_Window_Region_Convert(x, y, vx, vy);
end;

function GR_Window_View_Mouse_Get_X(ind: Integer): Integer;
var
  mx, my, vx, vy: Integer;
begin
  mx := g_InputManager.Mouse.MousePos.X;
  my := g_InputManager.Mouse.MousePos.Y;
  GR_Window_View_Convert(ind, mx, my, vx, vy);
  Result := vx;
end;

function GR_Window_View_Mouse_Get_Y(ind: Integer): Integer;
var
  mx, my, vx, vy: Integer;
begin
  mx := g_InputManager.Mouse.MousePos.X;
  my := g_InputManager.Mouse.MousePos.Y;
  GR_Window_View_Convert(ind, mx, my, vx, vy);
  Result := vy;
end;

procedure GR_Window_View_Mouse_Set(ind, x, y: Integer);
var
  xx, yy, rx, ry, rad: Real;
begin
  if (ind < 0) or (ind >= 32) then
    Exit;
  if not _views[ind].def then
    Exit;
  if (_views[ind].worldw = 0.0) or (_views[ind].worldh = 0.0) then
    Exit;

  xx := (x - _views[ind].worldx) * _views[ind].portw / _views[ind].worldw;
  yy := (y - _views[ind].worldy) * _views[ind].porth / _views[ind].worldh;
  if Abs(_views[ind].worldangle) >= 0.01 then
  begin
    xx := xx - _views[ind].portw / 2.0;
    yy := yy - _views[ind].porth / 2.0;
    rad := _views[ind].worldangle * Pi / 180.0;
    rx := _views[ind].portx + _views[ind].portw / 2.0 + Cos(rad) * xx + Sin(rad) * yy;
    ry := _views[ind].porty + _views[ind].porth / 2.0 - Sin(rad) * xx + Cos(rad) * yy;
  end
  else
  begin
    rx := xx + _views[ind].portx;
    ry := yy + _views[ind].porty;
  end;
  GR_Window_Region_Mouse_Set(Round(rx), Round(ry));
end;

function GR_Window_Views_Mouse_Get_X: Integer;
var
  mx, my, vx, vy: Integer;
begin
  mx := g_InputManager.Mouse.MousePos.X;
  my := g_InputManager.Mouse.MousePos.Y;
  GR_Window_Views_Convert(mx, my, vx, vy);
  Result := vx;
end;

function GR_Window_Views_Mouse_Get_Y: Integer;
var
  mx, my, vx, vy: Integer;
begin
  mx := g_InputManager.Mouse.MousePos.X;
  my := g_InputManager.Mouse.MousePos.Y;
  GR_Window_Views_Convert(mx, my, vx, vy);
  Result := vy;
end;

procedure GR_Window_Views_Mouse_Set(x, y: Integer);
var
  i: Integer;
begin
  if _views_count <> 0 then
  begin
    for i := 0 to 31 do
    begin
      if _views[i].def then
      begin
        GR_Window_View_Mouse_Set(i, x, y);
        Exit;
      end;
    end;
  end
  else
    GR_Window_Region_Mouse_Set(x, y);
end;

initialization
  GR_View_Undefine_All;

end.
