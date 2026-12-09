unit Support_File;

{$mode delphi}

interface

uses
  {$IFDEF WINDOWS}Windows, ShellAPI,{$ENDIF}
  SysUtils, Classes, Process, Dialogs;

function File_ShellExecute(prog, args, dir: string; wait: Boolean): Boolean;
function CreateTempDir(base: string): Boolean;
procedure MakeTempDir;
procedure DestroyDir(base, dir: string);
procedure DestroyTempDir;
function File_TempDir: string;
function File_TempFileWithBase(base, ext: string): string;
function File_GetEmbeddedResource(fname: string): string;

implementation

var
  TempMain: string;
  TempDir: string;

function File_ShellExecute(prog, args, dir: string; wait: Boolean): Boolean;
var
  proc: TProcess;
begin
  Result := False;
  if AnsiPos('http', prog) = 1 then
  begin
    {$IFDEF WINDOWS}
    ShellExecute(0, 'open', PChar(prog), PChar(args), PChar(dir), SW_SHOWNORMAL);
    Result := True;
    Exit;
    {$ELSE}
    args := prog + ' ' + args;
    prog := 'open';
    {$ENDIF}
  end;
  proc := TProcess.Create(nil);
  try
    {$WARNINGS OFF}
    proc.CommandLine := '"' + prog + '" ' + args;
    {$WARNINGS ON}
    proc.CurrentDirectory := dir;
    if wait then
      proc.Options := proc.Options + [poWaitOnExit];
    proc.Execute;
  finally
    proc.Free;
  end;
  Result := True;
end;

function CreateTempDir(base: string): Boolean;
begin
  TempMain := base;
  repeat
    TempDir := ExcludeTrailingPathDelimiter(base) + PathDelim + 'gm_ttt_' + IntToStr(Random(100000));
  until not DirectoryExists(TempDir);
  Result := ForceDirectories(TempDir);
end;

procedure MakeTempDir;
var
  tmp: string;
  buf: array[0..255] of Char;
  envStr: string;
begin
  {$IFDEF WINDOWS}
  tmp := GetTempDir(False);
  {$ELSE}
  tmp := '/tmp';
  {$ENDIF}
  envStr := GetEnvironmentVariable('temp');
  FillChar(buf, SizeOf(buf), 0);
  if Length(envStr) > 0 then
    StrPLCopy(buf, envStr, 255);
  tmp := string(PChar(@buf[0]));
  Randomize;
  if tmp = '' then
  begin
    {$IFDEF WINDOWS}
    tmp := GetTempDir(False);
    if tmp = '' then tmp := GetCurrentDir;
    {$ELSE}
    tmp := '/tmp';
    {$ENDIF}
  end;
  if not CreateTempDir(tmp) then
  begin
    {$IFDEF WINDOWS}
    if not CreateTempDir(GetCurrentDir) then
      ShowMessage('Failed to create temp dir. This can cause serious problems with sounds, etc.');
    {$ELSE}
    if not CreateTempDir('/tmp') then
      if not CreateTempDir(GetCurrentDir) then
        ShowMessage('Failed to create temp dir. This can cause serious problems with sounds, etc.');
    {$ENDIF}
  end;
end;

procedure DestroyDir(base, dir: string);
var
  sr: TSearchRec;
  prefix: string;
begin
  if DirectoryExists(dir) then
  begin
    prefix := IncludeTrailingPathDelimiter(dir);
    if FindFirst(prefix + '*', faDirectory, sr) = 0 then
    begin
      repeat
        if DirectoryExists(dir + PathDelim + sr.Name) then
        begin
          if (sr.Name <> '.') and (sr.Name <> '..') then
            DestroyDir(base, prefix + sr.Name);
        end
        else if Pos(base, dir) = 1 then
        begin
          DeleteFile(prefix + sr.Name);
        end;
      until FindNext(sr) <> 0;
      FindClose(sr);
    end;
    RemoveDir(dir);
  end;
end;

procedure DestroyTempDir;
begin
  DestroyDir(TempDir, TempDir);
end;

function File_TempDir: string;
begin
  Result := TempDir;
end;

function File_TempFileWithBase(base, ext: string): string;
begin
  repeat
    Result := TempDir + PathDelim + base + IntToStr(Random(100000)) + ext;
  until not FileExists(Result);
end;

function File_GetEmbeddedResource(fname: string): string;
var
  resPath: string;
begin
  resPath := ExtractFilePath(ParamStr(0)) + '../Resources/' + fname;
  {$IFDEF WINDOWS}
  if not FileExists(resPath) then
  begin
    if FileExists(ExtractFilePath(ParamStr(0)) + 'Resources\' + fname) then
      resPath := ExtractFilePath(ParamStr(0)) + 'Resources\' + fname
    else if FileExists(ExtractFilePath(ParamStr(0)) + '..\..\Resources\' + fname) then
      resPath := ExtractFilePath(ParamStr(0)) + '..\..\Resources\' + fname
    else if FileExists(ExtractFilePath(ParamStr(0)) + 'References\Resources\' + fname) then
      resPath := ExtractFilePath(ParamStr(0)) + 'References\Resources\' + fname
    else if FileExists(ExtractFilePath(ParamStr(0)) + '..\..\References\Resources\' + fname) then
      resPath := ExtractFilePath(ParamStr(0)) + '..\..\References\Resources\' + fname;
  end;
  {$ENDIF}
  if not FileExists(resPath) then
    MessageDlg('File "' + resPath + '" does NOT Exist!', mtConfirmation, [mbOK], 0);
  Result := resPath;
end;

initialization
  MakeTempDir;

finalization
  DestroyTempDir;

end.
