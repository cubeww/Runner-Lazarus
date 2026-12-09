unit DataNew_Class;

{$mode delphi}

interface

uses
  SysUtils, Classes, Support_Stream;

type
  CDataFile = class
  public
    fname: string;
    origname: string;
    exists: Boolean;
    size: Integer;
    store: Boolean;
    data: TMemoryStream;
    export_action: Integer;
    export_folder: string;
    overwrite: Boolean;
    free_mem: Boolean;
    remove_end: Boolean;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function LoadFromStream(s: CStream): Boolean;
    function ExportIt(destName: string): Boolean;
    procedure Discard;
    function Prepare: Boolean;
    function Remove: Boolean;
  end;

implementation

uses
  Support_File, Code_Error, Run_Global;

constructor CDataFile.Create;
begin
  inherited Create;
  data := TMemoryStream.Create;
  Clear;
end;

destructor CDataFile.Destroy;
begin
  data.Free;
  inherited Destroy;
end;

procedure CDataFile.Clear;
begin
  fname := '';
  origname := '';
  exists := False;
  size := 0;
  store := False;
  data.Clear;
  export_action := 2;
  export_folder := '';
  overwrite := False;
  free_mem := True;
  remove_end := True;
end;

function CDataFile.LoadFromStream(s: CStream): Boolean;
begin
  Result := False;
  Clear;
  if s.ReadInteger = 620 then
  begin
    fname := s.ReadString;
    origname := s.ReadString;
    exists := s.ReadBoolean;
    size := s.ReadInteger;
    store := s.ReadBoolean;
    if exists and store then
    begin
      data.Free;
      data := s.ReadStreamC;
    end;
    export_action := s.ReadInteger;
    export_folder := s.ReadString;
    overwrite := s.ReadBoolean;
    free_mem := s.ReadBoolean;
    remove_end := s.ReadBoolean;
    Result := True;
  end;
end;

function CDataFile.ExportIt(destName: string): Boolean;
begin
  Result := False;
  if exists and ((not FileExists(destName)) or overwrite) then
  begin
    try
      data.SaveToFile(destName);
    except
      Exit;
    end;
    Result := True;
  end;
end;

procedure CDataFile.Discard;
begin
  if exists then
  begin
    exists := False;
    data.Free;
    data := nil;
  end;
end;

function CDataFile.Prepare: Boolean;
var
  dir: string;
begin
  Result := False;
  if not exists then Exit;
  if export_action = 0 then
  begin
    Result := True;
    Exit;
  end;
  if Secure_Mode and ((Pos('\', fname) <> 0) or (Pos('/', fname) <> 0)) then
  begin
    Error_Show_Action('In secure mode you cannot export a data file to ' + fname, False);
    Exit;
  end;
  case export_action of
    1: Result := ExportIt(File_TempDir + PathDelim + fname);
    2: Result := ExportIt(IncludeTrailingPathDelimiter(GetCurrentDir) + fname);
    3:
      begin
        dir := IncludeTrailingPathDelimiter(export_folder);
        ForceDirectories(dir);
        Result := ExportIt(dir + fname);
      end;
  end;
  if free_mem then
  begin
    exists := False;
    data.Free;
    data := nil;
  end;
end;

function CDataFile.Remove: Boolean;
var
  dir: string;
begin
  Result := False;
  if not remove_end then
  begin
    Result := True;
    Exit;
  end;
  if (not Secure_Mode) or ((Pos('\', fname) = 0) and (Pos('/', fname) = 0)) then
  begin
    case export_action of
      0: Result := True;
      1: Result := DeleteFile(File_TempDir + PathDelim + fname);
      2: Result := DeleteFile(IncludeTrailingPathDelimiter(GetCurrentDir) + fname);
      3:
        begin
          dir := IncludeTrailingPathDelimiter(export_folder);
          Result := DeleteFile(dir + fname);
        end;
    end;
  end;
end;

end.
