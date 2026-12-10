unit Function_Sound;

{$mode delphi}

interface

procedure InitSoundFunctions;

implementation

uses
  SysUtils, MMSystem,
  Code_Main, Code_Function, Code_Error, Instance_Class,
  Sound_Class, Sound_Main, Sound_DirectSound, Support_CD;

function GetSoundChecked(ind: Integer): CSound;
begin
  Result := Sound_Data(ind);
  if Result = nil then
    Error_Show_Action('Sound does not exist.', False);
end;

function F_SoundPlay(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    snd.Play(0);
end;

function F_SoundLoop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    snd.Play(-1);
end;

function F_SoundStop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    snd.Stop;
end;

function F_SoundStopAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  DS_StopAll;
end;

function F_SoundIsPlaying(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    Result.val := Ord(snd.IsPlaying)
  else
    Result.val := 0.0;
end;

function F_SoundVolume(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    snd.SetVolume(args[1].val, 0);
end;

function F_SoundFade(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    snd.SetVolume(args[1].val, Round(args[2].val));
end;

function F_SoundPan(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    snd.SetPan(args[1].val);
end;

function F_SoundBackgroundTempo(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  DS_SetBackgroundTempo(args[0].val);
end;

function F_SoundGlobalVolume(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  DS_SetGlobalVolume(args[0].val);
end;

function F_SoundSetSearchDirectory(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  DS_SetSearchDirectory(args[0].str);
end;

function F_SoundEffectSet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
  begin
    snd.s_effects := Round(args[1].val);
    DS_SetEffects(snd.GetSoundId, snd.s_effects);
  end;
end;

function F_SoundEffectChorus(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    DS_SetEffectChorus(snd.GetSoundId, args[1].val, args[2].val, args[3].val, args[4].val,
      Round(args[5].val), args[6].val, Round(args[7].val));
end;

function F_SoundEffectCompressor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    DS_SetEffectCompressor(snd.GetSoundId, args[1].val, args[2].val, args[3].val,
      args[4].val, args[5].val, args[6].val);
end;

function F_SoundEffectEcho(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    DS_SetEffectEcho(snd.GetSoundId, args[1].val, args[2].val, args[3].val,
      args[4].val, Round(args[5].val));
end;

function F_SoundEffectFlanger(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    DS_SetEffectFlanger(snd.GetSoundId, args[1].val, args[2].val, args[3].val, args[4].val,
      Round(args[5].val), args[6].val, Round(args[7].val));
end;

function F_SoundEffectGargle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    DS_SetEffectGargle(snd.GetSoundId, Round(args[1].val), Round(args[2].val));
end;

function F_SoundEffectEqualizer(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    DS_SetEffectEqualizer(snd.GetSoundId, args[1].val, args[2].val, args[3].val);
end;

function F_SoundEffectReverb(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    DS_SetEffectReverb(snd.GetSoundId, args[1].val, args[2].val, args[3].val, args[4].val);
end;

function F_Sound3DSetSoundPosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    DS_3D_SetPosition(snd.GetSoundId, args[1].val, args[2].val, args[3].val);
end;

function F_Sound3DSetSoundVelocity(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    DS_3D_SetVelocity(snd.GetSoundId, args[1].val, args[2].val, args[3].val);
end;

function F_Sound3DSetSoundDistance(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    DS_3D_SetDistance(snd.GetSoundId, args[1].val, args[2].val);
end;

function F_Sound3DSetSoundCone(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  snd := GetSoundChecked(Round(args[0].val));
  if snd <> nil then
    DS_3D_SetCone(snd.GetSoundId, args[1].val, args[2].val, args[3].val,
      Round(args[4].val), Round(args[5].val), args[6].val);
end;

function F_CDInit(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  CD_Init;
end;

function F_CDPresent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(CD_Present);
end;

function F_CDNumber(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := CD_NumberOfTracks;
end;

function F_CDPlaying(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(CD_Playing);
end;

function F_CDPaused(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(CD_Paused);
end;

function F_CDTrack(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := CD_Track;
end;

function F_CDLength(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := CD_Length;
end;

function F_CDTrackLength(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := CD_TrackLength(Round(args[0].val));
end;

function F_CDPosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := CD_Position;
end;

function F_CDTrackPosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := CD_TrackPosition;
end;

function F_CDPlay(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  CD_Play(Round(args[0].val), Round(args[1].val));
end;

function F_CDStop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  CD_Stop;
end;

function F_CDPause(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  CD_Pause;
end;

function F_CDResume(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  CD_Resume;
end;

function F_CDSetPosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  CD_SetPosition(Round(args[0].val));
end;

function F_CDSetTrackPosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  CD_SetTrackPosition(Round(args[0].val));
end;

function F_CDOpenDoor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  CD_OpenDoor;
end;

function F_CDCloseDoor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  CD_CloseDoor;
end;

function F_MCICommand(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  wcmd: WideString;
  wret: array[0..255] of WideChar;
begin
  FillChar(wret, SizeOf(wret), 0);
  wcmd := UTF8Decode(args[0].str);
  mciSendStringW(PWideChar(wcmd), @wret[0], 255, 0);
  Result.kind := VALUE_STRING;
  Result.str := UTF8Encode(WideString(PWideChar(@wret[0])));
end;

procedure InitSoundFunctions;
begin
  Function_Add('sound_play', F_SoundPlay, 1, False);
  Function_Add('sound_loop', F_SoundLoop, 1, False);
  Function_Add('sound_stop', F_SoundStop, 1, False);
  Function_Add('sound_stop_all', F_SoundStopAll, 0, False);
  Function_Add('sound_isplaying', F_SoundIsPlaying, 1, False);
  Function_Add('sound_volume', F_SoundVolume, 2, False);
  Function_Add('sound_fade', F_SoundFade, 3, False);
  Function_Add('sound_pan', F_SoundPan, 2, False);
  Function_Add('sound_background_tempo', F_SoundBackgroundTempo, 1, False);
  Function_Add('sound_global_volume', F_SoundGlobalVolume, 1, False);
  Function_Add('sound_set_search_directory', F_SoundSetSearchDirectory, 1, False);
  Function_Add('sound_effect_set', F_SoundEffectSet, 2, True);
  Function_Add('sound_effect_chorus', F_SoundEffectChorus, 8, True);
  Function_Add('sound_effect_compressor', F_SoundEffectCompressor, 7, True);
  Function_Add('sound_effect_echo', F_SoundEffectEcho, 6, True);
  Function_Add('sound_effect_flanger', F_SoundEffectFlanger, 8, True);
  Function_Add('sound_effect_gargle', F_SoundEffectGargle, 3, True);
  Function_Add('sound_effect_equalizer', F_SoundEffectEqualizer, 4, True);
  Function_Add('sound_effect_reverb', F_SoundEffectReverb, 5, True);
  Function_Add('sound_3d_set_sound_position', F_Sound3DSetSoundPosition, 4, True);
  Function_Add('sound_3d_set_sound_velocity', F_Sound3DSetSoundVelocity, 4, True);
  Function_Add('sound_3d_set_sound_distance', F_Sound3DSetSoundDistance, 3, True);
  Function_Add('sound_3d_set_sound_cone', F_Sound3DSetSoundCone, 7, True);
  Function_Add('cd_init', F_CDInit, 0, True);
  Function_Add('cd_present', F_CDPresent, 0, True);
  Function_Add('cd_number', F_CDNumber, 0, True);
  Function_Add('cd_playing', F_CDPlaying, 0, True);
  Function_Add('cd_paused', F_CDPaused, 0, True);
  Function_Add('cd_track', F_CDTrack, 0, True);
  Function_Add('cd_length', F_CDLength, 0, True);
  Function_Add('cd_track_length', F_CDTrackLength, 1, True);
  Function_Add('cd_position', F_CDPosition, 0, True);
  Function_Add('cd_track_position', F_CDTrackPosition, 0, True);
  Function_Add('cd_play', F_CDPlay, 2, True);
  Function_Add('cd_stop', F_CDStop, 0, True);
  Function_Add('cd_pause', F_CDPause, 0, True);
  Function_Add('cd_resume', F_CDResume, 0, True);
  Function_Add('cd_set_position', F_CDSetPosition, 1, True);
  Function_Add('cd_set_track_position', F_CDSetTrackPosition, 1, True);
  Function_Add('cd_open_door', F_CDOpenDoor, 0, True);
  Function_Add('cd_close_door', F_CDCloseDoor, 0, True);
  Function_Add('MCI_command', F_MCICommand, 1, True);
end;

initialization
  InitSoundFunctions;

end.
