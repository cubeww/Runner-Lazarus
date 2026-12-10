unit DataNew_Main;

{$mode delphi}

interface

uses
  SysUtils, DataNew_Class, Support_Stream;

procedure DataFile_Init;
function DataFile_Load(s: CStream): Boolean;
function DataFile_Find(fname: string): Integer;
function DataFile_Data(ind: Integer): CDataFile;
function DataFile_Prepare: Boolean;
function DataFile_Remove: Boolean;

implementation

var
  Items: array of CDataFile;
  Number: Integer = 0;

procedure DataFile_Init;
var
  i: Integer;
begin
  if Items <> nil then
  begin
    for i := 0 to Number - 1 do
      Items[i].Free;
    SetLength(Items, 0);
    Number := 0;
  end;
end;

function DataFile_Load(s: CStream): Boolean;
var
  i: Integer;
  sc: CStream;
begin
  Result := False;
  DataFile_Init;
  if s.ReadInteger = 800 then
  begin
    Number := s.ReadInteger;
    SetLength(Items, Number);
    for i := 0 to Number - 1 do
    begin
      sc := s.ReadStreamC;
      try
        Items[i] := CDataFile.Create;
        if not Items[i].LoadFromStream(sc) then
          Exit;
      finally
        sc.Free;
      end;
    end;
    Result := True;
  end;
end;

function DataFile_Find(fname: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to Number - 1 do
  begin
    if (Items[i] <> nil) and (Items[i].fname = fname) then
    begin
      Result := i;
      Exit;
    end;
  end;
end;

function DataFile_Data(ind: Integer): CDataFile;
begin
  Result := nil;
  if (ind >= 0) and (ind < Number) then
    Result := Items[ind];
end;

function DataFile_Prepare: Boolean;
var
  i: Integer;
begin
  for i := 0 to Number - 1 do
    if Items[i] <> nil then
      Items[i].Prepare;
  Result := True;
end;

function DataFile_Remove: Boolean;
var
  i: Integer;
begin
  for i := 0 to Number - 1 do
    if Items[i] <> nil then
      Items[i].Remove;
  Result := True;
end;

end.
