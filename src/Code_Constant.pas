unit Code_Constant;

{$mode delphi}

interface

uses
  Code_Main, Support_Stream;

procedure Constant_Clear;
function Constant_Load(s: CStream): Boolean;
function Code_Constant_Find(name: string; var val: RValue): Boolean;
function Code_Constant_Add(name, valstr: string): Boolean;
function Code_Constant_Prepare: Boolean;

implementation

uses
  SysUtils, Dialogs,
  Object_Main, Sprite_Main, Sound_Main, Background_Main, Path_Main,
  Font_Main, Timeline_Main, Script_Main, Room_Main, Trigger_Main,
  Instance_Class, Code_Exec;

var
  const_names: array of string;
  const_values: array of RValue;
  const_numb: Integer = 0;
  game_const_numb: Integer = 0;
  game_const_names: array of string;
  game_const_vals: array of string;

procedure Constant_Clear;
begin
  SetLength(game_const_names, 0);
  SetLength(game_const_vals, 0);
  game_const_numb := 0;
end;

function Constant_Load(s: CStream): Boolean;
var
  i: Integer;
begin
  Result := False;
  Constant_Clear;
  if s.ReadInteger = 800 then
  begin
    game_const_numb := s.ReadInteger;
    SetLength(game_const_names, game_const_numb);
    SetLength(game_const_vals, game_const_numb);
    for i := 0 to game_const_numb - 1 do
    begin
      game_const_names[i] := s.ReadString;
      game_const_vals[i] := s.ReadString;
    end;
    Result := True;
  end;
end;

procedure AddConstant(name: string; val: RValue);
begin
  if Length(const_names) <= const_numb then
  begin
    SetLength(const_names, const_numb + 10);
    SetLength(const_values, const_numb + 10);
  end;
  Inc(const_numb);
  const_names[const_numb - 1] := name;
  const_values[const_numb - 1] := val;
end;

procedure AddRealConstant(name: string; val: Real);
var
  v: RValue;
begin
  v.kind := VALUE_REAL;
  v.val := val;
  v.str := '';
  AddConstant(name, v);
end;

function CheckConstName(name: string): Boolean;
var
  i, len: Integer;
  ch: Char;
begin
  Result := False;
  len := Length(name);
  if len = 0 then
    Exit;
  ch := name[1];
  if not (((ch >= 'a') and (ch <= 'z')) or
          ((ch >= 'A') and (ch <= 'Z')) or
          (ch = '_')) then
    Exit;
  for i := 2 to len do
  begin
    ch := name[i];
    if not (((ch >= 'a') and (ch <= 'z')) or
            ((ch >= 'A') and (ch <= 'Z')) or
            ((ch >= '0') and (ch <= '9')) or
            (ch = '_')) then
      Exit;
  end;
  Result := True;
end;

function ComputeConstValue(valstr: string; var val: RValue): Boolean;
var
  code: CCode;
  inst: CInstance;
begin
  Result := False;
  code := CCode.Create(valstr, True);
  try
    if code.Compile then
    begin
      inst := CInstance.Create(0.0, 0.0, 0, 0);
      try
        Result := Code_Execute_Special(inst, inst, code, val);
      finally
        inst.Free;
      end;
    end;
  finally
    code.Free;
  end;
end;

function Code_Constant_Find(name: string; var val: RValue): Boolean;
var
  ind, i: Integer;
begin
  Result := True;
  val.kind := VALUE_REAL;

  ind := Object_Find(name);
  if ind >= 0 then
  begin
    val.val := ind;
    Exit;
  end;

  ind := Sprite_Find(name);
  if ind >= 0 then
  begin
    val.val := ind;
    Exit;
  end;

  ind := Sound_Find(name);
  if ind >= 0 then
  begin
    val.val := ind;
    Exit;
  end;

  ind := Background_Find(name);
  if ind >= 0 then
  begin
    val.val := ind;
    Exit;
  end;

  ind := Path_Find(name);
  if ind >= 0 then
  begin
    val.val := ind;
    Exit;
  end;

  ind := Font_Find(name);
  if ind >= 0 then
  begin
    val.val := ind;
    Exit;
  end;

  ind := TimeLine_Find(name);
  if ind >= 0 then
  begin
    val.val := ind;
    Exit;
  end;

  ind := Script_Find(name);
  if ind >= 0 then
  begin
    val.val := ind;
    Exit;
  end;

  ind := Room_Find(name);
  if ind >= 0 then
  begin
    val.val := ind;
    Exit;
  end;

  ind := Trigger_Find(name);
  if ind >= 0 then
  begin
    val.val := ind;
    Exit;
  end;

  for i := const_numb - 1 downto 0 do
  begin
    if const_names[i] = name then
    begin
      val := const_values[i];
      Exit;
    end;
  end;

  Result := False;
end;

function Code_Constant_Add(name, valstr: string): Boolean;
var
  nm: string;
  val: RValue;
begin
  Result := False;
  nm := Trim(name);
  if not CheckConstName(nm) then
    Exit;
  if ComputeConstValue(valstr, val) then
  begin
    AddConstant(nm, val);
    Result := True;
  end
  else
    ShowMessage('Value for constant ' + nm + '  is not valid.');
end;

function Code_Constant_Prepare: Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to game_const_numb - 1 do
  begin
    if not Code_Constant_Add(game_const_names[i], game_const_vals[i]) then
      Exit;
  end;
  Result := True;
end;

initialization
  SetLength(const_names, 0);
  SetLength(const_values, 0);
  const_numb := 0;

  // OS, device, browser, message box, and charset constants
  AddRealConstant('os_unknown', -1.0);
  AddRealConstant('os_win32', 0.0);
  AddRealConstant('os_win64', 1.0);
  AddRealConstant('os_macosx', 2.0);
  AddRealConstant('os_psp', 3.0);
  AddRealConstant('os_ios', 4.0);
  AddRealConstant('os_android', 5.0);
  AddRealConstant('os_linux', 6.0);
  AddRealConstant('device_ios_unknown', -1.0);
  AddRealConstant('device_ios_iphone', 0.0);
  AddRealConstant('device_ios_iphone_retina', 1.0);
  AddRealConstant('device_ios_ipad', 2.0);
  AddRealConstant('browser_not_a_browser', -1.0);
  AddRealConstant('browser_unknown', 0.0);
  AddRealConstant('browser_ie', 1.0);
  AddRealConstant('browser_firefox', 2.0);
  AddRealConstant('browser_chrome', 3.0);
  AddRealConstant('browser_safari', 4.0);
  AddRealConstant('browser_safari_mobile', 5.0);
  AddRealConstant('browser_opera', 6.0);
  AddRealConstant('text_type', 0.0);
  AddRealConstant('button_type', 1.0);
  AddRealConstant('input_type', 2.0);
  AddRealConstant('ANSI_CHARSET', 0.0);
  AddRealConstant('DEFAULT_CHARSET', 1.0);
  AddRealConstant('EASTEUROPE_CHARSET', 238.0);
  AddRealConstant('RUSSIAN_CHARSET', 204.0);
  AddRealConstant('SYMBOL_CHARSET', 2.0);
  AddRealConstant('SHIFTJIS_CHARSET', 128.0);
  AddRealConstant('HANGEUL_CHARSET', 129.0);
  AddRealConstant('GB2312_CHARSET', 134.0);
  AddRealConstant('CHINESEBIG5_CHARSET', 136.0);
  AddRealConstant('JOHAB_CHARSET', 130.0);
  AddRealConstant('HEBREW_CHARSET', 177.0);
  AddRealConstant('ARABIC_CHARSET', 178.0);
  AddRealConstant('GREEK_CHARSET', 161.0);
  AddRealConstant('TURKISH_CHARSET', 162.0);
  AddRealConstant('VIETNAMESE_CHARSET', 163.0);
  AddRealConstant('THAI_CHARSET', 222.0);
  AddRealConstant('MAC_CHARSET', 77.0);
  AddRealConstant('BALTIC_CHARSET', 186.0);
  AddRealConstant('OEM_CHARSET', 255.0);

  // Special instance targets and general constants
  AddRealConstant('self', -1.0);
  AddRealConstant('other', -2.0);
  AddRealConstant('all', -3.0);
  AddRealConstant('noone', -4.0);
  AddRealConstant('global', -5.0);
  AddRealConstant('local', -7.0);
  AddRealConstant('true', 1.0);
  AddRealConstant('false', 0.0);
  AddRealConstant('pi', 3.141592653589793238);

  // Primitive types
  AddRealConstant('pr_pointlist', 1.0);
  AddRealConstant('pr_linelist', 2.0);
  AddRealConstant('pr_linestrip', 3.0);
  AddRealConstant('pr_trianglelist', 4.0);
  AddRealConstant('pr_trianglestrip', 5.0);
  AddRealConstant('pr_trianglefan', 6.0);

  // Colors
  AddRealConstant('c_aqua', 16776960.0);
  AddRealConstant('c_black', 0.0);
  AddRealConstant('c_blue', 16711680.0);
  AddRealConstant('c_dkgray', 4210752.0);
  AddRealConstant('c_fuchsia', 16711935.0);
  AddRealConstant('c_gray', 8421504.0);
  AddRealConstant('c_green', 32768.0);
  AddRealConstant('c_lime', 65280.0);
  AddRealConstant('c_ltgray', 12632256.0);
  AddRealConstant('c_maroon', 128.0);
  AddRealConstant('c_navy', 8388608.0);
  AddRealConstant('c_olive', 32896.0);
  AddRealConstant('c_purple', 8388736.0);
  AddRealConstant('c_red', 255.0);
  AddRealConstant('c_silver', 12632256.0);
  AddRealConstant('c_teal', 8421376.0);
  AddRealConstant('c_white', 16777215.0);
  AddRealConstant('c_yellow', 65535.0);
  AddRealConstant('c_orange', 4235519.0);

  // Blend modes
  AddRealConstant('bm_normal', 0.0);
  AddRealConstant('bm_add', 1.0);
  AddRealConstant('bm_max', 2.0);
  AddRealConstant('bm_subtract', 3.0);
  AddRealConstant('bm_zero', 1.0);
  AddRealConstant('bm_one', 2.0);
  AddRealConstant('bm_src_color', 3.0);
  AddRealConstant('bm_inv_src_color', 4.0);
  AddRealConstant('bm_src_alpha', 5.0);
  AddRealConstant('bm_inv_src_alpha', 6.0);
  AddRealConstant('bm_dest_alpha', 7.0);
  AddRealConstant('bm_inv_dest_alpha', 8.0);
  AddRealConstant('bm_dest_color', 9.0);
  AddRealConstant('bm_inv_dest_color', 10.0);
  AddRealConstant('bm_src_alpha_sat', 11.0);

  // Sound effects
  AddRealConstant('se_none', 0.0);
  AddRealConstant('se_chorus', 1.0);
  AddRealConstant('se_echo', 2.0);
  AddRealConstant('se_flanger', 4.0);
  AddRealConstant('se_gargle', 8.0);
  AddRealConstant('se_reverb', 16.0);
  AddRealConstant('se_compressor', 32.0);
  AddRealConstant('se_equalizer', 64.0);

  // Text alignment
  AddRealConstant('fa_left', 0.0);
  AddRealConstant('fa_center', 1.0);
  AddRealConstant('fa_right', 2.0);
  AddRealConstant('fa_top', 0.0);
  AddRealConstant('fa_middle', 1.0);
  AddRealConstant('fa_bottom', 2.0);

  // Mouse buttons
  AddRealConstant('mb_any', -1.0);
  AddRealConstant('mb_none', 0.0);
  AddRealConstant('mb_left', 1.0);
  AddRealConstant('mb_right', 2.0);
  AddRealConstant('mb_middle', 3.0);

  // Virtual keys
  AddRealConstant('vk_nokey', 0.0);
  AddRealConstant('vk_anykey', 1.0);
  AddRealConstant('vk_enter', 13.0);
  AddRealConstant('vk_return', 13.0);
  AddRealConstant('vk_shift', 16.0);
  AddRealConstant('vk_control', 17.0);
  AddRealConstant('vk_alt', 18.0);
  AddRealConstant('vk_escape', 27.0);
  AddRealConstant('vk_space', 32.0);
  AddRealConstant('vk_backspace', 8.0);
  AddRealConstant('vk_tab', 9.0);
  AddRealConstant('vk_pause', 19.0);
  AddRealConstant('vk_printscreen', 44.0);
  AddRealConstant('vk_left', 37.0);
  AddRealConstant('vk_right', 39.0);
  AddRealConstant('vk_up', 38.0);
  AddRealConstant('vk_down', 40.0);
  AddRealConstant('vk_home', 36.0);
  AddRealConstant('vk_end', 35.0);
  AddRealConstant('vk_delete', 46.0);
  AddRealConstant('vk_insert', 45.0);
  AddRealConstant('vk_pageup', 33.0);
  AddRealConstant('vk_pagedown', 34.0);
  AddRealConstant('vk_f1', 112.0);
  AddRealConstant('vk_f2', 113.0);
  AddRealConstant('vk_f3', 114.0);
  AddRealConstant('vk_f4', 115.0);
  AddRealConstant('vk_f5', 116.0);
  AddRealConstant('vk_f6', 117.0);
  AddRealConstant('vk_f7', 118.0);
  AddRealConstant('vk_f8', 119.0);
  AddRealConstant('vk_f9', 120.0);
  AddRealConstant('vk_f10', 121.0);
  AddRealConstant('vk_f11', 122.0);
  AddRealConstant('vk_f12', 123.0);
  AddRealConstant('vk_numpad0', 96.0);
  AddRealConstant('vk_numpad1', 97.0);
  AddRealConstant('vk_numpad2', 98.0);
  AddRealConstant('vk_numpad3', 99.0);
  AddRealConstant('vk_numpad4', 100.0);
  AddRealConstant('vk_numpad5', 101.0);
  AddRealConstant('vk_numpad6', 102.0);
  AddRealConstant('vk_numpad7', 103.0);
  AddRealConstant('vk_numpad8', 104.0);
  AddRealConstant('vk_numpad9', 105.0);
  AddRealConstant('vk_divide', 111.0);
  AddRealConstant('vk_multiply', 106.0);
  AddRealConstant('vk_subtract', 109.0);
  AddRealConstant('vk_add', 107.0);
  AddRealConstant('vk_decimal', 110.0);
  AddRealConstant('vk_lshift', 160.0);
  AddRealConstant('vk_lcontrol', 162.0);
  AddRealConstant('vk_lalt', 164.0);
  AddRealConstant('vk_rshift', 161.0);
  AddRealConstant('vk_rcontrol', 163.0);
  AddRealConstant('vk_ralt', 165.0);

  // Event types
  AddRealConstant('ev_create', 0.0);
  AddRealConstant('ev_destroy', 1.0);
  AddRealConstant('ev_step', 3.0);
  AddRealConstant('ev_alarm', 2.0);
  AddRealConstant('ev_keyboard', 5.0);
  AddRealConstant('ev_mouse', 6.0);
  AddRealConstant('ev_collision', 4.0);
  AddRealConstant('ev_other', 7.0);
  AddRealConstant('ev_draw', 8.0);
  AddRealConstant('ev_keypress', 9.0);
  AddRealConstant('ev_keyrelease', 10.0);
  AddRealConstant('ev_trigger', 11.0);

  // Mouse and joystick event numbers
  AddRealConstant('ev_left_button', 0.0);
  AddRealConstant('ev_right_button', 1.0);
  AddRealConstant('ev_middle_button', 2.0);
  AddRealConstant('ev_no_button', 3.0);
  AddRealConstant('ev_left_press', 4.0);
  AddRealConstant('ev_right_press', 5.0);
  AddRealConstant('ev_middle_press', 6.0);
  AddRealConstant('ev_left_release', 7.0);
  AddRealConstant('ev_right_release', 8.0);
  AddRealConstant('ev_middle_release', 9.0);
  AddRealConstant('ev_mouse_enter', 10.0);
  AddRealConstant('ev_mouse_leave', 11.0);
  AddRealConstant('ev_global_press', 12.0);
  AddRealConstant('ev_global_release', 13.0);
  AddRealConstant('ev_joystick1_left', 16.0);
  AddRealConstant('ev_joystick1_right', 17.0);
  AddRealConstant('ev_joystick1_up', 18.0);
  AddRealConstant('ev_joystick1_down', 19.0);
  AddRealConstant('ev_joystick1_button1', 21.0);
  AddRealConstant('ev_joystick1_button2', 22.0);
  AddRealConstant('ev_joystick1_button3', 23.0);
  AddRealConstant('ev_joystick1_button4', 24.0);
  AddRealConstant('ev_joystick1_button5', 25.0);
  AddRealConstant('ev_joystick1_button6', 26.0);
  AddRealConstant('ev_joystick1_button7', 27.0);
  AddRealConstant('ev_joystick1_button8', 28.0);
  AddRealConstant('ev_joystick2_left', 31.0);
  AddRealConstant('ev_joystick2_right', 32.0);
  AddRealConstant('ev_joystick2_up', 33.0);
  AddRealConstant('ev_joystick2_down', 34.0);
  AddRealConstant('ev_joystick2_button1', 36.0);
  AddRealConstant('ev_joystick2_button2', 37.0);
  AddRealConstant('ev_joystick2_button3', 38.0);
  AddRealConstant('ev_joystick2_button4', 39.0);
  AddRealConstant('ev_joystick2_button5', 40.0);
  AddRealConstant('ev_joystick2_button6', 41.0);
  AddRealConstant('ev_joystick2_button7', 42.0);
  AddRealConstant('ev_joystick2_button8', 43.0);
  AddRealConstant('ev_global_left_button', 50.0);
  AddRealConstant('ev_global_right_button', 51.0);
  AddRealConstant('ev_global_middle_button', 52.0);
  AddRealConstant('ev_global_left_press', 53.0);
  AddRealConstant('ev_global_right_press', 54.0);
  AddRealConstant('ev_global_middle_press', 55.0);
  AddRealConstant('ev_global_left_release', 56.0);
  AddRealConstant('ev_global_right_release', 57.0);
  AddRealConstant('ev_global_middle_release', 58.0);
  AddRealConstant('ev_mouse_wheel_up', 60.0);
  AddRealConstant('ev_mouse_wheel_down', 61.0);

  // Other event numbers
  AddRealConstant('ev_outside', 0.0);
  AddRealConstant('ev_boundary', 1.0);
  AddRealConstant('ev_game_start', 2.0);
  AddRealConstant('ev_game_end', 3.0);
  AddRealConstant('ev_room_start', 4.0);
  AddRealConstant('ev_room_end', 5.0);
  AddRealConstant('ev_no_more_lives', 6.0);
  AddRealConstant('ev_animation_end', 7.0);
  AddRealConstant('ev_end_of_path', 8.0);
  AddRealConstant('ev_no_more_health', 9.0);
  AddRealConstant('ev_user0', 10.0);
  AddRealConstant('ev_user1', 11.0);
  AddRealConstant('ev_user2', 12.0);
  AddRealConstant('ev_user3', 13.0);
  AddRealConstant('ev_user4', 14.0);
  AddRealConstant('ev_user5', 15.0);
  AddRealConstant('ev_user6', 16.0);
  AddRealConstant('ev_user7', 17.0);
  AddRealConstant('ev_user8', 18.0);
  AddRealConstant('ev_user9', 19.0);
  AddRealConstant('ev_user10', 20.0);
  AddRealConstant('ev_user11', 21.0);
  AddRealConstant('ev_user12', 22.0);
  AddRealConstant('ev_user13', 23.0);
  AddRealConstant('ev_user14', 24.0);
  AddRealConstant('ev_user15', 25.0);
  AddRealConstant('ev_close_button', 30.0);

  // Step event numbers
  AddRealConstant('ev_step_normal', 0.0);
  AddRealConstant('ev_step_begin', 1.0);
  AddRealConstant('ev_step_end', 2.0);

  // DLL and file attribute constants
  AddRealConstant('ty_real', 0.0);
  AddRealConstant('ty_string', 1.0);
  AddRealConstant('dll_cdecl', 0.0);
  AddRealConstant('dll_stdcall', 1.0);
  AddRealConstant('fa_readonly', 1.0);
  AddRealConstant('fa_hidden', 2.0);
  AddRealConstant('fa_sysfile', 4.0);
  AddRealConstant('fa_volumeid', 8.0);
  AddRealConstant('fa_directory', 16.0);
  AddRealConstant('fa_archive', 32.0);

  // Cursors
  AddRealConstant('cr_default', 0.0);
  AddRealConstant('cr_none', -1.0);
  AddRealConstant('cr_arrow', -2.0);
  AddRealConstant('cr_arrrow', -2.0);
  AddRealConstant('cr_cross', -3.0);
  AddRealConstant('cr_beam', -4.0);
  AddRealConstant('cr_size_nesw', -6.0);
  AddRealConstant('cr_size_ns', -7.0);
  AddRealConstant('cr_size_nwse', -8.0);
  AddRealConstant('cr_size_we', -9.0);
  AddRealConstant('cr_uparrow', -10.0);
  AddRealConstant('cr_hourglass', -11.0);
  AddRealConstant('cr_drag', -12.0);
  AddRealConstant('cr_nodrop', -13.0);
  AddRealConstant('cr_hsplit', -14.0);
  AddRealConstant('cr_vsplit', -15.0);
  AddRealConstant('cr_multidrag', -16.0);
  AddRealConstant('cr_sqlwait', -17.0);
  AddRealConstant('cr_no', -18.0);
  AddRealConstant('cr_appstart', -19.0);
  AddRealConstant('cr_help', -20.0);
  AddRealConstant('cr_handpoint', -21.0);
  AddRealConstant('cr_size_all', -22.0);

  // Particle shapes
  AddRealConstant('pt_shape_pixel', 0.0);
  AddRealConstant('pt_shape_disk', 1.0);
  AddRealConstant('pt_shape_square', 2.0);
  AddRealConstant('pt_shape_line', 3.0);
  AddRealConstant('pt_shape_star', 4.0);
  AddRealConstant('pt_shape_circle', 5.0);
  AddRealConstant('pt_shape_ring', 6.0);
  AddRealConstant('pt_shape_sphere', 7.0);
  AddRealConstant('pt_shape_flare', 8.0);
  AddRealConstant('pt_shape_spark', 9.0);
  AddRealConstant('pt_shape_explosion', 10.0);
  AddRealConstant('pt_shape_cloud', 11.0);
  AddRealConstant('pt_shape_smoke', 12.0);
  AddRealConstant('pt_shape_snow', 13.0);

  // Particle system distributions, shapes, attractors, deflectors, changers
  AddRealConstant('ps_distr_linear', 0.0);
  AddRealConstant('ps_distr_gaussian', 1.0);
  AddRealConstant('ps_distr_invgaussian', 2.0);
  AddRealConstant('ps_shape_rectangle', 0.0);
  AddRealConstant('ps_shape_ellipse', 1.0);
  AddRealConstant('ps_shape_diamond', 2.0);
  AddRealConstant('ps_shape_line', 3.0);
  AddRealConstant('ps_force_constant', 0.0);
  AddRealConstant('ps_force_linear', 1.0);
  AddRealConstant('ps_force_quadratic', 2.0);
  AddRealConstant('ps_deflect_vertical', 0.0);
  AddRealConstant('ps_deflect_horizontal', 1.0);
  AddRealConstant('ps_change_all', 0.0);
  AddRealConstant('ps_change_shape', 1.0);
  AddRealConstant('ps_change_motion', 2.0);

  // Built-in effects
  AddRealConstant('ef_explosion', 0.0);
  AddRealConstant('ef_ring', 1.0);
  AddRealConstant('ef_ellipse', 2.0);
  AddRealConstant('ef_firework', 3.0);
  AddRealConstant('ef_smoke', 4.0);
  AddRealConstant('ef_smokeup', 5.0);
  AddRealConstant('ef_star', 6.0);
  AddRealConstant('ef_spark', 7.0);
  AddRealConstant('ef_flare', 8.0);
  AddRealConstant('ef_cloud', 9.0);
  AddRealConstant('ef_rain', 10.0);
  AddRealConstant('ef_snow', 11.0);

end.
