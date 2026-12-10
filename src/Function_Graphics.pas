unit Function_Graphics;

{$mode delphi}

interface

uses
  SysUtils, Math, Graphics,
  Code_Main, Instance_Class;

function F_DisplayGetWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DisplayGetHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DisplayGetColorDepth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DisplayGetFrequency(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DisplaySetSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DisplaySetColorDepth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DisplaySetFrequency(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DisplaySetAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DisplayTestAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DisplayReset(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DisplayMouseGetX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DisplayMouseGetY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DisplayMouseSet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_WindowSetVisible(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowGetVisible(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowSetFullScreen(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowGetFullScreen(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowSetShowBorder(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowGetShowBorder(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowSetShowIcons(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowGetShowIcons(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowSetStayOnTop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowGetStayOnTop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowSetSizeable(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowGetSizeable(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowSetCaption(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowGetCaption(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowSetCursor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowGetCursor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowSetColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowGetColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowSetPosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowSetSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowSetRectangle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowCenter(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowDefault(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowGetX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowGetY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowGetWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowGetHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowSetRegionSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowGetRegionWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowGetRegionHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowSetRegionScale(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowGetRegionScale(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowMouseGetX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowMouseGetY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowMouseSet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowViewMouseGetX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowViewMouseGetY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowViewMouseSet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowViewsMouseGetX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowViewsMouseGetY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_WindowViewsMouseSet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_SetSynchronization(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SetAutomaticDraw(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ScreenRedraw(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ScreenRefresh(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ScreenWaitVsync(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ScreenSave(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ScreenSavePart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_DrawGetpixel(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSetColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSetAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawGetColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawGetAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_MakeColorRGB(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_MakeColorHSV(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ColorGetRed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ColorGetGreen(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ColorGetBlue(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ColorGetHue(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ColorGetSaturation(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ColorGetValue(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_MergeColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_DrawSetBlendMode(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSetBlendModeExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_DrawClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawClearAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawPoint(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawLine(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawLineWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawRectangle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawRoundRect(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawTriangle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawCircle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawEllipse(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawArrow(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawButton(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawHealthbar(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawPath(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_DrawPointExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawLineExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawLineWidthExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawRectangleExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawRoundRectExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawTriangleExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawCircleExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawEllipseExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSetCirclePrecision(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_DrawPrimitiveBegin(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawPrimitiveBeginTexture(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawPrimitiveEnd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawVertex(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawVertexColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawVertexTexture(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawVertexTextureColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_SpriteGetTexture(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundGetTexture(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TextureExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TextureGetWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TextureGetHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TextureSetInterpolation(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TextureSetBlending(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TextureSetRepeat(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TexturePreload(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TextureSetPriority(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_DrawSetFont(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSetHAlign(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSetVAlign(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_StringWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_StringHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawText(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawTextTransformed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_StringWidthExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_StringHeightExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawTextExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawTextExtTransformed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawTextColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawTextTransformedColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawTextExtColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawTextExtTransformedColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_DrawSelf(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSpritePos(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSpriteExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSpritePart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSpritePartExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSpriteGeneral(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSpriteStretched(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSpriteStretchedExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSpriteTiled(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSpriteTiledExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_DrawBackground(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawBackgroundExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawBackgroundPart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawBackgroundPartExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawBackgroundGeneral(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawBackgroundStretched(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawBackgroundStretchedExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawBackgroundTiled(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawBackgroundTiledExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_TileGetX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileGetY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileGetLeft(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileGetTop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileGetWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileGetHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileGetDepth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileGetVisible(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileGetXScale(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileGetYScale(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileGetBlend(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileGetAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileGetBackground(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileSetPosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileSetVisible(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileSetBackground(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileSetRegion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileSetDepth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileSetScale(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileSetBlend(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileSetAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileFind(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileDeleteAt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileLayerHide(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileLayerShow(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileLayerDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileLayerShift(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileLayerFind(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileLayerDeleteAt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TileLayerDepth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_SurfaceCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SurfaceCreateExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SurfaceExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SurfaceFree(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SurfaceGetWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SurfaceGetHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SurfaceGetTexture(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SurfaceSetTarget(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SurfaceResetTarget(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSurface(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSurfaceExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSurfacePart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSurfacePartExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSurfaceGeneral(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSurfaceStretched(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSurfaceStretchedExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSurfaceTiled(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_DrawSurfaceTiledExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SurfaceSave(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SurfaceSavePart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SurfaceGetPixel(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SurfaceCopy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SurfaceCopyPart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

procedure InitGraphicFunctions;

implementation

uses
  Code_Function, Code_Error,
  Run_Global, Option_Main,
  Room_Class, Room_Draw,
  Sprite_Class, Sprite_Main,
  Background_Class, Background_Main,
  Path_Class, Path_Main,
  Support_Color,
  Graphics_Display, Graphics_Window, Graphics_Direct3D, Graphics_Bitmap32,
  Graphics_Sync, Graphics_Draw, Graphics_Texture,
  Graphics_Text, Graphics_Surface;

// =========================================================================
// Display functions
// =========================================================================

function F_DisplayGetWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Display_Get_Width;
end;

function F_DisplayGetHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Display_Get_Height;
end;

function F_DisplayGetColorDepth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Display_Get_ColorDepth;
end;

function F_DisplayGetFrequency(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Display_Get_Frequency;
end;

function F_DisplaySetSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if GR_Display_Set_Size(Round(args[0].val), Round(args[1].val)) then
    Result.val := 1
  else
    Result.val := 0;
  GR_D3D_Reset;
end;

function F_DisplaySetColorDepth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if GR_Display_Set_ColorDepth(Round(args[0].val)) then
    Result.val := 1
  else
    Result.val := 0;
  GR_D3D_Reset;
end;

function F_DisplaySetFrequency(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if GR_Display_Set_Frequency(Round(args[0].val)) then
    Result.val := 1
  else
    Result.val := 0;
  GR_D3D_Reset;
end;

function F_DisplaySetAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if GR_Display_Set_All(Round(args[0].val), Round(args[1].val), Round(args[2].val), Round(args[3].val)) then
    Result.val := 1
  else
    Result.val := 0;
  GR_D3D_Reset;
end;

function F_DisplayTestAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if GR_Display_Test_All(Round(args[0].val), Round(args[1].val), Round(args[2].val), Round(args[3].val)) then
    Result.val := 1
  else
    Result.val := 0;
end;

function F_DisplayReset(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  aa: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if numb >= 1 then
    aa := Floor(args[0].val) and $FF
  else
    aa := 0;
  if (aa = 2) or (aa = 4) or (aa = 8) then
    Display_Reset_AA := aa
  else
    Display_Reset_AA := 0;
  Display_Reset_Pending := True;
  GR_D3D_Set_AA(Display_Reset_AA);
  if numb >= 2 then
    GR_D3D_Set_Synchronization(args[1].val >= 0.5);
end;

function F_DisplayMouseGetX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Display_Mouse_Get_X;
end;

function F_DisplayMouseGetY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Display_Mouse_Get_Y;
end;

function F_DisplayMouseSet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Display_Mouse_Set(Round(args[0].val), Round(args[1].val));
end;

// =========================================================================
// Window functions
// =========================================================================

function F_WindowSetVisible(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Set_Visible(args[0].val >= 0.5);
end;

function F_WindowGetVisible(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if GR_Window_Get_Visible then Result.val := 1 else Result.val := 0;
end;

function F_WindowSetFullScreen(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Set_FullScreen(args[0].val >= 0.5);
end;

function F_WindowGetFullScreen(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if GR_Window_Get_FullScreen then Result.val := 1 else Result.val := 0;
end;

function F_WindowSetShowBorder(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Set_ShowBorder(args[0].val >= 0.5);
end;

function F_WindowGetShowBorder(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if GR_Window_Get_ShowBorder then Result.val := 1 else Result.val := 0;
end;

function F_WindowSetShowIcons(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Set_ShowIcons(args[0].val >= 0.5);
end;

function F_WindowGetShowIcons(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if GR_Window_Get_ShowIcons then Result.val := 1 else Result.val := 0;
end;

function F_WindowSetStayOnTop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Set_StayOnTop(args[0].val >= 0.5);
end;

function F_WindowGetStayOnTop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if GR_Window_Get_StayOnTop then Result.val := 1 else Result.val := 0;
end;

function F_WindowSetSizeable(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Set_Sizeable(args[0].val >= 0.5);
end;

function F_WindowGetSizeable(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if GR_Window_Get_Sizeable then Result.val := 1 else Result.val := 0;
end;

function F_WindowSetCaption(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Set_Caption(args[0].str);
end;

function F_WindowGetCaption(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := GR_Window_Get_Caption;
end;

function F_WindowSetCursor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Set_Cursor(Round(args[0].val));
  Option_ShowCursor := Round(args[0].val) <> -1;
end;

function F_WindowGetCursor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Window_Get_Cursor;
end;

function F_WindowSetColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Set_Color(TColor(Round(args[0].val)));
end;

function F_WindowGetColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Window_Get_Color;
end;

function F_WindowSetPosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Set_Position(Round(args[0].val), Round(args[1].val));
end;

function F_WindowSetSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Set_Size(Round(args[0].val), Round(args[1].val));
end;

function F_WindowSetRectangle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Set_Rectangle(Round(args[0].val), Round(args[1].val), Round(args[2].val), Round(args[3].val));
end;

function F_WindowCenter(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Center;
end;

function F_WindowDefault(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Default;
end;

function F_WindowGetX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Window_Get_X;
end;

function F_WindowGetY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Window_Get_Y;
end;

function F_WindowGetWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Window_Get_Width;
end;

function F_WindowGetHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Window_Get_Height;
end;

function F_WindowSetRegionSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Set_Region_Size(Round(args[0].val), Round(args[1].val), args[2].val >= 0.5);
end;

function F_WindowGetRegionWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Window_Get_Region_Width;
end;

function F_WindowGetRegionHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Window_Get_Region_Height;
end;

function F_WindowSetRegionScale(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Set_Region_Scale(args[0].val, args[1].val >= 0.5);
end;

function F_WindowGetRegionScale(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Window_Get_Region_Scale;
end;

function F_WindowMouseGetX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Window_Mouse_Get_X;
end;

function F_WindowMouseGetY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Window_Mouse_Get_Y;
end;

function F_WindowMouseSet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Mouse_Set(Round(args[0].val), Round(args[1].val));
end;

function F_WindowViewMouseGetX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Window_View_Mouse_Get_X(Round(args[0].val));
end;

function F_WindowViewMouseGetY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Window_View_Mouse_Get_Y(Round(args[0].val));
end;

function F_WindowViewMouseSet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_View_Mouse_Set(Round(args[0].val), Round(args[1].val), Round(args[2].val));
end;

function F_WindowViewsMouseGetX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Window_Views_Mouse_Get_X;
end;

function F_WindowViewsMouseGetY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Window_Views_Mouse_Get_Y;
end;

function F_WindowViewsMouseSet(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Window_Views_Mouse_Set(Round(args[0].val), Round(args[1].val));
end;

// =========================================================================
// Screen functions
// =========================================================================

function F_SetSynchronization(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_D3D_Set_Synchronization(args[0].val >= 0.5);
end;

function F_SetAutomaticDraw(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Draw_Automatic := args[0].val >= 0.5;
end;

function F_ScreenRedraw(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Draw_Room;
  GR_D3D_Finish_Frame;
  GR_D3D_Start_Frame;
end;

function F_ScreenRefresh(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_D3D_Refresh;
end;

function F_ScreenWaitVsync(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_WaitForBlank;
end;

function F_ScreenSave(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  bmp: TBitmap;
  bmp32: CBitmap32;
  fname: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if args[0].str = '' then
  begin
    Error_Show_Action('Trying to save screen to empty image file name.', False);
    Exit;
  end;
  bmp := GR_D3D_Screenshot_Full;
  if bmp <> nil then
  begin
    try
      fname := args[0].str;
      {$IFDEF DARWIN}
      fname := StringReplace(fname, '\', '/', [rfReplaceAll]);
      {$ENDIF}
      fname := ExpandFileName(fname);
      if CompareText(ExtractFileExt(fname), '.png') = 0 then
      begin
        bmp32 := CBitmap32.CreateFromBitmap(bmp, False, False);
        try
          bmp32.SetOpaque;
          bmp32.SaveToFile(fname);
        finally
          bmp32.Free;
        end;
      end
      else
        bmp.SaveToFile(fname);
    except
    end;
    bmp.Free;
  end;
end;

function F_ScreenSavePart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  bmp: TBitmap;
  bmp32: CBitmap32;
  fname: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if args[0].str = '' then
  begin
    Error_Show_Action('Trying to save screen to empty image file name.', False);
    Exit;
  end;
  bmp := GR_D3D_Screenshot_Part(Round(args[1].val), Round(args[2].val), Round(args[3].val), Round(args[4].val));
  if bmp <> nil then
  begin
    try
      fname := args[0].str;
      {$IFDEF DARWIN}
      fname := StringReplace(fname, '\', '/', [rfReplaceAll]);
      {$ENDIF}
      fname := ExpandFileName(fname);
      if CompareText(ExtractFileExt(fname), '.png') = 0 then
      begin
        bmp32 := CBitmap32.CreateFromBitmap(bmp, False, False);
        try
          bmp32.SetOpaque;
          bmp32.SaveToFile(fname);
        finally
          bmp32.Free;
        end;
      end
      else
        bmp.SaveToFile(fname);
    except
    end;
    bmp.Free;
  end;
end;

// =========================================================================
// Color & drawing settings functions
// =========================================================================

function F_DrawGetpixel(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_D3D_GetPixel(Floor(args[0].val), Floor(args[1].val));
end;

function F_DrawSetColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Set_Color(TColor(Round(args[0].val)));
end;

function F_DrawSetAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Set_Alpha(args[0].val);
end;

function F_DrawGetColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Draw_Get_Color;
end;

function F_DrawGetAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Draw_Get_Alpha;
end;

function F_MakeColorRGB(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Round(args[0].val) + (Round(args[1].val) shl 8) + (Round(args[2].val) shl 16);
end;

function F_MakeColorHSV(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Color_HSVToColor(Color_HSV(Round(args[0].val), Round(args[1].val), Round(args[2].val)));
end;

function F_ColorGetRed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Round(args[0].val) mod 256;
end;

function F_ColorGetGreen(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := (Round(args[0].val) div 256) mod 256;
end;

function F_ColorGetBlue(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := (Round(args[0].val) div 65536) mod 256;
end;

function F_ColorGetHue(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Color_ColorToHSV(TColor(Round(args[0].val))).h;
end;

function F_ColorGetSaturation(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Color_ColorToHSV(TColor(Round(args[0].val))).s;
end;

function F_ColorGetValue(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Color_ColorToHSV(TColor(Round(args[0].val))).v;
end;

function F_MergeColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Color_Merge(TColor(Round(args[0].val)), TColor(Round(args[1].val)), args[2].val);
end;

function F_DrawSetBlendMode(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_D3D_Set_Blend(Round(args[0].val));
end;

function F_DrawSetBlendModeExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_D3D_Set_Blend_Ext(Round(args[0].val), Round(args[1].val));
end;

// =========================================================================
// Shape & primitive drawing functions
// =========================================================================

function F_DrawClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Clear(TColor(Round(args[0].val)));
end;

function F_DrawClearAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Clear_Alpha(TColor(Round(args[0].val)), args[1].val);
end;

function F_DrawPoint(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Point(args[0].val, args[1].val);
end;

function F_DrawLine(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Line(args[0].val, args[1].val, args[2].val, args[3].val);
end;

function F_DrawLineWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Line_Width(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val);
end;

function F_DrawRectangle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Rectangle(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val >= 0.5);
end;

function F_DrawRoundRect(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_RoundRect(args[0].val, args[1].val, args[2].val, args[3].val, 10.0, 10.0, args[4].val >= 0.5);
end;

function F_DrawTriangle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Triangle(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val, args[5].val, args[6].val >= 0.5);
end;

function F_DrawCircle(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Circle(args[0].val, args[1].val, args[2].val, args[3].val >= 0.5);
end;

function F_DrawEllipse(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Ellipse(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val >= 0.5);
end;

function F_DrawArrow(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Arrow(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val);
end;

function F_DrawButton(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Button(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val >= 0.5);
end;

function F_DrawHealthbar(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  mincol, maxcol, midcol: TColor;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  mincol := TColor(Round(args[6].val));
  maxcol := TColor(Round(args[7].val));
  midcol := Color_Merge(mincol, maxcol, 0.5);
  GR_Draw_Healthbar(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val,
    TColor(Round(args[5].val)), mincol, midcol, maxcol,
    Round(args[8].val), args[9].val >= 0.5, args[10].val >= 0.5);
end;

function F_DrawPath(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Path_Exists(ind) then
  begin
    Error_Show_Action('Trying to drawn non-existing path.', False);
    Exit;
  end;
  if args[3].val < 0.5 then
    Path_Data(ind).Draw(args[1].val, args[2].val, False)
  else
    Path_Data(ind).Draw(0.0, 0.0, True);
end;

function F_DrawPointExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Point_Ext(args[0].val, args[1].val, TColor(Round(args[2].val)));
end;

function F_DrawLineExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Line_Ext(args[0].val, args[1].val, args[2].val, args[3].val,
    TColor(Round(args[4].val)), TColor(Round(args[5].val)));
end;

function F_DrawLineWidthExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Line_Width_Ext(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val,
    TColor(Round(args[5].val)), TColor(Round(args[6].val)));
end;

function F_DrawRectangleExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Rectangle_Ext(args[0].val, args[1].val, args[2].val, args[3].val,
    TColor(Round(args[4].val)), TColor(Round(args[5].val)),
    TColor(Round(args[6].val)), TColor(Round(args[7].val)), args[8].val >= 0.5);
end;

function F_DrawRoundRectExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_RoundRect_Ext(args[0].val, args[1].val, args[2].val, args[3].val, 10.0, 10.0,
    TColor(Round(args[4].val)), TColor(Round(args[5].val)), args[6].val >= 0.5);
end;

function F_DrawTriangleExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Triangle_Ext(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val, args[5].val,
    TColor(Round(args[6].val)), TColor(Round(args[7].val)), TColor(Round(args[8].val)), args[9].val >= 0.5);
end;

function F_DrawCircleExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Circle_Ext(args[0].val, args[1].val, args[2].val,
    TColor(Round(args[3].val)), TColor(Round(args[4].val)), args[5].val >= 0.5);
end;

function F_DrawEllipseExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Ellipse_Ext(args[0].val, args[1].val, args[2].val, args[3].val,
    TColor(Round(args[4].val)), TColor(Round(args[5].val)), args[6].val >= 0.5);
end;

function F_DrawSetCirclePrecision(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Circle_Precision(Round(args[0].val));
end;

function F_DrawPrimitiveBegin(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Primitive_Begin(Round(args[0].val), -1);
end;

function F_DrawPrimitiveBeginTexture(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Primitive_Begin(Round(args[0].val), Round(args[1].val));
end;

function F_DrawPrimitiveEnd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Primitive_End;
end;

function F_DrawVertex(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Vertex(args[0].val, args[1].val);
end;

function F_DrawVertexColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Vertex_Color(args[0].val, args[1].val, TColor(Round(args[2].val)), args[3].val);
end;

function F_DrawVertexTexture(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Vertex_Texture(args[0].val, args[1].val, args[2].val, args[3].val);
end;

function F_DrawVertexTextureColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Draw_Vertex_Texture_Color(args[0].val, args[1].val, args[2].val, args[3].val,
    TColor(Round(args[4].val)), args[5].val);
end;

// =========================================================================
// Texture functions
// =========================================================================

function F_SpriteGetTexture(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, subimg: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  subimg := Round(args[1].val);
  if subimg < 0 then
    subimg := Floor(inst.i_imageindex);
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to get texture from non-existing sprite.', False);
    Exit;
  end;
  Result.val := Sprite_Data(ind).GetTexture(subimg);
end;

function F_BackgroundGetTexture(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Background_Exists(ind) then
  begin
    Error_Show_Action('Trying to get texture from non-existing background.', False);
    Exit;
  end;
  Result.val := Background_Data(ind).GetTexture;
end;

function F_TextureExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if GR_Texture_Exists(Round(args[0].val)) then Result.val := 1 else Result.val := 0;
end;

function F_TextureGetWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Texture_Get_Width(Round(args[0].val));
end;

function F_TextureGetHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Texture_Get_Height(Round(args[0].val));
end;

function F_TextureSetInterpolation(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_D3D_Set_Texture_Interpolation(args[0].val >= 0.5);
end;

function F_TextureSetBlending(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_D3D_Set_Texture_Blending(args[0].val >= 0.5);
end;

function F_TextureSetRepeat(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_D3D_Set_Texture_Repeat(args[0].val >= 0.5);
end;

function F_TexturePreload(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Texture_Preload(Round(args[0].val));
end;

function F_TextureSetPriority(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Texture_Set_Priority(Round(args[0].val), Round(args[1].val));
end;

// =========================================================================
// Text drawing functions
// =========================================================================

function F_DrawSetFont(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Text_Set_Font(Round(args[0].val));
end;

function F_DrawSetHAlign(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Text_Set_HAlign(Round(args[0].val));
end;

function F_DrawSetVAlign(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Text_Set_VAlign(Round(args[0].val));
end;

function F_StringWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Text_Width(args[0].str, -1, -1);
end;

function F_StringHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Text_Height(args[0].str, -1, -1);
end;

function FormatArgText(const arg: RValue): string;
var
  iv: Int64;
begin
  if arg.kind = VALUE_STRING then
    Result := arg.str
  else
  begin
    iv := Round(arg.val);
    if arg.val = iv then
      Result := IntToStr(iv)
    else
      Result := FloatToStrF(arg.val, ffFixed, 10, 2);
  end;
end;

function F_DrawText(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Text_Draw(args[0].val, args[1].val, FormatArgText(args[2]), -1, -1);
end;

function F_DrawTextTransformed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Text_Draw_Transformed(args[0].val, args[1].val, FormatArgText(args[2]), -1, -1,
    args[3].val, args[4].val, args[5].val);
end;

function F_StringWidthExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Text_Width(args[0].str, Round(args[1].val), Round(args[2].val));
end;

function F_StringHeightExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Text_Height(args[0].str, Round(args[1].val), Round(args[2].val));
end;

function F_DrawTextExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Text_Draw(args[0].val, args[1].val, FormatArgText(args[2]),
    Round(args[3].val), Round(args[4].val));
end;

function F_DrawTextExtTransformed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Text_Draw_Transformed(args[0].val, args[1].val, FormatArgText(args[2]),
    Round(args[3].val), Round(args[4].val), args[5].val, args[6].val, args[7].val);
end;

function F_DrawTextColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Text_Draw_Color(args[0].val, args[1].val, FormatArgText(args[2]), -1, -1,
    TColor(Round(args[3].val)), TColor(Round(args[4].val)),
    TColor(Round(args[5].val)), TColor(Round(args[6].val)), args[7].val);
end;

function F_DrawTextTransformedColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Text_Draw_Transformed_Color(args[0].val, args[1].val, FormatArgText(args[2]), -1, -1,
    args[3].val, args[4].val, args[5].val,
    TColor(Round(args[6].val)), TColor(Round(args[7].val)),
    TColor(Round(args[8].val)), TColor(Round(args[9].val)), args[10].val);
end;

function F_DrawTextExtColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Text_Draw_Color(args[0].val, args[1].val, FormatArgText(args[2]),
    Round(args[3].val), Round(args[4].val),
    TColor(Round(args[5].val)), TColor(Round(args[6].val)),
    TColor(Round(args[7].val)), TColor(Round(args[8].val)), args[9].val);
end;

function F_DrawTextExtTransformedColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Text_Draw_Transformed_Color(args[0].val, args[1].val, FormatArgText(args[2]),
    Round(args[3].val), Round(args[4].val), args[5].val, args[6].val, args[7].val,
    TColor(Round(args[8].val)), TColor(Round(args[9].val)),
    TColor(Round(args[10].val)), TColor(Round(args[11].val)), args[12].val);
end;

// =========================================================================
// Sprite drawing functions
// =========================================================================

function F_DrawSelf(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if not Sprite_Exists(inst.i_spriteindex) then
  begin
    Error_Show_Action('Trying to draw non-existing sprite.', False);
    Exit;
  end;
  Sprite_Data(inst.i_spriteindex).Draw(Floor(inst.i_imageindex), inst.i_x, inst.i_y,
    inst.i_imagescalex, inst.i_imagescaley, inst.i_imageangle,
    inst.i_imageblend, inst.i_imagealpha);
end;

function F_DrawSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, subimg: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  subimg := Round(args[1].val);
  if subimg < 0 then
    subimg := Floor(inst.i_imageindex);
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing sprite.', False);
    Exit;
  end;
  Sprite_Data(ind).DrawSimple(subimg, args[2].val, args[3].val);
end;

function F_DrawSpritePos(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, subimg: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  subimg := Round(args[1].val);
  if subimg < 0 then
    subimg := Floor(inst.i_imageindex);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing sprite.', False);
    Exit;
  end;
  Sprite_Data(ind).DrawPos(subimg, args[2].val, args[3].val, args[4].val, args[5].val,
    args[6].val, args[7].val, args[8].val, args[9].val, args[10].val);
end;

function F_DrawSpriteExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, subimg: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  subimg := Round(args[1].val);
  if subimg < 0 then
    subimg := Floor(inst.i_imageindex);
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing sprite.', False);
    Exit;
  end;
  Sprite_Data(ind).Draw(subimg, args[2].val, args[3].val, args[4].val, args[5].val,
    args[6].val, LongWord(Round(args[7].val)), args[8].val);
end;

function F_DrawSpritePart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, subimg: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  subimg := Round(args[1].val);
  if subimg < 0 then
    subimg := Floor(inst.i_imageindex);
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing sprite.', False);
    Exit;
  end;
  Sprite_Data(ind).DrawPart(subimg, args[2].val, args[3].val, args[4].val, args[5].val,
    args[6].val, args[7].val, 1.0, 1.0, $FFFFFF, 1.0);
end;

function F_DrawSpritePartExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, subimg: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  subimg := Round(args[1].val);
  if subimg < 0 then
    subimg := Floor(inst.i_imageindex);
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing sprite.', False);
    Exit;
  end;
  Sprite_Data(ind).DrawPart(subimg, args[2].val, args[3].val, args[4].val, args[5].val,
    args[6].val, args[7].val, args[8].val, args[9].val, LongWord(Round(args[10].val)), args[11].val);
end;

function F_DrawSpriteGeneral(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, subimg: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  subimg := Round(args[1].val);
  if subimg < 0 then
    subimg := Floor(inst.i_imageindex);
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing sprite.', False);
    Exit;
  end;
  Sprite_Data(ind).DrawGeneral(subimg, args[2].val, args[3].val, args[4].val, args[5].val,
    args[6].val, args[7].val, args[8].val, args[9].val, args[10].val,
    LongWord(Round(args[11].val)), LongWord(Round(args[12].val)),
    LongWord(Round(args[13].val)), LongWord(Round(args[14].val)), args[15].val);
end;

function F_DrawSpriteStretched(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, subimg: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  subimg := Round(args[1].val);
  if subimg < 0 then
    subimg := Floor(inst.i_imageindex);
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing sprite.', False);
    Exit;
  end;
  Sprite_Data(ind).DrawStretched(subimg, args[2].val, args[3].val, args[4].val, args[5].val, $FFFFFF, 1.0);
end;

function F_DrawSpriteStretchedExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, subimg: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  subimg := Round(args[1].val);
  if subimg < 0 then
    subimg := Floor(inst.i_imageindex);
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing sprite.', False);
    Exit;
  end;
  Sprite_Data(ind).DrawStretched(subimg, args[2].val, args[3].val, args[4].val, args[5].val,
    LongWord(Round(args[6].val)), args[7].val);
end;

function F_DrawSpriteTiled(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, subimg: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  subimg := Round(args[1].val);
  if subimg < 0 then
    subimg := Floor(inst.i_imageindex);
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing sprite.', False);
    Exit;
  end;
  Sprite_Data(ind).DrawTiled(subimg, args[2].val, args[3].val, 1.0, 1.0, True, True,
    0.0, 0.0, Run_Room.r_width, Run_Room.r_height, $FFFFFF, 1.0);
end;

function F_DrawSpriteTiledExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, subimg: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  subimg := Round(args[1].val);
  if subimg < 0 then
    subimg := Floor(inst.i_imageindex);
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing sprite.', False);
    Exit;
  end;
  Sprite_Data(ind).DrawTiled(subimg, args[2].val, args[3].val, args[4].val, args[5].val, True, True,
    0.0, 0.0, Run_Room.r_width, Run_Room.r_height, LongWord(Round(args[6].val)), args[7].val);
end;

// =========================================================================
// Background drawing functions
// =========================================================================

function F_DrawBackground(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Background_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing background.', False);
    Exit;
  end;
  Background_Data(ind).DrawSimple(args[1].val, args[2].val);
end;

function F_DrawBackgroundExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Background_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing background.', False);
    Exit;
  end;
  Background_Data(ind).Draw(args[1].val, args[2].val, args[3].val, args[4].val,
    args[5].val, LongWord(Round(args[6].val)), args[7].val);
end;

function F_DrawBackgroundPart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Background_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing background.', False);
    Exit;
  end;
  Background_Data(ind).DrawPart(args[1].val, args[2].val, args[3].val, args[4].val,
    args[5].val, args[6].val, 1.0, 1.0, $FFFFFF, 1.0);
end;

function F_DrawBackgroundPartExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Background_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing background.', False);
    Exit;
  end;
  Background_Data(ind).DrawPart(args[1].val, args[2].val, args[3].val, args[4].val,
    args[5].val, args[6].val, args[7].val, args[8].val, LongWord(Round(args[9].val)), args[10].val);
end;

function F_DrawBackgroundGeneral(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Background_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing background.', False);
    Exit;
  end;
  Background_Data(ind).DrawGeneral(args[1].val, args[2].val, args[3].val, args[4].val,
    args[5].val, args[6].val, args[7].val, args[8].val, args[9].val,
    LongWord(Round(args[10].val)), LongWord(Round(args[11].val)),
    LongWord(Round(args[12].val)), LongWord(Round(args[13].val)), args[14].val);
end;

function F_DrawBackgroundStretched(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Background_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing background.', False);
    Exit;
  end;
  Background_Data(ind).DrawStretched(args[1].val, args[2].val, args[3].val, args[4].val, $FFFFFF, 1.0);
end;

function F_DrawBackgroundStretchedExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Background_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing background.', False);
    Exit;
  end;
  Background_Data(ind).DrawStretched(args[1].val, args[2].val, args[3].val, args[4].val,
    LongWord(Round(args[5].val)), args[6].val);
end;

function F_DrawBackgroundTiled(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Background_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing background.', False);
    Exit;
  end;
  Background_Data(ind).DrawTiled(args[1].val, args[2].val, 1.0, 1.0, True, True,
    0.0, 0.0, Run_Room.r_width, Run_Room.r_height, $FFFFFF, 1.0);
end;

function F_DrawBackgroundTiledExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Background_Exists(ind) then
  begin
    Error_Show_Action('Trying to draw non-existing background.', False);
    Exit;
  end;
  Background_Data(ind).DrawTiled(args[1].val, args[2].val, args[3].val, args[4].val, True, True,
    0.0, 0.0, Run_Room.r_width, Run_Room.r_height, LongWord(Round(args[5].val)), args[6].val);
end;

// =========================================================================
// Tile functions
// =========================================================================

function F_TileGetX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  Result.val := Run_Room.GetTile(ind).x;
end;

function F_TileGetY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  Result.val := Run_Room.GetTile(ind).y;
end;

function F_TileGetLeft(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  Result.val := Run_Room.GetTile(ind).xo;
end;

function F_TileGetTop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  Result.val := Run_Room.GetTile(ind).yo;
end;

function F_TileGetWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  Result.val := Run_Room.GetTile(ind).w;
end;

function F_TileGetHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  Result.val := Run_Room.GetTile(ind).h;
end;

function F_TileGetDepth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  Result.val := Run_Room.GetTile(ind).depth;
end;

function F_TileGetVisible(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  if Run_Room.GetTile(ind).visible then Result.val := 1 else Result.val := 0;
end;

function F_TileGetXScale(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  Result.val := Run_Room.GetTile(ind).xscale;
end;

function F_TileGetYScale(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  Result.val := Run_Room.GetTile(ind).yscale;
end;

function F_TileGetBlend(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  Result.val := Run_Room.GetTile(ind).blend;
end;

function F_TileGetAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  Result.val := Run_Room.GetTile(ind).alpha;
end;

function F_TileGetBackground(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  Result.val := Run_Room.GetTile(ind).index;
end;

function F_TileSetPosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  t: RTile;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  t := Run_Room.GetTile(ind);
  t.x := args[1].val;
  t.y := args[2].val;
  Run_Room.SetTile(ind, t);
end;

function F_TileSetVisible(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  t: RTile;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  t := Run_Room.GetTile(ind);
  t.visible := args[1].val >= 0.5;
  Run_Room.SetTile(ind, t);
end;

function F_TileSetBackground(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  t: RTile;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  if not Background_Exists(Round(args[1].val)) then
  begin
    Error_Show_Action('Background does not exist.', False);
    Exit;
  end;
  t := Run_Room.GetTile(ind);
  t.index := Round(args[1].val);
  Run_Room.SetTile(ind, t);
end;

function F_TileSetRegion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  t: RTile;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  t := Run_Room.GetTile(ind);
  t.xo := Round(args[1].val);
  t.yo := Round(args[2].val);
  t.w := Round(args[3].val);
  t.h := Round(args[4].val);
  Run_Room.SetTile(ind, t);
end;

function F_TileSetDepth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  t: RTile;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  t := Run_Room.GetTile(ind);
  t.depth := args[1].val;
  Run_Room.SetTile(ind, t);
end;

function F_TileSetScale(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  t: RTile;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  t := Run_Room.GetTile(ind);
  t.xscale := args[1].val;
  t.yscale := args[2].val;
  Run_Room.SetTile(ind, t);
end;

function F_TileSetBlend(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  t: RTile;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  t := Run_Room.GetTile(ind);
  t.blend := LongWord(Round(args[1].val));
  Run_Room.SetTile(ind, t);
end;

function F_TileSetAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  t: RTile;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind < 0 then
  begin
    Error_Show_Action('Tile does not exist.', False);
    Exit;
  end;
  t := Run_Room.GetTile(ind);
  t.alpha := args[1].val;
  Run_Room.SetTile(ind, t);
end;

function F_TileAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  t: RTile;
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  if not Background_Exists(Round(args[0].val)) then
  begin
    Error_Show_Action('Background does not exist.', False);
    Exit;
  end;
  t.index := Round(args[0].val);
  t.xo := Round(args[1].val);
  t.yo := Round(args[2].val);
  t.w := Round(args[3].val);
  t.h := Round(args[4].val);
  t.x := args[5].val;
  t.y := args[6].val;
  t.depth := args[7].val;
  t.xscale := 1.0;
  t.yscale := 1.0;
  t.alpha := 1.0;
  t.blend := $FFFFFF;
  t.visible := True;
  t.id := 0;
  ind := Run_Room.AddTile(t);
  if ind >= 0 then
    Result.val := Run_Room.GetTile(ind).id;
end;

function F_TileDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Run_Room.FindTile(Round(args[0].val));
  if ind >= 0 then
    Run_Room.DeleteTile(ind)
  else
    Error_Show_Action('Tile does not exist.', False);
end;

function F_TileExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if Run_Room.FindTile(Round(args[0].val)) >= 0 then
    Result.val := 1
  else
    Result.val := 0;
end;

function F_TileFind(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Run_Room.FindTileAt(Round(args[0].val), Round(args[1].val), args[2].val >= 0.5);
  if ind >= 0 then
    Result.val := Run_Room.GetTile(ind).id;
end;

function F_TileDeleteAt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Run_Room.DeleteTilesAt(Round(args[0].val), Round(args[1].val), args[2].val >= 0.5);
end;

function F_TileLayerHide(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Run_Room.HideTilesDepth(args[0].val);
end;

function F_TileLayerShow(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Run_Room.ShowTilesDepth(args[0].val);
end;

function F_TileLayerDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Run_Room.DeleteTilesDepth(args[0].val);
end;

function F_TileLayerShift(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Run_Room.ShiftTilesDepth(args[0].val, args[1].val, args[2].val);
end;

function F_TileLayerFind(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Run_Room.FindTileAtDepth(args[0].val, args[1].val, args[2].val);
  if ind >= 0 then
    Result.val := Run_Room.GetTile(ind).id;
end;

function F_TileLayerDeleteAt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Run_Room.DeleteTilesAtDepth(args[0].val, args[1].val, args[2].val);
end;

function F_TileLayerDepth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  Run_Room.ChangeTilesDepth(args[0].val, args[1].val);
end;

// =========================================================================
// Surface functions
// =========================================================================

function F_SurfaceCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Surface_Create(Round(args[0].val), Round(args[1].val));
end;

function F_SurfaceCreateExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Surface_Create_Ext(args[0].str, Round(args[1].val));
end;

function F_SurfaceExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if GR_Surface_Exists(Round(args[0].val)) then Result.val := 1 else Result.val := 0;
end;

function F_SurfaceFree(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  GR_Surface_Free(Round(args[0].val));
end;

function F_SurfaceGetWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Surface_Get_Width(Round(args[0].val));
end;

function F_SurfaceGetHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Surface_Get_Height(Round(args[0].val));
end;

function F_SurfaceGetTexture(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_Surface_Get_Texture(Round(args[0].val));
end;

function F_SurfaceSetTarget(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if GR_Surface_Set_Target(Round(args[0].val)) then Result.val := 1 else Result.val := 0;
end;

function F_SurfaceResetTarget(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  if GR_Surface_Reset_Target then Result.val := 1 else Result.val := 0;
end;

function F_DrawSurface(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if GR_Surface_Exists(ind) then
    GR_Surface_DrawSimple(ind, args[1].val, args[2].val)
  else
    Error_Show_Action('Trying to use non-existing surface.', False);
end;

function F_DrawSurfaceExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if GR_Surface_Exists(ind) then
    GR_Surface_Draw(ind, args[1].val, args[2].val, args[3].val, args[4].val,
      args[5].val, LongWord(Round(args[6].val)), args[7].val)
  else
    Error_Show_Action('Trying to use non-existing surface.', False);
end;

function F_DrawSurfacePart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if GR_Surface_Exists(ind) then
    GR_Surface_DrawPart(ind, args[1].val, args[2].val, args[3].val, args[4].val,
      args[5].val, args[6].val, 1.0, 1.0, $FFFFFF, 1.0)
  else
    Error_Show_Action('Trying to use non-existing surface.', False);
end;

function F_DrawSurfacePartExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if GR_Surface_Exists(ind) then
    GR_Surface_DrawPart(ind, args[1].val, args[2].val, args[3].val, args[4].val,
      args[5].val, args[6].val, args[7].val, args[8].val, LongWord(Round(args[9].val)), args[10].val)
  else
    Error_Show_Action('Trying to use non-existing surface.', False);
end;

function F_DrawSurfaceGeneral(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if GR_Surface_Exists(ind) then
    GR_Surface_DrawGeneral(ind, args[1].val, args[2].val, args[3].val, args[4].val,
      args[5].val, args[6].val, args[7].val, args[8].val, args[9].val,
      LongWord(Round(args[10].val)), LongWord(Round(args[11].val)),
      LongWord(Round(args[12].val)), LongWord(Round(args[13].val)), args[14].val)
  else
    Error_Show_Action('Trying to use non-existing surface.', False);
end;

function F_DrawSurfaceStretched(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if GR_Surface_Exists(ind) then
    GR_Surface_DrawStretched(ind, args[1].val, args[2].val, args[3].val, args[4].val, $FFFFFF, 1.0)
  else
    Error_Show_Action('Trying to use non-existing surface.', False);
end;

function F_DrawSurfaceStretchedExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if GR_Surface_Exists(ind) then
    GR_Surface_DrawStretched(ind, args[1].val, args[2].val, args[3].val, args[4].val,
      LongWord(Round(args[5].val)), args[6].val)
  else
    Error_Show_Action('Trying to use non-existing surface.', False);
end;

function F_DrawSurfaceTiled(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if GR_Surface_Exists(ind) then
    GR_Surface_DrawTiled(ind, args[1].val, args[2].val, 1.0, 1.0, True, True,
      0.0, 0.0, Run_Room.r_width, Run_Room.r_height, $FFFFFF, 1.0)
  else
    Error_Show_Action('Trying to use non-existing surface.', False);
end;

function F_DrawSurfaceTiledExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if GR_Surface_Exists(ind) then
    GR_Surface_DrawTiled(ind, args[1].val, args[2].val, args[3].val, args[4].val, True, True,
      0.0, 0.0, Run_Room.r_width, Run_Room.r_height, LongWord(Round(args[5].val)), args[6].val)
  else
    Error_Show_Action('Trying to use non-existing surface.', False);
end;

function F_SurfaceSave(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  bmp: TBitmap;
  bmp32: CBitmap32;
  fname: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not GR_Surface_Exists(ind) then
  begin
    Error_Show_Action('Trying to use non-existing surface.', False);
    Exit;
  end;
  if args[1].str = '' then
  begin
    Error_Show_Action('Trying to save surface to empty image file name.', False);
    Exit;
  end;
  bmp := GR_Surface_Screenshot_Full(ind);
  if bmp <> nil then
  begin
    try
      fname := args[1].str;
      {$IFDEF DARWIN}
      fname := StringReplace(fname, '\', '/', [rfReplaceAll]);
      {$ENDIF}
      fname := ExpandFileName(fname);
      if CompareText(ExtractFileExt(fname), '.png') = 0 then
      begin
        bmp32 := CBitmap32.CreateFromBitmap(bmp, False, False);
        try
          bmp32.SaveToFile(fname);
        finally
          bmp32.Free;
        end;
      end
      else
        bmp.SaveToFile(fname);
    except
    end;
    bmp.Free;
  end;
end;

function F_SurfaceSavePart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  bmp: TBitmap;
  bmp32: CBitmap32;
  fname: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not GR_Surface_Exists(ind) then
  begin
    Error_Show_Action('Trying to use non-existing surface.', False);
    Exit;
  end;
  if args[1].str = '' then
  begin
    Error_Show_Action('Trying to save surface to empty image file name.', False);
    Exit;
  end;
  bmp := GR_Surface_Screenshot_Part(ind, Round(args[2].val), Round(args[3].val),
    Round(args[4].val), Round(args[5].val));
  if bmp <> nil then
  begin
    try
      fname := args[1].str;
      {$IFDEF DARWIN}
      fname := StringReplace(fname, '\', '/', [rfReplaceAll]);
      {$ENDIF}
      fname := ExpandFileName(fname);
      if CompareText(ExtractFileExt(fname), '.png') = 0 then
      begin
        bmp32 := CBitmap32.CreateFromBitmap(bmp, False, False);
        try
          bmp32.SaveToFile(fname);
        finally
          bmp32.Free;
        end;
      end
      else
        bmp.SaveToFile(fname);
    except
    end;
    bmp.Free;
  end;
end;

function F_SurfaceGetPixel(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not GR_Surface_Exists(ind) then
  begin
    Error_Show_Action('Trying to use non-existing surface.', False);
    Exit;
  end;
  Result.val := GR_Surface_GetPixel(ind, Round(args[1].val), Round(args[2].val));
end;

function F_SurfaceCopy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  dest, src: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  dest := Round(args[0].val);
  src := Round(args[3].val);
  if GR_Surface_Exists(dest) and GR_Surface_Exists(src) then
    GR_Surface_Copy(dest, Round(args[1].val), Round(args[2].val), src)
  else
    Error_Show_Action('Trying to use non-existing surface.', False);
end;

function F_SurfaceCopyPart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  dest, src: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  dest := Round(args[0].val);
  src := Round(args[3].val);
  if GR_Surface_Exists(dest) and GR_Surface_Exists(src) then
    GR_Surface_Copy_Part(dest, Round(args[1].val), Round(args[2].val), src,
      Round(args[4].val), Round(args[5].val), Round(args[6].val), Round(args[7].val))
  else
    Error_Show_Action('Trying to use non-existing surface.', False);
end;

// =========================================================================
// Registration
// =========================================================================

procedure InitGraphicFunctions;
begin
  Function_Add('display_get_width', F_DisplayGetWidth, 0, False);
  Function_Add('display_get_height', F_DisplayGetHeight, 0, False);
  Function_Add('display_get_colordepth', F_DisplayGetColorDepth, 0, False);
  Function_Add('display_get_frequency', F_DisplayGetFrequency, 0, False);
  Function_Add('display_set_size', F_DisplaySetSize, 2, True);
  Function_Add('display_set_colordepth', F_DisplaySetColorDepth, 1, True);
  Function_Add('display_set_frequency', F_DisplaySetFrequency, 1, True);
  Function_Add('display_set_all', F_DisplaySetAll, 4, True);
  Function_Add('display_test_all', F_DisplayTestAll, 4, True);
  Function_Add('display_reset', F_DisplayReset, -1, True);
  Function_Add('display_mouse_get_x', F_DisplayMouseGetX, 0, False);
  Function_Add('display_mouse_get_y', F_DisplayMouseGetY, 0, False);
  Function_Add('display_mouse_set', F_DisplayMouseSet, 2, False);

  Function_Add('window_set_visible', F_WindowSetVisible, 1, False);
  Function_Add('window_get_visible', F_WindowGetVisible, 0, False);
  Function_Add('window_set_fullscreen', F_WindowSetFullScreen, 1, False);
  Function_Add('window_get_fullscreen', F_WindowGetFullScreen, 0, False);
  Function_Add('window_set_showborder', F_WindowSetShowBorder, 1, False);
  Function_Add('window_get_showborder', F_WindowGetShowBorder, 0, False);
  Function_Add('window_set_showicons', F_WindowSetShowIcons, 1, False);
  Function_Add('window_get_showicons', F_WindowGetShowIcons, 0, False);
  Function_Add('window_set_stayontop', F_WindowSetStayOnTop, 1, False);
  Function_Add('window_get_stayontop', F_WindowGetStayOnTop, 0, False);
  Function_Add('window_set_sizeable', F_WindowSetSizeable, 1, False);
  Function_Add('window_get_sizeable', F_WindowGetSizeable, 0, False);
  Function_Add('window_set_caption', F_WindowSetCaption, 1, False);
  Function_Add('window_get_caption', F_WindowGetCaption, 0, False);
  Function_Add('window_set_cursor', F_WindowSetCursor, 1, False);
  Function_Add('window_get_cursor', F_WindowGetCursor, 0, False);
  Function_Add('window_set_color', F_WindowSetColor, 1, False);
  Function_Add('window_get_color', F_WindowGetColor, 0, False);
  Function_Add('window_set_position', F_WindowSetPosition, 2, False);
  Function_Add('window_set_size', F_WindowSetSize, 2, False);
  Function_Add('window_set_rectangle', F_WindowSetRectangle, 4, False);
  Function_Add('window_center', F_WindowCenter, 0, False);
  Function_Add('window_default', F_WindowDefault, 0, False);
  Function_Add('window_get_x', F_WindowGetX, 0, False);
  Function_Add('window_get_y', F_WindowGetY, 0, False);
  Function_Add('window_get_width', F_WindowGetWidth, 0, False);
  Function_Add('window_get_height', F_WindowGetHeight, 0, False);
  Function_Add('window_set_region_size', F_WindowSetRegionSize, 3, False);
  Function_Add('window_get_region_width', F_WindowGetRegionWidth, 0, False);
  Function_Add('window_get_region_height', F_WindowGetRegionHeight, 0, False);
  Function_Add('window_set_region_scale', F_WindowSetRegionScale, 2, False);
  Function_Add('window_get_region_scale', F_WindowGetRegionScale, 0, False);
  Function_Add('window_mouse_get_x', F_WindowMouseGetX, 0, False);
  Function_Add('window_mouse_get_y', F_WindowMouseGetY, 0, False);
  Function_Add('window_mouse_set', F_WindowMouseSet, 2, False);
  Function_Add('window_view_mouse_get_x', F_WindowViewMouseGetX, 1, False);
  Function_Add('window_view_mouse_get_y', F_WindowViewMouseGetY, 1, False);
  Function_Add('window_view_mouse_set', F_WindowViewMouseSet, 3, False);
  Function_Add('window_views_mouse_get_x', F_WindowViewsMouseGetX, 0, False);
  Function_Add('window_views_mouse_get_y', F_WindowViewsMouseGetY, 0, False);
  Function_Add('window_views_mouse_set', F_WindowViewsMouseSet, 2, False);

  Function_Add('set_synchronization', F_SetSynchronization, 1, False);
  Function_Add('set_automatic_draw', F_SetAutomaticDraw, 1, False);
  Function_Add('screen_redraw', F_ScreenRedraw, 0, False);
  Function_Add('screen_refresh', F_ScreenRefresh, 0, False);
  Function_Add('screen_wait_vsync', F_ScreenWaitVsync, 0, False);
  Function_Add('screen_save', F_ScreenSave, 1, False);
  Function_Add('screen_save_part', F_ScreenSavePart, 5, False);

  Function_Add('draw_getpixel', F_DrawGetpixel, 2, False);
  Function_Add('draw_set_color', F_DrawSetColor, 1, False);
  Function_Add('draw_set_alpha', F_DrawSetAlpha, 1, False);
  Function_Add('draw_get_color', F_DrawGetColor, 0, False);
  Function_Add('draw_get_alpha', F_DrawGetAlpha, 0, False);
  Function_Add('make_color', F_MakeColorRGB, 3, False);
  Function_Add('make_color_rgb', F_MakeColorRGB, 3, False);
  Function_Add('make_color_hsv', F_MakeColorHSV, 3, False);
  Function_Add('color_get_red', F_ColorGetRed, 1, False);
  Function_Add('color_get_green', F_ColorGetGreen, 1, False);
  Function_Add('color_get_blue', F_ColorGetBlue, 1, False);
  Function_Add('color_get_hue', F_ColorGetHue, 1, False);
  Function_Add('color_get_saturation', F_ColorGetSaturation, 1, False);
  Function_Add('color_get_value', F_ColorGetValue, 1, False);
  Function_Add('merge_color', F_MergeColor, 3, False);

  Function_Add('draw_set_blend_mode', F_DrawSetBlendMode, 1, True);
  Function_Add('draw_set_blend_mode_ext', F_DrawSetBlendModeExt, 2, True);

  Function_Add('draw_clear', F_DrawClear, 1, False);
  Function_Add('draw_clear_alpha', F_DrawClearAlpha, 2, False);
  Function_Add('draw_point', F_DrawPoint, 2, False);
  Function_Add('draw_line', F_DrawLine, 4, False);
  Function_Add('draw_line_width', F_DrawLineWidth, 5, False);
  Function_Add('draw_rectangle', F_DrawRectangle, 5, False);
  Function_Add('draw_roundrect', F_DrawRoundRect, 5, False);
  Function_Add('draw_triangle', F_DrawTriangle, 7, False);
  Function_Add('draw_circle', F_DrawCircle, 4, False);
  Function_Add('draw_ellipse', F_DrawEllipse, 5, False);
  Function_Add('draw_arrow', F_DrawArrow, 5, False);
  Function_Add('draw_button', F_DrawButton, 5, False);
  Function_Add('draw_healthbar', F_DrawHealthbar, 11, False);
  Function_Add('draw_path', F_DrawPath, 4, False);

  Function_Add('draw_point_color', F_DrawPointExt, 3, True);
  Function_Add('draw_line_color', F_DrawLineExt, 6, True);
  Function_Add('draw_line_width_color', F_DrawLineWidthExt, 7, True);
  Function_Add('draw_rectangle_color', F_DrawRectangleExt, 9, True);
  Function_Add('draw_roundrect_color', F_DrawRoundRectExt, 7, True);
  Function_Add('draw_triangle_color', F_DrawTriangleExt, 10, True);
  Function_Add('draw_circle_color', F_DrawCircleExt, 6, True);
  Function_Add('draw_ellipse_color', F_DrawEllipseExt, 7, True);
  Function_Add('draw_set_circle_precision', F_DrawSetCirclePrecision, 1, True);

  Function_Add('draw_primitive_begin', F_DrawPrimitiveBegin, 1, True);
  Function_Add('draw_primitive_begin_texture', F_DrawPrimitiveBeginTexture, 2, True);
  Function_Add('draw_primitive_end', F_DrawPrimitiveEnd, 0, True);
  Function_Add('draw_vertex', F_DrawVertex, 2, True);
  Function_Add('draw_vertex_color', F_DrawVertexColor, 4, True);
  Function_Add('draw_vertex_texture', F_DrawVertexTexture, 4, True);
  Function_Add('draw_vertex_texture_color', F_DrawVertexTextureColor, 6, True);

  Function_Add('sprite_get_texture', F_SpriteGetTexture, 2, True);
  Function_Add('background_get_texture', F_BackgroundGetTexture, 1, True);
  Function_Add('texture_exists', F_TextureExists, 1, True);
  Function_Add('texture_set_interpolation', F_TextureSetInterpolation, 1, True);
  Function_Add('texture_set_blending', F_TextureSetBlending, 1, True);
  Function_Add('texture_set_repeat', F_TextureSetRepeat, 1, True);
  Function_Add('texture_get_width', F_TextureGetWidth, 1, True);
  Function_Add('texture_get_height', F_TextureGetHeight, 1, True);
  Function_Add('texture_preload', F_TexturePreload, 1, True);
  Function_Add('texture_set_priority', F_TextureSetPriority, 2, True);

  Function_Add('draw_set_font', F_DrawSetFont, 1, False);
  Function_Add('draw_set_halign', F_DrawSetHAlign, 1, False);
  Function_Add('draw_set_valign', F_DrawSetVAlign, 1, False);
  Function_Add('string_width', F_StringWidth, 1, False);
  Function_Add('string_height', F_StringHeight, 1, False);
  Function_Add('string_width_ext', F_StringWidthExt, 3, False);
  Function_Add('string_height_ext', F_StringHeightExt, 3, False);
  Function_Add('draw_text', F_DrawText, 3, False);
  Function_Add('draw_text_ext', F_DrawTextExt, 5, False);
  Function_Add('draw_text_transformed', F_DrawTextTransformed, 6, True);
  Function_Add('draw_text_ext_transformed', F_DrawTextExtTransformed, 8, True);
  Function_Add('draw_text_color', F_DrawTextColor, 8, True);
  Function_Add('draw_text_transformed_color', F_DrawTextTransformedColor, 11, True);
  Function_Add('draw_text_ext_color', F_DrawTextExtColor, 10, True);
  Function_Add('draw_text_ext_transformed_color', F_DrawTextExtTransformedColor, 13, True);

  Function_Add('draw_self', F_DrawSelf, 0, False);
  Function_Add('draw_sprite', F_DrawSprite, 4, False);
  Function_Add('draw_sprite_pos', F_DrawSpritePos, 11, False);
  Function_Add('draw_sprite_ext', F_DrawSpriteExt, 9, False);
  Function_Add('draw_sprite_stretched', F_DrawSpriteStretched, 6, False);
  Function_Add('draw_sprite_stretched_ext', F_DrawSpriteStretchedExt, 8, True);
  Function_Add('draw_sprite_part', F_DrawSpritePart, 8, False);
  Function_Add('draw_sprite_part_ext', F_DrawSpritePartExt, 12, True);
  Function_Add('draw_sprite_general', F_DrawSpriteGeneral, 16, True);
  Function_Add('draw_sprite_tiled', F_DrawSpriteTiled, 4, False);
  Function_Add('draw_sprite_tiled_ext', F_DrawSpriteTiledExt, 8, True);

  Function_Add('draw_background', F_DrawBackground, 3, False);
  Function_Add('draw_background_ext', F_DrawBackgroundExt, 8, True);
  Function_Add('draw_background_stretched', F_DrawBackgroundStretched, 5, False);
  Function_Add('draw_background_stretched_ext', F_DrawBackgroundStretchedExt, 7, True);
  Function_Add('draw_background_part', F_DrawBackgroundPart, 7, False);
  Function_Add('draw_background_part_ext', F_DrawBackgroundPartExt, 11, True);
  Function_Add('draw_background_general', F_DrawBackgroundGeneral, 15, True);
  Function_Add('draw_background_tiled', F_DrawBackgroundTiled, 3, False);
  Function_Add('draw_background_tiled_ext', F_DrawBackgroundTiledExt, 7, True);

  Function_Add('tile_get_x', F_TileGetX, 1, False);
  Function_Add('tile_get_y', F_TileGetY, 1, False);
  Function_Add('tile_get_left', F_TileGetLeft, 1, False);
  Function_Add('tile_get_top', F_TileGetTop, 1, False);
  Function_Add('tile_get_width', F_TileGetWidth, 1, False);
  Function_Add('tile_get_height', F_TileGetHeight, 1, False);
  Function_Add('tile_get_depth', F_TileGetDepth, 1, False);
  Function_Add('tile_get_visible', F_TileGetVisible, 1, False);
  Function_Add('tile_get_xscale', F_TileGetXScale, 1, False);
  Function_Add('tile_get_yscale', F_TileGetYScale, 1, False);
  Function_Add('tile_get_blend', F_TileGetBlend, 1, False);
  Function_Add('tile_get_alpha', F_TileGetAlpha, 1, False);
  Function_Add('tile_get_background', F_TileGetBackground, 1, False);
  Function_Add('tile_set_visible', F_TileSetVisible, 2, False);
  Function_Add('tile_set_background', F_TileSetBackground, 2, False);
  Function_Add('tile_set_region', F_TileSetRegion, 5, False);
  Function_Add('tile_set_position', F_TileSetPosition, 3, False);
  Function_Add('tile_set_depth', F_TileSetDepth, 2, False);
  Function_Add('tile_set_scale', F_TileSetScale, 3, False);
  Function_Add('tile_set_blend', F_TileSetBlend, 2, True);
  Function_Add('tile_set_alpha', F_TileSetAlpha, 2, False);
  Function_Add('tile_add', F_TileAdd, 8, False);
  Function_Add('tile_find', F_TileFind, 3, False);
  Function_Add('tile_exists', F_TileExists, 1, False);
  Function_Add('tile_delete', F_TileDelete, 1, False);
  Function_Add('tile_delete_at', F_TileDeleteAt, 3, False);
  Function_Add('tile_layer_hide', F_TileLayerHide, 1, False);
  Function_Add('tile_layer_show', F_TileLayerShow, 1, False);
  Function_Add('tile_layer_delete', F_TileLayerDelete, 1, False);
  Function_Add('tile_layer_shift', F_TileLayerShift, 3, False);
  Function_Add('tile_layer_find', F_TileLayerFind, 3, False);
  Function_Add('tile_layer_delete_at', F_TileLayerDeleteAt, 3, False);
  Function_Add('tile_layer_depth', F_TileLayerDepth, 2, False);

  Function_Add('surface_create', F_SurfaceCreate, 2, True);
  Function_Add('surface_create_ext', F_SurfaceCreateExt, 2, True);
  Function_Add('surface_free', F_SurfaceFree, 1, True);
  Function_Add('surface_exists', F_SurfaceExists, 1, True);
  Function_Add('surface_get_width', F_SurfaceGetWidth, 1, True);
  Function_Add('surface_get_height', F_SurfaceGetHeight, 1, True);
  Function_Add('surface_get_texture', F_SurfaceGetTexture, 1, True);
  Function_Add('surface_set_target', F_SurfaceSetTarget, 1, True);
  Function_Add('surface_reset_target', F_SurfaceResetTarget, 0, True);
  Function_Add('draw_surface', F_DrawSurface, 3, True);
  Function_Add('draw_surface_ext', F_DrawSurfaceExt, 8, True);
  Function_Add('draw_surface_stretched', F_DrawSurfaceStretched, 5, True);
  Function_Add('draw_surface_stretched_ext', F_DrawSurfaceStretchedExt, 7, True);
  Function_Add('draw_surface_part', F_DrawSurfacePart, 7, True);
  Function_Add('draw_surface_part_ext', F_DrawSurfacePartExt, 11, True);
  Function_Add('draw_surface_general', F_DrawSurfaceGeneral, 15, True);
  Function_Add('draw_surface_tiled', F_DrawSurfaceTiled, 3, True);
  Function_Add('draw_surface_tiled_ext', F_DrawSurfaceTiledExt, 7, True);
  Function_Add('surface_save', F_SurfaceSave, 2, True);
  Function_Add('surface_save_part', F_SurfaceSavePart, 6, True);
  Function_Add('surface_getpixel', F_SurfaceGetPixel, 3, True);
  Function_Add('surface_copy', F_SurfaceCopy, 4, True);
  Function_Add('surface_copy_part', F_SurfaceCopyPart, 8, True);
end;

initialization
  InitGraphicFunctions;

end.
