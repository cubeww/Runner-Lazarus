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
  sc: CStream;
  ms: TMemoryStream;
begin
  Result := False;
  Help_Init;
  if s.ReadInteger = 800 then
  begin
    sc := s.ReadStreamC;
    try
      sc.ReadInteger; // background color
      HelpOpt_Mimic := sc.ReadBoolean;
      HelpOpt_Caption := sc.ReadString;
      HelpOpt_Left := sc.ReadInteger;
      HelpOpt_Top := sc.ReadInteger;
      HelpOpt_Width := sc.ReadInteger;
      HelpOpt_Height := sc.ReadInteger;
      HelpOpt_Border := sc.ReadBoolean;
      HelpOpt_Sizeable := sc.ReadBoolean;
      HelpOpt_OnTop := sc.ReadBoolean;
      HelpOpt_Modal := sc.ReadBoolean;
      ms := sc.ReadStream;
      try
        ms.SaveToFile(File_TempDir + PathDelim + 'Help.rtf');
      finally
        ms.Free;
      end;
      Result := True;
    finally
      sc.Free;
    end;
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
