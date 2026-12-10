program YoYo70;

{$mode delphi}
{$pointermath on}

uses
  {$IFDEF UNIX}{$IFDEF UseCThreads}
  cthreads,
  {$ENDIF}{$ENDIF}
  Interfaces,
  Forms,
  SysUtils,
  Classes,
  Dialogs,
  Printer4Lazarus,
  sdl,
  logger,
  // Core units in original INITFINAL initialization order
  Support_File,
  Option_Main,
  SDLAudioMixer,
  Graphics_Surface,
  Graphics_Draw,
  Particle_Main,
  Particle_Effect,
  Font_Main,
  Graphics_Display,
  Graphics_Window,
  Graphics_Texture,
  Graphics_OpenGL,
  Graphics_SDL,
  Graphics_3D,
  Graphics_3D_Model,
  Graphics_Text,
  Background_Main,
  Sprite_Main,
  Path_Main,
  Object_Main,
  Room_Main,
  Room_Draw,
  Sound_Class,
  Sound_Main,
  Help_Main,
  Object_Lists,
  IO_Main,
  Timeline_Main,
  Extension_Class,
  Support_DLL,
  Code_Constant,
  Trigger_Main,
  Extension_Main,
  Graphics_Transition,
  Run_Main,
  Run_Command,
  Run_Handle,
  Code_Error,
  Event_Action,
  Event_Main,
  Variable_BuiltIn,
  Variable_Main,
  Code_Variable,
  Script_Main,
  Code_Function,
  Code_Main,
  Run_Global,
  DataNew_Main,
  Debug_Info,
  Debug_Main,
  Run_Score,
  Support_Message,
  Support_MPlay,
  Motion_Grid,
  Motion_Potential,
  // GML built-in function registration units (alphabetical, matching INITFINAL)
  Function_3D,
  Function_Action,
  Function_Data_Structures,
  Function_File,
  Function_Game,
  Function_Graphics,
  Function_Interaction,
  Function_Math,
  Function_Misc,
  Function_MPlay,
  Function_Particles,
  Function_Resource,
  Function_Sound,
  Support_Stream;

{$IFDEF WINDOWS}
{$R *.res}
{$ENDIF}

var
  i: Integer;
  s: string;

procedure Load_ShowLogo;
var
  fname: string;
  surf: PSDL_Surface;
begin
  fname := File_GetEmbeddedResource('CreatedWithGM.bmp');
  surf := SDL_LoadBMP(PChar(fname));
  if surf <> nil then
  begin
    GR_Texture_Draw_Simple(surf, 0.0, 0.0);
    Graphics_Flip_SDL;
    SDL_Delay(2000);
    SDL_FreeSurface(surf);
  end;
end;

procedure Load_DisplayProgress(perc: Integer; str: string);
var
  x, y, w, h: Integer;
begin
  Log.LogStatus(str, 'YoYo70.lpr.Load_DisplayProgress');
  x := 0;
  y := 0;
  w := 0;
  h := 0;
  if G_ImgLoad <> nil then
  begin
    x := (G_Screen^.w - G_ImgLoad^.w) div 2;
    y := (G_Screen^.h - G_ImgLoad^.h) div 2;
    w := G_ImgLoad^.w - 20;
    h := G_ImgLoad^.h;
    GR_Texture_Draw_Simple(G_ImgLoad, x, y);
  end;
  if Option_ShowProgress then
  begin
    if G_ImgBack <> nil then
      GR_Texture_Draw_Stretched(G_ImgBack, x + 8, y + h - 32, w, G_ImgBack^.h, $FFFFFF, 0.0);
    if G_ImgFront <> nil then
      GR_Texture_Draw_Stretched(G_ImgFront, x + 8, y + h - 32, (Int64(perc) * w) div 100, G_ImgFront^.h, $FFFFFF, 0.0);
  end;
  Graphics_Flip_SDL;
end;

function LoadActualGame(str: CStream): Boolean;
var
  se: CStream;
  n, j: Integer;
  flags: LongWord;
begin
  Result := False;
  se := str.ReadStreamE;
  try
    n := se.ReadInteger;
    for j := 0 to n - 1 do
      se.ReadInteger;

    flags := LongWord(se.ReadInteger);
    Registered_Mode := (flags and 1) <> 0;
    Game_ID := se.ReadInteger;
    se.ReadBuffer(Game_GUID, 16);

    Load_DisplayProgress(0, 'Loading extension packages');
    if not Extension_Load(se) then
    begin
      Log.LogError('Error: Error in extension package data.', 'LoadActualGame');
      Exit;
    end;

    Load_DisplayProgress(5, 'Loading triggers');
    if not Trigger_Load(se) then
    begin
      Log.LogError('Error: Error in trigger data.', 'LoadActualGame');
      Exit;
    end;

    Load_DisplayProgress(6, 'Loading constants');
    if not Constant_Load(se) then
    begin
      Log.LogError('Error: Error in constant data.', 'LoadActualGame');
      Exit;
    end;

    Load_DisplayProgress(7, 'Loading sounds');
    if not Sound_Load(se) then
    begin
      Log.LogError('Error: Error in sound data.', 'LoadActualGame');
      Exit;
    end;

    Load_DisplayProgress(10, 'Loading sprites');
    if not Sprite_Load(se) then
    begin
      Log.LogError('Error: Error in sprite data.', 'LoadActualGame');
      Exit;
    end;

    Load_DisplayProgress(23, 'Loading backgrounds');
    if not Background_Load(se) then
    begin
      Log.LogError('Error: Error in background data.', 'LoadActualGame');
      Exit;
    end;

    Load_DisplayProgress(30, 'Loading paths');
    if not Path_Load(se) then
    begin
      Log.LogError('Error: Error in path data.', 'LoadActualGame');
      Exit;
    end;

    Load_DisplayProgress(32, 'Loading scripts');
    if not Script_Load(se) then
    begin
      Log.LogError('Error: Error in script data.', 'LoadActualGame');
      Exit;
    end;

    Load_DisplayProgress(34, 'Loading fonts');
    if not Font_Load(se) then
    begin
      Log.LogError('Error: Error in font data.', 'LoadActualGame');
      Exit;
    end;

    Load_DisplayProgress(36, 'Loading time lines');
    if not TimeLine_Load(se) then
    begin
      Log.LogError('Error: Error in time line data.', 'LoadActualGame');
      Exit;
    end;

    Load_DisplayProgress(38, 'Loading objects');
    if not Object_Load(se) then
    begin
      Log.LogError('Error: Error in object data.', 'LoadActualGame');
      Exit;
    end;

    Load_DisplayProgress(40, 'Loading rooms');
    if not Room_Load(se) then
    begin
      Log.LogError('Error: Error in room data.', 'LoadActualGame');
      Exit;
    end;

    Load_DisplayProgress(43, 'Loading included files');
    if not DataFile_Load(se) then
    begin
      Log.LogError('Error: Error in included file data.', 'LoadActualGame');
      Exit;
    end;

    Load_DisplayProgress(45, 'Loading help');
    if not Help_Load(se) then
    begin
      Log.LogError('Error: Error in help data.', 'LoadActualGame');
      Exit;
    end;

    Load_DisplayProgress(47, 'Loading library init code');
    if not Library_Load_InitCode(se) then
    begin
      Log.LogError('Error: Error in library init code.', 'LoadActualGame');
      Exit;
    end;

    Load_DisplayProgress(49, 'Loading room order');
    if not Room_LoadOrder(se) then
    begin
      Log.LogError('Error: Error in room order data.', 'LoadActualGame');
      Exit;
    end;

    Result := True;
  finally
    se.Free;
  end;
end;

procedure Load_ShowForm(show: Boolean);
begin
  if Option_LoadImage <> nil then
    G_ImgLoad := Graphics_CreateSDLSurfaceFromBitmap(Option_LoadImage);
  if Option_LoadImage <> nil then
    FreeAndNil(Option_LoadImage);

  if Option_ShowProgress then
  begin
    if Option_BackImage <> nil then
      G_ImgBack := Graphics_CreateSDLSurfaceFromBitmap(Option_BackImage);
    if Option_FrontImage <> nil then
      G_ImgFront := Graphics_CreateSDLSurfaceFromBitmap(Option_FrontImage);
  end;

  if Option_BackImage <> nil then
    Option_BackImage.Free;
  if Option_FrontImage <> nil then
    Option_FrontImage.Free;

  Load_DisplayProgress(0, 'Loading');
end;

function LoadGameData(str: CStream): Boolean;
var
  ver: Integer;
  dummyStr: string;
  memstr: CStream;
begin
  Result := False;
  ver := str.ReadInteger;
  if (ver <> 810) and (ver <> 800) then
  begin
    Log.LogError('Error: Wrong version number (' + IntToStr(ver) + ').', 'YoYo70.lpr.LoadGameData');
    Exit;
  end;

  if ver = 810 then
  begin
    str.ReadInteger; // build timestamp days
    DebugMode := str.ReadBoolean;
    str.ReadInteger; // build timestamp seconds
  end
  else
  begin
    DebugMode := str.ReadBoolean;
  end;

  if not Option_Load(str) then
  begin
    Log.LogError('Error: Error in options data.', 'YoYo70.lpr.LoadGameData');
    Exit;
  end;

  Log.LogStatus('Reading data', 'YoYo70.lpr.LoadGameData');
  dummyStr := str.ReadString;
  if dummyStr <> '' then
    Log.LogStatus('Skipping embedded DLL: ' + dummyStr, 'YoYo70.lpr.LoadGameData');
  memstr := str.ReadStreamC;
  memstr.Free;

  if not Graphics_Init_SDL then
  begin
    Log.LogError('Error: Failed to initialize SDL.' + string(SDL_GetError), 'YoYo70.lpr.LoadGameData');
    Exit;
  end;

  Load_ShowForm(False);
  Log.LogStatus('about to LoadActualGame', 'YoYo70.lpr.LoadGameData');
  Result := LoadActualGame(str);
  Log.LogStatus('Finished', 'YoYo70.lpr.LoadGameData');
end;

function LocateAndDecryptGM81(str: CStream): Boolean;
var
  p: PByte;
  sz, pos, startScan: Integer;
  a, b, magic, xorKey: LongWord;
begin
  Result := False;
  sz := str.Size;
  if sz < 20 then
    Exit;
  p := PByte(str.Memory);

  // Scan for GM 8.1 encrypted WAD header (0xF7140067)
  // Official GM 8.1 runner scans from offset 3800004; fall back to 0 for smaller runners / raw archives
  if sz > 3800024 then
    startScan := 3800004
  else
    startScan := 0;

  pos := startScan;
  while pos <= sz - 20 do
  begin
    a := PLongWord(p + pos)^;
    b := PLongWord(p + pos + 4)^;
    magic := (b and $00FF00FF) + (a and $FF00FF00);
    if magic = $F7140067 then
    begin
      xorKey := (b and $FF00FF00) + (a and $00FF00FF);
      PLongWord(p + pos + 16)^ := PLongWord(p + pos + 16)^ xor xorKey;
      if str.DecryptWad(pos + 8) then
      begin
        str.Position := pos + 16;
        Result := True;
        Exit;
      end;
      // Restore if false positive match
      PLongWord(p + pos + 16)^ := PLongWord(p + pos + 16)^ xor xorKey;
    end;
    Inc(pos);
  end;

  // Fallback scan before 3800004 if runner stub was smaller
  if startScan > 0 then
  begin
    pos := 0;
    while pos < startScan do
    begin
      a := PLongWord(p + pos)^;
      b := PLongWord(p + pos + 4)^;
      magic := (b and $00FF00FF) + (a and $FF00FF00);
      if magic = $F7140067 then
      begin
        xorKey := (b and $FF00FF00) + (a and $00FF00FF);
        PLongWord(p + pos + 16)^ := PLongWord(p + pos + 16)^ xor xorKey;
        if str.DecryptWad(pos + 8) then
        begin
          str.Position := pos + 16;
          Result := True;
          Exit;
        end;
        PLongWord(p + pos + 16)^ := PLongWord(p + pos + 16)^ xor xorKey;
      end;
      Inc(pos);
    end;
  end;

  // Fallback: unencrypted GM 8.0 / 8.1 stream starting with 1234321 + (800 or 810)
  for pos := 0 to sz - 8 do
  begin
    if PInteger(p + pos)^ = 1234321 then
    begin
      if (PInteger(p + pos + 4)^ = 800) or (PInteger(p + pos + 4)^ = 810) then
      begin
        str.Position := pos + 4;
        Result := True;
        Exit;
      end;
    end;
  end;
end;

function LoadGame(fname: string): Boolean;
var
  str: CStream;
begin
  Result := False;
  if not FileExists(fname) then
  begin
    Log.LogError('Unable to load Game File : ' + fname, 'LoadGame');
    Exit;
  end;

  Log.LogStatus('Loading Game File : ' + fname, 'LoadGame');
  str := CStream.Create;
  try
    try
      CStream.InitFastCRC;
      str.LoadFromFile(fname);
      if not LocateAndDecryptGM81(str) then
      begin
        Log.LogError('Error: Not a valid GameMaker 8.0/8.1 game file.', 'LoadGame');
        Exit;
      end;
      Result := LoadGameData(str);
    finally
      str.Free;
    end;
  except
    on E: Exception do
      Log.LogError('Error: Cannot read the game file. (' + E.Message + ')', 'LoadGame');
  end;
end;

function InitGraphics: Boolean;
var
  coldepth, w, h, freq: Integer;
begin
  Result := False;
  coldepth := -1;
  w := -1;
  h := -1;
  freq := -1;

  if Option_ChangeResolution then
  begin
    if Option_ColorDepth = 1 then coldepth := 16;
    if Option_ColorDepth = 2 then coldepth := 32;

    if Option_Resolution = 1 then begin w := 320;  h := 240;  end;
    if Option_Resolution = 2 then begin w := 640;  h := 480;  end;
    if Option_Resolution = 3 then begin w := 800;  h := 600;  end;
    if Option_Resolution = 4 then begin w := 1024; h := 768;  end;
    if Option_Resolution = 5 then begin w := 1280; h := 1024; end;
    if Option_Resolution = 6 then begin w := 1600; h := 1200; end;

    if Option_Frequency = 1 then freq := 60;
    if Option_Frequency = 2 then freq := 70;
    if Option_Frequency = 3 then freq := 85;
    if Option_Frequency = 4 then freq := 100;
    if Option_Frequency = 5 then freq := 120;
  end;

  if Option_ChangeResolution then
    GR_Display_Set_All(w, h, freq, coldepth);

  GR_Window_Init(nil);
  GR_Window_Set_ShowBorder(not Option_NoBorder);
  GR_Window_Set_ShowIcons(not Option_NoButtons);
  GR_Window_Set_FullScreen(Option_FullScreen);

  if GR_D3D_Init(GR_Window_Get_Handle, 640, 480, Option_Sync <> 0) then
  begin
    GR_D3D_Set_Texture_Interpolation(Option_Interpolate);
    Background_InitTextures;
    Sprite_InitTextures;
    Font_InitTextures;
    GR_D3D_Start_Frame;
    Result := True;
  end;
end;

function PrepareGame: Boolean;
begin
  Result := False;
  Load_DisplayProgress(50, 'Extracting included files');
  if not DataFile_Prepare then
  begin
    Log.LogError('Failed to extract the included files.', 'PrepareGame');
    Exit;
  end;

  Load_DisplayProgress(54, 'Preparing extension pacakges');
  if not Extension_Prepare then
  begin
    Log.LogError('Failed to prepare extension packages.', 'PrepareGame');
    Exit;
  end;

  Load_DisplayProgress(60, 'Preparing constants');
  if not Code_Constant_Prepare then
  begin
    Log.LogError('Failed to define the constants.', 'PrepareGame');
    Exit;
  end;

  Load_DisplayProgress(61, 'Preparing triggers');
  if not Trigger_Prepare then
  begin
    Log.LogError('Failed to compile the triggers.', 'PrepareGame');
    Exit;
  end;

  Load_DisplayProgress(62, 'Compiling scripts');
  if not Script_Prepare then
  begin
    Log.LogError('Failed to compile the scripts.', 'PrepareGame');
    Exit;
  end;

  Load_DisplayProgress(70, 'Compiling time line actions');
  if not TimeLine_Prepare then
  begin
    Log.LogError('Failed to compile the actions in the time lines.', 'PrepareGame');
    Exit;
  end;

  Load_DisplayProgress(72, 'Compiling object actions');
  if not Object_Prepare then
  begin
    Log.LogError('Failed to compile the actions in the objects.', 'PrepareGame');
    Exit;
  end;

  Load_DisplayProgress(80, 'Preparing sounds');
  YYSound_Init;
  if not Sound_Prepare then
  begin
    Log.LogError('Failed to prepare the sounds.', 'PrepareGame');
    Exit;
  end;

  Load_DisplayProgress(90, 'Preparing graphics');
  if not InitGraphics then
  begin
    Log.LogError('Failed to prepare the graphics.', 'PrepareGame');
    Exit;
  end;

  Load_DisplayProgress(95, 'Initialise Input');
  IO_Init;

  Load_DisplayProgress(100, 'Ready');
  Load_DisplayProgress(100, 'Finished done... clear screen');
  GR_Draw_Clear(0);
  Graphics_Flip_SDL;
  Result := True;
  Load_DisplayProgress(100, 'Finished done... Graphics_Flip_SDL');
end;

procedure EndGame;
begin
  DataFile_Remove;
  YYSound_Quit;
  SDL_Quit;
end;

function DoTheWork: Boolean;
var
  sr: TSearchRec;
  dlg: TOpenDialog;
  fname: string;
  forceDebug: Boolean;
  skipNext: Boolean;
begin
  Result := False;
  forceDebug := False;
  fname := '';
  skipNext := False;
  try
    for i := 1 to ParamCount do
    begin
      if skipNext then
      begin
        skipNext := False;
        Continue;
      end;
      s := ParamStr(i);
      if (Length(s) > 0) and (s[1] = '-') then
      begin
        if s = '-YYDir' then
          skipNext := True;
      end
      else if (fname = '') and FileExists(s) then
      begin
        fname := s;
      end;
    end;

    if fname = '' then
    begin
      if FindFirst(ExtractFilePath(File_GetEmbeddedResource('0.bmp')) + '*.g70', faAnyFile, sr) = 0 then
      begin
        fname := File_GetEmbeddedResource(sr.Name);
        FindClose(sr);
      end
      else
      begin
        dlg := TOpenDialog.Create(nil);
        dlg.Filter := 'Game Maker 8.1 Game Files|*.exe;*.g81;*.g80';
        if not dlg.Execute then
        begin
          Log.LogError('Error: Game File does not exist.', 'DoTheWork');
          Exit;
        end;
        fname := dlg.FileName;
        if ExtractFileExt(fname) = '.app' then
        begin
          if FindFirst(fname + '/Contents/Resources/' + '*.g70', faAnyFile, sr) = 0 then
          begin
            SetCurrentDir(ExtractFilePath(fname));
            fname := fname + '/Contents/Resources/' + sr.Name;
            FindClose(sr);
          end;
        end;
      end;
    end;

    SetCurrentDir(ExtractFilePath(ParamStr(0)));
    for i := 1 to ParamCount do
    begin
      s := ParamStr(i);
      if (Length(s) > 0) and (s[1] = '-') then
      begin
        if s = '-YYDir' then
          SetCurrentDir(ParamStr(i + 1));
        if s = '-YYDebug' then
          forceDebug := True;
      end;
    end;

    try
      if not LoadGame(fname) then
        Exit;
    except
      Log.LogError('Failed to load the game data. File seems corrupted.', 'DoTheWork');
      Exit;
    end;

    if not PrepareGame then
      Exit;

    if forceDebug or DebugMode then
      DebugForm.Show
    else
      FreeAndNil(DebugForm);

    Log.LogStatus('About to call Run_Start', 'DoTheWork');
    Run_Start;
    Log.LogStatus('About to call EndGame', 'DoTheWork');
    EndGame;
  except
    on E: Exception do
    begin
      Log.LogError('Unexpected error occured when running the game. Error : ' + E.Message, 'DoTheWork');
      Exit;
    end;
  end;
  Result := True;
end;

begin
  try
    YYSound_SetConfigDir;
    Application.Initialize;
    Application.CreateForm(TErrorForm, ErrorForm);
    Application.CreateForm(TDebugForm, DebugForm);
    DoTheWork;
  except
    on E: Exception do
      Log.LogError(E.ClassName + ': ' + E.Message, 'Main');
  end;
end.
