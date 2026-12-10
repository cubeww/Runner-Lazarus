program YoYo70;

{$mode delphi}
{$pointermath on}

uses
  Windows,
  Interfaces,
  Forms,
  Controls,
  ExtCtrls,
  Graphics,
  SysUtils,
  Classes,
  Dialogs,
  Printer4Lazarus,
  logger,
  // DirectX 8 COM headers
  DirectDraw,
  Direct3D8,
  DirectSound,
  DirectPlay,
  // Core units in original initialization order
  Support_File,
  Option_Main,
  Sound_DirectSound,
  Graphics_Sync,
  Graphics_Support,
  Graphics_Surface,
  Graphics_Draw,
  Particle_Main,
  Particle_Effect,
  Font_Main,
  Graphics_Display,
  Graphics_Window,
  Graphics_Texture,
  Graphics_Direct3D,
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
  Support_Menu,
  Support_MPlay,
  Motion_Grid,
  Motion_Potential,
  // GML built-in function registration units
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

type
  TDwmEnableMMCSSProc = function(fEnableMMCSS: BOOL): HRESULT; stdcall;

  TLogoForm = class(TForm)
  public
    ImgLoad: TImage;
    ImgBack: TImage;
    ImgFront: TImage;
    constructor CreateLogo;
  end;

  TStartupHelper = class
  public
    StartTimer: TTimer;
    EndTimer: TTimer;
    procedure OnStartTimer(Sender: TObject);
    procedure OnEndTimer(Sender: TObject);
  end;

var
  LogoForm: TLogoForm = nil;
  DwmModule: HMODULE = 0;
  StartupHelper: TStartupHelper = nil;

{ TLogoForm }

constructor TLogoForm.CreateLogo;
begin
  inherited CreateNew(nil, 0);
  BorderStyle := bsNone;
  FormStyle := fsStayOnTop;
  Position := poScreenCenter;
  ClientWidth := 320;
  ClientHeight := 240;

  ImgLoad := TImage.Create(Self);
  ImgLoad.Parent := Self;
  ImgLoad.Left := 0;
  ImgLoad.Top := 0;
  ImgLoad.AutoSize := True;

  ImgBack := TImage.Create(Self);
  ImgBack.Parent := Self;
  ImgBack.Left := 10;
  ImgBack.Top := 208;
  ImgBack.Height := 16;
  ImgBack.Width := 300;
  ImgBack.Stretch := True;

  ImgFront := TImage.Create(Self);
  ImgFront.Parent := Self;
  ImgFront.Left := 10;
  ImgFront.Top := 208;
  ImgFront.Height := 16;
  ImgFront.Width := 0;
  ImgFront.Stretch := True;
end;

procedure Load_DisplayProgress(perc: Integer; str: string);
begin
  Log.LogStatus(str, 'Load_DisplayProgress');
  if LogoForm <> nil then
  begin
    if LogoForm.ImgBack.Width > 0 then
      LogoForm.ImgFront.Width := Round((perc / 100.0) * LogoForm.ImgBack.Width);
    LogoForm.Caption := str;
    LogoForm.Update;
    Run_ProcessMessages;
  end;
end;

procedure Load_ShowForm(isDebug: Boolean);
var
  w, h: Integer;
  exStyle: LONG;
  transpCol: TColor;
  useTransp: Boolean;
begin
  if (Option_LoadImage = nil) and (not Option_ShowProgress) then
    Exit;

  if LogoForm = nil then
    LogoForm := TLogoForm.CreateLogo;

  useTransp := False;
  transpCol := 0;
  if Option_LoadImage <> nil then
  begin
    LogoForm.ImgLoad.Picture.Bitmap.Assign(Option_LoadImage);
    w := Option_LoadImage.Width;
    h := Option_LoadImage.Height;
    if Option_LoadTransparent and (w > 0) and (h > 0) then
    begin
      useTransp := True;
      transpCol := LogoForm.ImgLoad.Picture.Bitmap.Canvas.Pixels[0, h - 1];
    end;
    FreeAndNil(Option_LoadImage);
  end
  else
  begin
    w := 320;
    h := 80;
  end;

  if Option_LoadAlpha < 255 then
  begin
    LogoForm.AlphaBlend := True;
    LogoForm.AlphaBlendValue := Byte(Option_LoadAlpha);
  end;

  if useTransp then
  begin
    LogoForm.HandleNeeded;
    exStyle := GetWindowLong(LogoForm.Handle, GWL_EXSTYLE);
    SetWindowLong(LogoForm.Handle, GWL_EXSTYLE, exStyle or WS_EX_LAYERED);
    SetLayeredWindowAttributes(LogoForm.Handle, ColorToRGB(transpCol), Byte(Option_LoadAlpha), LWA_COLORKEY or LWA_ALPHA);
  end;

  if Option_ShowProgress then
  begin
    if Option_BackImage <> nil then
      LogoForm.ImgBack.Picture.Bitmap.Assign(Option_BackImage);
    if Option_FrontImage <> nil then
      LogoForm.ImgFront.Picture.Bitmap.Assign(Option_FrontImage);
  end;
  FreeAndNil(Option_BackImage);
  FreeAndNil(Option_FrontImage);

  LogoForm.ImgBack.Visible := Option_ShowProgress;
  LogoForm.ImgFront.Visible := Option_ShowProgress;
  LogoForm.ImgFront.Stretch := Option_ScaleProgress;

  if w < 100 then w := 320;
  if h < 48 then h := 80;
  LogoForm.ClientWidth := w;
  LogoForm.ClientHeight := h;
  LogoForm.Left := (Screen.Width - LogoForm.Width) div 2;
  LogoForm.Top := (Screen.Height - LogoForm.Height) div 2;

  LogoForm.ImgBack.Left := 10;
  LogoForm.ImgBack.Top := LogoForm.ClientHeight - 32;
  LogoForm.ImgBack.Width := LogoForm.ClientWidth - 20;
  LogoForm.ImgFront.Left := 10;
  LogoForm.ImgFront.Top := LogoForm.ClientHeight - 32;
  LogoForm.ImgFront.Width := 0;

  if isDebug then
    LogoForm.FormStyle := fsNormal;

  Load_DisplayProgress(0, 'Loading');
  LogoForm.Show;
  LogoForm.Update;
  Run_ProcessMessages;
end;

procedure Load_CloseForm;
begin
  if LogoForm <> nil then
  begin
    LogoForm.Close;
    LogoForm.Hide;
    FreeAndNil(LogoForm);
  end;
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
      ShowMessage('Error: Error in extension package data.');
      Exit;
    end;

    Load_DisplayProgress(5, 'Loading triggers');
    if not Trigger_Load(se) then
    begin
      ShowMessage('Error: Error in trigger data.');
      Exit;
    end;

    Load_DisplayProgress(6, 'Loading constants');
    if not Constant_Load(se) then
    begin
      ShowMessage('Error: Error in constant data.');
      Exit;
    end;

    Load_DisplayProgress(7, 'Loading sounds');
    if not Sound_Load(se) then
    begin
      ShowMessage('Error: Error in sound data.');
      Exit;
    end;

    Load_DisplayProgress(10, 'Loading sprites');
    if not Sprite_Load(se) then
    begin
      ShowMessage('Error: Error in sprite data.');
      Exit;
    end;

    Load_DisplayProgress(23, 'Loading backgrounds');
    if not Background_Load(se) then
    begin
      ShowMessage('Error: Error in background data.');
      Exit;
    end;

    Load_DisplayProgress(30, 'Loading paths');
    if not Path_Load(se) then
    begin
      ShowMessage('Error: Error in path data.');
      Exit;
    end;

    Load_DisplayProgress(32, 'Loading scripts');
    if not Script_Load(se) then
    begin
      ShowMessage('Error: Error in script data.');
      Exit;
    end;

    Load_DisplayProgress(34, 'Loading fonts');
    if not Font_Load(se) then
    begin
      ShowMessage('Error: Error in font data.');
      Exit;
    end;

    Load_DisplayProgress(36, 'Loading time lines');
    if not TimeLine_Load(se) then
    begin
      ShowMessage('Error: Error in time line data.');
      Exit;
    end;

    Load_DisplayProgress(38, 'Loading objects');
    if not Object_Load(se) then
    begin
      ShowMessage('Error: Error in object data.');
      Exit;
    end;

    Load_DisplayProgress(40, 'Loading rooms');
    if not Room_Load(se) then
    begin
      ShowMessage('Error: Error in room data.');
      Exit;
    end;

    Load_DisplayProgress(43, 'Loading included files');
    if not DataFile_Load(se) then
    begin
      ShowMessage('Error: Error in included file data.');
      Exit;
    end;

    Load_DisplayProgress(45, 'Loading help');
    if not Help_Load(se) then
    begin
      ShowMessage('Error: Error in help data.');
      Exit;
    end;

    Load_DisplayProgress(47, 'Loading library init code');
    if not Library_Load_InitCode(se) then
    begin
      ShowMessage('Error: Error in library init code.');
      Exit;
    end;

    Load_DisplayProgress(49, 'Loading room order');
    if not Room_LoadOrder(se) then
    begin
      ShowMessage('Error: Error in room order data.');
      Exit;
    end;

    Result := True;
  finally
    se.Free;
  end;
end;

function LoadGameData(str: CStream): Boolean;
var
  ver: Integer;
  dllName, dllPath: string;
  memstr: CStream;
begin
  Result := False;
  ver := str.ReadInteger;
  if (ver <> 810) and (ver <> 800) then
  begin
    Log.LogError('Error: Wrong version number (' + IntToStr(ver) + ').', 'LoadGameData');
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
    Log.LogError('Error: Error in options data.', 'LoadGameData');
    Exit;
  end;

  Load_DisplayProgress(1, 'Reading data');
  Load_ShowForm(DebugMode);

  // Extract embedded D3DX8 helper DLL into temp directory and load it (with pure-Pascal fallback)
  dllName := str.ReadString;
  memstr := str.ReadStreamC;
  try
    if (dllName <> '') and (memstr.Size > 0) then
    begin
      dllPath := File_TempDir + '\' + dllName;
      try
        memstr.SaveToFile(dllPath);
        LoadD3DX8DLL(dllPath);
      except
        // Fall back gracefully to pure-Pascal D3DX math/texture routines
      end;
    end;
  finally
    memstr.Free;
  end;

  Result := LoadActualGame(str);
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

  // Official GM 8.1 runner scans from offset 3800004; fall back to 0 for smaller stubs / raw archives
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
      PLongWord(p + pos + 16)^ := PLongWord(p + pos + 16)^ xor xorKey;
    end;
    Inc(pos);
  end;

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
    Log.LogError('Unable to load Game File: ' + fname, 'LoadGame');
    Exit;
  end;

  Application.Title := ChangeFileExt(ExtractFileName(fname), '');
  Log.LogStatus('Loading Game File: ' + fname, 'LoadGame');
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

procedure SetPriority;
var
  hThread: THandle;
begin
  hThread := GetCurrentThread;
  if Option_Priority = 1 then
    SetThreadPriority(hThread, THREAD_PRIORITY_ABOVE_NORMAL)
  else if Option_Priority = 2 then
  begin
    SetPriorityClass(GetCurrentProcess, HIGH_PRIORITY_CLASS);
    SetThreadPriority(hThread, THREAD_PRIORITY_HIGHEST);
  end;
end;

procedure EnableDwmMMCSS;
var
  proc: TDwmEnableMMCSSProc;
begin
  if DwmModule = 0 then
    DwmModule := LoadLibraryW('dwmapi.dll');
  if DwmModule >= 32 then
  begin
    @proc := GetProcAddress(DwmModule, 'DwmEnableMMCSS');
    if Assigned(proc) then
      proc(True);
  end;
end;

function InitGraphics: Boolean;
var
  coldepth, w, h, freq: Integer;
  doChange: Boolean;
begin
  EnableDwmMMCSS;
  Result := False;
  coldepth := -1;
  w := -1;
  h := -1;
  freq := -1;
  doChange := Option_ChangeResolution;

  if doChange then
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

  if (coldepth = -1) and (GR_Display_Get_ColorDepth <> 16) and (GR_Display_Get_ColorDepth <> 32) then
  begin
    if MessageDlg('This game requires 16-bit or 32-bit color mode. Switch to 16-bit color mode?',
                  mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
      Exit;
    coldepth := 16;
    doChange := True;
  end;

  if doChange then
    GR_Display_Set_All(w, h, freq, coldepth);

  GR_Window_Init(RunnerForm);
  GR_Window_Set_Region_Size(8, 8, True);
  GR_Window_Set_Region_Scale(Option_Scale / 100.0, True);
  GR_Window_Set_Sizeable(Option_Sizeable);
  GR_Window_Set_StayOnTop(Option_StayOnTop);
  GR_Window_Set_Color(Option_WindowColor);
  GR_Window_Set_ShowBorder(not Option_NoBorder);
  GR_Window_Set_ShowIcons(not Option_NoButtons);
  GR_Window_Set_FullScreen(Option_FullScreen);

  Log.LogStatus('Init_Graphics :: GR_D3D_Init', 'InitGraphics');
  if GR_D3D_Init(HWND(GR_Window_Get_Handle), 640, 480, Option_Sync) then
  begin
    GR_D3D_Set_Texture_Interpolation(Option_Interpolate);
    Log.LogStatus('Init_Graphics :: Background_InitTextures', 'InitGraphics');
    Background_InitTextures;
    Log.LogStatus('Init_Graphics :: Sprite_InitTextures', 'InitGraphics');
    Sprite_InitTextures;
    Log.LogStatus('Init_Graphics :: Font_InitTextures', 'InitGraphics');
    Font_InitTextures;
    Log.LogStatus('Init_Graphics :: GR_D3D_Start_Frame', 'InitGraphics');
    GR_D3D_Start_Frame;
    Result := True;
    Log.LogStatus('Init_Graphics :: Finished', 'InitGraphics');
  end;
end;

function PrepareGame: Boolean;
begin
  Result := False;
  SetPriority;

  Load_DisplayProgress(50, 'Extracting included files');
  if not DataFile_Prepare then
  begin
    ShowMessage('Failed to extract the included files.');
    Exit;
  end;

  Load_DisplayProgress(55, 'Preparing extension packages');
  if not Extension_Prepare then
  begin
    ShowMessage('Failed to prepare extension packages.');
    Exit;
  end;

  Load_DisplayProgress(60, 'Preparing constants');
  if not Code_Constant_Prepare then
  begin
    ShowMessage('Failed to define the constants.');
    Exit;
  end;

  Load_DisplayProgress(61, 'Preparing triggers');
  if not Trigger_Prepare then
  begin
    ShowMessage('Failed to compile the triggers.');
    Exit;
  end;

  Load_DisplayProgress(62, 'Compiling scripts');
  if not Script_Prepare then
  begin
    ShowMessage('Failed to compile the scripts.');
    Exit;
  end;

  Load_DisplayProgress(70, 'Compiling time line actions');
  if not TimeLine_Prepare then
  begin
    ShowMessage('Failed to compile the actions in the time lines.');
    Exit;
  end;

  Load_DisplayProgress(72, 'Compiling object actions');
  if not Object_Prepare then
  begin
    ShowMessage('Failed to compile the actions in the objects.');
    Exit;
  end;

  Load_DisplayProgress(80, 'Preparing sounds');
  DS_Init(RunnerForm.Handle, Sound_Number);
  if not Sound_Prepare then
  begin
    ShowMessage('Failed to prepare the sounds.');
    Exit;
  end;

  Load_DisplayProgress(90, 'Preparing graphics');
  if not InitGraphics then
  begin
    DS_Close;
    Exit;
  end;

  IO_Init(RunnerForm);
  Load_DisplayProgress(100, 'Ready');
  Load_CloseForm;
  Result := True;
end;

procedure CleanupGame;
begin
  UnloadD3DX8DLL;
  GR_D3D_Finish;
  DS_Close;
  DataFile_Remove;
  GR_Display_Reset;
  if DwmModule <> 0 then
  begin
    FreeLibrary(DwmModule);
    DwmModule := 0;
  end;
end;

function CheckSelfContainsGame: Boolean;
var
  str: CStream;
begin
  Result := False;
  str := CStream.Create;
  try
    try
      CStream.InitFastCRC;
      str.LoadFromFile(Application.ExeName);
      Result := LocateAndDecryptGM81(str);
    except
      Result := False;
    end;
  finally
    str.Free;
  end;
end;

function DoTheWork: Boolean;
var
  dlg: TOpenDialog;
  fname, s: string;
  forceDebug, skipNext: Boolean;
  i: Integer;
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
          skipNext := True
        else if s = '-YYDebug' then
          forceDebug := True;
      end
      else if (fname = '') and FileExists(s) then
        fname := s;
    end;

    // If no external game file was passed, check if this executable itself embeds a GM 8.1 WAD
    if (fname = '') and CheckSelfContainsGame then
      fname := Application.ExeName;

    if fname = '' then
    begin
      dlg := TOpenDialog.Create(nil);
      try
        dlg.Filter := 'Game Maker 8.1 Game Files|*.exe;*.g81;*.g80|All Files|*.*';
        if not dlg.Execute then
        begin
          Log.LogError('Error: Game File does not exist.', 'DoTheWork');
          Exit;
        end;
        fname := dlg.FileName;
      finally
        dlg.Free;
      end;
    end;

    SetCurrentDir(ExtractFilePath(fname));
    for i := 1 to ParamCount do
    begin
      s := ParamStr(i);
      if (s = '-YYDir') and (i < ParamCount) then
        SetCurrentDir(ParamStr(i + 1))
      else if s = '-YYDebug' then
        forceDebug := True;
    end;

    try
      if not LoadGame(fname) then
      begin
        Load_CloseForm;
        Exit;
      end;
    except
      Load_CloseForm;
      ShowMessage('Failed to load the game data. File seems corrupted.');
      Exit;
    end;

    if not PrepareGame then
    begin
      Load_CloseForm;
      Exit;
    end;

    if forceDebug or DebugMode then
    begin
      DebugMode := True;
      DebugForm.Show;
    end
    else
      FreeAndNil(DebugForm);

    Run_Start;
    Result := True;
  except
    on E: Exception do
    begin
      Load_CloseForm;
      Log.LogError('Unexpected error occurred when running the game. Error: ' + E.Message, 'DoTheWork');
      Exit;
    end;
  end;
end;

{ TStartupHelper }

procedure TStartupHelper.OnStartTimer(Sender: TObject);
begin
  StartTimer.Enabled := False;
  RunnerForm.Visible := False;
  if DoTheWork then
  begin
    if DebugMode and Run_Running then
    begin
      EndTimer.Enabled := True;
      Exit;
    end;
    CleanupGame;
    RunnerForm.Hide;
  end;
  Application.Terminate;
end;

procedure TStartupHelper.OnEndTimer(Sender: TObject);
begin
  if not Run_Running then
  begin
    EndTimer.Enabled := False;
    CleanupGame;
    RunnerForm.Hide;
    Application.Terminate;
  end;
end;

begin
  try
    Application.Initialize;
    Application.ShowMainForm := False;
    Application.CreateForm(TRunnerForm, RunnerForm);
    RunnerForm.Caption := 'Game Maker';
    RunnerForm.Width := 640;
    RunnerForm.Height := 480;
    RunnerForm.Position := poScreenCenter;
    RunnerForm.Color := clBlack;

    Application.CreateForm(TErrorForm, ErrorForm);
    Application.CreateForm(TDebugForm, DebugForm);

    StartupHelper := TStartupHelper.Create;
    StartupHelper.StartTimer := TTimer.Create(RunnerForm);
    StartupHelper.StartTimer.Interval := 10;
    StartupHelper.StartTimer.OnTimer := StartupHelper.OnStartTimer;
    StartupHelper.StartTimer.Enabled := True;

    StartupHelper.EndTimer := TTimer.Create(RunnerForm);
    StartupHelper.EndTimer.Interval := 100;
    StartupHelper.EndTimer.OnTimer := StartupHelper.OnEndTimer;
    StartupHelper.EndTimer.Enabled := False;

    Application.Run;
    FreeAndNil(StartupHelper);
  except
    on E: Exception do
      Log.LogError(E.ClassName + ': ' + E.Message, 'Main');
  end;
end.
