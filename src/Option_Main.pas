unit Option_Main;

{$mode delphi}

interface

uses
  SysUtils, Graphics, Support_Stream, logger;

var
  Option_FullScreen: Boolean = False;
  Option_Interpolate: Boolean = False;
  Option_NoBorder: Boolean = False;
  Option_ShowCursor: Boolean = True;
  Option_Scale: Integer = 100;
  Option_Sizeable: Boolean = False;
  Option_StayOnTop: Boolean = False;
  Option_WindowColor: TColor = clWhite;
  Option_ChangeResolution: Boolean = False;
  Option_ColorDepth: Integer = 0;
  Option_Resolution: Integer = 0;
  Option_Frequency: Integer = 0;
  Option_NoButtons: Boolean = False;
  Option_Freeze: Boolean = False;
  Option_Sync: Integer = 0;
  Option_DisableScreensaver: Boolean = True;
  Option_ScreenKey: Boolean = True;
  Option_HelpKey: Boolean = True;
  Option_QuitKey: Boolean = True;
  Option_SaveKey: Boolean = True;
  Option_ScreenshotKey: Boolean = True;
  Option_CloseEsc: Boolean = True;
  Option_Priority: Integer = 0;
  Option_ShowProgress: Boolean = True;
  Option_FrontImage: TBitmap = nil;
  Option_BackImage: TBitmap = nil;
  Option_LoadImage: TBitmap = nil;
  Option_LoadTransparent: Boolean = False;
  Option_LoadAlpha: Integer = 255;
  Option_ScaleProgress: Boolean = True;
  Option_DisplayErrors: Boolean = True;
  Option_WriteErrors: Boolean = False;
  Option_AbortErrors: Boolean = False;
  Option_VariableErrors: Boolean = False;
  Option_ArgumentErrors: Boolean = True;
  Option_WebGL: Integer = 0;
  Option_CreateBeforeCreationCode: Boolean = False;

procedure Option_Init;
function Option_Load(s: CStream): Boolean;

implementation

procedure Option_Init;
begin
  Option_FullScreen := False;
  Option_Interpolate := False;
  Option_NoBorder := False;
  Option_ShowCursor := True;
  Option_Scale := 100;
  Option_Sizeable := False;
  Option_StayOnTop := False;
  Option_WindowColor := clWhite;
  Option_ChangeResolution := False;
  Option_ColorDepth := 0;
  Option_Resolution := 0;
  Option_Frequency := 0;
  Option_NoButtons := False;
  Option_Freeze := False;
  Option_Sync := 0;
  Option_DisableScreensaver := True;
  Option_ScreenKey := True;
  Option_HelpKey := True;
  Option_QuitKey := True;
  Option_SaveKey := True;
  Option_ScreenshotKey := True;
  Option_CloseEsc := True;
  Option_Priority := 0;
  Option_ShowProgress := True;
  Option_FrontImage := nil;
  Option_BackImage := nil;
  Option_LoadImage := nil;
  Option_LoadTransparent := False;
  Option_LoadAlpha := 255;
  Option_ScaleProgress := True;
  Option_DisplayErrors := True;
  Option_WriteErrors := False;
  Option_AbortErrors := False;
  Option_VariableErrors := False;
  Option_ArgumentErrors := True;
  Option_WebGL := 0;
  Option_CreateBeforeCreationCode := False;
end;

function Option_Load(s: CStream): Boolean;
var
  ver, flags: Integer;
  sc: CStream;
begin
  Result := False;
  Option_Init;
  ver := s.ReadInteger;
  if ver >= 800 then
  begin
    sc := s.ReadStreamC;
    try
      Option_FullScreen := sc.ReadBoolean;
      Option_Interpolate := sc.ReadBoolean;
      Option_NoBorder := sc.ReadBoolean;
      Option_ShowCursor := sc.ReadBoolean;
      Option_Scale := sc.ReadInteger;
      Option_Sizeable := sc.ReadBoolean;
      Option_StayOnTop := sc.ReadBoolean;
      Option_WindowColor := TColor(sc.ReadInteger);
      Option_ChangeResolution := sc.ReadBoolean;
      Option_ColorDepth := sc.ReadInteger;
      Option_Resolution := sc.ReadInteger;
      Option_Frequency := sc.ReadInteger;
      Option_NoButtons := sc.ReadBoolean;
      Option_Sync := sc.ReadInteger;
      Option_DisableScreensaver := sc.ReadBoolean;
      Option_ScreenKey := sc.ReadBoolean;
      Option_HelpKey := sc.ReadBoolean;
      Option_QuitKey := sc.ReadBoolean;
      Option_SaveKey := sc.ReadBoolean;
      Option_ScreenshotKey := sc.ReadBoolean;
      Option_CloseEsc := sc.ReadBoolean;
      Option_Priority := sc.ReadInteger;
      Option_Freeze := sc.ReadBoolean;
      Option_ShowProgress := sc.ReadBoolean;
      if Option_ShowProgress then
      begin
        Option_BackImage := sc.ReadBitmap;
        Option_FrontImage := sc.ReadBitmap;
      end;
      Option_LoadImage := sc.ReadBitmap;
      Option_LoadTransparent := sc.ReadBoolean;
      Option_LoadAlpha := sc.ReadInteger;
      Option_ScaleProgress := sc.ReadBoolean;
      Option_DisplayErrors := sc.ReadBoolean;
      Option_WriteErrors := sc.ReadBoolean;
      Option_AbortErrors := sc.ReadBoolean;
      flags := sc.ReadInteger;
      Option_ArgumentErrors := False;
      if (flags and 1) = 1 then
        Option_VariableErrors := True;
      if (flags and 2) = 2 then
        Option_ArgumentErrors := True;
      if ver >= 820 then
      begin
        Option_WebGL := sc.ReadInteger;
        Option_CreateBeforeCreationCode := sc.ReadBoolean;
      end;
      Result := True;
    finally
      sc.Free;
    end;
  end;
end;

end.
