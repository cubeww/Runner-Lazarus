unit Support_Various;

{$mode delphi}

interface

uses
  SysUtils, Classes, Graphics, sdl;

procedure Timing_Init;
function Timing_Time: Int64;
procedure Timing_Sleep(t: Int64);
function String_Replace_Hash(str: string): string;
function StringToFont(str: string): TFont;

implementation

var
  Timing_Start: Int64;

procedure Timing_Init;
begin
  Timing_Start := Int64(1000) * SDL_GetTicks;
end;

function Timing_Time: Int64;
begin
  Result := Int64(1000) * SDL_GetTicks - Timing_Start;
end;

procedure Timing_Sleep(t: Int64);
var
  startTime, curTime: Int64;
begin
  if t > 0 then
  begin
    startTime := Timing_Time;
    if t >= 2000 then
      SDL_Delay((t - 1000) div 1000);
    repeat
      curTime := Timing_Time;
      if curTime < startTime then
        Break;
    until curTime >= startTime + t;
  end;
end;

function String_Replace_Hash(str: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Length(str) do
  begin
    if str[i] = '#' then
    begin
      if (i > 1) and (str[i - 1] = '\') then
        Result := Copy(Result, 1, Length(Result) - 1) + '#'
      else
        Result := Result + #13;
    end
    else
      Result := Result + str[i];
  end;
end;

function StringToFont(str: string): TFont;
var
  sl: TStringList;
begin
  sl := TStringList.Create;
  sl.CommaText := str;
  Result := TFont.Create;
  Result.Name := sl[0];
  Result.Size := StrToInt(sl[1]);
  Result.Color := StrToInt(sl[2]);
  if sl[3] = '1' then
    Result.Style := Result.Style + [fsBold];
  if sl[4] = '1' then
    Result.Style := Result.Style + [fsItalic];
  if sl[5] = '1' then
    Result.Style := Result.Style + [fsStrikeOut];
  if sl[6] = '1' then
    Result.Style := Result.Style + [fsUnderline];
  sl.Free;
end;

end.
