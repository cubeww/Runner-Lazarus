unit Instance_Class;

{$mode delphi}

interface

uses
  SysUtils, Types, Graphics, Variable_Class, Support_Stream;

type
  CInstance = class
  public
    i_id: Integer;                      // +4
    i_spriteindex: Integer;             // +8
    i_imageindex: Real;                 // +12
    i_imagespeed: Real;                 // +20
    i_imagescalex: Real;                // +28
    i_imagescaley: Real;                // +36
    i_imageangle: Real;                 // +44
    i_imagealpha: Real;                 // +52
    i_imageblend: LongWord;             // +60
    i_maskindex: Integer;               // +64
    i_depth: Real;                      // +68
    i_x: Real;                          // +80
    i_y: Real;                          // +88
    i_xstart: Real;                     // +96
    i_ystart: Real;                     // +104
    i_xprevious: Real;                  // +112
    i_yprevious: Real;                  // +120
    i_direction: Real;                  // +128
    i_speed: Real;                      // +136
    i_friction: Real;                   // +144
    i_gravitydir: Real;                 // +152
    i_gravity: Real;                    // +160
    i_hspeed: Real;                     // +168
    i_vspeed: Real;                     // +176
    i_bbox: TRect;                      // +184
    i_visible: Boolean;                 // +200
    i_solid: Boolean;                   // +201
    i_persistent: Boolean;              // +202
    i_objectindex: Integer;             // +204
    i_obj: TObject;                     // +208 (CObject)
    i_timer: array[0..11] of Integer;   // +212
    i_vars: CVariableList;              // +260
    i_marked: Boolean;                  // +264
    i_deactivated: Boolean;             // +265
    i_pathindex: Integer;               // +268
    i_pathposition: Real;               // +272
    i_pathpositionprevious: Real;       // +280
    i_pathspeed: Real;                  // +288
    i_pathscale: Real;                  // +296
    i_pathorientation: Real;            // +304
    i_pathend: Integer;                 // +312
    i_pathxstart: Real;                 // +316
    i_pathystart: Real;                 // +324
    i_timelineindex: Integer;           // +336
    i_timelineposition: Real;           // +344
    i_timelinespeed: Real;              // +352
    i_timeline_running: Boolean;        // +360
    i_timeline_loop: Boolean;           // +361
    i_initcode: string;                 // +364

    procedure Compute_BoundingBox;
    procedure Compute_Speed1;
    procedure Compute_Speed2;

    procedure Set_SpriteIndex(val: Integer);
    procedure Set_MaskIndex(val: Integer);
    procedure Set_ObjectIndex(val: Integer);
    procedure Set_ImageScaleX(val: Real);
    procedure Set_ImageScaleY(val: Real);
    procedure Set_ImageAngle(val: Real);
    procedure Set_Direction(val: Real);
    procedure Set_Speed(val: Real);
    procedure Set_HSpeed(val: Real);
    procedure Set_VSpeed(val: Real);
    function Get_Timer(ind: Integer): Integer;
    procedure Set_Timer(ind, val: Integer);
    function Get_ImageNumber: Integer;
    procedure Set_PathPosition(val: Real);
    procedure Set_PathPositionPrevious(val: Real);
    procedure Set_PathSpeed(val: Real);

    constructor Create(x, y: Real; obj, id: Integer);
    procedure Assign(inst: CInstance);
    destructor Destroy; override;
    procedure SaveToStream(s: CStream);
    procedure LoadFromStream(s: CStream);

    procedure SetPosition(x, y: Real);
    procedure AddTo_Speed(dir, sp: Real);
    procedure Adapt_Speed;
    procedure Assign_Path(ind: Integer; sp, scale, orient: Real; rel: Boolean; endact: Integer);
    function Adapt_Path: Boolean;

    function Collision_Point(x, y: Real; prec: Boolean): Boolean;
    function Collision_Rectangle(x1, y1, x2, y2: Real; prec: Boolean): Boolean;
    function Collision_Ellipse(x1, y1, x2, y2: Real; prec: Boolean): Boolean;
    function Collision_Line(x1, y1, x2, y2: Real; prec: Boolean): Boolean;
    function Collision_Instance(inst: CInstance; prec: Boolean): Boolean;

    property sprite_index: Integer read i_spriteindex write Set_SpriteIndex;
    property mask_index: Integer read i_maskindex write Set_MaskIndex;
    property object_index: Integer read i_objectindex write Set_ObjectIndex;
    property image_xscale: Real read i_imagescalex write Set_ImageScaleX;
    property image_yscale: Real read i_imagescaley write Set_ImageScaleY;
    property image_angle: Real read i_imageangle write Set_ImageAngle;
    property image_number: Integer read Get_ImageNumber;
    property direction: Real read i_direction write Set_Direction;
    property speed: Real read i_speed write Set_Speed;
    property hspeed: Real read i_hspeed write Set_HSpeed;
    property vspeed: Real read i_vspeed write Set_VSpeed;
    property timer[ind: Integer]: Integer read Get_Timer write Set_Timer;
    property path_position: Real read i_pathposition write Set_PathPosition;
    property path_positionprevious: Real read i_pathpositionprevious write Set_PathPositionPrevious;
    property path_speed: Real read i_pathspeed write Set_PathSpeed;
  end;

implementation

uses
  Math, Object_Class, Object_Main, Sprite_Class, Sprite_Main, Path_Class, Path_Main;

procedure CInstance.Compute_BoundingBox;
var
  spr: CSprite;
  t: Integer;
  xmin, xmax, ymin, ymax: Real;
  cc, ss: Real;
begin
  if i_maskindex < 0 then
    spr := Sprite_Data(i_spriteindex)
  else
    spr := Sprite_Data(i_maskindex);

  if spr = nil then
  begin
    i_bbox := Rect(-100000, -100000, -100000, -100000);
    Exit;
  end;

  if i_imageangle = 0.0 then
  begin
    i_bbox := spr.i_bbox;
    i_bbox.Left := Round((i_bbox.Left - spr.i_xorig) * i_imagescalex + i_x);
    i_bbox.Right := Round((i_bbox.Right - spr.i_xorig + 1) * i_imagescalex + i_x - 1.0);
    if i_bbox.Left > i_bbox.Right then
    begin
      t := i_bbox.Left;
      i_bbox.Left := i_bbox.Right;
      i_bbox.Right := t;
    end;
    i_bbox.Top := Round((i_bbox.Top - spr.i_yorig) * i_imagescaley + i_y);
    i_bbox.Bottom := Round((i_bbox.Bottom - spr.i_yorig + 1) * i_imagescaley + i_y - 1.0);
    if i_bbox.Top > i_bbox.Bottom then
    begin
      t := i_bbox.Top;
      i_bbox.Top := i_bbox.Bottom;
      i_bbox.Bottom := t;
    end;
  end
  else
  begin
    i_bbox := spr.i_bbox;
    xmin := (Min(i_bbox.Left, i_bbox.Right) - spr.i_xorig) * i_imagescalex;
    xmax := (Max(i_bbox.Left, i_bbox.Right) - spr.i_xorig + 1) * i_imagescalex - 1.0;
    ymin := (Min(i_bbox.Top, i_bbox.Bottom) - spr.i_yorig) * i_imagescaley;
    ymax := (Max(i_bbox.Top, i_bbox.Bottom) - spr.i_yorig + 1) * i_imagescaley - 1.0;

    cc := Cos(i_imageangle * Pi / 180.0);
    ss := Sin(i_imageangle * Pi / 180.0);

    i_bbox.Left := Round(i_x + Min(xmin * cc, xmax * cc) + Min(ymin * ss, ymax * ss));
    i_bbox.Right := Round(i_x + Max(xmin * cc, xmax * cc) + Max(ymin * ss, ymax * ss));
    i_bbox.Top := Round(i_y + Min(ymin * cc, ymax * cc) - Max(xmin * ss, xmax * ss));
    i_bbox.Bottom := Round(i_y + Max(ymin * cc, ymax * cc) - Min(xmin * ss, xmax * ss));
  end;
end;

procedure CInstance.Compute_Speed1;
var
  d: Real;
begin
  if i_hspeed = 0.0 then
  begin
    if i_vspeed > 0.0 then
      i_direction := 270.0
    else if i_vspeed < 0.0 then
      i_direction := 90.0
    else
      i_direction := 0.0;
  end
  else
  begin
    d := ArcTan2(i_vspeed, i_hspeed) * 180.0 / Pi;
    if d > 0.0 then
      i_direction := 360.0 - d
    else
      i_direction := -d;
  end;

  if Abs(i_direction - Round(i_direction)) < 0.0001 then
    i_direction := Round(i_direction);
  i_direction := i_direction - 360 * Floor(i_direction / 360.0);

  i_speed := Sqrt(i_hspeed * i_hspeed + i_vspeed * i_vspeed);
  if Abs(i_speed - Round(i_speed)) < 0.0001 then
    i_speed := Round(i_speed);
end;

procedure CInstance.Compute_Speed2;
begin
  i_hspeed := i_speed * Cos(i_direction * Pi / 180.0);
  i_vspeed := -i_speed * Sin(i_direction * Pi / 180.0);
  if Abs(i_hspeed - Round(i_hspeed)) < 0.0001 then
    i_hspeed := Round(i_hspeed);
  if Abs(i_vspeed - Round(i_vspeed)) < 0.0001 then
    i_vspeed := Round(i_vspeed);
end;

procedure CInstance.Set_SpriteIndex(val: Integer);
var
  n: Integer;
begin
  i_spriteindex := val;
  if Sprite_Exists(val) then
    n := Sprite_Data(val).i_numb
  else
    n := 0;
  if Floor(i_imageindex) >= n then
    i_imageindex := 0.0;
  Compute_BoundingBox;
end;

procedure CInstance.Set_MaskIndex(val: Integer);
begin
  i_maskindex := val;
  Compute_BoundingBox;
end;

procedure CInstance.Set_ObjectIndex(val: Integer);
var
  obj: CObject;
begin
  i_objectindex := val;
  obj := Object_Data(val);
  i_obj := obj;
  if obj <> nil then
  begin
    Set_SpriteIndex(obj.sprite_index);
    i_maskindex := obj.mask;
    i_depth := obj.depth;
    i_solid := obj.solid;
    i_visible := obj.visible;
    i_persistent := obj.persistent;
    Compute_BoundingBox;
  end;
end;

procedure CInstance.Set_ImageScaleX(val: Real);
begin
  if i_imagescalex <> val then
  begin
    i_imagescalex := val;
    Compute_BoundingBox;
  end;
end;

procedure CInstance.Set_ImageScaleY(val: Real);
begin
  if i_imagescaley <> val then
  begin
    i_imagescaley := val;
    Compute_BoundingBox;
  end;
end;

procedure CInstance.Set_ImageAngle(val: Real);
begin
  if i_imageangle <> val then
  begin
    i_imageangle := val;
    Compute_BoundingBox;
  end;
end;

procedure CInstance.Set_Direction(val: Real);
begin
  if i_direction <> val then
  begin
    i_direction := val;
    i_direction := i_direction - 360 * Floor(i_direction / 360.0);
    Compute_Speed2;
  end;
end;

procedure CInstance.Set_Speed(val: Real);
begin
  if i_speed <> val then
  begin
    i_speed := val;
    Compute_Speed2;
  end;
end;

procedure CInstance.Set_HSpeed(val: Real);
begin
  if i_hspeed <> val then
  begin
    i_hspeed := val;
    Compute_Speed1;
  end;
end;

procedure CInstance.Set_VSpeed(val: Real);
begin
  if i_vspeed <> val then
  begin
    i_vspeed := val;
    Compute_Speed1;
  end;
end;

function CInstance.Get_Timer(ind: Integer): Integer;
begin
  Result := -1;
  if (ind >= 0) and (ind < 12) then
    Result := i_timer[ind];
end;

procedure CInstance.Set_Timer(ind, val: Integer);
begin
  if (ind >= 0) and (ind < 12) then
    i_timer[ind] := val;
end;

function CInstance.Get_ImageNumber: Integer;
begin
  if Sprite_Exists(i_spriteindex) then
    Result := Sprite_Data(i_spriteindex).i_numb
  else
    Result := 0;
end;

procedure CInstance.Set_PathPosition(val: Real);
begin
  if val < 0.0 then
    val := 0.0;
  if val > 1.0 then
    val := 1.0;
  i_pathposition := val;
end;

procedure CInstance.Set_PathPositionPrevious(val: Real);
begin
  if val < 0.0 then
    val := 0.0;
  if val > 1.0 then
    val := 1.0;
  i_pathpositionprevious := val;
end;

procedure CInstance.Set_PathSpeed(val: Real);
begin
  i_pathspeed := val;
end;

constructor CInstance.Create(x, y: Real; obj, id: Integer);
var
  i: Integer;
begin
  inherited Create;
  Set_ObjectIndex(obj);
  i_x := x;
  i_y := y;
  i_id := id;
  i_imageindex := 0.0;
  i_imagespeed := 1.0;
  i_imagescalex := 1.0;
  i_imagescaley := 1.0;
  i_imageangle := 0.0;
  i_imagealpha := 1.0;
  i_imageblend := $FFFFFF;
  i_xstart := x;
  i_ystart := y;
  i_xprevious := x;
  i_yprevious := y;
  i_direction := 0.0;
  i_speed := 0.0;
  i_hspeed := 0.0;
  i_vspeed := 0.0;
  i_friction := 0.0;
  i_gravitydir := 270.0;
  i_gravity := 0.0;
  for i := 0 to 11 do
    i_timer[i] := -1;
  i_vars := CVariableList.Create;
  Compute_BoundingBox;
  i_marked := False;
  i_deactivated := False;
  i_pathindex := -1;
  i_pathposition := 0.0;
  i_pathpositionprevious := 0.0;
  i_pathspeed := 0.0;
  i_pathscale := 1.0;
  i_pathorientation := 0.0;
  i_pathend := 0;
  i_timelineindex := -1;
  i_timelineposition := 0.0;
  i_timelinespeed := 1.0;
  i_timeline_running := False;
  i_timeline_loop := False;
  i_initcode := '';
end;

procedure CInstance.Assign(inst: CInstance);
var
  i: Integer;
begin
  i_id := inst.i_id;
  i_spriteindex := inst.i_spriteindex;
  i_imageindex := inst.i_imageindex;
  i_imagespeed := inst.i_imagespeed;
  i_imagescalex := inst.i_imagescalex;
  i_imagescaley := inst.i_imagescaley;
  i_imageangle := inst.i_imageangle;
  i_imagealpha := inst.i_imagealpha;
  i_imageblend := inst.i_imageblend;
  i_maskindex := inst.i_maskindex;
  i_depth := inst.i_depth;
  i_x := inst.i_x;
  i_y := inst.i_y;
  i_xstart := inst.i_xstart;
  i_ystart := inst.i_ystart;
  i_xprevious := inst.i_xprevious;
  i_yprevious := inst.i_yprevious;
  i_direction := inst.i_direction;
  i_speed := inst.i_speed;
  i_friction := inst.i_friction;
  i_gravitydir := inst.i_gravitydir;
  i_gravity := inst.i_gravity;
  i_hspeed := inst.i_hspeed;
  i_vspeed := inst.i_vspeed;
  i_bbox := inst.i_bbox;
  i_visible := inst.i_visible;
  i_solid := inst.i_solid;
  i_persistent := inst.i_persistent;
  i_objectindex := inst.i_objectindex;
  i_obj := inst.i_obj;
  for i := 0 to 11 do
    i_timer[i] := inst.i_timer[i];
  i_vars.Assign(inst.i_vars);
  i_marked := inst.i_marked;
  i_deactivated := inst.i_deactivated;
  i_pathindex := inst.i_pathindex;
  i_pathposition := inst.i_pathposition;
  i_pathpositionprevious := inst.i_pathpositionprevious;
  i_pathspeed := inst.i_pathspeed;
  i_pathscale := inst.i_pathscale;
  i_pathorientation := inst.i_pathorientation;
  i_pathend := inst.i_pathend;
  i_timelineindex := inst.i_timelineindex;
  i_timelineposition := inst.i_timelineposition;
  i_timelinespeed := inst.i_timelinespeed;
  i_timeline_running := inst.i_timeline_running;
  i_timeline_loop := inst.i_timeline_loop;
  i_initcode := inst.i_initcode;
end;

destructor CInstance.Destroy;
begin
  i_vars.Free;
  inherited Destroy;
end;

procedure CInstance.SaveToStream(s: CStream);
var
  i: Integer;
begin
  s.WriteInteger(i_id);
  s.WriteInteger(i_spriteindex);
  s.WriteReal(i_imageindex);
  s.WriteReal(i_imagespeed);
  s.WriteReal(i_imagescalex);
  s.WriteReal(i_imagescaley);
  s.WriteReal(i_imageangle);
  s.WriteReal(i_imagealpha);
  s.WriteInteger(Integer(i_imageblend));
  s.WriteInteger(i_maskindex);
  s.WriteReal(i_depth);
  s.WriteReal(i_x);
  s.WriteReal(i_y);
  s.WriteReal(i_xstart);
  s.WriteReal(i_ystart);
  s.WriteReal(i_xprevious);
  s.WriteReal(i_yprevious);
  s.WriteReal(i_direction);
  s.WriteReal(i_speed);
  s.WriteReal(i_friction);
  s.WriteReal(i_gravitydir);
  s.WriteReal(i_gravity);
  s.WriteReal(i_hspeed);
  s.WriteReal(i_vspeed);
  s.WriteInteger(i_bbox.Left);
  s.WriteInteger(i_bbox.Right);
  s.WriteInteger(i_bbox.Top);
  s.WriteInteger(i_bbox.Bottom);
  s.WriteBoolean(i_visible);
  s.WriteBoolean(i_solid);
  s.WriteBoolean(i_persistent);
  s.WriteInteger(i_objectindex);
  for i := 0 to 11 do
    s.WriteInteger(i_timer[i]);
  s.WriteBoolean(i_marked);
  s.WriteBoolean(i_deactivated);
  s.WriteInteger(i_pathindex);
  s.WriteReal(i_pathposition);
  s.WriteReal(i_pathpositionprevious);
  s.WriteReal(i_pathspeed);
  s.WriteReal(i_pathscale);
  s.WriteReal(i_pathorientation);
  s.WriteInteger(i_pathend);
  s.WriteReal(i_pathxstart);
  s.WriteReal(i_pathystart);
  s.WriteInteger(i_timelineindex);
  s.WriteReal(i_timelineposition);
  s.WriteReal(i_timelinespeed);
  s.WriteBoolean(i_timeline_running);
  s.WriteBoolean(i_timeline_loop);
  s.WriteString(i_initcode);
  i_vars.SaveToStream(s);
end;

procedure CInstance.LoadFromStream(s: CStream);
var
  i: Integer;
begin
  i_id := s.ReadInteger;
  i_spriteindex := s.ReadInteger;
  i_imageindex := s.ReadReal;
  i_imagespeed := s.ReadReal;
  i_imagescalex := s.ReadReal;
  i_imagescaley := s.ReadReal;
  i_imageangle := s.ReadReal;
  i_imagealpha := s.ReadReal;
  i_imageblend := LongWord(s.ReadInteger);
  i_maskindex := s.ReadInteger;
  i_depth := s.ReadReal;
  i_x := s.ReadReal;
  i_y := s.ReadReal;
  i_xstart := s.ReadReal;
  i_ystart := s.ReadReal;
  i_xprevious := s.ReadReal;
  i_yprevious := s.ReadReal;
  i_direction := s.ReadReal;
  i_speed := s.ReadReal;
  i_friction := s.ReadReal;
  i_gravitydir := s.ReadReal;
  i_gravity := s.ReadReal;
  i_hspeed := s.ReadReal;
  i_vspeed := s.ReadReal;
  i_bbox.Left := s.ReadInteger;
  i_bbox.Right := s.ReadInteger;
  i_bbox.Top := s.ReadInteger;
  i_bbox.Bottom := s.ReadInteger;
  i_visible := s.ReadBoolean;
  i_solid := s.ReadBoolean;
  i_persistent := s.ReadBoolean;
  i_objectindex := s.ReadInteger;
  i_obj := Object_Data(i_objectindex);
  for i := 0 to 11 do
    i_timer[i] := s.ReadInteger;
  i_marked := s.ReadBoolean;
  i_deactivated := s.ReadBoolean;
  i_pathindex := s.ReadInteger;
  i_pathposition := s.ReadReal;
  i_pathpositionprevious := s.ReadReal;
  i_pathspeed := s.ReadReal;
  i_pathscale := s.ReadReal;
  i_pathorientation := s.ReadReal;
  i_pathend := s.ReadInteger;
  i_pathxstart := s.ReadReal;
  i_pathystart := s.ReadReal;
  i_timelineindex := s.ReadInteger;
  i_timelineposition := s.ReadReal;
  i_timelinespeed := s.ReadReal;
  i_timeline_running := s.ReadBoolean;
  i_timeline_loop := s.ReadBoolean;
  i_initcode := s.ReadString;
  i_vars.LoadFromStream(s);
end;

procedure CInstance.SetPosition(x, y: Real);
begin
  if (i_x <> x) or (i_y <> y) then
  begin
    i_x := x;
    i_y := y;
    Compute_BoundingBox;
  end;
end;

procedure CInstance.AddTo_Speed(dir, sp: Real);
begin
  i_hspeed := i_hspeed + sp * Cos(dir * Pi / 180.0);
  i_vspeed := i_vspeed - sp * Sin(dir * Pi / 180.0);
  Compute_Speed1;
end;

procedure CInstance.Adapt_Speed;
var
  ns: Real;
begin
  if i_friction <> 0.0 then
  begin
    if i_speed > 0.0 then
      ns := i_speed - i_friction
    else
      ns := i_speed + i_friction;
    if ((i_speed > 0.0) and (ns < 0.0)) or ((i_speed < 0.0) and (ns > 0.0)) then
      Set_Speed(0.0)
    else if i_speed <> 0.0 then
      Set_Speed(ns);
  end;
  if i_gravity <> 0.0 then
    AddTo_Speed(i_gravitydir, i_gravity);
end;

procedure CInstance.Assign_Path(ind: Integer; sp, scale, orient: Real; rel: Boolean; endact: Integer);
var
  pp: CPath;
begin
  i_pathindex := ind;
  if i_pathindex < 0 then
    Exit;
  pp := Path_Data(i_pathindex);
  if (pp = nil) or (pp.i_length <= 0.0) then
  begin
    i_pathindex := -1;
    Exit;
  end;
  i_pathspeed := sp;
  if i_pathspeed >= 0.0 then
    i_pathposition := 0.0
  else
    i_pathposition := 1.0;
  i_pathpositionprevious := i_pathposition;
  i_pathscale := scale;
  if i_pathscale < 0.0 then
  begin
    i_pathindex := -1;
    Exit;
  end;
  i_pathorientation := orient;
  i_pathend := endact;
  if not rel then
  begin
    if i_pathspeed >= 0.0 then
      SetPosition(pp.XPosition(0.0), pp.YPosition(0.0))
    else
      SetPosition(pp.XPosition(1.0), pp.YPosition(1.0));
  end;
  i_pathxstart := i_x;
  i_pathystart := i_y;
end;

function CInstance.Adapt_Path: Boolean;
var
  pp: CPath;
  ang: Real;
  px, py, sp: Real;
  xx, yy, dx, dy: Real;
  nx, ny: Real;
begin
  Result := False;
  if i_pathindex < 0 then
    Exit;
  pp := Path_Data(i_pathindex);
  if (pp = nil) or (pp.i_length <= 0.0) or (i_pathspeed = 0.0) then
    Exit;

  ang := i_pathorientation * Pi / 180.0;
  pp.GetPosition(i_pathposition, px, py, sp);
  sp := sp / (100.0 * i_pathscale);
  i_pathposition := i_pathposition + (i_pathspeed * sp) / pp.i_length;

  if (i_pathposition >= 1.0) or (i_pathposition <= 0.0) then
  begin
    Result := True;
    case i_pathend of
      0: begin
           i_pathposition := 1.0;
           i_pathindex := -1;
         end;
      1: begin
           if i_pathposition < 0.0 then
             i_pathposition := i_pathposition + 1.0
           else
             i_pathposition := i_pathposition - 1.0;
         end;
      2: begin
           xx := pp.XPosition(1.0) - pp.XPosition(0.0);
           yy := pp.YPosition(1.0) - pp.YPosition(0.0);
           dx := (Cos(ang) * xx + Sin(ang) * yy) * i_pathscale;
           dy := (Cos(ang) * yy - Sin(ang) * xx) * i_pathscale;
           if i_pathposition < 0.0 then
           begin
             i_pathxstart := i_pathxstart - dx;
             i_pathystart := i_pathystart - dy;
             i_pathposition := i_pathposition + 1.0;
           end
           else
           begin
             i_pathxstart := i_pathxstart + dx;
             i_pathystart := i_pathystart + dy;
             i_pathposition := i_pathposition - 1.0;
           end;
         end;
      3: begin
           if i_pathposition < 0.0 then
           begin
             i_pathposition := -i_pathposition;
             i_pathspeed := Abs(i_pathspeed);
           end
           else
           begin
             i_pathposition := 2.0 - i_pathposition;
             i_pathspeed := -Abs(i_pathspeed);
           end;
         end;
    else
      i_pathposition := 1.0;
      i_pathindex := -1;
    end;
  end;

  pp.GetPosition(i_pathposition, px, py, sp);
  px := px - pp.XPosition(0.0);
  py := py - pp.YPosition(0.0);
  nx := (Cos(ang) * px + Sin(ang) * py) * i_pathscale + i_pathxstart;
  ny := (Cos(ang) * py - Sin(ang) * px) * i_pathscale + i_pathystart;

  Set_HSpeed(nx - i_x);
  Set_VSpeed(ny - i_y);
  Set_Speed(0.0);
  SetPosition(nx, ny);
end;

function CInstance.Collision_Point(x, y: Real; prec: Boolean): Boolean;
var
  spr: CSprite;
begin
  Result := False;
  if (x >= i_bbox.Right + 1) or (x < i_bbox.Left) then
    Exit;
  if (y >= i_bbox.Bottom + 1) or (y < i_bbox.Top) then
    Exit;
  if i_marked then
    Exit;

  if prec then
  begin
    if i_maskindex >= 0 then
      spr := Sprite_Data(i_maskindex)
    else
      spr := Sprite_Data(i_spriteindex);
    if (spr = nil) or (spr.i_numb = 0) then
      Exit;
    Result := spr.PreciseCollisionPoint(
      Floor(i_imageindex), i_bbox, Round(i_x), Round(i_y),
      i_imagescalex, i_imagescaley, i_imageangle,
      Round(x), Round(y));
  end
  else
    Result := True;
end;

function CInstance.Collision_Rectangle(x1, y1, x2, y2: Real; prec: Boolean): Boolean;
var
  spr: CSprite;
  r: TRect;
begin
  Result := False;
  if Min(x1, x2) >= i_bbox.Right + 1 then Exit;
  if Max(x1, x2) < i_bbox.Left then Exit;
  if Min(y1, y2) >= i_bbox.Bottom + 1 then Exit;
  if Max(y1, y2) < i_bbox.Top then Exit;
  if i_marked then Exit;

  if prec then
  begin
    if i_maskindex >= 0 then
      spr := Sprite_Data(i_maskindex)
    else
      spr := Sprite_Data(i_spriteindex);
    if (spr = nil) or (spr.i_numb = 0) then
      Exit;
    r := Rect(Round(Min(x1, x2)), Round(Min(y1, y2)), Round(Max(x1, x2)), Round(Max(y1, y2)));
    Result := spr.PreciseCollisionRectangle(
      Floor(i_imageindex), i_bbox, Round(i_x), Round(i_y),
      i_imagescalex, i_imagescaley, i_imageangle, r);
  end
  else
    Result := True;
end;

function CInstance.Collision_Ellipse(x1, y1, x2, y2: Real; prec: Boolean): Boolean;

  function InEll(rr: TRect; xx, yy: Integer): Boolean;
  var
    dx, dy: Real;
  begin
    dx := (xx - (rr.Left + rr.Right) / 2.0) / ((rr.Right - rr.Left) / 2.0);
    dy := (yy - (rr.Top + rr.Bottom) / 2.0) / ((rr.Bottom - rr.Top) / 2.0);
    Result := (dx * dx + dy * dy) <= 1.0;
  end;

var
  spr: CSprite;
  r: TRect;
begin
  Result := False;
  if Min(x1, x2) >= i_bbox.Right + 1 then Exit;
  if Max(x1, x2) < i_bbox.Left then Exit;
  if Min(y1, y2) >= i_bbox.Bottom + 1 then Exit;
  if Max(y1, y2) < i_bbox.Top then Exit;
  if i_marked then Exit;

  if (Round(x1) = Round(x2)) or (Round(y1) = Round(y2)) then
  begin
    Result := Collision_Rectangle(x1, y1, x2, y2, prec);
    Exit;
  end;

  r := Rect(Round(Min(x1, x2)), Round(Min(y1, y2)), Round(Max(x1, x2)), Round(Max(y1, y2)));
  if ((i_bbox.Left <= (x1 + x2) / 2.0) and (i_bbox.Right >= (x1 + x2) / 2.0)) or
     ((i_bbox.Top <= (y1 + y2) / 2.0) and (i_bbox.Bottom >= (y1 + y2) / 2.0)) or
     InEll(r, i_bbox.Left, i_bbox.Top) or
     InEll(r, i_bbox.Left, i_bbox.Bottom) or
     InEll(r, i_bbox.Right, i_bbox.Top) or
     InEll(r, i_bbox.Right, i_bbox.Bottom) then
  begin
    if prec then
    begin
      if i_maskindex >= 0 then
        spr := Sprite_Data(i_maskindex)
      else
        spr := Sprite_Data(i_spriteindex);
      if (spr = nil) or (spr.i_numb = 0) then
        Exit;
      r := Rect(Round(Min(x1, x2)), Round(Min(y1, y2)), Round(Max(x1, x2)), Round(Max(y1, y2)));
      Result := spr.PreciseCollisionEllipse(
        Floor(i_imageindex), i_bbox, Round(i_x), Round(i_y),
        i_imagescalex, i_imagescaley, i_imageangle, r);
    end
    else
      Result := True;
  end;
end;

function CInstance.Collision_Line(x1, y1, x2, y2: Real; prec: Boolean): Boolean;
var
  spr: CSprite;
  t: Real;
begin
  Result := False;
  if Min(x1, x2) >= i_bbox.Right + 1 then Exit;
  if Max(x1, x2) < i_bbox.Left then Exit;
  if Min(y1, y2) >= i_bbox.Bottom + 1 then Exit;
  if Max(y1, y2) < i_bbox.Top then Exit;
  if i_marked then Exit;

  if x2 < x1 then
  begin
    t := x2; x2 := x1; x1 := t;
    t := y2; y2 := y1; y1 := t;
  end;

  if x1 < i_bbox.Left then
  begin
    y1 := y1 + (i_bbox.Left - x1) * (y2 - y1) / (x2 - x1);
    x1 := i_bbox.Left;
  end;
  if x2 > i_bbox.Right + 1 then
  begin
    y2 := y2 + ((i_bbox.Right + 1) - x2) * (y2 - y1) / (x2 - x1);
    x2 := i_bbox.Right + 1;
  end;

  if ((y1 < i_bbox.Top) and (y2 < i_bbox.Top)) or
     ((y1 >= i_bbox.Bottom + 1) and (y2 >= i_bbox.Bottom + 1)) then
    Exit;

  if prec then
  begin
    if i_maskindex >= 0 then
      spr := Sprite_Data(i_maskindex)
    else
      spr := Sprite_Data(i_spriteindex);
    if (spr = nil) or (spr.i_numb = 0) then
      Exit;
    Result := spr.PreciseCollisionLine(
      Floor(i_imageindex), i_bbox, Round(i_x), Round(i_y),
      i_imagescalex, i_imagescaley, i_imageangle,
      Round(x1), Round(y1), Round(x2), Round(y2));
  end
  else
    Result := True;
end;

function CInstance.Collision_Instance(inst: CInstance; prec: Boolean): Boolean;
var
  spr1, spr2: CSprite;
begin
  Result := False;
  if (i_bbox.Right + 1 <= inst.i_bbox.Left) or
     (inst.i_bbox.Right + 1 <= i_bbox.Left) or
     (i_bbox.Bottom + 1 <= inst.i_bbox.Top) or
     (inst.i_bbox.Bottom + 1 <= i_bbox.Top) or
     (Self = inst) or
     i_marked or inst.i_marked then
    Exit;

  if prec then
  begin
    if i_maskindex >= 0 then
      spr1 := Sprite_Data(i_maskindex)
    else
      spr1 := Sprite_Data(i_spriteindex);
    if (spr1 = nil) or (spr1.i_numb = 0) then
      Exit;
    if inst.i_maskindex >= 0 then
      spr2 := Sprite_Data(inst.i_maskindex)
    else
      spr2 := Sprite_Data(inst.i_spriteindex);
    if (spr2 = nil) or (spr2.i_numb = 0) then
      Exit;
    Result := spr1.PreciseCollision(
      Floor(i_imageindex), i_bbox, Round(i_x), Round(i_y),
      i_imagescalex, i_imagescaley, i_imageangle,
      spr2, Floor(inst.i_imageindex), inst.i_bbox, Round(inst.i_x), Round(inst.i_y),
      inst.i_imagescalex, inst.i_imagescaley, inst.i_imageangle);
  end
  else
    Result := True;
end;

end.
