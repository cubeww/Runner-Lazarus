unit Function_Particles;

{$mode delphi}

interface

procedure InitParticleFunctions;

implementation

uses
  Graphics,
  Code_Main, Code_Function, Instance_Class,
  Particle_Main, Particle_Effect;

function F_PartTypeCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := ParticleType_Create;
end;

function F_PartTypeDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Destroy(Round(args[0].val));
end;

function F_PartTypeExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(ParticleType_Exists(Round(args[0].val)));
end;

function F_PartTypeClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Clear(Round(args[0].val));
end;

function F_PartTypeShape(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Shape(Round(args[0].val), Round(args[1].val));
end;

function F_PartTypeSprite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Sprite(Round(args[0].val), Round(args[1].val),
    args[2].val >= 0.5, args[3].val >= 0.5, args[4].val >= 0.5);
end;

function F_PartTypeSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Size(Round(args[0].val), args[1].val, args[2].val, args[3].val, args[4].val);
end;

function F_PartTypeScale(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Scale(Round(args[0].val), args[1].val, args[2].val);
end;

function F_PartTypeLife(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Life(Round(args[0].val), Round(args[1].val), Round(args[2].val));
end;

function F_PartTypeStep(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Step(Round(args[0].val), Round(args[1].val), Round(args[2].val));
end;

function F_PartTypeDeath(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Death(Round(args[0].val), Round(args[1].val), Round(args[2].val));
end;

function F_PartTypeSpeed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Speed(Round(args[0].val), args[1].val, args[2].val, args[3].val, args[4].val);
end;

function F_PartTypeDirection(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Direction(Round(args[0].val), args[1].val, args[2].val, args[3].val, args[4].val);
end;

function F_PartTypeOrientation(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Orientation(Round(args[0].val), args[1].val, args[2].val, args[3].val, args[4].val,
    args[5].val >= 0.5);
end;

function F_PartTypeGravity(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Gravity(Round(args[0].val), args[1].val, args[2].val);
end;

function F_PartTypeColorMix(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Color_Mix(Round(args[0].val), TColor(Round(args[1].val)), TColor(Round(args[2].val)));
end;

function F_PartTypeColorRGB(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Color_RGB(Round(args[0].val), Round(args[1].val), Round(args[2].val),
    Round(args[3].val), Round(args[4].val), Round(args[5].val), Round(args[6].val));
end;

function F_PartTypeColorHSV(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Color_HSV(Round(args[0].val), Round(args[1].val), Round(args[2].val),
    Round(args[3].val), Round(args[4].val), Round(args[5].val), Round(args[6].val));
end;

function F_PartTypeColor1(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Color1(Round(args[0].val), TColor(Round(args[1].val)));
end;

function F_PartTypeColor2(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Color2(Round(args[0].val), TColor(Round(args[1].val)), TColor(Round(args[2].val)));
end;

function F_PartTypeColor3(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Color3(Round(args[0].val), TColor(Round(args[1].val)), TColor(Round(args[2].val)),
    TColor(Round(args[3].val)));
end;

function F_PartTypeAlpha1(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Alpha1(Round(args[0].val), args[1].val);
end;

function F_PartTypeAlpha2(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Alpha2(Round(args[0].val), args[1].val, args[2].val);
end;

function F_PartTypeAlpha3(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Alpha3(Round(args[0].val), args[1].val, args[2].val, args[3].val);
end;

function F_PartTypeBlend(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleType_Blend(Round(args[0].val), args[1].val >= 0.5);
end;

function F_PartSystemCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := ParticleSystem_Create;
end;

function F_PartSystemDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Destroy(Round(args[0].val));
end;

function F_PartSystemExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(ParticleSystem_Exists(Round(args[0].val)));
end;

function F_PartSystemClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Clear(Round(args[0].val));
end;

function F_PartSystemDrawOrder(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_DrawOrder(Round(args[0].val), args[1].val >= 0.5);
end;

function F_PartSystemDepth(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Depth(Round(args[0].val), args[1].val);
end;

function F_PartSystemPosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Position(Round(args[0].val), args[1].val, args[2].val);
end;

function F_PartSystemAutomaticUpdate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_AutomaticUpdate(Round(args[0].val), args[1].val >= 0.5);
end;

function F_PartSystemAutomaticDraw(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_AutomaticDraw(Round(args[0].val), args[1].val >= 0.5);
end;

function F_PartSystemUpdate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Update(Round(args[0].val));
end;

function F_PartSystemDrawIt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Draw(Round(args[0].val));
end;

function F_PartParticlesCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Particles_Create(Round(args[0].val), args[1].val, args[2].val,
    Round(args[3].val), Round(args[4].val));
end;

function F_PartParticlesCreateColor(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Particles_Create_Color(Round(args[0].val), args[1].val, args[2].val,
    Round(args[3].val), TColor(Round(args[4].val)), Round(args[5].val));
end;

function F_PartParticlesClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Particles_Clear(Round(args[0].val));
end;

function F_PartParticlesCount(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := ParticleSystem_Particles_Count(Round(args[0].val));
end;

function F_PartEmitterCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := ParticleSystem_Emitter_Create(Round(args[0].val));
end;

function F_PartEmitterDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Emitter_Destroy(Round(args[0].val), Round(args[1].val));
end;

function F_PartEmitterDestroyAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Emitter_DestroyAll(Round(args[0].val));
end;

function F_PartEmitterExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(ParticleSystem_Emitter_Exists(Round(args[0].val), Round(args[1].val)));
end;

function F_PartEmitterClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Emitter_Clear(Round(args[0].val), Round(args[1].val));
end;

function F_PartEmitterRegion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Emitter_Region(Round(args[0].val), Round(args[1].val),
    args[2].val, args[3].val, args[4].val, args[5].val,
    Round(args[6].val), Round(args[7].val));
end;

function F_PartEmitterBurst(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Emitter_Burst(Round(args[0].val), Round(args[1].val),
    Round(args[2].val), Round(args[3].val));
end;

function F_PartEmitterStream(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Emitter_Stream(Round(args[0].val), Round(args[1].val),
    Round(args[2].val), Round(args[3].val));
end;

function F_PartAttractorCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := ParticleSystem_Attractor_Create(Round(args[0].val));
end;

function F_PartAttractorDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Attractor_Destroy(Round(args[0].val), Round(args[1].val));
end;

function F_PartAttractorDestroyAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Attractor_DestroyAll(Round(args[0].val));
end;

function F_PartAttractorExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(ParticleSystem_Attractor_Exists(Round(args[0].val), Round(args[1].val)));
end;

function F_PartAttractorClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Attractor_Clear(Round(args[0].val), Round(args[1].val));
end;

function F_PartAttractorPosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Attractor_Position(Round(args[0].val), Round(args[1].val), args[2].val, args[3].val);
end;

function F_PartAttractorForce(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Attractor_Force(Round(args[0].val), Round(args[1].val),
    args[2].val, args[3].val, Round(args[4].val), args[5].val >= 0.5);
end;

function F_PartDestroyerCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := ParticleSystem_Destroyer_Create(Round(args[0].val));
end;

function F_PartDestroyerDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Destroyer_Destroy(Round(args[0].val), Round(args[1].val));
end;

function F_PartDestroyerDestroyAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Destroyer_DestroyAll(Round(args[0].val));
end;

function F_PartDestroyerExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(ParticleSystem_Destroyer_Exists(Round(args[0].val), Round(args[1].val)));
end;

function F_PartDestroyerClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Destroyer_Clear(Round(args[0].val), Round(args[1].val));
end;

function F_PartDestroyerRegion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Destroyer_Region(Round(args[0].val), Round(args[1].val),
    args[2].val, args[3].val, args[4].val, args[5].val, Round(args[6].val));
end;

function F_PartDeflectorCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := ParticleSystem_Deflector_Create(Round(args[0].val));
end;

function F_PartDeflectorDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Deflector_Destroy(Round(args[0].val), Round(args[1].val));
end;

function F_PartDeflectorDestroyAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Deflector_DestroyAll(Round(args[0].val));
end;

function F_PartDeflectorExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(ParticleSystem_Deflector_Exists(Round(args[0].val), Round(args[1].val)));
end;

function F_PartDeflectorClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Deflector_Clear(Round(args[0].val), Round(args[1].val));
end;

function F_PartDeflectorRegion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Deflector_Region(Round(args[0].val), Round(args[1].val),
    args[2].val, args[3].val, args[4].val, args[5].val);
end;

function F_PartDeflectorKind(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Deflector_Kind(Round(args[0].val), Round(args[1].val), Round(args[2].val));
end;

function F_PartDeflectorFriction(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Deflector_Friction(Round(args[0].val), Round(args[1].val), args[2].val);
end;

function F_PartChangerCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := ParticleSystem_Changer_Create(Round(args[0].val));
end;

function F_PartChangerDestroy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Changer_Destroy(Round(args[0].val), Round(args[1].val));
end;

function F_PartChangerDestroyAll(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Changer_DestroyAll(Round(args[0].val));
end;

function F_PartChangerExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(ParticleSystem_Changer_Exists(Round(args[0].val), Round(args[1].val)));
end;

function F_PartChangerClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Changer_Clear(Round(args[0].val), Round(args[1].val));
end;

function F_PartChangerRegion(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Changer_Region(Round(args[0].val), Round(args[1].val),
    args[2].val, args[3].val, args[4].val, args[5].val, Round(args[6].val));
end;

function F_PartChangerKind(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Changer_Kind(Round(args[0].val), Round(args[1].val), Round(args[2].val));
end;

function F_PartChangerTypes(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  ParticleSystem_Changer_Types(Round(args[0].val), Round(args[1].val),
    Round(args[2].val), Round(args[3].val));
end;

function F_EffectCreateBelow(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Effect_Create(True, Round(args[0].val), args[1].val, args[2].val,
    Round(args[3].val), TColor(Round(args[4].val)));
end;

function F_EffectCreateAbove(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Effect_Create(False, Round(args[0].val), args[1].val, args[2].val,
    Round(args[3].val), TColor(Round(args[4].val)));
end;

function F_EffectClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  Effect_Clear;
end;

procedure InitParticleFunctions;
begin
  Function_Add('part_type_create', F_PartTypeCreate, 0, True);
  Function_Add('part_type_destroy', F_PartTypeDestroy, 1, True);
  Function_Add('part_type_exists', F_PartTypeExists, 1, True);
  Function_Add('part_type_clear', F_PartTypeClear, 1, True);
  Function_Add('part_type_shape', F_PartTypeShape, 2, True);
  Function_Add('part_type_sprite', F_PartTypeSprite, 5, True);
  Function_Add('part_type_size', F_PartTypeSize, 5, True);
  Function_Add('part_type_scale', F_PartTypeScale, 3, True);
  Function_Add('part_type_life', F_PartTypeLife, 3, True);
  Function_Add('part_type_step', F_PartTypeStep, 3, True);
  Function_Add('part_type_death', F_PartTypeDeath, 3, True);
  Function_Add('part_type_speed', F_PartTypeSpeed, 5, True);
  Function_Add('part_type_direction', F_PartTypeDirection, 5, True);
  Function_Add('part_type_orientation', F_PartTypeOrientation, 6, True);
  Function_Add('part_type_gravity', F_PartTypeGravity, 3, True);
  Function_Add('part_type_color_mix', F_PartTypeColorMix, 3, True);
  Function_Add('part_type_color_rgb', F_PartTypeColorRGB, 7, True);
  Function_Add('part_type_color_hsv', F_PartTypeColorHSV, 7, True);
  Function_Add('part_type_color1', F_PartTypeColor1, 2, True);
  Function_Add('part_type_color2', F_PartTypeColor2, 3, True);
  Function_Add('part_type_color3', F_PartTypeColor3, 4, True);
  Function_Add('part_type_color', F_PartTypeColor3, 4, True);
  Function_Add('part_type_alpha1', F_PartTypeAlpha1, 2, True);
  Function_Add('part_type_alpha2', F_PartTypeAlpha2, 3, True);
  Function_Add('part_type_alpha3', F_PartTypeAlpha3, 4, True);
  Function_Add('part_type_alpha', F_PartTypeAlpha3, 4, True);
  Function_Add('part_type_blend', F_PartTypeBlend, 2, True);
  Function_Add('part_system_create', F_PartSystemCreate, 0, True);
  Function_Add('part_system_destroy', F_PartSystemDestroy, 1, True);
  Function_Add('part_system_exists', F_PartSystemExists, 1, True);
  Function_Add('part_system_clear', F_PartSystemClear, 1, True);
  Function_Add('part_system_draw_order', F_PartSystemDrawOrder, 2, True);
  Function_Add('part_system_depth', F_PartSystemDepth, 2, True);
  Function_Add('part_system_position', F_PartSystemPosition, 3, True);
  Function_Add('part_system_automatic_update', F_PartSystemAutomaticUpdate, 2, True);
  Function_Add('part_system_automatic_draw', F_PartSystemAutomaticDraw, 2, True);
  Function_Add('part_system_update', F_PartSystemUpdate, 1, True);
  Function_Add('part_system_drawit', F_PartSystemDrawIt, 1, True);
  Function_Add('part_particles_create', F_PartParticlesCreate, 5, True);
  Function_Add('part_particles_create_color', F_PartParticlesCreateColor, 6, True);
  Function_Add('part_particles_clear', F_PartParticlesClear, 1, True);
  Function_Add('part_particles_count', F_PartParticlesCount, 1, True);
  Function_Add('part_emitter_create', F_PartEmitterCreate, 1, True);
  Function_Add('part_emitter_destroy', F_PartEmitterDestroy, 2, True);
  Function_Add('part_emitter_destroy_all', F_PartEmitterDestroyAll, 1, True);
  Function_Add('part_emitter_exists', F_PartEmitterExists, 2, True);
  Function_Add('part_emitter_clear', F_PartEmitterClear, 2, True);
  Function_Add('part_emitter_region', F_PartEmitterRegion, 8, True);
  Function_Add('part_emitter_burst', F_PartEmitterBurst, 4, True);
  Function_Add('part_emitter_stream', F_PartEmitterStream, 4, True);
  Function_Add('part_attractor_create', F_PartAttractorCreate, 1, True);
  Function_Add('part_attractor_destroy', F_PartAttractorDestroy, 2, True);
  Function_Add('part_attractor_destroy_all', F_PartAttractorDestroyAll, 1, True);
  Function_Add('part_attractor_exists', F_PartAttractorExists, 2, True);
  Function_Add('part_attractor_clear', F_PartAttractorClear, 2, True);
  Function_Add('part_attractor_position', F_PartAttractorPosition, 4, True);
  Function_Add('part_attractor_force', F_PartAttractorForce, 6, True);
  Function_Add('part_destroyer_create', F_PartDestroyerCreate, 1, True);
  Function_Add('part_destroyer_destroy', F_PartDestroyerDestroy, 2, True);
  Function_Add('part_destroyer_destroy_all', F_PartDestroyerDestroyAll, 1, True);
  Function_Add('part_destroyer_exists', F_PartDestroyerExists, 2, True);
  Function_Add('part_destroyer_clear', F_PartDestroyerClear, 2, True);
  Function_Add('part_destroyer_region', F_PartDestroyerRegion, 7, True);
  Function_Add('part_deflector_create', F_PartDeflectorCreate, 1, True);
  Function_Add('part_deflector_destroy', F_PartDeflectorDestroy, 2, True);
  Function_Add('part_deflector_destroy_all', F_PartDeflectorDestroyAll, 1, True);
  Function_Add('part_deflector_exists', F_PartDeflectorExists, 2, True);
  Function_Add('part_deflector_clear', F_PartDeflectorClear, 2, True);
  Function_Add('part_deflector_region', F_PartDeflectorRegion, 6, True);
  Function_Add('part_deflector_kind', F_PartDeflectorKind, 3, True);
  Function_Add('part_deflector_friction', F_PartDeflectorFriction, 3, True);
  Function_Add('part_changer_create', F_PartChangerCreate, 1, True);
  Function_Add('part_changer_destroy', F_PartChangerDestroy, 2, True);
  Function_Add('part_changer_destroy_all', F_PartChangerDestroyAll, 1, True);
  Function_Add('part_changer_exists', F_PartChangerExists, 2, True);
  Function_Add('part_changer_clear', F_PartChangerClear, 2, True);
  Function_Add('part_changer_region', F_PartChangerRegion, 7, True);
  Function_Add('part_changer_kind', F_PartChangerKind, 3, True);
  Function_Add('part_changer_types', F_PartChangerTypes, 4, True);
  Function_Add('effect_create_below', F_EffectCreateBelow, 5, True);
  Function_Add('effect_create_above', F_EffectCreateAbove, 5, True);
  Function_Add('effect_clear', F_EffectClear, 0, True);
end;

initialization
  InitParticleFunctions;

end.
