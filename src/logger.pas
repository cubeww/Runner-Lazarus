unit logger;

{$mode delphi}

interface

type
  TLogger = class
  public
    procedure LogError(const Msg, Location: string);
    procedure LogWarning(const Msg, Location: string);
    procedure LogStatus(const Msg, Location: string);
  end;

var
  Log: TLogger = nil;
  TraceEnabled: Boolean = False;

procedure TraceInit;
procedure TraceLog(const Msg: string);

implementation

uses
  SysUtils;

procedure TraceWriteLine(const Msg: string);
var
  fname: string;
  f: TextFile;
begin
  try
    fname := ExtractFilePath(ParamStr(0)) + 'Trace.log';
    AssignFile(f, fname);
    if FileExists(fname) then
      Append(f)
    else
      Rewrite(f);
    try
      WriteLn(f, Msg);
    finally
      CloseFile(f);
    end;
  except
    { Silently ignore trace I/O failures (e.g. read-only directory) }
  end;
end;

procedure TraceInit;
var
  i: Integer;
begin
  { Matches gm81.exe entry 0x67AF80: enabled only via YYLOG_TRACE=1 or --YYTrace }
  TraceEnabled := (GetEnvironmentVariable('YYLOG_TRACE') = '1');
  for i := 1 to ParamCount do
  begin
    if ParamStr(i) = '--YYTrace' then
      TraceEnabled := True;
  end;
  if TraceEnabled then
  begin
    TraceWriteLine('**************************************************************************************');
    TraceWriteLine('               GameMaker 8.1 Runner');
    TraceWriteLine('**************************************************************************************');
  end;
end;

procedure TraceLog(const Msg: string);
begin
  if TraceEnabled then
    TraceWriteLine(Msg);
end;

{ TLogger }

procedure TLogger.LogError(const Msg, Location: string);
begin
  if TraceEnabled then
  begin
    if Location <> '' then
      TraceWriteLine('[ERROR] ' + Location + ': ' + Msg)
    else
      TraceWriteLine('[ERROR] ' + Msg);
  end;
end;

procedure TLogger.LogWarning(const Msg, Location: string);
begin
  if TraceEnabled then
  begin
    if Location <> '' then
      TraceWriteLine('[WARN] ' + Location + ': ' + Msg)
    else
      TraceWriteLine('[WARN] ' + Msg);
  end;
end;

procedure TLogger.LogStatus(const Msg, Location: string);
begin
  if TraceEnabled then
  begin
    if Location <> '' then
      TraceWriteLine(Location + ': ' + Msg)
    else
      TraceWriteLine(Msg);
  end;
end;

initialization
  Log := TLogger.Create;
  TraceInit;

finalization
  FreeAndNil(Log);

end.
