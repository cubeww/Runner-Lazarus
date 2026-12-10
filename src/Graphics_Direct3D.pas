unit Graphics_Direct3D;

{$mode delphi}
{$pointermath on}

interface

uses
  Windows, Graphics, Direct3D8;

var
  GR_D3D: IDirect3D8 = nil;
  GR_D3D_Device: IDirect3DDevice8 = nil;
  GR_D3D_Caps: TD3DCaps8;
  GR_D3D_PresentParams: TD3DPresentParameters;
  GR_D3D_AA_Request: DWORD = D3DMULTISAMPLE_NONE;
  GR_D3D_SwapEffect_Request: DWORD = D3DSWAPEFFECT_COPY;
  GR_D3D_DepthFormat: DWORD = D3DFMT_D24S8;
  GR_D3D_AA_Caps: Integer = 0;
  GR_D3D_MaxPrimitiveCount: DWORD = 65535;
  GR_D3D_PendingReset: Boolean = False;

function GR_D3D_Cap_Fog: Integer;
procedure GR_D3D_Set_Synchronization(sync: Boolean);
procedure GR_D3D_Set_Perspective(persp: Boolean);
procedure GR_D3D_Set_ZBuffer(zbuf: Boolean);
procedure GR_D3D_Set_ZWriteEnable(enable: Boolean);
procedure GR_D3D_Set_AlphaBlend(enable: Boolean);
function GR_D3D_Get_AA: Integer;
procedure GR_D3D_Set_AA(aa: Integer);
procedure GR_D3D_Set_Lighting(light: Boolean);
procedure GR_D3D_Set_Shading(smooth: Boolean);
procedure GR_D3D_Set_Fog(fog: Boolean; col: TColor; fnear, ffar: Single);
procedure GR_D3D_Set_Blend_ExtInt(sblend, dblend: Integer);
procedure GR_D3D_Set_Blend(blend: Integer);
procedure GR_D3D_Set_Blend_Ext(sblend, dblend: Integer);
procedure GR_D3D_Set_Culling(cull: Boolean);
procedure GR_D3D_Set_Texture_Interpolation(linear: Boolean);
procedure GR_D3D_Set_Texture_Blending(blend: Boolean);
procedure GR_D3D_Set_Texture_Repeat(rep: Boolean);
function GR_D3D_Get_Texture_Repeat: Boolean;
function GR_D3D_Get_Texture_Interpolation: Boolean;
procedure GR_D3D_Settings_Init;
function GR_D3D_Init(winhandle: HWND; width, height: Integer; flags: Integer): Boolean; overload;
function GR_D3D_Init(winhandle, width, height: Integer; sync: Boolean): Boolean; overload;
procedure GR_D3D_Finish;
function GR_D3D_Reset: Boolean;
procedure GR_D3D_Set_Region(width, height: Integer);
procedure GR_D3D_Get_Region(var width, height: Integer);
procedure GR_D3D_Set_View_Port(x, y, w, h: Integer);
procedure GR_D3D_Set_View_Area(x, y, w, h, angle: Real);
function GR_D3D_Start_Frame: Boolean;
function GR_D3D_Finish_Frame: Boolean;
function GR_D3D_Refresh: Boolean;
function GR_D3D_Screenshot_Part(x, y, w, h: Integer): TBitmap;
function GR_D3D_Screenshot_Full: TBitmap;
function GR_D3D_GetPixel(x, y: Integer): TColor;
procedure GR_D3D_Reset_BlendMode;

implementation

uses
  SysUtils, Types, Math, Dialogs, GraphType,
  Graphics_3D, Graphics_Display, Graphics_Support, Graphics_Sync,
  Graphics_Window, Graphics_Surface, Graphics_Texture;

var
  Region_Width: Integer = 640;
  Region_Height: Integer = 480;
  Set_TexLinear: Boolean = True;
  Set_TexBlend: Boolean = True;
  Set_TexRepeat: Boolean = False;
  Set_Sync: Boolean = False;
  Set_ZBuffer: Boolean = True;
  Set_ZWrite: Boolean = True;
  Set_AlphaBlend: Boolean = True;
  Set_Perspective: Boolean = True;
  Set_Lighting: Boolean = False;
  Set_Smooth: Boolean = True;
  Set_Fog: Boolean = False;
  Set_Fog_Color: TColor = 0;
  Set_Fog_Near: Single = 0.0;
  Set_Fog_Far: Single = 1.0;
  Set_SBlend: Integer = D3DBLEND_SRCALPHA;
  Set_DBlend: Integer = D3DBLEND_INVSRCALPHA;
  Set_Cull: Boolean = False;

function GR_D3D_Cap_Fog: Integer;
begin
  if (GR_D3D_Caps.RasterCaps and D3DPRASTERCAPS_FOGTABLE) <> 0 then
    Result := 1
  else if (GR_D3D_Caps.RasterCaps and D3DPRASTERCAPS_FOGVERTEX) <> 0 then
    Result := 2
  else
    Result := 0;
end;

procedure GR_D3D_Set_Synchronization(sync: Boolean);
begin
  if sync <> Set_Sync then
    Set_Sync := sync;
end;

procedure GR_D3D_Set_Perspective(persp: Boolean);
begin
  Set_Perspective := persp;
end;

procedure GR_D3D_Set_ZBuffer(zbuf: Boolean);
begin
  Set_ZBuffer := zbuf;
  if GR_D3D_Device = nil then Exit;
  if GR_3DMode and Set_ZBuffer then
  begin
    GR_D3D_Device.SetRenderState(D3DRS_ZENABLE, D3DZB_TRUE);
    GR_D3D_Device.SetRenderState(D3DRS_ALPHATESTENABLE, 1);
    GR_D3D_Device.SetRenderState(D3DRS_ALPHAREF, 0);
    GR_D3D_Device.SetRenderState(D3DRS_ALPHAFUNC, D3DCMP_GREATER);
  end
  else
  begin
    GR_D3D_Device.SetRenderState(D3DRS_ZENABLE, D3DZB_FALSE);
    GR_D3D_Device.SetRenderState(D3DRS_ALPHATESTENABLE, 0);
  end;
end;

procedure GR_D3D_Set_ZWriteEnable(enable: Boolean);
begin
  Set_ZWrite := enable;
  if GR_D3D_Device = nil then Exit;
  if enable then
    GR_D3D_Device.SetRenderState(D3DRS_ZWRITEENABLE, 1)
  else
    GR_D3D_Device.SetRenderState(D3DRS_ZWRITEENABLE, 0);
end;

procedure GR_D3D_Set_AlphaBlend(enable: Boolean);
begin
  Set_AlphaBlend := enable;
  if GR_D3D_Device = nil then Exit;
  if enable then
    GR_D3D_Device.SetRenderState(D3DRS_ALPHABLENDENABLE, 1)
  else
    GR_D3D_Device.SetRenderState(D3DRS_ALPHABLENDENABLE, 0);
end;

function GR_D3D_Get_AA: Integer;
begin
  Result := GR_D3D_AA_Caps;
end;

procedure GR_D3D_Set_AA(aa: Integer);
begin
  GR_D3D_SwapEffect_Request := D3DSWAPEFFECT_COPY;
  case aa of
    2: GR_D3D_AA_Request := D3DMULTISAMPLE_2_SAMPLES;
    4: GR_D3D_AA_Request := D3DMULTISAMPLE_4_SAMPLES;
    8: GR_D3D_AA_Request := D3DMULTISAMPLE_8_SAMPLES;
    16: GR_D3D_AA_Request := D3DMULTISAMPLE_16_SAMPLES;
  else
    GR_D3D_AA_Request := D3DMULTISAMPLE_NONE;
  end;
  if GR_D3D_AA_Request <> D3DMULTISAMPLE_NONE then
    GR_D3D_SwapEffect_Request := D3DSWAPEFFECT_DISCARD;
  GR_D3D_PendingReset := True;
end;

procedure GR_D3D_Set_Lighting(light: Boolean);
begin
  Set_Lighting := light;
  if GR_D3D_Device = nil then Exit;
  if light then
    GR_D3D_Device.SetRenderState(D3DRS_LIGHTING, 1)
  else
    GR_D3D_Device.SetRenderState(D3DRS_LIGHTING, 0);
end;

procedure GR_D3D_Set_Shading(smooth: Boolean);
begin
  Set_Smooth := smooth;
  if GR_D3D_Device = nil then Exit;
  if smooth then
    GR_D3D_Device.SetRenderState(D3DRS_SHADEMODE, D3DSHADE_GOURAUD)
  else
    GR_D3D_Device.SetRenderState(D3DRS_SHADEMODE, D3DSHADE_FLAT);
end;

procedure GR_D3D_Set_Fog(fog: Boolean; col: TColor; fnear, ffar: Single);
begin
  Set_Fog := fog;
  Set_Fog_Color := col;
  Set_Fog_Near := fnear;
  Set_Fog_Far := ffar;
  if GR_D3D_Device = nil then Exit;
  if not Set_Fog then
  begin
    GR_D3D_Device.SetRenderState(D3DRS_FOGENABLE, 0);
    Exit;
  end;
  GR_D3D_Device.SetRenderState(D3DRS_FOGENABLE, 1);
  if GR_D3D_Cap_Fog = 1 then
    GR_D3D_Device.SetRenderState(D3DRS_FOGTABLEMODE, D3DFOG_LINEAR)
  else if GR_D3D_Cap_Fog = 2 then
  begin
    GR_D3D_Device.SetRenderState(D3DRS_FOGVERTEXMODE, D3DFOG_LINEAR);
    if (GR_D3D_Caps.RasterCaps and D3DPRASTERCAPS_FOGRANGE) <> 0 then
      GR_D3D_Device.SetRenderState(D3DRS_RANGEFOGENABLE, 1);
  end
  else
  begin
    GR_D3D_Device.SetRenderState(D3DRS_FOGENABLE, 0);
    Exit;
  end;
  GR_D3D_Device.SetRenderState(D3DRS_FOGCOLOR, GR_Color_To_D3DColor(Set_Fog_Color, 1.0));
  GR_D3D_Device.SetRenderState(D3DRS_FOGSTART, SingleToDWORD(Set_Fog_Near));
  GR_D3D_Device.SetRenderState(D3DRS_FOGEND, SingleToDWORD(Set_Fog_Far));
end;

procedure GR_D3D_Set_Blend_ExtInt(sblend, dblend: Integer);
begin
  Set_SBlend := sblend;
  Set_DBlend := dblend;
  if GR_D3D_Device = nil then Exit;
  GR_D3D_Device.SetRenderState(D3DRS_SRCBLEND, DWORD(Set_SBlend));
  GR_D3D_Device.SetRenderState(D3DRS_DESTBLEND, DWORD(Set_DBlend));
end;

procedure GR_D3D_Set_Blend(blend: Integer);
begin
  case blend of
    1: GR_D3D_Set_Blend_ExtInt(D3DBLEND_SRCALPHA, D3DBLEND_ONE);
    2: GR_D3D_Set_Blend_ExtInt(D3DBLEND_SRCALPHA, D3DBLEND_INVSRCCOLOR);
    3: GR_D3D_Set_Blend_ExtInt(D3DBLEND_ZERO, D3DBLEND_INVSRCCOLOR);
  else
    GR_D3D_Set_Blend_ExtInt(D3DBLEND_SRCALPHA, D3DBLEND_INVSRCALPHA);
  end;
end;

procedure GR_D3D_Set_Blend_Ext(sblend, dblend: Integer);
begin
  if (sblend < 1) or (sblend > 11) then sblend := D3DBLEND_SRCALPHA;
  if (dblend < 1) or (dblend > 11) then dblend := D3DBLEND_INVSRCALPHA;
  GR_D3D_Set_Blend_ExtInt(sblend, dblend);
end;

procedure GR_D3D_Reset_BlendMode;
begin
  GR_D3D_Set_Blend_ExtInt(Set_SBlend, Set_DBlend);
end;

procedure GR_D3D_Set_Culling(cull: Boolean);
begin
  Set_Cull := cull;
  if GR_D3D_Device = nil then Exit;
  if cull then
    GR_D3D_Device.SetRenderState(D3DRS_CULLMODE, D3DCULL_CCW)
  else
    GR_D3D_Device.SetRenderState(D3DRS_CULLMODE, D3DCULL_NONE);
end;

procedure GR_D3D_Set_Texture_Interpolation(linear: Boolean);
begin
  Set_TexLinear := linear;
  if GR_D3D_Device = nil then Exit;
  if linear then
  begin
    GR_D3D_Device.SetTextureStageState(0, D3DTSS_MAGFILTER, D3DTEXF_LINEAR);
    GR_D3D_Device.SetTextureStageState(0, D3DTSS_MINFILTER, D3DTEXF_LINEAR);
  end
  else
  begin
    GR_D3D_Device.SetTextureStageState(0, D3DTSS_MAGFILTER, D3DTEXF_POINT);
    GR_D3D_Device.SetTextureStageState(0, D3DTSS_MINFILTER, D3DTEXF_POINT);
  end;
end;

procedure GR_D3D_Set_Texture_Blending(blend: Boolean);
begin
  Set_TexBlend := blend;
  if GR_D3D_Device = nil then Exit;
  if blend then
  begin
    GR_D3D_Device.SetTextureStageState(0, D3DTSS_COLOROP, D3DTOP_MODULATE);
    GR_D3D_Device.SetTextureStageState(0, D3DTSS_COLORARG1, D3DTA_TEXTURE);
    GR_D3D_Device.SetTextureStageState(0, D3DTSS_COLORARG2, D3DTA_DIFFUSE);
    GR_D3D_Device.SetTextureStageState(0, D3DTSS_ALPHAOP, D3DTOP_MODULATE);
    GR_D3D_Device.SetTextureStageState(0, D3DTSS_ALPHAARG1, D3DTA_TEXTURE);
    GR_D3D_Device.SetTextureStageState(0, D3DTSS_ALPHAARG2, D3DTA_DIFFUSE);
  end
  else
  begin
    GR_D3D_Device.SetTextureStageState(0, D3DTSS_COLOROP, D3DTOP_SELECTARG1);
    GR_D3D_Device.SetTextureStageState(0, D3DTSS_ALPHAOP, D3DTOP_SELECTARG1);
  end;
end;

procedure GR_D3D_Set_Texture_Repeat(rep: Boolean);
begin
  Set_TexRepeat := rep;
  if GR_D3D_Device = nil then Exit;
  if rep then
  begin
    GR_D3D_Device.SetTextureStageState(0, D3DTSS_ADDRESSU, D3DTADDRESS_WRAP);
    GR_D3D_Device.SetTextureStageState(0, D3DTSS_ADDRESSV, D3DTADDRESS_WRAP);
  end
  else
  begin
    GR_D3D_Device.SetTextureStageState(0, D3DTSS_ADDRESSU, D3DTADDRESS_CLAMP);
    GR_D3D_Device.SetTextureStageState(0, D3DTSS_ADDRESSV, D3DTADDRESS_CLAMP);
  end;
end;

function GR_D3D_Get_Texture_Repeat: Boolean;
begin
  Result := Set_TexRepeat;
end;

function GR_D3D_Get_Texture_Interpolation: Boolean;
begin
  Result := Set_TexLinear;
end;

procedure GR_D3D_Settings_Init;
begin
  if GR_D3D_Device = nil then Exit;
  GR_D3D_Device.SetRenderState(D3DRS_ALPHABLENDENABLE, 1);
  GR_D3D_Device.SetRenderState(D3DRS_NORMALIZENORMALS, 1);
  GR_D3D_Set_Culling(Set_Cull);
  GR_D3D_Set_Blend_ExtInt(Set_SBlend, Set_DBlend);
  GR_D3D_Set_Lighting(Set_Lighting);
  GR_D3D_Set_Shading(Set_Smooth);
  GR_D3D_Set_ZBuffer(Set_ZBuffer);
  GR_D3D_Set_ZWriteEnable(Set_ZWrite);
  GR_D3D_Set_AlphaBlend(Set_AlphaBlend);
  GR_D3D_Set_Fog(Set_Fog, Set_Fog_Color, Set_Fog_Near, Set_Fog_Far);
  GR_D3D_Set_Texture_Interpolation(Set_TexLinear);
  GR_D3D_Set_Texture_Blending(Set_TexBlend);
  GR_D3D_Set_Texture_Repeat(Set_TexRepeat);
end;

function GR_D3D_Init(winhandle: HWND; width, height: Integer; flags: Integer): Boolean;
var
  d3ddm: TD3DDisplayMode;
  behav: DWORD;
  hr: HResult;
  cd: Integer;
begin
  Result := False;
  Set_Sync := (flags and 1) <> 0;
  Region_Width := Min(width, GR_Display_Get_Width);
  Region_Height := Min(height, GR_Display_Get_Height);

  cd := GR_Display_Get_ColorDepth;
  if (cd <> 16) and (cd <> 32) then
  begin
    ShowMessage('Failed to initialize drawing surfaces. Please check that your graphics card meets the minimum requirements and that your drivers are up-to-date.');
    Exit;
  end;

  GR_D3D := Direct3DCreate8(D3D_SDK_VERSION);
  if GR_D3D = nil then
  begin
    ShowMessage('Failed to create Direct3D 8 interface.');
    Exit;
  end;

  FillChar(d3ddm, SizeOf(d3ddm), 0);
  if Failed(GR_D3D.GetAdapterDisplayMode(D3DADAPTER_DEFAULT, d3ddm)) then
  begin
    ShowMessage('Failed to query display mode.');
    Exit;
  end;

  FillChar(GR_D3D_PresentParams, SizeOf(GR_D3D_PresentParams), 0);
  GR_D3D_PresentParams.Windowed := True;
  GR_D3D_PresentParams.BackBufferCount := 1;
  GR_D3D_PresentParams.SwapEffect := D3DSWAPEFFECT_COPY;
  GR_D3D_PresentParams.FullScreen_RefreshRateInHz := 0;
  GR_D3D_PresentParams.BackBufferFormat := d3ddm.Format;
  GR_D3D_PresentParams.BackBufferWidth := d3ddm.Width;
  GR_D3D_PresentParams.BackBufferHeight := d3ddm.Height;
  GR_D3D_PresentParams.MultiSampleType := D3DMULTISAMPLE_NONE;
  GR_D3D_PresentParams.EnableAutoDepthStencil := True;
  GR_D3D_PresentParams.AutoDepthStencilFormat := D3DFMT_D24S8;
  GR_D3D_PresentParams.hDeviceWindow := winhandle;

  GR_D3D_AA_Request := D3DMULTISAMPLE_NONE;
  GR_D3D_SwapEffect_Request := D3DSWAPEFFECT_COPY;
  GR_D3D_DepthFormat := D3DFMT_D24S8;

  { 4-tier device creation fallback matching gm81.exe sub_61EDE0 }
  if flags < 0 then
    behav := D3DCREATE_SOFTWARE_VERTEXPROCESSING or D3DCREATE_FPU_PRESERVE
  else
    behav := D3DCREATE_HARDWARE_VERTEXPROCESSING or D3DCREATE_FPU_PRESERVE;

  hr := GR_D3D.CreateDevice(D3DADAPTER_DEFAULT, D3DDEVTYPE_HAL, winhandle, behav, GR_D3D_PresentParams, GR_D3D_Device);
  if Failed(hr) then
  begin
    GR_D3D_PresentParams.AutoDepthStencilFormat := D3DFMT_D16;
    GR_D3D_DepthFormat := D3DFMT_D16;
    hr := GR_D3D.CreateDevice(D3DADAPTER_DEFAULT, D3DDEVTYPE_HAL, winhandle, behav, GR_D3D_PresentParams, GR_D3D_Device);
  end;
  if Failed(hr) then
  begin
    GR_D3D_PresentParams.SwapEffect := D3DSWAPEFFECT_DISCARD;
    GR_D3D_SwapEffect_Request := D3DSWAPEFFECT_DISCARD;
    hr := GR_D3D.CreateDevice(D3DADAPTER_DEFAULT, D3DDEVTYPE_HAL, winhandle, behav, GR_D3D_PresentParams, GR_D3D_Device);
  end;
  if Failed(hr) then
  begin
    behav := D3DCREATE_SOFTWARE_VERTEXPROCESSING or D3DCREATE_FPU_PRESERVE;
    hr := GR_D3D.CreateDevice(D3DADAPTER_DEFAULT, D3DDEVTYPE_HAL, winhandle, behav, GR_D3D_PresentParams, GR_D3D_Device);
  end;
  if Failed(hr) then
  begin
    ShowMessage('D3D.CreateDevice() Error: Please check that your graphics card meets the minimum requirements and that your drivers are up-to-date. If your graphics card has little memory, try switching your computer to a lower resolution. (Error: ' + IntToStr(Integer(hr)) + ')');
    Exit;
  end;

  FillChar(GR_D3D_Caps, SizeOf(GR_D3D_Caps), 0);
  GR_D3D_Device.GetDeviceCaps(GR_D3D_Caps);
  GR_D3D_MaxPrimitiveCount := GR_D3D_Caps.MaxPrimitiveCount;
  if GR_D3D_MaxPrimitiveCount = 0 then
    GR_D3D_MaxPrimitiveCount := 65535;

  { Probe multisample AA capabilities (matches gm81.exe sub_61EDE0) }
  GR_D3D_AA_Caps := 0;
  if GR_D3D.CheckDeviceMultiSampleType(D3DADAPTER_DEFAULT, D3DDEVTYPE_HAL, d3ddm.Format, True, D3DMULTISAMPLE_2_SAMPLES) = D3D_OK then
    GR_D3D_AA_Caps := GR_D3D_AA_Caps or 2;
  if GR_D3D.CheckDeviceMultiSampleType(D3DADAPTER_DEFAULT, D3DDEVTYPE_HAL, d3ddm.Format, True, D3DMULTISAMPLE_4_SAMPLES) = D3D_OK then
    GR_D3D_AA_Caps := GR_D3D_AA_Caps or 4;
  if GR_D3D.CheckDeviceMultiSampleType(D3DADAPTER_DEFAULT, D3DDEVTYPE_HAL, d3ddm.Format, True, D3DMULTISAMPLE_8_SAMPLES) = D3D_OK then
    GR_D3D_AA_Caps := GR_D3D_AA_Caps or 8;
  if GR_D3D.CheckDeviceMultiSampleType(D3DADAPTER_DEFAULT, D3DDEVTYPE_HAL, d3ddm.Format, True, D3DMULTISAMPLE_16_SAMPLES) = D3D_OK then
    GR_D3D_AA_Caps := GR_D3D_AA_Caps or 16;

  GR_D3D_Device.Clear(0, nil, D3DCLEAR_TARGET, 0, 1.0, 0);
  GR_D3D_Set_View_Port(0, 0, Region_Width, Region_Height);
  GR_D3D_Set_View_Area(0.0, 0.0, Region_Width, Region_Height, 0.0);
  GR_Texture_Init;
  GR_D3D_Settings_Init;
  Result := True;
end;

function GR_D3D_Init(winhandle, width, height: Integer; sync: Boolean): Boolean;
begin
  if sync then
    Result := GR_D3D_Init(HWND(winhandle), width, height, 1)
  else
    Result := GR_D3D_Init(HWND(winhandle), width, height, 0);
end;

procedure GR_D3D_Finish;
begin
  GR_D3D_Device := nil;
  GR_D3D := nil;
end;

function GR_D3D_Reset: Boolean;
var
  d3ddm: TD3DDisplayMode;
  hr: HResult;
begin
  Result := False;
  GR_D3D_PendingReset := False;
  if (GR_D3D_Device = nil) or (GR_D3D = nil) then Exit;

  FillChar(d3ddm, SizeOf(d3ddm), 0);
  if Failed(GR_D3D.GetAdapterDisplayMode(D3DADAPTER_DEFAULT, d3ddm)) then Exit;

  if GR_D3D.CheckDeviceMultiSampleType(D3DADAPTER_DEFAULT, D3DDEVTYPE_HAL, d3ddm.Format, True, GR_D3D_AA_Request) <> D3D_OK then
  begin
    GR_D3D_AA_Request := D3DMULTISAMPLE_NONE;
    GR_D3D_SwapEffect_Request := D3DSWAPEFFECT_COPY;
  end;

  GR_D3D_PresentParams.BackBufferWidth := d3ddm.Width;
  GR_D3D_PresentParams.BackBufferHeight := d3ddm.Height;
  GR_D3D_PresentParams.BackBufferFormat := d3ddm.Format;
  GR_D3D_PresentParams.SwapEffect := GR_D3D_SwapEffect_Request;
  GR_D3D_PresentParams.MultiSampleType := GR_D3D_AA_Request;
  GR_D3D_PresentParams.hDeviceWindow := HWND(GR_Window_Get_Handle);

  { Release all default-pool render target surfaces and depth buffers before Reset (matches gm81.exe sub_61F9F4) }
  GR_Surface_FreeAll;

  hr := GR_D3D_Device.Reset(GR_D3D_PresentParams);
  if Failed(hr) then
  begin
    Sleep(500);
    hr := GR_D3D_Device.Reset(GR_D3D_PresentParams);
    if Failed(hr) then
    begin
      Sleep(500);
      GR_D3D_AA_Request := D3DMULTISAMPLE_NONE;
      GR_D3D_SwapEffect_Request := D3DSWAPEFFECT_DISCARD;
      GR_D3D_PresentParams.MultiSampleType := D3DMULTISAMPLE_NONE;
      GR_D3D_PresentParams.SwapEffect := D3DSWAPEFFECT_DISCARD;
      hr := GR_D3D_Device.Reset(GR_D3D_PresentParams);
      if Failed(hr) then
        Exit;
    end;
  end;

  FillChar(GR_D3D_Caps, SizeOf(GR_D3D_Caps), 0);
  GR_D3D_Device.GetDeviceCaps(GR_D3D_Caps);
  GR_D3D_Device.Clear(0, nil, D3DCLEAR_TARGET or D3DCLEAR_ZBUFFER, 0, 1.0, 0);
  GR_D3D_Settings_Init;
  Result := True;
end;

procedure GR_D3D_Set_Region(width, height: Integer);
var
  w, h: Integer;
begin
  w := Min(width, GR_Display_Get_Width);
  h := Min(height, GR_Display_Get_Height);
  if (w <> Region_Width) or (h <> Region_Height) then
  begin
    Region_Width := w;
    Region_Height := h;
    GR_D3D_Set_View_Port(0, 0, Region_Width, Region_Height);
    GR_D3D_Set_View_Area(0.0, 0.0, Region_Width, Region_Height, 0.0);
  end;
end;

procedure GR_D3D_Get_Region(var width, height: Integer);
begin
  width := Region_Width;
  height := Region_Height;
end;

procedure GR_D3D_Set_View_Port(x, y, w, h: Integer);
var
  vp: TD3DViewport8;
begin
  if GR_D3D_Device = nil then Exit;
  vp.X := DWORD(Max(0, x));
  vp.Y := DWORD(Max(0, y));
  vp.Width := DWORD(Max(1, w));
  vp.Height := DWORD(Max(1, h));
  vp.MinZ := 0.0;
  vp.MaxZ := 1.0;
  GR_D3D_Device.SetViewport(vp);
end;

procedure GR_D3D_Set_View_Area(x, y, w, h, angle: Real);
var
  vEye, vAt, vUp: TD3DVector;
  mat: TD3DMatrix;
  rad: Real;
begin
  if GR_D3D_Device = nil then Exit;
  rad := -angle * Pi / 180.0;
  vUp := D3DXVector3(Sin(rad), Cos(rad), 0.0);
  vAt := D3DXVector3(x + w / 2.0, y + h / 2.0, 0.0);
  if GR_3DMode and Set_Perspective then
  begin
    vEye := D3DXVector3(x + w / 2.0, y + h / 2.0, -w);
    D3DXMatrixLookAtLH(mat, vEye, vAt, vUp);
    GR_D3D_Device.SetTransform(D3DTS_VIEW, mat);
    if w = 0.0 then w := 1.0;
    D3DXMatrixPerspectiveLH(mat, 1.0, h / w, 1.0, 32000.0);
    GR_D3D_Device.SetTransform(D3DTS_PROJECTION, mat);
  end
  else
  begin
    vEye := D3DXVector3(x + w / 2.0, y + h / 2.0, -16000.0);
    D3DXMatrixLookAtLH(mat, vEye, vAt, vUp);
    GR_D3D_Device.SetTransform(D3DTS_VIEW, mat);
    D3DXMatrixOrthoLH(mat, w, -h, 1.0, 32000.0);
    GR_D3D_Device.SetTransform(D3DTS_PROJECTION, mat);
  end;
end;

function GR_D3D_Start_Frame: Boolean;
begin
  if GR_D3D_Device = nil then
  begin
    Result := False;
    Exit;
  end;
  if GR_D3D_PendingReset then
    GR_D3D_Reset;
  GR_D3D_Device.BeginScene;
  Result := True;
end;

function GR_D3D_Finish_Frame: Boolean;
var
  rx, ry, rw, rh: Integer;
  srcRect, dstRect: TRect;
  hr: HResult;
begin
  if GR_D3D_Device = nil then
  begin
    Result := False;
    Exit;
  end;
  GR_D3D_Device.EndScene;
  GR_Window_Get_Region_Rectangle(rx, ry, rw, rh);
  srcRect := Rect(0, 0, Region_Width, Region_Height);
  dstRect := Rect(rx, ry, rx + rw, ry + rh);
  if Set_Sync then
    GR_WaitForBlank;
  hr := GR_D3D_Device.Present(@srcRect, @dstRect, HWND(GR_Window_Get_Handle), nil);
  if Failed(hr) then
    GR_D3D_Reset;
  Result := True;
end;

function GR_D3D_Refresh: Boolean;
var
  rx, ry, rw, rh: Integer;
  srcRect, dstRect: TRect;
begin
  if GR_D3D_Device = nil then
  begin
    Result := False;
    Exit;
  end;
  GR_Window_Get_Region_Rectangle(rx, ry, rw, rh);
  srcRect := Rect(0, 0, Region_Width, Region_Height);
  dstRect := Rect(rx, ry, rx + rw, ry + rh);
  if Set_Sync then
    GR_WaitForBlank;
  GR_D3D_Device.Present(@srcRect, @dstRect, HWND(GR_Window_Get_Handle), nil);
  Result := True;
end;

function GR_D3D_Screenshot_Part(x, y, w, h: Integer): TBitmap;
var
  d3ddm: TD3DDisplayMode;
  pBack, pSurf: IDirect3DSurface8;
  srcRect: TRect;
  dstPt: TPoint;
  locked: TD3DLockedRect;
  row, col: Integer;
  pSrcRow: PByte;
  pDstRow: PByte;
  rawImg: TRawImage;
  pix16: Word;
  r8, g8, b8: Byte;
begin
  Result := nil;
  if GR_D3D_Device = nil then Exit;

  if x < 0 then x := 0;
  if y < 0 then y := 0;
  if x + w > Region_Width then w := Region_Width - x;
  if y + h > Region_Height then h := Region_Height - y;
  if (w <= 0) or (h <= 0) then Exit;

  FillChar(d3ddm, SizeOf(d3ddm), 0);
  if Failed(GR_D3D_Device.GetDisplayMode(d3ddm)) then Exit;

  pSurf := nil;
  if Failed(GR_D3D_Device.CreateImageSurface(UINT(w), UINT(h), d3ddm.Format, pSurf)) then Exit;
  pBack := nil;
  if Failed(GR_D3D_Device.GetBackBuffer(0, D3DBACKBUFFER_TYPE_MONO, pBack)) then Exit;

  srcRect := Rect(x, y, x + w, y + h);
  dstPt := Point(0, 0);
  if Failed(GR_D3D_Device.CopyRects(pBack, @srcRect, 1, pSurf, @dstPt)) then Exit;
  pBack := nil;

  if (d3ddm.Format <> D3DFMT_X8R8G8B8) and (d3ddm.Format <> D3DFMT_A8R8G8B8) and
     (d3ddm.Format <> D3DFMT_R5G6B5) and (d3ddm.Format <> D3DFMT_X1R5G5B5) then
    Exit;

  FillChar(locked, SizeOf(locked), 0);
  if Failed(pSurf.LockRect(locked, nil, D3DLOCK_READONLY)) then Exit;
  try
    rawImg.Init;
    rawImg.Description.Init_BPP32_B8G8R8A8_BIO_TTB(w, h);
    rawImg.CreateData(True);
    for row := 0 to h - 1 do
    begin
      pSrcRow := PByte(locked.pBits) + row * locked.Pitch;
      pDstRow := rawImg.GetLineStart(row);
      if (d3ddm.Format = D3DFMT_X8R8G8B8) or (d3ddm.Format = D3DFMT_A8R8G8B8) then
      begin
        Move(pSrcRow^, pDstRow^, w * 4);
        for col := 0 to w - 1 do
          pDstRow[col * 4 + 3] := $FF;
      end
      else if d3ddm.Format = D3DFMT_R5G6B5 then
      begin
        for col := 0 to w - 1 do
        begin
          pix16 := PWord(pSrcRow + col * 2)^;
          r8 := Byte(((pix16 shr 11) and $1F) * 255 div 31);
          g8 := Byte(((pix16 shr 5) and $3F) * 255 div 63);
          b8 := Byte((pix16 and $1F) * 255 div 31);
          pDstRow[col * 4 + 0] := b8;
          pDstRow[col * 4 + 1] := g8;
          pDstRow[col * 4 + 2] := r8;
          pDstRow[col * 4 + 3] := $FF;
        end;
      end
      else { D3DFMT_X1R5G5B5 }
      begin
        for col := 0 to w - 1 do
        begin
          pix16 := PWord(pSrcRow + col * 2)^;
          r8 := Byte(((pix16 shr 10) and $1F) * 255 div 31);
          g8 := Byte(((pix16 shr 5) and $1F) * 255 div 31);
          b8 := Byte((pix16 and $1F) * 255 div 31);
          pDstRow[col * 4 + 0] := b8;
          pDstRow[col * 4 + 1] := g8;
          pDstRow[col * 4 + 2] := r8;
          pDstRow[col * 4 + 3] := $FF;
        end;
      end;
    end;
    Result := TBitmap.Create;
    Result.LoadFromRawImage(rawImg, True);
  finally
    pSurf.UnlockRect;
    pSurf := nil;
  end;
end;

function GR_D3D_Screenshot_Full: TBitmap;
begin
  Result := GR_D3D_Screenshot_Part(0, 0, Region_Width, Region_Height);
end;

function GR_D3D_GetPixel(x, y: Integer): TColor;
var
  bmp: TBitmap;
begin
  Result := 0;
  bmp := GR_D3D_Screenshot_Part(x, y, 1, 1);
  if bmp <> nil then
  begin
    try
      Result := bmp.Canvas.Pixels[0, 0];
    finally
      bmp.Free;
    end;
  end;
end;

finalization
  GR_D3D_Finish;

end.
