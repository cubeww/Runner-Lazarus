unit Object_Main;

{$mode delphi}

interface

uses
  SysUtils, Object_Class, Support_Stream;

procedure Object_Init;
function Object_Load(s: CStream): Boolean;
function Object_Prepare: Boolean;
function Object_Number: Integer;
function Object_Exists(ind: Integer): Boolean;
function Object_Name(ind: Integer): string;
function Object_Find(name: string): Integer;
function Object_Data(ind: Integer): CObject;
function Object_Add: Integer;
function Object_Delete(ind: Integer): Boolean;

implementation

uses
  Run_Global, logger;

var
  Items: array of CObject;
  Names: array of string;
  Number: Integer = 0;

procedure Object_Init;
var
  i: Integer;
begin
  if Items <> nil then
  begin
    for i := 0 to Number - 1 do
      Items[i].Free;
    SetLength(Items, 0);
    SetLength(Names, 0);
    Number := 0;
  end;
end;

function Object_Load(s: CStream): Boolean;
var
  i: Integer;
  sc: CStream;
begin
  Result := False;
  Object_Init;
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
          Items[i] := CObject.Create;
          if not Items[i].LoadFromStream(sc) then
          begin
            Log.LogError('UNABLE to Load : ' + Names[i], 'Object_Load');
            Exit;
          end;
        end;
      finally
        sc.Free;
      end;
    end;
    Result := True;
  end;
end;

function Object_Prepare: Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to Number - 1 do
  begin
    if Items[i] <> nil then
    begin
      Current_Object := i;
      if not Items[i].Compile then
        Exit;
    end;
  end;
  Result := True;
end;

function Object_Number: Integer;
begin
  Result := Number;
end;

function Object_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < Number) and (Items[ind] <> nil);
end;

function Object_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  if (ind >= 0) and (ind < Number) and (Items[ind] <> nil) then
    Result := Names[ind];
end;

function Object_Find(name: string): Integer;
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

function Object_Data(ind: Integer): CObject;
begin
  Result := nil;
  if (ind >= 0) and (ind < Number) then
    Result := Items[ind];
end;

function Object_Add: Integer;
begin
  Inc(Number);
  SetLength(Items, Number);
  SetLength(Names, Number);
  Names[Number - 1] := '__newobject' + IntToStr(Number - 1);
  Items[Number - 1] := CObject.Create;
  Result := Number - 1;
end;

function Object_Delete(ind: Integer): Boolean;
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

end.
