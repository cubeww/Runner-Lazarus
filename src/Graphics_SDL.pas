unit Graphics_SDL;

{$mode delphi}
{$pointermath on}

interface

uses
  Graphics, sdl, Graphics_Bitmap32;

type
  TDWordArray = Graphics_Bitmap32.TDWordArray;
  PDWordArray = Graphics_Bitmap32.PDWordArray;

procedure Graphics_Init_GL;
function Graphics_Init_SDL: Boolean;
function Graphics_CreateSDLSurfaceFromBitmap(bmp: TBitmap): PSDL_Surface;
function Graphics_CreateSDLSurfaceFromWordArray(data: PDWordArray; w, h: Integer; transparent: Boolean): PSDL_Surface;
procedure Graphics_Flip_SDL;
function Graphics_Set_Screen_SDL(w, h, coldepth: Integer; force: Boolean): Boolean;
function Graphics_Screenshot_SDL(x, y, w, h: Integer): TBitmap;

implementation

uses
  SysUtils, Classes, GraphType, GL, GLext, logger,
  Run_Global, Option_Main,
  Graphics_OpenGL, Graphics_Texture, Graphics_Surface,
  Background_Main, Sprite_Main, Font_Main, Particle_Main;

procedure Graphics_Init_GL;
begin
  g_Supports_GL_ARB_texture_rectangle := Load_GL_ARB_texture_rectangle;
  if not g_Supports_GL_ARB_texture_rectangle then
    Log.LogError('ARB Texture Rectangle not supported', 'Graphics_Init_GL');

  g_Supports_GL_EXT_framebuffer_object := Load_GL_EXT_framebuffer_object;
  if not g_Supports_GL_EXT_framebuffer_object then
    Log.LogError('EXT Framebuffers not supported', 'Graphics_Init_GL');

  glEnableClientState(GL_VERTEX_ARRAY);
  glEnableClientState(GL_COLOR_ARRAY);
  glEnableClientState(GL_NORMAL_ARRAY);
  glEnableClientState(GL_TEXTURE_COORD_ARRAY);

  glEnable(GL_TEXTURE_2D);

  if Option_Interpolate then
  begin
    glEnable(GL_MULTISAMPLE);
    glEnable(GL_MULTISAMPLE);
    glHint(GL_LINE_SMOOTH_HINT, GL_NICEST);
    glHint(GL_POLYGON_SMOOTH_HINT, GL_NICEST);
    glEnable(GL_LINE_SMOOTH);
    glEnable(GL_POLYGON_SMOOTH);
  end;

  glShadeModel(GL_SMOOTH);
  glClearColor(0.0, 0.0, 0.0, 0.0);
  glViewport(0, 0, g_Screen^.w, g_Screen^.h);
  glMatrixMode(GL_PROJECTION);
  glOrtho(0, g_Screen^.w, g_Screen^.h, 0, -1, 32000);
  glMatrixMode(GL_MODELVIEW);
  glEnable(GL_DEPTH_TEST);
  glDepthFunc(GL_LEQUAL);
  glLoadIdentity;
  glClear(GL_COLOR_BUFFER_BIT or GL_DEPTH_BUFFER_BIT);
  glDisable(GL_CULL_FACE);
  glFrontFace(GL_CW);

  GR_D3D_Reset;
end;

function Graphics_Init_SDL: Boolean;
begin
  Result := False;
  if SDL_Init(SDL_INIT_VIDEO) < 0 then
  begin
    Log.LogError('Unable to Initialise SDL : ' + string(SDL_GetError), 'Graphics_Init_SDL');
    Exit;
  end;

  g_VideoInfo := SDL_GetVideoInfo;
  if g_VideoInfo = nil then
  begin
    Log.LogError('Video query failed : ' + string(SDL_GetError), 'Graphics_Init_SDL');
    Exit;
  end;

  g_Resolution_Width := g_VideoInfo^.current_w;
  g_Resolution_Height := g_VideoInfo^.current_h;

  g_Video_Flags := SDL_OPENGL or SDL_DOUBLEBUF or SDL_HWPALETTE;
  if g_VideoInfo^.hw_available <> 0 then
    g_Video_Flags := g_Video_Flags or SDL_HWSURFACE
  else
    g_Video_Flags := g_Video_Flags or SDL_SWSURFACE;

  if g_VideoInfo^.blit_hw <> 0 then
    g_Video_Flags := g_Video_Flags or SDL_HWACCEL;

  SDL_GL_SetAttribute(SDL_GL_RED_SIZE, 8);
  SDL_GL_SetAttribute(SDL_GL_GREEN_SIZE, 8);
  SDL_GL_SetAttribute(SDL_GL_BLUE_SIZE, 8);
  SDL_GL_SetAttribute(SDL_GL_ALPHA_SIZE, 8);
  SDL_GL_SetAttribute(SDL_GL_BUFFER_SIZE, 32);
  SDL_GL_SetAttribute(SDL_GL_DEPTH_SIZE, 24);
  SDL_GL_SetAttribute(SDL_GL_DOUBLEBUFFER, 1);

  if Option_Interpolate then
  begin
    SDL_GL_SetAttribute(SDL_GL_MULTISAMPLEBUFFERS, 1);
    SDL_GL_SetAttribute(SDL_GL_MULTISAMPLESAMPLES, 4);
  end;

  g_Screen := SDL_SetVideoMode(640, 480, 32, g_Video_Flags);
  if g_Screen = nil then
  begin
    Log.LogError('Unable to Set SDL Video Mode : ' + string(SDL_GetError), 'Graphics_Init_SDL');
    Exit;
  end;

  SDL_EnableKeyRepeat(500, 30);
  Graphics_Init_GL;
  Result := True;
end;

function Graphics_CreateSDLSurfaceFromBitmap(bmp: TBitmap): PSDL_Surface;
var
  ms: TMemoryStream;
begin
  Result := nil;
  ms := TMemoryStream.Create;
  try
    try
      bmp.SaveToStream(ms);
      Result := SDL_LoadBMP_RW(SDL_RWFromMem(ms.Memory, ms.Size), 1);
    finally
      ms.Free;
    end;
  except
    Log.LogError(Format('Could not Load Image : %s', [SDL_GetError]), 'Graphics_CreateSDLSurfaceFromBitmap');
  end;
end;

function Graphics_CreateSDLSurfaceFromWordArray(data: PDWordArray; w, h: Integer; transparent: Boolean): PSDL_Surface;
var
  surf: PSDL_Surface;
begin
  Result := nil;
  try
    surf := SDL_CreateRGBSurfaceFrom(data, w, h, 32, 4 * w, $000000FF, $0000FF00, $00FF0000, $FF000000);
    if transparent then
      SDL_SetAlpha(surf, SDL_SRCALPHA, 0);
    Result := SDL_DisplayFormatAlpha(surf);
    SDL_FreeSurface(surf);
  except
    on E: Exception do
      Log.LogError('Failed to Convert SDL Surface. Error' + E.Message, 'Graphics_CreateSDLSurfaceFromWordArray');
  end;
end;

procedure Graphics_Flip_SDL;
begin
  glFlush;
  SDL_GL_SwapBuffers;
end;

function Graphics_Set_Screen_SDL(w, h, coldepth: Integer; force: Boolean): Boolean;
begin
  Result := False;
  if (g_Screen^.w <> w) or (g_Screen^.h <> h) or force then
  begin
    if GR_Is_Texture_Inited then
    begin
      Background_FreeTextures;
      Sprite_FreeTextures;
      Font_FreeTextures;
      GR_Surface_FreeTextures;
      Part_Free_Textures;
    end;

    g_Screen := SDL_SetVideoMode(w, h, coldepth, g_Video_Flags);
    if g_Screen = nil then
    begin
      Log.LogError('Unable to Set SDL Video Mode : ' + string(SDL_GetError) + '. Retrying with ColorDepth 0.', 'Graphics_Set_Screen_SDL');
      g_Screen := SDL_SetVideoMode(w, h, 0, g_Video_Flags);
      if g_Screen = nil then
      begin
        Log.LogError('Unable to Set SDL Video Mode : ' + string(SDL_GetError), 'Graphics_Set_Screen_SDL');
        Exit;
      end;
    end;

    Graphics_Init_GL;

    if GR_Is_Texture_Inited then
    begin
      Background_InitTextures;
      Sprite_InitTextures;
      Font_InitTextures;
      GR_Surface_RestoreTextures;
      Part_Init_Textures;
    end;
  end;
  Result := True;
end;

function Graphics_Screenshot_SDL(x, y, w, h: Integer): TBitmap;
var
  surf: PSDL_Surface;
  bmp: TBitmap;
  rawImg: TRawImage;
  bytesPerLine: LongWord;
  dstLine, srcLine: PByte;
  dst, src: PByte;
  row, col: Integer;
begin
  Result := nil;
  surf := SDL_CreateRGBSurface(SDL_SWSURFACE, w, h, 32, $000000FF, $0000FF00, $00FF0000, $FF000000);
  glReadBuffer(GL_BACK);
  glReadPixels(x, y, w, h, GL_RGBA, GL_UNSIGNED_BYTE, surf^.pixels);
  SDL_LockSurface(surf);

  bmp := TBitmap.Create;
  bmp.Width := w;
  bmp.Height := h;
  bmp.PixelFormat := pf32bit;
  bmp.BeginUpdate(False);
  rawImg := bmp.RawImage;
  bytesPerLine := rawImg.Description.BytesPerLine;
  dstLine := rawImg.Data + (Int64(h - 1) * bytesPerLine);
  srcLine := PByte(surf^.pixels);

  for row := 0 to h - 1 do
  begin
    src := srcLine;
    dst := dstLine;
    for col := 0 to w - 1 do
    begin
      dst[0] := src[3];
      dst[1] := src[0];
      dst[2] := src[1];
      dst[3] := src[2];
      Inc(dst, 4);
      Inc(src, 4);
    end;
    Inc(srcLine, surf^.pitch);
    Dec(dstLine, bytesPerLine);
  end;

  bmp.EndUpdate(False);
  SDL_UnlockSurface(surf);
  Result := bmp;
  SDL_FreeSurface(surf);
end;

end.
