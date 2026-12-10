unit Help_Main;

{$mode delphi}

interface

uses
  SysUtils, Classes, Graphics, Support_Stream, Support_File, logger;

var
  HelpOpt_BgColor: TColor = clCream;
  HelpOpt_Mimic: Boolean = False;
  HelpOpt_Caption: string = 'Game Information';
  HelpOpt_Left: Integer = -1;
  HelpOpt_Top: Integer = -1;
  HelpOpt_Width: Integer = 600;
  HelpOpt_Height: Integer = 400;
  HelpOpt_Border: Boolean = True;
  HelpOpt_Sizeable: Boolean = True;
  HelpOpt_OnTop: Boolean = False;
  HelpOpt_Modal: Boolean = True;

procedure Help_Init;
function Help_Load(s: CStream): Boolean;
function Help_LoadFile(fname: string): Boolean;
procedure Help_Show;
function Help_IsVisible: Boolean;
procedure Help_Close;

implementation

uses
  Windows, Messages, Forms, Controls, StdCtrls,
  Graphics_Window;

const
  EM_STREAMIN      = WM_USER + 73;
  EM_SETBKGNDCOLOR = WM_USER + 67;
  SF_TEXT          = $0001;
  SF_RTF           = $0002;
  ES_MULTILINE     = $0004;
  ES_AUTOVSCROLL   = $0040;
  ES_READONLY      = $0800;

type
  TEditStreamCallback = function(dwCookie: DWORD_PTR; pbBuff: PByte; cb: LONG; var pcb: LONG): DWORD; stdcall;

  TEditStream = record
    dwCookie: DWORD_PTR;
    dwError: DWORD;
    pfnCallback: TEditStreamCallback;
  end;

  TRtfStreamCtx = record
    Data: PByte;
    Size: Integer;
    Pos: Integer;
  end;
  PRtfStreamCtx = ^TRtfStreamCtx;

  THelpForm = class(TForm)
  private
    FRichWnd: HWND;
    FMemo: TMemo;
    procedure EnsureViewer;
    procedure LoadContent(const data: TBytes);
  protected
    procedure Resize; override;
    procedure DoClose(var CloseAction: TCloseAction); override;
  public
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    constructor CreateHelp;
    destructor Destroy; override;
  end;

var
  HelpForm: THelpForm = nil;
  HelpData: TBytes = nil;
  HelpShowing: Boolean = False;
  RichEditLib: HMODULE = 0;
  RichEditClass: WideString = '';

function RtfStreamInCallback(dwCookie: DWORD_PTR; pbBuff: PByte; cb: LONG; var pcb: LONG): DWORD; stdcall;
var
  ctx: PRtfStreamCtx;
  avail: Integer;
begin
  ctx := PRtfStreamCtx(dwCookie);
  avail := ctx^.Size - ctx^.Pos;
  if avail <= 0 then
  begin
    pcb := 0;
    Result := 0;
    Exit;
  end;
  if cb < avail then
    avail := cb;
  Move((ctx^.Data + ctx^.Pos)^, pbBuff^, avail);
  Inc(ctx^.Pos, avail);
  pcb := avail;
  Result := 0;
end;

procedure EnsureRichEditLoaded;
begin
  if RichEditLib <> 0 then
    Exit;
  RichEditLib := LoadLibraryW('msftedit.dll');
  if RichEditLib <> 0 then
  begin
    RichEditClass := 'RICHEDIT50W';
    Exit;
  end;
  RichEditLib := LoadLibraryW('riched20.dll');
  if RichEditLib <> 0 then
    RichEditClass := 'RichEdit20W';
end;

{ THelpForm }

constructor THelpForm.CreateHelp;
begin
  inherited CreateNew(nil, 0);
  FRichWnd := 0;
  FMemo := nil;
  KeyPreview := True;
  OnKeyDown := FormKeyDown;
end;

destructor THelpForm.Destroy;
begin
  if FRichWnd <> 0 then
  begin
    DestroyWindow(FRichWnd);
    FRichWnd := 0;
  end;
  inherited Destroy;
end;

procedure THelpForm.EnsureViewer;
var
  style: DWORD;
begin
  HandleNeeded;
  if (FRichWnd <> 0) or (FMemo <> nil) then
    Exit;

  EnsureRichEditLoaded;
  if (RichEditLib <> 0) and (RichEditClass <> '') then
  begin
    style := WS_CHILD or WS_VISIBLE or WS_VSCROLL or ES_MULTILINE or ES_AUTOVSCROLL or ES_READONLY;
    FRichWnd := CreateWindowExW(0, PWideChar(RichEditClass), '', style,
      0, 0, ClientWidth, ClientHeight, Handle, 0, HInstance, nil);
    if FRichWnd <> 0 then
      Exit;
  end;

  FMemo := TMemo.Create(Self);
  FMemo.Parent := Self;
  FMemo.Align := alClient;
  FMemo.ReadOnly := True;
  FMemo.ScrollBars := ssVertical;
  FMemo.WordWrap := True;
end;

procedure THelpForm.LoadContent(const data: TBytes);
var
  es: TEditStream;
  ctx: TRtfStreamCtx;
  fmt: WPARAM;
  s: string;
begin
  EnsureViewer;
  if FRichWnd <> 0 then
  begin
    SendMessageW(FRichWnd, EM_SETBKGNDCOLOR, 0, ColorToRGB(HelpOpt_BgColor));
    if Length(data) > 0 then
    begin
      ctx.Data := @data[0];
      ctx.Size := Length(data);
      ctx.Pos := 0;
      es.dwCookie := DWORD_PTR(@ctx);
      es.dwError := 0;
      es.pfnCallback := RtfStreamInCallback;
      if (Length(data) >= 5) and (data[0] = Ord('{')) and (data[1] = Ord('\')) and
         (data[2] = Ord('r')) and (data[3] = Ord('t')) and (data[4] = Ord('f')) then
        fmt := SF_RTF
      else
        fmt := SF_TEXT;
      SendMessageW(FRichWnd, EM_STREAMIN, fmt, LPARAM(@es));
    end;
  end
  else if FMemo <> nil then
  begin
    FMemo.Color := HelpOpt_BgColor;
    SetLength(s, Length(data));
    if Length(data) > 0 then
      Move(data[0], s[1], Length(data));
    FMemo.Text := s;
  end;
end;

procedure THelpForm.Resize;
begin
  inherited Resize;
  if FRichWnd <> 0 then
    MoveWindow(FRichWnd, 0, 0, ClientWidth, ClientHeight, True);
end;

procedure THelpForm.DoClose(var CloseAction: TCloseAction);
begin
  HelpShowing := False;
  inherited DoClose(CloseAction);
end;

procedure THelpForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

procedure Help_Init;
begin
  HelpOpt_BgColor := clCream;
  HelpOpt_Mimic := False;
  HelpOpt_Caption := 'Game Information';
  HelpOpt_Left := -1;
  HelpOpt_Top := -1;
  HelpOpt_Width := 600;
  HelpOpt_Height := 400;
  HelpOpt_Border := True;
  HelpOpt_Sizeable := True;
  HelpOpt_OnTop := False;
  HelpOpt_Modal := True;
  SetLength(HelpData, 0);
end;

function Help_Load(s: CStream): Boolean;
var
  sc: CStream;
  ms: TMemoryStream;
begin
  Result := False;
  Help_Init;
  if s.ReadInteger = 800 then
  begin
    sc := s.ReadStreamC;
    try
      HelpOpt_BgColor := TColor(sc.ReadInteger);
      HelpOpt_Mimic := sc.ReadBoolean;
      HelpOpt_Caption := sc.ReadString;
      HelpOpt_Left := sc.ReadInteger;
      HelpOpt_Top := sc.ReadInteger;
      HelpOpt_Width := sc.ReadInteger;
      HelpOpt_Height := sc.ReadInteger;
      HelpOpt_Border := sc.ReadBoolean;
      HelpOpt_Sizeable := sc.ReadBoolean;
      HelpOpt_OnTop := sc.ReadBoolean;
      HelpOpt_Modal := sc.ReadBoolean;
      ms := sc.ReadStream;
      try
        SetLength(HelpData, ms.Size);
        if ms.Size > 0 then
        begin
          ms.Position := 0;
          ms.ReadBuffer(HelpData[0], ms.Size);
        end;
        try
          ms.Position := 0;
          ms.SaveToFile(File_TempDir + PathDelim + 'Help.rtf');
        except
        end;
      finally
        ms.Free;
      end;
      Result := True;
    finally
      sc.Free;
    end;
  end;
end;

function Help_LoadFile(fname: string): Boolean;
var
  fs: TFileStream;
begin
  Result := False;
  if not FileExists(fname) then
    Exit;
  try
    fs := TFileStream.Create(fname, fmOpenRead or fmShareDenyNone);
    try
      SetLength(HelpData, fs.Size);
      if fs.Size > 0 then
        fs.ReadBuffer(HelpData[0], fs.Size);
      Result := True;
    finally
      fs.Free;
    end;
  except
    Result := False;
  end;
end;

procedure Help_Show;
var
  w, h, l, t: Integer;
  mainFrm: TForm;
begin
  if HelpForm = nil then
    HelpForm := THelpForm.CreateHelp;

  HelpForm.Caption := HelpOpt_Caption;
  HelpForm.Color := HelpOpt_BgColor;

  if HelpOpt_Border then
  begin
    if HelpOpt_Sizeable then
      HelpForm.BorderStyle := bsSizeable
    else
      HelpForm.BorderStyle := bsSingle;
  end
  else
    HelpForm.BorderStyle := bsNone;

  if HelpOpt_OnTop then
    HelpForm.FormStyle := fsStayOnTop
  else
    HelpForm.FormStyle := fsNormal;

  if HelpOpt_Mimic then
  begin
    mainFrm := GR_Window_Get_Form;
    if mainFrm <> nil then
    begin
      l := mainFrm.Left;
      t := mainFrm.Top;
      w := mainFrm.Width;
      h := mainFrm.Height;
    end
    else
    begin
      w := HelpOpt_Width;
      h := HelpOpt_Height;
      l := HelpOpt_Left;
      t := HelpOpt_Top;
    end;
  end
  else
  begin
    w := HelpOpt_Width;
    h := HelpOpt_Height;
    if w > Screen.Width then w := Screen.Width;
    if h > Screen.Height then h := Screen.Height;
    l := HelpOpt_Left;
    t := HelpOpt_Top;
    if l < 0 then l := (Screen.Width - w) div 2;
    if t < 0 then t := (Screen.Height - h) div 2;
  end;

  HelpForm.Left := l;
  HelpForm.Top := t;
  HelpForm.Width := w;
  HelpForm.Height := h;
  HelpForm.LoadContent(HelpData);

  HelpShowing := True;
  if HelpOpt_Modal then
  begin
    HelpForm.ShowModal;
    HelpShowing := False;
  end
  else
    HelpForm.Show;
end;

function Help_IsVisible: Boolean;
begin
  Result := HelpShowing and (HelpForm <> nil) and HelpForm.Visible;
end;

procedure Help_Close;
begin
  if HelpForm <> nil then
  begin
    HelpForm.Close;
    HelpShowing := False;
  end;
end;

finalization
  if HelpForm <> nil then
    FreeAndNil(HelpForm);
  if RichEditLib <> 0 then
  begin
    FreeLibrary(RichEditLib);
    RichEditLib := 0;
  end;

end.
