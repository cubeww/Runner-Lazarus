unit Function_File;

{$mode delphi}

interface

procedure InitFileFunctions;

implementation

uses
  SysUtils, Classes, Math, FileUtil, Registry, IniFiles,
  Code_Main, Code_Function, Code_Error,
  Instance_Class, DataNew_Class, DataNew_Main,
  Run_Global, Support_File;

var
  BinFiles: array[0..32] of file of Byte;
  BFileStatus: array[0..32] of Boolean;
  TextFiles: array[0..32] of TextFile;
  FileStatus: array[0..32] of Integer;
  FileSR: TSearchRec;
  FileSRUsed: Boolean = False;
  CurRoot: HKEY = HKEY_CURRENT_USER;
  Ini: TIniFile = nil;

function NormalizePath(const fname: string): string;
begin
  {$IFDEF DARWIN}
  Result := StringReplace(fname, '\', '/', [rfReplaceAll]);
  {$ELSE}
  Result := fname;
  {$ENDIF}
  Result := ExpandFileName(Result);
end;

procedure InitBinFiles;
var
  i: Integer;
begin
  for i := 0 to 32 do
    BFileStatus[i] := False;
end;

function F_FileBinOpen(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fname: string;
  i: Integer;
  mode: Int64;
  oldMode: Byte;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  i := 1;
  while (i <= 32) and BFileStatus[i] do
    Inc(i);
  if i > 32 then
  begin
    Error_Show_Action('Cannot open another file (maximum exceeded).', False);
    Exit;
  end;
  mode := Round(args[1].val);
  if Secure_Mode and (mode <> 0) and
     ((Pos('\', args[0].str) <> 0) or (Pos('/', args[0].str) <> 0)) then
  begin
    Error_Show_Action('In secure mode you cannot write file ' + args[0].str, False);
    Exit;
  end;
  fname := NormalizePath(args[0].str);
  oldMode := FileMode;
  try
    // Delphi FileMode 0/1/2 uses fmShareCompat = FILE_SHARE_READ | FILE_SHARE_WRITE,
    // whereas FPC maps fmShareCompat to FILE_SHARE_READ only; use fmShareDenyNone to match GM 8.1.
    if mode = 0 then
      FileMode := fmOpenRead or fmShareDenyNone
    else if mode = 1 then
      FileMode := fmOpenWrite or fmShareDenyNone
    else
      FileMode := fmOpenReadWrite or fmShareDenyNone;
    try
      AssignFile(BinFiles[i], fname);
      if FileExists(fname) then
        Reset(BinFiles[i])
      else
        Rewrite(BinFiles[i]);
    except
      Error_Show_Action('Error opening binary file.', False);
      Exit;
    end;
  finally
    FileMode := oldMode;
  end;
  BFileStatus[i] := True;
  Result.val := i;
end;

function F_FileBinRewrite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Int64;
  oldMode: Byte;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind <= 0) or (ind > 32) or (not BFileStatus[ind]) then
  begin
    Error_Show_Action('Trying to rewrite unopened file.', False);
    Exit;
  end;
  oldMode := FileMode;
  try
    FileMode := fmOpenReadWrite or fmShareDenyNone;
    try
      Rewrite(BinFiles[ind]);
    except
      Error_Show_Action('Error rewriting file.', False);
    end;
  finally
    FileMode := oldMode;
  end;
end;

function F_FileBinClose(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Int64;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind <= 0) or (ind > 32) or (not BFileStatus[ind]) then
  begin
    Error_Show_Action('Trying to close unopened file.', False);
    Exit;
  end;
  try
    CloseFile(BinFiles[ind]);
  except
    Error_Show_Action('Error closing file.', False);
  end;
  BFileStatus[ind] := False;
end;

function F_FileBinSeek(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Int64;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind <= 0) or (ind > 32) or (not BFileStatus[ind]) then
  begin
    Error_Show_Action('File is not opened.', False);
    Exit;
  end;
  try
    Seek(BinFiles[ind], Round(args[1].val));
  except
    Error_Show_Action('Error seeking.', False);
  end;
end;

function F_FileBinSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Int64;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind <= 0) or (ind > 32) or (not BFileStatus[ind]) then
  begin
    Error_Show_Action('File is not opened.', False);
    Exit;
  end;
  try
    Result.val := FileSize(BinFiles[ind]);
  except
    Error_Show_Action('Error retrieving file size.', False);
  end;
end;

function F_FileBinPosition(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Int64;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind <= 0) or (ind > 32) or (not BFileStatus[ind]) then
  begin
    Error_Show_Action('File is not opened.', False);
    Exit;
  end;
  try
    Result.val := FilePos(BinFiles[ind]);
  except
    Error_Show_Action('Error retrieving file size.', False);
  end;
end;

function F_FileBinReadByte(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Int64;
  b: Byte;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind <= 0) or (ind > 32) or (not BFileStatus[ind]) then
  begin
    Error_Show_Action('File is not opened.', False);
    Exit;
  end;
  try
    Read(BinFiles[ind], b);
    Result.val := b;
  except
    Error_Show_Action('Error reading byte.', False);
  end;
end;

function F_FileBinWriteByte(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Int64;
  b: Byte;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind <= 0) or (ind > 32) or (not BFileStatus[ind]) then
  begin
    Error_Show_Action('File is not opened.', False);
    Exit;
  end;
  try
    b := Byte(Round(args[1].val) and $FF);
    Write(BinFiles[ind], b);
  except
    Error_Show_Action('Error writing byte.', False);
  end;
end;

procedure InitTextFiles;
var
  i: Integer;
begin
  for i := 0 to 32 do
    FileStatus[i] := 0;
end;

function ReadTextReal(var f: TextFile): Double;
var
  ch: AnsiChar;
  denom, val: Double;
  sign: Integer;
  started: Boolean;
begin
  denom := 1.0;
  val := 0.0;
  sign := 1;
  started := False;
  while (not Eof(f)) and (not Eoln(f)) do
  begin
    Read(f, ch);
    if ((ch = ' ') or (ch = #9)) and (not started) then
      Continue;
    if (ch = '-') and (not started) then
    begin
      sign := -1;
      started := False;
    end
    else if (ch >= '0') and (ch <= '9') then
    begin
      started := True;
      if denom = 1.0 then
        val := 10.0 * val + (Ord(ch) - 48)
      else
      begin
        val := val + (Ord(ch) - 48) / denom;
        denom := denom * 10.0;
      end;
    end
    else if ((ch = ',') or (ch = '.')) and (denom = 1.0) then
    begin
      denom := 10.0;
      started := False;
    end
    else
      Break;
  end;
  Result := sign * val;
end;

function FormatTextReal(v: Double): string;
var
  prefix: string;
  intPart: Int64;
  fracPart: Integer;
  fs: TFormatSettings;
begin
  if IsNan(v) or IsInfinite(v) then
  begin
    Result := ' 0';
    Exit;
  end;
  if v < 0.0 then
  begin
    prefix := ' -';
    v := -v;
  end
  else
    prefix := ' ';
  if v < 9000000000000000000.0 then
  begin
    intPart := Trunc(v);
    Result := prefix + IntToStr(intPart);
    fracPart := Trunc((v - intPart) * 1000000.0);
    if fracPart <> 0 then
      Result := Result + '.'
        + IntToStr((fracPart mod 1000000) div 100000)
        + IntToStr((fracPart mod 100000) div 10000)
        + IntToStr((fracPart mod 10000) div 1000)
        + IntToStr((fracPart mod 1000) div 100)
        + IntToStr((fracPart mod 100) div 10)
        + IntToStr(fracPart mod 10);
  end
  else
  begin
    fs := DefaultFormatSettings;
    fs.DecimalSeparator := '.';
    Result := prefix + FloatToStr(v, fs);
  end;
end;

function F_FileTextOpenRead(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fname: string;
  i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  i := 1;
  while (i <= 32) and (FileStatus[i] <> 0) do
    Inc(i);
  if i > 32 then
  begin
    Error_Show_Action('Cannot open another file (maximum exceeded).', False);
    Exit;
  end;
  fname := NormalizePath(args[0].str);
  if FileExists(fname) then
  begin
    try
      AssignFile(TextFiles[i], fname);
      SetTextCodePage(TextFiles[i], CP_UTF8);
      Reset(TextFiles[i]);
    except
      Error_Show_Action('Error opening file for reading.', False);
      Exit;
    end;
    FileStatus[i] := 1;
    Result.val := i;
  end;
end;

function F_FileTextOpenWrite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fname: string;
  i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  i := 1;
  while (i <= 32) and (FileStatus[i] <> 0) do
    Inc(i);
  if i > 32 then
  begin
    Error_Show_Action('Cannot open another file (maximum exceeded).', False);
    Exit;
  end;
  if Secure_Mode and ((Pos('\', args[0].str) <> 0) or (Pos('/', args[0].str) <> 0)) then
  begin
    Error_Show_Action('In secure mode you cannot write file ' + args[0].str, False);
    Exit;
  end;
  fname := NormalizePath(args[0].str);
  try
    AssignFile(TextFiles[i], fname);
    SetTextCodePage(TextFiles[i], CP_UTF8);
    Rewrite(TextFiles[i]);
  except
    Error_Show_Action('Error opening file for writing.', False);
    Exit;
  end;
  FileStatus[i] := 2;
  Result.val := i;
end;

function F_FileTextOpenAppend(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fname: string;
  i: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  i := 1;
  while (i <= 32) and (FileStatus[i] <> 0) do
    Inc(i);
  if i > 32 then
  begin
    Error_Show_Action('Cannot open another file (maximum exceeded).', False);
    Exit;
  end;
  if Secure_Mode and ((Pos('\', args[0].str) <> 0) or (Pos('/', args[0].str) <> 0)) then
  begin
    Error_Show_Action('In secure mode you cannot append to file ' + args[0].str, False);
    Exit;
  end;
  fname := NormalizePath(args[0].str);
  try
    AssignFile(TextFiles[i], fname);
    SetTextCodePage(TextFiles[i], CP_UTF8);
    if FileExists(fname) then
      Append(TextFiles[i])
    else
      Rewrite(TextFiles[i]);
  except
    Error_Show_Action('Error opening file for appending.', False);
    Exit;
  end;
  FileStatus[i] := 2;
  Result.val := i;
end;

function F_FileTextClose(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Int64;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind <= 0) or (ind > 32) then
  begin
    Error_Show_Action('Trying to close unexisting text file.', False);
    Exit;
  end;
  if FileStatus[ind] <> 0 then
  begin
    try
      CloseFile(TextFiles[ind]);
    except
      Error_Show_Action('Error closing file.', False);
    end;
    FileStatus[ind] := 0;
  end;
end;

function F_FileTextEof(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Int64;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind <= 0) or (ind > 32) or (FileStatus[ind] <> 1) then
  begin
    Error_Show_Action('File is not opened for reading.', False);
    Exit;
  end;
  Result.val := Ord(Eof(TextFiles[ind]));
end;

function F_FileTextEoln(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Int64;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind <= 0) or (ind > 32) or (FileStatus[ind] <> 1) then
  begin
    Error_Show_Action('File is not opened for reading.', False);
    Exit;
  end;
  Result.val := Ord(Eoln(TextFiles[ind]));
end;

function F_FileTextReadString(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Int64;
begin
  Result.kind := VALUE_STRING;
  Result.str := '';
  ind := Round(args[0].val);
  if (ind <= 0) or (ind > 32) or (FileStatus[ind] <> 1) then
  begin
    Error_Show_Action('File is not opened for reading.', False);
    Exit;
  end;
  try
    Read(TextFiles[ind], Result.str);
  except
    Error_Show_Action('Error reading string.', False);
  end;
end;

function F_FileTextReadReal(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Int64;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind <= 0) or (ind > 32) or (FileStatus[ind] <> 1) then
  begin
    Error_Show_Action('File is not opened for reading.', False);
    Exit;
  end;
  try
    Result.val := ReadTextReal(TextFiles[ind]);
  except
    Error_Show_Action('Error reading real.', False);
  end;
end;

function F_FileTextReadln(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Int64;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind <= 0) or (ind > 32) or (FileStatus[ind] <> 1) then
  begin
    Error_Show_Action('File is not opened for reading.', False);
    Exit;
  end;
  try
    Readln(TextFiles[ind]);
  except
    Error_Show_Action('Error reading line.', False);
  end;
end;

function F_FileTextWriteString(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Int64;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind <= 0) or (ind > 32) or (FileStatus[ind] <> 2) then
  begin
    Error_Show_Action('File is not opened for reading.', False);
    Exit;
  end;
  Write(TextFiles[ind], args[1].str);
  Flush(TextFiles[ind]);
end;

function F_FileTextWriteReal(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Int64;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind <= 0) or (ind > 32) or (FileStatus[ind] <> 2) then
  begin
    Error_Show_Action('File is not opened for reading.', False);
    Exit;
  end;
  Write(TextFiles[ind], FormatTextReal(args[1].val));
  Flush(TextFiles[ind]);
end;

function F_FileTextWriteln(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Int64;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := Round(args[0].val);
  if (ind <= 0) or (ind > 32) or (FileStatus[ind] <> 2) then
  begin
    Error_Show_Action('File is not opened for reading.', False);
    Exit;
  end;
  Writeln(TextFiles[ind]);
end;

function F_FileOpenRead(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fname: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if FileStatus[0] <> 0 then
    CloseFile(TextFiles[0]);
  FileStatus[0] := 0;
  fname := NormalizePath(args[0].str);
  if FileExists(fname) then
  begin
    try
      AssignFile(TextFiles[0], fname);
      SetTextCodePage(TextFiles[0], CP_UTF8);
      Reset(TextFiles[0]);
    except
      Error_Show_Action('Error opening file for reading.', False);
      Exit;
    end;
    FileStatus[0] := 1;
  end;
end;

function F_FileOpenWrite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fname: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if FileStatus[0] <> 0 then
    CloseFile(TextFiles[0]);
  FileStatus[0] := 0;
  if Secure_Mode and ((Pos('\', args[0].str) <> 0) or (Pos('/', args[0].str) <> 0)) then
  begin
    Error_Show_Action('In secure mode you cannot write file ' + args[0].str, False);
    Exit;
  end;
  fname := NormalizePath(args[0].str);
  try
    AssignFile(TextFiles[0], fname);
    SetTextCodePage(TextFiles[0], CP_UTF8);
    Rewrite(TextFiles[0]);
  except
    Error_Show_Action('Error opening file for writing.', False);
    Exit;
  end;
  FileStatus[0] := 2;
end;

function F_FileOpenAppend(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fname: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if FileStatus[0] <> 0 then
    CloseFile(TextFiles[0]);
  FileStatus[0] := 0;
  if Secure_Mode and ((Pos('\', args[0].str) <> 0) or (Pos('/', args[0].str) <> 0)) then
  begin
    Error_Show_Action('In secure mode you cannot append to file ' + args[0].str, False);
    Exit;
  end;
  fname := NormalizePath(args[0].str);
  try
    AssignFile(TextFiles[0], fname);
    SetTextCodePage(TextFiles[0], CP_UTF8);
    if FileExists(fname) then
      Append(TextFiles[0])
    else
      Rewrite(TextFiles[0]);
  except
    Error_Show_Action('Error opening file for appending.', False);
    Exit;
  end;
  FileStatus[0] := 2;
end;

function F_FileClose(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if FileStatus[0] <> 0 then
  begin
    try
      CloseFile(TextFiles[0]);
    except
      Error_Show_Action('Error closing file.', False);
    end;
    FileStatus[0] := 0;
  end;
end;

function F_FileEof(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if FileStatus[0] <> 1 then
  begin
    Error_Show_Action('File is not opened for reading.', False);
    Exit;
  end;
  Result.val := Ord(Eof(TextFiles[0]));
end;

function F_FileEoln(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if FileStatus[0] <> 1 then
  begin
    Error_Show_Action('File is not opened for reading.', False);
    Exit;
  end;
  Result.val := Ord(Eoln(TextFiles[0]));
end;

function F_FileReadString(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := '';
  if FileStatus[0] <> 1 then
  begin
    Error_Show_Action('File not opened for reading.', False);
    Exit;
  end;
  try
    Read(TextFiles[0], Result.str);
  except
    Error_Show_Action('Error reading string.', False);
  end;
end;

function F_FileReadReal(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if FileStatus[0] <> 1 then
  begin
    Error_Show_Action('File not opened for reading.', False);
    Exit;
  end;
  try
    Result.val := ReadTextReal(TextFiles[0]);
  except
    Error_Show_Action('Error reading real.', False);
  end;
end;

function F_FileReadln(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if FileStatus[0] <> 1 then
  begin
    Error_Show_Action('File not opened for reading.', False);
    Exit;
  end;
  try
    Readln(TextFiles[0]);
  except
    Error_Show_Action('Error reading line.', False);
  end;
end;

function F_FileWriteString(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if FileStatus[0] <> 2 then
  begin
    Error_Show_Action('File not opened for writing.', False);
    Exit;
  end;
  Write(TextFiles[0], args[0].str);
  Flush(TextFiles[0]);
end;

function F_FileWriteReal(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if FileStatus[0] <> 2 then
  begin
    Error_Show_Action('File not opened for writing.', False);
    Exit;
  end;
  Write(TextFiles[0], FormatTextReal(args[0].val));
  Flush(TextFiles[0]);
end;

function F_FileWriteln(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if FileStatus[0] <> 2 then
  begin
    Error_Show_Action('File not opened for writing.', False);
    Exit;
  end;
  Writeln(TextFiles[0]);
end;

function F_FileExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fname: string;
begin
  Result.kind := VALUE_REAL;
  fname := NormalizePath(args[0].str);
  Result.val := Ord(FileExists(fname));
end;

function F_FileDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fname: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Secure_Mode and ((Pos('\', args[0].str) <> 0) or (Pos('/', args[0].str) <> 0)) then
    Error_Show_Action('In Secure mode you cannot delete file ' + args[0].str, False)
  else
  begin
    fname := NormalizePath(args[0].str);
    DeleteFile(fname);
  end;
end;

function F_FileRename(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  f1, f2: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Secure_Mode and
     ((Pos('\', args[0].str) <> 0) or (Pos('/', args[0].str) <> 0) or
      (Pos('\', args[1].str) <> 0) or (Pos('/', args[1].str) <> 0)) then
    Error_Show_Action('In Secure mode you cannot rename file ' + args[0].str + ' into ' + args[1].str, False)
  else
  begin
    f1 := NormalizePath(args[0].str);
    f2 := NormalizePath(args[1].str);
    RenameFile(f1, f2);
  end;
end;

function F_FileCopy(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  f1, f2: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Secure_Mode and
     ((Pos('\', args[0].str) <> 0) or (Pos('/', args[0].str) <> 0) or
      (Pos('\', args[1].str) <> 0) or (Pos('/', args[1].str) <> 0)) then
    Error_Show_Action('In Secure mode you cannot copy file ' + args[0].str + ' to ' + args[1].str, False)
  else
  begin
    f1 := NormalizePath(args[0].str);
    f2 := NormalizePath(args[1].str);
    if FileExists(f2) then
      DeleteFile(f2);
    if FileExists(f1) then
      CopyFile(f1, f2, False);
  end;
end;

function F_DirectoryExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  dname: string;
begin
  Result.kind := VALUE_REAL;
  dname := NormalizePath(args[0].str);
  Result.val := Ord(DirectoryExists(dname));
end;

function F_DirectoryCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  dname: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Secure_Mode and ((Pos('\', args[0].str) <> 0) or (Pos('/', args[0].str) <> 0)) then
    Error_Show_Action('In Secure mode you cannot create directory ' + args[0].str, False)
  else
  begin
    dname := NormalizePath(args[0].str);
    ForceDirectories(dname);
  end;
end;

function F_FileFindFirst(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  mask: string;
begin
  if FileSRUsed then
    FindClose(FileSR);
  FileSRUsed := False;
  Result.kind := VALUE_STRING;
  Result.str := '';
  mask := NormalizePath(args[0].str);
  if FindFirst(mask, Round(args[1].val), FileSR) = 0 then
  begin
    FileSRUsed := True;
    Result.str := FileSR.Name;
  end;
end;

function F_FileFindNext(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := '';
  if FileSRUsed then
  begin
    if FindNext(FileSR) = 0 then
      Result.str := FileSR.Name;
  end;
end;

function F_FileFindClose(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if FileSRUsed then
    FindClose(FileSR);
  FileSRUsed := False;
end;

function F_FileAttributes(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fname: string;
  attr: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := -1;
  fname := NormalizePath(args[0].str);
  attr := FileGetAttr(fname);
  if attr >= 0 then
  begin
    Result.val := 0;
    if (Round(args[1].val) and attr) <> 0 then
      Result.val := 1;
  end;
end;

function F_FileNameName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := ExtractFileName(args[0].str);
end;

function F_FileNamePath(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := ExtractFilePath(args[0].str);
end;

function F_FileNameDir(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := ExtractFileDir(args[0].str);
end;

function F_FileNameDrive(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := ExtractFileDrive(args[0].str);
end;

function F_FileNameExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := ExtractFileExt(args[0].str);
end;

function F_FileNameChangeExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := ChangeFileExt(args[0].str, args[1].str);
end;

function F_ExportIncludeFile(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fname: string;
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  fname := NormalizePath(args[0].str);
  ind := DataFile_Find(fname);
  if ind >= 0 then
    DataFile_Data(ind).Prepare
  else
    Error_Show_Action('Trying to export non-existing file.', False);
end;

function F_ExportIncludeFileLocation(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fname, dest: string;
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  fname := NormalizePath(args[0].str);
  ind := DataFile_Find(fname);
  if ind >= 0 then
  begin
    if Secure_Mode then
      Error_Show_Action('In secure mode you cannot export a file to a location.', False)
    else
    begin
      dest := NormalizePath(args[1].str);
      DataFile_Data(ind).ExportIt(dest);
    end;
  end
  else
    Error_Show_Action('Trying to export non-existing file.', False);
end;

function F_DiscardIncludeFile(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  ind: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  ind := DataFile_Find(args[0].str);
  if ind < 0 then
    Error_Show_Action('Trying to discard non-existing file.', False)
  else
    DataFile_Data(ind).Discard;
end;

function F_ExecuteProgram(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fname, ext: string;
  ok, wait: Boolean;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Secure_Mode then
  begin
    Error_Show_Action('In Secure mode you cannot execute program ' + args[0].str, False);
    Exit;
  end;
  fname := NormalizePath(args[0].str);
  wait := args[2].val >= 0.5;
  {$IFDEF DARWIN}
  ext := Copy(fname, Length(fname) - 3, 4);
  if AnsiCompareText(ext, '.app') = 0 then
  begin
    if wait then
      ok := File_ShellExecute('open', '-W -n ' + fname + ' --args ' + args[1].str, GetCurrentDir, True)
    else
      ok := File_ShellExecute('open', '-n ' + fname + ' --args ' + args[1].str, GetCurrentDir, False);
  end
  else
    ok := File_ShellExecute(fname, args[1].str, GetCurrentDir, wait);
  {$ELSE}
  ok := File_ShellExecute(fname, args[1].str, GetCurrentDir, wait);
  {$ENDIF}
  if not ok then
    Error_Show_Action('Cannot execute ' + args[0].str, False);
end;

function F_ExecuteShell(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fname, ext: string;
  ok: Boolean;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Secure_Mode then
  begin
    Error_Show_Action('In Secure mode you cannot execute program ' + args[0].str, False);
    Exit;
  end;
  fname := NormalizePath(args[0].str);
  {$IFDEF DARWIN}
  ext := Copy(fname, Length(fname) - 3, 4);
  if AnsiCompareText(ext, '.app') = 0 then
    ok := File_ShellExecute('open', '-n ' + fname + ' --args ' + args[1].str, GetCurrentDir, False)
  else
    ok := File_ShellExecute(fname, args[1].str, GetCurrentDir, False);
  {$ELSE}
  ok := File_ShellExecute(fname, args[1].str, GetCurrentDir, False);
  {$ENDIF}
  if not ok then
    Error_Show_Action('Cannot execute ' + args[0].str, False);
end;

function F_ParameterCount(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := ParamCount;
end;

function F_ParameterString(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := ParamStr(Round(args[0].val));
end;

function F_EnvironmentGetVariable(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := GetEnvironmentVariable(args[0].str);
end;

function F_DiskFree(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  s: string;
  drv: Byte;
begin
  Result.kind := VALUE_REAL;
  if (numb = 0) or (Length(args[0].str) = 0) then
    s := GetCurrentDir
  else
    s := UpperCase(args[0].str);
  if Length(s) > 0 then
    drv := Byte(Ord(UpCase(s[1])) - Ord('@'))
  else
    drv := 0;
  Result.val := SysUtils.DiskFree(drv);
end;

function F_DiskSize(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  s: string;
  drv: Byte;
begin
  Result.kind := VALUE_REAL;
  if (numb = 0) or (Length(args[0].str) = 0) then
    s := GetCurrentDir
  else
    s := UpperCase(args[0].str);
  if Length(s) > 0 then
    drv := Byte(Ord(UpCase(s[1])) - Ord('@'))
  else
    drv := 0;
  Result.val := SysUtils.DiskSize(drv);
end;

function F_RegistryReadString(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  reg: TRegistry;
  key: string;
begin
  Result.kind := VALUE_STRING;
  Result.str := '';
  reg := TRegistry.Create;
  try
    key := '\Software\Game Maker\' + IntToStr(Game_ID);
    if reg.KeyExists(key) then
    begin
      if not reg.OpenKey(key, True) then
        Exit;
      if reg.ValueExists(args[0].str) then
      begin
        try
          Result.str := reg.ReadString(args[0].str);
        except
        end;
      end;
      reg.CloseKey;
    end;
  finally
    reg.Free;
  end;
end;

function F_RegistryReadReal(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  reg: TRegistry;
  key: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  reg := TRegistry.Create;
  try
    key := '\Software\Game Maker\' + IntToStr(Game_ID);
    if reg.KeyExists(key) then
    begin
      if not reg.OpenKey(key, True) then
        Exit;
      if reg.ValueExists(args[0].str) then
      begin
        try
          Result.val := reg.ReadFloat(args[0].str);
        except
        end;
      end;
      reg.CloseKey;
    end;
  finally
    reg.Free;
  end;
end;

function F_RegistryWriteString(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  reg: TRegistry;
  key: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  reg := TRegistry.Create;
  try
    key := '\Software\Game Maker\' + IntToStr(Game_ID);
    if reg.OpenKey(key, True) then
    begin
      reg.WriteString(args[0].str, args[1].str);
      reg.CloseKey;
    end;
  finally
    reg.Free;
  end;
end;

function F_RegistryWriteReal(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  reg: TRegistry;
  key: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  reg := TRegistry.Create;
  try
    key := '\Software\Game Maker\' + IntToStr(Game_ID);
    if reg.OpenKey(key, True) then
    begin
      reg.WriteFloat(args[0].str, args[1].val);
      reg.CloseKey;
    end;
  finally
    reg.Free;
  end;
end;

function F_RegistryExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  reg: TRegistry;
  key: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  reg := TRegistry.Create;
  try
    key := '\Software\Game Maker\' + IntToStr(Game_ID);
    if reg.OpenKey(key, True) then
    begin
      if reg.ValueExists(args[0].str) then
        Result.val := 1.0;
      reg.CloseKey;
    end;
  finally
    reg.Free;
  end;
end;

function F_RegistryReadStringExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  reg: TRegistry;
  key: string;
begin
  Result.kind := VALUE_STRING;
  Result.str := '';
  reg := TRegistry.Create;
  try
    reg.RootKey := CurRoot;
    key := args[0].str;
    if reg.KeyExists(key) then
    begin
      if not reg.OpenKey(key, True) then
        Exit;
      if reg.ValueExists(args[1].str) then
      begin
        try
          Result.str := reg.ReadString(args[1].str);
        except
        end;
      end;
      reg.CloseKey;
    end;
  finally
    reg.Free;
  end;
end;

function F_RegistryReadRealExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  reg: TRegistry;
  key: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  reg := TRegistry.Create;
  try
    reg.RootKey := CurRoot;
    key := args[0].str;
    if reg.KeyExists(key) then
    begin
      if not reg.OpenKey(key, True) then
        Exit;
      if reg.ValueExists(args[1].str) then
      begin
        try
          Result.val := reg.ReadFloat(args[1].str);
        except
        end;
      end;
      reg.CloseKey;
    end;
  finally
    reg.Free;
  end;
end;

function F_RegistryExistsExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  reg: TRegistry;
  key: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  reg := TRegistry.Create;
  try
    reg.RootKey := CurRoot;
    key := args[0].str;
    if reg.OpenKey(key, True) then
    begin
      if reg.ValueExists(args[1].str) then
        Result.val := 1.0;
      reg.CloseKey;
    end;
  finally
    reg.Free;
  end;
end;

function F_RegistryWriteStringExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  reg: TRegistry;
  key: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Secure_Mode then
  begin
    Error_Show_Action('In Secure mode you cannot write registry entries in ' + args[0].str, False);
    Exit;
  end;
  reg := TRegistry.Create;
  try
    reg.RootKey := CurRoot;
    key := args[0].str;
    if reg.OpenKey(key, True) then
    begin
      reg.WriteString(args[1].str, args[2].str);
      reg.CloseKey;
    end;
  finally
    reg.Free;
  end;
end;

function F_RegistryWriteRealExt(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  reg: TRegistry;
  key: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Secure_Mode then
  begin
    Error_Show_Action('In Secure mode you cannot write registry entries in ' + args[0].str, False);
    Exit;
  end;
  reg := TRegistry.Create;
  try
    reg.RootKey := CurRoot;
    key := args[0].str;
    if reg.OpenKey(key, True) then
    begin
      reg.WriteFloat(args[1].str, args[2].val);
      reg.CloseKey;
    end;
  finally
    reg.Free;
  end;
end;

function F_RegistrySetRoot(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  case Round(args[0].val) of
    0: CurRoot := HKEY_CURRENT_USER;
    1: CurRoot := HKEY_LOCAL_MACHINE;
    2: CurRoot := HKEY_CLASSES_ROOT;
    3: CurRoot := HKEY_USERS;
  else
    CurRoot := HKEY_CURRENT_USER;
  end;
end;

function MyStrToFloat(str: string): Real;
var
  res, mult: Real;
  expVal, sign, expSign, i: Integer;
  hasDec, hasExp: Boolean;
  ch: Char;
begin
  res := 0.0;
  mult := 1.0;
  expVal := 0;
  hasDec := False;
  sign := 1;
  hasExp := False;
  expSign := 1;
  for i := 1 to Length(str) do
  begin
    ch := str[i];
    case ch of
      '.', ',':
        begin
          if hasDec or hasExp then Break;
          hasDec := True;
        end;
      'e', 'E':
        begin
          if hasExp then Break;
          hasExp := True;
        end;
      '-':
        begin
          if hasExp then
            expSign := -expSign
          else
            sign := -sign;
        end;
      '0'..'9':
        begin
          if hasExp then
            expVal := expVal * 10 + (Ord(ch) - 48)
          else if hasDec then
          begin
            mult := mult / 10.0;
            res := res + (Ord(ch) - 48) * mult;
          end
          else
            res := res * 10.0 + (Ord(ch) - 48);
        end;
    else
      Break;
    end;
  end;
  Result := IntPower(10.0, expSign * expVal) * (sign * res);
end;

function F_IniOpen(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  fname: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if (Pos('\', args[0].str) <> 0) or (Pos('/', args[0].str) <> 0) then
  begin
    Error_Show_Action('INI files must be located in the same directory as the program', False);
    Exit;
  end;
  fname := NormalizePath(args[0].str);
  {$IFDEF DARWIN}
  if (Length(fname) > 0) and (fname[1] <> '/') then
    fname := GetCurrentDir + '/' + fname;
  {$ENDIF}
  if Ini <> nil then
    Ini.Free;
  Ini := TIniFile.Create(fname);
end;

function F_IniClose(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Ini <> nil then
    Ini.Free;
  Ini := nil;
end;

function F_IniReadString(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := '';
  if Ini <> nil then
    Result.str := Ini.ReadString(args[0].str, args[1].str, args[2].str)
  else
    Error_Show_Action('Trying to read from undefined INI file', False);
end;

function F_IniReadReal(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  s: string;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if Ini <> nil then
  begin
    s := Ini.ReadString(args[0].str, args[1].str, FloatToStr(args[2].val));
    Result.val := MyStrToFloat(s);
  end
  else
    Error_Show_Action('Trying to read from undefined INI file', False);
end;

function F_IniWriteString(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Ini <> nil then
    Ini.WriteString(args[0].str, args[1].str, args[2].str)
  else
    Error_Show_Action('Trying to write to undefined INI file', False);
end;

function F_IniWriteReal(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Ini <> nil then
    Ini.WriteFloat(args[0].str, args[1].str, args[2].val)
  else
    Error_Show_Action('Trying to write to undefined INI file', False);
end;

function F_IniKeyExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Ini = nil then
  begin
    Error_Show_Action('Trying to read from undefined INI file', False);
    Exit;
  end;
  Result.val := Ord(Ini.ValueExists(args[0].str, args[1].str));
end;

function F_IniSectionExists(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Ini = nil then
  begin
    Error_Show_Action('Trying to read from undefined INI file', False);
    Exit;
  end;
  Result.val := Ord(Ini.SectionExists(args[0].str));
end;

function F_IniKeyDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Ini <> nil then
    Ini.DeleteKey(args[0].str, args[1].str)
  else
    Error_Show_Action('Trying to change undefined INI file', False);
end;

function F_IniSectionDelete(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0;
  if Ini <> nil then
    Ini.EraseSection(args[0].str)
  else
    Error_Show_Action('Trying to change undefined INI file', False);
end;

procedure GetSecure;
var
  reg: TRegistry;
  key: string;
begin
  Secure_Mode := False;
  reg := TRegistry.Create;
  try
    key := '\Software\Game Maker\Version 8.1\Preferences';
    if reg.KeyExists(key) then
    begin
      if reg.OpenKey(key, True) then
      begin
        if reg.ValueExists('Warning') then
          Secure_Mode := reg.ReadBool('Warning');
        if reg.ValueExists('MakerRunning') then
          Secure_Mode := Secure_Mode and reg.ReadBool('MakerRunning');
        reg.CloseKey;
      end;
    end;
  finally
    reg.Free;
  end;
end;

procedure InitFileFunctions;
begin
  GetSecure;
  InitBinFiles;
  InitTextFiles;

  Function_Add('file_bin_open', F_FileBinOpen, 2, False);
  Function_Add('file_bin_rewrite', F_FileBinRewrite, 1, False);
  Function_Add('file_bin_close', F_FileBinClose, 1, False);
  Function_Add('file_bin_position', F_FileBinPosition, 1, False);
  Function_Add('file_bin_size', F_FileBinSize, 1, False);
  Function_Add('file_bin_seek', F_FileBinSeek, 2, False);
  Function_Add('file_bin_read_byte', F_FileBinReadByte, 1, False);
  Function_Add('file_bin_write_byte', F_FileBinWriteByte, 2, False);

  Function_Add('file_text_open_read', F_FileTextOpenRead, 1, False);
  Function_Add('file_text_open_write', F_FileTextOpenWrite, 1, False);
  Function_Add('file_text_open_append', F_FileTextOpenAppend, 1, False);
  Function_Add('file_text_close', F_FileTextClose, 1, False);
  Function_Add('file_text_read_string', F_FileTextReadString, 1, False);
  Function_Add('file_text_read_real', F_FileTextReadReal, 1, False);
  Function_Add('file_text_readln', F_FileTextReadln, 1, False);
  Function_Add('file_text_eof', F_FileTextEof, 1, False);
  Function_Add('file_text_eoln', F_FileTextEoln, 1, False);
  Function_Add('file_text_write_string', F_FileTextWriteString, 2, False);
  Function_Add('file_text_write_real', F_FileTextWriteReal, 2, False);
  Function_Add('file_text_writeln', F_FileTextWriteln, 1, False);

  Function_Add('file_open_read', F_FileOpenRead, 1, False);
  Function_Add('file_open_write', F_FileOpenWrite, 1, False);
  Function_Add('file_open_append', F_FileOpenAppend, 1, False);
  Function_Add('file_close', F_FileClose, 0, False);
  Function_Add('file_read_string', F_FileReadString, 0, False);
  Function_Add('file_read_real', F_FileReadReal, 0, False);
  Function_Add('file_readln', F_FileReadln, 0, False);
  Function_Add('file_eof', F_FileEof, 0, False);
  Function_Add('file_eoln', F_FileEoln, 0, False);
  Function_Add('file_write_string', F_FileWriteString, 1, False);
  Function_Add('file_write_real', F_FileWriteReal, 1, False);
  Function_Add('file_writeln', F_FileWriteln, 0, False);

  Function_Add('file_exists', F_FileExists, 1, False);
  Function_Add('file_delete', F_FileDelete, 1, False);
  Function_Add('file_rename', F_FileRename, 2, False);
  Function_Add('file_copy', F_FileCopy, 2, False);
  Function_Add('directory_exists', F_DirectoryExists, 1, False);
  Function_Add('directory_create', F_DirectoryCreate, 1, False);
  Function_Add('file_find_first', F_FileFindFirst, 2, False);
  Function_Add('file_find_next', F_FileFindNext, 0, False);
  Function_Add('file_find_close', F_FileFindClose, 0, False);
  Function_Add('file_attributes', F_FileAttributes, 2, False);

  Function_Add('filename_name', F_FileNameName, 1, False);
  Function_Add('filename_path', F_FileNamePath, 1, False);
  Function_Add('filename_dir', F_FileNameDir, 1, False);
  Function_Add('filename_drive', F_FileNameDrive, 1, False);
  Function_Add('filename_ext', F_FileNameExt, 1, False);
  Function_Add('filename_change_ext', F_FileNameChangeExt, 2, False);

  Function_Add('export_include_file', F_ExportIncludeFile, 1, False);
  Function_Add('export_include_file_location', F_ExportIncludeFileLocation, 2, False);
  Function_Add('discard_include_file', F_DiscardIncludeFile, 1, False);

  Function_Add('execute_program', F_ExecuteProgram, 3, False);
  Function_Add('execute_shell', F_ExecuteShell, 2, False);
  Function_Add('parameter_count', F_ParameterCount, 0, False);
  Function_Add('parameter_string', F_ParameterString, 1, False);
  Function_Add('environment_get_variable', F_EnvironmentGetVariable, 1, False);
  Function_Add('disk_free', F_DiskFree, -1, False);
  Function_Add('disk_size', F_DiskSize, -1, False);

  Function_Add('registry_write_string', F_RegistryWriteString, 2, False);
  Function_Add('registry_write_real', F_RegistryWriteReal, 2, False);
  Function_Add('registry_read_string', F_RegistryReadString, 1, False);
  Function_Add('registry_read_real', F_RegistryReadReal, 1, False);
  Function_Add('registry_exists', F_RegistryExists, 1, False);
  Function_Add('registry_write_string_ext', F_RegistryWriteStringExt, 3, False);
  Function_Add('registry_write_real_ext', F_RegistryWriteRealExt, 3, False);
  Function_Add('registry_read_string_ext', F_RegistryReadStringExt, 2, False);
  Function_Add('registry_read_real_ext', F_RegistryReadRealExt, 2, False);
  Function_Add('registry_exists_ext', F_RegistryExistsExt, 2, False);
  Function_Add('registry_set_root', F_RegistrySetRoot, 1, False);

  Function_Add('ini_open', F_IniOpen, 1, False);
  Function_Add('ini_close', F_IniClose, 0, False);
  Function_Add('ini_read_string', F_IniReadString, 3, False);
  Function_Add('ini_read_real', F_IniReadReal, 3, False);
  Function_Add('ini_write_string', F_IniWriteString, 3, False);
  Function_Add('ini_write_real', F_IniWriteReal, 3, False);
  Function_Add('ini_key_exists', F_IniKeyExists, 2, False);
  Function_Add('ini_section_exists', F_IniSectionExists, 1, False);
  Function_Add('ini_key_delete', F_IniKeyDelete, 2, False);
  Function_Add('ini_section_delete', F_IniSectionDelete, 1, False);
end;

initialization
  InitFileFunctions;

end.
