unit Background_Main;

{$mode delphi}

interface

uses
  SysUtils, Background_Class, Support_Stream;

procedure Background_Init;
function Background_Load(s: CStream): Boolean;
procedure Background_InitTextures;
procedure Background_FreeTextures;
function Background_Exists(ind: Integer): Boolean;
function Background_Name(ind: Integer): string;
function Background_Find(name: string): Integer;
function Background_Data(ind: Integer): CBackground;
function Background_Add(fname: string; removeback, smooth: Boolean): Integer;
function Background_Replace(ind: Integer; fname: string; removeback, smooth: Boolean): Boolean;
function Background_AddBackground(fname: string): Integer;
function Background_ReplaceBackground(ind: Integer; fname: string): Boolean;
function Background_Delete(ind: Integer): Boolean;
function Background_Duplicate(ind: Integer): Integer;
function Background_Assign(ind, source: Integer): Boolean;
function Background_AddEmpty: Integer;

implementation

var
  Items: array of CBackground = nil;
  Names: array of string = nil;
  Number: Integer = 0;

procedure Background_Init;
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

function Background_Load(s: CStream): Boolean;
var
  i: Integer;
  sc: CStream;
begin
  Result := False;
  Background_Init;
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
          Items[i] := CBackground.Create;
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

procedure Background_InitTextures;
var
  i: Integer;
begin
  for i := 0 to Number - 1 do
    if Items[i] <> nil then
      Items[i].InitTexture;
end;

procedure Background_FreeTextures;
var
  i: Integer;
begin
  for i := 0 to Number - 1 do
    if Items[i] <> nil then
      Items[i].FreeTexture;
end;

function Background_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < Number) and (Items[ind] <> nil);
end;

function Background_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  if (ind >= 0) and (ind < Number) and (Items[ind] <> nil) then
    Result := Names[ind];
end;

function Background_Find(name: string): Integer;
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

function Background_Data(ind: Integer): CBackground;
begin
  Result := nil;
  if (ind >= 0) and (ind < Number) then
    Result := Items[ind];
end;

function Background_Add(fname: string; removeback, smooth: Boolean): Integer;
begin
  Result := -1;
  Inc(Number);
  SetLength(Items, Number);
  SetLength(Names, Number);
  Names[Number - 1] := '__newbackground' + IntToStr(Number - 1);
  Items[Number - 1] := CBackground.Create;
  if Items[Number - 1].LoadFromFile(fname, removeback, smooth) then
    Result := Number - 1
  else
  begin
    Items[Number - 1].Free;
    Items[Number - 1] := nil;
    Dec(Number);
  end;
end;

function Background_Replace(ind: Integer; fname: string; removeback, smooth: Boolean): Boolean;
begin
  Result := False;
  if (ind >= 0) and (ind < Number) then
  begin
    if Items[ind] = nil then
      Items[ind] := CBackground.Create;
    Result := Items[ind].LoadFromFile(fname, removeback, smooth);
  end;
end;

function Background_AddBackground(fname: string): Integer;
begin
  Result := -1;
  Inc(Number);
  SetLength(Items, Number);
  SetLength(Names, Number);
  Names[Number - 1] := '__newbackground' + IntToStr(Number - 1);
  Items[Number - 1] := CBackground.Create;
  if Items[Number - 1].LoadFromBackgroundFile(fname) then
    Result := Number - 1
  else
  begin
    Items[Number - 1].Free;
    Items[Number - 1] := nil;
    Dec(Number);
  end;
end;

function Background_ReplaceBackground(ind: Integer; fname: string): Boolean;
begin
  Result := False;
  if (ind >= 0) and (ind < Number) then
  begin
    if Items[ind] = nil then
      Items[ind] := CBackground.Create;
    Result := Items[ind].LoadFromBackgroundFile(fname);
  end;
end;

function Background_Delete(ind: Integer): Boolean;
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

function Background_Duplicate(ind: Integer): Integer;
begin
  Result := -1;
  if (ind >= 0) and (ind < Number) and (Items[ind] <> nil) then
  begin
    Inc(Number);
    SetLength(Items, Number);
    SetLength(Names, Number);
    Names[Number - 1] := '__newbackground' + IntToStr(Number - 1);
    Items[Number - 1] := CBackground.Create;
    Items[Number - 1].Assign(Items[ind]);
    Result := Number - 1;
  end;
end;

function Background_Assign(ind, source: Integer): Boolean;
begin
  Result := False;
  if (source >= 0) and (source < Number) and (Items[source] <> nil) and
     (ind >= 0) and (ind < Number) then
  begin
    if Items[ind] = nil then
      Items[ind] := CBackground.Create;
    Items[ind].Assign(Items[source]);
    Result := True;
  end;
end;

function Background_AddEmpty: Integer;
begin
  Inc(Number);
  SetLength(Items, Number);
  SetLength(Names, Number);
  Names[Number - 1] := '__newbackground' + IntToStr(Number - 1);
  Items[Number - 1] := CBackground.Create;
  Result := Number - 1;
end;

end.
