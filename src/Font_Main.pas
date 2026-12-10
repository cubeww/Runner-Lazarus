unit Font_Main;

{$mode delphi}

interface

uses
  SysUtils, Font_Class, Support_Stream;

procedure Font_Init;
function Font_Load(str: CStream): Boolean;
function Font_Exists(ind: Integer): Boolean;
function Font_Name(ind: Integer): string;
function Font_Find(name: string): Integer;
function Font_Data(ind: Integer): CFont;
function Font_Add(name: string; size: Integer; bold, italic: Boolean; first, last: Integer): Integer;
function Font_AddSprite(spr, first: Integer; prop: Boolean; sep: Integer): Integer;
function Font_Replace(ind: Integer; name: string; size: Integer; bold, italic: Boolean; first, last: Integer): Boolean;
function Font_ReplaceSprite(ind, spr, first: Integer; prop: Boolean; sep: Integer): Boolean;
function Font_Delete(ind: Integer): Boolean;
procedure Font_InitTextures;
procedure Font_FreeTextures;

implementation

var
  Items: array of CFont = nil;
  Names: array of string = nil;
  Number: Integer = 0;

procedure Font_Init;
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

function Font_Load(str: CStream): Boolean;
var
  i: Integer;
  sc: CStream;
begin
  Result := False;
  Font_Init;
  if str.ReadInteger = 800 then
  begin
    Number := str.ReadInteger;
    SetLength(Items, Number);
    SetLength(Names, Number);
    for i := 0 to Number - 1 do
    begin
      sc := str.ReadStreamC;
      try
        Items[i] := nil;
        Names[i] := '';
        if sc.ReadBoolean then
        begin
          Names[i] := sc.ReadString;
          Items[i] := CFont.Create;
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

function Font_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < Number) and (Items[ind] <> nil);
end;

function Font_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  if (ind >= 0) and (ind < Number) and (Items[ind] <> nil) then
    Result := Names[ind];
end;

function Font_Find(name: string): Integer;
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

function Font_Data(ind: Integer): CFont;
begin
  Result := nil;
  if (ind >= 0) and (ind < Number) then
    Result := Items[ind];
end;

function Font_Add(name: string; size: Integer; bold, italic: Boolean; first, last: Integer): Integer;
begin
  if Length(Items) = Number then
  begin
    SetLength(Items, Number + 5);
    SetLength(Names, Number + 5);
  end;
  Inc(Number);
  Items[Number - 1] := CFont.CreateFont(name, size, bold, italic, first, last);
  Names[Number - 1] := '__newfont' + IntToStr(Number - 1);
  Result := Number - 1;
end;

function Font_AddSprite(spr, first: Integer; prop: Boolean; sep: Integer): Integer;
begin
  if Length(Items) = Number then
  begin
    SetLength(Items, Number + 5);
    SetLength(Names, Number + 5);
  end;
  Inc(Number);
  Items[Number - 1] := CFont.CreateFromSprite(spr, first, prop, sep);
  Names[Number - 1] := '__newfont' + IntToStr(Number - 1);
  Result := Number - 1;
end;

function Font_Replace(ind: Integer; name: string; size: Integer; bold, italic: Boolean; first, last: Integer): Boolean;
var
  f: CFont;
begin
  Result := False;
  if (ind >= 0) and (ind < Number) then
  begin
    f := CFont.CreateFont(name, size, bold, italic, first, last);
    if Items[ind] <> nil then
      Items[ind].Free;
    Items[ind] := f;
    Result := True;
  end;
end;

function Font_ReplaceSprite(ind, spr, first: Integer; prop: Boolean; sep: Integer): Boolean;
var
  f: CFont;
begin
  Result := False;
  if (ind >= 0) and (ind < Number) then
  begin
    f := CFont.CreateFromSprite(spr, first, prop, sep);
    if Items[ind] <> nil then
      Items[ind].Free;
    Items[ind] := f;
    Result := True;
  end;
end;

function Font_Delete(ind: Integer): Boolean;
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

procedure Font_InitTextures;
var
  i: Integer;
begin
  for i := 0 to Number - 1 do
    if Items[i] <> nil then
      Items[i].InitTexture;
end;

procedure Font_FreeTextures;
var
  i: Integer;
begin
  for i := 0 to Number - 1 do
    if Items[i] <> nil then
      Items[i].FreeTexture;
end;

end.
