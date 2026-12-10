unit Script_Class;

{$mode delphi}

interface

uses
  SysUtils, Classes, Code_Main, Support_Stream;

type
  CScript = class
  public
    s_text: string;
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
  s_text := '';
  Clear;
end;

destructor CScript.Destroy;
begin
  Clear;
  inherited Destroy;
end;

procedure CScript.Clear;
begin
  s_text := '';
  code.Free;
  code := nil;
end;

function CScript.LoadFromStream(s: CStream): Boolean;
begin
  Result := False;
  Clear;
  if s.ReadInteger = 800 then
  begin
    s_text := s.ReadString;
    Result := True;
  end;
end;

function CScript.Compile: Boolean;
begin
  if code <> nil then
    FreeAndNil(code);
  code := CCode.Create(s_text, False);
  Result := code.Compile;
end;

function CScript.GetText: string;
begin
  Result := s_text;
end;

end.
