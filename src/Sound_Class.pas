unit Sound_Class;

{$mode delphi}

interface

uses
  SysUtils, Classes, Support_Stream, Support_File, Sound_DirectSound;

type
  CSound = class
  public
    s_kind: Integer;
    s_extension: string;
    s_origname: string;
    s_effects: Integer;
    s_volume: Real;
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
    function GetSoundId: Integer;
    destructor Destroy; override;
    procedure Play(loop: Integer);
    procedure Stop;
    function IsPlaying: Boolean;
    procedure SetPan(pan: Real);
    procedure SetVolume(vol: Real; fadeMs: Integer = 0);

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
  inherited Create;
  s_sound := nil;
  s_soundid := -1;
  s_kind := -1;
  Clear;
end;

procedure CSound.Clear;
begin
  s_kind := -1;
  s_extension := '';
  s_origname := '';
  s_effects := 0;
  s_volume := 1.0;
  s_pan := 0.0;
  s_preload := True;
  if s_sound <> nil then
  begin
    s_sound.Free;
    s_sound := nil;
  end;
  if s_soundid >= 0 then
    DS_Free(s_soundid);
  s_soundid := -1;
  s_fname := '';
end;

function CSound.LoadFromStream(s: CStream): Boolean;
begin
  Result := False;
  Clear;
  if s.ReadInteger = 800 then
  begin
    s_kind := s.ReadInteger;
    s_extension := s.ReadString;
    s_origname := s.ReadString;
    if s.ReadBoolean then
      s_sound := s.ReadStream;
    s_effects := s.ReadInteger;
    s_volume := s.ReadReal;
    s_pan := s.ReadReal;
    s_preload := s.ReadBoolean;
    Result := True;
  end;
end;

function CSound.LoadFromFile(fname: string; kind: Integer; preload: Boolean): Boolean;
begin
  Result := False;
  Clear;
  if FileExists(fname) then
  begin
    s_extension := ExtractFileExt(fname);
    s_origname := ExtractFileName(fname);
    s_sound := TMemoryStream.Create;
    s_sound.LoadFromFile(fname);
    s_kind := kind;
    s_preload := preload;
    Prepare;
    Result := True;
  end;
end;

procedure CSound.SaveToFile(fname: string);
begin
  if s_sound <> nil then
    s_sound.SaveToFile(fname);
end;

procedure CSound.Prepare;
begin
  if s_preload then
    Restore;
end;

procedure CSound.Restore;
begin
  if s_soundid >= 0 then Exit;
  if (s_kind >= 0) and (s_kind <> 3) then
  begin
    if s_sound = nil then Exit;
    s_soundid := DS_CreateFromMemory(s_sound, s_kind);
    if s_soundid = -1 then
      s_kind := 3;
  end;
  if s_kind = 3 then
  begin
    if s_sound <> nil then
    begin
      s_fname := File_TempFileWithBase(s_origname, s_extension);
      s_sound.SaveToFile(s_fname);
      s_sound.Free;
      s_sound := nil;
    end;
    if s_fname <> '' then
      s_soundid := DS_CreateFromFile(s_fname, s_kind);
  end;
  if s_soundid >= 0 then
  begin
    if s_effects > 0 then
      DS_SetEffects(s_soundid, s_effects);
    DS_SetVolume(s_soundid, s_volume, 0);
    DS_SetPan(s_soundid, s_pan);
  end;
end;

procedure CSound.Discard;
begin
  if s_soundid >= 0 then
    DS_Free(s_soundid);
  s_soundid := -1;
end;

function CSound.GetSoundId: Integer;
begin
  if s_soundid < 0 then
    Restore;
  Result := s_soundid;
end;

destructor CSound.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure CSound.Play(loop: Integer);
var
  id: Integer;
begin
  id := GetSoundId;
  if id >= 0 then
    DS_Play(id, loop <> 0);
end;

procedure CSound.Stop;
begin
  if s_soundid >= 0 then
    DS_Stop(s_soundid);
end;

function CSound.IsPlaying: Boolean;
begin
  Result := False;
  if s_soundid >= 0 then
    Result := DS_IsPlaying(s_soundid);
end;

procedure CSound.SetPan(pan: Real);
var
  id: Integer;
begin
  s_pan := pan;
  id := GetSoundId;
  if id >= 0 then
    DS_SetPan(id, pan);
end;

procedure CSound.SetVolume(vol: Real; fadeMs: Integer);
var
  id: Integer;
begin
  s_volume := vol;
  id := GetSoundId;
  if id >= 0 then
    DS_SetVolume(id, vol, fadeMs);
end;

end.
