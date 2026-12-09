unit Help_Main;

{$mode delphi}

interface

uses
  {$IFDEF WINDOWS}Windows, ShellAPI,{$ENDIF}
  {$IFDEF UNIX}Unix,{$ENDIF}
  SysUtils, Classes, Support_Stream, Support_File, logger;

var
  HelpOpt_Mimic: Boolean = False;
  HelpOpt_Caption: string = 'Game Information';
  HelpOpt_Left: Integer = -1;
  HelpOpt_Top: Integer = -1;
  HelpOpt_Width: Integer = 600;
  HelpOpt_Height: Integer = 400;
  HelpOpt_Border: Boolean = True;
  HelpOpt_Sizeable: Boolean = True;
  HelpOpt_OnTop: Boolean = False;
  HelpOpt_Modal: Boolean = True;

procedure Help_Init;
function Help_Load(s: CStream): Boolean;
function Help_LoadFile(fname: string): Boolean;
procedure Help_Show;

implementation

procedure Help_Init;
begin
  // Default options initialized via typed constants.
end;

function Help_Load(s: CStream): Boolean;
var
  ms: TMemoryStream;
begin
  Result := False;
  Help_Init;
  if s.ReadInteger = 600 then
  begin
    s.ReadInteger; // background color (unused on Mac port)
    HelpOpt_Mimic := s.ReadBoolean;
    HelpOpt_Caption := s.ReadString;
    HelpOpt_Left := s.ReadInteger;
    HelpOpt_Top := s.ReadInteger;
    HelpOpt_Width := s.ReadInteger;
    HelpOpt_Height := s.ReadInteger;
    HelpOpt_Border := s.ReadBoolean;
    HelpOpt_Sizeable := s.ReadBoolean;
    HelpOpt_OnTop := s.ReadBoolean;
    HelpOpt_Modal := s.ReadBoolean;
    ms := s.ReadStreamC;
    ms.SaveToFile(File_TempDir + PathDelim + 'Help.rtf');
    ms.Free;
    Result := True;
  end;
end;

function Help_LoadFile(fname: string): Boolean;
begin
  Result := False;
  if FileExists(fname) then
  begin
    try
      Result := True;
    except
      Exit;
    end;
  end;
end;

procedure Help_Show;
var
  rtfPath: string;
begin
  rtfPath := File_TempDir + PathDelim + 'Help.rtf';
  {$IFDEF WINDOWS}
  if ShellExecute(0, 'open', PChar(rtfPath), nil, nil, SW_SHOWNORMAL) <= 32 then
    Log.LogError('Failed to open Help.rtf ', 'Help_Show');
  {$ELSE}
  if fpSystem('open ' + rtfPath) > 0 then
    Log.LogError('Failed to open Help.rtf ', 'Help_Show');
  {$ENDIF}
end;

end.
