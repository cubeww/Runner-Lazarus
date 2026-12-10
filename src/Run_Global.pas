unit Run_Global;

{$mode delphi}

interface

uses
  Graphics, sdl, SDLInput, Room_Class;

var
  // Initialized runtime state (typed constants / initialized globals)
  Run_Running: Boolean = False;
  Run_Paused: Boolean = False;
  Run_DoStep: Boolean = False;
  Transition_Kind: Integer = 0;

  Score: Integer = 0;
  Score_ShowCaption: Boolean = True;
  Score_ShowCaptionSet: Boolean = False;
  Score_Caption: string = 'Score: ';

  Lives: Integer = -1;
  Lives_ShowCaption: Boolean = False;
  Lives_Caption: string = 'Lives: ';

  Health: Real = 100.0;
  Health_ShowCaption: Boolean = False;
  Health_Caption: string = 'Health: ';

  Current_View: Integer = 0;
  Secure_Mode: Boolean = False;
  Cursor_Sprite: Integer = -1;
  Cursor_SubImage: Integer = 0;
  Draw_Automatic: Boolean = True;
  Display_Reset_Pending: Boolean = False;
  Display_Reset_AA: Integer = 0;

  G_Video_Flags: UInt32 = 0;
  G_InputManager: TSDLInputManager = nil;
  G_WindowColour: TColor = 0;
  G_Code_Error_Occured: Boolean = False;
  G_Resolution_Width: Integer = 640;
  G_Resolution_Height: Integer = 480;
  G_Supports_GL_ARB_Texture_Rectangle: Boolean = False;
  G_Supports_GL_EXT_Framebuffer_Object: Boolean = False;

  // Uninitialized runtime state
  Game_ID: Integer;
  Game_GUID: array[0..15] of Byte;
  Registered_Mode: Boolean;
  Load_GameName: string;

  Run_Room_List: array of CRoom;
  Run_Room: CRoom;
  Current_Room: Integer;
  New_Room: Integer;

  G_Screen: PSDL_Surface;
  G_Event: TSDL_Event;
  G_VideoInfo: PSDL_VideoInfo;
  G_ImgLoad: PSDL_Surface;
  G_ImgBack: PSDL_Surface;
  G_ImgFront: PSDL_Surface;

  DebugMode: Boolean;
  Current_Object: Integer;
  Current_Event_Type: Integer;
  Current_Event_Number: Integer;
  Current_Action_Index: Integer;
  FPS: Integer;

implementation

finalization
  if G_ImgLoad <> nil then
    SDL_FreeSurface(G_ImgLoad);
  if G_ImgBack <> nil then
    SDL_FreeSurface(G_ImgBack);
  if G_ImgFront <> nil then
    SDL_FreeSurface(G_ImgFront);
end.
