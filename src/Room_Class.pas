unit Room_Class;

{$mode delphi}

interface

uses
  SysUtils, Classes, Graphics, Instance_Class, Support_Stream;

type
  CBack = class
  public
    visible: Boolean;       // +4
    foreground: Boolean;    // +5
    index: Integer;         // +8
    x: Real;                // +12
    y: Real;                // +20
    htiled: Boolean;        // +28
    vtiled: Boolean;        // +29
    hspeed: Real;           // +32
    vspeed: Real;           // +40
    xscale: Real;           // +48
    yscale: Real;           // +56
    blend: LongWord;        // +64
    alpha: Real;            // +68
  end;

  CView = class
  public
    visible: Boolean;       // +4
    xview: Integer;         // +8
    yview: Integer;         // +12
    wview: Integer;         // +16
    hview: Integer;         // +20
    xport: Integer;         // +24
    yport: Integer;         // +28
    wport: Integer;         // +32
    hport: Integer;         // +36
    angle: Real;            // +40
    hborder: Integer;       // +48
    vborder: Integer;       // +52
    hspeed: Integer;        // +56
    vspeed: Integer;        // +60
    index: Integer;         // +64
  end;

  RTile = record
    x: Real;                // +0
    y: Real;                // +8
    index: Integer;         // +16
    xo: Integer;            // +20
    yo: Integer;            // +24
    w: Integer;             // +28
    h: Integer;             // +32
    depth: Real;            // +36
    id: Integer;            // +44
    xscale: Real;           // +48
    yscale: Real;           // +56
    blend: LongWord;        // +64
    alpha: Real;            // +68
    visible: Boolean;       // +76
  end;

  CRoom = class
  public
    r_caption: string;                          // +4
    r_speed: Integer;                           // +8
    r_width: Integer;                           // +12
    r_height: Integer;                          // +16
    r_persistent: Boolean;                      // +20
    r_color: TColor;                            // +24
    r_showcolor: Boolean;                       // +28
    r_background: array[0..7] of CBack;         // +32
    r_enableviews: Boolean;                     // +64
    r_clearviewbackground: Boolean;             // +65
    r_view: array[0..7] of CView;               // +68
    r_code: string;                             // +100
    r_inumb: Integer;                           // +104
    r_inst: array of CInstance;                 // +108
    r_inumbdeact: Integer;                      // +112
    r_instdeact: array of CInstance;            // +116
    r_olist: array of array of CInstance;       // +120
    r_onumb: array of Integer;                  // +124
    r_olist_rec: array of array of CInstance;   // +128
    r_onumb_rec: array of Integer;              // +132
    r_tnumb: Integer;                           // +136
    r_tile: array of RTile;                     // +140
    r_lasttile: Integer;                        // +144

    function GetBackground(ind: Integer): CBack;
    function GetView(ind: Integer): CView;
    function GetInstance(ind: Integer): CInstance;
    function GetInstanceDeact(ind: Integer): CInstance;
    function GetTile(ind: Integer): RTile;
    procedure SetTile(ind: Integer; t: RTile);

    procedure Create_Lists;
    procedure Free_Lists;
    procedure AddTo_List(inst: CInstance);
    procedure Create_Lists_Recursive;
    procedure Free_Lists_Recursive;
    procedure AddTo_List_Recursive(inst: CInstance);

    constructor Create;
    procedure Clear;
    procedure Assign(rm: CRoom);
    function LoadFromStream(s: CStream): Boolean;
    function LoadGameFromStream(s: CStream): Boolean;
    procedure SaveGameToStream(s: CStream);

    function AddInstance(x, y: Real; obj: Integer): CInstance;
    procedure ClearInstances;
    function Obj_Number(obj: Integer): Integer;
    function Obj_Instance(obj, ind: Integer): CInstance;
    function Obj_Number_Recursive(obj: Integer): Integer;
    function Obj_Instance_Recursive(obj, ind: Integer): CInstance;
    procedure SortInstances;
    procedure RemoveMarked;
    procedure UpdateActive;
    procedure ScrollBackground;

    function AddTile(t: RTile): Integer;
    procedure ClearTiles;
    procedure DeleteTilesAt(x, y: Integer; fg: Boolean);
    function FindTile(id: Integer): Integer;
    function FindTileAt(x, y: Integer; fg: Boolean): Integer;
    procedure DeleteTile(ind: Integer);
    procedure SortTiles;
    procedure HideTilesDepth(depth: Real);
    procedure ShowTilesDepth(depth: Real);
    procedure DeleteTilesDepth(depth: Real);
    procedure ShiftTilesDepth(depth, dx, dy: Real);
    function FindTileAtDepth(depth, x, y: Real): Integer;
    procedure DeleteTilesAtDepth(depth, x, y: Real);
    procedure ChangeTilesDepth(olddepth, newdepth: Real);

    destructor Destroy; override;

    property Backgrounds[ind: Integer]: CBack read GetBackground;
    property Views[ind: Integer]: CView read GetView;
    property Instances[ind: Integer]: CInstance read GetInstance;
    property InstancesDeact[ind: Integer]: CInstance read GetInstanceDeact;
    property Tiles[ind: Integer]: RTile read GetTile write SetTile;
  end;

var
  Room_MaxId: Integer;
  Room_MaxTileId: Integer;

implementation

uses
  Background_Class, Background_Main, Object_Main, Object_Class, Code_Main;

function CRoom.GetBackground(ind: Integer): CBack;
begin
  Result := nil;
  if (ind >= 0) and (ind <= 7) then
    Result := r_background[ind];
end;

function CRoom.GetView(ind: Integer): CView;
begin
  Result := nil;
  if (ind >= 0) and (ind <= 7) then
    Result := r_view[ind];
end;

function CRoom.GetInstance(ind: Integer): CInstance;
begin
  Result := nil;
  if (ind >= 0) and (ind < r_inumb) then
    Result := r_inst[ind];
end;

function CRoom.GetInstanceDeact(ind: Integer): CInstance;
begin
  Result := nil;
  if (ind >= 0) and (ind < r_inumbdeact) then
    Result := r_instdeact[ind];
end;

function CRoom.GetTile(ind: Integer): RTile;
begin
  Result := Default(RTile);
  if (ind >= 0) and (ind < r_tnumb) then
    Result := r_tile[ind];
end;

procedure CRoom.SetTile(ind: Integer; t: RTile);
begin
  if (ind >= 0) and (ind < r_tnumb) then
    r_tile[ind] := t;
end;

procedure CRoom.Create_Lists;
var
  i: Integer;
begin
  SetLength(r_olist, Object_Number);
  SetLength(r_onumb, Object_Number);
  for i := 0 to Object_Number - 1 do
    r_onumb[i] := 0;
  for i := 0 to r_inumb - 1 do
    AddTo_List(r_inst[i]);
end;

procedure CRoom.Free_Lists;
var
  i: Integer;
begin
  SetLength(r_olist, Object_Number);
  SetLength(r_onumb, Object_Number);
  for i := 0 to Object_Number - 1 do
    r_onumb[i] := 0;
  for i := 0 to Object_Number - 1 do
    SetLength(r_olist[i], 0);
end;

procedure CRoom.AddTo_List(inst: CInstance);
var
  ind: Integer;
begin
  SetLength(r_olist, Object_Number);
  SetLength(r_onumb, Object_Number);
  ind := inst.i_objectindex;
  Inc(r_onumb[ind]);
  if Length(r_olist[ind]) < r_onumb[ind] then
    SetLength(r_olist[ind], r_onumb[ind] + 5);
  r_olist[ind][r_onumb[ind] - 1] := inst;
end;

procedure CRoom.Create_Lists_Recursive;
var
  i: Integer;
begin
  SetLength(r_olist_rec, Object_Number);
  SetLength(r_onumb_rec, Object_Number);
  for i := 0 to Object_Number - 1 do
    r_onumb_rec[i] := 0;
  for i := 0 to r_inumb - 1 do
    AddTo_List_Recursive(r_inst[i]);
end;

procedure CRoom.Free_Lists_Recursive;
var
  i: Integer;
begin
  SetLength(r_olist_rec, Object_Number);
  SetLength(r_onumb_rec, Object_Number);
  for i := 0 to Object_Number - 1 do
    r_onumb_rec[i] := 0;
  for i := 0 to Object_Number - 1 do
    SetLength(r_olist_rec[i], 0);
end;

procedure CRoom.AddTo_List_Recursive(inst: CInstance);
var
  ind: Integer;
begin
  SetLength(r_olist_rec, Object_Number);
  SetLength(r_onumb_rec, Object_Number);
  ind := inst.i_objectindex;
  while (ind >= 0) and (ind < Object_Number) and Object_Exists(ind) do
  begin
    Inc(r_onumb_rec[ind]);
    if Length(r_olist_rec[ind]) < r_onumb_rec[ind] then
      SetLength(r_olist_rec[ind], r_onumb_rec[ind] + 5);
    r_olist_rec[ind][r_onumb_rec[ind] - 1] := inst;
    ind := Object_Data(ind).parent;
  end;
end;

constructor CRoom.Create;
var
  i: Integer;
begin
  inherited Create;
  for i := 0 to 7 do
    r_background[i] := CBack.Create;
  for i := 0 to 7 do
    r_view[i] := CView.Create;
  SetLength(r_inst, 0);
  r_inumb := 0;
  SetLength(r_instdeact, 0);
  r_inumbdeact := 0;
  SetLength(r_tile, 0);
  r_tnumb := 0;
  Create_Lists;
  Create_Lists_Recursive;
  Clear;
end;

procedure CRoom.Clear;
var
  i: Integer;
  b: CBack;
  v: CView;
begin
  r_caption := '';
  r_width := 640;
  r_height := 480;
  r_speed := 30;
  r_persistent := False;
  r_color := $C0C0C0;
  r_showcolor := True;
  r_code := '';

  for i := 0 to 7 do
  begin
    b := r_background[i];
    b.visible := False;
    b.foreground := False;
    b.index := -1;
    b.x := 0.0;
    b.y := 0.0;
    b.htiled := True;
    b.vtiled := True;
    b.xscale := 1.0;
    b.yscale := 1.0;
    b.hspeed := 0.0;
    b.vspeed := 0.0;
    b.blend := $FFFFFF;
    b.alpha := 1.0;
  end;

  r_enableviews := False;
  r_clearviewbackground := True;
  for i := 0 to 7 do
  begin
    v := r_view[i];
    v.visible := False;
    v.xview := 0;
    v.yview := 0;
    v.wview := 640;
    v.hview := 480;
    v.xport := 0;
    v.yport := 0;
    v.wport := 640;
    v.hport := 480;
    v.angle := 0.0;
    v.hborder := 32;
    v.vborder := 32;
    v.hspeed := -1;
    v.vspeed := -1;
    v.index := -1;
  end;

  for i := 0 to r_inumb - 1 do
    r_inst[i].Free;
  SetLength(r_inst, 0);
  r_inumb := 0;

  for i := 0 to r_inumbdeact - 1 do
    r_instdeact[i].Free;
  SetLength(r_instdeact, 0);
  r_inumbdeact := 0;

  r_tnumb := 0;
  r_lasttile := -1;
  Free_Lists;
  Free_Lists_Recursive;
end;

procedure CRoom.Assign(rm: CRoom);
var
  i: Integer;
  b, sb: CBack;
  v, sv: CView;
begin
  Clear;
  if rm = nil then
    Exit;

  r_caption := rm.r_caption;
  r_width := rm.r_width;
  r_height := rm.r_height;
  r_speed := rm.r_speed;
  r_persistent := rm.r_persistent;
  r_color := rm.r_color;
  r_showcolor := rm.r_showcolor;
  r_code := rm.r_code;

  for i := 0 to 7 do
  begin
    b := r_background[i];
    sb := rm.r_background[i];
    b.visible := sb.visible;
    b.foreground := sb.foreground;
    b.index := sb.index;
    b.x := sb.x;
    b.y := sb.y;
    b.htiled := sb.htiled;
    b.vtiled := sb.vtiled;
    b.xscale := sb.xscale;
    b.yscale := sb.yscale;
    b.hspeed := sb.hspeed;
    b.vspeed := sb.vspeed;
    b.blend := sb.blend;
    b.alpha := sb.alpha;
  end;

  r_enableviews := rm.r_enableviews;
  r_clearviewbackground := rm.r_clearviewbackground;
  for i := 0 to 7 do
  begin
    v := r_view[i];
    sv := rm.r_view[i];
    v.visible := sv.visible;
    v.xview := sv.xview;
    v.yview := sv.yview;
    v.wview := sv.wview;
    v.hview := sv.hview;
    v.xport := sv.xport;
    v.yport := sv.yport;
    v.wport := sv.wport;
    v.hport := sv.hport;
    v.angle := sv.angle;
    v.hborder := sv.hborder;
    v.vborder := sv.vborder;
    v.hspeed := sv.hspeed;
    v.vspeed := sv.vspeed;
    v.index := sv.index;
  end;

  r_inumb := rm.r_inumb;
  SetLength(r_inst, r_inumb);
  for i := 0 to r_inumb - 1 do
  begin
    r_inst[i] := CInstance.Create(0.0, 0.0, 0, 0);
    r_inst[i].Assign(rm.r_inst[i]);
  end;

  r_inumbdeact := rm.r_inumbdeact;
  SetLength(r_instdeact, r_inumbdeact);
  for i := 0 to r_inumbdeact - 1 do
  begin
    r_instdeact[i] := CInstance.Create(0.0, 0.0, 0, 0);
    r_instdeact[i].Assign(rm.r_instdeact[i]);
  end;

  r_tnumb := rm.r_tnumb;
  SetLength(r_tile, r_tnumb);
  for i := 0 to r_tnumb - 1 do
    r_tile[i] := rm.r_tile[i];

  Create_Lists;
  Create_Lists_Recursive;
end;

function CRoom.LoadFromStream(s: CStream): Boolean;
var
  ver, flags, i, n: Integer;
  b: CBack;
  bg: CBackground;
  v: CView;
  ix, iy, iobj, iid: Integer;
  col: LongWord;
begin
  Result := False;
  Clear;
  ver := s.ReadInteger;
  if (ver <> 541) and (ver <> 810) and (ver <> 811) then
    Exit;

  r_caption := s.ReadString;
  r_width := s.ReadInteger;
  r_height := s.ReadInteger;
  r_speed := s.ReadInteger;
  r_persistent := s.ReadBoolean;
  r_color := TColor(s.ReadInteger);
  flags := s.ReadInteger;
  r_showcolor := (flags and 1) <> 0;
  r_clearviewbackground := (flags and 2) = 0;
  r_code := s.ReadString;

  n := s.ReadInteger;
  for i := 0 to n - 1 do
  begin
    b := r_background[i];
    b.visible := s.ReadBoolean;
    b.foreground := s.ReadBoolean;
    b.index := s.ReadInteger;
    b.x := s.ReadInteger;
    b.y := s.ReadInteger;
    b.htiled := s.ReadBoolean;
    b.vtiled := s.ReadBoolean;
    b.hspeed := s.ReadInteger;
    b.vspeed := s.ReadInteger;
    b.blend := $FFFFFF;
    b.alpha := 1.0;
    if s.ReadBoolean then
    begin
      bg := Background_Data(b.index);
      if (bg <> nil) and (bg.i_w > 0) then
        b.xscale := r_width / bg.i_w;
      if (bg <> nil) and (bg.i_h > 0) then
        b.yscale := r_height / bg.i_h;
    end;
  end;

  r_enableviews := s.ReadBoolean;
  n := s.ReadInteger;
  for i := 0 to n - 1 do
  begin
    v := r_view[i];
    v.visible := s.ReadBoolean;
    v.xview := s.ReadInteger;
    v.yview := s.ReadInteger;
    v.wview := s.ReadInteger;
    v.hview := s.ReadInteger;
    v.xport := s.ReadInteger;
    v.yport := s.ReadInteger;
    v.wport := s.ReadInteger;
    v.hport := s.ReadInteger;
    v.angle := 0.0;
    v.hborder := s.ReadInteger;
    v.vborder := s.ReadInteger;
    v.hspeed := s.ReadInteger;
    v.vspeed := s.ReadInteger;
    v.index := s.ReadInteger;
  end;

  r_inumb := s.ReadInteger;
  SetLength(r_inst, r_inumb);
  for i := 0 to r_inumb - 1 do
  begin
    ix := s.ReadInteger;
    iy := s.ReadInteger;
    iobj := s.ReadInteger;
    iid := s.ReadInteger;
    r_inst[i] := CInstance.Create(ix, iy, iobj, iid);
    r_inst[i].i_initcode := s.ReadString;
    if ver >= 810 then
    begin
      r_inst[i].Set_ImageScaleX(s.ReadReal);
      r_inst[i].Set_ImageScaleY(s.ReadReal);
      col := LongWord(s.ReadInteger);
      r_inst[i].i_imageblend := col and $FFFFFF;
      r_inst[i].i_imagealpha := ((col shr 24) and $FF) / 255.0;
    end;
    if ver >= 811 then
      r_inst[i].Set_ImageAngle(s.ReadReal);
  end;

  r_tnumb := s.ReadInteger;
  SetLength(r_tile, r_tnumb);
  for i := 0 to r_tnumb - 1 do
  begin
    r_tile[i].x := s.ReadInteger;
    r_tile[i].y := s.ReadInteger;
    r_tile[i].index := s.ReadInteger;
    r_tile[i].xo := s.ReadInteger;
    r_tile[i].yo := s.ReadInteger;
    r_tile[i].w := s.ReadInteger;
    r_tile[i].h := s.ReadInteger;
    r_tile[i].depth := s.ReadInteger;
    r_tile[i].id := s.ReadInteger;
    if ver < 810 then
    begin
      r_tile[i].xscale := 1.0;
      r_tile[i].yscale := 1.0;
      r_tile[i].blend := $FFFFFF;
      r_tile[i].alpha := 1.0;
    end
    else
    begin
      r_tile[i].xscale := s.ReadReal;
      r_tile[i].yscale := s.ReadReal;
      col := LongWord(s.ReadInteger);
      r_tile[i].blend := col and $FFFFFF;
      r_tile[i].alpha := ((col shr 24) and $FF) / 255.0;
    end;
    r_tile[i].visible := True;
  end;

  Create_Lists;
  Create_Lists_Recursive;
  Result := True;
end;

function CRoom.LoadGameFromStream(s: CStream): Boolean;
var
  i, n, flags: Integer;
  b: CBack;
  v: CView;
begin
  Result := False;
  Clear;
  if s.ReadInteger <> 540 then
    Exit;

  r_caption := s.ReadString;
  r_width := s.ReadInteger;
  r_height := s.ReadInteger;
  r_speed := s.ReadInteger;
  r_persistent := s.ReadBoolean;
  r_color := TColor(s.ReadInteger);
  flags := s.ReadInteger;
  r_showcolor := (flags and 1) <> 0;
  r_clearviewbackground := (flags and 2) = 0;
  r_code := s.ReadString;

  n := s.ReadInteger;
  for i := 0 to n - 1 do
  begin
    b := r_background[i];
    b.visible := s.ReadBoolean;
    b.foreground := s.ReadBoolean;
    b.index := s.ReadInteger;
    b.x := s.ReadReal;
    b.y := s.ReadReal;
    b.htiled := s.ReadBoolean;
    b.vtiled := s.ReadBoolean;
    b.xscale := s.ReadReal;
    b.yscale := s.ReadReal;
    b.hspeed := s.ReadReal;
    b.vspeed := s.ReadReal;
    b.blend := LongWord(s.ReadInteger);
    b.alpha := s.ReadReal;
  end;

  r_enableviews := s.ReadBoolean;
  n := s.ReadInteger;
  for i := 0 to n - 1 do
  begin
    v := r_view[i];
    v.visible := s.ReadBoolean;
    v.xview := s.ReadInteger;
    v.yview := s.ReadInteger;
    v.wview := s.ReadInteger;
    v.hview := s.ReadInteger;
    v.xport := s.ReadInteger;
    v.yport := s.ReadInteger;
    v.wport := s.ReadInteger;
    v.hport := s.ReadInteger;
    v.angle := s.ReadReal;
    v.hborder := s.ReadInteger;
    v.vborder := s.ReadInteger;
    v.hspeed := s.ReadInteger;
    v.vspeed := s.ReadInteger;
    v.index := s.ReadInteger;
  end;

  r_inumb := s.ReadInteger;
  SetLength(r_inst, r_inumb);
  for i := 0 to r_inumb - 1 do
  begin
    r_inst[i] := CInstance.Create(0.0, 0.0, 0, 0);
    r_inst[i].LoadFromStream(s);
  end;

  r_inumbdeact := s.ReadInteger;
  SetLength(r_instdeact, r_inumbdeact);
  for i := 0 to r_inumbdeact - 1 do
  begin
    r_instdeact[i] := CInstance.Create(0.0, 0.0, 0, 0);
    r_instdeact[i].LoadFromStream(s);
  end;

  r_tnumb := s.ReadInteger;
  SetLength(r_tile, r_tnumb);
  for i := 0 to r_tnumb - 1 do
  begin
    r_tile[i].x := s.ReadReal;
    r_tile[i].y := s.ReadReal;
    r_tile[i].index := s.ReadInteger;
    r_tile[i].xo := s.ReadInteger;
    r_tile[i].yo := s.ReadInteger;
    r_tile[i].w := s.ReadInteger;
    r_tile[i].h := s.ReadInteger;
    r_tile[i].depth := s.ReadReal;
    r_tile[i].id := s.ReadInteger;
    r_tile[i].xscale := s.ReadReal;
    r_tile[i].yscale := s.ReadReal;
    r_tile[i].blend := LongWord(s.ReadInteger);
    r_tile[i].alpha := s.ReadReal;
    r_tile[i].visible := s.ReadBoolean;
  end;

  Create_Lists;
  Create_Lists_Recursive;
  Result := True;
end;

procedure CRoom.SaveGameToStream(s: CStream);
var
  i, flags: Integer;
  b: CBack;
  v: CView;
begin
  s.WriteInteger(540);
  s.WriteString(r_caption);
  s.WriteInteger(r_width);
  s.WriteInteger(r_height);
  s.WriteInteger(r_speed);
  s.WriteBoolean(r_persistent);
  s.WriteInteger(Integer(r_color));
  flags := 0;
  if r_showcolor then
    flags := flags or 1;
  if not r_clearviewbackground then
    flags := flags or 2;
  s.WriteInteger(flags);
  s.WriteString(r_code);

  s.WriteInteger(8);
  for i := 0 to 7 do
  begin
    b := r_background[i];
    s.WriteBoolean(b.visible);
    s.WriteBoolean(b.foreground);
    s.WriteInteger(b.index);
    s.WriteReal(b.x);
    s.WriteReal(b.y);
    s.WriteBoolean(b.htiled);
    s.WriteBoolean(b.vtiled);
    s.WriteReal(b.xscale);
    s.WriteReal(b.yscale);
    s.WriteReal(b.hspeed);
    s.WriteReal(b.vspeed);
    s.WriteInteger(Integer(b.blend));
    s.WriteReal(b.alpha);
  end;

  s.WriteBoolean(r_enableviews);
  s.WriteInteger(8);
  for i := 0 to 7 do
  begin
    v := r_view[i];
    s.WriteBoolean(v.visible);
    s.WriteInteger(v.xview);
    s.WriteInteger(v.yview);
    s.WriteInteger(v.wview);
    s.WriteInteger(v.hview);
    s.WriteInteger(v.xport);
    s.WriteInteger(v.yport);
    s.WriteInteger(v.wport);
    s.WriteInteger(v.hport);
    s.WriteReal(v.angle);
    s.WriteInteger(v.hborder);
    s.WriteInteger(v.vborder);
    s.WriteInteger(v.hspeed);
    s.WriteInteger(v.vspeed);
    s.WriteInteger(v.index);
  end;

  s.WriteInteger(r_inumb);
  for i := 0 to r_inumb - 1 do
    r_inst[i].SaveToStream(s);

  s.WriteInteger(r_inumbdeact);
  for i := 0 to r_inumbdeact - 1 do
    r_instdeact[i].SaveToStream(s);

  s.WriteInteger(r_tnumb);
  for i := 0 to r_tnumb - 1 do
  begin
    s.WriteReal(r_tile[i].x);
    s.WriteReal(r_tile[i].y);
    s.WriteInteger(r_tile[i].index);
    s.WriteInteger(r_tile[i].xo);
    s.WriteInteger(r_tile[i].yo);
    s.WriteInteger(r_tile[i].w);
    s.WriteInteger(r_tile[i].h);
    s.WriteReal(r_tile[i].depth);
    s.WriteInteger(r_tile[i].id);
    s.WriteReal(r_tile[i].xscale);
    s.WriteReal(r_tile[i].yscale);
    s.WriteInteger(Integer(r_tile[i].blend));
    s.WriteReal(r_tile[i].alpha);
    s.WriteBoolean(r_tile[i].visible);
  end;
end;

function CRoom.AddInstance(x, y: Real; obj: Integer): CInstance;
begin
  if Length(r_inst) = r_inumb then
    SetLength(r_inst, r_inumb + 5);
  Inc(r_inumb);
  Inc(Room_MaxId);
  r_inst[r_inumb - 1] := CInstance.Create(x, y, obj, Room_MaxId);
  Result := r_inst[r_inumb - 1];
  AddTo_List(Result);
  AddTo_List_Recursive(Result);
end;

procedure CRoom.ClearInstances;
var
  i: Integer;
begin
  for i := 0 to r_inumb - 1 do
    r_inst[i].Free;
  SetLength(r_inst, 0);
  r_inumb := 0;
  Free_Lists;
  Free_Lists_Recursive;
end;

function CRoom.Obj_Number(obj: Integer): Integer;
begin
  Result := 0;
  if (obj >= 0) and (obj < Length(r_onumb)) then
    Result := r_onumb[obj];
end;

function CRoom.Obj_Instance(obj, ind: Integer): CInstance;
begin
  Result := nil;
  if (obj >= 0) and (obj < Length(r_onumb)) and (ind >= 0) and (ind < r_onumb[obj]) then
    Result := r_olist[obj][ind];
end;

function CRoom.Obj_Number_Recursive(obj: Integer): Integer;
begin
  Result := 0;
  if (obj >= 0) and (obj < Length(r_onumb_rec)) then
    Result := r_onumb_rec[obj];
end;

function CRoom.Obj_Instance_Recursive(obj, ind: Integer): CInstance;
begin
  Result := nil;
  if (obj >= 0) and (obj < Length(r_onumb_rec)) and (ind >= 0) and (ind < r_onumb_rec[obj]) then
    Result := r_olist_rec[obj][ind];
end;

procedure CRoom.SortInstances;
var
  sorted: Boolean;
  i, j: Integer;
  tmp: CInstance;
begin
  sorted := True;
  for i := 0 to r_inumb - 2 do
  begin
    if r_inst[i + 1].i_depth > r_inst[i].i_depth then
    begin
      sorted := False;
      Break;
    end;
  end;

  if not sorted then
  begin
    for i := 1 to r_inumb - 1 do
    begin
      for j := i downto 1 do
      begin
        if r_inst[j - 1].i_depth >= r_inst[j].i_depth then
          Break;
        tmp := r_inst[j];
        r_inst[j] := r_inst[j - 1];
        r_inst[j - 1] := tmp;
      end;
    end;
  end;
end;

procedure CRoom.RemoveMarked;
var
  changed: Boolean;
  i, cnt: Integer;
begin
  changed := False;
  cnt := 0;
  for i := 0 to r_inumb - 1 do
  begin
    if r_inst[i].i_marked then
    begin
      changed := True;
      r_inst[i].Free;
    end
    else
    begin
      r_inst[cnt] := r_inst[i];
      Inc(cnt);
    end;
  end;
  r_inumb := cnt;
  if changed then
  begin
    Create_Lists;
    Create_Lists_Recursive;
  end;
end;

procedure CRoom.UpdateActive;
var
  i, cnt: Integer;
  ndeact, nact: Integer;
begin
  ndeact := 0;
  for i := 0 to r_inumb - 1 do
    if r_inst[i].i_deactivated then
      Inc(ndeact);

  nact := 0;
  for i := 0 to r_inumbdeact - 1 do
    if not r_instdeact[i].i_deactivated then
      Inc(nact);

  if (nact = 0) and (ndeact = 0) then
    Exit;

  if nact > 0 then
  begin
    SetLength(r_inst, r_inumb + nact);
    cnt := 0;
    for i := 0 to r_inumbdeact - 1 do
    begin
      if r_instdeact[i].i_deactivated then
      begin
        r_instdeact[cnt] := r_instdeact[i];
        Inc(cnt);
      end
      else
      begin
        r_inst[r_inumb] := r_instdeact[i];
        Inc(r_inumb);
      end;
    end;
    r_inumbdeact := cnt;
  end;

  if ndeact > 0 then
  begin
    SetLength(r_instdeact, r_inumbdeact + ndeact);
    cnt := 0;
    for i := 0 to r_inumb - 1 do
    begin
      if r_inst[i].i_deactivated then
      begin
        r_instdeact[r_inumbdeact] := r_inst[i];
        Inc(r_inumbdeact);
      end
      else
      begin
        r_inst[cnt] := r_inst[i];
        Inc(cnt);
      end;
    end;
    r_inumb := cnt;
  end;

  Create_Lists;
  Create_Lists_Recursive;
end;

procedure CRoom.ScrollBackground;
var
  i: Integer;
begin
  for i := 0 to 7 do
  begin
    r_background[i].x := r_background[i].x + r_background[i].hspeed;
    r_background[i].y := r_background[i].y + r_background[i].vspeed;
  end;
end;

function CRoom.AddTile(t: RTile): Integer;
begin
  if Length(r_tile) <= r_tnumb then
    SetLength(r_tile, r_tnumb + 10);
  r_tile[r_tnumb] := t;
  Inc(r_tnumb);
  Inc(Room_MaxTileId);
  r_tile[r_tnumb - 1].id := Room_MaxTileId;
  Result := r_tnumb - 1;
  r_lasttile := Result;
end;

procedure CRoom.ClearTiles;
begin
  r_tnumb := 0;
  SetLength(r_tile, 0);
end;

procedure CRoom.DeleteTilesAt(x, y: Integer; fg: Boolean);
var
  i, cnt: Integer;
begin
  cnt := 0;
  for i := 0 to r_tnumb - 1 do
  begin
    if (r_tile[i].x > x) or (x > r_tile[i].x + r_tile[i].w) or
       (r_tile[i].y > y) or (y > r_tile[i].y + r_tile[i].h) or
       (fg and (r_tile[i].depth > 0.0)) or
       ((not fg) and (r_tile[i].depth < 0.0)) then
    begin
      r_tile[cnt] := r_tile[i];
      Inc(cnt);
    end;
  end;
  r_tnumb := cnt;
end;

function CRoom.FindTile(id: Integer): Integer;
var
  i: Integer;
begin
  Result := -1;
  if (r_lasttile >= 0) and (r_lasttile < r_tnumb) and (r_tile[r_lasttile].id = id) then
  begin
    Result := r_lasttile;
    Exit;
  end;
  for i := 0 to r_tnumb - 1 do
  begin
    if r_tile[i].id = id then
    begin
      Result := i;
      r_lasttile := i;
      Exit;
    end;
  end;
end;

function CRoom.FindTileAt(x, y: Integer; fg: Boolean): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to r_tnumb - 1 do
  begin
    if (r_tile[i].x <= x) and (x < r_tile[i].x + r_tile[i].w) and
       (r_tile[i].y <= y) and (y < r_tile[i].y + r_tile[i].h) and
       ((r_tile[i].depth < 0.0) = fg) then
    begin
      Result := i;
      r_lasttile := i;
      Exit;
    end;
  end;
end;

procedure CRoom.DeleteTile(ind: Integer);
var
  i: Integer;
begin
  if (ind >= 0) and (ind < r_tnumb) then
  begin
    for i := ind to r_tnumb - 2 do
      r_tile[i] := r_tile[i + 1];
    Dec(r_tnumb);
  end;
end;

procedure CRoom.SortTiles;
var
  sorted: Boolean;
  i, j: Integer;
  tmp: RTile;
begin
  sorted := True;
  for i := 0 to r_tnumb - 2 do
  begin
    if r_tile[i + 1].depth > r_tile[i].depth then
    begin
      sorted := False;
      Break;
    end;
  end;

  if not sorted then
  begin
    for i := 1 to r_tnumb - 1 do
    begin
      for j := i downto 1 do
      begin
        if r_tile[j - 1].depth >= r_tile[j].depth then
          Break;
        tmp := r_tile[j];
        r_tile[j] := r_tile[j - 1];
        r_tile[j - 1] := tmp;
      end;
    end;
  end;
end;

procedure CRoom.HideTilesDepth(depth: Real);
var
  i: Integer;
begin
  for i := 0 to r_tnumb - 1 do
    if r_tile[i].depth = depth then
      r_tile[i].visible := False;
end;

procedure CRoom.ShowTilesDepth(depth: Real);
var
  i: Integer;
begin
  for i := 0 to r_tnumb - 1 do
    if r_tile[i].depth = depth then
      r_tile[i].visible := True;
end;

procedure CRoom.DeleteTilesDepth(depth: Real);
var
  i, cnt: Integer;
begin
  cnt := 0;
  for i := 0 to r_tnumb - 1 do
  begin
    if r_tile[i].depth <> depth then
    begin
      r_tile[cnt] := r_tile[i];
      Inc(cnt);
    end;
  end;
  r_tnumb := cnt;
end;

procedure CRoom.ShiftTilesDepth(depth, dx, dy: Real);
var
  i: Integer;
begin
  for i := 0 to r_tnumb - 1 do
  begin
    if r_tile[i].depth = depth then
    begin
      r_tile[i].x := r_tile[i].x + dx;
      r_tile[i].y := r_tile[i].y + dy;
    end;
  end;
end;

function CRoom.FindTileAtDepth(depth, x, y: Real): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to r_tnumb - 1 do
  begin
    if (r_tile[i].x <= x) and (x < r_tile[i].x + r_tile[i].w) and
       (r_tile[i].y <= y) and (y < r_tile[i].y + r_tile[i].h) and
       (r_tile[i].depth = depth) then
    begin
      Result := i;
      r_lasttile := i;
      Exit;
    end;
  end;
end;

procedure CRoom.DeleteTilesAtDepth(depth, x, y: Real);
var
  i, cnt: Integer;
begin
  cnt := 0;
  for i := 0 to r_tnumb - 1 do
  begin
    if (r_tile[i].x > x) or (x >= r_tile[i].x + r_tile[i].w) or
       (r_tile[i].y > y) or (y >= r_tile[i].y + r_tile[i].h) or
       (r_tile[i].depth <> depth) then
    begin
      r_tile[cnt] := r_tile[i];
      Inc(cnt);
    end;
  end;
  r_tnumb := cnt;
end;

procedure CRoom.ChangeTilesDepth(olddepth, newdepth: Real);
var
  i: Integer;
begin
  for i := 0 to r_tnumb - 1 do
    if r_tile[i].depth = olddepth then
      r_tile[i].depth := newdepth;
end;

destructor CRoom.Destroy;
var
  i: Integer;
begin
  Clear;
  for i := 0 to 7 do
    r_background[i].Free;
  for i := 0 to 7 do
    r_view[i].Free;
  inherited Destroy;
end;

end.
