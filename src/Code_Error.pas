unit Code_Error;

{$mode delphi}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons,
  Code_Main;

type
  TErrorForm = class(TForm)
    ErrorMemo: TMemo;
    IgnoreBtn: TBitBtn;
    AbortBtn: TBitBtn;
    ClearBtn: TBitBtn;
    CopyBtn: TBitBtn;
    procedure CopyBtnClick(Sender: TObject);
    procedure ClearBtnClick(Sender: TObject);
  private
    { private declarations }
  public
    { public declarations }
  end;

var
  ErrorForm: TErrorForm;
  Code_Error_String: string;
  Code_Error_DoShow: Boolean = True;
  Display_Error_Message: string = '';
  Display_Error_Occurred: Boolean = False;

procedure Code_Report_Error(code: CCode; pos: Integer; str: string);
procedure Error_Show(str: string; abort: Boolean);
procedure Error_Show_Action(str: string; abort: Boolean);

implementation

uses
  Run_Global, Option_Main, Graphics_Window, IO_Main, Event_Name,
  Object_Main, Timeline_Main, logger;

{$R *.lfm}

var
  AbortError: Boolean = False;

function ShowForm(str: string; canignore: Boolean): Boolean;
var
  s: string;
  i: Integer;
begin
  if GR_Window_Get_Fullscreen then
    GR_Window_Set_Fullscreen(False);
  ErrorForm.ErrorMemo.Lines.Add('');
  ErrorForm.ErrorMemo.Lines.Add('___________________________________________');
  s := '';
  for i := 1 to Length(str) do
  begin
    if str[i] = #13 then
    begin
      ErrorForm.ErrorMemo.Lines.Add(s);
      s := '';
    end
    else if str[i] <> #10 then
      s := s + str[i];
  end;
  ErrorForm.ErrorMemo.Lines.Add(s);
  ErrorForm.IgnoreBtn.Visible := canignore;
  Result := ErrorForm.ShowModal <> mrIgnore;
end;

procedure Code_Report_Error(code: CCode; pos: Integer; str: string);
var
  txt: string;
  linestr: string;
  line: Integer;
  col: Integer;
  i: Integer;
begin
  if G_Code_Error_Occured then Exit;
  G_Code_Error_Occured := True;
  Code_Error_String := '';
  txt := code.GetText;
  if pos < 1 then pos := 1;
  if pos > Length(txt) then pos := Length(txt);

  col := 0;
  line := 1;
  i := 1;
  while i <= pos do
  begin
    if (txt[i] = #13) or (txt[i] = #10) then
    begin
      Inc(line);
      col := 0;
      if (i < pos - 1) and (txt[i] = #13) and (txt[i + 1] = #10) then
        Inc(i);
    end
    else
      Inc(col);
    Inc(i);
  end;

  linestr := '';
  i := pos;
  if Length(txt) > 0 then
  begin
    while (i > 1) and (txt[i - 1] <> #13) and (txt[i - 1] <> #10) do
      Dec(i);
    while (i <= Length(txt)) and (txt[i] <> #13) and (txt[i] <> #10) do
    begin
      linestr := linestr + txt[i];
      Inc(i);
    end;
  end;

  if code.kind = CODE_PROGRAM then
  begin
    Code_Error_String :=
      'Error in code at line ' + IntToStr(line) + ':' + #13 +
      '   ' + linestr + #13 + #13 +
      'at position ' + IntToStr(col) + ': ' + str;
  end
  else
  begin
    Code_Error_String :=
      'Error in expression:' + txt + #13 +
      ' position ' + IntToStr(col) + ': ' + str;
  end;

  Log.LogError(Code_Error_String, 'Code_Report_Error');
  txt := '';
  SetLength(txt, 0);
end;

procedure Error_Show(str: string; abort: Boolean);
begin
  if AbortError then Exit;
  if Option_AbortErrors then abort := True;
  if Option_DisplayErrors then
  begin
    if abort then
      ShowForm(str, False)
    else
      abort := ShowForm(str, True);
  end;
  IO_Clear;
  Log.LogError(str, 'Error_Show');
  Display_Error_Message := str;
  Display_Error_Occurred := True;
  if abort then
  begin
    AbortError := True;
    New_Room := -400;
    Application.Terminate;
  end;
end;

procedure Error_Show_Action(str: string; abort: Boolean);
var
  s: string;
  evname: string;
begin
  if abort then
    s := 'FATAL '
  else
    s := '';

  if Current_Event_Type = 100000 then
  begin
    s := s + 'ERROR in' + #13 + #10 +
         'action number ' + IntToStr(Current_Action_Index + 1) + #13 + #10 +
         'at time step ' + IntToStr(Current_Event_Number) + #13 + #10 +
         'of time line ' + TimeLine_Name(Current_Object) + ':' + #13 + #10 + #13 + #10 +
         str;
  end
  else
  begin
    evname := Get_Event_Name(Current_Event_Type, Current_Event_Number);
    s := s + 'ERROR in' + #13 + #10 +
         'action number ' + IntToStr(Current_Action_Index + 1) + #13 + #10 +
         'of ' + evname + #13 + #10 +
         'for object ' + Object_Name(Current_Object) + ':' + #13 + #10 + #13 + #10 +
         str;
  end;

  Error_Show(s, abort);
end;

procedure TErrorForm.CopyBtnClick(Sender: TObject);
begin
  ErrorMemo.SelectAll;
  ErrorMemo.CopyToClipboard;
  ErrorMemo.SelLength := 0;
end;

procedure TErrorForm.ClearBtnClick(Sender: TObject);
begin
  ErrorMemo.Lines.Clear;
end;

end.
