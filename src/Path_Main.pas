unit Path_Main;

{$mode delphi}

interface

uses
  SysUtils, Path_Class, Support_Stream;

procedure Path_Init;
function Path_Load(str: CStream): Boolean;
function Path_Exists(ind: Integer): Boolean;
function Path_Name(ind: Integer): string;
function Path_Find(name: string): Integer;
function Path_Data(ind: Integer): CPath;
function Path_Add: Integer;
function Path_Delete(ind: Integer): Boolean;
function Path_Duplicate(ind: Integer): Integer;
function Path_Assign(ind, src: Integer): Boolean;

implementation

var
  Items: array of CPath = nil;
  Names: array of string = nil;
  Number: Integer = 0;

procedure Path_Init;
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

function Path_Load(str: CStream): Boolean;
var
  i: Integer;
  sc: CStream;
begin
  Result := False;
  Path_Init;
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
          Items[i] := CPath.Create;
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

function Path_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < Number) and (Items[ind] <> nil);
end;

function Path_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  if (ind >= 0) and (ind < Number) and (Items[ind] <> nil) then
    Result := Names[ind];
end;

function Path_Find(name: string): Integer;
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

function Path_Data(ind: Integer): CPath;
begin
  Result := nil;
  if (ind >= 0) and (ind < Number) then
    Result := Items[ind];
end;

function Path_Add: Integer;
begin
  Inc(Number);
  SetLength(Items, Number);
  SetLength(Names, Number);
  Names[Number - 1] := '__newpath' + IntToStr(Number - 1);
  Items[Number - 1] := CPath.Create;
  Result := Number - 1;
end;

function Path_Delete(ind: Integer): Boolean;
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

function Path_Duplicate(ind: Integer): Integer;
begin
  Result := -1;
  if (ind >= 0) and (ind < Number) and (Items[ind] <> nil) then
  begin
    Inc(Number);
    SetLength(Items, Number);
    SetLength(Names, Number);
    Names[Number - 1] := '__newpath' + IntToStr(Number - 1);
    Items[Number - 1] := CPath.Create;
    Items[Number - 1].Assign(Items[ind]);
    Result := Number - 1;
  end;
end;

function Path_Assign(ind, src: Integer): Boolean;
begin
  Result := False;
  if (src >= 0) and (src < Number) and (Items[src] <> nil) and (ind >= 0) and (ind < Number) then
  begin
    if Items[ind] = nil then
      Items[ind] := CPath.Create;
    Items[ind].Assign(Items[src]);
    Result := True;
  end;
end;

end.
