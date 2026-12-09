unit Particle_Effect;

{$mode delphi}

interface

uses
  Graphics;

procedure Effect_Create(below: Boolean; kind: Integer; x, y: Real; size: Integer; col: TColor);
procedure Effect_Clear;

implementation

uses
  Run_Global, Particle_Main;

var
  types_created: Boolean = False;
  ps_below: Integer = -1;
  ps_above: Integer = -1;

  pt_explosion: array[0..5] of Integer;
  pt_ring: array[0..2] of Integer;
  pt_ellipse: array[0..2] of Integer;
  pt_firework: array[0..2] of Integer;
  pt_smoke: array[0..2] of Integer;
  pt_smokeup: array[0..2] of Integer;
  pt_star: array[0..2] of Integer;
  pt_spark: array[0..2] of Integer;
  pt_flare: array[0..2] of Integer;
  pt_cloud: array[0..2] of Integer;
  pt_rain: Integer;
  pt_snow: Integer;

function Speed_Factor: Real;
begin
  if (Run_Room.r_speed > 30) and (FPS > 30) then
  begin
    if (Run_Room.r_speed / FPS) >= 1.2 then
      Result := 30.0 / FPS
    else
      Result := 30.0 / Run_Room.r_speed;
  end
  else
    Result := 1.0;
end;

procedure Eff_Create00;
var
  i: Integer;
begin
  for i := 0 to 5 do
    pt_explosion[i] := ParticleType_Create;
end;

procedure Eff_Effect00(ps: Integer; x, y: Real; size: Integer; col: TColor);
var
  sf: Real;
begin
  sf := Speed_Factor;
  if size = 0 then
  begin
    ParticleType_Shape(pt_explosion[0], 10);
    ParticleType_Size(pt_explosion[0], 0.1, 0.1, 0.05 * sf, 0.0);
    ParticleType_Orientation(pt_explosion[0], 0.0, 360.0, 0.0, 0.0, False);
    ParticleType_Direction(pt_explosion[0], 0.0, 360.0, 0.0, 0.0);
    ParticleType_Speed(pt_explosion[0], 2.0 * sf, 2.0 * sf, -0.1 * sf, 0.0);
    ParticleType_Alpha2(pt_explosion[0], 0.6, 0.0);
    ParticleType_Life(pt_explosion[0], Round(10.0 / sf), Round(15.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_explosion[0], col, 20);

    ParticleType_Shape(pt_explosion[1], 10);
    ParticleType_Size(pt_explosion[1], 0.1, 0.1, 0.1 * sf, 0.0);
    ParticleType_Orientation(pt_explosion[1], 0.0, 360.0, 0.0, 0.0, False);
    ParticleType_Alpha2(pt_explosion[1], 0.8, 0.0);
    ParticleType_Life(pt_explosion[1], Round(15.0 / sf), Round(15.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_explosion[1], clBlack, 1);
  end
  else if size = 2 then
  begin
    ParticleType_Shape(pt_explosion[4], 10);
    ParticleType_Size(pt_explosion[4], 0.4, 0.4, 0.2 * sf, 0.0);
    ParticleType_Orientation(pt_explosion[4], 0.0, 360.0, 0.0, 0.0, False);
    ParticleType_Direction(pt_explosion[4], 0.0, 360.0, 0.0, 0.0);
    ParticleType_Speed(pt_explosion[4], 7.0 * sf, 7.0 * sf, -0.2 * sf, 0.0);
    ParticleType_Alpha2(pt_explosion[4], 0.6, 0.0);
    ParticleType_Life(pt_explosion[4], Round(15.0 / sf), Round(20.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_explosion[4], col, 20);

    ParticleType_Shape(pt_explosion[5], 10);
    ParticleType_Size(pt_explosion[5], 0.4, 0.4, 0.4 * sf, 0.0);
    ParticleType_Orientation(pt_explosion[5], 0.0, 360.0, 0.0, 0.0, False);
    ParticleType_Alpha2(pt_explosion[5], 0.8, 0.0);
    ParticleType_Life(pt_explosion[5], Round(20.0 / sf), Round(20.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_explosion[5], clBlack, 1);
  end
  else
  begin
    ParticleType_Shape(pt_explosion[2], 10);
    ParticleType_Size(pt_explosion[2], 0.3, 0.3, 0.1 * sf, 0.0);
    ParticleType_Orientation(pt_explosion[2], 0.0, 360.0, 0.0, 0.0, False);
    ParticleType_Direction(pt_explosion[2], 0.0, 360.0, 0.0, 0.0);
    ParticleType_Speed(pt_explosion[2], 4.0 * sf, 4.0 * sf, -0.18 * sf, 0.0);
    ParticleType_Alpha2(pt_explosion[2], 0.6, 0.0);
    ParticleType_Life(pt_explosion[2], Round(12.0 / sf), Round(17.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_explosion[2], col, 20);

    ParticleType_Shape(pt_explosion[3], 10);
    ParticleType_Size(pt_explosion[3], 0.3, 0.3, 0.2 * sf, 0.0);
    ParticleType_Orientation(pt_explosion[3], 0.0, 360.0, 0.0, 0.0, False);
    ParticleType_Alpha2(pt_explosion[3], 0.8, 0.0);
    ParticleType_Life(pt_explosion[3], Round(17.0 / sf), Round(17.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_explosion[3], clBlack, 1);
  end;
end;

procedure Eff_Create01;
var
  i: Integer;
begin
  for i := 0 to 2 do
    pt_ring[i] := ParticleType_Create;
end;

procedure Eff_Effect01(ps: Integer; x, y: Real; size: Integer; col: TColor);
var
  sf: Real;
begin
  sf := Speed_Factor;
  if size = 0 then
  begin
    ParticleType_Shape(pt_ring[0], 6);
    ParticleType_Alpha2(pt_ring[0], 1.0, 0.0);
    ParticleType_Size(pt_ring[0], 0.0, 0.0, 0.15 * sf, 0.0);
    ParticleType_Life(pt_ring[0], Round(10.0 / sf), Round(12.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_ring[0], col, 1);
  end
  else if size = 2 then
  begin
    ParticleType_Shape(pt_ring[2], 6);
    ParticleType_Alpha2(pt_ring[2], 1.0, 0.0);
    ParticleType_Size(pt_ring[2], 0.0, 0.0, 0.4 * sf, 0.0);
    ParticleType_Life(pt_ring[2], Round(18.0 / sf), Round(20.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_ring[2], col, 1);
  end
  else
  begin
    ParticleType_Shape(pt_ring[1], 6);
    ParticleType_Alpha2(pt_ring[1], 1.0, 0.0);
    ParticleType_Size(pt_ring[1], 0.0, 0.0, 0.25 * sf, 0.0);
    ParticleType_Life(pt_ring[1], Round(13.0 / sf), Round(15.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_ring[1], col, 1);
  end;
end;

procedure Eff_Create02;
var
  i: Integer;
begin
  for i := 0 to 2 do
    pt_ellipse[i] := ParticleType_Create;
end;

procedure Eff_Effect02(ps: Integer; x, y: Real; size: Integer; col: TColor);
var
  sf: Real;
begin
  sf := Speed_Factor;
  if size = 0 then
  begin
    ParticleType_Shape(pt_ellipse[0], 6);
    ParticleType_Alpha2(pt_ellipse[0], 1.0, 0.0);
    ParticleType_Size(pt_ellipse[0], 0.0, 0.0, 0.2 * sf, 0.0);
    ParticleType_Scale(pt_ellipse[0], 1.0, 0.5);
    ParticleType_Life(pt_ellipse[0], Round(10.0 / sf), Round(12.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_ellipse[0], col, 1);
  end
  else if size = 2 then
  begin
    ParticleType_Shape(pt_ellipse[2], 6);
    ParticleType_Alpha2(pt_ellipse[2], 1.0, 0.0);
    ParticleType_Size(pt_ellipse[2], 0.0, 0.0, 0.6 * sf, 0.0);
    ParticleType_Scale(pt_ellipse[2], 1.0, 0.5);
    ParticleType_Life(pt_ellipse[2], Round(18.0 / sf), Round(20.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_ellipse[2], col, 1);
  end
  else
  begin
    ParticleType_Shape(pt_ellipse[1], 6);
    ParticleType_Alpha2(pt_ellipse[1], 1.0, 0.0);
    ParticleType_Size(pt_ellipse[1], 0.0, 0.0, 0.35 * sf, 0.0);
    ParticleType_Scale(pt_ellipse[1], 1.0, 0.5);
    ParticleType_Life(pt_ellipse[1], Round(13.0 / sf), Round(15.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_ellipse[1], col, 1);
  end;
end;

procedure Eff_Create03;
var
  i: Integer;
begin
  for i := 0 to 2 do
    pt_firework[i] := ParticleType_Create;
end;

procedure Eff_Effect03(ps: Integer; x, y: Real; size: Integer; col: TColor);
var
  sf: Real;
begin
  sf := Speed_Factor;
  { Faithful to GM7 binary: all three sizes configure and spawn pt_firework[1] }
  if size = 0 then
  begin
    ParticleType_Shape(pt_firework[1], 8);
    ParticleType_Size(pt_firework[1], 0.1, 0.2, 0.0, 0.0);
    ParticleType_Speed(pt_firework[1], 0.5 * sf, 3.0 * sf, 0.0, 0.0);
    ParticleType_Direction(pt_firework[1], 0.0, 360.0, 0.0, 0.0);
    ParticleType_Alpha2(pt_firework[1], 1.0, 0.4);
    ParticleType_Life(pt_firework[1], Round(15.0 / sf), Round(25.0 / sf));
    ParticleType_Gravity(pt_firework[1], 0.1 * sf, 270.0);
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_firework[1], col, 75);
  end
  else if size = 2 then
  begin
    ParticleType_Shape(pt_firework[1], 8);
    ParticleType_Size(pt_firework[1], 0.1, 0.2, 0.0, 0.0);
    ParticleType_Speed(pt_firework[1], 0.5 * sf, 8.0 * sf, 0.0, 0.0);
    ParticleType_Direction(pt_firework[1], 0.0, 360.0, 0.0, 0.0);
    ParticleType_Alpha2(pt_firework[1], 1.0, 0.4);
    ParticleType_Life(pt_firework[1], Round(30.0 / sf), Round(40.0 / sf));
    ParticleType_Gravity(pt_firework[1], 0.17 * sf, 270.0);
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_firework[1], col, 250);
  end
  else
  begin
    ParticleType_Shape(pt_firework[1], 8);
    ParticleType_Size(pt_firework[1], 0.1, 0.2, 0.0, 0.0);
    ParticleType_Speed(pt_firework[1], 0.5 * sf, 6.0 * sf, 0.0, 0.0);
    ParticleType_Direction(pt_firework[1], 0.0, 360.0, 0.0, 0.0);
    ParticleType_Alpha2(pt_firework[1], 1.0, 0.4);
    ParticleType_Life(pt_firework[1], Round(20.0 / sf), Round(30.0 / sf));
    ParticleType_Gravity(pt_firework[1], 0.15 * sf, 270.0);
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_firework[1], col, 150);
  end;
end;

procedure Eff_Create04;
var
  i: Integer;
begin
  for i := 0 to 2 do
    pt_smoke[i] := ParticleType_Create;
end;

procedure Eff_Effect04(ps: Integer; x, y: Real; size: Integer; col: TColor);
var
  sf: Real;
  i: Integer;
begin
  sf := Speed_Factor;
  if size = 0 then
  begin
    ParticleType_Shape(pt_smoke[0], 10);
    ParticleType_Size(pt_smoke[0], 0.2, 0.4, -0.01 * sf, 0.0);
    ParticleType_Alpha2(pt_smoke[0], 0.4, 0.0);
    ParticleType_Life(pt_smoke[0], Round(25.0 / sf), Round(25.0 / sf));
    for i := 0 to 5 do
      ParticleSystem_Particles_Create_Color(ps, x - 5.0 + Random(10), y - 5.0 + Random(10), pt_smoke[0], col, 1);
  end
  else if size = 2 then
  begin
    ParticleType_Shape(pt_smoke[2], 10);
    ParticleType_Size(pt_smoke[2], 0.4, 1.0, -0.01 * sf, 0.0);
    ParticleType_Alpha2(pt_smoke[2], 0.4, 0.0);
    ParticleType_Life(pt_smoke[2], Round(50.0 / sf), Round(50.0 / sf));
    for i := 0 to 15 do
      ParticleSystem_Particles_Create_Color(ps, x - 30.0 + Random(60), y - 30.0 + Random(60), pt_smoke[2], col, 1);
  end
  else
  begin
    ParticleType_Shape(pt_smoke[1], 10);
    ParticleType_Size(pt_smoke[1], 0.4, 0.7, -0.01 * sf, 0.0);
    ParticleType_Alpha2(pt_smoke[1], 0.4, 0.0);
    ParticleType_Life(pt_smoke[1], Round(30.0 / sf), Round(30.0 / sf));
    for i := 0 to 10 do
      ParticleSystem_Particles_Create_Color(ps, x - 15.0 + Random(30), y - 15.0 + Random(30), pt_smoke[1], col, 1);
  end;
end;

procedure Eff_Create05;
var
  i: Integer;
begin
  for i := 0 to 2 do
    pt_smokeup[i] := ParticleType_Create;
end;

procedure Eff_Effect05(ps: Integer; x, y: Real; size: Integer; col: TColor);
var
  sf: Real;
  i: Integer;
begin
  sf := Speed_Factor;
  if size = 0 then
  begin
    ParticleType_Shape(pt_smokeup[0], 10);
    ParticleType_Size(pt_smokeup[0], 0.2, 0.4, -0.01 * sf, 0.0);
    ParticleType_Alpha2(pt_smokeup[0], 0.4, 0.0);
    ParticleType_Speed(pt_smokeup[0], 3.0 * sf, 4.0 * sf, 0.0, 0.0);
    ParticleType_Direction(pt_smokeup[0], 90.0, 90.0, 0.0, 0.0);
    ParticleType_Life(pt_smokeup[0], Round(25.0 / sf), Round(25.0 / sf));
    for i := 0 to 5 do
      ParticleSystem_Particles_Create_Color(ps, x - 5.0 + Random(10), y - 5.0 + Random(10), pt_smokeup[0], col, 1);
  end
  else if size = 2 then
  begin
    ParticleType_Shape(pt_smokeup[2], 10);
    ParticleType_Size(pt_smokeup[2], 0.4, 1.0, -0.01 * sf, 0.0);
    ParticleType_Alpha2(pt_smokeup[2], 0.4, 0.0);
    ParticleType_Speed(pt_smokeup[2], 6.0 * sf, 7.0 * sf, 0.0, 0.0);
    ParticleType_Direction(pt_smokeup[2], 90.0, 90.0, 0.0, 0.0);
    ParticleType_Life(pt_smokeup[2], Round(50.0 / sf), Round(50.0 / sf));
    for i := 0 to 15 do
      ParticleSystem_Particles_Create_Color(ps, x - 30.0 + Random(60), y - 30.0 + Random(60), pt_smokeup[2], col, 1);
  end
  else
  begin
    ParticleType_Shape(pt_smokeup[1], 10);
    ParticleType_Size(pt_smokeup[1], 0.4, 0.7, -0.01 * sf, 0.0);
    ParticleType_Alpha2(pt_smokeup[1], 0.4, 0.0);
    ParticleType_Speed(pt_smokeup[1], 5.0 * sf, 6.0 * sf, 0.0, 0.0);
    ParticleType_Direction(pt_smokeup[1], 90.0, 90.0, 0.0, 0.0);
    ParticleType_Life(pt_smokeup[1], Round(30.0 / sf), Round(30.0 / sf));
    for i := 0 to 10 do
      ParticleSystem_Particles_Create_Color(ps, x - 15.0 + Random(30), y - 15.0 + Random(30), pt_smokeup[1], col, 1);
  end;
end;

procedure Eff_Create06;
var
  i: Integer;
begin
  for i := 0 to 2 do
    pt_star[i] := ParticleType_Create;
end;

procedure Eff_Effect06(ps: Integer; x, y: Real; size: Integer; col: TColor);
var
  sf: Real;
begin
  sf := Speed_Factor;
  if size = 0 then
  begin
    ParticleType_Shape(pt_star[0], 4);
    ParticleType_Size(pt_star[0], 0.4, 0.3, -0.02 * sf, 0.0);
    ParticleType_Orientation(pt_star[0], 0.0, 360.0, 0.0, 0.0, False);
    ParticleType_Life(pt_star[0], Round(20.0 / sf), Round(20.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_star[0], col, 1);
  end
  else if size = 2 then
  begin
    ParticleType_Shape(pt_star[2], 4);
    ParticleType_Size(pt_star[2], 1.2, 1.2, -0.04 * sf, 0.0);
    ParticleType_Orientation(pt_star[2], 0.0, 360.0, 0.0, 0.0, False);
    ParticleType_Life(pt_star[2], Round(30.0 / sf), Round(30.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_star[2], col, 1);
  end
  else
  begin
    ParticleType_Shape(pt_star[1], 4);
    ParticleType_Size(pt_star[1], 0.75, 0.75, -0.03 * sf, 0.0);
    ParticleType_Orientation(pt_star[1], 0.0, 360.0, 0.0, 0.0, False);
    ParticleType_Life(pt_star[1], Round(25.0 / sf), Round(25.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_star[1], col, 1);
  end;
end;

procedure Eff_Create07;
var
  i: Integer;
begin
  for i := 0 to 2 do
    pt_spark[i] := ParticleType_Create;
end;

procedure Eff_Effect07(ps: Integer; x, y: Real; size: Integer; col: TColor);
var
  sf: Real;
begin
  sf := Speed_Factor;
  if size = 0 then
  begin
    ParticleType_Shape(pt_spark[0], 9);
    ParticleType_Size(pt_spark[0], 0.4, 0.4, -0.02 * sf, 0.0);
    ParticleType_Orientation(pt_spark[0], 0.0, 360.0, 0.0, 0.0, False);
    ParticleType_Life(pt_spark[0], Round(20.0 / sf), Round(20.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_spark[0], col, 1);
  end
  else if size = 2 then
  begin
    ParticleType_Shape(pt_spark[2], 9);
    ParticleType_Size(pt_spark[2], 1.2, 1.2, -0.04 * sf, 0.0);
    ParticleType_Orientation(pt_spark[2], 0.0, 360.0, 0.0, 0.0, False);
    ParticleType_Life(pt_spark[2], Round(30.0 / sf), Round(30.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_spark[2], col, 1);
  end
  else
  begin
    ParticleType_Shape(pt_spark[1], 9);
    ParticleType_Size(pt_spark[1], 0.75, 0.75, -0.03 * sf, 0.0);
    ParticleType_Orientation(pt_spark[1], 0.0, 360.0, 0.0, 0.0, False);
    ParticleType_Life(pt_spark[1], Round(25.0 / sf), Round(25.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_spark[1], col, 1);
  end;
end;

procedure Eff_Create08;
var
  i: Integer;
begin
  for i := 0 to 2 do
    pt_flare[i] := ParticleType_Create;
end;

procedure Eff_Effect08(ps: Integer; x, y: Real; size: Integer; col: TColor);
var
  sf: Real;
begin
  sf := Speed_Factor;
  if size = 0 then
  begin
    ParticleType_Shape(pt_flare[0], 8);
    ParticleType_Size(pt_flare[0], 0.4, 0.4, -0.02 * sf, 0.0);
    ParticleType_Orientation(pt_flare[0], 0.0, 360.0, 0.0, 0.0, False);
    ParticleType_Life(pt_flare[0], Round(20.0 / sf), Round(20.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_flare[0], col, 1);
  end
  else if size = 2 then
  begin
    ParticleType_Shape(pt_flare[2], 8);
    ParticleType_Size(pt_flare[2], 1.2, 1.2, -0.04 * sf, 0.0);
    ParticleType_Orientation(pt_flare[2], 0.0, 360.0, 0.0, 0.0, False);
    ParticleType_Life(pt_flare[2], Round(30.0 / sf), Round(30.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_flare[2], col, 1);
  end
  else
  begin
    ParticleType_Shape(pt_flare[1], 8);
    ParticleType_Size(pt_flare[1], 0.75, 0.75, -0.03 * sf, 0.0);
    ParticleType_Orientation(pt_flare[1], 0.0, 360.0, 0.0, 0.0, False);
    ParticleType_Life(pt_flare[1], Round(25.0 / sf), Round(25.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_flare[1], col, 1);
  end;
end;

procedure Eff_Create09;
var
  i: Integer;
begin
  for i := 0 to 2 do
    pt_cloud[i] := ParticleType_Create;
end;

procedure Eff_Effect09(ps: Integer; x, y: Real; size: Integer; col: TColor);
var
  sf: Real;
begin
  sf := Speed_Factor;
  if size = 0 then
  begin
    ParticleType_Shape(pt_cloud[0], 10);
    ParticleType_Size(pt_cloud[0], 2.0, 2.0, 0.0, 0.0);
    ParticleType_Scale(pt_cloud[0], 1.0, 0.5);
    ParticleType_Alpha3(pt_cloud[0], 0.0, 0.3, 0.0);
    ParticleType_Life(pt_cloud[0], Round(100.0 / sf), Round(100.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_cloud[0], col, 1);
  end
  else if size = 2 then
  begin
    ParticleType_Shape(pt_cloud[2], 10);
    ParticleType_Size(pt_cloud[2], 8.0, 8.0, 0.0, 0.0);
    ParticleType_Scale(pt_cloud[2], 1.0, 0.5);
    ParticleType_Alpha3(pt_cloud[2], 0.0, 0.3, 0.0);
    ParticleType_Life(pt_cloud[2], Round(100.0 / sf), Round(100.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_cloud[2], col, 1);
  end
  else
  begin
    ParticleType_Shape(pt_cloud[1], 10);
    ParticleType_Size(pt_cloud[1], 4.0, 4.0, 0.0, 0.0);
    ParticleType_Scale(pt_cloud[1], 1.0, 0.5);
    ParticleType_Alpha3(pt_cloud[1], 0.0, 0.3, 0.0);
    ParticleType_Life(pt_cloud[1], Round(100.0 / sf), Round(100.0 / sf));
    ParticleSystem_Particles_Create_Color(ps, x, y, pt_cloud[1], col, 1);
  end;
end;

procedure Eff_Create10;
begin
  pt_rain := ParticleType_Create;
end;

procedure Eff_Effect10(ps: Integer; x, y: Real; size: Integer; col: TColor);
var
  sf: Real;
  i: Integer;
begin
  sf := Speed_Factor;
  ParticleType_Shape(pt_rain, 3);
  ParticleType_Size(pt_rain, 0.2, 0.3, 0.0, 0.0);
  ParticleType_Orientation(pt_rain, 0.0, 0.0, 0.0, 0.0, True);
  ParticleType_Speed(pt_rain, 7.0 * sf, 7.0 * sf, 0.0, 0.0);
  ParticleType_Direction(pt_rain, 260.0, 260.0, 0.0, 0.0);
  ParticleType_Alpha1(pt_rain, 0.4);
  ParticleType_Life(pt_rain, Round(0.2 * Run_Room.r_height / sf), Round(0.2 * Run_Room.r_height / sf));
  if size = 0 then
  begin
    for i := 0 to 1 do
      ParticleSystem_Particles_Create_Color(ps, Random * 1.2 * Run_Room.r_width, -30 + Random(20), pt_rain, col, 1);
  end
  else if size = 2 then
  begin
    for i := 0 to 8 do
      ParticleSystem_Particles_Create_Color(ps, Random * 1.2 * Run_Room.r_width, -30 + Random(20), pt_rain, col, 1);
  end
  else
  begin
    for i := 0 to 4 do
      ParticleSystem_Particles_Create_Color(ps, Random * 1.2 * Run_Room.r_width, -30 + Random(20), pt_rain, col, 1);
  end;
end;

procedure Eff_Create11;
begin
  pt_snow := ParticleType_Create;
end;

procedure Eff_Effect11(ps: Integer; x, y: Real; size: Integer; col: TColor);
var
  sf: Real;
  i: Integer;
begin
  sf := Speed_Factor;
  ParticleType_Shape(pt_snow, 13);
  ParticleType_Size(pt_snow, 0.1, 0.25, 0.0, 0.0);
  ParticleType_Alpha1(pt_snow, 0.6);
  ParticleType_Orientation(pt_snow, 0.0, 360.0, 0.0, 0.0, False);
  ParticleType_Speed(pt_snow, 2.5 * sf, 3.0 * sf, 0.0, 0.0);
  ParticleType_Direction(pt_snow, 240.0, 300.0, 0.0, 20.0);
  ParticleType_Life(pt_snow, Round(0.5 * Run_Room.r_height / sf), Round(0.5 * Run_Room.r_height / sf));
  if size = 0 then
  begin
    for i := 0 to 0 do
      ParticleSystem_Particles_Create_Color(ps, Random * 1.2 * Run_Room.r_width - 60.0, -30 + Random(20), pt_snow, col, 1);
  end
  else if size = 2 then
  begin
    for i := 0 to 6 do
      ParticleSystem_Particles_Create_Color(ps, Random * 1.2 * Run_Room.r_width - 60.0, -30 + Random(20), pt_snow, col, 1);
  end
  else
  begin
    for i := 0 to 2 do
      ParticleSystem_Particles_Create_Color(ps, Random * 1.2 * Run_Room.r_width - 60.0, -30 + Random(20), pt_snow, col, 1);
  end;
end;

procedure Eff_Create_Types;
begin
  types_created := True;
  Eff_Create00;
  Eff_Create01;
  Eff_Create02;
  Eff_Create03;
  Eff_Create04;
  Eff_Create05;
  Eff_Create06;
  Eff_Create07;
  Eff_Create08;
  Eff_Create09;
  Eff_Create10;
  Eff_Create11;
end;

procedure Eff_Check_Systems;
begin
  if not ParticleSystem_Exists(ps_below) then
  begin
    ps_below := ParticleSystem_Create;
    ParticleSystem_Depth(ps_below, 100000.0);
  end;
  if not ParticleSystem_Exists(ps_above) then
  begin
    ps_above := ParticleSystem_Create;
    ParticleSystem_Depth(ps_above, -100000.0);
  end;
  if not types_created then
    Eff_Create_Types;
end;

procedure Effect_Create(below: Boolean; kind: Integer; x, y: Real; size: Integer; col: TColor);
var
  ps: Integer;
begin
  Eff_Check_Systems;
  if below then
    ps := ps_below
  else
    ps := ps_above;

  case kind of
    0:  Eff_Effect00(ps, x, y, size, col);
    1:  Eff_Effect01(ps, x, y, size, col);
    2:  Eff_Effect02(ps, x, y, size, col);
    3:  Eff_Effect03(ps, x, y, size, col);
    4:  Eff_Effect04(ps, x, y, size, col);
    5:  Eff_Effect05(ps, x, y, size, col);
    6:  Eff_Effect06(ps, x, y, size, col);
    7:  Eff_Effect07(ps, x, y, size, col);
    8:  Eff_Effect08(ps, x, y, size, col);
    9:  Eff_Effect09(ps, x, y, size, col);
    10: Eff_Effect10(ps, x, y, size, col);
    11: Eff_Effect11(ps, x, y, size, col);
  end;
end;

procedure Effect_Clear;
begin
  ParticleSystem_Particles_Clear(ps_below);
  ParticleSystem_Particles_Clear(ps_above);
end;

end.
