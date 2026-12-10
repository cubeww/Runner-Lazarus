unit Timeline_Main;

{$mode delphi}

interface

uses
  SysUtils, Timeline_Class, Support_Stream;

procedure TimeLine_Init;
function TimeLine_Load(s: CStream): Boolean;
function TimeLine_Exists(ind: Integer): Boolean;
function TimeLine_Name(ind: Integer): string;
function TimeLine_Find(name: string): Integer;
function TimeLine_Data(ind: Integer): CTimeLine;
function TimeLine_Prepare: Boolean;
function TimeLine_Add: Integer;
function TimeLine_Delete(ind: Integer): Boolean;

implementation

uses
  Run_Global;

var
  Items: array of CTimeLine;
  Names: array of string;
  Number: Integer = 0;

procedure TimeLine_Init;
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

function TimeLine_Load(s: CStream): Boolean;
var
  i: Integer;
  sc: CStream;
begin
  Result := False;
  TimeLine_Init;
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
          Items[i] := CTimeLine.Create;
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

function TimeLine_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < Number) and (Items[ind] <> nil);
end;

function TimeLine_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  if (ind >= 0) and (ind < Number) and (Items[ind] <> nil) then
    Result := Names[ind];
end;

function TimeLine_Find(name: string): Integer;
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

function TimeLine_Data(ind: Integer): CTimeLine;
begin
  Result := nil;
  if (ind >= 0) and (ind < Number) then
    Result := Items[ind];
end;

function TimeLine_Prepare: Boolean;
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

function TimeLine_Add: Integer;
begin
  Inc(Number);
  SetLength(Items, Number);
  SetLength(Names, Number);
  Names[Number - 1] := '__newtimeline' + IntToStr(Number - 1);
  Items[Number - 1] := CTimeLine.Create;
  Result := Number - 1;
end;

function TimeLine_Delete(ind: Integer): Boolean;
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
