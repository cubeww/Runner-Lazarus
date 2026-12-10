unit Room_Draw;

{$mode delphi}

interface

uses
  Types;

procedure UpdateViews;
procedure DrawTheRoom(r: TRect);
procedure Draw_Room_SetSize;
procedure Draw_Room;

implementation

uses
  SysUtils, Classes, Math, Graphics,
  Instance_Class, Room_Class, Run_Global,
  Object_Class, Object_Main,
  Sprite_Class, Sprite_Main,
  Background_Class, Background_Main,
  Event_Main, Particle_Main,
  Graphics_3D, Graphics_Draw, Graphics_Display,
  Graphics_Window, Graphics_Direct3D, Graphics_Surface;

procedure UpdateViews;
var
  i, j: Integer;
  v: CView;
  inst: CInstance;
  nx, ny, ix, iy: Integer;
begin
  if not Run_Room.r_enableviews then
  begin
    for i := 0 to 7 do
      GR_Window_View_Undefine(i);
    Exit;
  end;

  for i := 0 to 7 do
  begin
    v := Run_Room.GetView(i);
    if not v.visible then
      Continue;

    inst := nil;
    if v.index >= 100000 then
    begin
      for j := 0 to Run_Room.r_inumb - 1 do
      begin
        inst := Run_Room.GetInstance(j);
        if (not inst.i_marked) and (inst.i_id = v.index) then
          Break;
        inst := nil;
      end;
    end
    else
    begin
      if not Object_Exists(v.index) then
        Continue;
      for j := 0 to Run_Room.Obj_Number_Recursive(v.index) - 1 do
      begin
        inst := Run_Room.Obj_Instance_Recursive(v.index, j);
        if not inst.i_marked then
          Break;
        inst := nil;
      end;
    end;

    if inst <> nil then
    begin
      nx := v.xview;
      ny := v.yview;
      ix := Round(inst.i_x);
      iy := Round(inst.i_y);

      if 2 * v.hborder < v.wview then
      begin
        if ix - v.hborder < v.xview then
          nx := ix - v.hborder
        else if ix + v.hborder > v.xview + v.wview then
          nx := ix + v.hborder - v.wview;
      end
      else
        nx := ix - (v.wview div 2);

      if 2 * v.vborder < v.hview then
      begin
        if iy - v.vborder < v.yview then
          ny := iy - v.vborder
        else if iy + v.vborder > v.yview + v.hview then
          ny := iy + v.vborder - v.hview;
      end
      else
        ny := iy - (v.hview div 2);

      if nx < 0 then
        nx := 0;
      if nx + v.wview > Run_Room.r_width then
        nx := Run_Room.r_width - v.wview;
      if ny < 0 then
        ny := 0;
      if ny + v.hview > Run_Room.r_height then
        ny := Run_Room.r_height - v.hview;

      if v.hspeed >= 0 then
      begin
        if (nx < v.xview) and (v.xview - nx > v.hspeed) then
          nx := v.xview - v.hspeed;
        if (nx > v.xview) and (nx - v.xview > v.hspeed) then
          nx := v.xview + v.hspeed;
      end;
      if v.vspeed >= 0 then
      begin
        if (ny < v.yview) and (v.yview - ny > v.vspeed) then
          ny := v.yview - v.vspeed;
        if (ny > v.yview) and (ny - v.yview > v.vspeed) then
          ny := v.yview + v.vspeed;
      end;

      v.xview := nx;
      v.yview := ny;
    end;
  end;

  for i := 0 to 7 do
  begin
    v := Run_Room.GetView(i);
    GR_Window_View_Undefine(i);
    if v.visible then
      GR_Window_View_Define(
        i,
        v.xport, v.yport, v.wport, v.hport,
        v.xview, v.yview, v.wview, v.hview,
        v.angle);
  end;
end;

procedure DrawTheRoom(r: TRect);
var
  i: Integer;
  b: CBack;
  tind, iind: Integer;
  pdepth, d: Real;
  t: RTile;
  inst: CInstance;
  spr: CSprite;
  bg: CBackground;
begin
  GR_3D_Clear_Z;
  if Run_Room.r_showcolor then
    GR_Draw_Clear(Run_Room.r_color);

  GR_3D_Set_Depth(12000.0);
  for i := 0 to 7 do
  begin
    b := Run_Room.GetBackground(i);
    if b.visible and (not b.foreground) and Background_Exists(b.index) then
    begin
      bg := Background_Data(b.index);
      bg.DrawTiled(
        b.x, b.y, b.xscale, b.yscale,
        b.htiled, b.vtiled,
        r.Left, r.Top, r.Right - r.Left, r.Bottom - r.Top,
        b.blend, b.alpha);
    end;
  end;

  tind := 0;
  iind := 0;
  pdepth := ParticleSystem_LargestDepth;
  t := Default(RTile);
  inst := nil;

  while (tind < Run_Room.r_tnumb) or (iind < Run_Room.r_inumb) or (pdepth > -100000000.0) do
  begin
    if tind < Run_Room.r_tnumb then
      t := Run_Room.GetTile(tind);
    if iind < Run_Room.r_inumb then
      inst := Run_Room.GetInstance(iind);

    if (iind < Run_Room.r_inumb) and inst.i_marked then
    begin
      Inc(iind);
    end
    else if (iind < Run_Room.r_inumb) and (not inst.i_visible) then
    begin
      Inc(iind);
    end
    else if (tind < Run_Room.r_tnumb) and (not t.visible) then
    begin
      Inc(tind);
    end
    else if ((iind < Run_Room.r_inumb) and (inst.i_depth > pdepth)) or
            ((tind < Run_Room.r_tnumb) and (t.depth > pdepth)) or
            (pdepth <= -100000000.0) then
    begin
      if (iind < Run_Room.r_inumb) and
         ((tind >= Run_Room.r_tnumb) or (inst.i_depth >= t.depth)) then
      begin
        if inst.i_depth <= 11000.0 then
          d := inst.i_depth
        else
          d := 11000.0;
        GR_3D_Set_Depth(d);

        if CObject(inst.i_obj).HasEventRecursive(8) then
        begin
          Perform_Event(inst, inst, 8, 0);
        end
        else if Sprite_Exists(inst.i_spriteindex) then
        begin
          spr := Sprite_Data(inst.i_spriteindex);
          if (inst.i_imagescalex = 1.0) and
             (inst.i_imagescaley = 1.0) and
             (inst.i_imageangle = 0.0) and
             (inst.i_imageblend = $FFFFFF) and
             (inst.i_imagealpha = 1.0) then
          begin
            spr.DrawSimple(Floor(inst.i_imageindex), inst.i_x, inst.i_y);
          end
          else
          begin
            spr.Draw(
              Floor(inst.i_imageindex), inst.i_x, inst.i_y,
              inst.i_imagescalex, inst.i_imagescaley, inst.i_imageangle,
              inst.i_imageblend, inst.i_imagealpha);
          end;
        end;
        Inc(iind);
      end
      else
      begin
        if t.depth <= 11000.0 then
          d := t.depth
        else
          d := 11000.0;
        GR_3D_Set_Depth(d);

        if (t.x <= r.Right) and
           (t.y <= r.Bottom) and
           (t.x + t.w * t.xscale >= r.Left) and
           (t.y + t.h * t.yscale >= r.Top) then
        begin
          if Background_Exists(t.index) then
          begin
            bg := Background_Data(t.index);
            bg.DrawPart(
              t.xo, t.yo, t.w, t.h,
              t.x, t.y, t.xscale, t.yscale,
              t.blend, t.alpha);
          end;
        end;
        Inc(tind);
      end;
    end
    else
    begin
      if pdepth <= 11000.0 then
        d := pdepth
      else
        d := 11000.0;
      GR_3D_Set_Depth(d);
      ParticleSystem_DrawDepth(pdepth);
      pdepth := ParticleSystem_NextDepth(pdepth);
    end;
  end;

  GR_3D_Set_Depth(-12000.0);
  for i := 0 to 7 do
  begin
    b := Run_Room.GetBackground(i);
    if b.visible and b.foreground and Background_Exists(b.index) then
    begin
      bg := Background_Data(b.index);
      bg.DrawTiled(
        b.x, b.y, b.xscale, b.yscale,
        b.htiled, b.vtiled,
        r.Left, r.Top, r.Right - r.Left, r.Bottom - r.Top,
        b.blend, b.alpha);
    end;
  end;

  GR_3D_Set_Depth(-13000.0);
  if Sprite_Exists(Cursor_Sprite) then
  begin
    spr := Sprite_Data(Cursor_Sprite);
    spr.Draw(
      Cursor_SubImage,
      GR_Window_Views_Mouse_Get_X,
      GR_Window_Views_Mouse_Get_Y,
      1.0, 1.0, 0.0, $FFFFFF, 1.0);
  end;
end;

procedure Draw_Room_SetSize;
var
  w, h, i: Integer;
  v: CView;
begin
  if Run_Room.r_enableviews then
  begin
    w := 8;
    h := 8;
    for i := 0 to 7 do
    begin
      v := Run_Room.GetView(i);
      if v.visible then
      begin
        if v.xport + v.wport > w then
          w := v.xport + v.wport;
        if v.yport + v.hport > h then
          h := v.yport + v.hport;
      end;
    end;
  end
  else
  begin
    w := Run_Room.r_width;
    h := Run_Room.r_height;
  end;

  if w > GR_Display_Get_Width then
    w := GR_Display_Get_Width;
  if h > GR_Display_Get_Height then
    h := GR_Display_Get_Height;

  if (w <> GR_Window_Get_Region_Width) or (h <> GR_Window_Get_Region_Height) then
  begin
    GR_Window_Set_Region_Size(w, h, True);
    GR_Window_Default;
    GR_D3D_Set_Region(w, h);
  end;
end;

procedure Draw_Room;
var
  i: Integer;
  v: CView;
  vx, vy, vw, vh: Integer;
  r: TRect;
  cap: string;
begin
  UpdateViews;
  Run_Room.SortInstances;
  Run_Room.SortTiles;

  if Run_Room.r_enableviews then
  begin
    if Run_Room.r_clearviewbackground then
      GR_Draw_Clear(GR_Window_Get_Color);
    for i := 0 to 7 do
    begin
      Current_View := i;
      v := Run_Room.GetView(i);
      if v.visible then
      begin
        vx := v.xport;
        vy := GR_Window_Get_Height - v.yport - v.hport;
        vw := v.wport;
        vh := v.hport;
        GR_Surface_ClipViewport_ToCurrentSurface(vx, vy, vw, vh);
        GR_D3D_Set_View_Port(vx, vy, vw, vh);
        GR_D3D_Set_View_Area(v.xview, v.yview, v.wview, v.hview, v.angle);
        if Abs(v.angle) >= 0.01 then
          r := Rect(
            v.xview - (v.hview div 2),
            v.yview - (v.wview div 2),
            v.xview + v.wview + (v.hview div 2),
            v.yview + v.hview + (v.wview div 2))
        else
          r := Rect(v.xview, v.yview, v.xview + v.wview, v.yview + v.hview);
        DrawTheRoom(r);
      end;
    end;
    GR_D3D_Set_View_Port(0, 0, GR_Window_Get_Region_Width, GR_Window_Get_Region_Height);
    GR_D3D_Set_View_Area(0.0, 0.0, GR_Window_Get_Region_Width, GR_Window_Get_Region_Height, 0.0);
  end
  else
  begin
    Current_View := 0;
    GR_D3D_Set_View_Port(0, 0, Run_Room.r_width, Run_Room.r_height);
    GR_D3D_Set_View_Area(0.0, 0.0, Run_Room.r_width, Run_Room.r_height, 0.0);
    r := Rect(0, 0, Run_Room.r_width, Run_Room.r_height);
    DrawTheRoom(r);
  end;

  cap := Run_Room.r_caption;
  if Score_ShowCaption and (Score_ShowCaptionSet or (Score > 0)) then
    cap := cap + ' ' + Score_Caption + IntToStr(Score);
  if Lives_ShowCaption then
    cap := cap + ' ' + Lives_Caption + IntToStr(Lives);
  if Health_ShowCaption then
    cap := cap + ' ' + Health_Caption + IntToStr(Round(Health));

  GR_Window_Set_Caption(cap);
  Current_View := 0;
end;

end.
