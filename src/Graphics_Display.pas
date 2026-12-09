unit Graphics_Display;

{$mode delphi}

interface

function GR_Display_Get_Width: Integer;
function GR_Display_Get_Height: Integer;
function GR_Display_Get_Frequency: Integer;
function GR_Display_Get_ColorDepth: Integer;
function GR_Display_Test_All(w, h, freq, coldepth: Integer): Boolean;
function GR_Display_Set_All(w, h, freq, coldepth: Integer): Boolean;
function GR_Display_Set_Size(w, h: Integer): Boolean;
function GR_Display_Set_Frequency(freq: Integer): Boolean;
function GR_Display_Set_ColorDepth(coldepth: Integer): Boolean;
procedure GR_Display_Reset;
function GR_Display_Mouse_Get_X: Integer;
function GR_Display_Mouse_Get_Y: Integer;
procedure GR_Display_Mouse_Set(x, y: Integer);

implementation

uses
  Classes, Types, sdl, Run_Global, Graphics_SDL;

function GR_Display_Get_Width: Integer;
begin
  Result := g_Resolution_Width;
end;

function GR_Display_Get_Height: Integer;
begin
  Result := g_Resolution_Height;
end;

function GR_Display_Get_Frequency: Integer;
begin
  Result := 0;
end;

function GR_Display_Get_ColorDepth: Integer;
begin
  Result := g_VideoInfo^.vfmt^.BitsPerPixel;
end;

function GR_Display_Test_All(w, h, freq, coldepth: Integer): Boolean;
begin
  Result := True;
end;

function GR_Display_Set_All(w, h, freq, coldepth: Integer): Boolean;
begin
  Result := Graphics_Set_Screen_SDL(w, h, coldepth, False);
end;

function GR_Display_Set_Size(w, h: Integer): Boolean;
begin
  Result := GR_Display_Set_All(w, h, 0, 0);
end;

function GR_Display_Set_Frequency(freq: Integer): Boolean;
begin
  Result := GR_Display_Set_All(0, 0, freq, 0);
end;

function GR_Display_Set_ColorDepth(coldepth: Integer): Boolean;
begin
  Result := GR_Display_Set_All(0, 0, 0, coldepth);
end;

procedure GR_Display_Reset;
begin
end;

function GR_Display_Mouse_Get_X: Integer;
begin
  Result := g_InputManager.Mouse.MousePos.X;
end;

function GR_Display_Mouse_Get_Y: Integer;
begin
  Result := g_InputManager.Mouse.MousePos.Y;
end;

procedure GR_Display_Mouse_Set(x, y: Integer);
begin
  g_InputManager.Mouse.MousePos := Point(x - g_Screen^.clip_rect.x, y - g_Screen^.clip_rect.y);
end;

finalization
  GR_Display_Reset;

end.
