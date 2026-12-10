unit Room_Main;

{$mode delphi}

interface

uses
  SysUtils, Room_Class, Support_Stream;

procedure Room_Init;
function Room_Load(s: CStream): Boolean;
function Room_Number: Integer;
function Room_Exists(ind: Integer): Boolean;
function Room_Name(ind: Integer): string;
function Room_Find(name: string): Integer;
function Room_Data(ind: Integer): CRoom;
function Room_Add: Integer;
function Room_Duplicate(ind: Integer): Integer;
function Room_Assign(ind, src: Integer): Boolean;
function Room_LoadOrder(s: CStream): Boolean;
function Room_First: Integer;
function Room_Last: Integer;
function Room_Previous(ind: Integer): Integer;
function Room_Next(ind: Integer): Integer;

implementation

var
  Items: array of CRoom;
  Names: array of string;
  Number: Integer = 0;
  RoomNumb: Integer = 0;
  RoomList: array of Integer;

procedure Room_Init;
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

function Room_Load(s: CStream): Boolean;
var
  i: Integer;
  sc: CStream;
begin
  Result := False;
  Room_Init;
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
          Items[i] := CRoom.Create;
          if not Items[i].LoadFromStream(sc) then
            Exit;
        end;
      finally
        sc.Free;
      end;
    end;
    Room_MaxId := s.ReadInteger;
    Room_MaxTileId := s.ReadInteger;
    Result := True;
  end;
end;

function Room_Number: Integer;
begin
  Result := Number;
end;

function Room_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < Number) and (Items[ind] <> nil);
end;

function Room_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  if (ind >= 0) and (ind < Number) and (Items[ind] <> nil) then
    Result := Names[ind];
end;

function Room_Find(name: string): Integer;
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

function Room_Data(ind: Integer): CRoom;
begin
  Result := nil;
  if (ind >= 0) and (ind < Number) then
    Result := Items[ind];
end;

function Room_Add: Integer;
begin
  Inc(Number);
  SetLength(Items, Number);
  SetLength(Names, Number);
  Names[Number - 1] := '__newroom' + IntToStr(Number - 1);
  Items[Number - 1] := CRoom.Create;
  Result := Number - 1;
end;

function Room_Duplicate(ind: Integer): Integer;
begin
  Result := -1;
  if (ind >= 0) and (ind < Number) and (Items[ind] <> nil) then
  begin
    Inc(Number);
    SetLength(Items, Number);
    SetLength(Names, Number);
    Names[Number - 1] := '__newroom' + IntToStr(Number - 1);
    Items[Number - 1] := CRoom.Create;
    Items[Number - 1].Assign(Items[ind]);
    Result := Number - 1;
  end;
end;

function Room_Assign(ind, src: Integer): Boolean;
begin
  Result := False;
  if (src >= 0) and (src < Number) and
     ((Items[src] <> nil) or ((ind >= 0) and (ind < Number))) then
  begin
    if Items[ind] = nil then
      Items[ind] := CRoom.Create;
    Items[ind].Assign(Items[src]);
    Result := True;
  end;
end;

function Room_LoadOrder(s: CStream): Boolean;
var
  i: Integer;
begin
  Result := False;
  if s.ReadInteger = 700 then
  begin
    RoomNumb := s.ReadInteger;
    if RoomNumb > 0 then
    begin
      SetLength(RoomList, RoomNumb);
      for i := 0 to RoomNumb - 1 do
        RoomList[i] := s.ReadInteger;
      Result := True;
    end;
  end;
end;

function Room_First: Integer;
begin
  Result := RoomList[0];
end;

function Room_Last: Integer;
begin
  Result := RoomList[RoomNumb - 1];
end;

function Room_Previous(ind: Integer): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 1 to RoomNumb - 1 do
  begin
    Result := RoomList[i - 1];
    if RoomList[i] = ind then
      Exit;
  end;
end;

function Room_Next(ind: Integer): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := RoomNumb - 2 downto 0 do
  begin
    Result := RoomList[i + 1];
    if RoomList[i] = ind then
      Exit;
  end;
end;

end.
