unit Sound_Class;

{$mode delphi}

interface

uses
  SysUtils, Classes, Support_Stream, Support_File, SDLAudioMixer;

type
  CSound = class
  public
    s_kind: Integer;
    s_extension: string;
    s_origname: string;
    s_effects: Integer;
    s_volume: Real;
    s_fade_step: Real;
    s_fade_steps: Integer;
    s_pan: Real;
    s_preload: Boolean;
    s_sound: TMemoryStream;
    s_soundid: Integer;
    s_fname: string;

    constructor Create;
    procedure Clear;
    function LoadFromStream(s: CStream): Boolean;
    function LoadFromFile(fname: string; kind: Integer; preload: Boolean): Boolean;
    procedure SaveToFile(fname: string);
    procedure Prepare;
    procedure Restore;
    procedure Discard;
    destructor Destroy; override;
    procedure Play(loop: Integer);
    procedure Stop;
    function IsPlaying: Boolean;
    procedure SetPan(pan: Real);
    procedure SetVolume(vol: Real);

    property kind: Integer read s_kind write s_kind;
    property extension: string read s_extension write s_extension;
    property origname: string read s_origname write s_origname;
    property effects: Integer read s_effects write s_effects;
    property volume: Real read s_volume write s_volume;
    property pan: Real read s_pan write s_pan;
    property preload: Boolean read s_preload write s_preload;
    property sound: TMemoryStream read s_sound write s_sound;
    property soundid: Integer read s_soundid write s_soundid;
    property fname: string read s_fname write s_fname;
  end;

implementation

constructor CSound.Create;
begin
  s_sound := nil;
  s_soundid := -1;
  s_kind := -1;
  Clear;
end;

procedure CSound.Clear;
begin
  Stop;
  s_extension := '';
  s_origname := '';
  s_effects := 0;
  s_volume := 1.0;
  s_pan := 0.0;
  s_preload := True;
  if s_sound <> nil then
    s_sound.Free;
  s_sound := nil;
  if s_soundid >= 0 then
    YYSound_Discard(s_soundid);
  s_kind := -1;
  s_soundid := -1;
  s_fname := '';
end;

function CSound.LoadFromStream(s: CStream): Boolean;
var
  ver: Integer;
begin
  Result := False;
  Clear;
  ver := s.ReadInteger;
  if (ver = 440) or (ver = 600) then
  begin
    if ver = 440 then
    begin
      s_kind := s.ReadInteger;
      s_extension := s.ReadString;
      s_origname := '';
      if s_kind >= 0 then
        s_sound := s.ReadStreamC;
      s.ReadBoolean;
      s.ReadInteger;
      s_preload := not s.ReadBoolean;
    end
    else
    begin
      s_kind := s.ReadInteger;
      s_extension := s.ReadString;
      s_origname := s.ReadString;
      if s.ReadBoolean then
        s_sound := s.ReadStreamC;
      s_effects := s.ReadInteger;
      s_volume := s.ReadReal;
      s_pan := s.ReadReal;
      s_preload := s.ReadBoolean;
    end;
    Result := True;
  end;
end;

function CSound.LoadFromFile(fname: string; kind: Integer; preload: Boolean): Boolean;
begin
  Result := False;
  Clear;
  fname := StringReplace(fname, '\', PathDelim, [rfReplaceAll]);
  fname := ExpandFileName(fname);
  if FileExists(fname) then
  begin
    s_extension := AnsiLowerCase(ExtractFileExt(fname));
    s_origname := ExtractFileName(fname);
    s_sound := TMemoryStream.Create;
    s_kind := kind;
    s_sound.LoadFromFile(fname);
    s_preload := preload;
    if CompareText(s_extension, '.wav') <> 0 then
      s_kind := 1
    else
      s_kind := 0;
    Prepare;
    Result := True;
  end;
end;

procedure CSound.SaveToFile(fname: string);
begin
  if s_sound <> nil then
  begin
    fname := StringReplace(fname, '\', PathDelim, [rfReplaceAll]);
    fname := ExpandFileName(fname);
    s_sound.SaveToFile(fname);
  end;
end;

procedure CSound.Prepare;
begin
  if s_preload then
    Restore;
end;

procedure CSound.Restore;
begin
  if s_sound <> nil then
  begin
    if s_fname = '' then
    begin
      s_fname := File_TempFileWithBase(s_origname, s_extension);
      SaveToFile(s_fname);
    end;
    if s_soundid = -1 then
    begin
      s_soundid := YYSound_Create(PChar(s_fname));
      YYSound_setVolume(s_soundid, Round(128.0 * s_volume));
      YYSound_setPanning(s_soundid, Round(128.0 * s_pan));
    end;
  end;
end;

procedure CSound.Discard;
begin
  if s_soundid >= 0 then
    YYSound_Discard(s_soundid);
  s_soundid := -1;
end;

destructor CSound.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure CSound.Play(loop: Integer);
begin
  if s_soundid < 0 then
    Restore;
  if s_soundid >= 0 then
    YYSound_Play(s_soundid, loop <> 0);
end;

procedure CSound.Stop;
begin
  if s_soundid >= 0 then
    YYSound_Stop(s_soundid);
end;

function CSound.IsPlaying: Boolean;
begin
  Result := False;
  if s_soundid >= 0 then
    Result := YYSound_IsPlaying(s_soundid) <> 0;
end;

procedure CSound.SetPan(pan: Real);
begin
  if s_soundid >= 0 then
  begin
    s_pan := pan;
    YYSound_setPanning(s_soundid, Round(128.0 * pan));
  end;
end;

procedure CSound.SetVolume(vol: Real);
begin
  if s_soundid >= 0 then
  begin
    s_volume := vol;
    YYSound_setVolume(s_soundid, Round(128.0 * vol));
  end;
end;

initialization
  YYSound_Init;

finalization
  YYSound_Quit;

end.
