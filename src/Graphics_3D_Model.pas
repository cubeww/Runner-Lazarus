unit Graphics_3D_Model;

{$mode delphi}

interface

uses
  Graphics;

type
  R3D_Entry = packed record
    kind: Integer;
    v1, v2, v3, v4, v5, v6, v7, v8, v9, v10: Real;
  end;

  C3D_Model = class
  public
    numb: Integer;
    entries: array of R3D_Entry;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function LoadFromFile(fname: string): Boolean;
    function SaveToFile(fname: string): Boolean;
    procedure AddEntry(kind: Integer; v1, v2, v3, v4, v5, v6, v7, v8, v9, v10: Real);
    procedure Draw(x, y, z: Double; tex: Integer);
  end;

var
  TheModels: array of C3D_Model;
  ModelNumb: Integer = 0;

function GR_3DM_Create: Integer;
procedure GR_3DM_Destroy(ind: Integer);
procedure GR_3DM_Clear(ind: Integer);
function GR_3DM_LoadFromFile(ind: Integer; fname: string): Boolean;
function GR_3DM_SaveToFile(ind: Integer; fname: string): Boolean;
procedure GR_3DM_Draw(ind: Integer; x, y, z: Double; tex: Integer);

procedure GR_3DM_Primitive_Begin(ind, kind: Integer);
procedure GR_3DM_Vertex(ind: Integer; x, y, z: Real);
procedure GR_3DM_Vertex_Color(ind: Integer; x, y, z: Real; col: TColor; alpha: Real);
procedure GR_3DM_Vertex_Texture(ind: Integer; x, y, z, u, v: Real);
procedure GR_3DM_Vertex_Texture_Color(ind: Integer; x, y, z, u, v: Real; col: TColor; alpha: Real);
procedure GR_3DM_Vertex_N(ind: Integer; x, y, z, nx, ny, nz: Real);
procedure GR_3DM_Vertex_N_Color(ind: Integer; x, y, z, nx, ny, nz: Real; col: TColor; alpha: Real);
procedure GR_3DM_Vertex_N_Texture(ind: Integer; x, y, z, nx, ny, nz, u, v: Real);
procedure GR_3DM_Vertex_N_Texture_Color(ind: Integer; x, y, z, nx, ny, nz, u, v: Real; col: TColor; alpha: Real);
procedure GR_3DM_Primitive_End(ind: Integer);

procedure GR_3DM_Block(ind: Integer; x1, y1, z1, x2, y2, z2, hrepeat, vrepeat: Real);
procedure GR_3DM_Cylinder(ind: Integer; x1, y1, z1, x2, y2, z2, hrepeat, vrepeat: Real; closed: Boolean; steps: Integer);
procedure GR_3DM_Cone(ind: Integer; x1, y1, z1, x2, y2, z2, hrepeat, vrepeat: Real; closed: Boolean; steps: Integer);
procedure GR_3DM_Ellipsoid(ind: Integer; x1, y1, z1, x2, y2, z2, hrepeat, vrepeat: Real; steps: Integer);
procedure GR_3DM_Wall(ind: Integer; x1, y1, z1, x2, y2, z2, hrepeat, vrepeat: Real);
procedure GR_3DM_Floor(ind: Integer; x1, y1, z1, x2, y2, z2, hrepeat, vrepeat: Real);

implementation

uses
  SysUtils, Graphics_3D_GR;

{ C3D_Model }

constructor C3D_Model.Create;
begin
  Clear;
end;

destructor C3D_Model.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure C3D_Model.Clear;
begin
  numb := 0;
  SetLength(entries, 0);
end;

function C3D_Model.LoadFromFile(fname: string): Boolean;
var
  f: TextFile;
  ver, i: Integer;
begin
  Result := False;
  Clear;
  fname := StringReplace(fname, '\', '/', [rfReplaceAll]);
  fname := ExpandFileName(fname);
  try
    AssignFile(f, fname);
    Reset(f);
    ReadLn(f, ver);
    if ver <> 100 then
    begin
      CloseFile(f);
      Exit;
    end;
    ReadLn(f, numb);
    SetLength(entries, numb);
    for i := 0 to numb - 1 do
    begin
      ReadLn(f,
        entries[i].kind,
        entries[i].v1,
        entries[i].v2,
        entries[i].v3,
        entries[i].v4,
        entries[i].v5,
        entries[i].v6,
        entries[i].v7,
        entries[i].v8,
        entries[i].v9,
        entries[i].v10);
    end;
    CloseFile(f);
  except
    Exit;
  end;
  Result := True;
end;

function C3D_Model.SaveToFile(fname: string): Boolean;
var
  f: TextFile;
  i: Integer;
begin
  Result := False;
  fname := StringReplace(fname, '\', '/', [rfReplaceAll]);
  fname := ExpandFileName(fname);
  try
    AssignFile(f, fname);
    Rewrite(f);
    WriteLn(f, 100);
    WriteLn(f, numb);
    for i := 0 to numb - 1 do
    begin
      Write(f, IntToStr(entries[i].kind));
      Write(f, ' ' + FloatToStrF(entries[i].v1, ffFixed, 10, 4));
      Write(f, ' ' + FloatToStrF(entries[i].v2, ffFixed, 10, 4));
      Write(f, ' ' + FloatToStrF(entries[i].v3, ffFixed, 10, 4));
      Write(f, ' ' + FloatToStrF(entries[i].v4, ffFixed, 10, 4));
      Write(f, ' ' + FloatToStrF(entries[i].v5, ffFixed, 10, 4));
      Write(f, ' ' + FloatToStrF(entries[i].v6, ffFixed, 10, 4));
      Write(f, ' ' + FloatToStrF(entries[i].v7, ffFixed, 10, 4));
      Write(f, ' ' + FloatToStrF(entries[i].v8, ffFixed, 10, 4));
      Write(f, ' ' + FloatToStrF(entries[i].v9, ffFixed, 10, 4));
      Write(f, ' ' + FloatToStrF(entries[i].v10, ffFixed, 10, 4));
      WriteLn(f);
    end;
    CloseFile(f);
  except
    Exit;
  end;
  Result := True;
end;

procedure C3D_Model.AddEntry(kind: Integer; v1, v2, v3, v4, v5, v6, v7, v8, v9, v10: Real);
begin
  if Length(entries) <= numb then
    SetLength(entries, numb + 32);
  entries[numb].kind := kind;
  entries[numb].v1 := v1;
  entries[numb].v2 := v2;
  entries[numb].v3 := v3;
  entries[numb].v4 := v4;
  entries[numb].v5 := v5;
  entries[numb].v6 := v6;
  entries[numb].v7 := v7;
  entries[numb].v8 := v8;
  entries[numb].v9 := v9;
  entries[numb].v10 := v10;
  Inc(numb);
end;

procedure C3D_Model.Draw(x, y, z: Double; tex: Integer);
var
  i: Integer;
begin
  for i := 0 to numb - 1 do
  begin
    case entries[i].kind of
      0: GR_3D_Primitive_Begin(Round(entries[i].v1), tex);
      1: GR_3D_Primitive_End;
      { Faithful 1:1 with original YoYo70 binary: case 2 omits + z }
      2: GR_3D_Vertex(entries[i].v1 + x, entries[i].v2 + y, entries[i].v3);
      3: GR_3D_Vertex_Color(entries[i].v1 + x, entries[i].v2 + y, entries[i].v3 + z,
           TColor(Round(entries[i].v4)), entries[i].v5);
      4: GR_3D_Vertex_Texture(entries[i].v1 + x, entries[i].v2 + y, entries[i].v3 + z,
           entries[i].v4, entries[i].v5);
      5: GR_3D_Vertex_Texture_Color(entries[i].v1 + x, entries[i].v2 + y, entries[i].v3 + z,
           entries[i].v4, entries[i].v5, TColor(Round(entries[i].v6)), entries[i].v7);
      6: GR_3D_Vertex_N(entries[i].v1 + x, entries[i].v2 + y, entries[i].v3 + z,
           entries[i].v4, entries[i].v5, entries[i].v6);
      7: GR_3D_Vertex_N_Color(entries[i].v1 + x, entries[i].v2 + y, entries[i].v3 + z,
           entries[i].v4, entries[i].v5, entries[i].v6, TColor(Round(entries[i].v7)), entries[i].v8);
      8: GR_3D_Vertex_N_Texture(entries[i].v1 + x, entries[i].v2 + y, entries[i].v3 + z,
           entries[i].v4, entries[i].v5, entries[i].v6, entries[i].v7, entries[i].v8);
      9: GR_3D_Vertex_N_Texture_Color(entries[i].v1 + x, entries[i].v2 + y, entries[i].v3 + z,
           entries[i].v4, entries[i].v5, entries[i].v6, entries[i].v7, entries[i].v8,
           TColor(Round(entries[i].v9)), entries[i].v10);
      10: GR_3D_Draw_Block(entries[i].v1 + x, entries[i].v2 + y, entries[i].v3 + z,
            entries[i].v4 + x, entries[i].v5 + y, entries[i].v6 + z, tex,
            entries[i].v7, entries[i].v8);
      11: GR_3D_Draw_Cylinder(entries[i].v1 + x, entries[i].v2 + y, entries[i].v3 + z,
            entries[i].v4 + x, entries[i].v5 + y, entries[i].v6 + z, tex,
            entries[i].v7, entries[i].v8, entries[i].v9 >= 0.5, Round(entries[i].v10));
      12: GR_3D_Draw_Cone(entries[i].v1 + x, entries[i].v2 + y, entries[i].v3 + z,
            entries[i].v4 + x, entries[i].v5 + y, entries[i].v6 + z, tex,
            entries[i].v7, entries[i].v8, entries[i].v9 >= 0.5, Round(entries[i].v10));
      13: GR_3D_Draw_Ellipsoid(entries[i].v1 + x, entries[i].v2 + y, entries[i].v3 + z,
            entries[i].v4 + x, entries[i].v5 + y, entries[i].v6 + z, tex,
            entries[i].v7, entries[i].v8, Round(entries[i].v9));
      14: GR_3D_Draw_Wall(entries[i].v1 + x, entries[i].v2 + y, entries[i].v3 + z,
            entries[i].v4 + x, entries[i].v5 + y, entries[i].v6 + z, tex,
            entries[i].v7, entries[i].v8);
      15: GR_3D_Draw_Floor(entries[i].v1 + x, entries[i].v2 + y, entries[i].v3 + z,
            entries[i].v4 + x, entries[i].v5 + y, entries[i].v6 + z, tex,
            entries[i].v7, entries[i].v8);
    end;
  end;
end;

{ Global model management functions }

function GR_3DM_Create: Integer;
var
  i: Integer;
begin
  Result := ModelNumb;
  for i := 0 to ModelNumb - 1 do
    if TheModels[i] = nil then
    begin
      Result := i;
      Break;
    end;
  if Result = ModelNumb then
  begin
    if Length(TheModels) <= ModelNumb then
      SetLength(TheModels, ModelNumb + 16);
    Inc(ModelNumb);
  end;
  TheModels[Result] := C3D_Model.Create;
end;

procedure GR_3DM_Destroy(ind: Integer);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
  begin
    TheModels[ind].Free;
    TheModels[ind] := nil;
  end;
end;

procedure GR_3DM_Clear(ind: Integer);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].Clear;
end;

function GR_3DM_LoadFromFile(ind: Integer; fname: string): Boolean;
begin
  Result := False;
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    Result := TheModels[ind].LoadFromFile(fname);
end;

function GR_3DM_SaveToFile(ind: Integer; fname: string): Boolean;
begin
  Result := False;
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    Result := TheModels[ind].SaveToFile(fname);
end;

procedure GR_3DM_Draw(ind: Integer; x, y, z: Double; tex: Integer);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].Draw(x, y, z, tex);
end;

procedure GR_3DM_Primitive_Begin(ind, kind: Integer);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].AddEntry(0, kind, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);
end;

procedure GR_3DM_Vertex(ind: Integer; x, y, z: Real);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].AddEntry(2, x, y, z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);
end;

procedure GR_3DM_Vertex_Color(ind: Integer; x, y, z: Real; col: TColor; alpha: Real);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].AddEntry(3, x, y, z, col, alpha, 0.0, 0.0, 0.0, 0.0, 0.0);
end;

procedure GR_3DM_Vertex_Texture(ind: Integer; x, y, z, u, v: Real);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].AddEntry(4, x, y, z, u, v, 0.0, 0.0, 0.0, 0.0, 0.0);
end;

procedure GR_3DM_Vertex_Texture_Color(ind: Integer; x, y, z, u, v: Real; col: TColor; alpha: Real);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].AddEntry(5, x, y, z, u, v, col, alpha, 0.0, 0.0, 0.0);
end;

procedure GR_3DM_Vertex_N(ind: Integer; x, y, z, nx, ny, nz: Real);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].AddEntry(6, x, y, z, nx, ny, nz, 0.0, 0.0, 0.0, 0.0);
end;

procedure GR_3DM_Vertex_N_Color(ind: Integer; x, y, z, nx, ny, nz: Real; col: TColor; alpha: Real);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].AddEntry(7, x, y, z, nx, ny, nz, col, alpha, 0.0, 0.0);
end;

procedure GR_3DM_Vertex_N_Texture(ind: Integer; x, y, z, nx, ny, nz, u, v: Real);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].AddEntry(8, x, y, z, nx, ny, nz, u, v, 0.0, 0.0);
end;

procedure GR_3DM_Vertex_N_Texture_Color(ind: Integer; x, y, z, nx, ny, nz, u, v: Real; col: TColor; alpha: Real);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].AddEntry(9, x, y, z, nx, ny, nz, u, v, col, alpha);
end;

procedure GR_3DM_Primitive_End(ind: Integer);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].AddEntry(1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);
end;

procedure GR_3DM_Block(ind: Integer; x1, y1, z1, x2, y2, z2, hrepeat, vrepeat: Real);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].AddEntry(10, x1, y1, z1, x2, y2, z2, hrepeat, vrepeat, 0.0, 0.0);
end;

procedure GR_3DM_Cylinder(ind: Integer; x1, y1, z1, x2, y2, z2, hrepeat, vrepeat: Real; closed: Boolean; steps: Integer);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].AddEntry(11, x1, y1, z1, x2, y2, z2, hrepeat, vrepeat, Ord(closed), steps);
end;

procedure GR_3DM_Cone(ind: Integer; x1, y1, z1, x2, y2, z2, hrepeat, vrepeat: Real; closed: Boolean; steps: Integer);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].AddEntry(12, x1, y1, z1, x2, y2, z2, hrepeat, vrepeat, Ord(closed), steps);
end;

procedure GR_3DM_Ellipsoid(ind: Integer; x1, y1, z1, x2, y2, z2, hrepeat, vrepeat: Real; steps: Integer);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].AddEntry(13, x1, y1, z1, x2, y2, z2, hrepeat, vrepeat, steps, 0.0);
end;

procedure GR_3DM_Wall(ind: Integer; x1, y1, z1, x2, y2, z2, hrepeat, vrepeat: Real);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].AddEntry(14, x1, y1, z1, x2, y2, z2, hrepeat, vrepeat, 0.0, 0.0);
end;

procedure GR_3DM_Floor(ind: Integer; x1, y1, z1, x2, y2, z2, hrepeat, vrepeat: Real);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
    TheModels[ind].AddEntry(15, x1, y1, z1, x2, y2, z2, hrepeat, vrepeat, 0.0, 0.0);
end;

end.
