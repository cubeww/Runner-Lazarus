unit Graphics_Transition;

{$mode delphi}

interface

function GR_Transition_Exists(kind: Integer): Boolean;
function GR_Transition_Start(kind: Integer): Boolean;
function GR_Transition_Finish: Boolean;
function GR_Transition_Define(kind: Integer; fname: string): Boolean;
procedure GR_Transition_SetSteps(steps: Integer);
function GR_Transition_GetSteps: Integer;

implementation

uses
  Graphics, logger,
  Graphics_Direct3D, Graphics_Surface, Graphics_Draw,
  Room_Draw, Run_Global, Code_Main, Code_Error, Code_Function,
  Extension_Main, Script_Main, Instance_Class;

var
  Surf1: Integer = -1;
  Surf2: Integer = -1;
  Trans_Kind: Integer = 0;
  Trans_Steps: Integer = 80;
  Trans_Functions: array of Integer;
  Trans_Names: array of string;

procedure Transition_Create_Dir(w, h, hdir, vdir: Integer; val: Real);
var
  xx, yy, ww, hh: Integer;
begin
  GR_Surface_DrawSimple(Surf1, 0.0, 0.0);
  if hdir = 1 then
  begin
    xx := 0;
    ww := Round(w * val);
  end
  else if hdir = -1 then
  begin
    xx := w - Round(w * val);
    ww := Round(w * val);
  end
  else
  begin
    xx := 0;
    ww := w;
  end;
  if vdir = 1 then
  begin
    yy := 0;
    hh := Round(h * val);
  end
  else if vdir = -1 then
  begin
    yy := h - Round(h * val);
    hh := Round(h * val);
  end
  else
  begin
    yy := 0;
    hh := h;
  end;
  GR_Surface_DrawPart(Surf2, xx, yy, ww, hh, xx, yy, 1.0, 1.0, $FFFFFF, 1.0);
end;

procedure Transition_Shift_Dir(w, h, hdir, vdir: Integer; val: Real);
begin
  GR_Surface_DrawSimple(Surf1, 0.0, 0.0);
  GR_Surface_DrawSimple(Surf2, hdir * (Round(w * val) - w), vdir * (Round(h * val) - h));
end;

procedure Transition_Push_Dir(w, h, hdir, vdir: Integer; val: Real);
begin
  GR_Surface_DrawSimple(Surf1, hdir * Round(w * val), vdir * Round(h * val));
  GR_Surface_DrawSimple(Surf2, hdir * (Round(w * val) - w), vdir * (Round(h * val) - h));
end;

procedure Transition_Create_Center(w, h: Integer; hor, ver: Boolean; val: Real);
var
  xx, yy, ww, hh: Integer;
begin
  GR_Surface_DrawSimple(Surf1, 0.0, 0.0);
  xx := 0;
  yy := 0;
  ww := w;
  hh := h;
  if hor then
  begin
    xx := Round((w - w * val) * 0.5);
    ww := Round(w * val);
  end;
  if ver then
  begin
    yy := Round((h - h * val) * 0.5);
    hh := Round(h * val);
  end;
  GR_Surface_DrawPart(Surf2, xx, yy, ww, hh, xx, yy, 1.0, 1.0, $FFFFFF, 1.0);
end;

procedure Transition_Create_Interlaced(w, h, hdir, vdir, step, steps: Integer);
var
  i: Integer;
  doHor, doVer: Boolean;
begin
  if step = steps then
    GR_Surface_DrawSimple(Surf2, 0.0, 0.0)
  else
  begin
    if step <= steps div 2 then
      GR_Surface_DrawSimple(Surf1, 0.0, 0.0)
    else
      Transition_Create_Dir(w, h, hdir, vdir, (step - steps div 2) / (steps div 2));
    for i := 0 to steps div 2 do
    begin
      if hdir > 0 then
        doHor := i <= step
      else
        doHor := (hdir < 0) and (i >= steps div 2 - step);
      if doHor then
        GR_Surface_DrawPart(Surf2,
          Round(w / steps * (2 * i)), 0.0, Round(w / steps), h,
          Round(w / steps * (2 * i)), 0.0, 1.0, 1.0, $FFFFFF, 1.0);
      if vdir > 0 then
        doVer := i <= step
      else
        doVer := (vdir < 0) and (i >= steps div 2 - step);
      if doVer then
        GR_Surface_DrawPart(Surf2,
          0.0, Round(h / steps * (2 * i)), w, Round(h / steps),
          0.0, Round(h / steps * (2 * i)), 1.0, 1.0, $FFFFFF, 1.0);
    end;
  end;
end;

procedure Transition_Rotate(w, h: Integer; ccw: Boolean; val: Real);
var
  ang, xx, yy: Real;
begin
  ang := 2.0 * Pi * Sqrt(val);
  if ccw then ang := -ang;
  xx := w / 2.0 - Sin(ang) * val * h / 2.0 - Cos(ang) * val * w / 2.0;
  yy := h / 2.0 - Cos(ang) * val * h / 2.0 + Sin(ang) * val * w / 2.0;
  GR_Surface_DrawSimple(Surf1, 0.0, 0.0);
  GR_Surface_Draw(Surf2, xx, yy, val, val, ang * 180.0 / Pi, $FFFFFF, 1.0);
end;

procedure Transition_Blend(val: Real);
begin
  GR_Surface_DrawSimple(Surf1, 0.0, 0.0);
  GR_Surface_Draw(Surf2, 0.0, 0.0, 1.0, 1.0, 0.0, $FFFFFF, val);
end;

procedure Transition_Fade_OutIn(val: Real);
begin
  GR_Draw_Clear(clBlack);
  if val > 0.5 then
    GR_Surface_Draw(Surf2, 0.0, 0.0, 1.0, 1.0, 0.0, $FFFFFF, 2.0 * val - 1.0)
  else
    GR_Surface_Draw(Surf1, 0.0, 0.0, 1.0, 1.0, 0.0, $FFFFFF, 1.0 - 2.0 * val);
end;

function TransBuiltinExists(kind: Integer): Boolean;
begin
  Result := (kind >= 1) and (kind <= 21);
end;

procedure TransBuiltinPerform(kind: Integer; val: Real);
var
  w, h: Integer;
begin
  GR_D3D_Get_Region(w, h);
  GR_D3D_Set_View_Area(0.0, 0.0, w, h, 0.0);
  case kind of
    1: Transition_Create_Dir(w, h, 1, 0, val);
    2: Transition_Create_Dir(w, h, -1, 0, val);
    3: Transition_Create_Dir(w, h, 0, 1, val);
    4: Transition_Create_Dir(w, h, 0, -1, val);
    5: Transition_Create_Center(w, h, True, True, val);
    6: Transition_Shift_Dir(w, h, 1, 0, val);
    7: Transition_Shift_Dir(w, h, -1, 0, val);
    8: Transition_Shift_Dir(w, h, 0, 1, val);
    9: Transition_Shift_Dir(w, h, 0, -1, val);
    10: Transition_Create_Interlaced(w, h, 1, 0, Round(Trans_Steps * val), Trans_Steps);
    11: Transition_Create_Interlaced(w, h, -1, 0, Round(Trans_Steps * val), Trans_Steps);
    12: Transition_Create_Interlaced(w, h, 0, 1, Round(Trans_Steps * val), Trans_Steps);
    13: Transition_Create_Interlaced(w, h, 0, -1, Round(Trans_Steps * val), Trans_Steps);
    14: Transition_Push_Dir(w, h, 1, 0, val);
    15: Transition_Push_Dir(w, h, -1, 0, val);
    16: Transition_Push_Dir(w, h, 0, 1, val);
    17: Transition_Push_Dir(w, h, 0, -1, val);
    18: Transition_Rotate(w, h, False, val);
    19: Transition_Rotate(w, h, True, val);
    20: Transition_Blend(val);
    21: Transition_Fade_OutIn(val);
  end;
end;

procedure TransFunctionAdd(kind: Integer; fname: string; fid: Integer);
var
  oldlen, i: Integer;
begin
  if (kind > 0) and (kind < 1000000) then
  begin
    if Length(Trans_Functions) <= kind then
    begin
      oldlen := Length(Trans_Functions);
      SetLength(Trans_Functions, kind + 1000);
      SetLength(Trans_Names, kind + 1000);
      for i := oldlen to kind + 999 do
      begin
        Trans_Functions[i] := -1;
        Trans_Names[i] := '';
      end;
    end;
    Trans_Functions[kind] := fid;
    Trans_Names[kind] := fname;
  end;
end;

function TransFunctionExists(kind: Integer): Boolean;
begin
  Result := (kind > 0) and (kind < Length(Trans_Functions)) and (Trans_Functions[kind] >= 0);
end;

procedure TransFunctionPerform(kind: Integer; val: Real);
var
  w, h, i: Integer;
  inst: CInstance;
  args: array[0..15] of RValue;
  res: RValue;
begin
  GR_D3D_Get_Region(w, h);
  if not TransFunctionExists(kind) then
  begin
    Error_Show('Transition Function does not exist.', False);
    Log.LogError('Transition Function does not exist.', 'TransFunctionPerform');
    Exit;
  end;
  inst := CInstance.Create(0.0, 0.0, 0, 0);
  for i := 0 to 15 do
    args[i].kind := 0;
  args[0].val := Surf1;
  args[1].val := Surf2;
  args[2].val := w;
  args[3].val := h;
  args[4].val := val;
  if Trans_Functions[kind] >= 500000 then
  begin
    if not Extension_Function_Perform(Trans_Functions[kind] - 500000, inst, inst, 5, args, res) then
    begin
      Error_Show('ERROR in transition function ' + Trans_Names[kind] + #13 + Code_Error_String, False);
      Log.LogError('ERROR in transition function ' + Trans_Names[kind] + #13 + Code_Error_String, 'TransFunctionPerform');
    end;
  end
  else if Trans_Functions[kind] >= 100000 then
  begin
    if not Script_Perform(Trans_Functions[kind] - 100000, inst, inst, 5, args, res) then
    begin
      Error_Show('ERROR in transition function ' + Trans_Names[kind] + #13 + Code_Error_String, False);
      Log.LogError('ERROR in transition function ' + Trans_Names[kind] + #13 + Code_Error_String, 'TransFunctionPerform');
    end;
  end;
  inst.Free;
end;

function GR_Transition_Exists(kind: Integer): Boolean;
begin
  Result := TransBuiltinExists(kind) or TransFunctionExists(kind);
end;

function GR_Transition_Start(kind: Integer): Boolean;
var
  w, h, oldnewroom: Integer;
begin
  Trans_Kind := kind;
  if GR_Transition_Exists(kind) then
  begin
    GR_D3D_Get_Region(w, h);
    Surf1 := GR_Surface_Create(w, h);
    if Surf1 >= 0 then
    begin
      GR_Surface_Set_Target(Surf1);
      oldnewroom := New_Room;
      New_Room := -1;
      Draw_Room;
      New_Room := oldnewroom;
      Surf2 := GR_Surface_Create(w, h);
      if Surf2 >= 0 then
        GR_Surface_Set_Target(Surf2)
      else
      begin
        Trans_Kind := -1;
        GR_Surface_Reset_Target;
        GR_Surface_Free(Surf1);
        Surf1 := -1;
      end;
    end
    else
      Trans_Kind := -1;
  end;
  Result := True;
end;

function GR_Transition_Finish: Boolean;
var
  i: Integer;
begin
  Result := False;
  if not GR_Transition_Exists(Trans_Kind) then
  begin
    Result := GR_D3D_Finish_Frame;
    Exit;
  end;
  GR_Surface_Reset_Target;
  for i := 0 to Trans_Steps do
  begin
    GR_D3D_Start_Frame;
    if TransFunctionExists(Trans_Kind) then
      TransFunctionPerform(Trans_Kind, i / Trans_Steps)
    else
      TransBuiltinPerform(Trans_Kind, i / Trans_Steps);
    { Note: original binary calls GR_WaitForBlank (Graphics_Sync), which is a single-ret no-op }
    GR_D3D_Finish_Frame;
  end;
  if Surf1 > -1 then
    GR_Surface_Free(Surf1);
  if Surf2 > -1 then
    GR_Surface_Free(Surf2);
  Surf1 := -1;
  Surf2 := -1;
end;

function GR_Transition_Define(kind: Integer; fname: string): Boolean;
var
  fid: Integer;
begin
  Result := Code_Function_Find(fname, fid);
  if Result then
    TransFunctionAdd(kind, fname, fid);
end;

procedure GR_Transition_SetSteps(steps: Integer);
begin
  if steps >= 1 then
    Trans_Steps := steps
  else
    Trans_Steps := 1;
end;

function GR_Transition_GetSteps: Integer;
begin
  Result := Trans_Steps;
end;

end.
