unit Function_Resource;

{$mode delphi}

interface

uses
  SysUtils, Classes, Types, Graphics,
  Code_Main, Instance_Class;

function F_SpriteExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteGetNumber(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteGetWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteGetHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteGetTransparent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteGetSmooth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteGetPreload(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteGetXOffset(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteGetYOffset(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteGetBBoxMode(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteGetBBoxLeft(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteGetBBoxRight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteGetBBoxTop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteGetBBoxBottom(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteGetPrecise(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteSetOffset(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteSetBBoxMode(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteSetBBox(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteSetPrecise(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteSetAlphaFromSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteCreateFromScreen(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteAddFromScreen(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteCreateFromSurface(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteAddFromSurface(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteReplace(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteAddAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteReplaceAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteDuplicate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteAssign(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteMerge(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SpriteSave(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_BackgroundExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundGetWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundGetHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundGetTransparent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundGetSmooth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundGetPreload(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundSetAlphaFromBackground(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundCreateFromScreen(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundCreateFromSurface(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundCreateColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundCreateGradient(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundAddAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundReplace(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundReplaceAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundDuplicate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundAssign(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_BackgroundSave(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_SoundExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SoundGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SoundGetKind(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SoundGetPreload(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SoundDiscard(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SoundRestore(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SoundAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SoundReplace(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_SoundDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_FontExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_FontGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_FontGetFontName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_FontGetSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_FontGetBold(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_FontGetItalic(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_FontGetFirst(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_FontGetLast(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_FontAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_FontAddSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_FontReplace(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_FontReplaceSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_FontDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_PathExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathGetLength(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathGetKind(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathGetClosed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathGetPrecision(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathGetNumber(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathGetPointX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathGetPointY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathGetPointSpeed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathGetX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathGetY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathGetSpeed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathSetKind(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathSetClosed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathSetPrecision(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathDuplicate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathAssign(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathAppend(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathAddPoint(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathInsertPoint(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathChangePoint(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathDeletePoint(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathClearPoints(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathReverse(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathMirror(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathFlip(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathRotate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathScale(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_PathShift(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_ScriptExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ScriptGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ScriptGetText(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ScriptExecute(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_TimeLineExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TimeLineGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TimeLineAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TimeLineDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TimeLineMomentClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_TimeLineMomentAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_ObjectExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectGetSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectGetSolid(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectGetVisible(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectGetDepth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectGetPersistent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectGetMask(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectGetParent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectIsAncestor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectSetSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectSetSolid(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectSetVisible(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectSetDepth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectSetPersistent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectSetMask(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectSetParent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectEventClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_ObjectEventAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

function F_RoomExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomSetWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomSetHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomSetCaption(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomSetPersistent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomSetCode(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomSetBackgroundColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomSetBackground(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomSetView(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomSetViewEnabled(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomDuplicate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomAssign(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomInstanceAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomInstanceClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomTileAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomTileAddExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
function F_RoomTileClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;

procedure InitResourceFunctions;

implementation

uses
  Code_Function, Code_Error, Run_Global,
  Sprite_Class, Sprite_Main,
  Background_Class, Background_Main,
  Sound_Class, Sound_Main,
  Font_Class, Font_Main,
  Path_Class, Path_Main,
  Script_Class, Script_Main,
  Timeline_Class, Timeline_Main,
  Object_Class, Object_Main, Object_Lists,
  Room_Class, Room_Main,
  Event_Class, Action_Class,
  Graphics_OpenGL, Graphics_Surface;

// =========================================================================
// Sprite resource functions
// =========================================================================

function F_SpriteExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Sprite_Exists(Round(args[0].val)) then
    Result.val := 1;
end;

function F_SpriteGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := Sprite_Name(Round(args[0].val));
end;

function F_SpriteGetNumber(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    Result.val := Sprite_Data(ind).i_numb;
end;

function F_SpriteGetWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    Result.val := Sprite_Data(ind).i_w;
end;

function F_SpriteGetHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    Result.val := Sprite_Data(ind).i_h;
end;

function F_SpriteGetTransparent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    if Sprite_Data(ind).i_transp then Result.val := 1 else Result.val := 0;
end;

function F_SpriteGetSmooth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    if Sprite_Data(ind).i_smooth then Result.val := 1 else Result.val := 0;
end;

function F_SpriteGetPreload(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    if Sprite_Data(ind).i_preload then Result.val := 1 else Result.val := 0;
end;

function F_SpriteGetXOffset(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    Result.val := Sprite_Data(ind).i_xorig;
end;

function F_SpriteGetYOffset(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    Result.val := Sprite_Data(ind).i_yorig;
end;

function F_SpriteGetBBoxMode(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    Result.val := Sprite_Data(ind).i_bboxmode;
end;

function F_SpriteGetBBoxLeft(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    Result.val := Sprite_Data(ind).i_bbox.Left;
end;

function F_SpriteGetBBoxRight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    Result.val := Sprite_Data(ind).i_bbox.Right;
end;

function F_SpriteGetBBoxTop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    Result.val := Sprite_Data(ind).i_bbox.Top;
end;

function F_SpriteGetBBoxBottom(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    Result.val := Sprite_Data(ind).i_bbox.Bottom;
end;

function F_SpriteGetPrecise(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    if Sprite_Data(ind).i_colcheck then Result.val := 1 else Result.val := 0;
end;

function F_SpriteSetOffset(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
  begin
    Sprite_Data(ind).i_xorig := Round(args[1].val);
    Sprite_Data(ind).i_yorig := Round(args[2].val);
  end;
end;

function F_SpriteSetBBoxMode(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    Sprite_Data(ind).Set_BoundingBoxMode(Round(args[1].val));
end;

function F_SpriteSetBBox(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    Sprite_Data(ind).Set_BoundingBox(Rect(Round(args[1].val), Round(args[2].val),
      Round(args[3].val), Round(args[4].val)));
end;

function F_SpriteSetPrecise(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Sprite_Exists(ind) then
    Sprite_Data(ind).Set_CollisionChecking(args[1].val >= 0.5);
end;

function F_SpriteSetAlphaFromSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind1, ind2: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind1 := Round(args[0].val);
  ind2 := Round(args[1].val);
  if Sprite_Exists(ind1) and Sprite_Exists(ind2) then
    Sprite_Data(ind1).SetAlphaFromSprite(Sprite_Data(ind2));
end;

function F_SpriteCreateFromScreen(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  bmp: TBitmap;
begin
  Result.kind := VALUE_REAL;
  ind := Sprite_AddEmpty;
  Result.val := ind;
  bmp := GR_D3D_Screenshot_Part(Round(args[0].val), Round(args[1].val),
    Round(args[2].val), Round(args[3].val));
  Sprite_Data(ind).CreateFromBitmap(bmp, args[4].val > 0.5, args[5].val > 0.5,
    args[6].val > 0.5, args[7].val > 0.5, Round(args[8].val), Round(args[9].val), False);
  bmp.Free;
end;

function F_SpriteAddFromScreen(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  bmp: TBitmap;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to add to non-existing sprite.', False);
    Exit;
  end;
  bmp := GR_D3D_Screenshot_Part(Round(args[1].val), Round(args[2].val),
    Round(args[3].val), Round(args[4].val));
  Sprite_Data(ind).AddFromBitmap(bmp, False);
  bmp.Free;
end;

function F_SpriteCreateFromSurface(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  bmp: TBitmap;
begin
  Result.kind := VALUE_REAL;
  ind := Sprite_AddEmpty;
  Result.val := ind;
  bmp := GR_Surface_Screenshot_Part(Round(args[0].val), Round(args[1].val),
    Round(args[2].val), Round(args[3].val), Round(args[4].val));
  Sprite_Data(ind).CreateFromBitmap(bmp, args[5].val > 0.5, args[6].val > 0.5,
    args[7].val > 0.5, args[8].val > 0.5, Round(args[9].val), Round(args[10].val), True);
  bmp.Free;
end;

function F_SpriteAddFromSurface(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  bmp: TBitmap;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to add to non-existing sprite.', False);
    Exit;
  end;
  bmp := GR_Surface_Screenshot_Part(Round(args[1].val), Round(args[2].val),
    Round(args[3].val), Round(args[4].val), Round(args[5].val));
  Sprite_Data(ind).AddFromBitmap(bmp, True);
  bmp.Free;
end;

function F_SpriteAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Sprite_Add(args[0].str, Round(args[1].val),
    args[2].val >= 0.5, args[3].val >= 0.5, args[4].val > 0.5, args[5].val > 0.5,
    Round(args[6].val), Round(args[7].val));
end;

function F_SpriteReplace(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to replace non-existing sprite.', False);
    Exit;
  end;
  if Sprite_Replace(ind, args[1].str, Round(args[2].val),
    args[3].val >= 0.5, args[4].val >= 0.5, args[5].val > 0.5, args[6].val > 0.5,
    Round(args[7].val), Round(args[8].val)) then
    Result.val := 1
  else
    Result.val := 0;
end;

function F_SpriteAddAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Sprite_Add_Alpha(args[0].str, Round(args[1].val),
    args[2].val >= 0.5, args[3].val > 0.5, Round(args[4].val), Round(args[5].val));
end;

function F_SpriteReplaceAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to replace non-existing sprite.', False);
    Exit;
  end;
  if Sprite_Replace_Alpha(ind, args[1].str, Round(args[2].val),
    args[3].val >= 0.5, args[4].val > 0.5, Round(args[5].val), Round(args[6].val)) then
    Result.val := 1
  else
    Result.val := 0;
end;

function F_SpriteDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to delete non-existing sprite.', False);
    Exit;
  end;
  if Sprite_Delete(ind) then Result.val := 1 else Result.val := 0;
end;

function F_SpriteDuplicate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to duplicate non-existing sprite.', False);
    Exit;
  end;
  Result.val := Sprite_Duplicate(ind);
end;

function F_SpriteAssign(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if not Sprite_Assign(Round(args[0].val), Round(args[1].val)) then
    Error_Show_Action('Error assigning a sprite.', False);
end;

function F_SpriteMerge(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind1, ind2: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind1 := Round(args[0].val);
  ind2 := Round(args[1].val);
  if not Sprite_Exists(ind1) then
  begin
    Error_Show_Action('Trying to merge to non-existing sprite.', False);
    Exit;
  end;
  if not Sprite_Exists(ind2) then
  begin
    Error_Show_Action('Trying to merge from non-existing sprite.', False);
    Exit;
  end;
  Sprite_Data(ind1).AddFromSprite(Sprite_Data(ind2));
end;

function F_SpriteSave(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  bmp: TBitmap;
  fname: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Sprite_Exists(ind) then
  begin
    Error_Show_Action('Trying to save non-existing sprite bitmap.', False);
    Exit;
  end;
  if args[2].str = '' then
  begin
    Error_Show_Action('Trying to save sprite bitmap to empty image file name.', False);
    Exit;
  end;
  bmp := Sprite_Data(ind).GetBitmap24(Round(args[1].val));
  if bmp <> nil then
  begin
    try
      fname := args[2].str;
      {$IFDEF DARWIN}
      fname := StringReplace(fname, '\', '/', [rfReplaceAll]);
      {$ENDIF}
      fname := ExpandFileName(fname);
      bmp.SaveToFile(fname);
    except
    end;
    bmp.Free;
  end;
end;

// =========================================================================
// Background resource functions
// =========================================================================

function F_BackgroundExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Background_Exists(Round(args[0].val)) then
    Result.val := 1;
end;

function F_BackgroundGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := Background_Name(Round(args[0].val));
end;

function F_BackgroundGetWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Background_Exists(ind) then
    Result.val := Background_Data(ind).i_w;
end;

function F_BackgroundGetHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Background_Exists(ind) then
    Result.val := Background_Data(ind).i_h;
end;

function F_BackgroundGetTransparent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Background_Exists(ind) then
    if Background_Data(ind).i_transp then Result.val := 1 else Result.val := 0;
end;

function F_BackgroundGetSmooth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Background_Exists(ind) then
    if Background_Data(ind).i_smooth then Result.val := 1 else Result.val := 0;
end;

function F_BackgroundGetPreload(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Background_Exists(ind) then
    if Background_Data(ind).i_preload then Result.val := 1 else Result.val := 0;
end;

function F_BackgroundSetAlphaFromBackground(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind1, ind2: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind1 := Round(args[0].val);
  ind2 := Round(args[1].val);
  if Background_Exists(ind1) and Background_Exists(ind2) then
    Background_Data(ind1).SetAlphaFromBackground(Background_Data(ind2));
end;

function F_BackgroundCreateFromScreen(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  bmp: TBitmap;
begin
  Result.kind := VALUE_REAL;
  ind := Background_AddEmpty;
  Result.val := ind;
  bmp := GR_D3D_Screenshot_Part(Round(args[0].val), Round(args[1].val),
    Round(args[2].val), Round(args[3].val));
  Background_Data(ind).CreateFromBitmap(bmp, args[4].val > 0.5, args[5].val > 0.5,
    args[6].val > 0.5, False);
  bmp.Free;
end;

function F_BackgroundCreateFromSurface(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  bmp: TBitmap;
begin
  Result.kind := VALUE_REAL;
  ind := Background_AddEmpty;
  Result.val := ind;
  bmp := GR_Surface_Screenshot_Part(Round(args[0].val), Round(args[1].val),
    Round(args[2].val), Round(args[3].val), Round(args[4].val));
  Background_Data(ind).CreateFromBitmap(bmp, args[5].val > 0.5, args[6].val > 0.5,
    args[7].val > 0.5, True);
  bmp.Free;
end;

function F_BackgroundCreateColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  ind := Background_AddEmpty;
  Result.val := ind;
  Background_Data(ind).CreateColor(Round(args[0].val), Round(args[1].val),
    TColor(Round(args[2].val)), args[3].val > 0.5);
end;

function F_BackgroundCreateGradient(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  ind := Background_AddEmpty;
  Result.val := ind;
  Background_Data(ind).CreateGradient(Round(args[0].val), Round(args[1].val),
    TColor(Round(args[2].val)), TColor(Round(args[3].val)),
    Round(args[4].val), args[5].val > 0.5);
end;

function F_BackgroundAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Background_Add(args[0].str, args[1].val >= 0.5, args[2].val >= 0.5, args[3].val > 0.5);
end;

function F_BackgroundAddAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Background_Add_Alpha(args[0].str, args[1].val >= 0.5);
end;

function F_BackgroundReplace(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Background_Exists(ind) then
  begin
    Error_Show_Action('Trying to replace non-existing background.', False);
    Exit;
  end;
  if Background_Replace(ind, args[1].str, args[2].val >= 0.5, args[3].val >= 0.5, args[4].val > 0.5) then
    Result.val := 1
  else
    Result.val := 0;
end;

function F_BackgroundReplaceAlpha(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Background_Exists(ind) then
  begin
    Error_Show_Action('Trying to replace non-existing background.', False);
    Exit;
  end;
  if Background_Replace_Alpha(ind, args[1].str, args[2].val >= 0.5) then
    Result.val := 1
  else
    Result.val := 0;
end;

function F_BackgroundDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Background_Exists(ind) then
  begin
    Error_Show_Action('Trying to delete non-existing background.', False);
    Exit;
  end;
  if Background_Delete(ind) then Result.val := 1 else Result.val := 0;
end;

function F_BackgroundDuplicate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Background_Exists(ind) then
  begin
    Error_Show_Action('Trying to duplicate non-existing background.', False);
    Exit;
  end;
  Result.val := Background_Duplicate(ind);
end;

function F_BackgroundAssign(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if not Background_Assign(Round(args[0].val), Round(args[1].val)) then
    Error_Show_Action('Error assigning a background.', False);
end;

function F_BackgroundSave(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
  bmp: TBitmap;
  fname: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Background_Exists(ind) then
  begin
    Error_Show_Action('Trying to save non-existing background bitmap.', False);
    Exit;
  end;
  if args[1].str = '' then
  begin
    Error_Show_Action('Trying to save background bitmap to empty image file name.', False);
    Exit;
  end;
  bmp := Background_Data(ind).GetBitmap24;
  if bmp <> nil then
  begin
    try
      fname := args[1].str;
      {$IFDEF DARWIN}
      fname := StringReplace(fname, '\', '/', [rfReplaceAll]);
      {$ENDIF}
      fname := ExpandFileName(fname);
      bmp.SaveToFile(fname);
    except
    end;
    bmp.Free;
  end;
end;

// =========================================================================
// Sound resource functions
// =========================================================================

function F_SoundExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Sound_Exists(Round(args[0].val)) then
    Result.val := 1;
end;

function F_SoundGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := Sound_Name(Round(args[0].val));
end;

function F_SoundGetKind(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Sound_Exists(ind) then
    Result.val := Sound_Data(ind).s_kind;
end;

function F_SoundGetPreload(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Sound_Exists(ind) then
    if Sound_Data(ind).s_preload then Result.val := 1 else Result.val := 0;
end;

function F_SoundDiscard(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  snd := Sound_Data(Round(args[0].val));
  if snd <> nil then
    snd.Discard;
end;

function F_SoundRestore(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  snd: CSound;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  snd := Sound_Data(Round(args[0].val));
  if snd <> nil then
    snd.Restore;
end;

function F_SoundAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Sound_Add(args[0].str, Round(args[1].val), args[2].val >= 0.5);
end;

function F_SoundReplace(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Sound_Exists(ind) then
  begin
    Error_Show_Action('Trying to replace non-existing sound.', False);
    Exit;
  end;
  if Sound_Replace(ind, args[1].str, Round(args[2].val), args[3].val >= 0.5) then
    Result.val := 1
  else
    Result.val := 0;
end;

function F_SoundDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Sound_Exists(ind) then
  begin
    Error_Show_Action('Trying to delete non-existing sound.', False);
    Exit;
  end;
  if Sound_Delete(ind) then Result.val := 1 else Result.val := 0;
end;

// =========================================================================
// Font resource functions
// =========================================================================

function F_FontExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Font_Exists(Round(args[0].val)) then
    Result.val := 1;
end;

function F_FontGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := Font_Name(Round(args[0].val));
end;

function F_FontGetFontName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_STRING;
  Result.str := '';
  ind := Round(args[0].val);
  if Font_Exists(ind) then
    Result.str := Font_Data(ind).s_name;
end;

function F_FontGetSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Font_Exists(ind) then
    Result.val := Font_Data(ind).s_size;
end;

function F_FontGetBold(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Font_Exists(ind) then
    if Font_Data(ind).s_bold then Result.val := 1 else Result.val := 0;
end;

function F_FontGetItalic(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Font_Exists(ind) then
    if Font_Data(ind).s_italic then Result.val := 1 else Result.val := 0;
end;

function F_FontGetFirst(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Font_Exists(ind) then
    Result.val := Font_Data(ind).s_first;
end;

function F_FontGetLast(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Font_Exists(ind) then
    Result.val := Font_Data(ind).s_last;
end;

function F_FontAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Font_Add(args[0].str, Round(args[1].val), args[2].val >= 0.5,
    args[3].val >= 0.5, Round(args[4].val), Round(args[5].val));
end;

function F_FontAddSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  spr: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  spr := Round(args[0].val);
  if not Sprite_Exists(spr) then
  begin
    Error_Show_Action('Trying to create font from non-existing sprite.', False);
    Exit;
  end;
  Result.val := Font_AddSprite(spr, Round(args[1].val), args[2].val >= 0.5, Round(args[3].val));
end;

function F_FontReplace(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Font_Exists(ind) then
  begin
    Error_Show_Action('Trying to replace non-existing font.', False);
    Exit;
  end;
  if Font_Replace(ind, args[1].str, Round(args[2].val), args[3].val >= 0.5,
    args[4].val >= 0.5, Round(args[5].val), Round(args[6].val)) then
    Result.val := 1
  else
    Result.val := 0;
end;

function F_FontReplaceSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, spr: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Font_Exists(ind) then
  begin
    Error_Show_Action('Trying to replace non-existing font.', False);
    Exit;
  end;
  spr := Round(args[1].val);
  if not Sprite_Exists(spr) then
  begin
    Error_Show_Action('Trying to replace font from non-existing sprite.', False);
    Exit;
  end;
  if Font_ReplaceSprite(ind, spr, Round(args[2].val), args[3].val >= 0.5, Round(args[4].val)) then
    Result.val := 1
  else
    Result.val := 0;
end;

function F_FontDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Font_Exists(ind) then
  begin
    Error_Show_Action('Trying to delete non-existing font.', False);
    Exit;
  end;
  if Font_Delete(ind) then Result.val := 1 else Result.val := 0;
end;

// =========================================================================
// Path resource functions
// =========================================================================

function F_PathExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Path_Exists(Round(args[0].val)) then
    Result.val := 1;
end;

function F_PathGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := Path_Name(Round(args[0].val));
end;

function F_PathGetLength(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Result.val := Path_Data(ind).i_length;
end;

function F_PathGetKind(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Result.val := Path_Data(ind).i_kind;
end;

function F_PathGetClosed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    if Path_Data(ind).i_closed then Result.val := 1 else Result.val := 0;
end;

function F_PathGetPrecision(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Result.val := Path_Data(ind).i_precision;
end;

function F_PathGetNumber(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Result.val := Path_Data(ind).i_count;
end;

function F_PathGetPointX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Result.val := Path_Data(ind).GetPoint(Round(args[1].val)).x;
end;

function F_PathGetPointY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Result.val := Path_Data(ind).GetPoint(Round(args[1].val)).y;
end;

function F_PathGetPointSpeed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Result.val := Path_Data(ind).GetPoint(Round(args[1].val)).speed;
end;

function F_PathGetX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Result.val := Path_Data(ind).XPosition(args[1].val);
end;

function F_PathGetY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Result.val := Path_Data(ind).YPosition(args[1].val);
end;

function F_PathGetSpeed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Result.val := Path_Data(ind).Speed(args[1].val);
end;

function F_PathSetKind(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Path_Data(ind).SetKind(Round(args[1].val));
end;

function F_PathSetClosed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Path_Data(ind).SetClosed(args[1].val >= 0.5);
end;

function F_PathSetPrecision(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Path_Data(ind).SetPrecision(Round(args[1].val));
end;

function F_PathAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Path_Add;
end;

function F_PathDuplicate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Path_Exists(ind) then
  begin
    Error_Show_Action('Trying to duplicate non-existing path.', False);
    Exit;
  end;
  Result.val := Path_Duplicate(ind);
end;

function F_PathAssign(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if not Path_Assign(Round(args[0].val), Round(args[1].val)) then
    Error_Show_Action('Error assigning a path.', False);
end;

function F_PathAppend(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind1, ind2: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind1 := Round(args[0].val);
  ind2 := Round(args[1].val);
  if not Path_Exists(ind1) then
  begin
    Error_Show_Action('Appending to non-existing path.', False);
    Exit;
  end;
  if not Path_Exists(ind2) then
  begin
    Error_Show_Action('Appending a non-existing path.', False);
    Exit;
  end;
  Path_Data(ind1).Append(Path_Data(ind2));
end;

function F_PathDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Path_Exists(ind) then
  begin
    Error_Show_Action('Trying to delete non-existing path.', False);
    Exit;
  end;
  if Path_Delete(ind) then Result.val := 1 else Result.val := 0;
end;

function F_PathAddPoint(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Path_Data(ind).AddPoint(args[1].val, args[2].val, args[3].val);
end;

function F_PathInsertPoint(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Path_Data(ind).InsertPoint(Round(args[1].val), args[2].val, args[3].val, args[4].val);
end;

function F_PathChangePoint(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Path_Data(ind).ChangePoint(Round(args[1].val), args[2].val, args[3].val, args[4].val);
end;

function F_PathDeletePoint(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Path_Data(ind).DeletePoint(Round(args[1].val));
end;

function F_PathClearPoints(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Path_Data(ind).Clear;
end;

function F_PathReverse(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Path_Data(ind).Reverse;
end;

function F_PathMirror(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Path_Data(ind).Mirror;
end;

function F_PathFlip(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Path_Data(ind).Flip;
end;

function F_PathRotate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Path_Data(ind).Rotate(args[1].val);
end;

function F_PathScale(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Path_Data(ind).Scale(args[1].val, args[2].val);
end;

function F_PathShift(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Path_Exists(ind) then
    Path_Data(ind).Shift(args[1].val, args[2].val);
end;

// =========================================================================
// Script resource functions
// =========================================================================

function F_ScriptExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Script_Exists(Round(args[0].val)) then
    Result.val := 1;
end;

function F_ScriptGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := Script_Name(Round(args[0].val));
end;

function F_ScriptGetText(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_STRING;
  Result.str := '';
  ind := Round(args[0].val);
  if Script_Exists(ind) then
    Result.str := Script_Data(ind).GetText;
end;

function F_ScriptExecute(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  sargs: array[0..15] of RValue;
  res: RValue;
  i, n: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  res.kind := VALUE_REAL;
  res.val := 0;
  if not Script_Exists(Round(args[0].val)) then
  begin
    Error_Show_Action('Trying to execute non-existing script.', False);
    Exit;
  end;
  n := numb;
  if n > 16 then
    n := 16;
  for i := 0 to High(sargs) do
  begin
    sargs[i].kind := VALUE_REAL;
    sargs[i].val := 0.0;
    sargs[i].str := '';
  end;
  for i := 0 to n - 1 do
    if i + 1 <= High(args) then
      sargs[i] := args[i + 1];
  Script_Perform(Round(args[0].val), inst, other, n - 1, sargs, res);
  if G_Code_Error_Occured then
    Error_Show_Action(Code_Error_String, False);
  Result := res;
end;

// =========================================================================
// TimeLine resource functions
// =========================================================================

function F_TimeLineExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if TimeLine_Exists(Round(args[0].val)) then
    Result.val := 1;
end;

function F_TimeLineGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := TimeLine_Name(Round(args[0].val));
end;

function F_TimeLineAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := TimeLine_Add;
end;

function F_TimeLineDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not TimeLine_Exists(ind) then
  begin
    Error_Show_Action('Trying to delete non-existing timeline.', False);
    Exit;
  end;
  if TimeLine_Delete(ind) then Result.val := 1 else Result.val := 0;
end;

function F_TimeLineMomentClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  tl: CTimeLine;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  tl := TimeLine_Data(Round(args[0].val));
  if tl <> nil then
    tl.DeleteMoment(Round(args[1].val));
end;

function F_TimeLineMomentAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  tl: CTimeLine;
  ev: CEvent;
  step, idx: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  tl := TimeLine_Data(Round(args[0].val));
  if tl <> nil then
  begin
    step := Round(args[1].val);
    if tl.Find(step) < 0 then
      tl.AddMoment(step);
    idx := tl.Find(step);
    ev := tl.GetEvent(idx);
    if ev <> nil then
    begin
      ev.AddCodeAction(args[2].str);
      ev.GetAction(ev.numb - 1).Compile;
    end;
  end;
end;

// =========================================================================
// Object resource functions
// =========================================================================

function F_ObjectExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Object_Exists(Round(args[0].val)) then
    Result.val := 1;
end;

function F_ObjectGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := Object_Name(Round(args[0].val));
end;

function F_ObjectGetSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Object_Exists(ind) then
    Result.val := Object_Data(ind).sprite_index;
end;

function F_ObjectGetSolid(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Object_Exists(ind) then
    if Object_Data(ind).solid then Result.val := 1 else Result.val := 0;
end;

function F_ObjectGetVisible(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Object_Exists(ind) then
    if Object_Data(ind).visible then Result.val := 1 else Result.val := 0;
end;

function F_ObjectGetDepth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Object_Exists(ind) then
    Result.val := Object_Data(ind).depth;
end;

function F_ObjectGetPersistent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Object_Exists(ind) then
    if Object_Data(ind).persistent then Result.val := 1 else Result.val := 0;
end;

function F_ObjectGetMask(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Object_Exists(ind) then
    Result.val := Object_Data(ind).mask;
end;

function F_ObjectGetParent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Object_Exists(ind) then
    Result.val := Object_Data(ind).parent;
end;

function F_ObjectIsAncestor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  cur, par: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  cur := Round(args[0].val);
  if Object_Exists(cur) then
  begin
    Result.val := 0;
    par := Round(args[1].val);
    repeat
      cur := Object_Data(cur).parent;
      if cur = par then
      begin
        Result.val := 1;
        Exit;
      end;
    until not Object_Exists(cur);
  end;
end;

function F_ObjectSetSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Object_Exists(ind) then
    Object_Data(ind).sprite_index := Round(args[1].val);
end;

function F_ObjectSetSolid(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Object_Exists(ind) then
    Object_Data(ind).solid := args[1].val >= 0.5;
end;

function F_ObjectSetVisible(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Object_Exists(ind) then
    Object_Data(ind).visible := args[1].val >= 0.5;
end;

function F_ObjectSetDepth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Object_Exists(ind) then
    Object_Data(ind).depth := Round(args[1].val);
end;

function F_ObjectSetPersistent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Object_Exists(ind) then
    Object_Data(ind).persistent := args[1].val >= 0.5;
end;

function F_ObjectSetMask(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Object_Exists(ind) then
    Object_Data(ind).mask := Round(args[1].val);
end;

function F_ObjectSetParent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind, par: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Object_Exists(ind) then
  begin
    par := Round(args[1].val);
    if par >= 0 then
    begin
      if not Object_Exists(par) then
      begin
        Error_Show_Action('Setting a non-existing parent.', False);
        Exit;
      end;
      if Object_Data(par).IsDecendentOf(ind) then
      begin
        Error_Show_Action('Creating a cycle in the parent relation.', False);
        Exit;
      end;
      Object_Data(ind).parent := par;
    end
    else
      Object_Data(ind).parent := -1;
    Create_Object_Lists;
  end;
end;

function F_ObjectAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Object_Add;
end;

function F_ObjectDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Object_Exists(ind) then
  begin
    Error_Show_Action('Trying to delete non-existing object.', False);
    Exit;
  end;
  if Object_Delete(ind) then Result.val := 1 else Result.val := 0;
end;

function F_ObjectEventClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  obj: CObject;
  ev: CEvent;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  obj := Object_Data(Round(args[0].val));
  if obj <> nil then
  begin
    ev := obj.GetEventDirect(Round(args[1].val), Round(args[2].val));
    if ev <> nil then
    begin
      ev.Clear;
      Create_Object_Lists;
    end;
  end;
end;

function F_ObjectEventAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  obj: CObject;
  ev: CEvent;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  obj := Object_Data(Round(args[0].val));
  if obj <> nil then
  begin
    ev := obj.CreateEvent(Round(args[1].val), Round(args[2].val));
    if ev <> nil then
    begin
      ev.AddCodeAction(args[3].str);
      ev.GetAction(ev.numb - 1).Compile;
      Create_Object_Lists;
    end;
  end;
end;

// =========================================================================
// Room resource functions
// =========================================================================

function F_RoomExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Room_Exists(Round(args[0].val)) then
    Result.val := 1;
end;

function F_RoomGetName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := Room_Name(Round(args[0].val));
end;

function F_RoomSetWidth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Room_Exists(ind) then
    Room_Data(ind).r_width := Round(args[1].val);
end;

function F_RoomSetHeight(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Room_Exists(ind) then
    Room_Data(ind).r_height := Round(args[1].val);
end;

function F_RoomSetCaption(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Room_Exists(ind) then
    Room_Data(ind).r_caption := args[1].str;
end;

function F_RoomSetPersistent(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Room_Exists(ind) then
    Room_Data(ind).r_persistent := args[1].val >= 0.5;
end;

function F_RoomSetCode(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Room_Exists(ind) then
    Room_Data(ind).r_code := args[1].str;
end;

function F_RoomSetBackgroundColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Room_Exists(ind) then
  begin
    Room_Data(ind).r_color := TColor(Round(args[1].val));
    Room_Data(ind).r_showcolor := args[2].val >= 0.5;
  end;
end;

function F_RoomSetBackground(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  rm, idx: Integer;
  bg: CBack;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  rm := Round(args[0].val);
  if Room_Exists(rm) then
  begin
    idx := Round(args[1].val);
    if (idx >= 0) and (idx < 8) then
    begin
      bg := Room_Data(rm).GetBackground(idx);
      bg.visible := args[2].val >= 0.5;
      bg.foreground := args[3].val >= 0.5;
      bg.index := Round(args[4].val);
      bg.x := args[5].val;
      bg.y := args[6].val;
      bg.htiled := args[7].val >= 0.5;
      bg.vtiled := args[8].val >= 0.5;
      bg.xscale := 1.0;
      bg.yscale := 1.0;
      bg.hspeed := args[9].val;
      bg.vspeed := args[10].val;
      bg.alpha := args[11].val;
    end;
  end;
end;

function F_RoomSetView(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  rm, idx: Integer;
  v: CView;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  rm := Round(args[0].val);
  if Room_Exists(rm) then
  begin
    idx := Round(args[1].val);
    if (idx >= 0) and (idx < 8) then
    begin
      v := Room_Data(rm).GetView(idx);
      v.visible := args[2].val >= 0.5;
      v.xview := Round(args[3].val);
      v.yview := Round(args[4].val);
      v.wview := Round(args[5].val);
      v.hview := Round(args[6].val);
      v.xport := Round(args[7].val);
      v.yport := Round(args[8].val);
      v.wport := Round(args[9].val);
      v.hport := Round(args[10].val);
      v.hborder := Round(args[11].val);
      v.vborder := Round(args[12].val);
      v.hspeed := Round(args[13].val);
      v.vspeed := Round(args[14].val);
      v.index := Round(args[15].val);
    end;
  end;
end;

function F_RoomSetViewEnabled(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Room_Exists(ind) then
    Room_Data(ind).r_enableviews := args[1].val >= 0.5;
end;

function F_RoomAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Room_Add;
end;

function F_RoomDuplicate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if not Room_Exists(ind) then
  begin
    Error_Show_Action('Trying to duplicate non-existing room.', False);
    Exit;
  end;
  Result.val := Room_Duplicate(ind);
end;

function F_RoomAssign(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if not Room_Assign(Round(args[0].val), Round(args[1].val)) then
    Error_Show_Action('Error assigning a room.', False);
end;

function F_RoomInstanceAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  ind := Round(args[0].val);
  if Room_Exists(ind) then
    Result.val := Room_Data(ind).AddInstance(args[1].val, args[2].val, Round(args[3].val)).i_id;
end;

function F_RoomInstanceClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Room_Exists(ind) then
    Room_Data(ind).ClearInstances;
end;

function F_RoomTileAdd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  t: RTile;
  rm: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  if not Background_Exists(Round(args[1].val)) then
  begin
    Error_Show_Action('Background does not exist.', False);
    Exit;
  end;
  t.index := Round(args[1].val);
  t.xo := Round(args[2].val);
  t.yo := Round(args[3].val);
  t.w := Round(args[4].val);
  t.h := Round(args[5].val);
  t.x := args[6].val;
  t.y := args[7].val;
  t.depth := args[8].val;
  t.xscale := 1.0;
  t.yscale := 1.0;
  t.blend := $FFFFFF;
  t.alpha := 1.0;
  t.visible := True;
  t.id := 0;
  rm := Round(args[0].val);
  if Room_Exists(rm) then
    Result.val := Room_Data(rm).AddTile(t);
end;

function F_RoomTileAddExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  t: RTile;
  rm: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  if not Background_Exists(Round(args[1].val)) then
  begin
    Error_Show_Action('Background does not exist.', False);
    Exit;
  end;
  t.index := Round(args[1].val);
  t.xo := Round(args[2].val);
  t.yo := Round(args[3].val);
  t.w := Round(args[4].val);
  t.h := Round(args[5].val);
  t.x := args[6].val;
  t.y := args[7].val;
  t.depth := args[8].val;
  t.xscale := args[9].val;
  t.yscale := args[10].val;
  t.blend := $FFFFFF;
  t.alpha := args[11].val;
  t.visible := True;
  t.id := 0;
  rm := Round(args[0].val);
  if Room_Exists(rm) then
    Result.val := Room_Data(rm).AddTile(t);
end;

function F_RoomTileClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if Room_Exists(ind) then
    Room_Data(ind).ClearTiles;
end;

// =========================================================================
// Registration
// =========================================================================

procedure InitResourceFunctions;
begin
  Function_Add('sprite_name', F_SpriteGetName, 1, False);
  Function_Add('sprite_exists', F_SpriteExists, 1, False);
  Function_Add('sprite_get_name', F_SpriteGetName, 1, False);
  Function_Add('sprite_get_number', F_SpriteGetNumber, 1, False);
  Function_Add('sprite_get_width', F_SpriteGetWidth, 1, False);
  Function_Add('sprite_get_height', F_SpriteGetHeight, 1, False);
  Function_Add('sprite_get_transparent', F_SpriteGetTransparent, 1, False);
  Function_Add('sprite_get_smooth', F_SpriteGetSmooth, 1, False);
  Function_Add('sprite_get_preload', F_SpriteGetPreload, 1, False);
  Function_Add('sprite_get_xoffset', F_SpriteGetXOffset, 1, False);
  Function_Add('sprite_get_yoffset', F_SpriteGetYOffset, 1, False);
  Function_Add('sprite_get_bbox_mode', F_SpriteGetBBoxMode, 1, False);
  Function_Add('sprite_get_bbox_left', F_SpriteGetBBoxLeft, 1, False);
  Function_Add('sprite_get_bbox_right', F_SpriteGetBBoxRight, 1, False);
  Function_Add('sprite_get_bbox_top', F_SpriteGetBBoxTop, 1, False);
  Function_Add('sprite_get_bbox_bottom', F_SpriteGetBBoxBottom, 1, False);
  Function_Add('sprite_get_precise', F_SpriteGetPrecise, 1, False);
  Function_Add('sprite_set_offset', F_SpriteSetOffset, 3, True);
  Function_Add('sprite_set_bbox_mode', F_SpriteSetBBoxMode, 2, True);
  Function_Add('sprite_set_bbox', F_SpriteSetBBox, 5, True);
  Function_Add('sprite_set_precise', F_SpriteSetPrecise, 2, True);
  Function_Add('sprite_set_alpha_from_sprite', F_SpriteSetAlphaFromSprite, 2, True);
  Function_Add('sprite_create_from_screen', F_SpriteCreateFromScreen, 10, True);
  Function_Add('sprite_add_from_screen', F_SpriteAddFromScreen, 5, True);
  Function_Add('sprite_create_from_surface', F_SpriteCreateFromSurface, 11, True);
  Function_Add('sprite_add_from_surface', F_SpriteAddFromSurface, 6, True);
  Function_Add('sprite_add', F_SpriteAdd, 8, True);
  Function_Add('sprite_replace', F_SpriteReplace, 9, True);
  Function_Add('sprite_add_alpha', F_SpriteAddAlpha, 6, True);
  Function_Add('sprite_replace_alpha', F_SpriteReplaceAlpha, 7, True);
  Function_Add('sprite_delete', F_SpriteDelete, 1, True);
  Function_Add('sprite_duplicate', F_SpriteDuplicate, 1, True);
  Function_Add('sprite_assign', F_SpriteAssign, 2, True);
  Function_Add('sprite_merge', F_SpriteMerge, 2, True);
  Function_Add('sprite_save', F_SpriteSave, 3, True);

  Function_Add('background_name', F_BackgroundGetName, 1, False);
  Function_Add('background_exists', F_BackgroundExists, 1, False);
  Function_Add('background_get_name', F_BackgroundGetName, 1, False);
  Function_Add('background_get_width', F_BackgroundGetWidth, 1, False);
  Function_Add('background_get_height', F_BackgroundGetHeight, 1, False);
  Function_Add('background_get_transparent', F_BackgroundGetTransparent, 1, False);
  Function_Add('background_get_smooth', F_BackgroundGetSmooth, 1, False);
  Function_Add('background_get_preload', F_BackgroundGetPreload, 1, False);
  Function_Add('background_set_alpha_from_background', F_BackgroundSetAlphaFromBackground, 2, True);
  Function_Add('background_create_from_screen', F_BackgroundCreateFromScreen, 7, True);
  Function_Add('background_create_from_surface', F_BackgroundCreateFromSurface, 8, True);
  Function_Add('background_create_color', F_BackgroundCreateColor, 4, True);
  Function_Add('background_create_gradient', F_BackgroundCreateGradient, 6, True);
  Function_Add('background_add', F_BackgroundAdd, 4, True);
  Function_Add('background_replace', F_BackgroundReplace, 5, True);
  Function_Add('background_add_alpha', F_BackgroundAddAlpha, 2, True);
  Function_Add('background_replace_alpha', F_BackgroundReplaceAlpha, 3, True);
  Function_Add('background_delete', F_BackgroundDelete, 1, True);
  Function_Add('background_duplicate', F_BackgroundDuplicate, 1, True);
  Function_Add('background_assign', F_BackgroundAssign, 2, True);
  Function_Add('background_save', F_BackgroundSave, 2, True);

  Function_Add('sound_name', F_SoundGetName, 1, False);
  Function_Add('sound_exists', F_SoundExists, 1, False);
  Function_Add('sound_get_name', F_SoundGetName, 1, False);
  Function_Add('sound_get_kind', F_SoundGetKind, 1, False);
  Function_Add('sound_get_preload', F_SoundGetPreload, 1, False);
  Function_Add('sound_discard', F_SoundDiscard, 1, False);
  Function_Add('sound_restore', F_SoundRestore, 1, False);
  Function_Add('sound_add', F_SoundAdd, 3, True);
  Function_Add('sound_replace', F_SoundReplace, 4, True);
  Function_Add('sound_delete', F_SoundDelete, 1, True);

  Function_Add('font_name', F_FontGetName, 1, False);
  Function_Add('font_exists', F_FontExists, 1, False);
  Function_Add('font_get_name', F_FontGetName, 1, False);
  Function_Add('font_get_fontname', F_FontGetFontName, 1, False);
  Function_Add('font_get_size', F_FontGetSize, 1, False);
  Function_Add('font_get_bold', F_FontGetBold, 1, False);
  Function_Add('font_get_italic', F_FontGetItalic, 1, False);
  Function_Add('font_get_first', F_FontGetFirst, 1, False);
  Function_Add('font_get_last', F_FontGetLast, 1, False);
  Function_Add('font_add', F_FontAdd, 6, True);
  Function_Add('font_replace', F_FontReplace, 7, True);
  Function_Add('font_add_sprite', F_FontAddSprite, 4, True);
  Function_Add('font_replace_sprite', F_FontReplaceSprite, 5, True);
  Function_Add('font_delete', F_FontDelete, 1, True);

  Function_Add('script_name', F_ScriptGetName, 1, False);
  Function_Add('script_exists', F_ScriptExists, 1, False);
  Function_Add('script_get_name', F_ScriptGetName, 1, False);
  Function_Add('script_get_text', F_ScriptGetText, 1, False);
  Function_Add('script_execute', F_ScriptExecute, -1, False);

  Function_Add('path_name', F_PathGetName, 1, False);
  Function_Add('path_exists', F_PathExists, 1, False);
  Function_Add('path_get_name', F_PathGetName, 1, False);
  Function_Add('path_get_length', F_PathGetLength, 1, False);
  Function_Add('path_get_kind', F_PathGetKind, 1, False);
  Function_Add('path_get_closed', F_PathGetClosed, 1, False);
  Function_Add('path_get_precision', F_PathGetPrecision, 1, False);
  Function_Add('path_get_number', F_PathGetNumber, 1, False);
  Function_Add('path_get_point_x', F_PathGetPointX, 2, False);
  Function_Add('path_get_point_y', F_PathGetPointY, 2, False);
  Function_Add('path_get_point_speed', F_PathGetPointSpeed, 2, False);
  Function_Add('path_get_x', F_PathGetX, 2, False);
  Function_Add('path_get_y', F_PathGetY, 2, False);
  Function_Add('path_get_speed', F_PathGetSpeed, 2, False);
  Function_Add('path_set_kind', F_PathSetKind, 2, True);
  Function_Add('path_set_closed', F_PathSetClosed, 2, True);
  Function_Add('path_set_precision', F_PathSetPrecision, 2, True);
  Function_Add('path_add', F_PathAdd, 0, True);
  Function_Add('path_duplicate', F_PathDuplicate, 1, True);
  Function_Add('path_assign', F_PathAssign, 2, True);
  Function_Add('path_append', F_PathAppend, 2, True);
  Function_Add('path_delete', F_PathDelete, 1, True);
  Function_Add('path_add_point', F_PathAddPoint, 4, True);
  Function_Add('path_insert_point', F_PathInsertPoint, 5, True);
  Function_Add('path_change_point', F_PathChangePoint, 5, True);
  Function_Add('path_delete_point', F_PathDeletePoint, 2, True);
  Function_Add('path_clear_points', F_PathClearPoints, 1, True);
  Function_Add('path_reverse', F_PathReverse, 1, True);
  Function_Add('path_mirror', F_PathMirror, 1, True);
  Function_Add('path_flip', F_PathFlip, 1, True);
  Function_Add('path_rotate', F_PathRotate, 2, True);
  Function_Add('path_scale', F_PathScale, 3, True);
  Function_Add('path_shift', F_PathShift, 3, True);

  Function_Add('timeline_name', F_TimeLineGetName, 1, False);
  Function_Add('timeline_exists', F_TimeLineExists, 1, False);
  Function_Add('timeline_get_name', F_TimeLineGetName, 1, False);
  Function_Add('timeline_add', F_TimeLineAdd, 0, True);
  Function_Add('timeline_delete', F_TimeLineDelete, 1, True);
  Function_Add('timeline_moment_clear', F_TimeLineMomentClear, 2, True);
  Function_Add('timeline_moment_add', F_TimeLineMomentAdd, 3, True);

  Function_Add('object_name', F_ObjectGetName, 1, False);
  Function_Add('object_exists', F_ObjectExists, 1, False);
  Function_Add('object_get_name', F_ObjectGetName, 1, False);
  Function_Add('object_get_sprite', F_ObjectGetSprite, 1, False);
  Function_Add('object_get_solid', F_ObjectGetSolid, 1, False);
  Function_Add('object_get_visible', F_ObjectGetVisible, 1, False);
  Function_Add('object_get_depth', F_ObjectGetDepth, 1, False);
  Function_Add('object_get_persistent', F_ObjectGetPersistent, 1, False);
  Function_Add('object_get_mask', F_ObjectGetMask, 1, False);
  Function_Add('object_get_parent', F_ObjectGetParent, 1, False);
  Function_Add('object_is_ancestor', F_ObjectIsAncestor, 2, False);
  Function_Add('object_set_sprite', F_ObjectSetSprite, 2, True);
  Function_Add('object_set_solid', F_ObjectSetSolid, 2, True);
  Function_Add('object_set_visible', F_ObjectSetVisible, 2, True);
  Function_Add('object_set_depth', F_ObjectSetDepth, 2, True);
  Function_Add('object_set_persistent', F_ObjectSetPersistent, 2, True);
  Function_Add('object_set_mask', F_ObjectSetMask, 2, True);
  Function_Add('object_set_parent', F_ObjectSetParent, 2, True);
  Function_Add('object_add', F_ObjectAdd, 0, True);
  Function_Add('object_delete', F_ObjectDelete, 1, True);
  Function_Add('object_event_clear', F_ObjectEventClear, 3, True);
  Function_Add('object_event_add', F_ObjectEventAdd, 4, True);

  Function_Add('room_name', F_RoomGetName, 1, False);
  Function_Add('room_exists', F_RoomExists, 1, False);
  Function_Add('room_get_name', F_RoomGetName, 1, False);
  Function_Add('room_set_width', F_RoomSetWidth, 2, True);
  Function_Add('room_set_height', F_RoomSetHeight, 2, True);
  Function_Add('room_set_caption', F_RoomSetCaption, 2, True);
  Function_Add('room_set_persistent', F_RoomSetPersistent, 2, True);
  Function_Add('room_set_code', F_RoomSetCode, 2, True);
  Function_Add('room_set_background_color', F_RoomSetBackgroundColor, 3, True);
  Function_Add('room_set_background', F_RoomSetBackground, 12, True);
  Function_Add('room_set_view', F_RoomSetView, 16, True);
  Function_Add('room_set_view_enabled', F_RoomSetViewEnabled, 2, True);
  Function_Add('room_add', F_RoomAdd, 0, True);
  Function_Add('room_duplicate', F_RoomDuplicate, 1, True);
  Function_Add('room_assign', F_RoomAssign, 2, True);
  Function_Add('room_instance_add', F_RoomInstanceAdd, 4, True);
  Function_Add('room_instance_clear', F_RoomInstanceClear, 1, True);
  Function_Add('room_tile_add', F_RoomTileAdd, 9, True);
  Function_Add('room_tile_add_ext', F_RoomTileAddExt, 12, True);
  Function_Add('room_tile_clear', F_RoomTileClear, 1, True);
end;

initialization
  InitResourceFunctions;

end.
