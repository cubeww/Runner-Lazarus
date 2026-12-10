unit Support_Message;

{$mode delphi}

interface

uses
  Graphics;

var
  Splash_Caption: string = '';
  Splash_Fullscreen: Boolean = False;
  Splash_Main: Boolean = True;
  Splash_CloseButton: Boolean = True;
  Splash_StopKey: Boolean = True;
  Splash_StopMouse: Boolean = True;
  Splash_X: Integer = -1;
  Splash_Y: Integer = -1;

procedure Message_Caption(str: string);
procedure Message_Border(border: Boolean);
procedure Message_Alpha(alpha: Real);
procedure Message_Background(bmp: TBitmap; transp: Boolean);
procedure Message_Buttons(bmp1, bmp2, bmp3: TBitmap; transp: Boolean);
procedure Message_TextFont(f: TFont);
procedure Message_ButtonFont(f: TFont);
procedure Message_InputFont(f: TFont);
procedure Message_TextCharset(tp, charset: Integer);
function Message_GetTextFont: TFont;
procedure Message_InputColor(col: TColor);
procedure Message_MouseColor(col: TColor);
procedure Message_Position(x, y: Integer);
procedure Message_FixedSize(w, h: Integer);
procedure Message_CalculatePositions(but1, but2, but3: string);
function Message_ShowMessage(str, but1, but2, but3: string): Integer;
function Message_ShowInput(str, def: string): string;

implementation

uses
  SysUtils, GL, sdl, sdlutils,
  Font_Class, Run_Global, Support_File,
  Graphics_3D, Graphics_OpenGL, Graphics_Text, Graphics_Texture,
  Graphics_Window, Graphics_SDL;

var
  MessageBox_Rect: TSDL_Rect = (x: 50; y: 50; w: 320; h: 140);
  MessageBox_Input_Visible: Boolean = False;
  MessageBox_Input_Rect: TSDL_Rect = (x: 32; y: 72; w: 265; h: 21);

  MessageBox_Background: PSDL_Surface = nil;
  MessageBox_Button: array[0..2] of PSDL_Surface = (nil, nil, nil);
  MessageBox_Button_Rect: array[0..2] of TSDL_Rect;
  MessageBox_Caption_Rect: TSDL_Rect;
  MessageBox_Caption: string;
  MessageBox_Alpha: Byte;
  MessageBox_MouseColour: TColor;
  MessageBox_InputColour: TColor;
  MessageBox_Input: PSDL_Surface = nil;
  MessageBox_Input_Text: string;
  MessageBox_TextFont: CFont = nil;
  MessageBox_ButtonFont: CFont = nil;
  MessageBox_InputFont: CFont = nil;
  MessageBox_TextCharset: Integer = 1;
  MessageBox_ButtonCharset: Integer = 1;
  MessageBox_InputCharset: Integer = 1;

procedure Message_Caption(str: string);
begin
  MessageBox_Caption := str;
end;

procedure Message_Border(border: Boolean);
begin
end;

procedure Message_Alpha(alpha: Real);
var
  a: Integer;
begin
  a := Round(alpha * 255.0);
  if a < 0 then
    a := 0;
  if a > 255 then
    a := 255;
  MessageBox_Alpha := Byte(a);
end;

procedure Message_Background(bmp: TBitmap; transp: Boolean);
begin
  if bmp <> nil then
  begin
    MessageBox_Background := Graphics_CreateSDLSurfaceFromBitmap(bmp);
    if transp then
      SDL_SetAlpha(MessageBox_Background, SDL_SRCALPHA, 0);
  end;
end;

procedure Message_Buttons(bmp1, bmp2, bmp3: TBitmap; transp: Boolean);
begin
  MessageBox_Button[0] := Graphics_CreateSDLSurfaceFromBitmap(bmp1);
  MessageBox_Button[1] := Graphics_CreateSDLSurfaceFromBitmap(bmp2);
  MessageBox_Button[2] := Graphics_CreateSDLSurfaceFromBitmap(bmp3);
end;

procedure Message_TextFont(f: TFont);
begin
  MessageBox_TextFont := CFont.CreateFont(f.Name, f.Size, f.Bold, f.Italic, 32, 128);
end;

procedure Message_ButtonFont(f: TFont);
begin
  MessageBox_ButtonFont := CFont.CreateFont(f.Name, f.Size, f.Bold, f.Italic, 32, 128);
end;

procedure Message_InputFont(f: TFont);
begin
  MessageBox_InputFont := CFont.CreateFont(f.Name, f.Size, f.Bold, f.Italic, 32, 128);
end;

procedure Message_TextCharset(tp, charset: Integer);
begin
  case tp of
    0:
      begin
        MessageBox_TextCharset := charset and $FF;
        if MessageBox_TextFont <> nil then
          MessageBox_TextFont.s_charset := MessageBox_TextCharset;
      end;
    1:
      begin
        MessageBox_ButtonCharset := charset and $FF;
        if MessageBox_ButtonFont <> nil then
          MessageBox_ButtonFont.s_charset := MessageBox_ButtonCharset;
      end;
    2:
      begin
        MessageBox_InputCharset := charset and $FF;
        if MessageBox_InputFont <> nil then
          MessageBox_InputFont.s_charset := MessageBox_InputCharset;
      end;
  end;
end;

function Message_GetTextFont: TFont;
begin
  Result := nil;
  if MessageBox_TextFont <> nil then
    Result := MessageBox_TextFont.GetFont;
end;

procedure Message_InputColor(col: TColor);
begin
  MessageBox_InputColour := col;
end;

procedure Message_MouseColor(col: TColor);
begin
  MessageBox_MouseColour := col;
end;

procedure Message_Position(x, y: Integer);
begin
  MessageBox_Rect := SDLRect(x, y, MessageBox_Rect.w, MessageBox_Rect.h);
end;

procedure Message_FixedSize(w, h: Integer);
begin
  { Faithful 1:1 with original YoYo70 binary: preserves existing rect dimensions }
  MessageBox_Rect := SDLRect(MessageBox_Rect.x, MessageBox_Rect.y, MessageBox_Rect.w, MessageBox_Rect.h);
end;

procedure Message_CalculatePositions(but1, but2, but3: string);
var
  minw, w, h: Integer;
begin
  minw := MessageBox_Button[0]^.w + 24;
  if but2 <> '' then
    minw := minw + 10 + MessageBox_Button[1]^.w;
  if but3 <> '' then
    minw := minw + 10 + MessageBox_Button[2]^.w;
  if (MessageBox_Background^.w - 48) > minw then
    minw := MessageBox_Background^.w - 48;

  w := GR_Font_Text_Width(MessageBox_TextFont, MessageBox_Caption, -1, MessageBox_Background^.w);
  h := GR_Font_Text_Height(MessageBox_TextFont, MessageBox_Caption, -1, MessageBox_Background^.w);
  if w < minw then
    w := minw;
  if MessageBox_Background^.h > h then
    h := MessageBox_Background^.h;

  MessageBox_Rect := SDLRect(
    (G_Screen^.w - (w + 48)) div 2,
    (G_Screen^.h - (h + MessageBox_Button[0]^.h + 42)) div 2,
    w + 48,
    h + MessageBox_Button[0]^.h + 42
  );

  MessageBox_Caption_Rect := SDLRect(
    MessageBox_Rect.x + 24,
    MessageBox_Rect.y + 16,
    w,
    12
  );

  MessageBox_Button_Rect[0] := SDLRect(
    MessageBox_Rect.x + 24,
    MessageBox_Rect.y + MessageBox_Rect.h - 16 - MessageBox_Button[0]^.h,
    MessageBox_Button[0]^.w,
    MessageBox_Button[0]^.h
  );

  MessageBox_Button_Rect[1] := SDLRect(
    MessageBox_Button_Rect[0].x + MessageBox_Button_Rect[0].w + 10,
    MessageBox_Rect.y + MessageBox_Rect.h - 16 - MessageBox_Button[1]^.h,
    MessageBox_Button[1]^.w,
    MessageBox_Button[1]^.h
  );

  MessageBox_Button_Rect[2] := SDLRect(
    MessageBox_Button_Rect[1].x + MessageBox_Button_Rect[1].w + 10,
    MessageBox_Rect.y + MessageBox_Rect.h - 16 - MessageBox_Button[2]^.h,
    MessageBox_Button[2]^.w,
    MessageBox_Button[2]^.h
  );

  MessageBox_Input_Rect := SDLRect(
    MessageBox_Caption_Rect.x,
    MessageBox_Button_Rect[0].y - 37,
    MessageBox_Background^.w - 48,
    21
  );
end;

function Message_ShowMessage(str, but1, but2, but3: string): Integer;
const
  CaretCharacter: string = '|';
var
  old3d: Boolean;
  oldcur: Integer;
  oldfont: CFont;
  tempStr: string;
  caretPos: Integer;
  downBtn: Integer;
  hoverBtn: Integer;
  retVal: Integer;
  mx, my: Integer;
  done: Boolean;
  event: TSDL_Event;
begin
  tempStr := '';
  downBtn := 0;
  hoverBtn := 0;
  retVal := 0;

  try
    old3d := GR_3D_Get_Mode;
    GR_3D_Set_Mode(False);
    GR_D3D_Set_View_Area(0.0, 0.0, G_Screen^.w, G_Screen^.h, 0.0);
    GR_Text_Set_HAlign(0);
    GR_Text_Set_VAlign(0);
    oldcur := GR_Window_Get_Cursor;
    GR_Window_Set_Cursor(1);
    MessageBox_Caption := str;

    if MessageBox_Background = nil then
      MessageBox_Background := SDL_LoadBMP(PChar(File_GetEmbeddedResource('message_background.bmp')));
    if MessageBox_Button[0] = nil then
      MessageBox_Button[0] := SDL_LoadBMP(PChar(File_GetEmbeddedResource('grey_button.bmp')));
    if MessageBox_Button[1] = nil then
      MessageBox_Button[1] := SDL_LoadBMP(PChar(File_GetEmbeddedResource('crimson_button.bmp')));
    if MessageBox_Button[2] = nil then
      MessageBox_Button[2] := SDL_LoadBMP(PChar(File_GetEmbeddedResource('red_button.bmp')));
    if MessageBox_Input = nil then
      MessageBox_Input := SDL_LoadBMP(PChar(File_GetEmbeddedResource('text_edit.bmp')));

    if MessageBox_TextFont = nil then
      MessageBox_TextFont := GR_Default_Font;
    if MessageBox_ButtonFont = nil then
      MessageBox_ButtonFont := GR_Default_Font;
    if MessageBox_InputFont = nil then
      MessageBox_InputFont := GR_Default_Font;

    oldfont := GR_Current_Font;
    GR_Set_Font(MessageBox_TextFont);
    Message_CalculatePositions(but1, but2, but3);

    MessageBox_Input_Text := MessageBox_Input_Text + CaretCharacter;
    caretPos := Length(MessageBox_Input_Text) - 1;
    if caretPos < 0 then
      caretPos := 0;

    SDL_EnableUNICODE(1);
    done := False;
    while not done do
    begin
      while SDL_PollEvent(@event) <> 0 do
      begin
        case event.type_ of
          SDL_MOUSEBUTTONUP:
            begin
              mx := event.button.x;
              my := event.button.y;
              if (mx > MessageBox_Button_Rect[0].x) and
                 (my > MessageBox_Button_Rect[0].y) and
                 (mx < MessageBox_Button_Rect[0].x + MessageBox_Button_Rect[0].w) and
                 (my < MessageBox_Button_Rect[0].y + MessageBox_Button_Rect[0].h) then
              begin
                retVal := 1;
                done := True;
              end;
              if (mx > MessageBox_Button_Rect[1].x) and
                 (my > MessageBox_Button_Rect[1].y) and
                 (mx < MessageBox_Button_Rect[1].x + MessageBox_Button_Rect[1].w) and
                 (my < MessageBox_Button_Rect[1].y + MessageBox_Button_Rect[1].h) then
              begin
                retVal := 2;
                done := True;
              end;
              if (mx > MessageBox_Button_Rect[2].x) and
                 (my > MessageBox_Button_Rect[2].y) and
                 (mx < MessageBox_Button_Rect[2].x + MessageBox_Button_Rect[2].w) and
                 (my < MessageBox_Button_Rect[2].y + MessageBox_Button_Rect[2].h) then
              begin
                retVal := 3;
                done := True;
              end;
            end;

          SDL_MOUSEBUTTONDOWN:
            begin
              mx := event.button.x;
              my := event.button.y;
              downBtn := 0;
              if (mx > MessageBox_Button_Rect[0].x) and
                 (my > MessageBox_Button_Rect[0].y) and
                 (mx < MessageBox_Button_Rect[0].x + MessageBox_Button_Rect[0].w) and
                 (my < MessageBox_Button_Rect[0].y + MessageBox_Button_Rect[0].h) then
                downBtn := 1;
              if (mx > MessageBox_Button_Rect[1].x) and
                 (my > MessageBox_Button_Rect[1].y) and
                 (mx < MessageBox_Button_Rect[1].x + MessageBox_Button_Rect[1].w) and
                 (my < MessageBox_Button_Rect[1].y + MessageBox_Button_Rect[1].h) then
                downBtn := 2;
              if (mx > MessageBox_Button_Rect[2].x) and
                 (my > MessageBox_Button_Rect[2].y) and
                 (mx < MessageBox_Button_Rect[2].x + MessageBox_Button_Rect[2].w) and
                 (my < MessageBox_Button_Rect[2].y + MessageBox_Button_Rect[2].h) then
                downBtn := 3;
            end;

          SDL_MOUSEMOTION:
            begin
              mx := event.motion.x;
              my := event.motion.y;
              hoverBtn := 0;
              if (mx > MessageBox_Button_Rect[0].x) and
                 (my > MessageBox_Button_Rect[0].y) and
                 (mx < MessageBox_Button_Rect[0].x + MessageBox_Button_Rect[0].w) and
                 (my < MessageBox_Button_Rect[0].y + MessageBox_Button_Rect[0].h) then
                hoverBtn := 1;
              if (mx > MessageBox_Button_Rect[1].x) and
                 (my > MessageBox_Button_Rect[1].y) and
                 (mx < MessageBox_Button_Rect[1].x + MessageBox_Button_Rect[1].w) and
                 (my < MessageBox_Button_Rect[1].y + MessageBox_Button_Rect[1].h) then
                hoverBtn := 2;
              if (mx > MessageBox_Button_Rect[2].x) and
                 (my > MessageBox_Button_Rect[2].y) and
                 (mx < MessageBox_Button_Rect[2].x + MessageBox_Button_Rect[2].w) and
                 (my < MessageBox_Button_Rect[2].y + MessageBox_Button_Rect[2].h) then
                hoverBtn := 3;
            end;

          SDL_KEYDOWN:
            begin
              tempStr := Copy(MessageBox_Input_Text, 0, caretPos) +
                         Copy(MessageBox_Input_Text, caretPos + 2, Length(tempStr));
              case event.key.keysym.sym of
                SDLK_DELETE:
                  begin
                    MessageBox_Input_Text := Copy(tempStr, 0, caretPos) +
                                             CaretCharacter +
                                             Copy(tempStr, caretPos + 1, Length(tempStr));
                  end;
                SDLK_BACKSPACE:
                  begin
                    Dec(caretPos);
                    if caretPos < 0 then
                      caretPos := 0;
                    MessageBox_Input_Text := Copy(tempStr, 0, caretPos) +
                                             CaretCharacter +
                                             Copy(tempStr, caretPos + 2, Length(tempStr));
                  end;
                SDLK_LEFT:
                  begin
                    Dec(caretPos);
                    if caretPos < 0 then
                      caretPos := 0;
                    MessageBox_Input_Text := Copy(tempStr, 0, caretPos) +
                                             CaretCharacter +
                                             Copy(tempStr, caretPos + 1, Length(tempStr));
                  end;
                SDLK_RIGHT:
                  begin
                    Inc(caretPos);
                    if caretPos > Length(MessageBox_Input_Text) - 1 then
                      caretPos := Length(MessageBox_Input_Text) - 1;
                    MessageBox_Input_Text := Copy(tempStr, 0, caretPos) +
                                             CaretCharacter +
                                             Copy(tempStr, caretPos + 1, Length(tempStr));
                  end;
                SDLK_TAB,
                SDLK_CAPSLOCK,
                SDLK_RSHIFT,
                SDLK_LSHIFT,
                SDLK_RCTRL,
                SDLK_LCTRL,
                SDLK_RALT,
                SDLK_LALT:
                  begin
                  end;
              else
                if (string(Char(event.key.keysym.unicode)) <> '') and
                   (event.key.keysym.sym <> SDLK_RETURN) then
                begin
                  MessageBox_Input_Text := Copy(tempStr, 0, caretPos) +
                                           Char(event.key.keysym.unicode) +
                                           CaretCharacter +
                                           Copy(tempStr, caretPos + 1, Length(tempStr));
                  Inc(caretPos);
                end;
              end;
            end;

          SDL_KEYUP:
            begin
              case event.key.keysym.sym of
                SDLK_ESCAPE:
                  begin
                    retVal := 0;
                    done := True;
                  end;
                SDLK_RETURN:
                  begin
                    retVal := 1;
                    done := True;
                  end;
                SDLK_SPACE:
                  begin
                    if not MessageBox_Input_Visible then
                    begin
                      retVal := 1;
                      done := True;
                    end;
                  end;
              end;
            end;

          SDL_QUITEV:
            begin
              retVal := 0;
              done := True;
            end;
        end;
      end;

      if MessageBox_Background <> nil then
      begin
        glEnable(GL_BLEND);
        GR_Texture_Draw_Stretched(
          MessageBox_Background,
          MessageBox_Rect.x, MessageBox_Rect.y,
          MessageBox_Rect.w, MessageBox_Rect.h,
          clWhite, 0.0
        );
        glDisable(GL_BLEND);
      end;

      if but1 <> '' then
      begin
        if hoverBtn = 1 then
          GR_Texture_Draw_Stretched(
            MessageBox_Button[1],
            MessageBox_Button_Rect[0].x, MessageBox_Button_Rect[0].y,
            MessageBox_Button_Rect[0].w, MessageBox_Button_Rect[0].h,
            clWhite, 0.0
          )
        else if downBtn = 1 then
          GR_Texture_Draw_Stretched(
            MessageBox_Button[2],
            MessageBox_Button_Rect[0].x, MessageBox_Button_Rect[0].y,
            MessageBox_Button_Rect[0].w, MessageBox_Button_Rect[0].h,
            clWhite, 0.0
          )
        else
          GR_Texture_Draw_Stretched(
            MessageBox_Button[0],
            MessageBox_Button_Rect[0].x, MessageBox_Button_Rect[0].y,
            MessageBox_Button_Rect[0].w, MessageBox_Button_Rect[0].h,
            clWhite, 0.0
          );

        GR_Font_Text_Draw(
          MessageBox_ButtonFont,
          (MessageBox_Button_Rect[0].x + MessageBox_Button_Rect[0].x + MessageBox_Button_Rect[0].w -
            GR_Font_Text_Width(MessageBox_ButtonFont, but1, -1, -1)) div 2,
          (MessageBox_Button_Rect[0].y + MessageBox_Button_Rect[0].y + MessageBox_Button_Rect[0].h -
            GR_Font_Text_Height(MessageBox_ButtonFont, but1, -1, -1)) div 2,
          but1, -1, -1
        );
      end;

      if but2 <> '' then
      begin
        if hoverBtn = 2 then
          GR_Texture_Draw_Stretched(
            MessageBox_Button[1],
            MessageBox_Button_Rect[1].x, MessageBox_Button_Rect[1].y,
            MessageBox_Button_Rect[1].w, MessageBox_Button_Rect[1].h,
            clWhite, 0.0
          )
        else if downBtn = 2 then
          GR_Texture_Draw_Stretched(
            MessageBox_Button[2],
            MessageBox_Button_Rect[1].x, MessageBox_Button_Rect[1].y,
            MessageBox_Button_Rect[1].w, MessageBox_Button_Rect[1].h,
            clWhite, 0.0
          )
        else
          GR_Texture_Draw_Stretched(
            MessageBox_Button[0],
            MessageBox_Button_Rect[1].x, MessageBox_Button_Rect[1].y,
            MessageBox_Button_Rect[1].w, MessageBox_Button_Rect[1].h,
            clWhite, 0.0
          );

        GR_Font_Text_Draw(
          MessageBox_ButtonFont,
          (MessageBox_Button_Rect[1].x + MessageBox_Button_Rect[1].x + MessageBox_Button_Rect[1].w -
            GR_Font_Text_Width(MessageBox_ButtonFont, but2, -1, -1)) div 2,
          (MessageBox_Button_Rect[1].y + MessageBox_Button_Rect[1].y + MessageBox_Button_Rect[1].h -
            GR_Font_Text_Height(MessageBox_ButtonFont, but2, -1, -1)) div 2,
          but2, -1, -1
        );
      end;

      if but3 <> '' then
      begin
        if hoverBtn = 3 then
          GR_Texture_Draw_Stretched(
            MessageBox_Button[1],
            MessageBox_Button_Rect[2].x, MessageBox_Button_Rect[2].y,
            MessageBox_Button_Rect[2].w, MessageBox_Button_Rect[2].h,
            clWhite, 0.0
          )
        else if downBtn = 3 then
          GR_Texture_Draw_Stretched(
            MessageBox_Button[2],
            MessageBox_Button_Rect[2].x, MessageBox_Button_Rect[2].y,
            MessageBox_Button_Rect[2].w, MessageBox_Button_Rect[2].h,
            clWhite, 0.0
          )
        else
          GR_Texture_Draw_Stretched(
            MessageBox_Button[0],
            MessageBox_Button_Rect[2].x, MessageBox_Button_Rect[2].y,
            MessageBox_Button_Rect[2].w, MessageBox_Button_Rect[2].h,
            clWhite, 0.0
          );

        GR_Font_Text_Draw(
          MessageBox_ButtonFont,
          (MessageBox_Button_Rect[2].x + MessageBox_Button_Rect[2].x + MessageBox_Button_Rect[2].w -
            GR_Font_Text_Width(MessageBox_ButtonFont, but3, -1, -1)) div 2,
          (MessageBox_Button_Rect[2].y + MessageBox_Button_Rect[2].y + MessageBox_Button_Rect[2].h -
            GR_Font_Text_Height(MessageBox_ButtonFont, but3, -1, -1)) div 2,
          but3, -1, -1
        );
      end;

      GR_Font_Text_Draw(
        MessageBox_TextFont,
        MessageBox_Caption_Rect.x, MessageBox_Caption_Rect.y,
        MessageBox_Caption, -1, MessageBox_Background^.w
      );

      if MessageBox_Input_Visible then
      begin
        GR_Texture_Draw_Stretched(
          MessageBox_Input,
          MessageBox_Input_Rect.x, MessageBox_Input_Rect.y,
          MessageBox_Input_Rect.w, MessageBox_Input_Rect.h,
          clWhite, 0.0
        );
        GR_Font_Text_Draw(
          MessageBox_InputFont,
          MessageBox_Input_Rect.x + 4, MessageBox_Input_Rect.y + 4,
          MessageBox_Input_Text, -1, -1
        );
      end;

      Graphics_Flip_SDL;
    end;
  finally
    MessageBox_Input_Text := Copy(MessageBox_Input_Text, 0, caretPos) +
                             Copy(MessageBox_Input_Text, caretPos + 2, Length(tempStr));
    SDL_EnableUNICODE(0);
  end;

  GR_Window_Set_Cursor(oldcur);
  GR_Set_Font(oldfont);
  GR_3D_Set_Mode(old3d);
  Result := retVal;
end;

function Message_ShowInput(str, def: string): string;
begin
  MessageBox_Input_Visible := True;
  try
    MessageBox_Input_Text := def;
    Message_ShowMessage(str, '', 'OK', '');
    Result := MessageBox_Input_Text;
  finally
    MessageBox_Input_Visible := False;
  end;
end;

end.
