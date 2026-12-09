unit Motion_Grid;

{$mode delphi}

interface

uses
  Instance_Class, Path_Class;

type
  CGrid = class
  public
    i_left: Integer;
    i_top: Integer;
    i_cellwidth: Integer;
    i_cellheight: Integer;
    i_hcells: Integer;
    i_vcells: Integer;
    i_cells: array of Integer;

    constructor Create(left, top, hcells, vcells, cellwidth, cellheight: Integer);
    procedure ClearAll;
    procedure ClearCell(h, v: Integer);
    procedure ClearRectangle(left, top, right, bottom: Integer);
    procedure AddCell(h, v: Integer);
    procedure AddRectangle(left, top, right, bottom: Integer);
    procedure AddInstance(inst: CInstance; prec: Boolean);
    function FindPath(path: CPath; xstart, ystart, xgoal, ygoal: Integer; allowdiag: Boolean): Boolean;
    procedure Draw;
    destructor Destroy; override;
  end;

function Motion_Grid_Create(left, top, hcells, vcells, cellwidth, cellheight: Integer): Integer;
procedure Motion_Grid_Destroy(ind: Integer);
procedure Motion_Grid_ClearAll(ind: Integer);
procedure Motion_Grid_ClearCell(ind, h, v: Integer);
procedure Motion_Grid_ClearRectangle(ind, left, top, right, bottom: Integer);
procedure Motion_Grid_AddCell(ind, h, v: Integer);
procedure Motion_Grid_AddRectangle(ind, left, top, right, bottom: Integer);
procedure Motion_Grid_AddInstance(ind: Integer; inst: CInstance; prec: Boolean);
function Motion_Grid_Path(ind: Integer; path: CPath; xstart, ystart, xgoal, ygoal: Integer; allowdiag: Boolean): Boolean;
procedure Motion_Grid_Draw(ind: Integer);

implementation

uses
  Contnrs, Math, Graphics, Graphics_Draw;

var
  GridStruct: array of CGrid = nil;
  GridCount: Integer = 0;

constructor CGrid.Create(left, top, hcells, vcells, cellwidth, cellheight: Integer);
begin
  i_left := left;
  i_top := top;
  i_hcells := hcells;
  i_vcells := vcells;
  i_cellwidth := cellwidth;
  i_cellheight := cellheight;
  SetLength(i_cells, i_hcells * i_vcells);
  ClearAll;
end;

procedure CGrid.ClearAll;
var
  i, j: Integer;
begin
  for i := 0 to i_hcells - 1 do
    for j := 0 to i_vcells - 1 do
      i_cells[i * i_vcells + j] := 0;
end;

procedure CGrid.ClearCell(h, v: Integer);
begin
  { Faithful to GM7 binary: checks v < i_hcells rather than v < i_vcells }
  if (h >= 0) and (h < i_hcells) and (v >= 0) and (v < i_hcells) then
    i_cells[h * i_vcells + v] := 0;
end;

procedure CGrid.ClearRectangle(left, top, right, bottom: Integer);
var
  x1, x2, y1, y2: Integer;
  i, j: Integer;
begin
  x1 := (Min(left, right) - i_left) div i_cellwidth;
  if x1 < 0 then
    x1 := 0;
  x2 := (Max(left, right) - i_left) div i_cellwidth;
  if x2 >= i_hcells then
    x2 := i_hcells - 1;
  y1 := (Min(top, bottom) - i_top) div i_cellheight;
  if y1 < 0 then
    y1 := 0;
  y2 := (Max(top, bottom) - i_top) div i_cellheight;
  if y2 >= i_vcells then
    y2 := i_vcells - 1;

  for i := x1 to x2 do
    for j := y1 to y2 do
      i_cells[i * i_vcells + j] := 0;
end;

procedure CGrid.AddCell(h, v: Integer);
begin
  { Faithful to GM7 binary: checks v < i_hcells rather than v < i_vcells }
  if (h >= 0) and (h < i_hcells) and (v >= 0) and (v < i_hcells) then
    i_cells[h * i_vcells + v] := -1;
end;

procedure CGrid.AddRectangle(left, top, right, bottom: Integer);
var
  x1, x2, y1, y2: Integer;
  i, j: Integer;
begin
  x1 := (Min(left, right) - i_left) div i_cellwidth;
  if x1 < 0 then
    x1 := 0;
  x2 := (Max(left, right) - i_left) div i_cellwidth;
  if x2 >= i_hcells then
    x2 := i_hcells - 1;
  y1 := (Min(top, bottom) - i_top) div i_cellheight;
  if y1 < 0 then
    y1 := 0;
  y2 := (Max(top, bottom) - i_top) div i_cellheight;
  if y2 >= i_vcells then
    y2 := i_vcells - 1;

  for i := x1 to x2 do
    for j := y1 to y2 do
      i_cells[i * i_vcells + j] := -1;
end;

procedure CGrid.AddInstance(inst: CInstance; prec: Boolean);
var
  x1, x2, y1, y2: Integer;
  i, j: Integer;
begin
  if inst = nil then
    Exit;

  x1 := (inst.i_bbox.Left - i_left) div i_cellwidth;
  if x1 < 0 then
    x1 := 0;
  x2 := (inst.i_bbox.Right - i_left) div i_cellwidth;
  if x2 >= i_hcells then
    x2 := i_hcells - 1;
  y1 := (inst.i_bbox.Top - i_top) div i_cellheight;
  if y1 < 0 then
    y1 := 0;
  y2 := (inst.i_bbox.Bottom - i_top) div i_cellheight;
  if y2 >= i_vcells then
    y2 := i_vcells - 1;

  for i := x1 to x2 do
    for j := y1 to y2 do
    begin
      if prec then
      begin
        if (i_cells[i * i_vcells + j] >= 0) and
           inst.Collision_Rectangle(
             i_left + i * i_cellwidth,
             i_top + j * i_cellheight,
             i_left + (i + 1) * i_cellwidth - 1,
             i_top + (j + 1) * i_cellheight - 1,
             True) then
          i_cells[i * i_vcells + j] := -1;
      end
      else
        i_cells[i * i_vcells + j] := -1;
    end;
end;

function CGrid.FindPath(path: CPath; xstart, ystart, xgoal, ygoal: Integer; allowdiag: Boolean): Boolean;
var
  xs, ys, xg, yg: Integer;
  cx, cy, ind, val: Integer;
  i, j: Integer;
  q: TQueue;
  b1, b2, b3, b4, b6, b7, b8, b9: Boolean;
begin
  Result := False;
  if path = nil then
    Exit;
  if (xstart < i_left) or (xstart >= i_left + i_hcells * i_cellwidth) then
    Exit;
  if (ystart < i_top) or (ystart >= i_top + i_vcells * i_cellheight) then
    Exit;

  xs := (xstart - i_left) div i_cellwidth;
  ys := (ystart - i_top) div i_cellheight;
  if i_cells[xs * i_vcells + ys] < 0 then
    Exit;

  if (xgoal < i_left) or (xgoal >= i_left + i_hcells * i_cellwidth) then
    Exit;
  if (ygoal < i_top) or (ygoal >= i_top + i_vcells * i_cellheight) then
    Exit;

  xg := (xgoal - i_left) div i_cellwidth;
  yg := (ygoal - i_top) div i_cellheight;
  if i_cells[xg * i_vcells + yg] < 0 then
    Exit;

  i_cells[xs * i_vcells + ys] := 1;
  q := TQueue.Create;
  q.Push(Pointer(PtrInt(xs * i_vcells + ys)));

  while q.AtLeast(1) do
  begin
    ind := PtrInt(q.Pop);
    cx := ind div i_vcells;
    cy := ind mod i_vcells;
    if (cx = xg) and (cy = yg) then
    begin
      Result := True;
      Break;
    end;

    val := i_cells[ind] + 1;
    b1 := (cx > 0) and (cy < i_vcells - 1) and (i_cells[(cx - 1) * i_vcells + cy + 1] = 0);
    b2 := (cy < i_vcells - 1) and (i_cells[cx * i_vcells + cy + 1] = 0);
    b3 := (cx < i_hcells - 1) and (cy < i_vcells - 1) and (i_cells[(cx + 1) * i_vcells + cy + 1] = 0);
    b4 := (cx > 0) and (i_cells[(cx - 1) * i_vcells + cy] = 0);
    b6 := (cx < i_hcells - 1) and (i_cells[(cx + 1) * i_vcells + cy] = 0);
    b7 := (cx > 0) and (cy > 0) and (i_cells[(cx - 1) * i_vcells + cy - 1] = 0);
    b8 := (cy > 0) and (i_cells[cx * i_vcells + cy - 1] = 0);
    b9 := (cx < i_hcells - 1) and (cy > 0) and (i_cells[(cx + 1) * i_vcells + cy - 1] = 0);

    if b4 then
    begin
      i_cells[(cx - 1) * i_vcells + cy] := val;
      q.Push(Pointer(PtrInt((cx - 1) * i_vcells + cy)));
    end;
    if b6 then
    begin
      i_cells[(cx + 1) * i_vcells + cy] := val;
      q.Push(Pointer(PtrInt((cx + 1) * i_vcells + cy)));
    end;
    if b8 then
    begin
      i_cells[cx * i_vcells + cy - 1] := val;
      q.Push(Pointer(PtrInt(cx * i_vcells + cy - 1)));
    end;
    if b2 then
    begin
      i_cells[cx * i_vcells + cy + 1] := val;
      q.Push(Pointer(PtrInt(cx * i_vcells + cy + 1)));
    end;
    if allowdiag and b1 and b2 and b4 then
    begin
      i_cells[(cx - 1) * i_vcells + cy + 1] := val;
      q.Push(Pointer(PtrInt((cx - 1) * i_vcells + cy + 1)));
    end;
    if allowdiag and b7 and b8 and b4 then
    begin
      i_cells[(cx - 1) * i_vcells + cy - 1] := val;
      q.Push(Pointer(PtrInt((cx - 1) * i_vcells + cy - 1)));
    end;
    if allowdiag and b3 and b2 and b6 then
    begin
      i_cells[(cx + 1) * i_vcells + cy + 1] := val;
      q.Push(Pointer(PtrInt((cx + 1) * i_vcells + cy + 1)));
    end;
    if allowdiag and b9 and b8 and b6 then
    begin
      i_cells[(cx + 1) * i_vcells + cy - 1] := val;
      q.Push(Pointer(PtrInt((cx + 1) * i_vcells + cy - 1)));
    end;
  end;

  q.Free;

  if Result then
  begin
    path.Clear;
    path.SetKind(0);
    path.SetClosed(False);
    path.AddPoint(xgoal, ygoal, 100.0);

    cx := xg;
    cy := yg;
    while (cx <> xs) or (cy <> ys) do
    begin
      val := i_cells[cx * i_vcells + cy];
      b1 := (cx > 0) and (cy < i_vcells - 1) and (i_cells[(cx - 1) * i_vcells + cy + 1] = val - 1);
      b2 := (cy < i_vcells - 1) and (i_cells[cx * i_vcells + cy + 1] = val - 1);
      b3 := (cx < i_hcells - 1) and (cy < i_vcells - 1) and (i_cells[(cx + 1) * i_vcells + cy + 1] = val - 1);
      b4 := (cx > 0) and (i_cells[(cx - 1) * i_vcells + cy] = val - 1);
      b6 := (cx < i_hcells - 1) and (i_cells[(cx + 1) * i_vcells + cy] = val - 1);
      b7 := (cx > 0) and (cy > 0) and (i_cells[(cx - 1) * i_vcells + cy - 1] = val - 1);
      b8 := (cy > 0) and (i_cells[cx * i_vcells + cy - 1] = val - 1);
      b9 := (cx < i_hcells - 1) and (cy > 0) and (i_cells[(cx + 1) * i_vcells + cy - 1] = val - 1);

      if b4 then
        Dec(cx)
      else if b6 then
        Inc(cx)
      else if b8 then
        Dec(cy)
      else if b2 then
        Inc(cy)
      else if allowdiag and b1 then
      begin
        Dec(cx);
        Inc(cy);
      end
      else if allowdiag and b3 then
      begin
        Inc(cx);
        Inc(cy);
      end
      else if allowdiag and b7 then
      begin
        Dec(cx);
        Dec(cy);
      end
      else if allowdiag and b9 then
      begin
        Inc(cx);
        Dec(cy);
      end;

      if (cx <> xs) or (cy <> ys) then
        path.AddPoint(
          i_left + cx * i_cellwidth + (i_cellwidth div 2),
          i_top + cy * i_cellheight + (i_cellheight div 2),
          100.0);
    end;

    path.AddPoint(xstart, ystart, 100.0);
    path.Reverse;
  end;

  for i := 0 to i_hcells - 1 do
    for j := 0 to i_vcells - 1 do
      if i_cells[i * i_vcells + j] > 0 then
        i_cells[i * i_vcells + j] := 0;
end;

procedure CGrid.Draw;
var
  i, j: Integer;
  col: TColor;
begin
  for i := 0 to i_hcells - 1 do
    for j := 0 to i_vcells - 1 do
    begin
      if i_cells[i * i_vcells + j] >= 0 then
        col := clGreen
      else
        col := clRed;
      GR_Draw_Rectangle_Ext(
        i_left + i * i_cellwidth,
        i_top + j * i_cellheight,
        i_left + (i + 1) * i_cellwidth,
        i_top + (j + 1) * i_cellheight,
        col, col, col, col, False);
    end;
end;

destructor CGrid.Destroy;
begin
  SetLength(i_cells, 0);
  inherited Destroy;
end;

function Motion_Grid_Create(left, top, hcells, vcells, cellwidth, cellheight: Integer): Integer;
var
  i: Integer;
begin
  i := 0;
  while (i < GridCount) and (GridStruct[i] <> nil) do
    Inc(i);
  if i = GridCount then
  begin
    SetLength(GridStruct, GridCount + 1);
    Inc(GridCount);
  end;
  GridStruct[i] := CGrid.Create(left, top, hcells, vcells, cellwidth, cellheight);
  Result := i;
end;

procedure Motion_Grid_Destroy(ind: Integer);
begin
  if (ind >= 0) and (ind < GridCount) and (GridStruct[ind] <> nil) then
  begin
    GridStruct[ind].Free;
    GridStruct[ind] := nil;
  end;
end;

procedure Motion_Grid_ClearAll(ind: Integer);
begin
  if (ind >= 0) and (ind < GridCount) and (GridStruct[ind] <> nil) then
    GridStruct[ind].ClearAll;
end;

procedure Motion_Grid_ClearCell(ind, h, v: Integer);
begin
  if (ind >= 0) and (ind < GridCount) and (GridStruct[ind] <> nil) then
    GridStruct[ind].ClearCell(h, v);
end;

procedure Motion_Grid_ClearRectangle(ind, left, top, right, bottom: Integer);
begin
  if (ind >= 0) and (ind < GridCount) and (GridStruct[ind] <> nil) then
    GridStruct[ind].ClearRectangle(left, top, right, bottom);
end;

procedure Motion_Grid_AddCell(ind, h, v: Integer);
begin
  if (ind >= 0) and (ind < GridCount) and (GridStruct[ind] <> nil) then
    GridStruct[ind].AddCell(h, v);
end;

procedure Motion_Grid_AddRectangle(ind, left, top, right, bottom: Integer);
begin
  if (ind >= 0) and (ind < GridCount) and (GridStruct[ind] <> nil) then
    GridStruct[ind].AddRectangle(left, top, right, bottom);
end;

procedure Motion_Grid_AddInstance(ind: Integer; inst: CInstance; prec: Boolean);
begin
  if (ind >= 0) and (ind < GridCount) and (GridStruct[ind] <> nil) then
    GridStruct[ind].AddInstance(inst, prec);
end;

function Motion_Grid_Path(ind: Integer; path: CPath; xstart, ystart, xgoal, ygoal: Integer; allowdiag: Boolean): Boolean;
begin
  Result := False;
  if (ind >= 0) and (ind < GridCount) and (GridStruct[ind] <> nil) then
    Result := GridStruct[ind].FindPath(path, xstart, ystart, xgoal, ygoal, allowdiag);
end;

procedure Motion_Grid_Draw(ind: Integer);
begin
  if (ind >= 0) and (ind < GridCount) and (GridStruct[ind] <> nil) then
    GridStruct[ind].Draw;
end;

end.
