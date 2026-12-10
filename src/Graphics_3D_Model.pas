unit Graphics_3D_Model;

{$mode delphi}
{$pointermath on}

interface

uses
  Graphics, Direct3D8, Graphics_3D;

type
  PVBNode = ^TVBNode;
  TVBNode = record
    next: PVBNode;
    vertCount: Integer;
    vb: IDirect3DVertexBuffer8;
  end;

  CGraphicsRecorder = class
  private
    fTris: array of D3DVertex;
    fTriCount: Integer;
    fLines: array of D3DVertex;
    fLineCount: Integer;
    fPoints: array of D3DVertex;
    fPointCount: Integer;
    fColour: LongWord;
    fTriVBs: PVBNode;
    fLineVBs: PVBNode;
    fPointVBs: PVBNode;
    procedure FreeVBList(var head: PVBNode);
    function BuildVBList(verts: PD3DVertex; count: Integer): PVBNode;
  public
    constructor Create;
    destructor Destroy; override;
    procedure RecordPrimitive(primType: Integer; count: Integer; verts: PD3DVertex);
    procedure SetColour(col: LongWord);
    function GetColour: LongWord;
    procedure ChangeColour(col: LongWord);
    procedure Draw(tex: Integer; x, y, z: Single);
  end;

  R3D_Entry = packed record
    kind: Integer;
    v1, v2, v3, v4, v5, v6, v7, v8, v9, v10: Real;
  end;

  C3D_Model = class
  public
    numb: Integer;
    entries: array of R3D_Entry;
    recorder: CGraphicsRecorder;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function LoadFromFile(fname: string): Boolean;
    function SaveToFile(fname: string): Boolean;
    procedure AddEntry(kind: Integer; v1, v2, v3, v4, v5, v6, v7, v8, v9, v10: Real);
    procedure BuildRecorder;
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
  Windows, SysUtils, Graphics_Direct3D, Graphics_Texture, Graphics_Draw;

{ CGraphicsRecorder }

constructor CGraphicsRecorder.Create;
begin
  inherited Create;
  fTriCount := 0;
  fLineCount := 0;
  fPointCount := 0;
  fColour := $FFFFFFFE;
  fTriVBs := nil;
  fLineVBs := nil;
  fPointVBs := nil;
end;

destructor CGraphicsRecorder.Destroy;
begin
  FreeVBList(fTriVBs);
  FreeVBList(fLineVBs);
  FreeVBList(fPointVBs);
  SetLength(fTris, 0);
  SetLength(fLines, 0);
  SetLength(fPoints, 0);
  inherited Destroy;
end;

procedure CGraphicsRecorder.FreeVBList(var head: PVBNode);
var
  cur, nxt: PVBNode;
begin
  cur := head;
  while cur <> nil do
  begin
    nxt := cur^.next;
    cur^.vb := nil;
    Dispose(cur);
    cur := nxt;
  end;
  head := nil;
end;

function CGraphicsRecorder.BuildVBList(verts: PD3DVertex; count: Integer): PVBNode;
var
  head, tail, node: PVBNode;
  rem, chunk, maxVerts: Integer;
  pData: Pointer;
  src: PByte;
begin
  Result := nil;
  if (GR_D3D_Device = nil) or (verts = nil) or (count <= 0) then Exit;
  maxVerts := Integer(GR_D3D_MaxPrimitiveCount) * 3;
  if maxVerts < 3000 then maxVerts := 3000;
  head := nil;
  tail := nil;
  rem := count;
  src := PByte(verts);
  while rem > 0 do
  begin
    chunk := rem;
    if chunk > maxVerts then chunk := maxVerts;
    New(node);
    node^.next := nil;
    node^.vertCount := chunk;
    node^.vb := nil;
    if Failed(GR_D3D_Device.CreateVertexBuffer(UINT(chunk * SizeOf(D3DVertex)),
      D3DUSAGE_WRITEONLY, D3DFVF_3DVERTEX, D3DPOOL_MANAGED, node^.vb)) then
    begin
      Dispose(node);
      FreeVBList(head);
      Exit;
    end;
    pData := nil;
    if Failed(node^.vb.Lock(0, UINT(chunk * SizeOf(D3DVertex)), pData, D3DLOCK_DISCARD)) or (pData = nil) then
    begin
      node^.vb := nil;
      Dispose(node);
      FreeVBList(head);
      Exit;
    end;
    Move(src^, pData^, chunk * SizeOf(D3DVertex));
    node^.vb.Unlock;
    if head = nil then head := node else tail^.next := node;
    tail := node;
    Inc(src, chunk * SizeOf(D3DVertex));
    Dec(rem, chunk);
  end;
  Result := head;
end;

procedure CGraphicsRecorder.RecordPrimitive(primType: Integer; count: Integer; verts: PD3DVertex);
var
  i, base, need, cap: Integer;
  flip: Boolean;
begin
  if (verts = nil) or (count <= 0) then Exit;
  case primType of
    D3DPT_POINTLIST:
      begin
        need := fPointCount + count;
        if Length(fPoints) < need then
        begin
          cap := Length(fPoints);
          if cap = 0 then cap := count;
          while cap < need do cap := cap * 2;
          SetLength(fPoints, cap);
        end;
        Move(verts^, fPoints[fPointCount], count * SizeOf(D3DVertex));
        Inc(fPointCount, count);
      end;
    D3DPT_LINELIST:
      begin
        need := fLineCount + count;
        if Length(fLines) < need then
        begin
          cap := Length(fLines);
          if cap = 0 then cap := count;
          while cap < need do cap := cap * 2;
          SetLength(fLines, cap);
        end;
        Move(verts^, fLines[fLineCount], count * SizeOf(D3DVertex));
        Inc(fLineCount, count);
      end;
    D3DPT_LINESTRIP:
      if count >= 2 then
      begin
        base := fLineCount;
        need := fLineCount + 2 * (count - 1);
        if Length(fLines) < need then
        begin
          cap := Length(fLines);
          if cap = 0 then cap := need;
          while cap < need do cap := cap * 2;
          SetLength(fLines, cap);
        end;
        for i := 0 to count - 2 do
        begin
          fLines[base + i * 2] := verts[i];
          fLines[base + i * 2 + 1] := verts[i + 1];
        end;
        fLineCount := need;
      end;
    D3DPT_TRIANGLELIST:
      begin
        need := fTriCount + count;
        if Length(fTris) < need then
        begin
          cap := Length(fTris);
          if cap = 0 then cap := count;
          while cap < need do cap := cap * 2;
          SetLength(fTris, cap);
        end;
        Move(verts^, fTris[fTriCount], count * SizeOf(D3DVertex));
        Inc(fTriCount, count);
      end;
    D3DPT_TRIANGLESTRIP:
      if count >= 3 then
      begin
        base := fTriCount;
        need := fTriCount + 3 * (count - 2);
        if Length(fTris) < need then
        begin
          cap := Length(fTris);
          if cap = 0 then cap := need;
          while cap < need do cap := cap * 2;
          SetLength(fTris, cap);
        end;
        flip := False;
        for i := 0 to count - 3 do
        begin
          if flip then
          begin
            fTris[base + i * 3] := verts[i + 1];
            fTris[base + i * 3 + 1] := verts[i];
            fTris[base + i * 3 + 2] := verts[i + 2];
          end
          else
          begin
            fTris[base + i * 3] := verts[i];
            fTris[base + i * 3 + 1] := verts[i + 1];
            fTris[base + i * 3 + 2] := verts[i + 2];
          end;
          flip := not flip;
        end;
        fTriCount := need;
      end;
    D3DPT_TRIANGLEFAN:
      if count >= 3 then
      begin
        base := fTriCount;
        need := fTriCount + 3 * (count - 2);
        if Length(fTris) < need then
        begin
          cap := Length(fTris);
          if cap = 0 then cap := need;
          while cap < need do cap := cap * 2;
          SetLength(fTris, cap);
        end;
        for i := 0 to count - 3 do
        begin
          fTris[base + i * 3] := verts[0];
          fTris[base + i * 3 + 1] := verts[i + 1];
          fTris[base + i * 3 + 2] := verts[i + 2];
        end;
        fTriCount := need;
      end;
  end;
end;

procedure CGraphicsRecorder.SetColour(col: LongWord);
begin
  fColour := col and $FFFFFFFE;
end;

function CGraphicsRecorder.GetColour: LongWord;
begin
  Result := fColour;
end;

procedure CGraphicsRecorder.ChangeColour(col: LongWord);
var
  newCol: LongWord;
  i: Integer;
begin
  if (fColour and 1) = 1 then Exit;
  newCol := col and $FFFFFFFE;
  if newCol = fColour then Exit;
  for i := 0 to fTriCount - 1 do
    if fTris[i].col = fColour then
      fTris[i].col := newCol;
  for i := 0 to fLineCount - 1 do
    if fLines[i].col = fColour then
      fLines[i].col := newCol;
  for i := 0 to fPointCount - 1 do
    if fPoints[i].col = fColour then
      fPoints[i].col := newCol;
  FreeVBList(fTriVBs);
  FreeVBList(fLineVBs);
  FreeVBList(fPointVBs);
  SetColour(newCol);
end;

procedure CGraphicsRecorder.Draw(tex: Integer; x, y, z: Single);
var
  oldWorld, transMat, newWorld: TD3DMatrix;
  node: PVBNode;
begin
  if GR_D3D_Device = nil then Exit;
  D3DXMatrixIdentity(oldWorld);
  GR_D3D_Device.GetTransform(D3DTS_WORLD, oldWorld);
  D3DXMatrixTranslation(transMat, x, y, z);
  D3DXMatrixMultiply(newWorld, transMat, oldWorld);
  GR_D3D_Device.SetTransform(D3DTS_WORLD, newWorld);
  GR_Texture_Set(tex);
  GR_D3D_Device.SetVertexShader(D3DFVF_3DVERTEX);

  if fTriCount > 0 then
  begin
    if fTriVBs = nil then
    begin
      SetLength(fTris, fTriCount);
      fTriVBs := BuildVBList(@fTris[0], fTriCount);
    end;
    node := fTriVBs;
    while node <> nil do
    begin
      GR_D3D_Device.SetStreamSource(0, node^.vb, SizeOf(D3DVertex));
      GR_D3D_Device.DrawPrimitive(D3DPT_TRIANGLELIST, 0, DWORD(node^.vertCount div 3));
      node := node^.next;
    end;
  end;

  if fLineCount > 0 then
  begin
    if fLineVBs = nil then
      fLineVBs := BuildVBList(@fLines[0], fLineCount);
    node := fLineVBs;
    while node <> nil do
    begin
      GR_D3D_Device.SetStreamSource(0, node^.vb, SizeOf(D3DVertex));
      GR_D3D_Device.DrawPrimitive(D3DPT_LINELIST, 0, DWORD(node^.vertCount div 2));
      node := node^.next;
    end;
  end;

  if fPointCount > 0 then
  begin
    if fPointVBs = nil then
      fPointVBs := BuildVBList(@fPoints[0], fPointCount);
    node := fPointVBs;
    while node <> nil do
    begin
      GR_D3D_Device.SetStreamSource(0, node^.vb, SizeOf(D3DVertex));
      GR_D3D_Device.DrawPrimitive(D3DPT_POINTLIST, 0, DWORD(node^.vertCount));
      node := node^.next;
    end;
  end;

  GR_Texture_Set(-1);
  GR_D3D_Device.SetTransform(D3DTS_WORLD, oldWorld);
end;

{ C3D_Model }

constructor C3D_Model.Create;
begin
  inherited Create;
  recorder := nil;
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
  FreeAndNil(recorder);
end;

function C3D_Model.LoadFromFile(fname: string): Boolean;
var
  f: TextFile;
  ver, i: Integer;
begin
  Result := False;
  Clear;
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
  FreeAndNil(recorder);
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

procedure C3D_Model.BuildRecorder;
var
  i: Integer;
  oldProc: T3DRecorderCallback;
begin
  FreeAndNil(recorder);
  recorder := CGraphicsRecorder.Create;
  recorder.SetColour(GR_Draw_Get_D3DColor);
  oldProc := GR_3D_RecorderProc;
  GR_3D_RecorderProc := recorder.RecordPrimitive;
  try
    for i := 0 to numb - 1 do
    begin
      case entries[i].kind of
        0: GR_3D_Primitive_Begin(Round(entries[i].v1), -1);
        1: GR_3D_Primitive_End;
        2: GR_3D_Vertex(entries[i].v1, entries[i].v2, entries[i].v3);
        3: GR_3D_Vertex_Color(entries[i].v1, entries[i].v2, entries[i].v3,
             TColor(Round(entries[i].v4)), entries[i].v5);
        4: GR_3D_Vertex_Texture(entries[i].v1, entries[i].v2, entries[i].v3,
             entries[i].v4, entries[i].v5);
        5: GR_3D_Vertex_Texture_Color(entries[i].v1, entries[i].v2, entries[i].v3,
             entries[i].v4, entries[i].v5, TColor(Round(entries[i].v6)), entries[i].v7);
        6: GR_3D_Vertex_N(entries[i].v1, entries[i].v2, entries[i].v3,
             entries[i].v4, entries[i].v5, entries[i].v6);
        7: GR_3D_Vertex_N_Color(entries[i].v1, entries[i].v2, entries[i].v3,
             entries[i].v4, entries[i].v5, entries[i].v6, TColor(Round(entries[i].v7)), entries[i].v8);
        8: GR_3D_Vertex_N_Texture(entries[i].v1, entries[i].v2, entries[i].v3,
             entries[i].v4, entries[i].v5, entries[i].v6, entries[i].v7, entries[i].v8);
        9: GR_3D_Vertex_N_Texture_Color(entries[i].v1, entries[i].v2, entries[i].v3,
             entries[i].v4, entries[i].v5, entries[i].v6, entries[i].v7, entries[i].v8,
             TColor(Round(entries[i].v9)), entries[i].v10);
        10: GR_3D_Draw_Block(entries[i].v1, entries[i].v2, entries[i].v3,
              entries[i].v4, entries[i].v5, entries[i].v6, -1,
              entries[i].v7, entries[i].v8);
        11: GR_3D_Draw_Cylinder(entries[i].v1, entries[i].v2, entries[i].v3,
              entries[i].v4, entries[i].v5, entries[i].v6, -1,
              entries[i].v7, entries[i].v8, entries[i].v9 >= 0.5, Round(entries[i].v10));
        12: GR_3D_Draw_Cone(entries[i].v1, entries[i].v2, entries[i].v3,
              entries[i].v4, entries[i].v5, entries[i].v6, -1,
              entries[i].v7, entries[i].v8, entries[i].v9 >= 0.5, Round(entries[i].v10));
        13: GR_3D_Draw_Ellipsoid(entries[i].v1, entries[i].v2, entries[i].v3,
              entries[i].v4, entries[i].v5, entries[i].v6, -1,
              entries[i].v7, entries[i].v8, Round(entries[i].v9));
        14: GR_3D_Draw_Wall(entries[i].v1, entries[i].v2, entries[i].v3,
              entries[i].v4, entries[i].v5, entries[i].v6, -1,
              entries[i].v7, entries[i].v8);
        15: GR_3D_Draw_Floor(entries[i].v1, entries[i].v2, entries[i].v3,
              entries[i].v4, entries[i].v5, entries[i].v6, -1,
              entries[i].v7, entries[i].v8);
      end;
    end;
  finally
    GR_3D_RecorderProc := oldProc;
  end;
end;

procedure C3D_Model.Draw(x, y, z: Double; tex: Integer);
begin
  if numb <= 0 then Exit;
  if recorder = nil then
    BuildRecorder
  else if (GR_Draw_Get_D3DColor and $FFFFFFFE) <> recorder.GetColour then
    recorder.ChangeColour(GR_Draw_Get_D3DColor);
  recorder.Draw(tex, x, y, z);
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
  begin
    if closed then
      TheModels[ind].AddEntry(11, x1, y1, z1, x2, y2, z2, hrepeat, vrepeat, 1.0, steps)
    else
      TheModels[ind].AddEntry(11, x1, y1, z1, x2, y2, z2, hrepeat, vrepeat, 0.0, steps);
  end;
end;

procedure GR_3DM_Cone(ind: Integer; x1, y1, z1, x2, y2, z2, hrepeat, vrepeat: Real; closed: Boolean; steps: Integer);
begin
  if (ind >= 0) and (ind < ModelNumb) and (TheModels[ind] <> nil) then
  begin
    if closed then
      TheModels[ind].AddEntry(12, x1, y1, z1, x2, y2, z2, hrepeat, vrepeat, 1.0, steps)
    else
      TheModels[ind].AddEntry(12, x1, y1, z1, x2, y2, z2, hrepeat, vrepeat, 0.0, steps);
  end;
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
