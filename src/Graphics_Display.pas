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
  Windows, Classes, Types, Forms, Controls;

const
  ENUM_CURRENT_SETTINGS_VAL = DWORD($FFFFFFFF);

function GR_Display_Get_Width: Integer;
begin
  if Screen <> nil then
    Result := Screen.Width
  else
    Result := GetSystemMetrics(SM_CXSCREEN);
end;

function GR_Display_Get_Height: Integer;
begin
  if Screen <> nil then
    Result := Screen.Height
  else
    Result := GetSystemMetrics(SM_CYSCREEN);
end;

function GR_Display_Get_Frequency: Integer;
var
  dm: TDeviceModeW;
begin
  FillChar(dm, SizeOf(dm), 0);
  dm.dmSize := SizeOf(dm);
  EnumDisplaySettingsW(nil, ENUM_CURRENT_SETTINGS_VAL, dm);
  Result := Integer(dm.dmDisplayFrequency);
end;

function GR_Display_Get_ColorDepth: Integer;
var
  dm: TDeviceModeW;
begin
  FillChar(dm, SizeOf(dm), 0);
  dm.dmSize := SizeOf(dm);
  EnumDisplaySettingsW(nil, ENUM_CURRENT_SETTINGS_VAL, dm);
  Result := Integer(dm.dmBitsPerPel);
end;

function GR_Display_Test_All(w, h, freq, coldepth: Integer): Boolean;
var
  dm: TDeviceModeW;
begin
  FillChar(dm, SizeOf(dm), 0);
  dm.dmSize := SizeOf(dm);
  dm.dmFields := 0;
  if w > 0 then
  begin
    dm.dmFields := dm.dmFields or DM_PELSWIDTH;
    dm.dmPelsWidth := DWORD(w);
  end;
  if h > 0 then
  begin
    dm.dmFields := dm.dmFields or DM_PELSHEIGHT;
    dm.dmPelsHeight := DWORD(h);
  end;
  if coldepth > 0 then
  begin
    dm.dmFields := dm.dmFields or DM_BITSPERPEL;
    dm.dmBitsPerPel := DWORD(coldepth);
  end;
  if freq > 0 then
  begin
    dm.dmFields := dm.dmFields or DM_DISPLAYFREQUENCY;
    dm.dmDisplayFrequency := DWORD(freq);
  end;
  Result := ChangeDisplaySettingsW(dm, CDS_TEST) = DISP_CHANGE_SUCCESSFUL;
end;

function GR_Display_Set_All(w, h, freq, coldepth: Integer): Boolean;
var
  dm: TDeviceModeW;
begin
  FillChar(dm, SizeOf(dm), 0);
  dm.dmSize := SizeOf(dm);
  dm.dmFields := 0;
  if w > 0 then
  begin
    dm.dmFields := dm.dmFields or DM_PELSWIDTH;
    dm.dmPelsWidth := DWORD(w);
  end;
  if h > 0 then
  begin
    dm.dmFields := dm.dmFields or DM_PELSHEIGHT;
    dm.dmPelsHeight := DWORD(h);
  end;
  if coldepth > 0 then
  begin
    dm.dmFields := dm.dmFields or DM_BITSPERPEL;
    dm.dmBitsPerPel := DWORD(coldepth);
  end;
  if freq > 0 then
  begin
    dm.dmFields := dm.dmFields or DM_DISPLAYFREQUENCY;
    dm.dmDisplayFrequency := DWORD(freq);
  end;
  Result := ChangeDisplaySettingsW(dm, 0) = DISP_CHANGE_SUCCESSFUL;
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
  ChangeDisplaySettingsW(PDeviceModeW(nil)^, 0);
end;

function GR_Display_Mouse_Get_X: Integer;
var
  pt: TPoint;
begin
  pt.X := 0;
  pt.Y := 0;
  GetCursorPos(pt);
  Result := pt.X;
end;

function GR_Display_Mouse_Get_Y: Integer;
var
  pt: TPoint;
begin
  pt.X := 0;
  pt.Y := 0;
  GetCursorPos(pt);
  Result := pt.Y;
end;

procedure GR_Display_Mouse_Set(x, y: Integer);
begin
  SetCursorPos(x, y);
  if Mouse <> nil then
    Mouse.CursorPos := Point(x, y);
end;

finalization
  GR_Display_Reset;

end.
