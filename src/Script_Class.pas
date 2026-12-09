unit Script_Class;

{$mode delphi}

interface

uses
  SysUtils, Classes, Code_Main, Support_Stream;

type
  CScript = class
  public
    data: CStream;
    code: CCode;
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function LoadFromStream(s: CStream): Boolean;
    function Compile: Boolean;
    function GetText: string;
  end;

implementation

constructor CScript.Create;
begin
  inherited Create;
  code := nil;
  data := nil;
  Clear;
end;

destructor CScript.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure CScript.Clear;
begin
  data.Free;
  code.Free;
  code := nil;
  data := nil;
end;

function CScript.LoadFromStream(s: CStream): Boolean;
var
  ms: TMemoryStream;
begin
  Result := False;
  Clear;
  if s.ReadInteger = 400 then
  begin
    ms := s.ReadStreamC;
    data := CStream.Create;
    data.CopyFrom(ms, 0);
    ms.Free;
    Result := True;
  end;
end;

function CScript.Compile: Boolean;
var
  txt: string;
begin
  txt := GetText;
  code := CCode.Create(txt, False);
  Result := code.Compile;
  txt := '';
  SetLength(txt, 0);
end;

function CScript.GetText: string;
var
  tmp: CStream;
begin
  Result := '';
  if data <> nil then
  begin
    tmp := CStream.Create;
    tmp.CopyFrom(data, 0);
    tmp.Decrypt(12345, 0, 0);
    tmp.Position := 0;
    Result := tmp.ReadString;
    tmp.Free;
  end;
end;

end.
