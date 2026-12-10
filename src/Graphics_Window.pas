unit Graphics_Window;

{$mode delphi}

interface

uses
  Graphics, Forms;

procedure GR_Window_Init(f: TForm);
function GR_Window_Get_Form: TForm;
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
procedure GR_Window_Get_Region_Rectangle(var rx, ry, rw, rh: Integer);
procedure GR_Window_Region_Convert(x, y: Integer; var rx, ry: Integer);
procedure GR_Window_View_Define(ind: Integer; portx, porty, portw, porth, worldx, worldy, worldw, worldh, worldangle: Real);
procedure GR_Window_View_Undefine(ind: Integer);
procedure GR_View_Undefine_All;
procedure GR_Window_View_Convert(ind, x, y: Integer; var vx, vy: Integer);
procedure GR_Window_View_Convert_Back(ind: Integer; vx, vy: Real; var x, y: Integer);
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
  Windows, SysUtils, Classes, Types, Math, Controls,
  Graphics_Display, Graphics_Direct3D;

type
  RView = record
    def: Boolean;
    worldx, worldy, worldw, worldh: Real;
    portx, porty, portw, porth: Real;
    worldangle: Real;
  end;

  TWindowCallback = class
  public
    procedure FormPaint(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormConstrainedResize(Sender: TObject; var MinWidth, MinHeight, MaxWidth, MaxHeight: TConstraintSize);
  end;

var
  Wind_Callback: TWindowCallback = nil;
  Wind_Form: TForm = nil;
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
  Wind_BorderExtraW: Integer = 0;
  Wind_BorderExtraH: Integer = 0;
  _views_count: Integer = 0;
  _views: array[0..31] of RView;

procedure Wind_SaveSize;
var
  orig: TPoint;
begin
  if (Wind_Form = nil) or Wind_FullScreen or Wind_BusyChanging then
    Exit;
  orig := Wind_Form.ClientOrigin;
  Wind_X := orig.X;
  Wind_Y := orig.Y;
  Wind_Width := Wind_Form.ClientWidth;
  Wind_Height := Wind_Form.ClientHeight;
  Wind_BorderExtraW := Wind_Form.Width - Wind_Form.ClientWidth;
  Wind_BorderExtraH := Wind_Form.Height - Wind_Form.ClientHeight;
end;

procedure Wind_AdaptSize;
var
  orig: TPoint;
  newLeft, newTop, newW, newH: Integer;
begin
  if Wind_Form = nil then
    Exit;
  Wind_BusyChanging := True;
  try
    if Wind_FullScreen then
    begin
      Wind_Form.BorderStyle := bsNone;
      Wind_Form.SetBounds(0, 0, GR_Display_Get_Width, GR_Display_Get_Height);
    end
    else
    begin
      if Wind_Border then
      begin
        if Wind_Sizeable then
          Wind_Form.BorderStyle := bsSizeable
        else
          Wind_Form.BorderStyle := bsSingle;
      end
      else
        Wind_Form.BorderStyle := bsNone;

      if Wind_BorderIcons then
      begin
        if Wind_Sizeable then
          Wind_Form.BorderIcons := [biSystemMenu, biMinimize, biMaximize]
        else
          Wind_Form.BorderIcons := [biSystemMenu, biMinimize];
      end
      else
        Wind_Form.BorderIcons := [];

      orig := Wind_Form.ClientOrigin;
      newLeft := Wind_X + (Wind_Form.Left - orig.X);
      newTop := Wind_Y + (Wind_Form.Top - orig.Y);
      newW := Wind_Width + (Wind_Form.Width - Wind_Form.ClientWidth);
      newH := Wind_Height + (Wind_Form.Height - Wind_Form.ClientHeight);
      Wind_Form.SetBounds(newLeft, newTop, newW, newH);
      Wind_BorderExtraW := Wind_Form.Width - Wind_Form.ClientWidth;
      Wind_BorderExtraH := Wind_Form.Height - Wind_Form.ClientHeight;
    end;
  finally
    Wind_BusyChanging := False;
  end;
end;

{ TWindowCallback }

procedure TWindowCallback.FormPaint(Sender: TObject);
var
  rx, ry, rw, rh: Integer;
  cw, ch: Integer;
  rgn: HRGN;
begin
  if Wind_Form = nil then Exit;
  GR_Window_Get_Region_Rectangle(rx, ry, rw, rh);
  cw := Wind_Form.ClientWidth;
  ch := Wind_Form.ClientHeight;
  rgn := CreateRectRgn(0, 0, cw, ch);
  try
    SelectClipRgn(Wind_Form.Canvas.Handle, rgn);
    Wind_Form.Canvas.Brush.Color := Wind_Form.Color;
    Wind_Form.Canvas.Brush.Style := bsSolid;
    { Fill the 4 letterbox/pillarbox bands around the region rectangle (matches gm81.exe TCallback.FormPaint) }
    if rx > 0 then
      Wind_Form.Canvas.FillRect(Rect(0, 0, rx, ch));
    if rx + rw < cw then
      Wind_Form.Canvas.FillRect(Rect(rx + rw, 0, cw, ch));
    if ry > 0 then
      Wind_Form.Canvas.FillRect(Rect(0, 0, cw, ry));
    if ry + rh < ch then
      Wind_Form.Canvas.FillRect(Rect(0, ry + rh, cw, ch));
    GR_D3D_Refresh;
    SelectClipRgn(Wind_Form.Canvas.Handle, 0);
  finally
    DeleteObject(rgn);
  end;
end;

procedure TWindowCallback.FormResize(Sender: TObject);
begin
  Wind_SaveSize;
  if (Wind_Form <> nil) and Assigned(Wind_Form.OnPaint) then
    Wind_Form.OnPaint(Wind_Form);
end;

procedure TWindowCallback.FormConstrainedResize(Sender: TObject; var MinWidth, MinHeight, MaxWidth, MaxHeight: TConstraintSize);
var
  reqW, reqH: Integer;
begin
  if Wind_BusyChanging or Wind_FullScreen or (Wind_RegionScale <= 0.0) then
    Exit;
  reqW := Wind_BorderExtraW + Round(Wind_RegionWidth * Wind_RegionScale);
  if MinWidth < reqW then
    MinWidth := reqW;
  reqH := Wind_BorderExtraH + Round(Wind_RegionHeight * Wind_RegionScale);
  if MinHeight < reqH then
    MinHeight := reqH;
end;

procedure GR_Window_Init(f: TForm);
begin
  Wind_Form := f;
  if Wind_Callback = nil then
    Wind_Callback := TWindowCallback.Create;
  if Wind_Form <> nil then
  begin
    Wind_Form.OnConstrainedResize := Wind_Callback.FormConstrainedResize;
    Wind_Form.OnPaint := Wind_Callback.FormPaint;
    Wind_Form.OnResize := Wind_Callback.FormResize;
  end;
  Wind_AdaptSize;
end;

function GR_Window_Get_Form: TForm;
begin
  Result := Wind_Form;
end;

function GR_Window_Get_Handle: LongWord;
begin
  if Wind_Form <> nil then
    Result := LongWord(Wind_Form.Handle)
  else
    Result := 0;
end;

procedure GR_Window_Set_Visible(val: Boolean);
begin
  if Wind_Form <> nil then
    Wind_Form.Visible := val;
  Wind_SaveSize;
end;

function GR_Window_Get_Visible: Boolean;
begin
  if Wind_Form <> nil then
    Result := Wind_Form.Visible
  else
    Result := False;
end;

procedure GR_Window_Set_FullScreen(val: Boolean);
begin
  if val <> Wind_FullScreen then
  begin
    Wind_SaveSize;
    Wind_FullScreen := val;
    Wind_AdaptSize;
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
  Wind_AdaptSize;
end;

function GR_Window_Get_ShowBorder: Boolean;
begin
  Result := Wind_Border;
end;

procedure GR_Window_Set_ShowIcons(val: Boolean);
begin
  Wind_SaveSize;
  Wind_BorderIcons := val;
  Wind_AdaptSize;
end;

function GR_Window_Get_ShowIcons: Boolean;
begin
  Result := Wind_BorderIcons;
end;

procedure GR_Window_Set_StayOnTop(val: Boolean);
begin
  if Wind_Form = nil then Exit;
  if val then
    Wind_Form.FormStyle := fsStayOnTop
  else
    Wind_Form.FormStyle := fsNormal;
end;

function GR_Window_Get_StayOnTop: Boolean;
begin
  Result := (Wind_Form <> nil) and (Wind_Form.FormStyle = fsStayOnTop);
end;

procedure GR_Window_Set_Sizeable(val: Boolean);
begin
  Wind_SaveSize;
  Wind_Sizeable := val;
  Wind_AdaptSize;
end;

function GR_Window_Get_Sizeable: Boolean;
begin
  Result := Wind_Sizeable;
end;

procedure GR_Window_Set_Caption(str: string);
begin
  if Wind_Form <> nil then
    Wind_Form.Caption := str;
end;

function GR_Window_Get_Caption: string;
begin
  if Wind_Form <> nil then
    Result := Wind_Form.Caption
  else
    Result := '';
end;

procedure GR_Window_Set_Cursor(curs: Integer);
begin
  if Wind_Form <> nil then
    Wind_Form.Cursor := TCursor(curs);
end;

function GR_Window_Get_Cursor: Integer;
begin
  if Wind_Form <> nil then
    Result := Integer(Wind_Form.Cursor)
  else
    Result := 0;
end;

procedure GR_Window_Set_Color(col: TColor);
begin
  if Wind_Form <> nil then
    Wind_Form.Color := col;
end;

function GR_Window_Get_Color: TColor;
begin
  if Wind_Form <> nil then
    Result := Wind_Form.Color
  else
    Result := clBlack;
end;

procedure GR_Window_Center;
var
  cw, ch: Integer;
begin
  if Wind_Form <> nil then
  begin
    cw := Wind_Form.ClientWidth;
    ch := Wind_Form.ClientHeight;
  end
  else
  begin
    cw := Wind_Width;
    ch := Wind_Height;
  end;
  GR_Window_Set_Position(
    (GR_Display_Get_Width - cw) div 2,
    (GR_Display_Get_Height - ch) div 2);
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
    (GR_Display_Get_Width - w) div 2,
    (GR_Display_Get_Height - h) div 2,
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
  Wind_AdaptSize;
end;

procedure GR_Window_Set_Position(x, y: Integer);
begin
  Wind_SaveSize;
  Wind_X := x;
  Wind_Y := y;
  Wind_AdaptSize;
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
  Wind_AdaptSize;
end;

function GR_Window_Get_X: Integer;
begin
  if Wind_Form <> nil then
    Result := Wind_Form.ClientOrigin.X
  else
    Result := Wind_X;
end;

function GR_Window_Get_Y: Integer;
begin
  if Wind_Form <> nil then
    Result := Wind_Form.ClientOrigin.Y
  else
    Result := Wind_Y;
end;

function GR_Window_Get_Width: Integer;
begin
  if Wind_Form <> nil then
    Result := Wind_Form.ClientWidth
  else
    Result := Wind_Width;
end;

function GR_Window_Get_Height: Integer;
begin
  if Wind_Form <> nil then
    Result := Wind_Form.ClientHeight
  else
    Result := Wind_Height;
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
  if Wind_Form <> nil then
    Wind_Form.Invalidate;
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
  if Wind_Form <> nil then
    Wind_Form.Invalidate;
end;

function GR_Window_Get_Region_Scale: Real;
begin
  Result := Wind_RegionScale;
end;

procedure GR_Window_Get_Region_Rectangle(var rx, ry, rw, rh: Integer);
var
  cw, ch: Integer;
  sc: Real;
begin
  cw := GR_Window_Get_Width;
  ch := GR_Window_Get_Height;
  if Wind_RegionScale = 0.0 then
  begin
    rx := 0;
    ry := 0;
    rw := cw;
    rh := ch;
  end
  else
  begin
    sc := Wind_RegionScale;
    if sc < 0.0 then
    begin
      if (Wind_RegionWidth > 0) and (Wind_RegionHeight > 0) then
        sc := Min(cw / Wind_RegionWidth, ch / Wind_RegionHeight)
      else
        sc := 1.0;
    end;
    rw := Round(Wind_RegionWidth * sc);
    rh := Round(Wind_RegionHeight * sc);
    rx := (cw - rw) div 2;
    ry := (ch - rh) div 2;
  end;
end;

procedure GR_Window_Region_Convert(x, y: Integer; var rx, ry: Integer);
var
  xx, yy, ox, oy, cw, ch: Integer;
  sc: Real;
begin
  xx := x - GR_Window_Get_X;
  yy := y - GR_Window_Get_Y;
  cw := GR_Window_Get_Width;
  ch := GR_Window_Get_Height;
  if cw < 1 then cw := 1;
  if ch < 1 then ch := 1;
  if Wind_RegionScale = 0.0 then
  begin
    rx := Round((xx * Wind_RegionWidth) / cw);
    ry := Round((yy * Wind_RegionHeight) / ch);
  end
  else
  begin
    sc := Wind_RegionScale;
    if sc < 0.0 then
      sc := Min(cw / Wind_RegionWidth, ch / Wind_RegionHeight);
    if sc = 0.0 then
    begin
      rx := 0;
      ry := 0;
    end
    else
    begin
      ox := (cw - Round(Wind_RegionWidth * sc)) div 2;
      oy := (ch - Round(Wind_RegionHeight * sc)) div 2;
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

procedure GR_Window_View_Convert_Back(ind: Integer; vx, vy: Real; var x, y: Integer);
var
  xx, yy, rad, rx, ry: Real;
begin
  x := Round(vx);
  y := Round(vy);
  if (ind < 0) or (ind >= 32) or (not _views[ind].def) then
    Exit;
  if (_views[ind].worldw = 0.0) or (_views[ind].worldh = 0.0) then
    Exit;
  xx := vx - _views[ind].worldx;
  yy := vy - _views[ind].worldy;
  if Abs(_views[ind].worldangle) >= 0.01 then
  begin
    xx := xx - _views[ind].worldw / 2.0;
    yy := yy - _views[ind].worldh / 2.0;
    rad := _views[ind].worldangle * Pi / 180.0;
    rx := _views[ind].worldw / 2.0 + Cos(rad) * xx + Sin(rad) * yy;
    ry := _views[ind].worldh / 2.0 - Sin(rad) * xx + Cos(rad) * yy;
    xx := rx;
    yy := ry;
  end;
  x := Round(_views[ind].portx + xx * _views[ind].portw / _views[ind].worldw);
  y := Round(_views[ind].porty + yy * _views[ind].porth / _views[ind].worldh);
end;

function GR_Window_Mouse_Get_X: Integer;
begin
  Result := GR_Display_Mouse_Get_X - GR_Window_Get_X;
end;

function GR_Window_Mouse_Get_Y: Integer;
begin
  Result := GR_Display_Mouse_Get_Y - GR_Window_Get_Y;
end;

procedure GR_Window_Mouse_Set(x, y: Integer);
begin
  GR_Display_Mouse_Set(x + GR_Window_Get_X, y + GR_Window_Get_Y);
end;

procedure GR_Window_Region_Mouse_Set(x, y: Integer);
var
  sc: Real;
  cw, ch, mx, my: Integer;
begin
  cw := Max(1, GR_Window_Get_Width);
  ch := Max(1, GR_Window_Get_Height);
  sc := Wind_RegionScale;
  if sc = 0.0 then
  begin
    mx := Round((x * cw) / Max(1, Wind_RegionWidth)) + GR_Window_Get_X;
    my := Round((y * ch) / Max(1, Wind_RegionHeight)) + GR_Window_Get_Y;
    GR_Display_Mouse_Set(mx, my);
    Exit;
  end;
  if sc < 0.0 then
    sc := Min(cw / Max(1, Wind_RegionWidth), ch / Max(1, Wind_RegionHeight));
  mx := Round(x * sc) + (cw div 2) - (Round(Wind_RegionWidth * sc) div 2) + GR_Window_Get_X;
  my := Round(y * sc) + (ch div 2) - (Round(Wind_RegionHeight * sc) div 2) + GR_Window_Get_Y;
  GR_Display_Mouse_Set(mx, my);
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
          Exit;
      end;
    end;
  end
  else
    GR_Window_Region_Convert(x, y, vx, vy);
end;

function GR_Window_View_Mouse_Get_X(ind: Integer): Integer;
var
  vx, vy: Integer;
begin
  vx := 0;
  vy := 0;
  GR_Window_View_Convert(ind, GR_Display_Mouse_Get_X, GR_Display_Mouse_Get_Y, vx, vy);
  Result := vx;
end;

function GR_Window_View_Mouse_Get_Y(ind: Integer): Integer;
var
  vx, vy: Integer;
begin
  vx := 0;
  vy := 0;
  GR_Window_View_Convert(ind, GR_Display_Mouse_Get_X, GR_Display_Mouse_Get_Y, vx, vy);
  Result := vy;
end;

procedure GR_Window_View_Mouse_Set(ind, x, y: Integer);
var
  rx, ry: Integer;
begin
  if (ind < 0) or (ind >= 32) or (not _views[ind].def) then
    Exit;
  if (_views[ind].worldw = 0.0) or (_views[ind].worldh = 0.0) then
    Exit;
  GR_Window_View_Convert_Back(ind, x, y, rx, ry);
  GR_Window_Region_Mouse_Set(rx, ry);
end;

function GR_Window_Views_Mouse_Get_X: Integer;
var
  vx, vy: Integer;
begin
  vx := 0;
  vy := 0;
  GR_Window_Views_Convert(GR_Display_Mouse_Get_X, GR_Display_Mouse_Get_Y, vx, vy);
  Result := vx;
end;

function GR_Window_Views_Mouse_Get_Y: Integer;
var
  vx, vy: Integer;
begin
  vx := 0;
  vy := 0;
  GR_Window_Views_Convert(GR_Display_Mouse_Get_X, GR_Display_Mouse_Get_Y, vx, vy);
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

finalization
  FreeAndNil(Wind_Callback);

end.
