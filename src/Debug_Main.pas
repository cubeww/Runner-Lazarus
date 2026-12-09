unit Debug_Main;

{$mode delphi}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ComCtrls, Grids,
  ExtCtrls, Menus, ActnList, PrintersDlgs;

type
  TDebugForm = class(TForm)
    WatchGrid: TStringGrid;
    ToolBar1: TToolBar;
    ImageList1: TImageList;
    RunBtn: TToolButton;
    PauseBtn: TToolButton;
    StepBtn: TToolButton;
    StopBtn: TToolButton;
    RestartBtn: TToolButton;
    StatusBar: TStatusBar;
    Timer1: TTimer;
    MainMenu1: TMainMenu;
    Run1: TMenuItem;
    Watch1: TMenuItem;
    Tools1: TMenuItem;
    ActionList1: TActionList;
    Action_Run: TAction;
    Run2: TMenuItem;
    Action_Pause: TAction;
    Action_Step: TAction;
    Action_Stop: TAction;
    Action_Restart: TAction;
    Pause1: TMenuItem;
    Step1: TMenuItem;
    N1: TMenuItem;
    Restart1: TMenuItem;
    Stop1: TMenuItem;
    ToolButton1: TToolButton;
    Action_Watch_Add: TAction;
    Action_Watch_Delete: TAction;
    Action_Watch_Change: TAction;
    Action_Watch_Clear: TAction;
    Action_Watch_Load: TAction;
    Action_Watch_Save: TAction;
    Add1: TMenuItem;
    Change1: TMenuItem;
    Delete1: TMenuItem;
    Clear1: TMenuItem;
    N2: TMenuItem;
    Load1: TMenuItem;
    Save1: TMenuItem;
    ToolButton2: TToolButton;
    ToolButton3: TToolButton;
    ToolButton4: TToolButton;
    ToolButton5: TToolButton;
    OpenDialog1: TOpenDialog;
    SaveDialog1: TSaveDialog;
    Action_Execute: TAction;
    ExecuteCode1: TMenuItem;
    Action_Speed: TAction;
    SetSpeed1: TMenuItem;
    Action_Show_Global: TAction;
    N3: TMenuItem;
    ShowGlobalVariables1: TMenuItem;
    Action_Show_Instances: TAction;
    ShowInstances1: TMenuItem;
    Action_Show_Local: TAction;
    ShowLocalVariables1: TMenuItem;
    Action_Show_Messages: TAction;
    ShowMessages1: TMenuItem;
    PrintDialog1: TPrintDialog;
    procedure FormCreate(Sender: TObject);
    procedure WatchGridDblClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure Timer1Timer(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure Action_RunExecute(Sender: TObject);
    procedure Action_PauseExecute(Sender: TObject);
    procedure Action_StepExecute(Sender: TObject);
    procedure Action_StopExecute(Sender: TObject);
    procedure Action_RestartExecute(Sender: TObject);
    procedure Action_Watch_AddExecute(Sender: TObject);
    procedure Action_Watch_DeleteExecute(Sender: TObject);
    procedure Action_Watch_ChangeExecute(Sender: TObject);
    procedure Action_Watch_ClearExecute(Sender: TObject);
    procedure Action_Watch_LoadExecute(Sender: TObject);
    procedure Action_Watch_SaveExecute(Sender: TObject);
    procedure Action_ExecuteExecute(Sender: TObject);
    procedure Action_SpeedExecute(Sender: TObject);
    procedure Action_Show_GlobalExecute(Sender: TObject);
    procedure Action_Show_InstancesExecute(Sender: TObject);
    procedure Action_Show_LocalExecute(Sender: TObject);
    procedure Action_Show_MessagesExecute(Sender: TObject);
  private
    { private declarations }
  public
    procedure UpdateTheActions;
  end;

var
  DebugForm: TDebugForm;

procedure UpdateDebugInfo;
procedure AddDebugMessage(str: string);

implementation

uses
  StdCtrls, Debug_Info,
  Run_Global, Run_Main, Run_Command,
  Room_Class, Instance_Class, Object_Main, Sprite_Main,
  Code_Main, Code_Exec, Code_Error, Code_Variable,
  Variable_Main, Variable_Class,
  Graphics_Window;

{$R *.lfm}

type
  RInfoRec = record
    form: TDebugInfoForm;
    id: Integer;
    name: string;
  end;

var
  MessageForm: TDebugInfoForm = nil;
  GlobalInfoForm: TDebugInfoForm = nil;
  InstanceInfoForm: TDebugInfoForm = nil;
  LocalInfo: array[0..100] of RInfoRec;
  LocalNumb: Integer = 0;
  CodeStr: string = '';

procedure UpdateInfoMemo(var memo: TMemo; str: string);
begin
  memo.Lines.BeginUpdate;
  memo.Text := str;
  memo.Lines.EndUpdate;
end;

function ValueToStr(val: RValue): string;
begin
  if val.kind <> VALUE_REAL then
    Result := val.str
  else
  begin
    if Abs(val.val - Round(val.val)) < 1e-12 then
      Result := IntToStr(Round(val.val))
    else if Abs(val.val * 100.0 - Round(val.val * 100.0)) < 1e-12 then
      Result := FloatToStrF(val.val, ffFixed, 10, 2)
    else if Abs(val.val * 10000.0 - Round(val.val * 10000.0)) < 1e-12 then
      Result := FloatToStrF(val.val, ffFixed, 10, 4)
    else if Abs(val.val * 1000000.0 - Round(val.val * 1000000.0)) < 1e-12 then
      Result := FloatToStrF(val.val, ffFixed, 10, 6)
    else if Abs(val.val * 100000000.0 - Round(val.val * 100000000.0)) < 1e-12 then
      Result := FloatToStrF(val.val, ffFixed, 10, 8)
    else
      Result := FloatToStrF(val.val, ffFixed, 10, 10);
  end;
end;

procedure AddVarToStr(var str: string; name: string; val: RValue);
var
  s: string;
  i: Integer;
begin
  s := name + ':';
  while Length(s) < 20 do
    s := s + ' ';
  s := s + ValueToStr(val);
  for i := 1 to Length(s) do
    if s[i] <> #0 then
      str := str + s[i];
  str := str + #13 + #10;
end;

procedure AddBuiltInVar(var str: string; inst: CInstance; name: string);
var
  val: RValue;
  i: Integer;
begin
  val.kind := VALUE_REAL;
  val.val := 0.0;
  val.str := '';
  for i := 0 to BuiltIn_Numb - 1 do
  begin
    if BuiltIn_Variables[i].name = name then
    begin
      BuiltIn_Variables[i].getroutine(inst, 0, val);
      Break;
    end;
  end;
  AddVarToStr(str, name, val);
end;

procedure UpdateGlobalInfo;
var
  str: string;
  inst: CInstance;
  i: Integer;
begin
  if GlobalInfoForm = nil then Exit;
  if not GlobalInfoForm.Visible then Exit;
  str := '';
  inst := CInstance.Create(0, 0, 0, 0);
  AddBuiltInVar(str, inst, 'mouse_x');
  AddBuiltInVar(str, inst, 'mouse_y');
  AddBuiltInVar(str, inst, 'mouse_button');
  AddBuiltInVar(str, inst, 'mouse_lastbutton');
  AddBuiltInVar(str, inst, 'keyboard_key');
  AddBuiltInVar(str, inst, 'keyboard_lastkey');
  AddBuiltInVar(str, inst, 'keyboard_lastchar');
  AddBuiltInVar(str, inst, 'keyboard_string');
  str := str + '________________________________' + #13 + #10;
  AddBuiltInVar(str, inst, 'score');
  AddBuiltInVar(str, inst, 'lives');
  AddBuiltInVar(str, inst, 'health');
  AddBuiltInVar(str, inst, 'room');
  AddBuiltInVar(str, inst, 'room_width');
  AddBuiltInVar(str, inst, 'room_height');
  AddBuiltInVar(str, inst, 'room_speed');
  AddBuiltInVar(str, inst, 'room_persistent');
  AddBuiltInVar(str, inst, 'cursor_sprite');
  str := str + '________________________________' + #13 + #10;
  AddBuiltInVar(str, inst, 'working_directory');
  AddBuiltInVar(str, inst, 'temp_directory');
  AddBuiltInVar(str, inst, 'program_directory');
  AddBuiltInVar(str, inst, 'secure_mode');
  AddBuiltInVar(str, inst, 'error_occurred');
  AddBuiltInVar(str, inst, 'error_last');
  inst.Free;
  str := str + '________________________________' + #13 + #10;
  for i := 0 to Variable_Global.numb - 1 do
    AddVarToStr(str, Code_Variable_Find_Name(Variable_Global.vars[i].ind), Variable_Global.vars[i].val);
  UpdateInfoMemo(GlobalInfoForm.InfoMemo, str);
end;

procedure ShowGlobalInfo;
begin
  if GlobalInfoForm = nil then
  begin
    GlobalInfoForm := TDebugInfoForm.Create(DebugForm);
    GlobalInfoForm.InfoMemo.AutoSize := True;
    GlobalInfoForm.InfoMemo.ScrollBars := ssVertical;
    GlobalInfoForm.Caption := 'Global Variables';
  end;
  if not GlobalInfoForm.Visible then
    GlobalInfoForm.Show;
end;

procedure UpdateLocalInfo(info: RInfoRec);
var
  inst, found: CInstance;
  i: Integer;
  str: string;
begin
  if info.form = nil then Exit;
  if not info.form.Visible then Exit;
  found := nil;
  for i := 0 to Run_Room.r_inumb - 1 do
  begin
    inst := Run_Room.GetInstance(i);
    if not inst.i_marked then
    begin
      if inst.i_id = info.id then
      begin
        found := inst;
        Break;
      end;
      if Object_Name(inst.i_objectindex) = info.name then
      begin
        found := inst;
        Break;
      end;
    end;
  end;
  if found = nil then
  begin
    info.form.InfoMemo.Text := 'NO SUCH INSTANCE EXISTS';
    Exit;
  end;
  str := '';
  AddBuiltInVar(str, found, 'x');
  AddBuiltInVar(str, found, 'y');
  AddBuiltInVar(str, found, 'direction');
  AddBuiltInVar(str, found, 'speed');
  AddBuiltInVar(str, found, 'hspeed');
  AddBuiltInVar(str, found, 'vspeed');
  AddBuiltInVar(str, found, 'friction');
  AddBuiltInVar(str, found, 'gravity');
  AddBuiltInVar(str, found, 'gravity_direction');
  str := str + '________________________________' + #13 + #10;
  AddBuiltInVar(str, found, 'id');
  AddBuiltInVar(str, found, 'object_index');
  AddBuiltInVar(str, found, 'sprite_index');
  AddBuiltInVar(str, found, 'image_index');
  AddBuiltInVar(str, found, 'image_single');
  AddBuiltInVar(str, found, 'image_speed');
  AddBuiltInVar(str, found, 'image_scale');
  AddBuiltInVar(str, found, 'mask_index');
  AddBuiltInVar(str, found, 'solid');
  AddBuiltInVar(str, found, 'visible');
  AddBuiltInVar(str, found, 'persistent');
  AddBuiltInVar(str, found, 'depth');
  str := str + '________________________________' + #13 + #10;
  AddBuiltInVar(str, found, 'path_index');
  AddBuiltInVar(str, found, 'path_position');
  AddBuiltInVar(str, found, 'path_orientation');
  AddBuiltInVar(str, found, 'path_scale');
  str := str + '________________________________' + #13 + #10;
  for i := 0 to found.i_vars.numb - 1 do
    AddVarToStr(str, Code_Variable_Find_Name(found.i_vars.vars[i].ind), found.i_vars.vars[i].val);
  UpdateInfoMemo(info.form.InfoMemo, str);
end;

procedure ShowLocalInfo;
var
  str: string;
  i: Integer;
begin
  str := '';
  if not InputQuery('Showing Local Variables.', 'Please provide the instance id or object name.', str) then
    Exit;
  i := 0;
  while (i < LocalNumb) and LocalInfo[i].form.Visible do
    Inc(i);
  if i = LocalNumb then
  begin
    if LocalNumb = 100 then Exit;
    LocalInfo[i].form := TDebugInfoForm.Create(DebugForm);
    LocalInfo[i].form.InfoMemo.AutoSize := True;
    LocalInfo[i].form.InfoMemo.ScrollBars := ssVertical;
    Inc(LocalNumb);
  end;
  try
    LocalInfo[i].name := str;
    LocalInfo[i].id := StrToIntDef(str, -1);
  except
    LocalInfo[i].name := str;
    LocalInfo[i].id := -1;
  end;
  LocalInfo[i].form.Caption := 'Local Variables for ' + str;
  if not LocalInfo[i].form.Visible then
    LocalInfo[i].form.Show;
end;

procedure UpdateInstanceInfo;
var
  str: string;
  i: Integer;
  inst: CInstance;
begin
  if InstanceInfoForm = nil then Exit;
  if not InstanceInfoForm.Visible then Exit;
  str := '   Id     Object Name    Sprite Name'#13#10'____________________________________'#13#10;
  for i := 0 to Run_Room.r_inumb - 1 do
  begin
    inst := Run_Room.GetInstance(i);
    if not inst.i_marked then
      str := str + Format('%6d %14s %14s', [inst.i_id, Object_Name(inst.i_objectindex), Sprite_Name(inst.i_spriteindex)]) + #13 + #10;
  end;
  UpdateInfoMemo(InstanceInfoForm.InfoMemo, str);
end;

procedure ShowInstanceInfo;
begin
  if InstanceInfoForm = nil then
  begin
    InstanceInfoForm := TDebugInfoForm.Create(DebugForm);
    InstanceInfoForm.InfoMemo.AutoSize := True;
    InstanceInfoForm.InfoMemo.ScrollBars := ssVertical;
    InstanceInfoForm.Caption := 'All Instances';
  end;
  if not InstanceInfoForm.Visible then
    InstanceInfoForm.Show;
end;

procedure ShowMessages;
begin
  if MessageForm = nil then
  begin
    MessageForm := TDebugInfoForm.Create(DebugForm);
    MessageForm.InfoMemo.AutoSize := True;
    MessageForm.InfoMemo.ScrollBars := ssVertical;
    MessageForm.Caption := 'Messages';
  end;
  if not MessageForm.Visible then
    MessageForm.Show;
end;

procedure ComputeFormula;
var
  i: Integer;
  code: CCode;
  inst: CInstance;
  val: RValue;
begin
  Code_Error_DoShow := False;
  for i := 1 to DebugForm.WatchGrid.RowCount - 2 do
  begin
    code := CCode.Create(DebugForm.WatchGrid.Cells[0, i], True);
    if code.Compile then
    begin
      inst := CInstance.Create(0, 0, 0, 0);
      Code_Execute_Special(inst, inst, code, val);
      inst.Free;
      DebugForm.WatchGrid.Cells[1, i] := ValueToStr(val);
    end
    else
      DebugForm.WatchGrid.Cells[1, i] := 'COMPILE ERROR';
    code.Free;
  end;
  Code_Error_DoShow := True;
end;

procedure AddFormula;
var
  str: string;
begin
  str := '';
  if InputQuery('Provide an expression.', 'Please type in the expression', str) then
  begin
    if str <> '' then
    begin
      DebugForm.WatchGrid.RowCount := DebugForm.WatchGrid.RowCount + 1;
      DebugForm.WatchGrid.Cells[0, DebugForm.WatchGrid.RowCount - 2] := str;
    end;
  end;
end;

procedure ChangeFormula;
var
  ind: Integer;
  str: string;
begin
  ind := DebugForm.WatchGrid.Selection.Top;
  if ind = DebugForm.WatchGrid.RowCount - 1 then
  begin
    AddFormula;
  end
  else
  begin
    str := DebugForm.WatchGrid.Cells[0, ind];
    if InputQuery('Provide an expression.', 'Please type in the expression', str) then
      DebugForm.WatchGrid.Cells[0, ind] := str;
  end;
end;

procedure DeleteFormula;
var
  ind, i: Integer;
begin
  ind := DebugForm.WatchGrid.Selection.Top;
  if ind = DebugForm.WatchGrid.RowCount - 1 then Exit;
  for i := ind to DebugForm.WatchGrid.RowCount - 3 do
  begin
    DebugForm.WatchGrid.Cells[0, i] := DebugForm.WatchGrid.Cells[0, i + 1];
    DebugForm.WatchGrid.Cells[1, i] := DebugForm.WatchGrid.Cells[1, i + 1];
  end;
  DebugForm.WatchGrid.Cells[0, DebugForm.WatchGrid.RowCount - 2] := '';
  DebugForm.WatchGrid.Cells[1, DebugForm.WatchGrid.RowCount - 2] := '';
  DebugForm.WatchGrid.RowCount := DebugForm.WatchGrid.RowCount - 1;
end;

procedure DeleteAllFormula;
var
  i: Integer;
begin
  for i := 1 to DebugForm.WatchGrid.RowCount - 2 do
  begin
    DebugForm.WatchGrid.Cells[0, i] := '';
    DebugForm.WatchGrid.Cells[1, i] := '';
  end;
  DebugForm.WatchGrid.RowCount := 2;
end;

procedure UpdateMouseId;
var
  str: string;
  mx, my, i: Integer;
  inst: CInstance;
begin
  str := '';
  mx := GR_Window_Views_Mouse_Get_X;
  my := GR_Window_Views_Mouse_Get_Y;
  for i := 0 to Run_Room.r_inumb - 1 do
  begin
    inst := Run_Room.GetInstance(i);
    if not inst.i_marked then
      if inst.Collision_Point(mx, my, True) then
        str := IntToStr(inst.i_id);
  end;
  DebugForm.StatusBar.Panels[2].Text := 'mouse id: ' + str;
end;

procedure UpdateDebugInfo;
var
  i: Integer;
begin
  if DebugForm = nil then Exit;
  if not DebugForm.Visible then Exit;
  DebugForm.StatusBar.Panels[0].Text := IntToStr(FPS) + ' fps';
  DebugForm.StatusBar.Panels[1].Text := IntToStr(Run_Room.r_inumb) + ' inst';
  UpdateMouseId;
  ComputeFormula;
  UpdateGlobalInfo;
  for i := 0 to LocalNumb - 1 do
    UpdateLocalInfo(LocalInfo[i]);
  UpdateInstanceInfo;
end;

procedure AddDebugMessage(str: string);
begin
  if DebugForm = nil then Exit;
  if MessageForm = nil then
  begin
    MessageForm := TDebugInfoForm.Create(DebugForm);
    MessageForm.Caption := 'Messages';
  end;
  MessageForm.InfoMemo.Lines.Add(str);
  MessageForm.InfoMemo.Lines.Add('');
end;

{ TDebugForm }

procedure TDebugForm.FormCreate(Sender: TObject);
begin
  Left := 10;
  Top := 10;
  WatchGrid.Cells[0, 0] := 'Expression';
  WatchGrid.Cells[1, 0] := 'Value';
end;

procedure TDebugForm.FormShow(Sender: TObject);
begin
  Timer1.Enabled := True;
end;

procedure TDebugForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  Action_StopExecute(Sender);
end;

procedure TDebugForm.Timer1Timer(Sender: TObject);
begin
  UpdateMouseId;
  UpdateDebugInfo;
  UpdateTheActions;
end;

procedure TDebugForm.WatchGridDblClick(Sender: TObject);
begin
  ChangeFormula;
  UpdateDebugInfo;
end;

procedure TDebugForm.UpdateTheActions;
begin
  Action_Run.Enabled := Run_Running and Run_Paused;
  Action_Pause.Enabled := Run_Running and (not Run_Paused);
  Action_Step.Enabled := Run_Running and Run_Paused;
  Action_Restart.Enabled := Run_Running;
  Action_Stop.Enabled := Run_Running;
end;

procedure TDebugForm.Action_RunExecute(Sender: TObject);
begin
  if Run_Running and Run_Paused then
    Run_Paused := False;
end;

procedure TDebugForm.Action_PauseExecute(Sender: TObject);
begin
  if Run_Running and (not Run_Paused) then
  begin
    Run_Pause;
    UpdateActions;
  end;
end;

procedure TDebugForm.Action_StepExecute(Sender: TObject);
begin
  if Run_Running and Run_Paused then
    Run_Step;
end;

procedure TDebugForm.Action_StopExecute(Sender: TObject);
begin
  if Run_Running then
    Run_Stop;
end;

procedure TDebugForm.Action_RestartExecute(Sender: TObject);
begin
  if Run_Running then
  begin
    Command_RestartGame;
    if Run_Paused then
      Run_Start;
  end;
end;

procedure TDebugForm.Action_Watch_AddExecute(Sender: TObject);
begin
  AddFormula;
  UpdateDebugInfo;
end;

procedure TDebugForm.Action_Watch_DeleteExecute(Sender: TObject);
begin
  DeleteFormula;
end;

procedure TDebugForm.Action_Watch_ChangeExecute(Sender: TObject);
begin
  ChangeFormula;
  UpdateDebugInfo;
end;

procedure TDebugForm.Action_Watch_ClearExecute(Sender: TObject);
begin
  DeleteAllFormula;
end;

procedure TDebugForm.Action_Watch_LoadExecute(Sender: TObject);
var
  f: TextFile;
  str: string;
begin
  if OpenDialog1.Execute then
  begin
    AssignFile(f, OpenDialog1.FileName);
    Reset(f);
    while not Eof(f) do
    begin
      ReadLn(f, str);
      WatchGrid.RowCount := WatchGrid.RowCount + 1;
      WatchGrid.Cells[0, WatchGrid.RowCount - 2] := str;
    end;
    CloseFile(f);
    UpdateDebugInfo;
  end;
end;

procedure TDebugForm.Action_Watch_SaveExecute(Sender: TObject);
var
  f: TextFile;
  i: Integer;
begin
  if SaveDialog1.Execute then
  begin
    AssignFile(f, SaveDialog1.FileName);
    Rewrite(f);
    for i := 1 to WatchGrid.RowCount - 2 do
      WriteLn(f, WatchGrid.Cells[0, i]);
    CloseFile(f);
  end;
end;

procedure TDebugForm.Action_ExecuteExecute(Sender: TObject);
var
  code: CCode;
  inst: CInstance;
  val: RValue;
begin
  if InputQuery('Execute some code.', 'Please type in the code', CodeStr) then
  begin
    if CodeStr <> '' then
    begin
      code := CCode.Create(CodeStr, False);
      if not code.Compile then
      begin
        ShowMessage('COMPILE ERROR');
        code.Free;
      end
      else
      begin
        inst := CInstance.Create(0, 0, 0, 0);
        Code_Execute_Special(inst, inst, code, val);
        inst.Free;
        code.Free;
      end;
    end;
  end;
end;

procedure TDebugForm.Action_SpeedExecute(Sender: TObject);
var
  str: string;
  sp: Integer;
begin
  str := IntToStr(Run_Room.r_speed);
  if InputQuery('Changing Game Speed.', 'Please provide the new speed', str) then
  begin
    try
      sp := StrToInt(str);
    except
      sp := Run_Room.r_speed;
    end;
    Run_Room.r_speed := sp;
  end;
end;

procedure TDebugForm.Action_Show_GlobalExecute(Sender: TObject);
begin
  ShowGlobalInfo;
  UpdateDebugInfo;
end;

procedure TDebugForm.Action_Show_InstancesExecute(Sender: TObject);
begin
  ShowInstanceInfo;
  UpdateDebugInfo;
end;

procedure TDebugForm.Action_Show_LocalExecute(Sender: TObject);
begin
  ShowLocalInfo;
  UpdateDebugInfo;
end;

procedure TDebugForm.Action_Show_MessagesExecute(Sender: TObject);
begin
  ShowMessages;
  UpdateDebugInfo;
end;

end.
