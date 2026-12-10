unit Sound_Main;

{$mode delphi}

interface

uses
  SysUtils, Sound_Class, Support_Stream;

procedure Sound_Init;
function Sound_Load(s: CStream): Boolean;
function Sound_Prepare: Boolean;
procedure Sound_Update;
function Sound_Number: Integer;
function Sound_Exists(ind: Integer): Boolean;
function Sound_Name(ind: Integer): string;
function Sound_Find(name: string): Integer;
function Sound_Data(ind: Integer): CSound;
function Sound_Add(fname: string; kind: Integer; preload: Boolean): Integer;
function Sound_Replace(ind: Integer; fname: string; kind: Integer; preload: Boolean): Boolean;
function Sound_Delete(ind: Integer): Boolean;

implementation

var
  Items: array of CSound = nil;
  Names: array of string = nil;
  Number: Integer = 0;

procedure Sound_Init;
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

function Sound_Load(s: CStream): Boolean;
var
  i: Integer;
  sc: CStream;
begin
  Result := False;
  Sound_Init;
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
          Items[i] := CSound.Create;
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

function Sound_Prepare: Boolean;
var
  i: Integer;
begin
  for i := 0 to Sound_Number - 1 do
    if Items[i] <> nil then
      Items[i].Prepare;
  Result := True;
end;

procedure Sound_Update;
var
  i: Integer;
  snd: CSound;
begin
  for i := 0 to Number - 1 do
  begin
    snd := Items[i];
    if (snd <> nil) and (snd.s_fade_steps <> 0) then
    begin
      Dec(snd.s_fade_steps);
      snd.SetVolume(snd.s_fade_step + snd.s_volume);
    end;
  end;
end;

function Sound_Number: Integer;
begin
  Result := Number;
end;

function Sound_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < Number) and (Items[ind] <> nil);
end;

function Sound_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  if (ind >= 0) and (ind < Number) and (Items[ind] <> nil) then
    Result := Names[ind];
end;

function Sound_Find(name: string): Integer;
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

function Sound_Data(ind: Integer): CSound;
begin
  Result := nil;
  if (ind >= 0) and (ind < Number) then
    Result := Items[ind];
end;

function Sound_Add(fname: string; kind: Integer; preload: Boolean): Integer;
begin
  Result := -1;
  Inc(Number);
  SetLength(Items, Number);
  SetLength(Names, Number);
  Names[Number - 1] := '__newsound' + IntToStr(Number - 1);
  Items[Number - 1] := CSound.Create;
  if Items[Number - 1].LoadFromFile(fname, kind, preload) then
    Result := Number - 1
  else
    Dec(Number);
end;

function Sound_Replace(ind: Integer; fname: string; kind: Integer; preload: Boolean): Boolean;
begin
  Result := False;
  if (ind >= 0) and (ind < Number) then
  begin
    if Items[ind] = nil then
      Items[ind] := CSound.Create;
    Result := Items[ind].LoadFromFile(fname, kind, preload);
  end;
end;

function Sound_Delete(ind: Integer): Boolean;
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
