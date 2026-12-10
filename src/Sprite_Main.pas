unit Sprite_Main;

{$mode delphi}

interface

uses
  SysUtils, Sprite_Class, Support_Stream;

procedure Sprite_Init;
function Sprite_Load(s: CStream): Boolean;
procedure Sprite_InitTextures;
procedure Sprite_FreeTextures;
function Sprite_Exists(ind: Integer): Boolean;
function Sprite_Name(ind: Integer): string;
function Sprite_Find(name: string): Integer;
function Sprite_Data(ind: Integer): CSprite;
function Sprite_Add(fname: string; imgnumb: Integer;
  removeback, smooth: Boolean; xorig, yorig: Integer): Integer;
function Sprite_Replace(ind: Integer; fname: string; imgnumb: Integer;
  removeback, smooth: Boolean; xorig, yorig: Integer): Boolean;
function Sprite_AddSprite(fname: string): Integer;
function Sprite_ReplaceSprite(ind: Integer; fname: string): Boolean;
function Sprite_Delete(ind: Integer): Boolean;
function Sprite_Duplicate(ind: Integer): Integer;
function Sprite_Assign(ind, source: Integer): Boolean;
function Sprite_AddEmpty: Integer;

implementation

var
  Items: array of CSprite = nil;
  Names: array of string = nil;
  Number: Integer = 0;

procedure Sprite_Init;
var
  i: Integer;
begin
  if Items <> nil then
  begin
    for i := 0 to Number - 1 do
      Items[i].Free;
    Items := nil;
    Names := nil;
    Number := 0;
  end;
end;

function Sprite_Load(s: CStream): Boolean;
var
  i: Integer;
  sc: CStream;
begin
  Result := False;
  Sprite_Init;
  if s.ReadInteger = 800 then
  begin
    Number := s.ReadInteger;
    SetLength(Items, Number);
    SetLength(Names, Number);
    for i := 0 to Number - 1 do
    begin
      sc := s.ReadStreamC;
      try
        Items[i] := nil;
        Names[i] := '';
        if sc.ReadBoolean then
        begin
          Names[i] := sc.ReadString;
          Items[i] := CSprite.Create;
          if not Items[i].LoadFromStream(sc) then
            Exit;
        end;
      finally
        sc.Free;
      end;
    end;
    Result := True;
  end;
end;

procedure Sprite_InitTextures;
var
  i: Integer;
begin
  for i := 0 to Number - 1 do
    if Items[i] <> nil then
      Items[i].InitTexture;
end;

procedure Sprite_FreeTextures;
var
  i: Integer;
begin
  for i := 0 to Number - 1 do
    if Items[i] <> nil then
      Items[i].FreeTexture;
end;

function Sprite_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < Number) and (Items[ind] <> nil);
end;

function Sprite_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  if (ind >= 0) and (ind < Number) and (Items[ind] <> nil) then
    Result := Names[ind];
end;

function Sprite_Find(name: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to Number - 1 do
  begin
    if (Items[i] <> nil) and (Names[i] = name) then
    begin
      Result := i;
      Exit;
    end;
  end;
end;

function Sprite_Data(ind: Integer): CSprite;
begin
  Result := nil;
  if (ind >= 0) and (ind < Number) then
    Result := Items[ind];
end;

function Sprite_Add(fname: string; imgnumb: Integer;
  removeback, smooth: Boolean; xorig, yorig: Integer): Integer;
begin
  Result := -1;
  Inc(Number);
  SetLength(Items, Number);
  SetLength(Names, Number);
  Names[Number - 1] := '__newsprite' + IntToStr(Number - 1);
  Items[Number - 1] := CSprite.Create;
  if Items[Number - 1].LoadFromFile(fname, imgnumb, removeback, smooth, xorig, yorig) then
    Result := Number - 1
  else
  begin
    Items[Number - 1].Free;
    Items[Number - 1] := nil;
    Dec(Number);
  end;
end;

function Sprite_Replace(ind: Integer; fname: string; imgnumb: Integer;
  removeback, smooth: Boolean; xorig, yorig: Integer): Boolean;
begin
  Result := False;
  if (ind >= 0) and (ind < Number) then
  begin
    if Items[ind] = nil then
      Items[ind] := CSprite.Create;
    Result := Items[ind].LoadFromFile(fname, imgnumb, removeback, smooth, xorig, yorig);
  end;
end;

function Sprite_AddSprite(fname: string): Integer;
begin
  Result := -1;
  Inc(Number);
  SetLength(Items, Number);
  SetLength(Names, Number);
  Names[Number - 1] := '__newsprite' + IntToStr(Number - 1);
  Items[Number - 1] := CSprite.Create;
  if Items[Number - 1].LoadFromSpriteFile(fname) then
    Result := Number - 1
  else
  begin
    Items[Number - 1].Free;
    Items[Number - 1] := nil;
    Dec(Number);
  end;
end;

function Sprite_ReplaceSprite(ind: Integer; fname: string): Boolean;
begin
  Result := False;
  if (ind >= 0) and (ind < Number) then
  begin
    if Items[ind] = nil then
      Items[ind] := CSprite.Create;
    Result := Items[ind].LoadFromSpriteFile(fname);
  end;
end;

function Sprite_Delete(ind: Integer): Boolean;
begin
  Result := False;
  if (ind >= 0) and (ind < Number) and (Items[ind] <> nil) then
  begin
    Items[ind].Free;
    Items[ind] := nil;
    Names[ind] := '';
    Result := True;
  end;
end;

function Sprite_Duplicate(ind: Integer): Integer;
begin
  Result := -1;
  if (ind >= 0) and (ind < Number) and (Items[ind] <> nil) then
  begin
    Inc(Number);
    SetLength(Items, Number);
    SetLength(Names, Number);
    Names[Number - 1] := '__newsprite' + IntToStr(Number - 1);
    Items[Number - 1] := CSprite.Create;
    Items[Number - 1].Assign(Items[ind]);
    Result := Number - 1;
  end;
end;

function Sprite_Assign(ind, source: Integer): Boolean;
begin
  Result := False;
  if (source >= 0) and (source < Number) and (Items[source] <> nil) and
     (ind >= 0) and (ind < Number) then
  begin
    if Items[ind] = nil then
      Items[ind] := CSprite.Create;
    Items[ind].Assign(Items[source]);
    Result := True;
  end;
end;

function Sprite_AddEmpty: Integer;
begin
  Inc(Number);
  SetLength(Items, Number);
  SetLength(Names, Number);
  Names[Number - 1] := '__newsprite' + IntToStr(Number - 1);
  Items[Number - 1] := CSprite.Create;
  Result := Number - 1;
end;

end.
