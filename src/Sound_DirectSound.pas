unit Sound_DirectSound;

{$mode delphi}

interface

uses
  Windows, Classes;

procedure DS_SetWindow(hWnd: HWND);
function DS_Init(hWnd: HWND; needInit: Integer = 1): Boolean;
procedure DS_Close;
procedure DS_SetSearchDirectory(const dir: string);
function DS_CreateFromFile(const fname: string; kind: Integer): Integer;
function DS_CreateFromMemory(ms: TMemoryStream; kind: Integer): Integer;
procedure DS_Free(id: Integer);
procedure DS_FreeAll;

procedure DS_SetGlobalVolume(vol: Real);
procedure DS_SetBackgroundTempo(tempo: Real);
procedure DS_Play(id: Integer; loop: Boolean);
procedure DS_Stop(id: Integer);
function DS_IsPlaying(id: Integer): Boolean;
procedure DS_StopAll;

procedure DS_SetVolume(id: Integer; vol: Real; fadeMs: Integer = 0);
procedure DS_SetPan(id: Integer; pan: Real);
procedure DS_SetEffects(id: Integer; fxMask: Integer);
procedure DS_SetEffectChorus(id: Integer; wetdry, depth, feedback, freq: Real; wave: Integer; delay: Real; phase: Integer);
procedure DS_SetEffectCompressor(id: Integer; gain, attack, release, threshold, ratio, predelay: Real);
procedure DS_SetEffectEcho(id: Integer; wetdry, feedback, ldelay, rdelay: Real; pandelay: Integer);
procedure DS_SetEffectFlanger(id: Integer; wetdry, depth, feedback, freq: Real; wave: Integer; delay: Real; phase: Integer);
procedure DS_SetEffectGargle(id: Integer; rate, wave: Integer);
procedure DS_SetEffectEqualizer(id: Integer; center, bandwidth, gain: Real);
procedure DS_SetEffectReverb(id: Integer; gain, mix, time, ratio: Real);

procedure DS_3D_SetPosition(id: Integer; x, y, z: Real);
procedure DS_3D_SetVelocity(id: Integer; vx, vy, vz: Real);
procedure DS_3D_SetDistance(id: Integer; mindist, maxdist: Real);
procedure DS_3D_SetCone(id: Integer; x, y, z: Real; anglein, angleout: Integer; voloutside: Real);

implementation

uses
  SysUtils, ActiveX, MMSystem, ExtCtrls, Dialogs,
  DirectSound, Graphics_Window;

type
  RDSItem = record
    used: Boolean;
    kind: Integer;
    seg: IDirectMusicSegment8;
    audioPath: IDirectMusicAudioPath8;
    fname: string;
  end;

  TMCILoopHelper = class
  public
    procedure OnTimer(Sender: TObject);
  end;

const
  MCI_ALIAS = 'gm81_mplayer';

var
  Perf: IDirectMusicPerformance8 = nil;
  Loader: IDirectMusicLoader8 = nil;
  Items: array of RDSItem;
  ItemCount: Integer = 0;
  SoundHWnd: HWND = 0;
  SoundDisabled: Boolean = False;
  ComInited: Boolean = False;

  MCIOpen: Boolean = False;
  MCICurrentFile: string = '';
  MCILooping: Boolean = False;
  MCITimer: TTimer = nil;
  MCILoopHelper: TMCILoopHelper = nil;

function MCISend(const cmd: string; out retStr: string): MCIERROR;
var
  wcmd: WideString;
  buf: array[0..255] of WideChar;
begin
  FillChar(buf, SizeOf(buf), 0);
  wcmd := UTF8Decode(cmd);
  Result := mciSendStringW(PWideChar(wcmd), @buf[0], 255, 0);
  retStr := UTF8Encode(WideString(PWideChar(@buf[0])));
end;

function MCIGetMode: string;
var
  s: string;
begin
  if not MCIOpen then
  begin
    Result := '';
    Exit;
  end;
  if MCISend('status ' + MCI_ALIAS + ' mode', s) = 0 then
    Result := LowerCase(Trim(s))
  else
    Result := '';
end;

procedure MCIStopAndClose;
var
  dummy: string;
begin
  if MCITimer <> nil then
    MCITimer.Enabled := False;
  MCILooping := False;
  if MCIOpen then
  begin
    MCISend('stop ' + MCI_ALIAS, dummy);
    MCISend('close ' + MCI_ALIAS, dummy);
    MCIOpen := False;
    MCICurrentFile := '';
  end;
end;

procedure TMCILoopHelper.OnTimer(Sender: TObject);
var
  dummy: string;
begin
  if MCIOpen and MCILooping then
  begin
    if MCIGetMode <> 'playing' then
      MCISend('play ' + MCI_ALIAS + ' from 0', dummy);
  end
  else if MCITimer <> nil then
    MCITimer.Enabled := False;
end;

procedure EnsureInitialized;
begin
  if SoundDisabled then Exit;
  if Perf = nil then
  begin
    if SoundHWnd = 0 then
      SoundHWnd := HWND(GR_Window_Get_Handle);
    DS_Init(SoundHWnd, 1);
  end;
end;

function AllocSlot(kind: Integer): Integer;
var
  i: Integer;
  pathType: DWORD;
begin
  i := 0;
  while (i < ItemCount) and Items[i].used do
    Inc(i);
  if i = ItemCount then
  begin
    SetLength(Items, ItemCount + 1);
    Items[i].used := False;
    Items[i].seg := nil;
    Items[i].audioPath := nil;
    Items[i].fname := '';
    Inc(ItemCount);
  end;

  if Perf = nil then
    kind := 3;

  Items[i].used := True;
  Items[i].kind := kind;
  Items[i].seg := nil;
  Items[i].audioPath := nil;
  Items[i].fname := '';

  if not SoundDisabled then
  begin
    if (kind = 0) or (kind = 1) then
    begin
      pathType := DMUS_APATH_DYNAMIC_STEREO;
      if (Perf = nil) or Failed(Perf.CreateStandardAudioPath(pathType, 64, True, Items[i].audioPath)) then
        kind := 3;
    end
    else if kind = 2 then
    begin
      pathType := DMUS_APATH_DYNAMIC_3D;
      if (Perf = nil) or Failed(Perf.CreateStandardAudioPath(pathType, 64, True, Items[i].audioPath)) then
        kind := 3;
    end;
    if kind = 3 then
      Items[i].kind := 3;
  end;
  Result := i;
end;

procedure DS_SetWindow(hWnd: HWND);
begin
  SoundHWnd := hWnd;
end;

function DS_Init(hWnd: HWND; needInit: Integer): Boolean;
var
  hr: HResult;
begin
  Result := False;
  if hWnd <> 0 then
    SoundHWnd := hWnd;
  if SoundDisabled or (needInit <= 0) then Exit;

  if not ComInited then
  begin
    CoInitialize(nil);
    ComInited := True;
  end;

  if Perf <> nil then
    DS_Close;

  if MCILoopHelper = nil then
    MCILoopHelper := TMCILoopHelper.Create;
  if MCITimer = nil then
  begin
    MCITimer := TTimer.Create(nil);
    MCITimer.Enabled := False;
    MCITimer.Interval := 250;
    MCITimer.OnTimer := MCILoopHelper.OnTimer;
  end;

  Perf := nil;
  hr := CoCreateInstance(CLSID_DirectMusicPerformance, nil, CLSCTX_INPROC_SERVER or CLSCTX_LOCAL_SERVER,
    IID_IDirectMusicPerformance8, Perf);
  if Failed(hr) or (Perf = nil) then
  begin
    SoundDisabled := True;
    Perf := nil;
    Exit;
  end;

  Loader := nil;
  hr := CoCreateInstance(CLSID_DirectMusicLoader, nil, CLSCTX_INPROC_SERVER or CLSCTX_LOCAL_SERVER,
    IID_IDirectMusicLoader8, Loader);
  if Failed(hr) or (Loader = nil) then
  begin
    SoundDisabled := True;
    Perf := nil;
    Loader := nil;
    Exit;
  end;

  hr := Perf.InitAudio(nil, nil, SoundHWnd, DMUS_APATH_DYNAMIC_STEREO, 64, DMUS_AUDIOF_ALL, nil);
  if Failed(hr) then
  begin
    SoundDisabled := True;
    Perf := nil;
    Loader := nil;
    Exit;
  end;

  Sleep(50);
  DS_SetGlobalVolume(1.0);
  Result := True;
end;

procedure DS_Close;
begin
  MCIStopAndClose;
  if Perf <> nil then
  begin
    DS_FreeAll;
    Perf.CloseDown;
  end;
  Loader := nil;
  Perf := nil;
  FreeAndNil(MCITimer);
  FreeAndNil(MCILoopHelper);
end;

procedure DS_SetSearchDirectory(const dir: string);
var
  wdir: WideString;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if Loader <> nil then
  begin
    wdir := UTF8Decode(dir);
    Loader.SetSearchDirectory(GUID_DirectMusicAllTypes, PWideChar(wdir), False);
  end;
end;

function DS_CreateFromFile(const fname: string; kind: Integer): Integer;
var
  wname: WideString;
  id: Integer;
begin
  Result := -1;
  if SoundDisabled then Exit;
  EnsureInitialized;
  if not FileExists(fname) then Exit;

  id := AllocSlot(kind);
  if Items[id].kind <> 3 then
  begin
    if Loader <> nil then
    begin
      wname := UTF8Decode(fname);
      if Succeeded(Loader.LoadObjectFromFile(CLSID_DirectMusicSegment, IID_IDirectMusicSegment8, PWideChar(wname), Items[id].seg)) and
         (Items[id].seg <> nil) then
      begin
        Items[id].seg.SetParam(GUID_StandardMIDIFile, $FFFFFFFF, 0, 0, nil);
        Items[id].seg.Download(Perf);
      end
      else
      begin
        Items[id].seg := nil;
        Items[id].audioPath := nil;
        Items[id].kind := 3;
      end;
    end
    else
      Items[id].kind := 3;
  end;
  if Items[id].kind = 3 then
    Items[id].fname := fname;
  Result := id;
end;

function DS_CreateFromMemory(ms: TMemoryStream; kind: Integer): Integer;
var
  desc: TDMusObjectDesc;
  id: Integer;
begin
  Result := -1;
  if SoundDisabled or (ms = nil) or (ms.Size <= 0) then Exit;
  EnsureInitialized;
  if (Loader = nil) or (Perf = nil) then Exit;

  id := AllocSlot(kind);
  if Items[id].kind <> 3 then
  begin
    FillChar(desc, SizeOf(desc), 0);
    desc.dwSize := SizeOf(desc);
    desc.guidClass := CLSID_DirectMusicSegment;
    desc.dwValidData := DMUS_OBJ_CLASS or DMUS_OBJ_MEMORY;
    desc.llMemLength := ms.Size;
    desc.pbMemData := PByte(ms.Memory);
    if Succeeded(Loader.GetObject(@desc, IID_IDirectMusicSegment8, Items[id].seg)) and
       (Items[id].seg <> nil) then
    begin
      Items[id].seg.SetParam(GUID_StandardMIDIFile, $FFFFFFFF, 0, 0, nil);
      Items[id].seg.Download(Perf);
    end
    else
    begin
      Items[id].seg := nil;
      Items[id].audioPath := nil;
      Items[id].kind := 3;
    end;
  end;
  if Items[id].kind = 3 then
  begin
    DS_Free(id);
    Exit;
  end;
  Result := id;
end;

procedure DS_Free(id: Integer);
begin
  if SoundDisabled then Exit;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) then Exit;
  DS_Stop(id);
  if Items[id].seg <> nil then
  begin
    if Perf <> nil then
      Items[id].seg.Unload(Perf);
    if Loader <> nil then
    begin
      Loader.ReleaseObjectByUnknown(Items[id].seg);
      Loader.CollectGarbage;
    end;
  end;
  Items[id].seg := nil;
  Items[id].audioPath := nil;
  Items[id].fname := '';
  Items[id].used := False;
end;

procedure DS_FreeAll;
var
  i: Integer;
begin
  for i := 0 to ItemCount - 1 do
    DS_Free(i);
  SetLength(Items, 0);
  ItemCount := 0;
end;

procedure DS_SetGlobalVolume(vol: Real);
var
  v: LongInt;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if Perf = nil then Exit;
  v := Round(11000.0 * vol - 10000.0);
  if v > 1000 then v := 1000;
  if v < -10000 then v := -10000;
  Perf.SetGlobalParam(GUID_PerfMasterVolume, @v, SizeOf(v));
end;

procedure DS_SetBackgroundTempo(tempo: Real);
var
  f: Single;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if Perf = nil then Exit;
  f := tempo;
  if f < 0.01 then f := 0.01;
  if f > 100.0 then f := 100.0;
  Perf.SetGlobalParam(GUID_PerfMasterTempo, @f, SizeOf(f));
end;

procedure DS_Play(id: Integer; loop: Boolean);
var
  dummy, shortName: string;
  wsrc: WideString;
  wbuf: array[0..MAX_PATH] of WideChar;
  flags: DWORD;
begin
  if SoundDisabled then Exit;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) then Exit;

  if Items[id].kind = 3 then
  begin
    if not FileExists(Items[id].fname) then Exit;
    MCIStopAndClose;
    FillChar(wbuf, SizeOf(wbuf), 0);
    wsrc := UTF8Decode(Items[id].fname);
    if GetShortPathNameW(PWideChar(wsrc), @wbuf[0], MAX_PATH) > 0 then
      shortName := UTF8Encode(WideString(PWideChar(@wbuf[0])))
    else
      shortName := Items[id].fname;
    if MCISend('open "' + shortName + '" alias ' + MCI_ALIAS, dummy) = 0 then
    begin
      MCIOpen := True;
      MCICurrentFile := Items[id].fname;
      MCILooping := loop;
      MCISend('set ' + MCI_ALIAS + ' time format milliseconds', dummy);
      MCISend('play ' + MCI_ALIAS + ' from 0', dummy);
      if loop and (MCITimer <> nil) then
        MCITimer.Enabled := True;
    end;
    Exit;
  end;

  if (Perf = nil) or (Items[id].seg = nil) then Exit;
  if loop then
    Items[id].seg.SetRepeats(DMUS_SEG_REPEAT_INFINITE)
  else
    Items[id].seg.SetRepeats(0);

  if Items[id].kind = 1 then
    flags := DMUS_SEGF_DEFAULT
  else
    flags := DMUS_SEGF_SECONDARY;

  Perf.PlaySegmentEx(Items[id].seg, nil, nil, flags, 0, nil, nil, Items[id].audioPath);
end;

procedure DS_Stop(id: Integer);
begin
  if SoundDisabled then Exit;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) then Exit;
  if Items[id].kind = 3 then
  begin
    if MCIOpen and (MCICurrentFile = Items[id].fname) then
      MCIStopAndClose;
  end
  else if (Perf <> nil) and (Items[id].seg <> nil) then
    Perf.StopEx(Items[id].seg, 0, 0);
end;

function DS_IsPlaying(id: Integer): Boolean;
begin
  Result := False;
  if SoundDisabled then Exit;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) then Exit;
  if Items[id].kind = 3 then
  begin
    if MCIOpen and (MCICurrentFile = Items[id].fname) then
      Result := MCIGetMode = 'playing';
  end
  else if (Perf <> nil) and (Items[id].seg <> nil) then
    Result := Perf.IsPlaying(Items[id].seg, nil) = S_OK;
end;

procedure DS_StopAll;
var
  i: Integer;
begin
  for i := 0 to ItemCount - 1 do
    DS_Stop(i);
end;

procedure DS_SetVolume(id: Integer; vol: Real; fadeMs: Integer);
var
  v: LongInt;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) or (Items[id].kind = 3) then Exit;
  if Items[id].audioPath = nil then Exit;
  if vol < 0.0 then vol := 0.0;
  if vol > 1.0 then vol := 1.0;
  if fadeMs < 0 then fadeMs := 0;
  v := Round(vol * 9600.0) - 9600;
  Items[id].audioPath.SetVolume(v, DWORD(fadeMs));
end;

procedure DS_SetPan(id: Integer; pan: Real);
var
  buf8: IDirectSoundBuffer8;
  p: LongInt;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) or (Items[id].kind = 3) then Exit;
  if Items[id].audioPath = nil then Exit;
  buf8 := nil;
  if Succeeded(Items[id].audioPath.GetObjectInPath(DMUS_PCHANNEL_ALL, DMUS_PATH_BUFFER, 0,
     GUID_NULL, 0, IID_IDirectSoundBuffer8, buf8)) and (buf8 <> nil) then
  begin
    p := Round(pan * 10000.0);
    if p < -10000 then p := -10000;
    if p > 10000 then p := 10000;
    buf8.SetPan(p);
  end;
end;

procedure DS_SetEffects(id: Integer; fxMask: Integer);
var
  buf8: IDirectSoundBuffer8;
  descs: array[0..15] of TDSEffectDesc;
  cnt, i: Integer;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) or (Items[id].kind = 3) then Exit;
  if Items[id].audioPath = nil then Exit;
  buf8 := nil;
  if Succeeded(Items[id].audioPath.GetObjectInPath(DMUS_PCHANNEL_ALL, DMUS_PATH_BUFFER, 0,
     GUID_NULL, 0, IID_IDirectSoundBuffer8, buf8)) and (buf8 <> nil) then
  begin
    if fxMask = 0 then
    begin
      buf8.SetFX(0, nil, nil);
      Exit;
    end;
    for i := 0 to 15 do
    begin
      FillChar(descs[i], SizeOf(TDSEffectDesc), 0);
      descs[i].dwSize := SizeOf(TDSEffectDesc);
    end;
    cnt := 0;
    if (fxMask and 1) <> 0 then begin descs[cnt].guidDSFXClass := GUID_DSFX_STANDARD_CHORUS; Inc(cnt); end;
    if (fxMask and 2) <> 0 then begin descs[cnt].guidDSFXClass := GUID_DSFX_STANDARD_ECHO; Inc(cnt); end;
    if (fxMask and 4) <> 0 then begin descs[cnt].guidDSFXClass := GUID_DSFX_STANDARD_FLANGER; Inc(cnt); end;
    if (fxMask and 8) <> 0 then begin descs[cnt].guidDSFXClass := GUID_DSFX_STANDARD_GARGLE; Inc(cnt); end;
    if (fxMask and 16) <> 0 then begin descs[cnt].guidDSFXClass := GUID_DSFX_WAVES_REVERB; Inc(cnt); end;
    if (fxMask and 32) <> 0 then begin descs[cnt].guidDSFXClass := GUID_DSFX_STANDARD_COMPRESSOR; Inc(cnt); end;
    if (fxMask and 64) <> 0 then begin descs[cnt].guidDSFXClass := GUID_DSFX_STANDARD_PARAMEQ; Inc(cnt); end;
    if (fxMask and 128) <> 0 then begin descs[cnt].guidDSFXClass := GUID_DSFX_STANDARD_DISTORTION; Inc(cnt); end;
    if (fxMask and 256) <> 0 then begin descs[cnt].guidDSFXClass := GUID_DSFX_STANDARD_I3DL2REVERB; Inc(cnt); end;
    if cnt > 0 then
      buf8.SetFX(DWORD(cnt), @descs[0], nil);
  end;
end;

procedure DS_SetEffectChorus(id: Integer; wetdry, depth, feedback, freq: Real; wave: Integer; delay: Real; phase: Integer);
var
  fx: IDirectSoundFXChorus;
  p: TDSFXChorus;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) or (Items[id].kind = 3) or (Items[id].audioPath = nil) then Exit;
  fx := nil;
  if Succeeded(Items[id].audioPath.GetObjectInPath(DMUS_PCHANNEL_ALL, DMUS_PATH_BUFFER_DMO, 0,
     GUID_All_Objects, 0, IID_IDirectSoundFXChorus, fx)) and (fx <> nil) then
  begin
    p.fWetDryMix := wetdry;
    p.fDepth := depth;
    p.fFeedback := feedback;
    p.fFrequency := freq;
    p.lWaveform := wave;
    p.fDelay := delay;
    p.lPhase := phase;
    fx.SetAllParameters(p);
  end;
end;

procedure DS_SetEffectCompressor(id: Integer; gain, attack, release, threshold, ratio, predelay: Real);
var
  fx: IDirectSoundFXCompressor;
  p: TDSFXCompressor;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) or (Items[id].kind = 3) or (Items[id].audioPath = nil) then Exit;
  fx := nil;
  if Succeeded(Items[id].audioPath.GetObjectInPath(DMUS_PCHANNEL_ALL, DMUS_PATH_BUFFER_DMO, 0,
     GUID_All_Objects, 0, IID_IDirectSoundFXCompressor, fx)) and (fx <> nil) then
  begin
    p.fGain := gain;
    p.fAttack := attack;
    p.fRelease := release;
    p.fThreshold := threshold;
    p.fRatio := ratio;
    p.fPredelay := predelay;
    fx.SetAllParameters(p);
  end;
end;

procedure DS_SetEffectEcho(id: Integer; wetdry, feedback, ldelay, rdelay: Real; pandelay: Integer);
var
  fx: IDirectSoundFXEcho;
  p: TDSFXEcho;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) or (Items[id].kind = 3) or (Items[id].audioPath = nil) then Exit;
  fx := nil;
  if Succeeded(Items[id].audioPath.GetObjectInPath(DMUS_PCHANNEL_ALL, DMUS_PATH_BUFFER_DMO, 0,
     GUID_All_Objects, 0, IID_IDirectSoundFXEcho, fx)) and (fx <> nil) then
  begin
    p.fWetDryMix := wetdry;
    p.fFeedback := feedback;
    p.fLeftDelay := ldelay;
    p.fRightDelay := rdelay;
    p.lPanDelay := pandelay;
    fx.SetAllParameters(p);
  end;
end;

procedure DS_SetEffectFlanger(id: Integer; wetdry, depth, feedback, freq: Real; wave: Integer; delay: Real; phase: Integer);
var
  fx: IDirectSoundFXFlanger;
  p: TDSFXFlanger;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) or (Items[id].kind = 3) or (Items[id].audioPath = nil) then Exit;
  fx := nil;
  if Succeeded(Items[id].audioPath.GetObjectInPath(DMUS_PCHANNEL_ALL, DMUS_PATH_BUFFER_DMO, 0,
     GUID_All_Objects, 0, IID_IDirectSoundFXFlanger, fx)) and (fx <> nil) then
  begin
    p.fWetDryMix := wetdry;
    p.fDepth := depth;
    p.fFeedback := feedback;
    p.fFrequency := freq;
    p.lWaveform := wave;
    p.fDelay := delay;
    p.lPhase := phase;
    fx.SetAllParameters(p);
  end;
end;

procedure DS_SetEffectGargle(id: Integer; rate, wave: Integer);
var
  fx: IDirectSoundFXGargle;
  p: TDSFXGargle;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) or (Items[id].kind = 3) or (Items[id].audioPath = nil) then Exit;
  fx := nil;
  if Succeeded(Items[id].audioPath.GetObjectInPath(DMUS_PCHANNEL_ALL, DMUS_PATH_BUFFER_DMO, 0,
     GUID_All_Objects, 0, IID_IDirectSoundFXGargle, fx)) and (fx <> nil) then
  begin
    p.dwRateHz := DWORD(rate);
    p.dwWaveShape := DWORD(wave);
    fx.SetAllParameters(p);
  end;
end;

procedure DS_SetEffectEqualizer(id: Integer; center, bandwidth, gain: Real);
var
  fx: IDirectSoundFXParamEq;
  p: TDSFXParamEq;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) or (Items[id].kind = 3) or (Items[id].audioPath = nil) then Exit;
  fx := nil;
  if Succeeded(Items[id].audioPath.GetObjectInPath(DMUS_PCHANNEL_ALL, DMUS_PATH_BUFFER_DMO, 0,
     GUID_All_Objects, 0, IID_IDirectSoundFXParamEq, fx)) and (fx <> nil) then
  begin
    p.fCenter := center;
    p.fBandwidth := bandwidth;
    p.fGain := gain;
    fx.SetAllParameters(p);
  end;
end;

procedure DS_SetEffectReverb(id: Integer; gain, mix, time, ratio: Real);
var
  fx: IDirectSoundFXWavesReverb;
  p: TDSFXWavesReverb;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) or (Items[id].kind = 3) or (Items[id].audioPath = nil) then Exit;
  fx := nil;
  if Succeeded(Items[id].audioPath.GetObjectInPath(DMUS_PCHANNEL_ALL, DMUS_PATH_BUFFER_DMO, 0,
     GUID_All_Objects, 0, IID_IDirectSoundFXWavesReverb, fx)) and (fx <> nil) then
  begin
    p.fInGain := gain;
    p.fReverbMix := mix;
    p.fReverbTime := time;
    p.fHighFreqRTRatio := ratio;
    fx.SetAllParameters(p);
  end;
end;

procedure DS_3D_SetPosition(id: Integer; x, y, z: Real);
var
  buf3d: IDirectSound3DBuffer;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) or (Items[id].kind <> 2) or (Items[id].audioPath = nil) then Exit;
  buf3d := nil;
  if Succeeded(Items[id].audioPath.GetObjectInPath(DMUS_PCHANNEL_ALL, DMUS_PATH_BUFFER, 0,
     GUID_NULL, 0, IID_IDirectSound3DBuffer, buf3d)) and (buf3d <> nil) then
    buf3d.SetPosition(x, y, z, DS3D_IMMEDIATE);
end;

procedure DS_3D_SetVelocity(id: Integer; vx, vy, vz: Real);
var
  buf3d: IDirectSound3DBuffer;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) or (Items[id].kind <> 2) or (Items[id].audioPath = nil) then Exit;
  buf3d := nil;
  if Succeeded(Items[id].audioPath.GetObjectInPath(DMUS_PCHANNEL_ALL, DMUS_PATH_BUFFER, 0,
     GUID_NULL, 0, IID_IDirectSound3DBuffer, buf3d)) and (buf3d <> nil) then
    buf3d.SetVelocity(vx, vy, vz, DS3D_IMMEDIATE);
end;

procedure DS_3D_SetDistance(id: Integer; mindist, maxdist: Real);
var
  buf3d: IDirectSound3DBuffer;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) or (Items[id].kind <> 2) or (Items[id].audioPath = nil) then Exit;
  buf3d := nil;
  if Succeeded(Items[id].audioPath.GetObjectInPath(DMUS_PCHANNEL_ALL, DMUS_PATH_BUFFER, 0,
     GUID_NULL, 0, IID_IDirectSound3DBuffer, buf3d)) and (buf3d <> nil) then
  begin
    if mindist < 0.0 then mindist := 0.0;
    buf3d.SetMinDistance(mindist, DS3D_IMMEDIATE);
    buf3d.SetMaxDistance(maxdist, DS3D_IMMEDIATE);
  end;
end;

procedure DS_3D_SetCone(id: Integer; x, y, z: Real; anglein, angleout: Integer; voloutside: Real);
var
  buf3d: IDirectSound3DBuffer;
  vol: LongInt;
begin
  if SoundDisabled then Exit;
  EnsureInitialized;
  if (id < 0) or (id >= ItemCount) or (not Items[id].used) or (Items[id].kind <> 2) or (Items[id].audioPath = nil) then Exit;
  buf3d := nil;
  if Succeeded(Items[id].audioPath.GetObjectInPath(DMUS_PCHANNEL_ALL, DMUS_PATH_BUFFER, 0,
     GUID_NULL, 0, IID_IDirectSound3DBuffer, buf3d)) and (buf3d <> nil) then
  begin
    buf3d.SetConeOrientation(x, y, z, DS3D_IMMEDIATE);
    buf3d.SetConeAngles(DWORD(anglein), DWORD(angleout), DS3D_IMMEDIATE);
    vol := Round(voloutside * 10000.0 - 10000.0);
    if vol < -10000 then vol := -10000;
    if vol > 0 then vol := 0;
    buf3d.SetConeOutsideVolume(vol, DS3D_IMMEDIATE);
  end;
end;

finalization
  DS_Close;
  if ComInited then
  begin
    CoUninitialize;
    ComInited := False;
  end;

end.
