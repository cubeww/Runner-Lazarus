unit Run_Global;

{$mode delphi}

interface

uses
  Graphics, Room_Class;

var
  // Initialized runtime state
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

  G_WindowColour: TColor = 0;
  G_Code_Error_Occured: Boolean = False;
  G_Resolution_Width: Integer = 640;
  G_Resolution_Height: Integer = 480;

  // Uninitialized runtime state
  Game_ID: Integer;
  Game_GUID: array[0..15] of Byte;
  Registered_Mode: Boolean;
  Load_GameName: string;

  Run_Room_List: array of CRoom;
  Run_Room: CRoom;
  Current_Room: Integer;
  New_Room: Integer;

  DebugMode: Boolean;
  Current_Object: Integer;
  Current_Event_Type: Integer;
  Current_Event_Number: Integer;
  Current_Action_Index: Integer;
  FPS: Integer;

implementation

end.
