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
  Option_WindowColor: TColor = clBlack;
  Option_ChangeResolution: Boolean = False;
  Option_ColorDepth: Integer = 0;
  Option_Resolution: Integer = 0;
  Option_Frequency: Integer = 0;
  Option_NoButtons: Boolean = False;
  Option_Freeze: Boolean = False;
  Option_Sync: Boolean = False;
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
  Option_Const_Numb: Integer = 0;
  Option_Const_Name: array of string;
  Option_Const_Val: array of string;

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
  Option_Sync := False;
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
  Option_Const_Numb := 0;
  SetLength(Option_Const_Name, 0);
  SetLength(Option_Const_Val, 0);
end;

function Option_Load(s: CStream): Boolean;
var
  i: Integer;
begin
  Result := False;
  Option_Init;
  if s.ReadInteger = 702 then
  begin
    Option_FullScreen := s.ReadBoolean;
    Option_Interpolate := s.ReadBoolean;
    Option_NoBorder := s.ReadBoolean;
    Option_ShowCursor := s.ReadBoolean;
    Option_Scale := s.ReadInteger;
    Option_Sizeable := s.ReadBoolean;
    Option_StayOnTop := s.ReadBoolean;
    Option_WindowColor := TColor(s.ReadInteger);
    Option_ChangeResolution := s.ReadBoolean;
    Option_ColorDepth := s.ReadInteger;
    Option_Resolution := s.ReadInteger;
    Option_Frequency := s.ReadInteger;
    Option_NoButtons := s.ReadBoolean;
    Option_Sync := s.ReadBoolean;
    Option_ScreenKey := s.ReadBoolean;
    Option_HelpKey := s.ReadBoolean;
    Option_QuitKey := s.ReadBoolean;
    Option_SaveKey := s.ReadBoolean;
    Option_ScreenshotKey := s.ReadBoolean;
    Option_CloseEsc := s.ReadBoolean;
    Option_Priority := s.ReadInteger;
    Option_Freeze := s.ReadBoolean;
    Option_ShowProgress := s.ReadBoolean;
    if Option_ShowProgress then
    begin
      Option_BackImage := s.ReadBitmap;
      if Option_BackImage = nil then
        Log.LogError('Could not Load Image : option_backimage', 'Option_Load');
      Option_FrontImage := s.ReadBitmap;
      if Option_FrontImage = nil then
        Log.LogError('Could not Load Image : option_frontimage', 'Option_Load');
    end;
    Option_LoadImage := s.ReadBitmap;
    if Option_LoadImage = nil then
      Log.LogError('Could not Load Image : option_loadimage', 'Option_Load');
    Option_LoadTransparent := s.ReadBoolean;
    Option_LoadAlpha := s.ReadInteger;
    Option_ScaleProgress := s.ReadBoolean;
    Option_DisplayErrors := s.ReadBoolean;
    Option_WriteErrors := s.ReadBoolean;
    Option_AbortErrors := s.ReadBoolean;
    Option_VariableErrors := s.ReadBoolean;
    Option_Const_Numb := s.ReadInteger;
    SetLength(Option_Const_Name, Option_Const_Numb);
    SetLength(Option_Const_Val, Option_Const_Numb);
    for i := 0 to Option_Const_Numb - 1 do
    begin
      Option_Const_Name[i] := s.ReadString;
      Option_Const_Val[i] := s.ReadString;
    end;
    Result := True;
  end;
end;

end.
