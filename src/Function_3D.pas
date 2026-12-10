unit Function_3D;

{$mode delphi}

interface

procedure Init3DFunctions;

implementation

uses
  Graphics,
  Code_Main, Code_Function, Instance_Class,
  Graphics_Direct3D, Graphics_3D, Graphics_3D_Model;

function F_D3DStart(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(GR_3D_Set_Mode(True));
end;

function F_D3DEnd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(GR_3D_Set_Mode(False));
end;

function F_D3DSetPerspective(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_D3D_Set_Perspective(args[0].val >= 0.5);
end;

function F_D3DSetHidden(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_D3D_Set_ZBuffer(args[0].val >= 0.5);
end;

function F_D3DSetZWriteEnable(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if GR_3D_Get_Mode then
    GR_D3D_Set_ZWriteEnable(args[0].val > 0.5);
end;

function F_D3DSetDepth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Set_Depth(args[0].val);
end;

function F_D3DSetLighting(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_D3D_Set_Lighting(args[0].val >= 0.5);
end;

function F_D3DSetShading(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_D3D_Set_Shading(args[0].val >= 0.5);
end;

function F_D3DSetFog(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_D3D_Set_Fog(args[0].val >= 0.5, TColor(Round(args[1].val)), args[2].val, args[3].val);
end;

function F_D3DSetCulling(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_D3D_Set_Culling(args[0].val >= 0.5);
end;

function F_D3DPrimitiveBegin(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Primitive_Begin(Round(args[0].val), -1);
end;

function F_D3DPrimitiveBeginTexture(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Primitive_Begin(Round(args[0].val), Round(args[1].val));
end;

function F_D3DPrimitiveEnd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Primitive_End;
end;

function F_D3DVertex(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Vertex(args[0].val, args[1].val, args[2].val);
end;

function F_D3DVertexColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Vertex_Color(args[0].val, args[1].val, args[2].val, TColor(Round(args[3].val)), args[4].val);
end;

function F_D3DVertexTexture(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Vertex_Texture(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val);
end;

function F_D3DVertexTextureColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Vertex_Texture_Color(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val,
    TColor(Round(args[5].val)), args[6].val);
end;

function F_D3DVertexNormal(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Vertex_N(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val, args[5].val);
end;

function F_D3DVertexNormalColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Vertex_N_Color(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val, args[5].val,
    TColor(Round(args[6].val)), args[7].val);
end;

function F_D3DVertexNormalTexture(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Vertex_N_Texture(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val, args[5].val,
    args[6].val, args[7].val);
end;

function F_D3DVertexNormalTextureColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Vertex_N_Texture_Color(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val, args[5].val,
    args[6].val, args[7].val, TColor(Round(args[8].val)), args[9].val);
end;

function F_D3DDrawBlock(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Draw_Block(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val, args[5].val,
    Round(args[6].val), args[7].val, args[8].val);
end;

function F_D3DDrawCylinder(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Draw_Cylinder(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val, args[5].val,
    Round(args[6].val), args[7].val, args[8].val, args[9].val >= 0.5, Round(args[10].val));
end;

function F_D3DDrawCone(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Draw_Cone(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val, args[5].val,
    Round(args[6].val), args[7].val, args[8].val, args[9].val >= 0.5, Round(args[10].val));
end;

function F_D3DDrawEllipsoid(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Draw_Ellipsoid(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val, args[5].val,
    Round(args[6].val), args[7].val, args[8].val, Round(args[9].val));
end;

function F_D3DDrawWall(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Draw_Wall(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val, args[5].val,
    Round(args[6].val), args[7].val, args[8].val);
end;

function F_D3DDrawFloor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Draw_Floor(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val, args[5].val,
    Round(args[6].val), args[7].val, args[8].val);
end;

function F_D3DSetProjection(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Projection_LookAt(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val, args[5].val,
    args[6].val, args[7].val, args[8].val);
end;

function F_D3DSetProjectionExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Projection_LookAt_Ext(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val, args[5].val,
    args[6].val, args[7].val, args[8].val, args[9].val, args[10].val, args[11].val, args[12].val);
end;

function F_D3DSetProjectionOrtho(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Projection_Ortho(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val);
end;

function F_D3DSetProjectionPerspective(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Projection_Perspective(args[0].val, args[1].val, args[2].val, args[3].val, args[4].val);
end;

function F_D3DTransformSetIdentity(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Transform_Set_Identity;
end;

function F_D3DTransformSetTranslation(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Transform_Set_Translation(args[0].val, args[1].val, args[2].val);
end;

function F_D3DTransformSetScaling(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Transform_Set_Scaling(args[0].val, args[1].val, args[2].val);
end;

function F_D3DTransformSetRotationX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Transform_Set_Rotation_X(args[0].val);
end;

function F_D3DTransformSetRotationY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Transform_Set_Rotation_Y(args[0].val);
end;

function F_D3DTransformSetRotationZ(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Transform_Set_Rotation_Z(args[0].val);
end;

function F_D3DTransformSetRotationAxis(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Transform_Set_Rotation_Axis(args[0].val, args[1].val, args[2].val, args[3].val);
end;

function F_D3DTransformAddTranslation(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Transform_Add_Translation(args[0].val, args[1].val, args[2].val);
end;

function F_D3DTransformAddScaling(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Transform_Add_Scaling(args[0].val, args[1].val, args[2].val);
end;

function F_D3DTransformAddRotationX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Transform_Add_Rotation_X(args[0].val);
end;

function F_D3DTransformAddRotationY(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Transform_Add_Rotation_Y(args[0].val);
end;

function F_D3DTransformAddRotationZ(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Transform_Add_Rotation_Z(args[0].val);
end;

function F_D3DTransformAddRotationAxis(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Transform_Add_Rotation_Axis(args[0].val, args[1].val, args[2].val, args[3].val);
end;

function F_D3DTransformStackClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Transform_Stack_Clear;
end;

function F_D3DTransformStackEmpty(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(GR_3D_Transform_Stack_Empty);
end;

function F_D3DTransformStackPush(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(GR_3D_Transform_Stack_Push);
end;

function F_D3DTransformStackPop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(GR_3D_Transform_Stack_Pop);
end;

function F_D3DTransformStackTop(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(GR_3D_Transform_Stack_Top);
end;

function F_D3DTransformStackDiscard(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(GR_3D_Transform_Stack_Discard);
end;

function F_D3DLightDefineAmbient(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if args[0].kind = VALUE_REAL then
    GR_3D_Light_Define_Ambient(TColor(Trunc(args[0].val)));
end;

function F_D3DLightDefineDirection(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Light_Define_Direction(Round(args[0].val), args[1].val, args[2].val, args[3].val,
    TColor(Round(args[4].val)));
end;

function F_D3DLightDefinePoint(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Light_Define_Point(Round(args[0].val), args[1].val, args[2].val, args[3].val, args[4].val,
    TColor(Round(args[5].val)));
end;

function F_D3DLightEnable(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3D_Light_Enable(Round(args[0].val), args[1].val >= 0.5);
end;

function F_D3DModelCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := GR_3DM_Create;
end;

function F_D3DModelDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Destroy(Round(args[0].val));
end;

function F_D3DModelClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Clear(Round(args[0].val));
end;

function F_D3DModelLoad(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_LoadFromFile(Round(args[0].val), args[1].str);
end;

function F_D3DModelSave(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_SaveToFile(Round(args[0].val), args[1].str);
end;

function F_D3DModelDraw(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Draw(Round(args[0].val), args[1].val, args[2].val, args[3].val, Round(args[4].val));
end;

function F_D3DModelPrimitiveBegin(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Primitive_Begin(Round(args[0].val), Round(args[1].val));
end;

function F_D3DModelPrimitiveEnd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Primitive_End(Round(args[0].val));
end;

function F_D3DModelVertex(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Vertex(Round(args[0].val), args[1].val, args[2].val, args[3].val);
end;

function F_D3DModelVertexColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Vertex_Color(Round(args[0].val), args[1].val, args[2].val, args[3].val,
    TColor(Round(args[4].val)), args[5].val);
end;

function F_D3DModelVertexTexture(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Vertex_Texture(Round(args[0].val), args[1].val, args[2].val, args[3].val,
    args[4].val, args[5].val);
end;

function F_D3DModelVertexTextureColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Vertex_Texture_Color(Round(args[0].val), args[1].val, args[2].val, args[3].val,
    args[4].val, args[5].val, TColor(Round(args[6].val)), args[7].val);
end;

function F_D3DModelVertexNormal(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Vertex_N(Round(args[0].val), args[1].val, args[2].val, args[3].val,
    args[4].val, args[5].val, args[6].val);
end;

function F_D3DModelVertexNormalColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Vertex_N_Color(Round(args[0].val), args[1].val, args[2].val, args[3].val,
    args[4].val, args[5].val, args[6].val, TColor(Round(args[7].val)), args[8].val);
end;

function F_D3DModelVertexNormalTexture(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Vertex_N_Texture(Round(args[0].val), args[1].val, args[2].val, args[3].val,
    args[4].val, args[5].val, args[6].val, args[7].val, args[8].val);
end;

function F_D3DModelVertexNormalTextureColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Vertex_N_Texture_Color(Round(args[0].val), args[1].val, args[2].val, args[3].val,
    args[4].val, args[5].val, args[6].val, args[7].val, args[8].val,
    TColor(Round(args[9].val)), args[10].val);
end;

function F_D3DModelBlock(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Block(Round(args[0].val), args[1].val, args[2].val, args[3].val,
    args[4].val, args[5].val, args[6].val, args[7].val, args[8].val);
end;

function F_D3DModelCylinder(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Cylinder(Round(args[0].val), args[1].val, args[2].val, args[3].val,
    args[4].val, args[5].val, args[6].val, args[7].val, args[8].val,
    args[9].val >= 0.5, Round(args[10].val));
end;

function F_D3DModelCone(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Cone(Round(args[0].val), args[1].val, args[2].val, args[3].val,
    args[4].val, args[5].val, args[6].val, args[7].val, args[8].val,
    args[9].val >= 0.5, Round(args[10].val));
end;

function F_D3DModelEllipsoid(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Ellipsoid(Round(args[0].val), args[1].val, args[2].val, args[3].val,
    args[4].val, args[5].val, args[6].val, args[7].val, args[8].val, Round(args[9].val));
end;

function F_D3DModelWall(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Wall(Round(args[0].val), args[1].val, args[2].val, args[3].val,
    args[4].val, args[5].val, args[6].val, args[7].val, args[8].val);
end;

function F_D3DModelFloor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  GR_3DM_Floor(Round(args[0].val), args[1].val, args[2].val, args[3].val,
    args[4].val, args[5].val, args[6].val, args[7].val, args[8].val);
end;

procedure Init3DFunctions;
begin
  Function_Add('d3d_start', F_D3DStart, 0, True);
  Function_Add('d3d_end', F_D3DEnd, 0, True);
  Function_Add('d3d_set_perspective', F_D3DSetPerspective, 1, True);
  Function_Add('d3d_set_hidden', F_D3DSetHidden, 1, True);
  Function_Add('d3d_set_zwriteenable', F_D3DSetZWriteEnable, 1, True);
  Function_Add('d3d_set_depth', F_D3DSetDepth, 1, True);
  Function_Add('d3d_set_lighting', F_D3DSetLighting, 1, True);
  Function_Add('d3d_set_shading', F_D3DSetShading, 1, True);
  Function_Add('d3d_set_fog', F_D3DSetFog, 4, True);
  Function_Add('d3d_set_culling', F_D3DSetCulling, 1, True);
  Function_Add('d3d_primitive_begin', F_D3DPrimitiveBegin, 1, True);
  Function_Add('d3d_primitive_begin_texture', F_D3DPrimitiveBeginTexture, 2, True);
  Function_Add('d3d_primitive_end', F_D3DPrimitiveEnd, 0, True);
  Function_Add('d3d_vertex', F_D3DVertex, 3, True);
  Function_Add('d3d_vertex_color', F_D3DVertexColor, 5, True);
  Function_Add('d3d_vertex_texture', F_D3DVertexTexture, 5, True);
  Function_Add('d3d_vertex_texture_color', F_D3DVertexTextureColor, 7, True);
  Function_Add('d3d_vertex_normal', F_D3DVertexNormal, 6, True);
  Function_Add('d3d_vertex_normal_color', F_D3DVertexNormalColor, 8, True);
  Function_Add('d3d_vertex_normal_texture', F_D3DVertexNormalTexture, 8, True);
  Function_Add('d3d_vertex_normal_texture_color', F_D3DVertexNormalTextureColor, 10, True);
  Function_Add('d3d_draw_block', F_D3DDrawBlock, 9, True);
  Function_Add('d3d_draw_cylinder', F_D3DDrawCylinder, 11, True);
  Function_Add('d3d_draw_cone', F_D3DDrawCone, 11, True);
  Function_Add('d3d_draw_ellipsoid', F_D3DDrawEllipsoid, 10, True);
  Function_Add('d3d_draw_wall', F_D3DDrawWall, 9, True);
  Function_Add('d3d_draw_floor', F_D3DDrawFloor, 9, True);
  Function_Add('d3d_set_projection', F_D3DSetProjection, 9, True);
  Function_Add('d3d_set_projection_ext', F_D3DSetProjectionExt, 13, True);
  Function_Add('d3d_set_projection_ortho', F_D3DSetProjectionOrtho, 5, True);
  Function_Add('d3d_set_projection_perspective', F_D3DSetProjectionPerspective, 5, True);
  Function_Add('d3d_transform_set_identity', F_D3DTransformSetIdentity, 0, True);
  Function_Add('d3d_transform_set_translation', F_D3DTransformSetTranslation, 3, True);
  Function_Add('d3d_transform_set_scaling', F_D3DTransformSetScaling, 3, True);
  Function_Add('d3d_transform_set_rotation_x', F_D3DTransformSetRotationX, 1, True);
  Function_Add('d3d_transform_set_rotation_y', F_D3DTransformSetRotationY, 1, True);
  Function_Add('d3d_transform_set_rotation_z', F_D3DTransformSetRotationZ, 1, True);
  Function_Add('d3d_transform_set_rotation_axis', F_D3DTransformSetRotationAxis, 4, True);
  Function_Add('d3d_transform_add_translation', F_D3DTransformAddTranslation, 3, True);
  Function_Add('d3d_transform_add_scaling', F_D3DTransformAddScaling, 3, True);
  Function_Add('d3d_transform_add_rotation_x', F_D3DTransformAddRotationX, 1, True);
  Function_Add('d3d_transform_add_rotation_y', F_D3DTransformAddRotationY, 1, True);
  Function_Add('d3d_transform_add_rotation_z', F_D3DTransformAddRotationZ, 1, True);
  Function_Add('d3d_transform_add_rotation_axis', F_D3DTransformAddRotationAxis, 4, True);
  Function_Add('d3d_transform_stack_clear', F_D3DTransformStackClear, 0, True);
  Function_Add('d3d_transform_stack_empty', F_D3DTransformStackEmpty, 0, True);
  Function_Add('d3d_transform_stack_push', F_D3DTransformStackPush, 0, True);
  Function_Add('d3d_transform_stack_pop', F_D3DTransformStackPop, 0, True);
  Function_Add('d3d_transform_stack_top', F_D3DTransformStackTop, 0, True);
  Function_Add('d3d_transform_stack_discard', F_D3DTransformStackDiscard, 0, True);
  Function_Add('d3d_light_define_ambient', F_D3DLightDefineAmbient, 1, True);
  Function_Add('d3d_light_define_direction', F_D3DLightDefineDirection, 5, True);
  Function_Add('d3d_light_define_point', F_D3DLightDefinePoint, 6, True);
  Function_Add('d3d_light_enable', F_D3DLightEnable, 2, True);
  Function_Add('d3d_model_create', F_D3DModelCreate, 0, True);
  Function_Add('d3d_model_destroy', F_D3DModelDestroy, 1, True);
  Function_Add('d3d_model_clear', F_D3DModelClear, 1, True);
  Function_Add('d3d_model_load', F_D3DModelLoad, 2, True);
  Function_Add('d3d_model_save', F_D3DModelSave, 2, True);
  Function_Add('d3d_model_draw', F_D3DModelDraw, 5, True);
  Function_Add('d3d_model_primitive_begin', F_D3DModelPrimitiveBegin, 2, True);
  Function_Add('d3d_model_primitive_end', F_D3DModelPrimitiveEnd, 1, True);
  Function_Add('d3d_model_vertex', F_D3DModelVertex, 4, True);
  Function_Add('d3d_model_vertex_color', F_D3DModelVertexColor, 6, True);
  Function_Add('d3d_model_vertex_texture', F_D3DModelVertexTexture, 6, True);
  Function_Add('d3d_model_vertex_texture_color', F_D3DModelVertexTextureColor, 8, True);
  Function_Add('d3d_model_vertex_normal', F_D3DModelVertexNormal, 7, True);
  Function_Add('d3d_model_vertex_normal_color', F_D3DModelVertexNormalColor, 9, True);
  Function_Add('d3d_model_vertex_normal_texture', F_D3DModelVertexNormalTexture, 9, True);
  Function_Add('d3d_model_vertex_normal_texture_color', F_D3DModelVertexNormalTextureColor, 11, True);
  Function_Add('d3d_model_block', F_D3DModelBlock, 9, True);
  Function_Add('d3d_model_cylinder', F_D3DModelCylinder, 11, True);
  Function_Add('d3d_model_cone', F_D3DModelCone, 11, True);
  Function_Add('d3d_model_ellipsoid', F_D3DModelEllipsoid, 10, True);
  Function_Add('d3d_model_wall', F_D3DModelWall, 9, True);
  Function_Add('d3d_model_floor', F_D3DModelFloor, 9, True);
end;

initialization
  Init3DFunctions;

end.
