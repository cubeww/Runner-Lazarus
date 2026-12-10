unit Direct3D8;

{$mode delphi}
{$packrecords 4}

interface

uses
  Windows, SysUtils, Math;

const
  D3D_SDK_VERSION = 220;
  D3DADAPTER_DEFAULT = 0;

  { Error / return codes }
  D3D_OK = S_OK;
  D3DERR_DEVICELOST = HResult($88760868);
  D3DERR_DEVICENOTRESET = HResult($88760869);

  { CreateDevice behavior flags }
  D3DCREATE_FPU_PRESERVE              = $00000002;
  D3DCREATE_MULTITHREADED             = $00000004;
  D3DCREATE_PUREDEVICE                = $00000010;
  D3DCREATE_SOFTWARE_VERTEXPROCESSING = $00000020;
  D3DCREATE_HARDWARE_VERTEXPROCESSING = $00000040;
  D3DCREATE_MIXED_VERTEXPROCESSING    = $00000080;

  { Clear flags }
  D3DCLEAR_TARGET  = $00000001;
  D3DCLEAR_ZBUFFER = $00000002;
  D3DCLEAR_STENCIL = $00000004;

  { Usage flags }
  D3DUSAGE_RENDERTARGET = $00000001;
  D3DUSAGE_DEPTHSTENCIL = $00000002;
  D3DUSAGE_WRITEONLY    = $00000008;
  D3DUSAGE_SOFTWAREPROCESSING = $00000010;
  D3DUSAGE_DONOTCLIP    = $00000020;
  D3DUSAGE_POINTS       = $00000040;
  D3DUSAGE_RTPATCHES    = $00000080;
  D3DUSAGE_NPATCHES     = $00000100;
  D3DUSAGE_DYNAMIC      = $00000200;

  { Lock flags }
  D3DLOCK_READONLY        = $00000010;
  D3DLOCK_DISCARD         = $00002000;
  D3DLOCK_NOOVERWRITE     = $00001000;
  D3DLOCK_NOSYSLOCK       = $00000800;
  D3DLOCK_NO_DIRTY_UPDATE = $00008000;

  { Present flags }
  D3DPRESENTFLAG_LOCKABLE_BACKBUFFER = $00000001;

  { Presentation intervals }
  D3DPRESENT_INTERVAL_DEFAULT   = $00000000;
  D3DPRESENT_INTERVAL_ONE       = $00000001;
  D3DPRESENT_INTERVAL_TWO       = $00000002;
  D3DPRESENT_INTERVAL_THREE     = $00000004;
  D3DPRESENT_INTERVAL_FOUR      = $00000008;
  D3DPRESENT_INTERVAL_IMMEDIATE = $80000000;

  { Raster caps }
  D3DPRASTERCAPS_FOGVERTEX = $00000080;
  D3DPRASTERCAPS_FOGTABLE  = $00000100;
  D3DPRASTERCAPS_FOGRANGE  = $00010000;

  { FVF flags }
  D3DFVF_RESERVED0 = $001;
  D3DFVF_XYZ       = $002;
  D3DFVF_XYZRHW    = $004;
  D3DFVF_NORMAL    = $010;
  D3DFVF_PSIZE     = $020;
  D3DFVF_DIFFUSE   = $040;
  D3DFVF_SPECULAR  = $080;
  D3DFVF_TEX0      = $000;
  D3DFVF_TEX1      = $100;
  D3DFVF_TEX2      = $200;

  { Device types }
  D3DDEVTYPE_HAL = 1;
  D3DDEVTYPE_REF = 2;
  D3DDEVTYPE_SW  = 3;

  { Swap effects }
  D3DSWAPEFFECT_DISCARD    = 1;
  D3DSWAPEFFECT_FLIP       = 2;
  D3DSWAPEFFECT_COPY       = 3;
  D3DSWAPEFFECT_COPY_VSYNC = 4;

  { Multisample types }
  D3DMULTISAMPLE_NONE       = 0;
  D3DMULTISAMPLE_2_SAMPLES  = 2;
  D3DMULTISAMPLE_4_SAMPLES  = 4;
  D3DMULTISAMPLE_8_SAMPLES  = 8;
  D3DMULTISAMPLE_16_SAMPLES = 16;

  { Formats }
  D3DFMT_UNKNOWN      = 0;
  D3DFMT_R8G8B8       = 20;
  D3DFMT_A8R8G8B8     = 21;
  D3DFMT_X8R8G8B8     = 22;
  D3DFMT_R5G6B5       = 23;
  D3DFMT_X1R5G5B5     = 24;
  D3DFMT_A1R5G5B5     = 25;
  D3DFMT_A4R4G4B4     = 26;
  D3DFMT_D16_LOCKABLE = 70;
  D3DFMT_D32          = 71;
  D3DFMT_D15S1        = 73;
  D3DFMT_D24S8        = 75;
  D3DFMT_D16          = 80;
  D3DFMT_D24X8        = 77;
  D3DFMT_D24X4S4      = 79;

  { Pools }
  D3DPOOL_DEFAULT   = 0;
  D3DPOOL_MANAGED   = 1;
  D3DPOOL_SYSTEMMEM = 2;
  D3DPOOL_SCRATCH   = 3;

  { BackBuffer types }
  D3DBACKBUFFER_TYPE_MONO = 0;

  { Primitive types }
  D3DPT_POINTLIST     = 1;
  D3DPT_LINELIST      = 2;
  D3DPT_LINESTRIP     = 3;
  D3DPT_TRIANGLELIST  = 4;
  D3DPT_TRIANGLESTRIP = 5;
  D3DPT_TRIANGLEFAN   = 6;

  { Transform states }
  D3DTS_VIEW       = 2;
  D3DTS_PROJECTION = 3;
  D3DTS_TEXTURE0   = 16;
  D3DTS_WORLD      = 256;

  { Render states }
  D3DRS_ZENABLE                  = 7;
  D3DRS_FILLMODE                 = 8;
  D3DRS_SHADEMODE                = 9;
  D3DRS_ZWRITEENABLE             = 14;
  D3DRS_ALPHATESTENABLE          = 15;
  D3DRS_LASTPIXEL                = 16;
  D3DRS_SRCBLEND                 = 19;
  D3DRS_DESTBLEND                = 20;
  D3DRS_CULLMODE                 = 22;
  D3DRS_ZFUNC                    = 23;
  D3DRS_ALPHAREF                 = 24;
  D3DRS_ALPHAFUNC                = 25;
  D3DRS_DITHERENABLE             = 26;
  D3DRS_ALPHABLENDENABLE         = 27;
  D3DRS_FOGENABLE                = 28;
  D3DRS_SPECULARENABLE           = 29;
  D3DRS_FOGCOLOR                 = 34;
  D3DRS_FOGTABLEMODE             = 35;
  D3DRS_FOGSTART                 = 36;
  D3DRS_FOGEND                   = 37;
  D3DRS_FOGDENSITY               = 38;
  D3DRS_RANGEFOGENABLE           = 48;
  D3DRS_STENCILENABLE            = 52;
  D3DRS_TEXTUREFACTOR            = 60;
  D3DRS_CLIPPING                 = 136;
  D3DRS_LIGHTING                 = 137;
  D3DRS_AMBIENT                  = 139;
  D3DRS_FOGVERTEXMODE            = 140;
  D3DRS_COLORVERTEX              = 141;
  D3DRS_LOCALVIEWER              = 142;
  D3DRS_NORMALIZENORMALS         = 143;
  D3DRS_DIFFUSEMATERIALSOURCE    = 145;
  D3DRS_SPECULARMATERIALSOURCE   = 146;
  D3DRS_AMBIENTMATERIALSOURCE    = 147;
  D3DRS_EMISSIVEMATERIALSOURCE   = 148;
  D3DRS_MULTISAMPLEANTIALIAS     = 161;
  D3DRS_COLORWRITEENABLE         = 168;
  D3DRS_BLENDOP                  = 171;

  { Fill modes }
  D3DFILL_POINT     = 1;
  D3DFILL_WIREFRAME = 2;
  D3DFILL_SOLID     = 3;

  { Shade modes }
  D3DSHADE_FLAT    = 1;
  D3DSHADE_GOURAUD = 2;
  D3DSHADE_PHONG   = 3;

  { Blend factors }
  D3DBLEND_ZERO            = 1;
  D3DBLEND_ONE             = 2;
  D3DBLEND_SRCCOLOR        = 3;
  D3DBLEND_INVSRCCOLOR     = 4;
  D3DBLEND_SRCALPHA        = 5;
  D3DBLEND_INVSRCALPHA     = 6;
  D3DBLEND_DESTALPHA       = 7;
  D3DBLEND_INVDESTALPHA    = 8;
  D3DBLEND_DESTCOLOR       = 9;
  D3DBLEND_INVDESTCOLOR    = 10;
  D3DBLEND_SRCALPHASAT     = 11;

  { Cull modes }
  D3DCULL_NONE = 1;
  D3DCULL_CW   = 2;
  D3DCULL_CCW  = 3;

  { Compare functions }
  D3DCMP_NEVER        = 1;
  D3DCMP_LESS         = 2;
  D3DCMP_EQUAL        = 3;
  D3DCMP_LESSEQUAL    = 4;
  D3DCMP_GREATER      = 5;
  D3DCMP_NOTEQUAL     = 6;
  D3DCMP_GREATEREQUAL = 7;
  D3DCMP_ALWAYS       = 8;

  { Fog modes }
  D3DFOG_NONE   = 0;
  D3DFOG_EXP    = 1;
  D3DFOG_EXP2   = 2;
  D3DFOG_LINEAR = 3;

  { ZBuffer types }
  D3DZB_FALSE = 0;
  D3DZB_TRUE  = 1;
  D3DZB_USEW  = 2;

  { Light types }
  D3DLIGHT_POINT       = 1;
  D3DLIGHT_SPOT        = 2;
  D3DLIGHT_DIRECTIONAL = 3;

  { Texture stage states }
  D3DTSS_COLOROP       = 1;
  D3DTSS_COLORARG1     = 2;
  D3DTSS_COLORARG2     = 3;
  D3DTSS_ALPHAOP       = 4;
  D3DTSS_ALPHAARG1     = 5;
  D3DTSS_ALPHAARG2     = 6;
  D3DTSS_ADDRESSU      = 13;
  D3DTSS_ADDRESSV      = 14;
  D3DTSS_BORDERCOLOR   = 15;
  D3DTSS_MAGFILTER     = 16;
  D3DTSS_MINFILTER     = 17;
  D3DTSS_MIPFILTER     = 18;
  D3DTSS_MAXANISOTROPY = 21;

  { Texture ops }
  D3DTOP_DISABLE    = 1;
  D3DTOP_SELECTARG1 = 2;
  D3DTOP_SELECTARG2 = 3;
  D3DTOP_MODULATE   = 4;

  { Texture args }
  D3DTA_DIFFUSE  = 0;
  D3DTA_CURRENT  = 1;
  D3DTA_TEXTURE  = 2;
  D3DTA_TFACTOR  = 3;

  { Texture address modes }
  D3DTADDRESS_WRAP   = 1;
  D3DTADDRESS_MIRROR = 2;
  D3DTADDRESS_CLAMP  = 3;
  D3DTADDRESS_BORDER = 4;

  { Texture filter types }
  D3DTEXF_NONE   = 0;
  D3DTEXF_POINT  = 1;
  D3DTEXF_LINEAR = 2;

  { D3DX constants }
  D3DX_DEFAULT       = DWORD($FFFFFFFF);
  D3DX_FILTER_NONE   = 1;
  D3DX_FILTER_POINT  = 2;
  D3DX_FILTER_LINEAR = 3;

type
  TD3DColor = DWORD;

  TD3DVector = packed record
    x, y, z: Single;
  end;
  PD3DVector = ^TD3DVector;

  TD3DColorValue = packed record
    r, g, b, a: Single;
  end;
  PD3DColorValue = ^TD3DColorValue;

  TD3DMatrix = packed record
    case Integer of
      0: (
        _11, _12, _13, _14: Single;
        _21, _22, _23, _24: Single;
        _31, _32, _33, _34: Single;
        _41, _42, _43, _44: Single;
      );
      1: (m: array[0..3, 0..3] of Single);
  end;
  PD3DMatrix = ^TD3DMatrix;

  TD3DViewport8 = packed record
    X: DWORD;
    Y: DWORD;
    Width: DWORD;
    Height: DWORD;
    MinZ: Single;
    MaxZ: Single;
  end;
  PD3DViewport8 = ^TD3DViewport8;

  TD3DMaterial8 = packed record
    Diffuse: TD3DColorValue;
    Ambient: TD3DColorValue;
    Specular: TD3DColorValue;
    Emissive: TD3DColorValue;
    Power: Single;
  end;
  PD3DMaterial8 = ^TD3DMaterial8;

  TD3DLight8 = packed record
    _Type: DWORD;
    Diffuse: TD3DColorValue;
    Specular: TD3DColorValue;
    Ambient: TD3DColorValue;
    Position: TD3DVector;
    Direction: TD3DVector;
    Range: Single;
    Falloff: Single;
    Attenuation0: Single;
    Attenuation1: Single;
    Attenuation2: Single;
    Theta: Single;
    Phi: Single;
  end;
  PD3DLight8 = ^TD3DLight8;

  TD3DDisplayMode = packed record
    Width: UINT;
    Height: UINT;
    RefreshRate: UINT;
    Format: DWORD;
  end;
  PD3DDisplayMode = ^TD3DDisplayMode;

  TD3DPresentParameters = packed record
    BackBufferWidth: UINT;
    BackBufferHeight: UINT;
    BackBufferFormat: DWORD;
    BackBufferCount: UINT;
    MultiSampleType: DWORD;
    SwapEffect: DWORD;
    hDeviceWindow: HWND;
    Windowed: BOOL;
    EnableAutoDepthStencil: BOOL;
    AutoDepthStencilFormat: DWORD;
    Flags: DWORD;
    FullScreen_RefreshRateInHz: UINT;
    FullScreen_PresentationInterval: UINT;
  end;
  PD3DPresentParameters = ^TD3DPresentParameters;

  TD3DSurfaceDesc = packed record
    Format: DWORD;
    _Type: DWORD;
    Usage: DWORD;
    Pool: DWORD;
    Size: UINT;
    MultiSampleType: DWORD;
    Width: UINT;
    Height: UINT;
  end;
  PD3DSurfaceDesc = ^TD3DSurfaceDesc;

  TD3DLockedRect = packed record
    Pitch: Integer;
    pBits: Pointer;
  end;
  PD3DLockedRect = ^TD3DLockedRect;

  TD3DVertexBufferDesc = packed record
    Format: DWORD;
    _Type: DWORD;
    Usage: DWORD;
    Pool: DWORD;
    Size: UINT;
    FVF: DWORD;
  end;
  PD3DVertexBufferDesc = ^TD3DVertexBufferDesc;

  TD3DCaps8 = packed record
    DeviceType: DWORD;
    AdapterOrdinal: UINT;
    Caps: DWORD;
    Caps2: DWORD;
    Caps3: DWORD;
    PresentationIntervals: DWORD;
    CursorCaps: DWORD;
    DevCaps: DWORD;
    PrimitiveMiscCaps: DWORD;
    RasterCaps: DWORD;
    ZCmpCaps: DWORD;
    SrcBlendCaps: DWORD;
    DestBlendCaps: DWORD;
    AlphaCmpCaps: DWORD;
    ShadeCaps: DWORD;
    TextureCaps: DWORD;
    TextureFilterCaps: DWORD;
    CubeTextureFilterCaps: DWORD;
    VolumeTextureFilterCaps: DWORD;
    TextureAddressCaps: DWORD;
    VolumeTextureAddressCaps: DWORD;
    LineCaps: DWORD;
    MaxTextureWidth: DWORD;
    MaxTextureHeight: DWORD;
    MaxVolumeExtent: DWORD;
    MaxTextureRepeat: DWORD;
    MaxTextureAspectRatio: DWORD;
    MaxAnisotropy: DWORD;
    MaxVertexW: Single;
    GuardBandLeft: Single;
    GuardBandTop: Single;
    GuardBandRight: Single;
    GuardBandBottom: Single;
    ExtentsAdjust: Single;
    StencilCaps: DWORD;
    FVFCaps: DWORD;
    TextureOpCaps: DWORD;
    MaxTextureBlendStages: DWORD;
    MaxSimultaneousTextures: DWORD;
    VertexProcessingCaps: DWORD;
    MaxActiveLights: DWORD;
    MaxUserClipPlanes: DWORD;
    MaxVertexBlendMatrices: DWORD;
    MaxVertexBlendMatrixIndex: DWORD;
    MaxPointSize: Single;
    MaxPrimitiveCount: DWORD;
    MaxVertexIndex: DWORD;
    MaxStreams: DWORD;
    MaxStreamStride: DWORD;
    VertexShaderVersion: DWORD;
    MaxVertexShaderConst: DWORD;
    PixelShaderVersion: DWORD;
    MaxPixelShaderValue: Single;
  end;
  PD3DCaps8 = ^TD3DCaps8;

  IDirect3DDevice8 = interface;

  IDirect3D8 = interface(IUnknown)
    ['{1DD9E8DA-1C77-4D40-B0CF-98FEFDFF9512}']
    function RegisterSoftwareDevice(pInitializeFunction: Pointer): HResult; stdcall;
    function GetAdapterCount: UINT; stdcall;
    function GetAdapterIdentifier(Adapter: UINT; Flags: DWORD; pIdentifier: Pointer): HResult; stdcall;
    function GetAdapterModeCount(Adapter: UINT): UINT; stdcall;
    function EnumAdapterModes(Adapter, Mode: UINT; out pMode: TD3DDisplayMode): HResult; stdcall;
    function GetAdapterDisplayMode(Adapter: UINT; out pMode: TD3DDisplayMode): HResult; stdcall;
    function CheckDeviceType(Adapter: UINT; CheckType, DisplayFormat, BackBufferFormat: DWORD; Windowed: BOOL): HResult; stdcall;
    function CheckDeviceFormat(Adapter: UINT; DeviceType, AdapterFormat, Usage, RType, CheckFormat: DWORD): HResult; stdcall;
    function CheckDeviceMultiSampleType(Adapter: UINT; DeviceType, SurfaceFormat: DWORD; Windowed: BOOL; MultiSampleType: DWORD): HResult; stdcall;
    function CheckDepthStencilMatch(Adapter: UINT; DeviceType, AdapterFormat, RenderTargetFormat, DepthStencilFormat: DWORD): HResult; stdcall;
    function GetDeviceCaps(Adapter: UINT; DeviceType: DWORD; out pCaps: TD3DCaps8): HResult; stdcall;
    function GetAdapterMonitor(Adapter: UINT): HMONITOR; stdcall;
    function CreateDevice(Adapter: UINT; DeviceType: DWORD; hFocusWindow: HWND; BehaviorFlags: DWORD;
      var pPresentationParameters: TD3DPresentParameters; out ppReturnedDeviceInterface: IDirect3DDevice8): HResult; stdcall;
  end;

  IDirect3DSurface8 = interface(IUnknown)
    ['{B96EEBCA-B326-4EA5-882F-2FF5BAE021DD}']
    function GetDevice(out ppDevice: IDirect3DDevice8): HResult; stdcall;
    function SetPrivateData(const refguid: TGUID; pData: Pointer; SizeOfData, Flags: DWORD): HResult; stdcall;
    function GetPrivateData(const refguid: TGUID; pData: Pointer; var pSizeOfData: DWORD): HResult; stdcall;
    function FreePrivateData(const refguid: TGUID): HResult; stdcall;
    function GetContainer(const riid: TGUID; out ppContainer: Pointer): HResult; stdcall;
    function GetDesc(out pDesc: TD3DSurfaceDesc): HResult; stdcall;
    function LockRect(out pLockedRect: TD3DLockedRect; pRect: PRect; Flags: DWORD): HResult; stdcall;
    function UnlockRect: HResult; stdcall;
  end;

  IDirect3DResource8 = interface(IUnknown)
    ['{1B36BB7B-09B7-410A-B445-7D1430D7B33F}']
    function GetDevice(out ppDevice: IDirect3DDevice8): HResult; stdcall;
    function SetPrivateData(const refguid: TGUID; pData: Pointer; SizeOfData, Flags: DWORD): HResult; stdcall;
    function GetPrivateData(const refguid: TGUID; pData: Pointer; var pSizeOfData: DWORD): HResult; stdcall;
    function FreePrivateData(const refguid: TGUID): HResult; stdcall;
    function SetPriority(PriorityNew: DWORD): DWORD; stdcall;
    function GetPriority: DWORD; stdcall;
    procedure PreLoad; stdcall;
    function GetType: DWORD; stdcall;
  end;

  IDirect3DBaseTexture8 = interface(IDirect3DResource8)
    ['{B4211CFA-51B9-4A9F-AB78-DB99B2BB678E}']
    function SetLOD(LODNew: DWORD): DWORD; stdcall;
    function GetLOD: DWORD; stdcall;
    function GetLevelCount: DWORD; stdcall;
  end;

  IDirect3DTexture8 = interface(IDirect3DBaseTexture8)
    ['{E4CDD575-2866-4F01-B12E-7EECE1EC9358}']
    function GetLevelDesc(Level: UINT; out pDesc: TD3DSurfaceDesc): HResult; stdcall;
    function GetSurfaceLevel(Level: UINT; out ppSurfaceLevel: IDirect3DSurface8): HResult; stdcall;
    function LockRect(Level: UINT; out pLockedRect: TD3DLockedRect; pRect: PRect; Flags: DWORD): HResult; stdcall;
    function UnlockRect(Level: UINT): HResult; stdcall;
    function AddDirtyRect(pDirtyRect: PRect): HResult; stdcall;
  end;

  IDirect3DVertexBuffer8 = interface(IDirect3DResource8)
    ['{8AEEEAC7-05F9-44D4-B591-000B0DF1CB95}']
    function Lock(OffsetToLock, SizeToLock: UINT; out ppbData: Pointer; Flags: DWORD): HResult; stdcall;
    function Unlock: HResult; stdcall;
    function GetDesc(out pDesc: TD3DVertexBufferDesc): HResult; stdcall;
  end;

  IDirect3DIndexBuffer8 = interface(IDirect3DResource8)
    ['{0E689C9A-053D-44A0-9D92-DB0E3D750F86}']
    function Lock(OffsetToLock, SizeToLock: UINT; out ppbData: Pointer; Flags: DWORD): HResult; stdcall;
    function Unlock: HResult; stdcall;
    function GetDesc(pDesc: Pointer): HResult; stdcall;
  end;

  IDirect3DDevice8 = interface(IUnknown)
    ['{7385E5DF-8FE8-41D5-86B6-D7B48547B6CF}']
    function TestCooperativeLevel: HResult; stdcall;
    function GetAvailableTextureMem: UINT; stdcall;
    function ResourceManagerDiscardBytes(Bytes: DWORD): HResult; stdcall;
    function GetDirect3D(out ppD3D8: IDirect3D8): HResult; stdcall;
    function GetDeviceCaps(out pCaps: TD3DCaps8): HResult; stdcall;
    function GetDisplayMode(out pMode: TD3DDisplayMode): HResult; stdcall;
    function GetCreationParameters(pParameters: Pointer): HResult; stdcall;
    function SetCursorProperties(XHotSpot, YHotSpot: UINT; pCursorBitmap: IDirect3DSurface8): HResult; stdcall;
    procedure SetCursorPosition(XScreenSpace, YScreenSpace: Integer; Flags: DWORD); stdcall;
    function ShowCursor(bShow: BOOL): BOOL; stdcall;
    function CreateAdditionalSwapChain(var pPresentationParameters: TD3DPresentParameters; out pSwapChain: IUnknown): HResult; stdcall;
    function Reset(var pPresentationParameters: TD3DPresentParameters): HResult; stdcall;
    function Present(pSourceRect, pDestRect: PRect; hDestWindowOverride: HWND; pDirtyRegion: Pointer): HResult; stdcall;
    function GetBackBuffer(BackBuffer, _Type: UINT; out ppBackBuffer: IDirect3DSurface8): HResult; stdcall;
    function GetRasterStatus(pRasterStatus: Pointer): HResult; stdcall;
    procedure SetGammaRamp(Flags: DWORD; pRamp: Pointer); stdcall;
    procedure GetGammaRamp(pRamp: Pointer); stdcall;
    function CreateTexture(Width, Height, Levels: UINT; Usage, Format, Pool: DWORD; out ppTexture: IDirect3DTexture8): HResult; stdcall;
    function CreateVolumeTexture(Width, Height, Depth, Levels: UINT; Usage, Format, Pool: DWORD; out ppVolumeTexture: IUnknown): HResult; stdcall;
    function CreateCubeTexture(EdgeLength, Levels: UINT; Usage, Format, Pool: DWORD; out ppCubeTexture: IUnknown): HResult; stdcall;
    function CreateVertexBuffer(Length: UINT; Usage, FVF, Pool: DWORD; out ppVertexBuffer: IDirect3DVertexBuffer8): HResult; stdcall;
    function CreateIndexBuffer(Length: UINT; Usage, Format, Pool: DWORD; out ppIndexBuffer: IDirect3DIndexBuffer8): HResult; stdcall;
    function CreateRenderTarget(Width, Height: UINT; Format, MultiSample: DWORD; Lockable: BOOL; out ppSurface: IDirect3DSurface8): HResult; stdcall;
    function CreateDepthStencilSurface(Width, Height: UINT; Format, MultiSample: DWORD; out ppSurface: IDirect3DSurface8): HResult; stdcall;
    function CreateImageSurface(Width, Height: UINT; Format: DWORD; out ppSurface: IDirect3DSurface8): HResult; stdcall;
    function CopyRects(pSourceSurface: IDirect3DSurface8; pSourceRectsArray: PRect; cRects: UINT;
      pDestinationSurface: IDirect3DSurface8; pDestPointsArray: PPoint): HResult; stdcall;
    function UpdateTexture(pSourceTexture, pDestinationTexture: IDirect3DBaseTexture8): HResult; stdcall;
    function GetFrontBuffer(pDestSurface: IDirect3DSurface8): HResult; stdcall;
    function SetRenderTarget(pRenderTarget, pNewZStencil: IDirect3DSurface8): HResult; stdcall;
    function GetRenderTarget(out ppRenderTarget: IDirect3DSurface8): HResult; stdcall;
    function GetDepthStencilSurface(out ppZStencilSurface: IDirect3DSurface8): HResult; stdcall;
    function BeginScene: HResult; stdcall;
    function EndScene: HResult; stdcall;
    function Clear(Count: DWORD; pRects: Pointer; Flags: DWORD; Color: TD3DColor; Z: Single; Stencil: DWORD): HResult; stdcall;
    function SetTransform(State: DWORD; const pMatrix: TD3DMatrix): HResult; stdcall;
    function GetTransform(State: DWORD; out pMatrix: TD3DMatrix): HResult; stdcall;
    function MultiplyTransform(State: DWORD; const pMatrix: TD3DMatrix): HResult; stdcall;
    function SetViewport(const pViewport: TD3DViewport8): HResult; stdcall;
    function GetViewport(out pViewport: TD3DViewport8): HResult; stdcall;
    function SetMaterial(const pMaterial: TD3DMaterial8): HResult; stdcall;
    function GetMaterial(out pMaterial: TD3DMaterial8): HResult; stdcall;
    function SetLight(Index: DWORD; const pLight: TD3DLight8): HResult; stdcall;
    function GetLight(Index: DWORD; out pLight: TD3DLight8): HResult; stdcall;
    function LightEnable(Index: DWORD; Enable: BOOL): HResult; stdcall;
    function GetLightEnable(Index: DWORD; out pEnable: BOOL): HResult; stdcall;
    function SetClipPlane(Index: DWORD; pPlane: PSingle): HResult; stdcall;
    function GetClipPlane(Index: DWORD; pPlane: PSingle): HResult; stdcall;
    function SetRenderState(State, Value: DWORD): HResult; stdcall;
    function GetRenderState(State: DWORD; out pValue: DWORD): HResult; stdcall;
    function BeginStateBlock: HResult; stdcall;
    function EndStateBlock(out pToken: DWORD): HResult; stdcall;
    function ApplyStateBlock(Token: DWORD): HResult; stdcall;
    function CaptureStateBlock(Token: DWORD): HResult; stdcall;
    function DeleteStateBlock(Token: DWORD): HResult; stdcall;
    function CreateStateBlock(_Type: DWORD; out pToken: DWORD): HResult; stdcall;
    function SetClipStatus(pClipStatus: Pointer): HResult; stdcall;
    function GetClipStatus(pClipStatus: Pointer): HResult; stdcall;
    function GetTexture(Stage: DWORD; out ppTexture: IDirect3DBaseTexture8): HResult; stdcall;
    function SetTexture(Stage: DWORD; pTexture: IDirect3DBaseTexture8): HResult; stdcall;
    function GetTextureStageState(Stage, _Type: DWORD; out pValue: DWORD): HResult; stdcall;
    function SetTextureStageState(Stage, _Type, Value: DWORD): HResult; stdcall;
    function ValidateDevice(out pNumPasses: DWORD): HResult; stdcall;
    function GetInfo(DevInfoID: DWORD; pDevInfoStruct: Pointer; DevInfoStructSize: DWORD): HResult; stdcall;
    function SetPaletteEntries(PaletteNumber: UINT; pEntries: Pointer): HResult; stdcall;
    function GetPaletteEntries(PaletteNumber: UINT; pEntries: Pointer): HResult; stdcall;
    function SetCurrentTexturePalette(PaletteNumber: UINT): HResult; stdcall;
    function GetCurrentTexturePalette(out pPaletteNumber: UINT): HResult; stdcall;
    function DrawPrimitive(PrimitiveType, StartVertex, PrimitiveCount: DWORD): HResult; stdcall;
    function DrawIndexedPrimitive(PrimitiveType, MinIndex, NumVertices, StartIndex, PrimCount: DWORD): HResult; stdcall;
    function DrawPrimitiveUP(PrimitiveType, PrimitiveCount: DWORD; pVertexStreamZeroData: Pointer; VertexStreamZeroStride: UINT): HResult; stdcall;
    function DrawIndexedPrimitiveUP(PrimitiveType, MinVertexIndex, NumVertexIndices, PrimitiveCount: DWORD;
      pIndexData: Pointer; IndexDataFormat: DWORD; pVertexStreamZeroData: Pointer; VertexStreamZeroStride: UINT): HResult; stdcall;
    function ProcessVertices(SrcStartIndex, DestIndex, VertexCount: UINT; pDestBuffer: IDirect3DVertexBuffer8; Flags: DWORD): HResult; stdcall;
    function CreateVertexShader(pDeclaration, pFunction: PDWORD; out pHandle: DWORD; Usage: DWORD): HResult; stdcall;
    function SetVertexShader(Handle: DWORD): HResult; stdcall;
    function GetVertexShader(out pHandle: DWORD): HResult; stdcall;
    function DeleteVertexShader(Handle: DWORD): HResult; stdcall;
    function SetVertexShaderConstant(Register: DWORD; pConstantData: Pointer; ConstantCount: DWORD): HResult; stdcall;
    function GetVertexShaderConstant(Register: DWORD; pConstantData: Pointer; ConstantCount: DWORD): HResult; stdcall;
    function GetVertexShaderDeclaration(Handle: DWORD; pData: Pointer; var pSizeOfData: DWORD): HResult; stdcall;
    function GetVertexShaderFunction(Handle: DWORD; pData: Pointer; var pSizeOfData: DWORD): HResult; stdcall;
    function SetStreamSource(StreamNumber: UINT; pStreamData: IDirect3DVertexBuffer8; Stride: UINT): HResult; stdcall;
    function GetStreamSource(StreamNumber: UINT; out ppStreamData: IDirect3DVertexBuffer8; out pStride: UINT): HResult; stdcall;
    function SetIndices(pIndexData: IDirect3DIndexBuffer8; BaseVertexIndex: UINT): HResult; stdcall;
    function GetIndices(out ppIndexData: IDirect3DIndexBuffer8; out pBaseVertexIndex: UINT): HResult; stdcall;
    function CreatePixelShader(pFunction: PDWORD; out pHandle: DWORD): HResult; stdcall;
    function SetPixelShader(Handle: DWORD): HResult; stdcall;
    function GetPixelShader(out pHandle: DWORD): HResult; stdcall;
    function DeletePixelShader(Handle: DWORD): HResult; stdcall;
    function SetPixelShaderConstant(Register: DWORD; pConstantData: Pointer; ConstantCount: DWORD): HResult; stdcall;
    function GetPixelShaderConstant(Register: DWORD; pConstantData: Pointer; ConstantCount: DWORD): HResult; stdcall;
    function GetPixelShaderFunction(Handle: DWORD; pData: Pointer; var pSizeOfData: DWORD): HResult; stdcall;
    function DrawRectPatch(Handle: UINT; pNumSegs: PSingle; pRectPatchInfo: Pointer): HResult; stdcall;
    function DrawTriPatch(Handle: UINT; pNumSegs: PSingle; pTriPatchInfo: Pointer): HResult; stdcall;
    function DeletePatch(Handle: UINT): HResult; stdcall;
  end;

function Direct3DCreate8(SDKVersion: UINT): IDirect3D8;

{ D3DX8 dynamic loader (matches gm81.exe sub_531118) with pure-Pascal fallbacks }
function LoadD3DX8DLL(const DllPath: string): Boolean;
function UnloadD3DX8DLL: Boolean;

function D3DXVector3(x, y, z: Single): TD3DVector; inline;
function D3DXMatrixIdentity(out mOut: TD3DMatrix): PD3DMatrix;
function D3DXMatrixScaling(out mOut: TD3DMatrix; sx, sy, sz: Single): PD3DMatrix;
function D3DXMatrixTranslation(out mOut: TD3DMatrix; x, y, z: Single): PD3DMatrix;
function D3DXMatrixRotationX(out mOut: TD3DMatrix; Angle: Single): PD3DMatrix;
function D3DXMatrixRotationY(out mOut: TD3DMatrix; Angle: Single): PD3DMatrix;
function D3DXMatrixRotationZ(out mOut: TD3DMatrix; Angle: Single): PD3DMatrix;
function D3DXMatrixRotationAxis(out mOut: TD3DMatrix; const pV: TD3DVector; Angle: Single): PD3DMatrix;
function D3DXMatrixMultiply(out mOut: TD3DMatrix; const m1, m2: TD3DMatrix): PD3DMatrix;
function D3DXMatrixLookAtLH(out mOut: TD3DMatrix; const pEye, pAt, pUp: TD3DVector): PD3DMatrix;
function D3DXMatrixPerspectiveFovLH(out mOut: TD3DMatrix; fovy, Aspect, zn, zf: Single): PD3DMatrix;
function D3DXMatrixPerspectiveLH(out mOut: TD3DMatrix; w, h, zn, zf: Single): PD3DMatrix;
function D3DXMatrixOrthoLH(out mOut: TD3DMatrix; w, h, zn, zf: Single): PD3DMatrix;
function D3DXCheckTextureRequirements(pDevice: IDirect3DDevice8; var pWidth, pHeight, pNumMipLevels: UINT;
  Usage: DWORD; var pFormat: DWORD; Pool: DWORD): HResult;
function D3DXCreateTexture(pDevice: IDirect3DDevice8; Width, Height, MipLevels: UINT;
  Usage, Format, Pool: DWORD; out ppTexture: IDirect3DTexture8): HResult;
function D3DXLoadSurfaceFromMemory(pDestSurface: IDirect3DSurface8; pDestPalette: Pointer; pDestRect: PRect;
  pSrcMemory: Pointer; SrcFormat: DWORD; SrcPitch: UINT; pSrcPalette: Pointer; pSrcRect: PRect;
  Filter: DWORD; ColorKey: TD3DColor): HResult;
function D3DXGetErrorString(hr: HResult): string;

function SingleToDWORD(f: Single): DWORD; inline;

implementation

type
  TDirect3DCreate8Func = function(SDKVersion: UINT): Pointer; stdcall;
  TD3DXMatrixScalingFunc = function(out pOut: TD3DMatrix; sx, sy, sz: Single): PD3DMatrix; stdcall;
  TD3DXMatrixTranslationFunc = function(out pOut: TD3DMatrix; x, y, z: Single): PD3DMatrix; stdcall;
  TD3DXMatrixRotationAxis1Func = function(out pOut: TD3DMatrix; Angle: Single): PD3DMatrix; stdcall;
  TD3DXMatrixRotationAxisFunc = function(out pOut: TD3DMatrix; const pV: TD3DVector; Angle: Single): PD3DMatrix; stdcall;
  TD3DXMatrixMultiplyFunc = function(out pOut: TD3DMatrix; const pM1, pM2: TD3DMatrix): PD3DMatrix; stdcall;
  TD3DXMatrixLookAtLHFunc = function(out pOut: TD3DMatrix; const pEye, pAt, pUp: TD3DVector): PD3DMatrix; stdcall;
  TD3DXMatrixPerspectiveFovLHFunc = function(out pOut: TD3DMatrix; fovy, Aspect, zn, zf: Single): PD3DMatrix; stdcall;
  TD3DXMatrixPerspectiveLHFunc = function(out pOut: TD3DMatrix; w, h, zn, zf: Single): PD3DMatrix; stdcall;
  TD3DXMatrixOrthoLHFunc = function(out pOut: TD3DMatrix; w, h, zn, zf: Single): PD3DMatrix; stdcall;
  TD3DXCheckTextureRequirementsFunc = function(pDevice: IDirect3DDevice8; pWidth, pHeight, pNumMipLevels: PUINT;
    Usage: DWORD; pFormat: PDWORD; Pool: DWORD): HResult; stdcall;
  TD3DXCreateTextureFunc = function(pDevice: IDirect3DDevice8; Width, Height, MipLevels: UINT;
    Usage, Format, Pool: DWORD; out ppTexture: IDirect3DTexture8): HResult; stdcall;
  TD3DXLoadSurfaceFromMemoryFunc = function(pDestSurface: IDirect3DSurface8; pDestPalette: Pointer; pDestRect: PRect;
    pSrcMemory: Pointer; SrcFormat: DWORD; SrcPitch: UINT; pSrcPalette: Pointer; pSrcRect: PRect;
    Filter: DWORD; ColorKey: TD3DColor): HResult; stdcall;
  TD3DXGetErrorStringAFunc = procedure(hr: HResult; pBuffer: PAnsiChar; BufferLen: UINT); stdcall;

var
  D3D8Lib: HMODULE = 0;
  D3D8CreateProc: TDirect3DCreate8Func = nil;

  D3DX8Lib: HMODULE = 0;
  pD3DXMatrixScaling: TD3DXMatrixScalingFunc = nil;
  pD3DXMatrixTranslation: TD3DXMatrixTranslationFunc = nil;
  pD3DXMatrixRotationX: TD3DXMatrixRotationAxis1Func = nil;
  pD3DXMatrixRotationY: TD3DXMatrixRotationAxis1Func = nil;
  pD3DXMatrixRotationZ: TD3DXMatrixRotationAxis1Func = nil;
  pD3DXMatrixRotationAxis: TD3DXMatrixRotationAxisFunc = nil;
  pD3DXMatrixMultiply: TD3DXMatrixMultiplyFunc = nil;
  pD3DXMatrixLookAtLH: TD3DXMatrixLookAtLHFunc = nil;
  pD3DXMatrixPerspectiveFovLH: TD3DXMatrixPerspectiveFovLHFunc = nil;
  pD3DXMatrixPerspectiveLH: TD3DXMatrixPerspectiveLHFunc = nil;
  pD3DXMatrixOrthoLH: TD3DXMatrixOrthoLHFunc = nil;
  pD3DXCheckTextureRequirements: TD3DXCheckTextureRequirementsFunc = nil;
  pD3DXCreateTexture: TD3DXCreateTextureFunc = nil;
  pD3DXLoadSurfaceFromMemory: TD3DXLoadSurfaceFromMemoryFunc = nil;
  pD3DXGetErrorStringA: TD3DXGetErrorStringAFunc = nil;

function SingleToDWORD(f: Single): DWORD; inline;
begin
  Move(f, Result, SizeOf(DWORD));
end;

function Direct3DCreate8(SDKVersion: UINT): IDirect3D8;
var
  p: Pointer;
begin
  Result := nil;
  if D3D8Lib = 0 then
  begin
    D3D8Lib := LoadLibraryW('d3d8.dll');
    if D3D8Lib <> 0 then
      D3D8CreateProc := TDirect3DCreate8Func(GetProcAddress(D3D8Lib, 'Direct3DCreate8'));
  end;
  if Assigned(D3D8CreateProc) then
  begin
    p := D3D8CreateProc(SDKVersion);
    Pointer(Result) := p;
  end;
end;

function LoadD3DX8DLL(const DllPath: string): Boolean;
var
  WPath: WideString;
begin
  Result := False;
  if D3DX8Lib <> 0 then
    UnloadD3DX8DLL;
  WPath := UTF8Decode(DllPath);
  D3DX8Lib := LoadLibraryW(PWideChar(WPath));
  if D3DX8Lib <> 0 then
  begin
    pD3DXMatrixScaling := TD3DXMatrixScalingFunc(GetProcAddress(D3DX8Lib, 'D3DXMatrixScaling'));
    pD3DXMatrixTranslation := TD3DXMatrixTranslationFunc(GetProcAddress(D3DX8Lib, 'D3DXMatrixTranslation'));
    pD3DXMatrixRotationX := TD3DXMatrixRotationAxis1Func(GetProcAddress(D3DX8Lib, 'D3DXMatrixRotationX'));
    pD3DXMatrixRotationY := TD3DXMatrixRotationAxis1Func(GetProcAddress(D3DX8Lib, 'D3DXMatrixRotationY'));
    pD3DXMatrixRotationZ := TD3DXMatrixRotationAxis1Func(GetProcAddress(D3DX8Lib, 'D3DXMatrixRotationZ'));
    pD3DXMatrixRotationAxis := TD3DXMatrixRotationAxisFunc(GetProcAddress(D3DX8Lib, 'D3DXMatrixRotationAxis'));
    pD3DXMatrixMultiply := TD3DXMatrixMultiplyFunc(GetProcAddress(D3DX8Lib, 'D3DXMatrixMultiply'));
    pD3DXMatrixLookAtLH := TD3DXMatrixLookAtLHFunc(GetProcAddress(D3DX8Lib, 'D3DXMatrixLookAtLH'));
    pD3DXMatrixPerspectiveFovLH := TD3DXMatrixPerspectiveFovLHFunc(GetProcAddress(D3DX8Lib, 'D3DXMatrixPerspectiveFovLH'));
    pD3DXMatrixPerspectiveLH := TD3DXMatrixPerspectiveLHFunc(GetProcAddress(D3DX8Lib, 'D3DXMatrixPerspectiveLH'));
    pD3DXMatrixOrthoLH := TD3DXMatrixOrthoLHFunc(GetProcAddress(D3DX8Lib, 'D3DXMatrixOrthoLH'));
    pD3DXCheckTextureRequirements := TD3DXCheckTextureRequirementsFunc(GetProcAddress(D3DX8Lib, 'D3DXCheckTextureRequirements'));
    pD3DXCreateTexture := TD3DXCreateTextureFunc(GetProcAddress(D3DX8Lib, 'D3DXCreateTexture'));
    pD3DXLoadSurfaceFromMemory := TD3DXLoadSurfaceFromMemoryFunc(GetProcAddress(D3DX8Lib, 'D3DXLoadSurfaceFromMemory'));
    pD3DXGetErrorStringA := TD3DXGetErrorStringAFunc(GetProcAddress(D3DX8Lib, 'D3DXGetErrorStringA'));
    Result := True;
  end;
end;

function UnloadD3DX8DLL: Boolean;
begin
  Result := False;
  if D3DX8Lib <> 0 then
  begin
    FreeLibrary(D3DX8Lib);
    D3DX8Lib := 0;
    pD3DXMatrixScaling := nil;
    pD3DXMatrixTranslation := nil;
    pD3DXMatrixRotationX := nil;
    pD3DXMatrixRotationY := nil;
    pD3DXMatrixRotationZ := nil;
    pD3DXMatrixRotationAxis := nil;
    pD3DXMatrixMultiply := nil;
    pD3DXMatrixLookAtLH := nil;
    pD3DXMatrixPerspectiveFovLH := nil;
    pD3DXMatrixPerspectiveLH := nil;
    pD3DXMatrixOrthoLH := nil;
    pD3DXCheckTextureRequirements := nil;
    pD3DXCreateTexture := nil;
    pD3DXLoadSurfaceFromMemory := nil;
    pD3DXGetErrorStringA := nil;
    Result := True;
  end;
end;

function D3DXVector3(x, y, z: Single): TD3DVector; inline;
begin
  Result.x := x;
  Result.y := y;
  Result.z := z;
end;

function D3DXMatrixIdentity(out mOut: TD3DMatrix): PD3DMatrix;
begin
  FillChar(mOut, SizeOf(mOut), 0);
  mOut._11 := 1.0;
  mOut._22 := 1.0;
  mOut._33 := 1.0;
  mOut._44 := 1.0;
  Result := @mOut;
end;

function D3DXMatrixScaling(out mOut: TD3DMatrix; sx, sy, sz: Single): PD3DMatrix;
begin
  if Assigned(pD3DXMatrixScaling) then
  begin
    Result := pD3DXMatrixScaling(mOut, sx, sy, sz);
    Exit;
  end;
  D3DXMatrixIdentity(mOut);
  mOut._11 := sx;
  mOut._22 := sy;
  mOut._33 := sz;
  Result := @mOut;
end;

function D3DXMatrixTranslation(out mOut: TD3DMatrix; x, y, z: Single): PD3DMatrix;
begin
  if Assigned(pD3DXMatrixTranslation) then
  begin
    Result := pD3DXMatrixTranslation(mOut, x, y, z);
    Exit;
  end;
  D3DXMatrixIdentity(mOut);
  mOut._41 := x;
  mOut._42 := y;
  mOut._43 := z;
  Result := @mOut;
end;

function D3DXMatrixRotationX(out mOut: TD3DMatrix; Angle: Single): PD3DMatrix;
var
  s, c: Single;
begin
  if Assigned(pD3DXMatrixRotationX) then
  begin
    Result := pD3DXMatrixRotationX(mOut, Angle);
    Exit;
  end;
  s := Sin(Angle);
  c := Cos(Angle);
  D3DXMatrixIdentity(mOut);
  mOut._22 := c;
  mOut._23 := s;
  mOut._32 := -s;
  mOut._33 := c;
  Result := @mOut;
end;

function D3DXMatrixRotationY(out mOut: TD3DMatrix; Angle: Single): PD3DMatrix;
var
  s, c: Single;
begin
  if Assigned(pD3DXMatrixRotationY) then
  begin
    Result := pD3DXMatrixRotationY(mOut, Angle);
    Exit;
  end;
  s := Sin(Angle);
  c := Cos(Angle);
  D3DXMatrixIdentity(mOut);
  mOut._11 := c;
  mOut._13 := -s;
  mOut._31 := s;
  mOut._33 := c;
  Result := @mOut;
end;

function D3DXMatrixRotationZ(out mOut: TD3DMatrix; Angle: Single): PD3DMatrix;
var
  s, c: Single;
begin
  if Assigned(pD3DXMatrixRotationZ) then
  begin
    Result := pD3DXMatrixRotationZ(mOut, Angle);
    Exit;
  end;
  s := Sin(Angle);
  c := Cos(Angle);
  D3DXMatrixIdentity(mOut);
  mOut._11 := c;
  mOut._12 := s;
  mOut._21 := -s;
  mOut._22 := c;
  Result := @mOut;
end;

function D3DXMatrixRotationAxis(out mOut: TD3DMatrix; const pV: TD3DVector; Angle: Single): PD3DMatrix;
var
  len, x, y, z, s, c, t: Single;
begin
  if Assigned(pD3DXMatrixRotationAxis) then
  begin
    Result := pD3DXMatrixRotationAxis(mOut, pV, Angle);
    Exit;
  end;
  len := Sqrt(pV.x * pV.x + pV.y * pV.y + pV.z * pV.z);
  if len < 1e-8 then
  begin
    Result := D3DXMatrixIdentity(mOut);
    Exit;
  end;
  x := pV.x / len;
  y := pV.y / len;
  z := pV.z / len;
  s := Sin(Angle);
  c := Cos(Angle);
  t := 1.0 - c;
  D3DXMatrixIdentity(mOut);
  mOut._11 := t * x * x + c;
  mOut._12 := t * x * y + s * z;
  mOut._13 := t * x * z - s * y;
  mOut._21 := t * x * y - s * z;
  mOut._22 := t * y * y + c;
  mOut._23 := t * y * z + s * x;
  mOut._31 := t * x * z + s * y;
  mOut._32 := t * y * z - s * x;
  mOut._33 := t * z * z + c;
  Result := @mOut;
end;

function D3DXMatrixMultiply(out mOut: TD3DMatrix; const m1, m2: TD3DMatrix): PD3DMatrix;
var
  tmp: TD3DMatrix;
  i, j: Integer;
begin
  if Assigned(pD3DXMatrixMultiply) then
  begin
    Result := pD3DXMatrixMultiply(mOut, m1, m2);
    Exit;
  end;
  for i := 0 to 3 do
    for j := 0 to 3 do
      tmp.m[i, j] := m1.m[i, 0] * m2.m[0, j] + m1.m[i, 1] * m2.m[1, j] +
                     m1.m[i, 2] * m2.m[2, j] + m1.m[i, 3] * m2.m[3, j];
  mOut := tmp;
  Result := @mOut;
end;

function D3DXMatrixLookAtLH(out mOut: TD3DMatrix; const pEye, pAt, pUp: TD3DVector): PD3DMatrix;
var
  zx, zy, zz, zlen: Single;
  xx, xy, xz, xlen: Single;
  yx, yy, yz: Single;
begin
  if Assigned(pD3DXMatrixLookAtLH) then
  begin
    Result := pD3DXMatrixLookAtLH(mOut, pEye, pAt, pUp);
    Exit;
  end;
  zx := pAt.x - pEye.x;
  zy := pAt.y - pEye.y;
  zz := pAt.z - pEye.z;
  zlen := Sqrt(zx * zx + zy * zy + zz * zz);
  if zlen > 1e-8 then
  begin
    zx := zx / zlen;
    zy := zy / zlen;
    zz := zz / zlen;
  end;
  xx := pUp.y * zz - pUp.z * zy;
  xy := pUp.z * zx - pUp.x * zz;
  xz := pUp.x * zy - pUp.y * zx;
  xlen := Sqrt(xx * xx + xy * xy + xz * xz);
  if xlen > 1e-8 then
  begin
    xx := xx / xlen;
    xy := xy / xlen;
    xz := xz / xlen;
  end;
  yx := zy * xz - zz * xy;
  yy := zz * xx - zx * xz;
  yz := zx * xy - zy * xx;
  mOut._11 := xx;  mOut._12 := yx;  mOut._13 := zx;  mOut._14 := 0.0;
  mOut._21 := xy;  mOut._22 := yy;  mOut._23 := zy;  mOut._24 := 0.0;
  mOut._31 := xz;  mOut._32 := yz;  mOut._33 := zz;  mOut._34 := 0.0;
  mOut._41 := -(xx * pEye.x + xy * pEye.y + xz * pEye.z);
  mOut._42 := -(yx * pEye.x + yy * pEye.y + yz * pEye.z);
  mOut._43 := -(zx * pEye.x + zy * pEye.y + zz * pEye.z);
  mOut._44 := 1.0;
  Result := @mOut;
end;

function D3DXMatrixPerspectiveFovLH(out mOut: TD3DMatrix; fovy, Aspect, zn, zf: Single): PD3DMatrix;
var
  yScale, xScale, q: Single;
begin
  if Assigned(pD3DXMatrixPerspectiveFovLH) then
  begin
    Result := pD3DXMatrixPerspectiveFovLH(mOut, fovy, Aspect, zn, zf);
    Exit;
  end;
  FillChar(mOut, SizeOf(mOut), 0);
  yScale := 1.0 / Tan(fovy * 0.5);
  xScale := yScale / Aspect;
  q := zf / (zf - zn);
  mOut._11 := xScale;
  mOut._22 := yScale;
  mOut._33 := q;
  mOut._34 := 1.0;
  mOut._43 := -zn * q;
  Result := @mOut;
end;

function D3DXMatrixPerspectiveLH(out mOut: TD3DMatrix; w, h, zn, zf: Single): PD3DMatrix;
var
  q: Single;
begin
  if Assigned(pD3DXMatrixPerspectiveLH) then
  begin
    Result := pD3DXMatrixPerspectiveLH(mOut, w, h, zn, zf);
    Exit;
  end;
  FillChar(mOut, SizeOf(mOut), 0);
  q := zf / (zf - zn);
  mOut._11 := (2.0 * zn) / w;
  mOut._22 := (2.0 * zn) / h;
  mOut._33 := q;
  mOut._34 := 1.0;
  mOut._43 := -zn * q;
  Result := @mOut;
end;

function D3DXMatrixOrthoLH(out mOut: TD3DMatrix; w, h, zn, zf: Single): PD3DMatrix;
begin
  if Assigned(pD3DXMatrixOrthoLH) then
  begin
    Result := pD3DXMatrixOrthoLH(mOut, w, h, zn, zf);
    Exit;
  end;
  FillChar(mOut, SizeOf(mOut), 0);
  mOut._11 := 2.0 / w;
  mOut._22 := 2.0 / h;
  mOut._33 := 1.0 / (zf - zn);
  mOut._43 := -zn / (zf - zn);
  mOut._44 := 1.0;
  Result := @mOut;
end;

function NextPow2UInt(v: UINT): UINT;
begin
  if v <= 1 then
  begin
    Result := 1;
    Exit;
  end;
  Result := 1;
  while (Result < v) and (Result < $40000000) do
    Result := Result shl 1;
end;

function D3DXCheckTextureRequirements(pDevice: IDirect3DDevice8; var pWidth, pHeight, pNumMipLevels: UINT;
  Usage: DWORD; var pFormat: DWORD; Pool: DWORD): HResult;
var
  caps: TD3DCaps8;
begin
  if Assigned(pD3DXCheckTextureRequirements) then
  begin
    Result := pD3DXCheckTextureRequirements(pDevice, @pWidth, @pHeight, @pNumMipLevels, Usage, @pFormat, Pool);
    Exit;
  end;
  if pDevice = nil then
  begin
    Result := E_INVALIDARG;
    Exit;
  end;
  FillChar(caps, SizeOf(caps), 0);
  pDevice.GetDeviceCaps(caps);
  if pWidth = D3DX_DEFAULT then pWidth := 256;
  if pHeight = D3DX_DEFAULT then pHeight := 256;
  pWidth := NextPow2UInt(pWidth);
  pHeight := NextPow2UInt(pHeight);
  if (caps.MaxTextureWidth > 0) and (pWidth > caps.MaxTextureWidth) then
    pWidth := caps.MaxTextureWidth;
  if (caps.MaxTextureHeight > 0) and (pHeight > caps.MaxTextureHeight) then
    pHeight := caps.MaxTextureHeight;
  if pNumMipLevels = 0 then pNumMipLevels := 1;
  if pFormat = D3DFMT_UNKNOWN then pFormat := D3DFMT_A8R8G8B8;
  Result := D3D_OK;
end;

function D3DXCreateTexture(pDevice: IDirect3DDevice8; Width, Height, MipLevels: UINT;
  Usage, Format, Pool: DWORD; out ppTexture: IDirect3DTexture8): HResult;
var
  w, h, mips: UINT;
  fmt: DWORD;
begin
  ppTexture := nil;
  if Assigned(pD3DXCreateTexture) then
  begin
    Result := pD3DXCreateTexture(pDevice, Width, Height, MipLevels, Usage, Format, Pool, ppTexture);
    Exit;
  end;
  if pDevice = nil then
  begin
    Result := E_INVALIDARG;
    Exit;
  end;
  w := Width;
  h := Height;
  mips := MipLevels;
  fmt := Format;
  D3DXCheckTextureRequirements(pDevice, w, h, mips, Usage, fmt, Pool);
  Result := pDevice.CreateTexture(w, h, mips, Usage, fmt, Pool, ppTexture);
end;

function D3DXLoadSurfaceFromMemory(pDestSurface: IDirect3DSurface8; pDestPalette: Pointer; pDestRect: PRect;
  pSrcMemory: Pointer; SrcFormat: DWORD; SrcPitch: UINT; pSrcPalette: Pointer; pSrcRect: PRect;
  Filter: DWORD; ColorKey: TD3DColor): HResult;
var
  desc: TD3DSurfaceDesc;
  locked: TD3DLockedRect;
  dstX, dstY, dstW, dstH: Integer;
  srcX, srcY, srcW, srcH: Integer;
  y, copyBytes: Integer;
  pSrcRow, pDstRow: PByte;
  bpp: Integer;
begin
  if Assigned(pD3DXLoadSurfaceFromMemory) then
  begin
    Result := pD3DXLoadSurfaceFromMemory(pDestSurface, pDestPalette, pDestRect, pSrcMemory,
      SrcFormat, SrcPitch, pSrcPalette, pSrcRect, Filter, ColorKey);
    Exit;
  end;
  if (pDestSurface = nil) or (pSrcMemory = nil) then
  begin
    Result := E_INVALIDARG;
    Exit;
  end;
  FillChar(desc, SizeOf(desc), 0);
  Result := pDestSurface.GetDesc(desc);
  if Failed(Result) then Exit;

  if pDestRect <> nil then
  begin
    dstX := pDestRect^.Left;
    dstY := pDestRect^.Top;
    dstW := pDestRect^.Right - pDestRect^.Left;
    dstH := pDestRect^.Bottom - pDestRect^.Top;
  end
  else
  begin
    dstX := 0;
    dstY := 0;
    dstW := Integer(desc.Width);
    dstH := Integer(desc.Height);
  end;

  if pSrcRect <> nil then
  begin
    srcX := pSrcRect^.Left;
    srcY := pSrcRect^.Top;
    srcW := pSrcRect^.Right - pSrcRect^.Left;
    srcH := pSrcRect^.Bottom - pSrcRect^.Top;
  end
  else
  begin
    srcX := 0;
    srcY := 0;
    srcW := dstW;
    srcH := dstH;
  end;

  if srcW < dstW then dstW := srcW;
  if srcH < dstH then dstH := srcH;
  if (dstW <= 0) or (dstH <= 0) then
  begin
    Result := D3D_OK;
    Exit;
  end;

  bpp := 4;
  if (SrcFormat = D3DFMT_R5G6B5) or (SrcFormat = D3DFMT_X1R5G5B5) or (SrcFormat = D3DFMT_A1R5G5B5) then
    bpp := 2;

  FillChar(locked, SizeOf(locked), 0);
  Result := pDestSurface.LockRect(locked, nil, 0);
  if Failed(Result) then Exit;
  try
    copyBytes := dstW * bpp;
    for y := 0 to dstH - 1 do
    begin
      pSrcRow := PByte(pSrcMemory) + (srcY + y) * Integer(SrcPitch) + srcX * bpp;
      pDstRow := PByte(locked.pBits) + (dstY + y) * locked.Pitch + dstX * bpp;
      Move(pSrcRow^, pDstRow^, copyBytes);
    end;
  finally
    pDestSurface.UnlockRect;
  end;
  Result := D3D_OK;
end;

function D3DXGetErrorString(hr: HResult): string;
var
  buf: array[0..255] of AnsiChar;
begin
  if Assigned(pD3DXGetErrorStringA) then
  begin
    FillChar(buf, SizeOf(buf), 0);
    pD3DXGetErrorStringA(hr, @buf[0], 255);
    Result := string(PAnsiChar(@buf[0]));
  end
  else
    Result := '0x' + IntToHex(DWORD(hr), 8);
end;

finalization
  UnloadD3DX8DLL;
  if D3D8Lib <> 0 then
  begin
    FreeLibrary(D3D8Lib);
    D3D8Lib := 0;
  end;

end.
