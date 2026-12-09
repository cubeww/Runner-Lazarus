unit Particle_Main;

{$mode delphi}

interface

uses
  Graphics;

procedure Part_Free_Textures;
procedure Part_Init_Textures;

function ParticleType_Create: Integer;
procedure ParticleType_Destroy(ind: Integer);
procedure ParticleType_DestroyAll;
function ParticleType_Exists(ind: Integer): Boolean;
procedure ParticleType_Clear(ind: Integer);
procedure ParticleType_Shape(ind, shape: Integer);
procedure ParticleType_Sprite(ind, sprite: Integer; animat, stretch, random: Boolean);
procedure ParticleType_Size(ind: Integer; size_min, size_max, size_incr, size_wiggle: Real);
procedure ParticleType_Scale(ind: Integer; xscale, yscale: Real);
procedure ParticleType_Life(ind, life_min, life_max: Integer);
procedure ParticleType_Step(ind, step_number, step_type: Integer);
procedure ParticleType_Death(ind, death_number, death_type: Integer);
procedure ParticleType_Speed(ind: Integer; speed_min, speed_max, speed_incr, speed_wiggle: Real);
procedure ParticleType_Direction(ind: Integer; dir_min, dir_max, dir_incr, dir_wiggle: Real);
procedure ParticleType_Orientation(ind: Integer; ang_min, ang_max, ang_incr, ang_wiggle: Real; ang_relative: Boolean);
procedure ParticleType_Gravity(ind: Integer; grav_amount, grav_dir: Real);
procedure ParticleType_Color_RGB(ind, rmin, rmax, gmin, gmax, bmin, bmax: Integer);
procedure ParticleType_Color_Mix(ind: Integer; col1, col2: TColor);
procedure ParticleType_Color_HSV(ind, hmin, hmax, smin, smax, vmin, vmax: Integer);
procedure ParticleType_Color1(ind: Integer; col1: TColor);
procedure ParticleType_Color2(ind: Integer; col1, col2: TColor);
procedure ParticleType_Color3(ind: Integer; col1, col2, col3: TColor);
procedure ParticleType_Alpha1(ind: Integer; alpha1: Real);
procedure ParticleType_Alpha2(ind: Integer; alpha1, alpha2: Real);
procedure ParticleType_Alpha3(ind: Integer; alpha1, alpha2, alpha3: Real);
procedure ParticleType_Blend(ind: Integer; additive: Boolean);

function ParticleSystem_Emitter_Create(ps: Integer): Integer;
procedure ParticleSystem_Emitter_Destroy(ps, ind: Integer);
procedure ParticleSystem_Emitter_DestroyAll(ps: Integer);
function ParticleSystem_Emitter_Exists(ps, ind: Integer): Boolean;
procedure ParticleSystem_Emitter_Clear(ps, ind: Integer);
procedure ParticleSystem_Emitter_Region(ps, ind: Integer; xmin, xmax, ymin, ymax: Real; shape, distribution: Integer);
procedure ParticleSystem_Emitter_Burst(ps, ind, parttype, number: Integer);
procedure ParticleSystem_Emitter_Stream(ps, ind, parttype, number: Integer);

function ParticleSystem_Attractor_Create(ps: Integer): Integer;
procedure ParticleSystem_Attractor_Destroy(ps, ind: Integer);
procedure ParticleSystem_Attractor_DestroyAll(ps: Integer);
function ParticleSystem_Attractor_Exists(ps, ind: Integer): Boolean;
procedure ParticleSystem_Attractor_Clear(ps, ind: Integer);
procedure ParticleSystem_Attractor_Position(ps, ind: Integer; x, y: Real);
procedure ParticleSystem_Attractor_Force(ps, ind: Integer; force, dist: Real; kind: Integer; additive: Boolean);

function ParticleSystem_Destroyer_Create(ps: Integer): Integer;
procedure ParticleSystem_Destroyer_Destroy(ps, ind: Integer);
procedure ParticleSystem_Destroyer_DestroyAll(ps: Integer);
function ParticleSystem_Destroyer_Exists(ps, ind: Integer): Boolean;
procedure ParticleSystem_Destroyer_Clear(ps, ind: Integer);
procedure ParticleSystem_Destroyer_Region(ps, ind: Integer; xmin, xmax, ymin, ymax: Real; shape: Integer);

function ParticleSystem_Deflector_Create(ps: Integer): Integer;
procedure ParticleSystem_Deflector_Destroy(ps, ind: Integer);
procedure ParticleSystem_Deflector_DestroyAll(ps: Integer);
function ParticleSystem_Deflector_Exists(ps, ind: Integer): Boolean;
procedure ParticleSystem_Deflector_Clear(ps, ind: Integer);
procedure ParticleSystem_Deflector_Region(ps, ind: Integer; xmin, xmax, ymin, ymax: Real);
procedure ParticleSystem_Deflector_Kind(ps, ind, kind: Integer);
procedure ParticleSystem_Deflector_Friction(ps, ind: Integer; friction: Real);

function ParticleSystem_Changer_Create(ps: Integer): Integer;
procedure ParticleSystem_Changer_Destroy(ps, ind: Integer);
procedure ParticleSystem_Changer_DestroyAll(ps: Integer);
function ParticleSystem_Changer_Exists(ps, ind: Integer): Boolean;
procedure ParticleSystem_Changer_Clear(ps, ind: Integer);
procedure ParticleSystem_Changer_Region(ps, ind: Integer; xmin, xmax, ymin, ymax: Real; shape: Integer);
procedure ParticleSystem_Changer_Types(ps, ind, parttype1, parttype2: Integer);
procedure ParticleSystem_Changer_Kind(ps, ind, kind: Integer);

procedure ParticleSystem_Particles_Create(ps: Integer; x, y: Real; parttype, number: Integer);
procedure ParticleSystem_Particles_Create_Color(ps: Integer; x, y: Real; parttype: Integer; col: TColor; number: Integer);
procedure ParticleSystem_Particles_Clear(ps: Integer);
function ParticleSystem_Particles_Count(ps: Integer): Integer;

function ParticleSystem_Create: Integer;
function ParticleSystem_Exists(ps: Integer): Boolean;
procedure ParticleSystem_Destroy(ps: Integer);
procedure ParticleSystem_DestroyAll;
procedure ParticleSystem_Clear(ps: Integer);
procedure ParticleSystem_DrawOrder(ps: Integer; oldtonew: Boolean);
procedure ParticleSystem_Depth(ps: Integer; depth: Real);
procedure ParticleSystem_Position(ps: Integer; x, y: Real);
procedure ParticleSystem_AutomaticUpdate(ps: Integer; automatic: Boolean);
procedure ParticleSystem_AutomaticDraw(ps: Integer; automatic: Boolean);
procedure ParticleSystem_Update(ps: Integer);
procedure ParticleSystem_UpdateAll;
procedure ParticleSystem_Draw(ps: Integer);
function ParticleSystem_LargestDepth: Real;
function ParticleSystem_NextDepth(depth: Real): Real;
procedure ParticleSystem_DrawDepth(depth: Real);

implementation

uses
  SysUtils, Math,
  Support_Color, Support_File,
  Sprite_Class, Sprite_Main,
  Graphics_OpenGL;

type
  RPartType = record
    created: Boolean;
    sprite: Integer;
    spriteanim: Boolean;
    spritestretch: Boolean;
    spriterandom: Boolean;
    shape: Integer;
    sizemin: Real;
    sizemax: Real;
    sizeincr: Real;
    sizewiggle: Real;
    xscale: Real;
    yscale: Real;
    lifemin: Integer;
    lifemax: Integer;
    deathtype: Integer;
    deathnumber: Integer;
    steptype: Integer;
    stepnumber: Integer;
    spmin: Real;
    spmax: Real;
    spincr: Real;
    spwiggle: Real;
    dirmin: Real;
    dirmax: Real;
    dirincr: Real;
    dirwiggle: Real;
    grav: Real;
    gravdir: Real;
    angmin: Real;
    angmax: Real;
    angincr: Real;
    angwiggle: Real;
    angrel: Boolean;
    colmode: Integer;
    colpar: array[0..5] of Real;
    alphastart: Real;
    alphamiddle: Real;
    alphaend: Real;
    additiveblend: Boolean;
  end;

  RParticle = record
    alive: Boolean;
    parttype: Integer;
    age: Integer;
    lifetime: Integer;
    x: Real;
    y: Real;
    xold: Real;
    yold: Real;
    speed: Real;
    dir: Real;
    ang: Real;
    color: TColor;
    alpha: Real;
    size: Real;
    spritestart: Integer;
    ran: Integer;
  end;

  REmitter = record
    created: Boolean;
    number: Integer;
    xmin: Real;
    xmax: Real;
    ymin: Real;
    ymax: Real;
    distribution: Integer;
    shape: Integer;
    parttype: Integer;
  end;

  RAttractor = record
    created: Boolean;
    x: Real;
    y: Real;
    force: Real;
    dist: Real;
    kind: Integer;
    additive: Boolean;
  end;

  RDestroyer = record
    created: Boolean;
    xmin: Real;
    xmax: Real;
    ymin: Real;
    ymax: Real;
    shape: Integer;
  end;

  RDeflector = record
    created: Boolean;
    xmin: Real;
    xmax: Real;
    ymin: Real;
    ymax: Real;
    kind: Integer;
    friction: Real;
  end;

  RChanger = record
    created: Boolean;
    xmin: Real;
    xmax: Real;
    ymin: Real;
    ymax: Real;
    shape: Integer;
    parttype1: Integer;
    parttype2: Integer;
    kind: Integer;
  end;

  RPartSystem = record
    created: Boolean;
    particles: array of RParticle;
    pnumb: Integer;
    emitters: array of REmitter;
    enumb: Integer;
    attractors: array of RAttractor;
    anumb: Integer;
    destroyers: array of RDestroyer;
    dsnumb: Integer;
    deflectors: array of RDeflector;
    dfnumb: Integer;
    changers: array of RChanger;
    cnumb: Integer;
    oldtonew: Boolean;
    depth: Real;
    xdraw: Real;
    ydraw: Real;
    autoupdate: Boolean;
    autodraw: Boolean;
  end;

var
  PartTypes: array of RPartType = nil;
  ptCount: Integer = 0;
  PartSystems: array of RPartSystem = nil;
  psCount: Integer = 0;
  spr_created: Boolean = False;
  part_sprites: array[0..13] of CSprite;

procedure Part_Free_Textures;
var
  i: Integer;
begin
  for i := 0 to 13 do
    if part_sprites[i] <> nil then
      part_sprites[i].FreeTexture;
end;

procedure Part_Init_Textures;
var
  i: Integer;
begin
  for i := 0 to 13 do
    if part_sprites[i] <> nil then
      part_sprites[i].InitTexture;
end;

procedure Part_Create_Sprites;
var
  i: Integer;
  bmp0, bmp: TBitmap;
  spr: CSprite;
  fname: string;
begin
  if spr_created then
    Exit;

  bmp0 := TBitmap.Create;
  fname := File_GetEmbeddedResource('0.bmp');
  bmp0.LoadFromFile(fname);

  for i := 0 to 13 do
  begin
    bmp := TBitmap.Create;
    try
      fname := File_GetEmbeddedResource(IntToStr(i + 1) + '.bmp');
      if FileExists(fname) then
      begin
        bmp.LoadFromFile(fname);
        spr := CSprite.Create;
        try
          spr.CreateFromBitmap(bmp, False, False, False, False, 32, 32, True);
          part_sprites[i] := CSprite.Create;
          part_sprites[i].CreateFromBitmap(bmp0, False, False, False, False, 32, 32, False);
          part_sprites[i].SetAlphaFromSprite(spr);
        finally
          spr.Free;
        end;
      end;
    finally
      bmp.Free;
    end;
  end;

  bmp0.Free;
  spr_created := True;
end;

function MyRandom(minval, maxval: Real; dist: Integer): Real;
var
  x: Real;
begin
  if maxval <= minval then
  begin
    Result := minval;
    Exit;
  end;

  case dist of
    0:
      Result := minval + Random * (maxval - minval);
    1:
      begin
        repeat
          x := (Random - 0.5) * 6.0;
        until Exp(-0.5 * x * x) > Random;
        Result := minval + ((x + 3.0) / 6.0) * (maxval - minval);
      end;
    2:
      begin
        repeat
          x := (Random - 0.5) * 6.0;
        until Exp(-0.5 * x * x) > Random;
        if x < 0.0 then
          x := x + 6.0;
        Result := minval + (x / 6.0) * (maxval - minval);
      end;
  else
    Result := minval + Random * (maxval - minval);
  end;
end;

procedure Vector_To_Direction(dx, dy: Real; var dir, speed: Real);
var
  d: Real;
begin
  if dx = 0.0 then
  begin
    if dy > 0.0 then
      dir := 270.0
    else if dy < 0.0 then
      dir := 90.0
    else
      dir := 0.0;
  end
  else
  begin
    d := ArcTan2(dy, dx) * 180.0 / Pi;
    if d > 0.0 then
      dir := 360.0 - d
    else
      dir := -d;
  end;
  dir := dir - 360 * Floor(dir / 360.0);
  speed := Sqrt(dx * dx + dy * dy);
end;

procedure Direction_To_Vector(dir, speed: Real; var dx, dy: Real);
begin
  dx := speed * Cos(dir * Pi / 180.0);
  dy := -speed * Sin(dir * Pi / 180.0);
end;

procedure Compute_Color(var p: RParticle);
var
  pt: RPartType;
  r, g, b: Integer;
  h, s, v: Integer;
  val: Real;
begin
  pt := PartTypes[p.parttype];
  if (p.age <= 0) or (p.lifetime <= 0) then
  begin
    case pt.colmode of
      0:
        p.color := TColor(Round(pt.colpar[0]));
      1:
        p.color := TColor(Round(pt.colpar[0]));
      2:
        p.color := TColor(Round(pt.colpar[0]));
      3:
        begin
          r := Round(MyRandom(pt.colpar[0], pt.colpar[1], 0));
          g := Round(MyRandom(pt.colpar[2], pt.colpar[3], 0));
          b := Round(MyRandom(pt.colpar[4], pt.colpar[5], 0));
          p.color := Color_RGBToColor(Color_RGB(r, g, b));
        end;
      4:
        begin
          h := Round(MyRandom(pt.colpar[0], pt.colpar[1], 0));
          s := Round(MyRandom(pt.colpar[2], pt.colpar[3], 0));
          v := Round(MyRandom(pt.colpar[4], pt.colpar[5], 0));
          p.color := Color_HSVToColor(Color_HSV(h, s, v));
        end;
      5:
        p.color := Color_Merge(TColor(Round(pt.colpar[0])), TColor(Round(pt.colpar[1])), Random);
    end;
  end
  else
  begin
    case pt.colmode of
      1:
        begin
          val := p.age / p.lifetime;
          if val > 1.0 then
            val := 1.0;
          p.color := Color_Merge(TColor(Round(pt.colpar[0])), TColor(Round(pt.colpar[1])), val);
        end;
      2:
        begin
          val := (2 * p.age) / p.lifetime;
          if val > 2.0 then
            val := 2.0;
          if val < 1.0 then
            p.color := Color_Merge(TColor(Round(pt.colpar[0])), TColor(Round(pt.colpar[1])), val)
          else
            p.color := Color_Merge(TColor(Round(pt.colpar[1])), TColor(Round(pt.colpar[2])), val - 1.0);
        end;
    end;
  end;
end;

function CreateParticle(x, y: Real; parttype: Integer): RParticle;
var
  pt: RPartType;
begin
  Result.alive := False;
  if not ParticleType_Exists(parttype) then
    Exit;

  pt := PartTypes[parttype];
  Result.alive := True;
  Result.parttype := parttype;
  Result.x := x;
  Result.y := y;
  Result.xold := x;
  Result.yold := y;
  Result.speed := MyRandom(pt.spmin, pt.spmax, 0);
  Result.dir := MyRandom(pt.dirmin, pt.dirmax, 0);
  Result.ang := MyRandom(pt.angmin, pt.angmax, 0);
  Result.lifetime := Round(MyRandom(pt.lifemin, pt.lifemax, 0));
  Result.age := 0;
  Compute_Color(Result);
  Result.alpha := pt.alphastart;
  Result.size := MyRandom(pt.sizemin, pt.sizemax, 0);
  if pt.spriterandom then
    Result.spritestart := Random(10000)
  else
    Result.spritestart := 0;
  Result.ran := Random(100000);
end;

function ParticleType_Create: Integer;
var
  i: Integer;
begin
  i := 0;
  while (i < ptCount) and PartTypes[i].created do
    Inc(i);
  if i = ptCount then
  begin
    SetLength(PartTypes, i + 1);
    ptCount := i + 1;
  end;
  PartTypes[i].created := True;
  ParticleType_Clear(i);
  Result := i;
end;

procedure ParticleType_Destroy(ind: Integer);
begin
  if ParticleType_Exists(ind) then
  begin
    ParticleType_Clear(ind);
    PartTypes[ind].created := False;
  end;
end;

procedure ParticleType_DestroyAll;
begin
  SetLength(PartTypes, 0);
  ptCount := 0;
end;

function ParticleType_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < ptCount) and PartTypes[ind].created;
end;

procedure ParticleType_Clear(ind: Integer);
begin
  if not ParticleType_Exists(ind) then
    Exit;

  with PartTypes[ind] do
  begin
    sprite := -1;
    spriteanim := True;
    spritestretch := False;
    spriterandom := False;
    shape := 0;
    sizemin := 1.0;
    sizemax := 1.0;
    sizeincr := 0.0;
    sizewiggle := 0.0;
    xscale := 1.0;
    yscale := 1.0;
    lifemin := 100;
    lifemax := 100;
    steptype := 0;
    stepnumber := 0;
    deathtype := 0;
    deathnumber := 0;
    spmin := 0.0;
    spmax := 0.0;
    spincr := 0.0;
    spwiggle := 0.0;
    dirmin := 0.0;
    dirmax := 0.0;
    dirincr := 0.0;
    dirwiggle := 0.0;
    angmin := 0.0;
    angmax := 0.0;
    angincr := 0.0;
    angwiggle := 0.0;
    angrel := False;
    grav := 0.0;
    gravdir := 270.0;
    colmode := 0;
    colpar[0] := clWhite;
    colpar[1] := clWhite;
    colpar[2] := clWhite;
    alphastart := 1.0;
    alphamiddle := 1.0;
    alphaend := 1.0;
  end;
end;

procedure ParticleType_Shape(ind, shape: Integer);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].shape := shape;
    PartTypes[ind].sprite := -1;
  end;
end;

procedure ParticleType_Sprite(ind, sprite: Integer; animat, stretch, random: Boolean);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].sprite := sprite;
    PartTypes[ind].spriteanim := animat;
    PartTypes[ind].spritestretch := stretch;
    PartTypes[ind].spriterandom := random;
  end;
end;

procedure ParticleType_Size(ind: Integer; size_min, size_max, size_incr, size_wiggle: Real);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].sizemin := size_min;
    PartTypes[ind].sizemax := size_max;
    PartTypes[ind].sizeincr := size_incr;
    PartTypes[ind].sizewiggle := size_wiggle;
  end;
end;

procedure ParticleType_Scale(ind: Integer; xscale, yscale: Real);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].xscale := xscale;
    PartTypes[ind].yscale := yscale;
  end;
end;

procedure ParticleType_Life(ind, life_min, life_max: Integer);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].lifemin := life_min;
    PartTypes[ind].lifemax := life_max;
  end;
end;

procedure ParticleType_Step(ind, step_number, step_type: Integer);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].stepnumber := step_number;
    PartTypes[ind].steptype := step_type;
  end;
end;

procedure ParticleType_Death(ind, death_number, death_type: Integer);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].deathnumber := death_number;
    PartTypes[ind].deathtype := death_type;
  end;
end;

procedure ParticleType_Speed(ind: Integer; speed_min, speed_max, speed_incr, speed_wiggle: Real);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].spmin := speed_min;
    PartTypes[ind].spmax := speed_max;
    PartTypes[ind].spincr := speed_incr;
    PartTypes[ind].spwiggle := speed_wiggle;
  end;
end;

procedure ParticleType_Direction(ind: Integer; dir_min, dir_max, dir_incr, dir_wiggle: Real);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].dirmin := dir_min;
    PartTypes[ind].dirmax := dir_max;
    PartTypes[ind].dirincr := dir_incr;
    PartTypes[ind].dirwiggle := dir_wiggle;
  end;
end;

procedure ParticleType_Orientation(ind: Integer; ang_min, ang_max, ang_incr, ang_wiggle: Real; ang_relative: Boolean);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].angmin := ang_min;
    PartTypes[ind].angmax := ang_max;
    PartTypes[ind].angincr := ang_incr;
    PartTypes[ind].angwiggle := ang_wiggle;
    PartTypes[ind].angrel := ang_relative;
  end;
end;

procedure ParticleType_Gravity(ind: Integer; grav_amount, grav_dir: Real);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].grav := grav_amount;
    PartTypes[ind].gravdir := grav_dir;
  end;
end;

procedure ParticleType_Color_RGB(ind, rmin, rmax, gmin, gmax, bmin, bmax: Integer);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].colmode := 3;
    PartTypes[ind].colpar[0] := rmin;
    PartTypes[ind].colpar[1] := rmax;
    PartTypes[ind].colpar[2] := gmin;
    PartTypes[ind].colpar[3] := gmax;
    PartTypes[ind].colpar[4] := bmin;
    PartTypes[ind].colpar[5] := bmax;
  end;
end;

procedure ParticleType_Color_Mix(ind: Integer; col1, col2: TColor);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].colmode := 5;
    PartTypes[ind].colpar[0] := col1;
    PartTypes[ind].colpar[1] := col2;
  end;
end;

procedure ParticleType_Color_HSV(ind, hmin, hmax, smin, smax, vmin, vmax: Integer);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].colmode := 4;
    PartTypes[ind].colpar[0] := hmin;
    PartTypes[ind].colpar[1] := hmax;
    PartTypes[ind].colpar[2] := smin;
    PartTypes[ind].colpar[3] := smax;
    PartTypes[ind].colpar[4] := vmin;
    PartTypes[ind].colpar[5] := vmax;
  end;
end;

procedure ParticleType_Color1(ind: Integer; col1: TColor);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].colmode := 0;
    PartTypes[ind].colpar[0] := col1;
  end;
end;

procedure ParticleType_Color2(ind: Integer; col1, col2: TColor);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].colmode := 1;
    PartTypes[ind].colpar[0] := col1;
    PartTypes[ind].colpar[1] := col2;
  end;
end;

procedure ParticleType_Color3(ind: Integer; col1, col2, col3: TColor);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].colmode := 2;
    PartTypes[ind].colpar[0] := col1;
    PartTypes[ind].colpar[1] := col2;
    PartTypes[ind].colpar[2] := col3;
  end;
end;

procedure ParticleType_Alpha1(ind: Integer; alpha1: Real);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].alphastart := alpha1;
    PartTypes[ind].alphamiddle := alpha1;
    PartTypes[ind].alphaend := alpha1;
  end;
end;

procedure ParticleType_Alpha2(ind: Integer; alpha1, alpha2: Real);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].alphastart := alpha1;
    PartTypes[ind].alphamiddle := (alpha1 + alpha2) / 2.0;
    PartTypes[ind].alphaend := alpha2;
  end;
end;

procedure ParticleType_Alpha3(ind: Integer; alpha1, alpha2, alpha3: Real);
begin
  if ParticleType_Exists(ind) then
  begin
    PartTypes[ind].alphastart := alpha1;
    PartTypes[ind].alphamiddle := alpha2;
    PartTypes[ind].alphaend := alpha3;
  end;
end;

procedure ParticleType_Blend(ind: Integer; additive: Boolean);
begin
  if ParticleType_Exists(ind) then
    PartTypes[ind].additiveblend := additive;
end;

function ParticleSystem_Emitter_Create(ps: Integer): Integer;
var
  i: Integer;
begin
  Result := -1;
  if not ParticleSystem_Exists(ps) then
    Exit;

  with PartSystems[ps] do
  begin
    i := 0;
    while (i < enumb) and emitters[i].created do
      Inc(i);
    if i = enumb then
    begin
      SetLength(emitters, i + 1);
      enumb := i + 1;
    end;
    emitters[i].created := True;
  end;
  ParticleSystem_Emitter_Clear(ps, i);
  Result := i;
end;

procedure ParticleSystem_Emitter_Destroy(ps, ind: Integer);
begin
  if ParticleSystem_Emitter_Exists(ps, ind) then
    PartSystems[ps].emitters[ind].created := False;
end;

procedure ParticleSystem_Emitter_DestroyAll(ps: Integer);
begin
  if ParticleSystem_Exists(ps) then
  begin
    SetLength(PartSystems[ps].emitters, 0);
    PartSystems[ps].enumb := 0;
  end;
end;

function ParticleSystem_Emitter_Exists(ps, ind: Integer): Boolean;
begin
  Result := False;
  if ParticleSystem_Exists(ps) then
    Result := (ind >= 0) and (ind < PartSystems[ps].enumb) and PartSystems[ps].emitters[ind].created;
end;

procedure ParticleSystem_Emitter_Clear(ps, ind: Integer);
begin
  if not ParticleSystem_Emitter_Exists(ps, ind) then
    Exit;

  with PartSystems[ps].emitters[ind] do
  begin
    number := 0;
    parttype := 0;
    xmin := 0.0;
    xmax := 0.0;
    ymin := 0.0;
    ymax := 0.0;
    shape := 0;
    distribution := 0;
  end;
end;

procedure ParticleSystem_Emitter_Region(ps, ind: Integer; xmin, xmax, ymin, ymax: Real; shape, distribution: Integer);
begin
  if not ParticleSystem_Emitter_Exists(ps, ind) then
    Exit;

  PartSystems[ps].emitters[ind].xmin := xmin;
  PartSystems[ps].emitters[ind].xmax := xmax;
  PartSystems[ps].emitters[ind].ymin := ymin;
  PartSystems[ps].emitters[ind].ymax := ymax;
  PartSystems[ps].emitters[ind].shape := shape;
  PartSystems[ps].emitters[ind].distribution := distribution;
end;

procedure ParticleSystem_Emitter_Burst(ps, ind, parttype, number: Integer);
var
  i: Integer;
  rx, ry: Real;
  ok: Boolean;
begin
  if not ParticleSystem_Emitter_Exists(ps, ind) then
    Exit;

  if number < 0 then
  begin
    if Random(-number) <> 0 then
      Exit;
    number := 1;
  end;

  with PartSystems[ps] do
  begin
    if Length(particles) <= pnumb + number then
      SetLength(particles, pnumb + number);

    for i := 0 to number - 1 do
    begin
      repeat
        rx := MyRandom(0.0, 1.0, emitters[ind].distribution);
        ry := MyRandom(0.0, 1.0, emitters[ind].distribution);
        if (emitters[ind].distribution = 2) and (emitters[ind].shape <> 3) then
        begin
          if Random < 0.5 then
            rx := MyRandom(0.0, 1.0, 0)
          else
            ry := MyRandom(0.0, 1.0, 0);
        end;
        case emitters[ind].shape of
          0: ok := True;
          1: ok := (rx - 0.5) * (rx - 0.5) + (ry - 0.5) * (ry - 0.5) <= 0.25;
          2: ok := Abs(rx - 0.5) + Abs(ry - 0.5) <= 0.5;
          3: ok := True;
        else
          ok := True;
        end;
      until ok;

      if emitters[ind].shape = 3 then
        ParticleSystem_Particles_Create(
          ps,
          emitters[ind].xmin + rx * (emitters[ind].xmax - emitters[ind].xmin),
          emitters[ind].ymin + rx * (emitters[ind].ymax - emitters[ind].ymin),
          parttype, 1)
      else
        ParticleSystem_Particles_Create(
          ps,
          emitters[ind].xmin + rx * (emitters[ind].xmax - emitters[ind].xmin),
          emitters[ind].ymin + ry * (emitters[ind].ymax - emitters[ind].ymin),
          parttype, 1);
    end;
  end;
end;

procedure ParticleSystem_Emitter_Stream(ps, ind, parttype, number: Integer);
begin
  if not ParticleSystem_Emitter_Exists(ps, ind) then
    Exit;
  PartSystems[ps].emitters[ind].number := number;
  PartSystems[ps].emitters[ind].parttype := parttype;
end;

function ParticleSystem_Attractor_Create(ps: Integer): Integer;
var
  i: Integer;
begin
  Result := -1;
  if not ParticleSystem_Exists(ps) then
    Exit;

  with PartSystems[ps] do
  begin
    i := 0;
    while (i < anumb) and attractors[i].created do
      Inc(i);
    if i = anumb then
    begin
      SetLength(attractors, i + 1);
      anumb := i + 1;
    end;
    attractors[i].created := True;
  end;
  ParticleSystem_Attractor_Clear(ps, i);
  Result := i;
end;

procedure ParticleSystem_Attractor_Destroy(ps, ind: Integer);
begin
  if ParticleSystem_Attractor_Exists(ps, ind) then
    PartSystems[ps].attractors[ind].created := False;
end;

procedure ParticleSystem_Attractor_DestroyAll(ps: Integer);
begin
  if ParticleSystem_Exists(ps) then
  begin
    SetLength(PartSystems[ps].attractors, 0);
    PartSystems[ps].anumb := 0;
  end;
end;

function ParticleSystem_Attractor_Exists(ps, ind: Integer): Boolean;
begin
  Result := False;
  if ParticleSystem_Exists(ps) then
    Result := (ind >= 0) and (ind < PartSystems[ps].anumb) and PartSystems[ps].attractors[ind].created;
end;

procedure ParticleSystem_Attractor_Clear(ps, ind: Integer);
begin
  if not ParticleSystem_Attractor_Exists(ps, ind) then
    Exit;

  with PartSystems[ps].attractors[ind] do
  begin
    x := 0.0;
    y := 0.0;
    force := 0.0;
    dist := 0.0;
    kind := 0;
    additive := True;
  end;
end;

procedure ParticleSystem_Attractor_Position(ps, ind: Integer; x, y: Real);
begin
  if not ParticleSystem_Attractor_Exists(ps, ind) then
    Exit;
  PartSystems[ps].attractors[ind].x := x;
  PartSystems[ps].attractors[ind].y := y;
end;

procedure ParticleSystem_Attractor_Force(ps, ind: Integer; force, dist: Real; kind: Integer; additive: Boolean);
begin
  if not ParticleSystem_Attractor_Exists(ps, ind) then
    Exit;
  PartSystems[ps].attractors[ind].force := force;
  PartSystems[ps].attractors[ind].dist := dist;
  PartSystems[ps].attractors[ind].kind := kind;
  PartSystems[ps].attractors[ind].additive := additive;
end;

function ParticleSystem_Destroyer_Create(ps: Integer): Integer;
var
  i: Integer;
begin
  Result := -1;
  if not ParticleSystem_Exists(ps) then
    Exit;

  with PartSystems[ps] do
  begin
    i := 0;
    while (i < dsnumb) and destroyers[i].created do
      Inc(i);
    if i = dsnumb then
    begin
      SetLength(destroyers, i + 1);
      dsnumb := i + 1;
    end;
    destroyers[i].created := True;
  end;
  ParticleSystem_Destroyer_Clear(ps, i);
  Result := i;
end;

procedure ParticleSystem_Destroyer_Destroy(ps, ind: Integer);
begin
  if ParticleSystem_Destroyer_Exists(ps, ind) then
    PartSystems[ps].destroyers[ind].created := False;
end;

procedure ParticleSystem_Destroyer_DestroyAll(ps: Integer);
begin
  if ParticleSystem_Exists(ps) then
  begin
    SetLength(PartSystems[ps].destroyers, 0);
    PartSystems[ps].dsnumb := 0;
  end;
end;

function ParticleSystem_Destroyer_Exists(ps, ind: Integer): Boolean;
begin
  Result := False;
  if ParticleSystem_Exists(ps) then
    Result := (ind >= 0) and (ind < PartSystems[ps].dsnumb) and PartSystems[ps].destroyers[ind].created;
end;

procedure ParticleSystem_Destroyer_Clear(ps, ind: Integer);
begin
  if not ParticleSystem_Destroyer_Exists(ps, ind) then
    Exit;

  with PartSystems[ps].destroyers[ind] do
  begin
    xmin := 0.0;
    xmax := 0.0;
    ymin := 0.0;
    ymax := 0.0;
    shape := 0;
  end;
end;

procedure ParticleSystem_Destroyer_Region(ps, ind: Integer; xmin, xmax, ymin, ymax: Real; shape: Integer);
begin
  if not ParticleSystem_Destroyer_Exists(ps, ind) then
    Exit;
  PartSystems[ps].destroyers[ind].xmin := xmin;
  PartSystems[ps].destroyers[ind].xmax := xmax;
  PartSystems[ps].destroyers[ind].ymin := ymin;
  PartSystems[ps].destroyers[ind].ymax := ymax;
  PartSystems[ps].destroyers[ind].shape := shape;
end;

function ParticleSystem_Deflector_Create(ps: Integer): Integer;
var
  i: Integer;
begin
  Result := -1;
  if not ParticleSystem_Exists(ps) then
    Exit;

  with PartSystems[ps] do
  begin
    i := 0;
    while (i < dfnumb) and deflectors[i].created do
      Inc(i);
    if i = dfnumb then
    begin
      SetLength(deflectors, i + 1);
      dfnumb := i + 1;
    end;
    deflectors[i].created := True;
  end;
  ParticleSystem_Deflector_Clear(ps, i);
  Result := i;
end;

procedure ParticleSystem_Deflector_Destroy(ps, ind: Integer);
begin
  if ParticleSystem_Deflector_Exists(ps, ind) then
    PartSystems[ps].deflectors[ind].created := False;
end;

procedure ParticleSystem_Deflector_DestroyAll(ps: Integer);
begin
  if ParticleSystem_Exists(ps) then
  begin
    SetLength(PartSystems[ps].deflectors, 0);
    PartSystems[ps].dfnumb := 0;
  end;
end;

function ParticleSystem_Deflector_Exists(ps, ind: Integer): Boolean;
begin
  Result := False;
  if ParticleSystem_Exists(ps) then
    Result := (ind >= 0) and (ind < PartSystems[ps].dfnumb) and PartSystems[ps].deflectors[ind].created;
end;

procedure ParticleSystem_Deflector_Clear(ps, ind: Integer);
begin
  if not ParticleSystem_Deflector_Exists(ps, ind) then
    Exit;

  with PartSystems[ps].deflectors[ind] do
  begin
    xmin := 0.0;
    xmax := 0.0;
    ymin := 0.0;
    ymax := 0.0;
    kind := 0;
    friction := 0.0;
  end;
end;

procedure ParticleSystem_Deflector_Region(ps, ind: Integer; xmin, xmax, ymin, ymax: Real);
begin
  if not ParticleSystem_Deflector_Exists(ps, ind) then
    Exit;
  PartSystems[ps].deflectors[ind].xmin := xmin;
  PartSystems[ps].deflectors[ind].xmax := xmax;
  PartSystems[ps].deflectors[ind].ymin := ymin;
  PartSystems[ps].deflectors[ind].ymax := ymax;
end;

procedure ParticleSystem_Deflector_Kind(ps, ind, kind: Integer);
begin
  if ParticleSystem_Deflector_Exists(ps, ind) then
    PartSystems[ps].deflectors[ind].kind := kind;
end;

procedure ParticleSystem_Deflector_Friction(ps, ind: Integer; friction: Real);
begin
  if ParticleSystem_Deflector_Exists(ps, ind) then
    PartSystems[ps].deflectors[ind].friction := friction;
end;

function ParticleSystem_Changer_Create(ps: Integer): Integer;
var
  i: Integer;
begin
  Result := -1;
  if not ParticleSystem_Exists(ps) then
    Exit;

  with PartSystems[ps] do
  begin
    i := 0;
    while (i < cnumb) and changers[i].created do
      Inc(i);
    if i = cnumb then
    begin
      SetLength(changers, i + 1);
      cnumb := i + 1;
    end;
    changers[i].created := True;
  end;
  ParticleSystem_Changer_Clear(ps, i);
  Result := i;
end;

procedure ParticleSystem_Changer_Destroy(ps, ind: Integer);
begin
  if ParticleSystem_Changer_Exists(ps, ind) then
    PartSystems[ps].changers[ind].created := False;
end;

procedure ParticleSystem_Changer_DestroyAll(ps: Integer);
begin
  if ParticleSystem_Exists(ps) then
  begin
    SetLength(PartSystems[ps].changers, 0);
    PartSystems[ps].cnumb := 0;
  end;
end;

function ParticleSystem_Changer_Exists(ps, ind: Integer): Boolean;
begin
  Result := False;
  if ParticleSystem_Exists(ps) then
    Result := (ind >= 0) and (ind < PartSystems[ps].cnumb) and PartSystems[ps].changers[ind].created;
end;

procedure ParticleSystem_Changer_Clear(ps, ind: Integer);
begin
  if not ParticleSystem_Changer_Exists(ps, ind) then
    Exit;

  with PartSystems[ps].changers[ind] do
  begin
    xmin := 0.0;
    xmax := 0.0;
    ymin := 0.0;
    ymax := 0.0;
    shape := 0;
    parttype1 := -1;
    parttype2 := -1;
    kind := 0;
  end;
end;

procedure ParticleSystem_Changer_Region(ps, ind: Integer; xmin, xmax, ymin, ymax: Real; shape: Integer);
begin
  if not ParticleSystem_Changer_Exists(ps, ind) then
    Exit;
  PartSystems[ps].changers[ind].xmin := xmin;
  PartSystems[ps].changers[ind].xmax := xmax;
  PartSystems[ps].changers[ind].ymin := ymin;
  PartSystems[ps].changers[ind].ymax := ymax;
  PartSystems[ps].changers[ind].shape := shape;
end;

procedure ParticleSystem_Changer_Types(ps, ind, parttype1, parttype2: Integer);
begin
  if not ParticleSystem_Changer_Exists(ps, ind) then
    Exit;
  PartSystems[ps].changers[ind].parttype1 := parttype1;
  PartSystems[ps].changers[ind].parttype2 := parttype2;
end;

procedure ParticleSystem_Changer_Kind(ps, ind, kind: Integer);
begin
  if ParticleSystem_Changer_Exists(ps, ind) then
    PartSystems[ps].changers[ind].kind := kind;
end;

procedure ParticleSystem_Particles_Create(ps: Integer; x, y: Real; parttype, number: Integer);
var
  i: Integer;
begin
  if not ParticleSystem_Exists(ps) then
    Exit;
  if not ParticleType_Exists(parttype) then
    Exit;

  with PartSystems[ps] do
  begin
    for i := 1 to number do
    begin
      if Length(particles) <= pnumb then
        SetLength(particles, pnumb + 100);
      Inc(pnumb);
      particles[pnumb - 1] := CreateParticle(x, y, parttype);
    end;
  end;
end;

procedure ParticleSystem_Particles_Create_Color(ps: Integer; x, y: Real; parttype: Integer; col: TColor; number: Integer);
var
  i: Integer;
begin
  if not ParticleSystem_Exists(ps) then
    Exit;
  if not ParticleType_Exists(parttype) then
    Exit;

  with PartSystems[ps] do
  begin
    for i := 1 to number do
    begin
      if Length(particles) <= pnumb then
        SetLength(particles, pnumb + 100);
      Inc(pnumb);
      particles[pnumb - 1] := CreateParticle(x, y, parttype);
      particles[pnumb - 1].color := col;
    end;
  end;
end;

procedure ParticleSystem_Particles_Clear(ps: Integer);
begin
  if not ParticleSystem_Exists(ps) then
    Exit;
  SetLength(PartSystems[ps].particles, 0);
  PartSystems[ps].pnumb := 0;
end;

function ParticleSystem_Particles_Count(ps: Integer): Integer;
begin
  Result := 0;
  if ParticleSystem_Exists(ps) then
    Result := PartSystems[ps].pnumb;
end;

function ParticleSystem_Create: Integer;
var
  i: Integer;
begin
  Part_Create_Sprites;
  i := 0;
  while (i < psCount) and PartSystems[i].created do
    Inc(i);
  if i = psCount then
  begin
    SetLength(PartSystems, i + 1);
    psCount := i + 1;
  end;
  PartSystems[i].created := True;
  ParticleSystem_Clear(i);
  Result := i;
end;

function ParticleSystem_Exists(ps: Integer): Boolean;
begin
  Result := (ps >= 0) and (ps < psCount) and PartSystems[ps].created;
end;

procedure ParticleSystem_Destroy(ps: Integer);
begin
  if ParticleSystem_Exists(ps) then
  begin
    ParticleSystem_Clear(ps);
    PartSystems[ps].created := False;
  end;
end;

procedure ParticleSystem_DestroyAll;
var
  i: Integer;
begin
  for i := 0 to psCount - 1 do
    ParticleSystem_Destroy(i);
  SetLength(PartSystems, 0);
  psCount := 0;
end;

procedure ParticleSystem_Clear(ps: Integer);
begin
  if not ParticleSystem_Exists(ps) then
    Exit;

  with PartSystems[ps] do
  begin
    SetLength(particles, 0);
    pnumb := 0;
    SetLength(emitters, 0);
    enumb := 0;
    SetLength(attractors, 0);
    anumb := 0;
    SetLength(destroyers, 0);
    dsnumb := 0;
    SetLength(deflectors, 0);
    dfnumb := 0;
    SetLength(changers, 0);
    cnumb := 0;
    oldtonew := True;
    depth := 0.0;
    xdraw := 0.0;
    ydraw := 0.0;
    autoupdate := True;
    autodraw := True;
  end;
end;

procedure ParticleSystem_DrawOrder(ps: Integer; oldtonew: Boolean);
begin
  if ParticleSystem_Exists(ps) then
    PartSystems[ps].oldtonew := oldtonew;
end;

procedure ParticleSystem_Depth(ps: Integer; depth: Real);
begin
  if ParticleSystem_Exists(ps) then
    PartSystems[ps].depth := depth;
end;

procedure ParticleSystem_Position(ps: Integer; x, y: Real);
begin
  if ParticleSystem_Exists(ps) then
  begin
    PartSystems[ps].xdraw := x;
    PartSystems[ps].ydraw := y;
  end;
end;

procedure ParticleSystem_AutomaticUpdate(ps: Integer; automatic: Boolean);
begin
  if ParticleSystem_Exists(ps) then
    PartSystems[ps].autoupdate := automatic;
end;

procedure ParticleSystem_AutomaticDraw(ps: Integer; automatic: Boolean);
begin
  if ParticleSystem_Exists(ps) then
    PartSystems[ps].autodraw := automatic;
end;

procedure HandleLife(ps: Integer);
var
  i, cnt, numb: Integer;
  pt: RPartType;
begin
  with PartSystems[ps] do
  begin
    for i := 0 to pnumb - 1 do
    begin
      pt := PartTypes[particles[i].parttype];
      Inc(particles[i].age);
      if particles[i].age >= particles[i].lifetime then
      begin
        particles[i].alive := False;
        numb := pt.deathnumber;
        if (numb < 0) and (Random(-numb) = 0) then
          numb := 1;
        if numb > 0 then
          ParticleSystem_Particles_Create(ps, particles[i].x, particles[i].y, pt.deathtype, numb);
      end;
      if particles[i].alive then
      begin
        numb := pt.stepnumber;
        if (numb < 0) and (Random(-numb) = 0) then
          numb := 1;
        if numb > 0 then
          ParticleSystem_Particles_Create(ps, particles[i].x, particles[i].y, pt.steptype, numb);
      end;
    end;

    cnt := 0;
    for i := 0 to pnumb - 1 do
    begin
      if particles[i].alive then
      begin
        if i <> cnt then
          particles[cnt] := particles[i];
        Inc(cnt);
      end;
    end;
    pnumb := cnt;
  end;
end;

procedure HandleMotion(ps: Integer);
var
  i, j: Integer;
  pt: RPartType;
  dx, dy, gx, gy, xadd, yadd: Real;
  ax, ay, d, f: Real;
  wdir, wsp: Real;
begin
  with PartSystems[ps] do
  begin
    for i := 0 to pnumb - 1 do
    begin
      pt := PartTypes[particles[i].parttype];
      particles[i].xold := particles[i].x;
      particles[i].yold := particles[i].y;
      particles[i].speed := particles[i].speed + pt.spincr;
      if particles[i].speed < 0.0 then
        particles[i].speed := 0.0;
      particles[i].dir := particles[i].dir + pt.dirincr;
      particles[i].ang := particles[i].ang + pt.angincr;

      xadd := 0.0;
      yadd := 0.0;
      if (pt.grav <> 0.0) or (anumb > 0) then
      begin
        Direction_To_Vector(particles[i].dir, particles[i].speed, dx, dy);
        if pt.grav <> 0.0 then
        begin
          Direction_To_Vector(pt.gravdir, pt.grav, gx, gy);
          dx := dx + gx;
          dy := dy + gy;
        end;
        for j := 0 to anumb - 1 do
        begin
          if attractors[j].created then
          begin
            ax := attractors[j].x - particles[i].x;
            ay := attractors[j].y - particles[i].y;
            d := Sqrt(ax * ax + ay * ay);
            if (d <= attractors[j].dist) and (d <> 0.0) and
               (attractors[j].force <> 0.0) and (attractors[j].dist <> 0.0) then
            begin
              gx := ax * attractors[j].force / d;
              gy := ay * attractors[j].force / d;
              if attractors[j].kind = 1 then
              begin
                gx := gx * (attractors[j].dist - d) / attractors[j].dist;
                gy := gy * (attractors[j].dist - d) / attractors[j].dist;
              end;
              if attractors[j].kind = 2 then
              begin
                f := (attractors[j].dist - d) / attractors[j].dist;
                gx := gx * f * f;
                gy := gy * f * f;
              end;
              if attractors[j].additive then
              begin
                dx := dx + gx;
                dy := dy + gy;
              end
              else
              begin
                xadd := xadd + gx;
                yadd := yadd + gy;
              end;
            end;
          end;
        end;
        Vector_To_Direction(dx, dy, particles[i].dir, particles[i].speed);
      end;

      wdir := ((particles[i].age + 3 * particles[i].ran) mod 24) / 6.0;
      if wdir > 2.0 then
        wdir := 4.0 - wdir;
      wdir := wdir - 1.0;

      wsp := ((particles[i].age + 4 * particles[i].ran) mod 20) / 5.0;
      if wsp > 2.0 then
        wsp := 4.0 - wsp;
      wsp := wsp - 1.0;

      Direction_To_Vector(
        particles[i].dir + wdir * pt.dirwiggle,
        particles[i].speed + wsp * pt.spwiggle,
        dx, dy);
      particles[i].x := particles[i].x + dx + xadd;
      particles[i].y := particles[i].y + dy + yadd;
    end;
  end;
end;

procedure HandleDeflectors(ps: Integer);
var
  i, j: Integer;
begin
  with PartSystems[ps] do
  begin
    for i := 0 to dfnumb - 1 do
    begin
      if (deflectors[i].xmin < deflectors[i].xmax) and
         (deflectors[i].ymin < deflectors[i].ymax) and
         deflectors[i].created then
      begin
        for j := 0 to pnumb - 1 do
        begin
          if (particles[j].x >= deflectors[i].xmin) and
             (particles[j].x <= deflectors[i].xmax) and
             (particles[j].y >= deflectors[i].ymin) and
             (particles[j].y <= deflectors[i].ymax) then
          begin
            if deflectors[i].kind = 1 then
            begin
              particles[j].dir := 180.0 - particles[j].dir;
              if particles[j].dir < 0.0 then
                particles[j].dir := particles[j].dir + 360.0;
              particles[j].x := particles[j].xold - (particles[j].x - particles[j].xold);
              particles[j].speed := particles[j].speed - deflectors[i].friction;
              if particles[j].speed < 0.0 then
                particles[j].speed := 0.0;
            end
            else
            begin
              particles[j].dir := 360.0 - particles[j].dir;
              particles[j].y := particles[j].yold - (particles[j].y - particles[j].yold);
              particles[j].speed := particles[j].speed - deflectors[i].friction;
              if particles[j].speed < 0.0 then
                particles[j].speed := 0.0;
            end;
          end;
        end;
      end;
    end;
  end;
end;

procedure HandleChangers(ps: Integer);
var
  i, j: Integer;
  xx, yy: Real;
  inside: Boolean;
  np: RParticle;
begin
  with PartSystems[ps] do
  begin
    for i := 0 to cnumb - 1 do
    begin
      if (changers[i].xmin < changers[i].xmax) and
         (changers[i].ymin < changers[i].ymax) and
         changers[i].created then
      begin
        for j := 0 to pnumb - 1 do
        begin
          if (particles[j].x >= changers[i].xmin) and
             (particles[j].x <= changers[i].xmax) and
             (particles[j].y >= changers[i].ymin) and
             (particles[j].y <= changers[i].ymax) then
          begin
            xx := (particles[j].x - (changers[i].xmin + changers[i].xmax) / 2.0) * 2.0 / (changers[i].xmax - changers[i].xmin);
            yy := (particles[j].y - (changers[i].ymin + changers[i].ymax) / 2.0) * 2.0 / (changers[i].ymax - changers[i].ymin);
            case changers[i].shape of
              0: inside := True;
              1: inside := (xx * xx + yy * yy <= 1.0);
              2: inside := (Abs(xx) + Abs(yy) <= 1.0);
            else
              inside := True;
            end;
            if inside and (particles[j].parttype = changers[i].parttype1) then
            begin
              np := CreateParticle(particles[j].x, particles[j].y, changers[i].parttype2);
              particles[j].parttype := np.parttype;
              if changers[i].kind = 0 then
                particles[j] := np
              else if changers[i].kind = 1 then
              begin
                particles[j].color := np.color;
                particles[j].alpha := np.alpha;
                particles[j].size := np.size;
                particles[j].spritestart := np.spritestart;
                particles[j].ang := np.ang;
              end
              else
              begin
                particles[j].speed := np.speed;
                particles[j].dir := np.dir;
              end;
            end;
          end;
        end;
      end;
    end;
  end;
end;

procedure HandleDestroyers(ps: Integer);
var
  i, j, cnt: Integer;
  xx, yy: Real;
begin
  with PartSystems[ps] do
  begin
    for i := 0 to dsnumb - 1 do
    begin
      if (destroyers[i].xmin < destroyers[i].xmax) and
         (destroyers[i].ymin < destroyers[i].ymax) and
         destroyers[i].created then
      begin
        for j := 0 to pnumb - 1 do
        begin
          if (particles[j].x >= destroyers[i].xmin) and
             (particles[j].x <= destroyers[i].xmax) and
             (particles[j].y >= destroyers[i].ymin) and
             (particles[j].y <= destroyers[i].ymax) then
          begin
            xx := (particles[j].x - (destroyers[i].xmin + destroyers[i].xmax) / 2.0) * 2.0 / (destroyers[i].xmax - destroyers[i].xmin);
            yy := (particles[j].y - (destroyers[i].ymin + destroyers[i].ymax) / 2.0) * 2.0 / (destroyers[i].ymax - destroyers[i].ymin);
            { Faithful to GM7 binary: ellipse and diamond conditions set alive := (dist <= 1.0) }
            case destroyers[i].shape of
              0: particles[j].alive := False;
              1: particles[j].alive := (xx * xx + yy * yy <= 1.0);
              2: particles[j].alive := (Abs(xx) + Abs(yy) <= 1.0);
            end;
          end;
        end;
      end;
    end;

    cnt := 0;
    for i := 0 to pnumb - 1 do
    begin
      if particles[i].alive then
      begin
        if i <> cnt then
          particles[cnt] := particles[i];
        Inc(cnt);
      end;
    end;
    pnumb := cnt;
  end;
end;

procedure HandleShape(ps: Integer);
var
  i: Integer;
  val: Real;
  pt: RPartType;
begin
  with PartSystems[ps] do
  begin
    for i := 0 to pnumb - 1 do
    begin
      pt := PartTypes[particles[i].parttype];
      particles[i].size := particles[i].size + pt.sizeincr;
      if particles[i].size < 0.0 then
        particles[i].size := 0.0;
      Compute_Color(particles[i]);
      if particles[i].lifetime <= 0 then
        val := 1.0
      else
        val := (2 * particles[i].age) / particles[i].lifetime;
      if val < 1.0 then
        particles[i].alpha := (1.0 - val) * pt.alphastart + val * pt.alphamiddle
      else
        particles[i].alpha := (2.0 - val) * pt.alphamiddle + (val - 1.0) * pt.alphaend;
    end;
  end;
end;

procedure ParticleSystem_Update(ps: Integer);
var
  i: Integer;
begin
  if not ParticleSystem_Exists(ps) then
    Exit;

  HandleLife(ps);
  HandleMotion(ps);
  if PartSystems[ps].dfnumb > 0 then
    HandleDeflectors(ps);
  if PartSystems[ps].cnumb > 0 then
    HandleChangers(ps);
  if PartSystems[ps].dsnumb > 0 then
    HandleDestroyers(ps);
  HandleShape(ps);

  with PartSystems[ps] do
  begin
    for i := 0 to enumb - 1 do
    begin
      if emitters[i].created and (emitters[i].number <> 0) then
        ParticleSystem_Emitter_Burst(ps, i, emitters[i].parttype, emitters[i].number);
    end;
  end;
end;

procedure ParticleSystem_UpdateAll;
var
  i: Integer;
begin
  for i := 0 to psCount - 1 do
    if ParticleSystem_Exists(i) and PartSystems[i].autoupdate then
      ParticleSystem_Update(i);
end;

procedure DrawParticle(p: RParticle; xoff, yoff: Real);
var
  pt: RPartType;
  spr: CSprite;
  subimg: Integer;
  w, ang, sz: Real;
begin
  if p.lifetime <= 0 then
    Exit;

  pt := PartTypes[p.parttype];
  if Sprite_Exists(pt.sprite) then
    spr := Sprite_Data(pt.sprite)
  else
  begin
    if (pt.shape < 0) or (pt.shape >= 14) then
      Exit;
    spr := part_sprites[pt.shape];
  end;

  if (spr = nil) or (spr.i_numb <= 0) then
    Exit;

  if pt.spriteanim then
  begin
    if pt.spritestretch then
      subimg := Floor((p.age * spr.i_numb) / p.lifetime) + p.spritestart
    else
      subimg := p.age + p.spritestart;
  end
  else
    subimg := p.spritestart;

  w := ((p.age + 2 * p.ran) mod 16) / 4.0;
  if w > 2.0 then
    w := 4.0 - w;
  w := w - 1.0;

  ang := p.ang;
  if pt.angrel then
    ang := ang + p.dir;
  ang := ang + w * pt.angwiggle;

  w := ((p.age + p.ran) mod 16) / 4.0;
  if w > 2.0 then
    w := 4.0 - w;
  sz := p.size + (w - 1.0) * pt.sizewiggle;

  if pt.additiveblend then
    GR_D3D_Set_Blend(1);

  spr.Draw(subimg, p.x + xoff, p.y + yoff, sz * pt.xscale, sz * pt.yscale, ang, LongWord(p.color), p.alpha);

  if pt.additiveblend then
    GR_D3D_Set_Blend(0);
end;

procedure ParticleSystem_Draw(ps: Integer);
var
  oldinterp: Boolean;
  i: Integer;
begin
  if not ParticleSystem_Exists(ps) then
    Exit;

  oldinterp := GR_D3D_Get_Texture_Interpolation;
  GR_D3D_Set_Texture_Interpolation(True);
  with PartSystems[ps] do
  begin
    if oldtonew then
    begin
      for i := 0 to pnumb - 1 do
        DrawParticle(particles[i], xdraw, ydraw);
    end
    else
    begin
      for i := pnumb - 1 downto 0 do
        DrawParticle(particles[i], xdraw, ydraw);
    end;
  end;
  GR_D3D_Set_Texture_Interpolation(oldinterp);
end;

function ParticleSystem_LargestDepth: Real;
var
  i: Integer;
begin
  Result := -1000000000.0;
  for i := 0 to psCount - 1 do
    if ParticleSystem_Exists(i) and PartSystems[i].autodraw and (PartSystems[i].depth > Result) then
      Result := PartSystems[i].depth;
end;

function ParticleSystem_NextDepth(depth: Real): Real;
var
  i: Integer;
begin
  Result := -1000000000.0;
  for i := 0 to psCount - 1 do
    if ParticleSystem_Exists(i) and PartSystems[i].autodraw and
       (PartSystems[i].depth > Result) and (PartSystems[i].depth < depth) then
      Result := PartSystems[i].depth;
end;

procedure ParticleSystem_DrawDepth(depth: Real);
var
  i: Integer;
begin
  for i := 0 to psCount - 1 do
    if ParticleSystem_Exists(i) and PartSystems[i].autodraw and
       (Abs(PartSystems[i].depth - depth) < 0.01) then
      ParticleSystem_Draw(i);
end;

initialization
  ParticleType_DestroyAll;
  ParticleSystem_DestroyAll;

end.
