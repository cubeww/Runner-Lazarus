unit SDLAudioMixer;

{$mode delphi}

interface

uses
  SysUtils, sdl, sdl_mixer;

{$IFDEF DARWIN}
{$LINKFRAMEWORK YoYoSound}
procedure YYSound_SetConfigDir; cdecl; external;
function YYSound_Init: Integer; cdecl; external;
procedure YYSound_Quit; cdecl; external;
function YYSound_Create(filename: PChar): Integer; cdecl; external;
procedure YYSound_Discard(index: Integer); cdecl; external;
procedure YYSound_Play(index: Integer; loop: LongBool); cdecl; external;
procedure YYSound_Stop(index: Integer); cdecl; external;
procedure YYSound_StopAll; cdecl; external;
function YYSound_IsPlaying(index: Integer): Integer; cdecl; external;
procedure YYSound_setVolume(index: Integer; vol: Integer); cdecl; external;
procedure YYSound_setPanning(index: Integer; pan: Integer); cdecl; external;
procedure YYSound_setGlobalVolume(vol: Integer); cdecl; external;
{$ELSE}
procedure YYSound_SetConfigDir; cdecl;
function YYSound_Init: Integer; cdecl;
procedure YYSound_Quit; cdecl;
function YYSound_Create(filename: PChar): Integer; cdecl;
procedure YYSound_Discard(index: Integer); cdecl;
procedure YYSound_Play(index: Integer; loop: LongBool); cdecl;
procedure YYSound_Stop(index: Integer); cdecl;
procedure YYSound_StopAll; cdecl;
function YYSound_IsPlaying(index: Integer): Integer; cdecl;
procedure YYSound_setVolume(index: Integer; vol: Integer); cdecl;
procedure YYSound_setPanning(index: Integer; pan: Integer); cdecl;
procedure YYSound_setGlobalVolume(vol: Integer); cdecl;
{$ENDIF}

implementation

{$IFNDEF DARWIN}
type
  TYYSoundSlot = record
    used: Boolean;
    isMusic: Boolean;
    chunk: PMix_Chunk;
    music: PMix_Music;
    channel: Integer;
    volume: Integer;
    panning: Integer;
  end;

var
  g_SoundInited: Boolean = False;
  g_GlobalVolume: Integer = 128;
  g_CurrentMusicIdx: Integer = -1;
  g_Slots: array of TYYSoundSlot;

function ClampInt(v, lo, hi: Integer): Integer;
begin
  if v < lo then Result := lo
  else if v > hi then Result := hi
  else Result := v;
end;

procedure ApplySlotVolume(idx: Integer);
var
  effVol: Integer;
  leftVol, rightVol: Byte;
begin
  if (idx < 0) or (idx >= Length(g_Slots)) or (not g_Slots[idx].used) then Exit;
  effVol := ClampInt((g_Slots[idx].volume * g_GlobalVolume) div 128, 0, 128);
  if g_Slots[idx].isMusic then
  begin
    if g_CurrentMusicIdx = idx then
      Mix_VolumeMusic(effVol);
  end
  else if g_Slots[idx].chunk <> nil then
  begin
    Mix_VolumeChunk(g_Slots[idx].chunk, effVol);
    if (g_Slots[idx].channel >= 0) and (Mix_Playing(g_Slots[idx].channel) <> 0) then
    begin
      if g_Slots[idx].panning <= 0 then
      begin
        leftVol := 255;
        rightVol := Byte(ClampInt(255 + (g_Slots[idx].panning * 2), 0, 255));
      end
      else
      begin
        leftVol := Byte(ClampInt(255 - (g_Slots[idx].panning * 2), 0, 255));
        rightVol := 255;
      end;
      Mix_SetPanning(g_Slots[idx].channel, leftVol, rightVol);
    end;
  end;
end;

procedure YYSound_SetConfigDir; cdecl;
begin
  // Used on macOS to locate Timidity/MIDI config inside the app bundle.
end;

function YYSound_Init: Integer; cdecl;
begin
  if g_SoundInited then
  begin
    Result := 1;
    Exit;
  end;
  if SDL_WasInit(SDL_INIT_AUDIO) = 0 then
    SDL_InitSubSystem(SDL_INIT_AUDIO);
  if Mix_OpenAudio(44100, AUDIO_S16SYS, 2, 2048) = 0 then
  begin
    Mix_AllocateChannels(32);
    g_SoundInited := True;
    g_GlobalVolume := 128;
    Result := 1;
  end
  else
    Result := 0;
end;

procedure YYSound_Quit; cdecl;
var
  i: Integer;
begin
  if not g_SoundInited then Exit;
  for i := 0 to High(g_Slots) do
    if g_Slots[i].used then
      YYSound_Discard(i);
  SetLength(g_Slots, 0);
  Mix_CloseAudio;
  g_SoundInited := False;
  g_CurrentMusicIdx := -1;
end;

function YYSound_Create(filename: PChar): Integer; cdecl;
var
  ext: string;
  slot, i: Integer;
  chk: PMix_Chunk;
  mus: PMix_Music;
begin
  Result := -1;
  if not g_SoundInited then
    YYSound_Init;
  if (not g_SoundInited) or (filename = nil) or (filename^ = #0) then Exit;

  slot := -1;
  for i := 0 to High(g_Slots) do
    if not g_Slots[i].used then
    begin
      slot := i;
      Break;
    end;
  if slot < 0 then
  begin
    slot := Length(g_Slots);
    SetLength(g_Slots, slot + 1);
  end;

  ext := LowerCase(ExtractFileExt(string(filename)));
  if (ext = '.mid') or (ext = '.midi') or (ext = '.mp3') or (ext = '.mod') or (ext = '.s3m') or (ext = '.xm') or (ext = '.it') then
  begin
    mus := Mix_LoadMUS(filename);
    if mus = nil then Exit;
    g_Slots[slot].used := True;
    g_Slots[slot].isMusic := True;
    g_Slots[slot].chunk := nil;
    g_Slots[slot].music := mus;
    g_Slots[slot].channel := -1;
    g_Slots[slot].volume := 128;
    g_Slots[slot].panning := 0;
    Result := slot;
  end
  else
  begin
    chk := Mix_LoadWAV(filename);
    if chk <> nil then
    begin
      g_Slots[slot].used := True;
      g_Slots[slot].isMusic := False;
      g_Slots[slot].chunk := chk;
      g_Slots[slot].music := nil;
      g_Slots[slot].channel := -1;
      g_Slots[slot].volume := 128;
      g_Slots[slot].panning := 0;
      Result := slot;
    end
    else
    begin
      mus := Mix_LoadMUS(filename);
      if mus = nil then Exit;
      g_Slots[slot].used := True;
      g_Slots[slot].isMusic := True;
      g_Slots[slot].chunk := nil;
      g_Slots[slot].music := mus;
      g_Slots[slot].channel := -1;
      g_Slots[slot].volume := 128;
      g_Slots[slot].panning := 0;
      Result := slot;
    end;
  end;
end;

procedure YYSound_Discard(index: Integer); cdecl;
begin
  if (index < 0) or (index >= Length(g_Slots)) or (not g_Slots[index].used) then Exit;
  YYSound_Stop(index);
  if g_Slots[index].isMusic then
  begin
    if g_Slots[index].music <> nil then
      Mix_FreeMusic(g_Slots[index].music);
    if g_CurrentMusicIdx = index then
      g_CurrentMusicIdx := -1;
  end
  else if g_Slots[index].chunk <> nil then
  begin
    Mix_FreeChunk(g_Slots[index].chunk);
  end;
  g_Slots[index].chunk := nil;
  g_Slots[index].music := nil;
  g_Slots[index].channel := -1;
  g_Slots[index].used := False;
end;

procedure YYSound_Play(index: Integer; loop: LongBool); cdecl;
var
  loops: Integer;
begin
  if (not g_SoundInited) or (index < 0) or (index >= Length(g_Slots)) or (not g_Slots[index].used) then Exit;
  if loop then loops := -1 else loops := 0;
  if g_Slots[index].isMusic then
  begin
    if g_Slots[index].music <> nil then
    begin
      g_CurrentMusicIdx := index;
      Mix_PlayMusic(g_Slots[index].music, loops);
      ApplySlotVolume(index);
    end;
  end
  else if g_Slots[index].chunk <> nil then
  begin
    g_Slots[index].channel := Mix_PlayChannel(-1, g_Slots[index].chunk, loops);
    ApplySlotVolume(index);
  end;
end;

procedure YYSound_Stop(index: Integer); cdecl;
begin
  if (not g_SoundInited) or (index < 0) or (index >= Length(g_Slots)) or (not g_Slots[index].used) then Exit;
  if g_Slots[index].isMusic then
  begin
    if g_CurrentMusicIdx = index then
    begin
      Mix_HaltMusic;
      g_CurrentMusicIdx := -1;
    end;
  end
  else if g_Slots[index].channel >= 0 then
  begin
    if Mix_GetChunk(g_Slots[index].channel) = g_Slots[index].chunk then
      Mix_HaltChannel(g_Slots[index].channel);
    g_Slots[index].channel := -1;
  end;
end;

procedure YYSound_StopAll; cdecl;
var
  i: Integer;
begin
  if not g_SoundInited then Exit;
  Mix_HaltChannel(-1);
  Mix_HaltMusic;
  g_CurrentMusicIdx := -1;
  for i := 0 to High(g_Slots) do
    g_Slots[i].channel := -1;
end;

function YYSound_IsPlaying(index: Integer): Integer; cdecl;
begin
  Result := 0;
  if (not g_SoundInited) or (index < 0) or (index >= Length(g_Slots)) or (not g_Slots[index].used) then Exit;
  if g_Slots[index].isMusic then
  begin
    if (g_CurrentMusicIdx = index) and (Mix_PlayingMusic <> 0) then
      Result := 1;
  end
  else if g_Slots[index].channel >= 0 then
  begin
    if (Mix_GetChunk(g_Slots[index].channel) = g_Slots[index].chunk) and (Mix_Playing(g_Slots[index].channel) <> 0) then
      Result := 1;
  end;
end;

procedure YYSound_setVolume(index: Integer; vol: Integer); cdecl;
begin
  if (index < 0) or (index >= Length(g_Slots)) or (not g_Slots[index].used) then Exit;
  g_Slots[index].volume := ClampInt(vol, 0, 128);
  ApplySlotVolume(index);
end;

procedure YYSound_setPanning(index: Integer; pan: Integer); cdecl;
begin
  if (index < 0) or (index >= Length(g_Slots)) or (not g_Slots[index].used) then Exit;
  g_Slots[index].panning := ClampInt(pan, -128, 128);
  ApplySlotVolume(index);
end;

procedure YYSound_setGlobalVolume(vol: Integer); cdecl;
var
  i: Integer;
begin
  g_GlobalVolume := ClampInt(vol, 0, 128);
  for i := 0 to High(g_Slots) do
    if g_Slots[i].used then
      ApplySlotVolume(i);
end;
{$ENDIF}

finalization
  SDL_QuitSubSystem(SDL_INIT_AUDIO);

end.
