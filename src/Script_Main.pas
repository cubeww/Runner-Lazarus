unit Script_Main;

{$mode delphi}

interface

uses
  SysUtils, Code_Main, Script_Class, Support_Stream;

procedure Script_Init;
function Script_Load(s: CStream): Boolean;
function Script_Prepare: Boolean;
function Script_Exists(ind: Integer): Boolean;
function Script_Name(ind: Integer): string;
function Script_Find(name: string): Integer;
function Script_Data(ind: Integer): CScript;
function Script_Perform(ind: Integer; inst, other: TObject; numb: Integer; args: array of RValue; var res: RValue; checkArgs: Boolean = True): Boolean;

implementation

uses
  Instance_Class, Code_Exec, Code_Error, Option_Main, Run_Global, logger;

var
  Items: array of CScript;
  Names: array of string;
  Number: Integer = 0;

procedure Script_Init;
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

function Script_Load(s: CStream): Boolean;
var
  i: Integer;
  sc: CStream;
begin
  Result := False;
  Script_Init;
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
          Items[i] := CScript.Create;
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

function Script_Prepare: Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to Number - 1 do
  begin
    if Items[i] <> nil then
    begin
      if not Items[i].Compile then
      begin
        Log.LogError('COMPILATION ERROR in Script: ' + Names[i], 'Script_Prepare');
        Error_Show('COMPILATION ERROR in Script: ' + Names[i] + #13 + Code_Error_String, True);
        Exit;
      end;
    end;
  end;
  Result := True;
end;

function Script_Exists(ind: Integer): Boolean;
begin
  Result := (ind >= 0) and (ind < Number) and (Items[ind] <> nil);
end;

function Script_Name(ind: Integer): string;
begin
  Result := '<undefined>';
  if (ind >= 0) and (ind < Number) and (Items[ind] <> nil) then
    Result := Names[ind];
end;

function Script_Find(name: string): Integer;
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

function Script_Data(ind: Integer): CScript;
begin
  Result := nil;
  if (ind >= 0) and (ind < Number) then
    Result := Items[ind];
end;

function Script_Perform(ind: Integer; inst, other: TObject; numb: Integer; args: array of RValue; var res: RValue; checkArgs: Boolean = True): Boolean;
var
  oldArgs: array[0..15] of RValue;
  oldCount, i: Integer;
begin
  Result := (ind >= 0) and (ind < Number) and (Items[ind] <> nil);
  if Result then
  begin
    oldCount := argument_count;
    argument_count := numb;
    for i := 0 to 15 do
      oldArgs[i] := argument[i];
    for i := 0 to numb - 1 do
      if i <= 15 then
        argument[i] := args[i];
    for i := numb to 15 do
    begin
      argument[i].kind := VALUE_REAL;
      argument[i].val := 0.0;
    end;
    res.kind := VALUE_REAL;
    res.val := 0.0;
    Result := Code_Execute_Special(CInstance(inst), CInstance(other), Items[ind].code, res);
    if Result and checkArgs and Option_ArgumentErrors and (Items[ind].code <> nil) then
    begin
      if Items[ind].code.varargs then
      begin
        if numb < Items[ind].code.argcount then
        begin
          Code_Error_String := 'Script ' + Names[ind] + ' expects at least ' +
            IntToStr(Items[ind].code.argcount) + ' arguments, ' + IntToStr(numb) + ' have been supplied.';
          G_Code_Error_Occured := True;
          Result := False;
        end;
      end
      else if numb <> Items[ind].code.argcount then
      begin
        Code_Error_String := 'Script ' + Names[ind] + ' expects ' +
          IntToStr(Items[ind].code.argcount) + ' arguments, ' + IntToStr(numb) + ' have been supplied.';
        G_Code_Error_Occured := True;
        Result := False;
      end;
    end;
    for i := 0 to 15 do
      argument[i] := oldArgs[i];
    argument_count := oldCount;
  end;
end;

end.
