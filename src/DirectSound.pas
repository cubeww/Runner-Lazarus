unit DirectSound;

{$mode delphi}
{$packrecords 4}

interface

uses
  Windows, ActiveX, Direct3D8;

const
  { DirectMusic CLSIDs & GUIDs (verified against gm81.exe) }
  CLSID_DirectMusicPerformance: TGUID = '{D2AC2881-B39B-11D1-8704-00600893B1BD}';
  CLSID_DirectMusicSegment:     TGUID = '{D2AC2882-B39B-11D1-8704-00600893B1BD}';
  CLSID_DirectMusicLoader:      TGUID = '{D2AC2892-B39B-11D1-8704-00600893B1BD}';

  GUID_DirectMusicAllTypes:     TGUID = '{D2AC2893-B39B-11D1-8704-00600893B1BD}';
  GUID_StandardMIDIFile:        TGUID = '{06621075-E92E-11D1-A8C5-00C04FA3726E}';
  GUID_PerfMasterTempo:         TGUID = '{D2AC28B0-B39B-11D1-8704-00600893B1BD}';
  GUID_PerfMasterVolume:        TGUID = '{D2AC28B1-B39B-11D1-8704-00600893B1BD}';
  GUID_All_Objects:             TGUID = '{AA114DE5-C262-4169-A1C8-23D698CC73B5}';
  GUID_NULL:                    TGUID = '{00000000-0000-0000-0000-000000000000}';

  IID_IDirectMusicPerformance8: TGUID = '{679C4137-C62E-4147-B2B4-9D569ACB254C}';
  IID_IDirectMusicLoader8:      TGUID = '{19E7C08C-0A44-4E6A-A116-595A7CD5DE8C}';
  IID_IDirectMusicSegment8:     TGUID = '{C6784488-41A3-418F-AA15-B35093BA42D4}';
  IID_IDirectMusicAudioPath8:   TGUID = '{C87631F5-23BE-4986-8836-05832FCC48F9}';

  { DirectSound IIDs & FX GUIDs (verified against gm81.exe) }
  IID_IDirectSoundBuffer8:      TGUID = '{6825A449-7524-4D82-920F-50E36AB3AB1E}';
  IID_IDirectSound3DBuffer:     TGUID = '{279AFA86-4981-11CE-A521-0020AF0BE560}';

  GUID_DSFX_STANDARD_GARGLE:      TGUID = '{DAFD8210-5711-4B91-9FE3-F75B7AE279BF}';
  GUID_DSFX_STANDARD_CHORUS:      TGUID = '{EFE6629C-81F7-4281-BD91-C9D604A95AF6}';
  GUID_DSFX_STANDARD_FLANGER:     TGUID = '{EFCA3D92-DFD8-4672-A603-7420894BAD98}';
  GUID_DSFX_STANDARD_ECHO:        TGUID = '{EF3E932C-D40B-4F51-8CCF-3F98F1B29D5D}';
  GUID_DSFX_STANDARD_DISTORTION:  TGUID = '{EF114C90-CD1D-484E-96E5-09CFAF912A21}';
  GUID_DSFX_STANDARD_COMPRESSOR:  TGUID = '{EF011F79-4000-406D-87AF-BFFB3FC39D57}';
  GUID_DSFX_STANDARD_PARAMEQ:     TGUID = '{120CED89-3BF4-4173-A132-3CB406CF3231}';
  GUID_DSFX_STANDARD_I3DL2REVERB: TGUID = '{EF985E71-D5C7-42D4-BA4D-2D073E2E96F4}';
  GUID_DSFX_WAVES_REVERB:         TGUID = '{87FC0268-9A55-4360-95AA-004A1D9DE26C}';

  IID_IDirectSoundFXChorus:      TGUID = '{880842E3-145F-43E6-A934-A71806E50547}';
  IID_IDirectSoundFXCompressor:  TGUID = '{4BBD1154-62F6-4E2C-A15C-D3B6C417F7A0}';
  IID_IDirectSoundFXEcho:        TGUID = '{8BD28EDF-50DB-4E92-A2BD-445488D1ED42}';
  IID_IDirectSoundFXFlanger:     TGUID = '{903E9878-2C92-4072-9B2C-EA68F5396783}';
  IID_IDirectSoundFXGargle:      TGUID = '{D616F352-D622-11CE-AAC5-0020AF0B99A3}';
  IID_IDirectSoundFXParamEq:     TGUID = '{C03CA9FE-FE90-4204-8078-82334CD177DA}';
  IID_IDirectSoundFXWavesReverb: TGUID = '{46858C3A-0DC6-45E3-B760-D4EEF16CB325}';

  { DirectMusic constants }
  DMUS_APATH_SHARED_STEREOPLUSREVERB = 1;
  DMUS_APATH_DYNAMIC_ENV3D           = 2;
  DMUS_APATH_DYNAMIC_3D              = 6;
  DMUS_APATH_DYNAMIC_MONO            = 7;
  DMUS_APATH_DYNAMIC_STEREO          = 8;

  DMUS_AUDIOF_ALL = $0000003F;

  DMUS_SEG_REPEAT_INFINITE = $FFFFFFFF;
  DMUS_SEGF_DEFAULT        = $00004000;
  DMUS_SEGF_SECONDARY      = $00000080;

  DMUS_PCHANNEL_ALL    = DWORD($FFFFFFFB); { -5 }
  DMUS_PATH_BUFFER     = $00006000;        { 24576 }
  DMUS_PATH_BUFFER_DMO = $00006100;        { 24832 }

  DMUS_OBJ_OBJECT   = 1 shl 0;
  DMUS_OBJ_CLASS    = 1 shl 1;
  DMUS_OBJ_NAME     = 1 shl 2;
  DMUS_OBJ_CATEGORY = 1 shl 3;
  DMUS_OBJ_FILENAME = 1 shl 4;
  DMUS_OBJ_FULLPATH = 1 shl 5;
  DMUS_OBJ_URL      = 1 shl 6;
  DMUS_OBJ_VERSION  = 1 shl 7;
  DMUS_OBJ_DATE     = 1 shl 8;
  DMUS_OBJ_LOADED   = 1 shl 9;
  DMUS_OBJ_MEMORY   = 1 shl 10;
  DMUS_OBJ_STREAM   = 1 shl 11;

  DMUS_MAX_NAME     = 64;
  DMUS_MAX_CATEGORY = 64;
  DMUS_MAX_FILENAME = MAX_PATH;

  DS3D_IMMEDIATE = 0;
  DS3D_DEFERRED  = 1;

type
  TReferenceTime = Int64;
  TMusicTime = LongInt;

  TDMusVersion = packed record
    dwVersionMS: DWORD;
    dwVersionLS: DWORD;
  end;

  { Size must be 848 bytes (verified against gm81.exe sub_511B70 FillChar(0, 848)) }
  TDMusObjectDesc = packed record
    dwSize: DWORD;                                  { 0 }
    dwValidData: DWORD;                             { 4 }
    guidObject: TGUID;                              { 8 }
    guidClass: TGUID;                               { 24 }
    ftDate: TFileTime;                              { 40 }
    vVersion: TDMusVersion;                         { 48 }
    wszName: array[0..DMUS_MAX_NAME - 1] of WideChar;         { 56 .. 183 }
    wszCategory: array[0..DMUS_MAX_CATEGORY - 1] of WideChar; { 184 .. 311 }
    wszFileName: array[0..DMUS_MAX_FILENAME - 1] of WideChar; { 312 .. 831 }
    llMemLength: Int64;                             { 832 }
    pbMemData: PByte;                               { 840 }
    pStream: IStream;                               { 844 }
  end;
  PDMusObjectDesc = ^TDMusObjectDesc;

  { Size must be 32 bytes (verified against gm81.exe sub_5124E8 FillChar(0, 32)) }
  TDSEffectDesc = packed record
    dwSize: DWORD;
    dwFlags: DWORD;
    guidDSFXClass: TGUID;
    dwReserved1: DWORD;
    dwReserved2: DWORD;
  end;
  PDSEffectDesc = ^TDSEffectDesc;

  TDSFXChorus = packed record
    fWetDryMix: Single;
    fDepth: Single;
    fFeedback: Single;
    fFrequency: Single;
    lWaveform: LongInt;
    fDelay: Single;
    lPhase: LongInt;
  end;
  PDSFXChorus = ^TDSFXChorus;

  TDSFXCompressor = packed record
    fGain: Single;
    fAttack: Single;
    fRelease: Single;
    fThreshold: Single;
    fRatio: Single;
    fPredelay: Single;
  end;
  PDSFXCompressor = ^TDSFXCompressor;

  TDSFXEcho = packed record
    fWetDryMix: Single;
    fFeedback: Single;
    fLeftDelay: Single;
    fRightDelay: Single;
    lPanDelay: LongInt;
  end;
  PDSFXEcho = ^TDSFXEcho;

  TDSFXFlanger = packed record
    fWetDryMix: Single;
    fDepth: Single;
    fFeedback: Single;
    fFrequency: Single;
    lWaveform: LongInt;
    fDelay: Single;
    lPhase: LongInt;
  end;
  PDSFXFlanger = ^TDSFXFlanger;

  TDSFXGargle = packed record
    dwRateHz: DWORD;
    dwWaveShape: DWORD;
  end;
  PDSFXGargle = ^TDSFXGargle;

  TDSFXParamEq = packed record
    fCenter: Single;
    fBandwidth: Single;
    fGain: Single;
  end;
  PDSFXParamEq = ^TDSFXParamEq;

  TDSFXWavesReverb = packed record
    fInGain: Single;
    fReverbMix: Single;
    fReverbTime: Single;
    fHighFreqRTRatio: Single;
  end;
  PDSFXWavesReverb = ^TDSFXWavesReverb;

  IDirectSoundBuffer = interface(IUnknown)
    ['{279AFA85-4981-11CE-A521-0020AF0BE560}']
    function GetCaps(pDSBufferCaps: Pointer): HResult; stdcall;
    function GetCurrentPosition(pdwCurrentPlayCursor, pdwCurrentWriteCursor: PDWORD): HResult; stdcall;
    function GetFormat(pwfxFormat: Pointer; dwSizeAllocated: DWORD; pdwSizeWritten: PDWORD): HResult; stdcall;
    function GetVolume(out plVolume: LongInt): HResult; stdcall;
    function GetPan(out plPan: LongInt): HResult; stdcall;
    function GetFrequency(out pdwFrequency: DWORD): HResult; stdcall;
    function GetStatus(out pdwStatus: DWORD): HResult; stdcall;
    function Initialize(pDirectSound: IUnknown; pcDSBufferDesc: Pointer): HResult; stdcall;
    function Lock(dwOffset, dwBytes: DWORD; out ppvAudioPtr1: Pointer; out pdwAudioBytes1: DWORD;
      out ppvAudioPtr2: Pointer; out pdwAudioBytes2: DWORD; dwFlags: DWORD): HResult; stdcall;
    function Play(dwReserved1, dwPriority, dwFlags: DWORD): HResult; stdcall;
    function SetCurrentPosition(dwNewPosition: DWORD): HResult; stdcall;
    function SetFormat(pcfxFormat: Pointer): HResult; stdcall;
    function SetVolume(lVolume: LongInt): HResult; stdcall;
    function SetPan(lPan: LongInt): HResult; stdcall;
    function SetFrequency(dwFrequency: DWORD): HResult; stdcall;
    function Stop: HResult; stdcall;
    function Unlock(pvAudioPtr1: Pointer; dwAudioBytes1: DWORD; pvAudioPtr2: Pointer; dwAudioBytes2: DWORD): HResult; stdcall;
    function Restore: HResult; stdcall;
  end;

  IDirectSoundBuffer8 = interface(IDirectSoundBuffer)
    ['{6825A449-7524-4D82-920F-50E36AB3AB1E}']
    function SetFX(dwEffectsCount: DWORD; pDSFXDesc: PDSEffectDesc; pdwResultCodes: PDWORD): HResult; stdcall;
    function AcquireResources(dwFlags, dwEffectsCount: DWORD; pdwResultCodes: PDWORD): HResult; stdcall;
    function GetObjectInPath(const rguidObject: TGUID; dwIndex: DWORD; const rguidInterface: TGUID; out ppObject): HResult; stdcall;
  end;

  IDirectSound3DBuffer = interface(IUnknown)
    ['{279AFA86-4981-11CE-A521-0020AF0BE560}']
    function GetAllParameters(pDs3dBuffer: Pointer): HResult; stdcall;
    function GetConeAngles(out pdwInsideConeAngle, pdwOutsideConeAngle: DWORD): HResult; stdcall;
    function GetConeOrientation(out pvOrientation: TD3DVector): HResult; stdcall;
    function GetConeOutsideVolume(out plConeOutsideVolume: LongInt): HResult; stdcall;
    function GetMaxDistance(out pflMaxDistance: Single): HResult; stdcall;
    function GetMinDistance(out pflMinDistance: Single): HResult; stdcall;
    function GetMode(out pdwMode: DWORD): HResult; stdcall;
    function GetPosition(out pvPosition: TD3DVector): HResult; stdcall;
    function GetVelocity(out pvVelocity: TD3DVector): HResult; stdcall;
    function SetAllParameters(pcDs3dBuffer: Pointer; dwApply: DWORD): HResult; stdcall;
    function SetConeAngles(dwInsideConeAngle, dwOutsideConeAngle, dwApply: DWORD): HResult; stdcall;
    function SetConeOrientation(x, y, z: Single; dwApply: DWORD): HResult; stdcall;
    function SetConeOutsideVolume(lConeOutsideVolume: LongInt; dwApply: DWORD): HResult; stdcall;
    function SetMaxDistance(flMaxDistance: Single; dwApply: DWORD): HResult; stdcall;
    function SetMinDistance(flMinDistance: Single; dwApply: DWORD): HResult; stdcall;
    function SetMode(dwMode, dwApply: DWORD): HResult; stdcall;
    function SetPosition(x, y, z: Single; dwApply: DWORD): HResult; stdcall;
    function SetVelocity(x, y, z: Single; dwApply: DWORD): HResult; stdcall;
  end;

  IDirectSoundFXChorus = interface(IUnknown)
    ['{880842E3-145F-43E6-A934-A71806E50547}']
    function SetAllParameters(const pcDsFxChorus: TDSFXChorus): HResult; stdcall;
    function GetAllParameters(out pDsFxChorus: TDSFXChorus): HResult; stdcall;
  end;

  IDirectSoundFXCompressor = interface(IUnknown)
    ['{4BBD1154-62F6-4E2C-A15C-D3B6C417F7A0}']
    function SetAllParameters(const pcDsFxCompressor: TDSFXCompressor): HResult; stdcall;
    function GetAllParameters(out pDsFxCompressor: TDSFXCompressor): HResult; stdcall;
  end;

  IDirectSoundFXEcho = interface(IUnknown)
    ['{8BD28EDF-50DB-4E92-A2BD-445488D1ED42}']
    function SetAllParameters(const pcDsFxEcho: TDSFXEcho): HResult; stdcall;
    function GetAllParameters(out pDsFxEcho: TDSFXEcho): HResult; stdcall;
  end;

  IDirectSoundFXFlanger = interface(IUnknown)
    ['{903E9878-2C92-4072-9B2C-EA68F5396783}']
    function SetAllParameters(const pcDsFxFlanger: TDSFXFlanger): HResult; stdcall;
    function GetAllParameters(out pDsFxFlanger: TDSFXFlanger): HResult; stdcall;
  end;

  IDirectSoundFXGargle = interface(IUnknown)
    ['{D616F352-D622-11CE-AAC5-0020AF0B99A3}']
    function SetAllParameters(const pcDsFxGargle: TDSFXGargle): HResult; stdcall;
    function GetAllParameters(out pDsFxGargle: TDSFXGargle): HResult; stdcall;
  end;

  IDirectSoundFXParamEq = interface(IUnknown)
    ['{C03CA9FE-FE90-4204-8078-82334CD177DA}']
    function SetAllParameters(const pcDsFxParamEq: TDSFXParamEq): HResult; stdcall;
    function GetAllParameters(out pDsFxParamEq: TDSFXParamEq): HResult; stdcall;
  end;

  IDirectSoundFXWavesReverb = interface(IUnknown)
    ['{46858C3A-0DC6-45E3-B760-D4EEF16CB325}']
    function SetAllParameters(const pcDsFxWavesReverb: TDSFXWavesReverb): HResult; stdcall;
    function GetAllParameters(out pDsFxWavesReverb: TDSFXWavesReverb): HResult; stdcall;
  end;

  IDirectMusicAudioPath8 = interface(IUnknown)
    ['{C87631F5-23BE-4986-8836-05832FCC48F9}']
    function GetObjectInPath(dwPChannel, dwStage, dwBuffer: DWORD; const guidObject: TGUID;
      dwIndex: DWORD; const iidInterface: TGUID; out ppObject): HResult; stdcall;
    function Activate(fActivate: BOOL): HResult; stdcall;
    function SetVolume(lVolume: LongInt; dwDuration: DWORD): HResult; stdcall;
    function ConvertPChannel(dwPChannelIn: DWORD; out pdwPChannelOut: DWORD): HResult; stdcall;
  end;

  IDirectMusicSegment = interface(IUnknown)
    ['{F96029A2-4282-11D2-8717-00600893B1BD}']
    function GetLength(out pmtLength: TMusicTime): HResult; stdcall;
    function SetLength(mtLength: TMusicTime): HResult; stdcall;
    function GetRepeats(out pdwRepeats: DWORD): HResult; stdcall;
    function SetRepeats(dwRepeats: DWORD): HResult; stdcall;
    function GetDefaultResolution(out pdwResolution: DWORD): HResult; stdcall;
    function SetDefaultResolution(dwResolution: DWORD): HResult; stdcall;
    function GetTrack(const rguidType: TGUID; dwGroupBits, dwIndex: DWORD; out ppTrack: IUnknown): HResult; stdcall;
    function GetTrackGroup(pTrack: IUnknown; out pdwGroupBits: DWORD): HResult; stdcall;
    function InsertTrack(pTrack: IUnknown; dwGroupBits: DWORD): HResult; stdcall;
    function RemoveTrack(pTrack: IUnknown): HResult; stdcall;
    function InitPlay(out ppSegState: IUnknown; pPerformance: IUnknown; dwFlags: DWORD): HResult; stdcall;
    function GetGraph(out ppGraph: IUnknown): HResult; stdcall;
    function SetGraph(pGraph: IUnknown): HResult; stdcall;
    function AddNotificationType(const rguidNotificationType: TGUID): HResult; stdcall;
    function RemoveNotificationType(const rguidNotificationType: TGUID): HResult; stdcall;
    function GetParam(const rguidType: TGUID; dwGroupBits, dwIndex: DWORD; mtTime: TMusicTime;
      pmtNext: Pointer; pParam: Pointer): HResult; stdcall;
    function SetParam(const rguidType: TGUID; dwGroupBits, dwIndex: DWORD; mtTime: TMusicTime;
      pParam: Pointer): HResult; stdcall;
    function Clone(mtStart, mtEnd: TMusicTime; out ppSegment: IDirectMusicSegment): HResult; stdcall;
    function SetStartPoint(mtStart: TMusicTime): HResult; stdcall;
    function GetStartPoint(out pmtStart: TMusicTime): HResult; stdcall;
    function SetLoopPoints(mtStart, mtEnd: TMusicTime): HResult; stdcall;
    function GetLoopPoints(out pmtStart, pmtEnd: TMusicTime): HResult; stdcall;
    function SetPChannelsUsed(dwNumPChannels: DWORD; paPChannels: PDWORD): HResult; stdcall;
  end;

  IDirectMusicSegment8 = interface(IDirectMusicSegment)
    ['{C6784488-41A3-418F-AA15-B35093BA42D4}']
    function SetTrackConfig(const rguidTrackClassID: TGUID; dwGroupBits, dwIndex, dwFlagsOn, dwFlagsOff: DWORD): HResult; stdcall;
    function GetAudioPathConfig(out ppAudioPathConfig: IUnknown): HResult; stdcall;
    function Compose(mtTime: TMusicTime; pFromSegment, pToSegment: IDirectMusicSegment; out ppComposedSegment: IDirectMusicSegment): HResult; stdcall;
    function Download(pAudioPath: IUnknown): HResult; stdcall;
    function Unload(pAudioPath: IUnknown): HResult; stdcall;
  end;

  IDirectMusicLoader = interface(IUnknown)
    ['{2BBA6620-B8FF-11D1-8707-00600893B1BD}']
    function GetObject(pDesc: PDMusObjectDesc; const riid: TGUID; out ppv): HResult; stdcall;
    function SetObject(pDesc: PDMusObjectDesc): HResult; stdcall;
    function SetSearchDirectory(const rguidClass: TGUID; pwzPath: PWideChar; fClear: BOOL): HResult; stdcall;
    function ScanDirectory(const rguidClass: TGUID; pwzFileExtension, pwzScanFileName: PWideChar): HResult; stdcall;
    function CacheObject(pObject: IUnknown): HResult; stdcall;
    function ReleaseObject(pObject: IUnknown): HResult; stdcall;
    function ClearCache(const rguidClass: TGUID): HResult; stdcall;
    function EnableCache(const rguidClass: TGUID; fEnable: BOOL): HResult; stdcall;
    function EnumObject(const rguidClass: TGUID; dwIndex: DWORD; pDesc: PDMusObjectDesc): HResult; stdcall;
  end;

  IDirectMusicLoader8 = interface(IDirectMusicLoader)
    ['{19E7C08C-0A44-4E6A-A116-595A7CD5DE8C}']
    procedure CollectGarbage; stdcall;
    function ReleaseObjectByUnknown(pObject: IUnknown): HResult; stdcall;
    function LoadObjectFromFile(const rguidClassID, iidInterfaceID: TGUID; pwzFilePath: PWideChar; out ppObject): HResult; stdcall;
  end;

  IDirectMusicPerformance = interface(IUnknown)
    ['{07D43D03-6523-11D2-871D-00600893B1BD}']
    function Init(ppDirectMusic: Pointer; pDirectSound: IUnknown; hWnd: HWND): HResult; stdcall;
    function PlaySegment(pSegment: IDirectMusicSegment; dwFlags: DWORD; i64StartTime: Int64; out ppSegmentState: IUnknown): HResult; stdcall;
    function Stop(pSegment: IDirectMusicSegment; pSegmentState: IUnknown; mtTime: TMusicTime; dwFlags: DWORD): HResult; stdcall;
    function GetSegmentState(out ppSegmentState: IUnknown; mtTime: TMusicTime): HResult; stdcall;
    function SetPrepareTime(dwMilliSeconds: DWORD): HResult; stdcall;
    function GetPrepareTime(out pdwMilliSeconds: DWORD): HResult; stdcall;
    function SetBumperLength(dwMilliSeconds: DWORD): HResult; stdcall;
    function GetBumperLength(out pdwMilliSeconds: DWORD): HResult; stdcall;
    function SendPMsg(pPMSG: Pointer): HResult; stdcall;
    function MusicToReferenceTime(mtTime: TMusicTime; out prtTime: TReferenceTime): HResult; stdcall;
    function ReferenceToMusicTime(rtTime: TReferenceTime; out pmtTime: TMusicTime): HResult; stdcall;
    function IsPlaying(pSegment: IDirectMusicSegment; pSegState: IUnknown): HResult; stdcall;
    function GetTime(prtNow: Pointer; pmtNow: Pointer): HResult; stdcall;
    function AllocPMsg(cb: ULONG; out ppPMSG: Pointer): HResult; stdcall;
    function FreePMsg(pPMSG: Pointer): HResult; stdcall;
    function GetGraph(out ppGraph: IUnknown): HResult; stdcall;
    function SetGraph(pGraph: IUnknown): HResult; stdcall;
    function SetNotificationType(dwNotificationType: DWORD): HResult; stdcall;
    function GetNotificationPMsg(out ppNotificationPMsg: Pointer): HResult; stdcall;
    function AddNotificationType(const rguidNotificationType: TGUID): HResult; stdcall;
    function RemoveNotificationType(const rguidNotificationType: TGUID): HResult; stdcall;
    function AddPort(pPort: IUnknown): HResult; stdcall;
    function RemovePort(pPort: IUnknown): HResult; stdcall;
    function AssignPChannelBlock(dwBlockNum: DWORD; pPort: IUnknown; dwGroup: DWORD): HResult; stdcall;
    function AssignPChannel(dwPChannel: DWORD; pPort: IUnknown; dwGroup, dwMChannel: DWORD): HResult; stdcall;
    function PChannelInfo(dwPChannel: DWORD; ppPort: Pointer; pdwGroup, pdwMChannel: PDWORD): HResult; stdcall;
    function DownloadInstrument(pInst: IUnknown; dwPChannel: DWORD; out ppDownInst: IUnknown;
      pNoteRanges: Pointer; dwNumNoteRanges: DWORD; ppPort: Pointer; pdwGroup, pdwMChannel: PDWORD): HResult; stdcall;
    function Invalidate(mtTime: TMusicTime; dwFlags: DWORD): HResult; stdcall;
    function GetParam(const rguidType: TGUID; dwGroupBits, dwIndex: DWORD; mtTime: TMusicTime;
      pmtNext: Pointer; pParam: Pointer): HResult; stdcall;
    function SetParam(const rguidType: TGUID; dwGroupBits, dwIndex: DWORD; mtTime: TMusicTime;
      pParam: Pointer): HResult; stdcall;
    function GetGlobalParam(const rguidType: TGUID; pParam: Pointer; dwSize: DWORD): HResult; stdcall;
    function SetGlobalParam(const rguidType: TGUID; pParam: Pointer; dwSize: DWORD): HResult; stdcall;
    function GetLatencyTime(out prtTime: TReferenceTime): HResult; stdcall;
    function GetQueueTime(out prtTime: TReferenceTime): HResult; stdcall;
    function AdjustTime(rtAmount: TReferenceTime): HResult; stdcall;
    function CloseDown: HResult; stdcall;
    function GetResolvedTime(rtTime: TReferenceTime; out prtResolved: TReferenceTime; dwTimeResolveFlags: DWORD): HResult; stdcall;
    function MIDIToMusic(bMIDIValue: Byte; pChord: Pointer; bPlayMode, bChordLevel: Byte; out pwMusicValue: Word): HResult; stdcall;
    function MusicToMIDI(wMusicValue: Word; pChord: Pointer; bPlayMode, bChordLevel: Byte; out pbMIDIValue: Byte): HResult; stdcall;
    function TimeToRhythm(mtTime: TMusicTime; pTimeSig: Pointer; out pwMeasure: Word; out pbBeat, pbGrid: Byte; out pnOffset: SmallInt): HResult; stdcall;
    function RhythmToTime(wMeasure: Word; bBeat, bGrid: Byte; nOffset: SmallInt; pTimeSig: Pointer; out pmtTime: TMusicTime): HResult; stdcall;
  end;

  IDirectMusicPerformance8 = interface(IDirectMusicPerformance)
    ['{679C4137-C62E-4147-B2B4-9D569ACB254C}']
    function InitAudio(ppDirectMusic: Pointer; ppDirectSound: Pointer; hWnd: HWND;
      dwDefaultPathType, dwPChannelCount, dwFlags: DWORD; pParams: Pointer): HResult; stdcall;
    function PlaySegmentEx(pSource: IUnknown; pwzSegmentName: PWideChar; pTransition: IUnknown;
      dwFlags: DWORD; i64StartTime: Int64; ppSegmentState: Pointer; pFrom: IUnknown; pAudioPath: IUnknown): HResult; stdcall;
    function StopEx(pObjectToStop: IUnknown; i64StopTime: Int64; dwFlags: DWORD): HResult; stdcall;
    function ClonePMsg(pSourcePMSG: Pointer; out ppCopyPMSG: Pointer): HResult; stdcall;
    function CreateAudioPath(pSourceConfig: IUnknown; fActivate: BOOL; out ppNewPath: IDirectMusicAudioPath8): HResult; stdcall;
    function CreateStandardAudioPath(dwType, dwPChannelCount: DWORD; fActivate: BOOL; out ppNewPath: IDirectMusicAudioPath8): HResult; stdcall;
    function SetDefaultAudioPath(pAudioPath: IDirectMusicAudioPath8): HResult; stdcall;
    function GetDefaultAudioPath(out ppAudioPath: IDirectMusicAudioPath8): HResult; stdcall;
    function GetParamEx(const rguidType: TGUID; dwTrackID, dwGroupBits, dwIndex: DWORD;
      mtTime: TMusicTime; pmtNext: Pointer; pParam: Pointer): HResult; stdcall;
  end;

implementation

end.
