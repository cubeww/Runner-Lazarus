unit Support_CD;

{$mode delphi}

interface

uses
  SysUtils
  {$IFDEF WINDOWS}, MMSystem{$ENDIF};

procedure CD_Init;
function CD_Present: Boolean;
function CD_NumberOfTracks: Integer;
function CD_Playing: Boolean;
function CD_Paused: Boolean;
function CD_Track: Integer;
function CD_Length: Integer;
function CD_TrackLength(track: Integer): Integer;
function CD_Position: Integer;
function CD_TrackPosition: Integer;
procedure CD_Play(first, last: Integer);
procedure CD_Stop;
procedure CD_Pause;
procedure CD_Resume;
procedure CD_SetPosition(pos: Integer);
procedure CD_SetTrackPosition(pos: Integer);
procedure CD_OpenDoor;
procedure CD_CloseDoor;

implementation

function SendMCIString(str: PChar): string;
{$IFDEF WINDOWS}
var
  buf: array[0..255] of Char;
{$ENDIF}
begin
  Result := '';
  {$IFDEF WINDOWS}
  FillChar(buf, SizeOf(buf), 0);
  if mciSendString(str, buf, SizeOf(buf) - 1, 0) = 0 then
    Result := Trim(string(buf));
  {$ENDIF}
end;

function MyStrToInt(str: string): Integer;
var
  s: string;
  i: Integer;
begin
  Result := 0;
  s := '';
  for i := 1 to Length(str) do
    if (str[i] >= '0') and (str[i] <= '9') then
      s := s + str[i];
  if s <> '' then
    Result := StrToInt(s);
end;

procedure CD_Init;
begin
  SendMCIString('open cdaudio');
  SendMCIString('set cdaudio time format tmsf');
end;

function CD_Present: Boolean;
begin
  SendMCIString('open cdaudio');
  Result := SendMCIString('status cdaudio media present') = 'true';
end;

function CD_NumberOfTracks: Integer;
begin
  SendMCIString('open cdaudio');
  if CD_Present then
    Result := MyStrToInt(SendMCIString('status cdaudio number of tracks'))
  else
    Result := 0;
end;

function CD_Playing: Boolean;
begin
  SendMCIString('open cdaudio');
  if CD_Present then
    Result := SendMCIString('status cdaudio mode') = 'playing'
  else
    Result := False;
end;

function CD_Paused: Boolean;
begin
  SendMCIString('open cdaudio');
  if CD_Present then
    Result := (SendMCIString('status cdaudio mode') = 'paused') or
              (SendMCIString('status cdaudio mode') = 'stopped')
  else
    Result := False;
end;

function CD_Track: Integer;
var
  s: string;
begin
  SendMCIString('open cdaudio');
  SendMCIString('set cdaudio time format tmsf');
  if CD_Present then
  begin
    s := SendMCIString('status cdaudio position');
    Result := MyStrToInt(Copy(s, 1, 2));
  end
  else
    Result := 0;
end;

function CD_Length: Integer;
begin
  SendMCIString('open cdaudio');
  SendMCIString('set cdaudio time format milliseconds');
  if CD_Present then
    Result := MyStrToInt(SendMCIString('status cdaudio length'))
  else
    Result := 0;
  SendMCIString('set cdaudio time format tmsf');
end;

function CD_TrackLength(track: Integer): Integer;
begin
  SendMCIString('open cdaudio');
  if (track > 0) and (track <= CD_NumberOfTracks) then
  begin
    SendMCIString('set cdaudio time format milliseconds');
    if CD_Present then
      Result := MyStrToInt(SendMCIString(PChar('status cdaudio length track ' + IntToStr(track))))
    else
      Result := 0;
    SendMCIString('set cdaudio time format tmsf');
  end
  else
    Result := 0;
end;

function CD_Position: Integer;
begin
  SendMCIString('open cdaudio');
  SendMCIString('set cdaudio time format milliseconds');
  if CD_Present then
    Result := MyStrToInt(SendMCIString('status cdaudio position'))
  else
    Result := 0;
  SendMCIString('set cdaudio time format tmsf');
end;

function CD_TrackPosition: Integer;
var
  s: string;
  m, sec: Integer;
begin
  SendMCIString('open cdaudio');
  SendMCIString('set cdaudio time format tmsf');
  if CD_Present then
  begin
    s := SendMCIString('status cdaudio position');
    m := MyStrToInt(Copy(s, 4, 2));
    sec := MyStrToInt(Copy(s, 7, 2));
    Result := 60000 * m + 1000 * sec;
  end
  else
    Result := 0;
end;

procedure CD_Play(first, last: Integer);
begin
  if CD_Present then
  begin
    SendMCIString('set cdaudio time format tmsf');
    if last >= first then
    begin
      if first < 1 then
        first := 1;
      if last < CD_NumberOfTracks then
        SendMCIString(PChar('play cdaudio from ' + IntToStr(first) + ' to ' + IntToStr(last + 1)))
      else
        SendMCIString(PChar('play cdaudio from ' + IntToStr(first)));
    end;
  end;
end;

procedure CD_Stop;
begin
  if CD_Present then
    SendMCIString('stop cdaudio');
end;

procedure CD_Pause;
begin
  if CD_Present then
    SendMCIString('pause cdaudio');
end;

procedure CD_Resume;
begin
  if CD_Present then
    SendMCIString('resume cdaudio');
end;

procedure CD_SetPosition(pos: Integer);
begin
  if CD_Present then
  begin
    SendMCIString('set cdaudio time format milliseconds');
    if CD_Playing then
      SendMCIString(PChar('play cdaudio from ' + IntToStr(pos)))
    else
      SendMCIString(PChar('seek cdaudio to ' + IntToStr(pos)));
    SendMCIString('set cdaudio time format tmsf');
  end;
end;

procedure CD_SetTrackPosition(pos: Integer);
var
  s: string;
begin
  if CD_Present and (CD_Track > 0) then
  begin
    s := IntToStr(CD_Track) + ':' + IntToStr(pos div 60000) + ':' + IntToStr((pos mod 60000) div 1000);
    SendMCIString('set cdaudio time format tmsf');
    if CD_Playing then
      SendMCIString(PChar('play cdaudio from ' + s))
    else
      SendMCIString(PChar('seek cdaudio to ' + s));
    SendMCIString('set cdaudio time format tmsf');
  end;
end;

procedure CD_OpenDoor;
begin
  SendMCIString('open cdaudio');
  SendMCIString('set cdaudio door open');
end;

procedure CD_CloseDoor;
begin
  SendMCIString('open cdaudio');
  SendMCIString('set cdaudio door closed');
end;

end.
