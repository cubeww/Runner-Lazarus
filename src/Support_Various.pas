unit Support_Various;

{$mode delphi}

interface

uses
  SysUtils, Classes, Graphics;

procedure Timing_Init;
function Timing_Time: Int64;
procedure Timing_Sleep(t: Int64);
function String_Replace_Hash(str: string): string;
function StringToFont(str: string): TFont;

implementation

uses
  Windows, Run_Main;

var
  Timing_Start: Int64 = 0;

procedure Timing_Init;
var
  freq: Int64;
begin
  if QueryPerformanceFrequency(freq) then
    QueryPerformanceCounter(Timing_Start)
  else
    Timing_Start := Int64(1000) * Int64(GetTickCount);
end;

function Timing_Time: Int64;
var
  freq, cur: Int64;
begin
  if QueryPerformanceFrequency(freq) then
  begin
    QueryPerformanceCounter(cur);
    Result := Trunc(((cur - Timing_Start) / freq) * 1000000.0);
  end
  else
    Result := Int64(1000) * Int64(GetTickCount) - Timing_Start;
end;

procedure Timing_Sleep(t: Int64);
var
  startTime, endTime, curTime: Int64;
begin
  if t > 0 then
  begin
    startTime := Timing_Time;
    endTime := startTime + t;
    if t >= 2000 then
      Sleep(DWORD((t - 1000) div 1000));
    if Timing_Time < endTime then
    begin
      repeat
        Run_ProcessMessages;
        curTime := Timing_Time;
      until (curTime < startTime) or (curTime >= endTime);
    end;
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
