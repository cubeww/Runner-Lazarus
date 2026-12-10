unit Function_Interaction;

{$mode delphi}

interface

procedure InitInteractionFunctions;

implementation

uses
  Windows, MMSystem, SysUtils, Graphics, Dialogs,
  Code_Main, Code_Function, Code_Error,
  Instance_Class, Sprite_Class, Sprite_Main, Background_Class, Background_Main,
  Help_Main, IO_Main, Graphics_Text,
  Support_Various, Support_Message, Support_Menu,
  Run_Global, Run_Main, Run_Score;

function F_SplashSetCaption(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_Caption := args[0].str;
end;

function F_SplashSetFullscreen(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_Fullscreen := args[0].val >= 0.5;
end;

function F_SplashSetSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_Width := Round(args[0].val);
  Splash_Height := Round(args[1].val);
end;

function F_SplashSetPosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_X := Round(args[0].val);
  Splash_Y := Round(args[1].val);
end;

function F_SplashSetCloseButton(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_CloseButton := Round(args[0].val) >= 0.5;
end;

function F_SplashSetAdapt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_Adapt := args[0].val >= 0.5;
end;

function F_SplashSetBorder(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_Border := args[0].val >= 0.5;
end;

function F_SplashSetTop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_Top := args[0].val >= 0.5;
end;

function F_SplashSetColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_Color := TColor(Round(args[0].val));
end;

function F_SplashSetMain(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_Main := args[0].val >= 0.5;
end;

function F_SplashSetScale(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_Scale := args[0].val;
end;

function F_SplashSetCursor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_Cursor := args[0].val >= 0.5;
end;

function F_SplashSetInterrupt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_Interrupt := args[0].val >= 0.5;
end;

function F_SplashSetStopKey(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_StopKey := args[0].val >= 0.5;
end;

function F_SplashSetStopMouse(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_StopMouse := args[0].val >= 0.5;
end;

function F_SplashShowVideo(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if not Splash_ShowVideo(args[0].str, Round(args[1].val) >= 0.5) then
    Error_Show_Action('Video file not found (or name too long).', False);
  IO_Clear;
end;

function F_SplashShowImage(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if not Splash_ShowImage(args[0].str, Round(args[1].val)) then
    Error_Show_Action('Image file not found.', False);
  IO_Clear;
end;

function F_SplashShowText(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if not Splash_ShowText(args[0].str, Round(args[1].val)) then
    Error_Show_Action('Text file not found.', False);
  IO_Clear;
end;

function F_SplashShowWeb(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if not Splash_ShowWeb(args[0].str, Round(args[1].val)) then
    Error_Show_Action('Web page not found.', False);
  IO_Clear;
end;

function F_ShowImage(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_Fullscreen := Round(args[1].val) > 0;
  Splash_Main := not Splash_Fullscreen;
  if not Splash_ShowImage(args[0].str, Round(args[2].val)) then
    Error_Show_Action('Image file not found.', False);
  IO_Clear;
end;

function F_ShowVideo(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_Fullscreen := Round(args[1].val) > 0;
  Splash_Main := not Splash_Fullscreen;
  if not Splash_ShowVideo(args[0].str, Round(args[2].val) > 0) then
    Error_Show_Action('Video file not found (or name too long).', False);
  IO_Clear;
end;

function F_ShowText(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Splash_Fullscreen := Round(args[1].val) > 0;
  Splash_Main := not Splash_Fullscreen;
  Splash_Color := TColor(Round(args[2].val));
  if not Splash_ShowText(args[0].str, Round(args[3].val)) then
    Error_Show_Action('Text file not found.', False);
  IO_Clear;
end;

function F_ShowMessage(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Message_ShowMessage(String_Replace_Hash(RValueToString(args[0])), '', 'OK', '');
  IO_Clear;
end;

function F_ShowQuestion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 1.0;
  Result.val := Ord(Message_ShowMessage(String_Replace_Hash(RValueToString(args[0])), 'Yes', '', 'No') = 1);
  IO_Clear;
end;

function F_ShowError(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Error_Show_Action(args[0].str, args[1].val >= 0.5);
end;

function F_ShowInfo(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Help_Show;
  IO_Clear;
end;

function F_LoadInfo(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fname: string;
begin
  fname := args[0].str;
  fname := StringReplace(fname, '\', PathDelim, [rfReplaceAll]);
  fname := ExpandFileName(fname);
  Result.kind := VALUE_REAL;
  Result.val := Ord(Help_LoadFile(fname));
end;

function F_HighscoreShow(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Highscore_Show(Round(args[0].val));
  IO_Clear;
end;

function F_HighscoreSetStrings(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Highscore_Caption := args[0].str;
  Highscore_Nobody := args[1].str;
  Highscore_Esc := args[2].str;
end;

function F_HighscoreSetColors(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Highscore_BackColor := Round(args[0].val);
  Highscore_Color1 := Round(args[1].val);
  Highscore_Color2 := Round(args[2].val);
end;

function F_HighscoreSetFont(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Highscore_FontName := args[0].str;
  Highscore_FontSize := Round(args[1].val);
  case Round(args[2].val) of
    0: Highscore_FontStyle := [];
    1: Highscore_FontStyle := [fsBold];
    2: Highscore_FontStyle := [fsItalic];
    3: Highscore_FontStyle := [fsBold, fsItalic];
  end;
end;

function F_HighscoreSetBorder(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Highscore_Border := args[0].val >= 0.5;
end;

function F_HighscoreSetBackground(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Highscore_Background := Round(args[0].val);
end;

function F_HighscoreShowExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Highscore_Background := Round(args[1].val);
  Highscore_Border := args[2].val >= 0.5;
  Highscore_Color1 := Round(args[3].val);
  Highscore_Color2 := Round(args[4].val);
  Highscore_FontName := args[5].str;
  Highscore_FontSize := Round(args[6].val);
  Highscore_Show(Round(args[0].val));
  IO_Clear;
end;

function F_HighscoreClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Highscore_Clear;
end;

function F_HighscoreAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Highscore_Add(args[0].str, Round(args[1].val));
end;

function F_HighscoreValue(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Highscore_Value(Round(args[0].val));
end;

function F_HighscoreName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := Highscore_Name(Round(args[0].val));
end;

function F_HighscoreAddCurrent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  nm: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Highscore_Value(10) <= Score then
  begin
    nm := Message_ShowInput('You reached a place in the highscore table.'#13'Please provide your name.', 'player');
    Highscore_Add(nm, Score);
    IO_Clear;
  end;
end;

function F_DrawHighscore(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  x, y, w, dy, i, tw: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  x := Round(args[0].val);
  y := Round(args[1].val);
  w := Round(args[2].val - args[0].val);
  dy := Round((args[3].val - args[1].val) / 10.0);
  for i := 1 to 10 do
  begin
    GR_Text_Draw(x, y + dy * (i - 1), Highscore_Name(i), -1, -1);
    tw := GR_Text_Width(IntToStr(Highscore_Value(i)), -1, -1);
    GR_Text_Draw(x + w - tw, y + dy * (i - 1), IntToStr(Highscore_Value(i)), -1, -1);
  end;
end;

function F_ShowMessageExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Result.val := Message_ShowMessage(String_Replace_Hash(RValueToString(args[0])), args[1].str, args[2].str, args[3].str);
  IO_Clear;
end;

function F_MessageBackground(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  bmp: TBitmap;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  bmp := nil;
  ind := Round(args[0].val);
  if Background_Exists(ind) then
    bmp := Background_Data(ind).GetBitmap24;
  if bmp = nil then
  begin
    Error_Show_Action('Trying to set a non-existing message background', False);
    Exit;
  end;
  Message_Background(bmp, False);
  bmp.Free;
end;

function F_MessageButton(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  bmp1, bmp2, bmp3: TBitmap;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to set a non-existing message button', False);
    Exit;
  end;
  bmp1 := Sprite_Data(ind).GetBitmap24(0);
  bmp2 := Sprite_Data(ind).GetBitmap24(1);
  if bmp2 = nil then
  begin
    bmp2 := TBitmap.Create;
    bmp2.Assign(bmp1);
  end;
  bmp3 := Sprite_Data(ind).GetBitmap24(2);
  if bmp3 = nil then
  begin
    bmp3 := TBitmap.Create;
    bmp3.Assign(bmp2);
  end;
  Message_Buttons(bmp1, bmp2, bmp3, False);
  bmp1.Free;
  bmp2.Free;
  bmp3.Free;
end;

function F_MessageTextFont(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  f: TFont;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  f := TFont.Create;
  if Message_GetTextFont <> nil then
    f.Assign(Message_GetTextFont);
  if args[0].str <> '' then
    f.Name := args[0].str;
  if args[1].val >= 0.0 then
    f.Size := Round(args[1].val);
  if args[2].val >= 0.0 then
    f.Color := Round(args[2].val);
  case Round(args[3].val) of
    0: f.Style := [];
    1: f.Style := [fsBold];
    2: f.Style := [fsItalic];
    3: f.Style := [fsBold, fsItalic];
  end;
  Message_TextFont(f);
  f.Free;
end;

function F_MessageButtonFont(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  f: TFont;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  f := TFont.Create;
  if args[0].str <> '' then
    f.Name := args[0].str;
  if args[1].val >= 0.0 then
    f.Size := Round(args[1].val);
  if args[2].val >= 0.0 then
    f.Color := Round(args[2].val);
  case Round(args[3].val) of
    0: f.Style := [];
    1: f.Style := [fsBold];
    2: f.Style := [fsItalic];
    3: f.Style := [fsBold, fsItalic];
  end;
  Message_ButtonFont(f);
  f.Free;
end;

function F_MessageInputFont(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  f: TFont;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  f := TFont.Create;
  if args[0].str <> '' then
    f.Name := args[0].str;
  if args[1].val >= 0.0 then
    f.Size := Round(args[1].val);
  if args[2].val >= 0.0 then
    f.Color := Round(args[2].val);
  case Round(args[3].val) of
    0: f.Style := [];
    1: f.Style := [fsBold];
    2: f.Style := [fsItalic];
    3: f.Style := [fsBold, fsItalic];
  end;
  Message_InputFont(f);
  f.Free;
end;

function F_MessageTextCharset(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Message_TextCharset(Round(args[0].val), Round(args[1].val));
end;

function F_MessageAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Message_Alpha(args[0].val);
end;

function F_MessageMouseColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Message_MouseColor(Round(args[0].val));
end;

function F_MessageInputColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Message_InputColor(Round(args[0].val));
end;

function F_MessagePosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Message_Position(Round(args[0].val), Round(args[1].val));
end;

function F_MessageSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Message_FixedSize(Round(args[0].val), Round(args[1].val));
end;

function F_MessageCaption(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Message_Border(args[0].val >= 0.5);
  Message_Caption(args[1].str);
end;

function F_ShowMenu(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Support_PopupMenu(args[0].str);
  if Result.val < 0.0 then
    Result.val := args[1].val;
  IO_Clear;
end;

function F_ShowMenuPos(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Support_PopupMenuPos(Round(args[0].val), Round(args[1].val), args[2].str);
  if Result.val < 0.0 then
    Result.val := args[3].val;
  IO_Clear;
end;

function F_GetInteger(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  msg, res: string;
begin
  msg := String_Replace_Hash(args[0].str);
  Result.kind := VALUE_REAL;
  res := Message_ShowInput(msg, IntToStr(Round(args[1].val)));
  try
    Result.val := StrToInt(res);
  except
    Result.val := Round(args[1].val);
  end;
  IO_Clear;
end;

function F_GetString(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  msg: string;
begin
  msg := String_Replace_Hash(args[0].str);
  Result.kind := VALUE_STRING;
  Result.str := Message_ShowInput(msg, args[1].str);
  IO_Clear;
end;

function F_GetColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  dlg: TColorDialog;
begin
  dlg := TColorDialog.Create(nil);
  dlg.Color := Round(args[0].val);
  Result.kind := VALUE_REAL;
  if dlg.Execute then
    Result.val := dlg.Color
  else
    Result.val := -1.0;
  dlg.Free;
  IO_Clear;
end;

function F_GetOpenFileName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  curdir: string;
  dlg: TOpenDialog;
begin
  curdir := GetCurrentDir;
  dlg := TOpenDialog.Create(nil);
  dlg.InitialDir := curdir;
  dlg.Filter := args[0].str;
  dlg.FileName := StringReplace(args[1].str, '\', PathDelim, [rfReplaceAll]);
  Result.kind := VALUE_STRING;
  if dlg.Execute then
    Result.str := dlg.FileName
  else
    Result.str := '';
  dlg.Free;
  SetCurrentDir(curdir);
  IO_Clear;
end;

function F_GetSaveFileName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  curdir: string;
  dlg: TSaveDialog;
begin
  curdir := GetCurrentDir;
  dlg := TSaveDialog.Create(nil);
  dlg.InitialDir := curdir;
  dlg.Filter := args[0].str;
  dlg.FileName := StringReplace(args[1].str, '\', PathDelim, [rfReplaceAll]);
  Result.kind := VALUE_STRING;
  if dlg.Execute then
    Result.str := dlg.FileName
  else
    Result.str := '';
  dlg.Free;
  SetCurrentDir(curdir);
  IO_Clear;
end;

function F_GetDirectory(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  curdir: string;
begin
  curdir := GetCurrentDir;
  Result.kind := VALUE_STRING;
  Result.str := StringReplace(args[0].str, '\', PathDelim, [rfReplaceAll]);
  if not SelectDirectory(Result.str, [], 0) then
    Result.str := '';
  SetCurrentDir(curdir);
  IO_Clear;
end;

function F_GetDirectoryAlt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  curdir, dir: string;
begin
  curdir := GetCurrentDir;
  dir := '';
  Result.kind := VALUE_STRING;
  Result.str := '';
  if SelectDirectory(
    StringReplace(args[0].str, '\', PathDelim, [rfReplaceAll]),
    StringReplace(args[1].str, '\', PathDelim, [rfReplaceAll]),
    dir) then
    Result.str := dir;
  SetCurrentDir(curdir);
  IO_Clear;
end;

function F_KeyboardGetNumlock(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(GetKeyState(VK_NUMLOCK) > 0);
end;

function F_KeyboardSetNumlock(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ks: SmallInt;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ks := GetKeyState(VK_NUMLOCK);
  if ((ks > 0) and (args[0].val < 0.5)) or ((ks <= 0) and (args[0].val >= 0.5)) then
  begin
    keybd_event(VK_NUMLOCK, 0, 0, 0);
    keybd_event(VK_NUMLOCK, 0, KEYEVENTF_KEYUP, 0);
  end;
end;

function F_KeyboardKeyPress(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  keybd_event(Byte(Round(args[0].val)), 0, 0, 0);
end;

function F_KeyboardKeyRelease(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  keybd_event(Byte(Round(args[0].val)), 0, KEYEVENTF_KEYUP, 0);
end;

function F_KeyboardSetMap(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  IO_KeyMap_Set(Round(args[0].val), Round(args[1].val));
end;

function F_KeyboardGetMap(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := IO_KeyMap_Get(Round(args[0].val));
end;

function F_KeyboardUnsetMap(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  IO_KeyMap_Clear;
end;

function F_CheckKey(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  k, i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  k := Round(args[0].val);
  if k = 0 then
  begin
    Result.val := 1.0;
    for i := 0 to 255 do
      if IO_Key_Down(i) then
        Result.val := 0.0;
  end
  else if k = 1 then
  begin
    Result.val := 0.0;
    for i := 0 to 255 do
      if IO_Key_Down(i) then
        Result.val := 1.0;
  end
  else if (k >= 0) and (k <= 255) then
    Result.val := Ord(IO_Key_Down(k));
end;

function F_CheckKeyPressed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  k, i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  k := Round(args[0].val);
  if k = 0 then
  begin
    Result.val := 1.0;
    for i := 0 to 255 do
      if IO_Key_Pressed(i) then
        Result.val := 0.0;
  end
  else if k = 1 then
  begin
    Result.val := 0.0;
    for i := 0 to 255 do
      if IO_Key_Pressed(i) then
        Result.val := 1.0;
  end
  else if (k >= 0) and (k <= 255) then
    Result.val := Ord(IO_Key_Pressed(k));
end;

function F_CheckKeyReleased(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  k, i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  k := Round(args[0].val);
  if k = 0 then
  begin
    Result.val := 1.0;
    for i := 0 to 255 do
      if IO_Key_Released(i) then
        Result.val := 0.0;
  end
  else if k = 1 then
  begin
    Result.val := 0.0;
    for i := 0 to 255 do
      if IO_Key_Released(i) then
        Result.val := 1.0;
  end
  else if (k >= 0) and (k <= 255) then
    Result.val := Ord(IO_Key_Released(k));
end;

function F_CheckKeyDirect(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(GetAsyncKeyState(Round(args[0].val)) <> 0);
end;

function F_CheckMouseButton(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  b, i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  b := Round(args[0].val);
  case b of
    -1:
      begin
        Result.val := 0.0;
        for i := 1 to 3 do
          if IO_Button_Down(i) then
            Result.val := 1.0;
      end;
    0:
      begin
        Result.val := 1.0;
        for i := 1 to 3 do
          if IO_Button_Down(i) then
            Result.val := 0.0;
      end;
    1: Result.val := Ord(IO_Button_Down(1));
    2: Result.val := Ord(IO_Button_Down(2));
    3: Result.val := Ord(IO_Button_Down(3));
  end;
end;

function F_CheckMouseButtonPressed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  b, i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  b := Round(args[0].val);
  case b of
    -1:
      begin
        Result.val := 0.0;
        for i := 1 to 3 do
          if IO_Button_Pressed(i) then
            Result.val := 1.0;
      end;
    0:
      begin
        Result.val := 1.0;
        for i := 1 to 3 do
          if IO_Button_Pressed(i) then
            Result.val := 0.0;
      end;
    1: Result.val := Ord(IO_Button_Pressed(1));
    2: Result.val := Ord(IO_Button_Pressed(2));
    3: Result.val := Ord(IO_Button_Pressed(3));
  end;
end;

function F_CheckMouseButtonReleased(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  b, i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  b := Round(args[0].val);
  case b of
    -1:
      begin
        Result.val := 0.0;
        for i := 1 to 3 do
          if IO_Button_Released(i) then
            Result.val := 1.0;
      end;
    0:
      begin
        Result.val := 1.0;
        for i := 1 to 3 do
          if IO_Button_Released(i) then
            Result.val := 0.0;
      end;
    1: Result.val := Ord(IO_Button_Released(1));
    2: Result.val := Ord(IO_Button_Released(2));
    3: Result.val := Ord(IO_Button_Released(3));
  end;
end;

function F_MouseWheelUp(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(IO_Wheel_Up);
end;

function F_MouseWheelDown(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(IO_Wheel_Down);
end;

function F_JoystickExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  id: UINT;
  ji: TJoyInfo;
begin
  if args[0].val = 2.0 then id := JOYSTICKID2 else id := JOYSTICKID1;
  FillChar(ji, SizeOf(ji), 0);
  Result.kind := VALUE_REAL;
  Result.val := Ord(joyGetPos(id, @ji) = JOYERR_NOERROR);
end;

function F_JoystickDirection(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  id: UINT;
  ji: TJoyInfo;
  row, dir: Integer;
begin
  if args[0].val = 2.0 then id := JOYSTICKID2 else id := JOYSTICKID1;
  FillChar(ji, SizeOf(ji), 0);
  Result.kind := VALUE_REAL;
  Result.val := 101.0;
  if joyGetPos(id, @ji) = JOYERR_NOERROR then
  begin
    if ji.wYpos < $4E20 then
      row := 6
    else if ji.wYpos <= $ABE0 then
      row := 3
    else
      row := 0;

    if ji.wXpos < $4E20 then
      dir := row + 1
    else if ji.wXpos <= $ABE0 then
      dir := row + 2
    else
      dir := row + 3;

    Result.val := dir + 96;
  end;
end;

function F_JoystickName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  id: UINT;
  jc: TJoyCapsW;
begin
  if args[0].val = 2.0 then id := JOYSTICKID2 else id := JOYSTICKID1;
  FillChar(jc, SizeOf(jc), 0);
  Result.kind := VALUE_STRING;
  Result.str := '';
  if joyGetDevCapsW(id, @jc, SizeOf(jc)) = JOYERR_NOERROR then
    Result.str := UTF8Encode(WideString(PWideChar(@jc.szPname[0])));
end;

function F_JoystickAxes(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  id: UINT;
  jc: TJoyCapsW;
begin
  if args[0].val = 2.0 then id := JOYSTICKID2 else id := JOYSTICKID1;
  FillChar(jc, SizeOf(jc), 0);
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if joyGetDevCapsW(id, @jc, SizeOf(jc)) = JOYERR_NOERROR then
    Result.val := jc.wNumAxes;
end;

function F_JoystickButtons(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  id: UINT;
  jc: TJoyCapsW;
begin
  if args[0].val = 2.0 then id := JOYSTICKID2 else id := JOYSTICKID1;
  FillChar(jc, SizeOf(jc), 0);
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if joyGetDevCapsW(id, @jc, SizeOf(jc)) = JOYERR_NOERROR then
    Result.val := jc.wNumButtons;
end;

function F_JoystickHasPOV(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  id: UINT;
  jc: TJoyCapsW;
begin
  if args[0].val = 2.0 then id := JOYSTICKID2 else id := JOYSTICKID1;
  FillChar(jc, SizeOf(jc), 0);
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if joyGetDevCapsW(id, @jc, SizeOf(jc)) = JOYERR_NOERROR then
    Result.val := Ord((jc.wCaps and JOYCAPS_HASPOV) <> 0);
end;

function F_JoystickCheckButton(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  id: UINT;
  ji: TJoyInfoEx;
  btn: Integer;
begin
  if args[0].val = 2.0 then id := JOYSTICKID2 else id := JOYSTICKID1;
  FillChar(ji, SizeOf(ji), 0);
  ji.dwSize := SizeOf(ji);
  ji.dwFlags := JOY_RETURNBUTTONS;
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if joyGetPosEx(id, @ji) = JOYERR_NOERROR then
  begin
    btn := Round(args[1].val);
    if (btn >= 1) and (btn <= 32) then
      Result.val := Ord((ji.wButtons and (DWORD(1) shl (btn - 1))) <> 0);
  end;
end;

function F_JoystickXPos(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  id: UINT;
  ji: TJoyInfoEx;
begin
  if args[0].val = 2.0 then id := JOYSTICKID2 else id := JOYSTICKID1;
  FillChar(ji, SizeOf(ji), 0);
  ji.dwSize := SizeOf(ji);
  ji.dwFlags := JOY_RETURNX;
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if joyGetPosEx(id, @ji) = JOYERR_NOERROR then
    Result.val := ji.wXpos / 32767.0 - 1.0;
end;

function F_JoystickYPos(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  id: UINT;
  ji: TJoyInfoEx;
begin
  if args[0].val = 2.0 then id := JOYSTICKID2 else id := JOYSTICKID1;
  FillChar(ji, SizeOf(ji), 0);
  ji.dwSize := SizeOf(ji);
  ji.dwFlags := JOY_RETURNY;
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if joyGetPosEx(id, @ji) = JOYERR_NOERROR then
    Result.val := ji.wYpos / 32767.0 - 1.0;
end;

function F_JoystickZPos(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  id: UINT;
  ji: TJoyInfoEx;
begin
  if args[0].val = 2.0 then id := JOYSTICKID2 else id := JOYSTICKID1;
  FillChar(ji, SizeOf(ji), 0);
  ji.dwSize := SizeOf(ji);
  ji.dwFlags := JOY_RETURNZ;
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if joyGetPosEx(id, @ji) = JOYERR_NOERROR then
    Result.val := ji.wZpos / 32767.0 - 1.0;
end;

function F_JoystickRPos(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  id: UINT;
  ji: TJoyInfoEx;
begin
  if args[0].val = 2.0 then id := JOYSTICKID2 else id := JOYSTICKID1;
  FillChar(ji, SizeOf(ji), 0);
  ji.dwSize := SizeOf(ji);
  ji.dwFlags := JOY_RETURNR;
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if joyGetPosEx(id, @ji) = JOYERR_NOERROR then
    Result.val := ji.dwRpos / 32767.0 - 1.0;
end;

function F_JoystickUPos(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  id: UINT;
  ji: TJoyInfoEx;
begin
  if args[0].val = 2.0 then id := JOYSTICKID2 else id := JOYSTICKID1;
  FillChar(ji, SizeOf(ji), 0);
  ji.dwSize := SizeOf(ji);
  ji.dwFlags := JOY_RETURNU;
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if joyGetPosEx(id, @ji) = JOYERR_NOERROR then
    Result.val := ji.dwUpos / 32767.0 - 1.0;
end;

function F_JoystickVPos(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  id: UINT;
  ji: TJoyInfoEx;
begin
  if args[0].val = 2.0 then id := JOYSTICKID2 else id := JOYSTICKID1;
  FillChar(ji, SizeOf(ji), 0);
  ji.dwSize := SizeOf(ji);
  ji.dwFlags := JOY_RETURNV;
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if joyGetPosEx(id, @ji) = JOYERR_NOERROR then
    Result.val := ji.dwVpos / 32767.0 - 1.0;
end;

function F_JoystickPOV(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  id: UINT;
  ji: TJoyInfoEx;
begin
  if args[0].val = 2.0 then id := JOYSTICKID2 else id := JOYSTICKID1;
  FillChar(ji, SizeOf(ji), 0);
  ji.dwSize := SizeOf(ji);
  ji.dwFlags := JOY_RETURNPOV;
  Result.kind := VALUE_REAL;
  Result.val := -1.0;
  if joyGetPosEx(id, @ji) = JOYERR_NOERROR then
  begin
    Result.val := ji.dwPOV / 100.0;
    if Result.val > 360.0 then
      Result.val := -1.0;
  end;
end;

function F_KeyboardClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Run_ProcessMessages;
  IO_Key_Clear(Round(args[0].val));
end;

function F_MouseClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Run_ProcessMessages;
  IO_Button_Clear(Round(args[0].val));
end;

function F_IOClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Run_ProcessMessages;
  IO_Clear;
end;

function F_IOHandle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Run_ProcessMessages;
  IO_Start_Step;
end;

function F_KeyboardWait(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  IO_Key_Last_Set(0);
  Run_ProcessMessages;
  while IO_Key_Last_Get = 0 do
  begin
    IO_Start_Step;
    Sleep(50);
    Run_ProcessMessages;
  end;
end;

function F_MouseWait(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  IO_Button_Last_Set(0);
  Run_ProcessMessages;
  while IO_Button_Last_Get = 0 do
  begin
    IO_Start_Step;
    Sleep(50);
    Run_ProcessMessages;
  end;
end;

procedure InitInteractionFunctions;
begin
  Function_Add('splash_set_caption', F_SplashSetCaption, 1, True);
  Function_Add('splash_set_fullscreen', F_SplashSetFullscreen, 1, True);
  Function_Add('splash_set_border', F_SplashSetBorder, 1, True);
  Function_Add('splash_set_size', F_SplashSetSize, 2, True);
  Function_Add('splash_set_position', F_SplashSetPosition, 2, True);
  Function_Add('splash_set_adapt', F_SplashSetAdapt, 1, True);
  Function_Add('splash_set_top', F_SplashSetTop, 1, True);
  Function_Add('splash_set_color', F_SplashSetColor, 1, True);
  Function_Add('splash_set_main', F_SplashSetMain, 1, True);
  Function_Add('splash_set_scale', F_SplashSetScale, 1, True);
  Function_Add('splash_set_cursor', F_SplashSetCursor, 1, True);
  Function_Add('splash_set_interrupt', F_SplashSetInterrupt, 1, True);
  Function_Add('splash_set_stop_key', F_SplashSetStopKey, 1, True);
  Function_Add('splash_set_stop_mouse', F_SplashSetStopMouse, 1, True);
  Function_Add('splash_set_close_button', F_SplashSetCloseButton, 1, True);
  Function_Add('splash_show_video', F_SplashShowVideo, 2, True);
  Function_Add('splash_show_image', F_SplashShowImage, 2, True);
  Function_Add('splash_show_text', F_SplashShowText, 2, True);
  Function_Add('splash_show_web', F_SplashShowWeb, 2, True);
  Function_Add('show_image', F_ShowImage, 3, True);
  Function_Add('show_video', F_ShowVideo, 3, True);
  Function_Add('show_text', F_ShowText, 4, True);
  Function_Add('show_message', F_ShowMessage, 1, False);
  Function_Add('show_question', F_ShowQuestion, 1, False);
  Function_Add('show_error', F_ShowError, 2, False);
  Function_Add('show_info', F_ShowInfo, 0, False);
  Function_Add('load_info', F_LoadInfo, 1, False);
  Function_Add('highscore_show', F_HighscoreShow, 1, False);
  Function_Add('highscore_set_background', F_HighscoreSetBackground, 1, False);
  Function_Add('highscore_set_border', F_HighscoreSetBorder, 1, False);
  Function_Add('highscore_set_font', F_HighscoreSetFont, 3, False);
  Function_Add('highscore_set_strings', F_HighscoreSetStrings, 3, False);
  Function_Add('highscore_set_colors', F_HighscoreSetColors, 3, False);
  Function_Add('highscore_show_ext', F_HighscoreShowExt, 7, False);
  Function_Add('highscore_clear', F_HighscoreClear, 0, False);
  Function_Add('highscore_add', F_HighscoreAdd, 2, False);
  Function_Add('highscore_add_current', F_HighscoreAddCurrent, 0, False);
  Function_Add('highscore_value', F_HighscoreValue, 1, False);
  Function_Add('highscore_name', F_HighscoreName, 1, False);
  Function_Add('draw_highscore', F_DrawHighscore, 4, False);
  Function_Add('show_message_ext', F_ShowMessageExt, 4, False);
  Function_Add('message_background', F_MessageBackground, 1, False);
  Function_Add('message_button', F_MessageButton, 1, False);
  Function_Add('message_alpha', F_MessageAlpha, 1, False);
  Function_Add('message_text_font', F_MessageTextFont, 4, False);
  Function_Add('message_button_font', F_MessageButtonFont, 4, False);
  Function_Add('message_input_font', F_MessageInputFont, 4, False);
  Function_Add('message_text_charset', F_MessageTextCharset, 2, False);
  Function_Add('message_mouse_color', F_MessageMouseColor, 1, False);
  Function_Add('message_input_color', F_MessageInputColor, 1, False);
  Function_Add('message_position', F_MessagePosition, 2, False);
  Function_Add('message_size', F_MessageSize, 2, False);
  Function_Add('message_caption', F_MessageCaption, 2, False);
  Function_Add('show_menu', F_ShowMenu, 2, False);
  Function_Add('show_menu_pos', F_ShowMenuPos, 4, False);
  Function_Add('get_integer', F_GetInteger, 2, False);
  Function_Add('get_string', F_GetString, 2, False);
  Function_Add('get_color', F_GetColor, 1, False);
  Function_Add('get_open_filename', F_GetOpenFileName, 2, False);
  Function_Add('get_save_filename', F_GetSaveFileName, 2, False);
  Function_Add('get_directory', F_GetDirectory, 1, False);
  Function_Add('get_directory_alt', F_GetDirectoryAlt, 2, False);
  Function_Add('keyboard_get_numlock', F_KeyboardGetNumlock, 0, False);
  Function_Add('keyboard_set_numlock', F_KeyboardSetNumlock, 1, False);
  Function_Add('keyboard_key_press', F_KeyboardKeyPress, 1, False);
  Function_Add('keyboard_key_release', F_KeyboardKeyRelease, 1, False);
  Function_Add('keyboard_set_map', F_KeyboardSetMap, 2, False);
  Function_Add('keyboard_get_map', F_KeyboardGetMap, 1, False);
  Function_Add('keyboard_unset_map', F_KeyboardUnsetMap, 0, False);
  Function_Add('keyboard_check', F_CheckKey, 1, False);
  Function_Add('keyboard_check_pressed', F_CheckKeyPressed, 1, False);
  Function_Add('keyboard_check_released', F_CheckKeyReleased, 1, False);
  Function_Add('keyboard_check_direct', F_CheckKeyDirect, 1, False);
  Function_Add('mouse_check_button', F_CheckMouseButton, 1, False);
  Function_Add('mouse_check_button_pressed', F_CheckMouseButtonPressed, 1, False);
  Function_Add('mouse_check_button_released', F_CheckMouseButtonReleased, 1, False);
  Function_Add('mouse_wheel_up', F_MouseWheelUp, 0, False);
  Function_Add('mouse_wheel_down', F_MouseWheelDown, 0, False);
  Function_Add('joystick_exists', F_JoystickExists, 1, False);
  Function_Add('joystick_direction', F_JoystickDirection, 1, False);
  Function_Add('joystick_name', F_JoystickName, 1, False);
  Function_Add('joystick_axes', F_JoystickAxes, 1, False);
  Function_Add('joystick_buttons', F_JoystickButtons, 1, False);
  Function_Add('joystick_has_pov', F_JoystickHasPOV, 1, False);
  Function_Add('joystick_check_button', F_JoystickCheckButton, 2, False);
  Function_Add('joystick_xpos', F_JoystickXPos, 1, False);
  Function_Add('joystick_ypos', F_JoystickYPos, 1, False);
  Function_Add('joystick_zpos', F_JoystickZPos, 1, False);
  Function_Add('joystick_rpos', F_JoystickRPos, 1, False);
  Function_Add('joystick_upos', F_JoystickUPos, 1, False);
  Function_Add('joystick_vpos', F_JoystickVPos, 1, False);
  Function_Add('joystick_pov', F_JoystickPOV, 1, False);
  Function_Add('keyboard_clear', F_KeyboardClear, 1, False);
  Function_Add('mouse_clear', F_MouseClear, 1, False);
  Function_Add('io_clear', F_IOClear, 0, False);
  Function_Add('io_handle', F_IOHandle, 0, False);
  Function_Add('keyboard_wait', F_KeyboardWait, 0, False);
  Function_Add('mouse_wait', F_MouseWait, 0, False);
end;

initialization
  InitInteractionFunctions;

end.
