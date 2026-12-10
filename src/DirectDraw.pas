unit DirectDraw;

{$mode delphi}

interface

uses
  Windows;

const
  IID_IDirectDraw7: TGUID = '{15E65EC0-3B9C-11D2-B92F-00609797EA5B}';

  DDWAITVB_BLOCKBEGIN = $00000001;
  DDWAITVB_BLOCKBEGINEVENT = $00000002;
  DDWAITVB_BLOCKEND = $00000004;

type
  IDirectDraw = interface(IUnknown)
    ['{6C14DB80-A733-11CE-A521-0020AF0BE560}']
    function Compact: HResult; stdcall;
    function CreateClipper(dwFlags: DWORD; out lplpDDClipper: IUnknown; pUnkOuter: IUnknown): HResult; stdcall;
    function CreatePalette(dwFlags: DWORD; lpColorTable: Pointer; out lplpDDPalette: IUnknown; pUnkOuter: IUnknown): HResult; stdcall;
    function CreateSurface(lpDDSurfaceDesc: Pointer; out lplpDDSurface: IUnknown; pUnkOuter: IUnknown): HResult; stdcall;
    function DuplicateSurface(lpDDSurface: IUnknown; out lplpDupDDSurface: IUnknown): HResult; stdcall;
    function EnumDisplayModes(dwFlags: DWORD; lpDDSurfaceDesc: Pointer; lpContext: Pointer; lpEnumModesCallback: Pointer): HResult; stdcall;
    function EnumSurfaces(dwFlags: DWORD; lpDDSD: Pointer; lpContext: Pointer; lpEnumSurfacesCallback: Pointer): HResult; stdcall;
    function FlipToGDISurface: HResult; stdcall;
    function GetCaps(lpDDDriverCaps: Pointer; lpDDHELCaps: Pointer): HResult; stdcall;
    function GetDisplayMode(lpDDSurfaceDesc: Pointer): HResult; stdcall;
    function GetFourCCCodes(lpNumCodes: PDWORD; lpCodes: PDWORD): HResult; stdcall;
    function GetGDISurface(out lplpGDIDDSSurface: IUnknown): HResult; stdcall;
    function GetMonitorFrequency(out lpdwFrequency: DWORD): HResult; stdcall;
    function GetScanLine(out lpdwScanLine: DWORD): HResult; stdcall;
    function GetVerticalBlankStatus(out lpbIsInVB: BOOL): HResult; stdcall;
    function Initialize(lpGUID: PGUID): HResult; stdcall;
    function RestoreDisplayMode: HResult; stdcall;
    function SetCooperativeLevel(hWnd: HWND; dwFlags: DWORD): HResult; stdcall;
    function SetDisplayMode(dwWidth, dwHeight, dwBPP: DWORD): HResult; stdcall;
    function WaitForVerticalBlank(dwFlags: DWORD; hEvent: THandle): HResult; stdcall;
  end;

  IDirectDraw7 = interface(IUnknown)
    ['{15E65EC0-3B9C-11D2-B92F-00609797EA5B}']
    function Compact: HResult; stdcall;
    function CreateClipper(dwFlags: DWORD; out lplpDDClipper: IUnknown; pUnkOuter: IUnknown): HResult; stdcall;
    function CreatePalette(dwFlags: DWORD; lpColorTable: Pointer; out lplpDDPalette: IUnknown; pUnkOuter: IUnknown): HResult; stdcall;
    function CreateSurface(lpDDSurfaceDesc2: Pointer; out lplpDDSurface: IUnknown; pUnkOuter: IUnknown): HResult; stdcall;
    function DuplicateSurface(lpDDSurface: IUnknown; out lplpDupDDSurface: IUnknown): HResult; stdcall;
    function EnumDisplayModes(dwFlags: DWORD; lpDDSurfaceDesc2: Pointer; lpContext: Pointer; lpEnumModesCallback: Pointer): HResult; stdcall;
    function EnumSurfaces(dwFlags: DWORD; lpDDSD2: Pointer; lpContext: Pointer; lpEnumSurfacesCallback: Pointer): HResult; stdcall;
    function FlipToGDISurface: HResult; stdcall;
    function GetCaps(lpDDDriverCaps: Pointer; lpDDHELCaps: Pointer): HResult; stdcall;
    function GetDisplayMode(lpDDSurfaceDesc2: Pointer): HResult; stdcall;
    function GetFourCCCodes(lpNumCodes: PDWORD; lpCodes: PDWORD): HResult; stdcall;
    function GetGDISurface(out lplpGDIDDSSurface: IUnknown): HResult; stdcall;
    function GetMonitorFrequency(out lpdwFrequency: DWORD): HResult; stdcall;
    function GetScanLine(out lpdwScanLine: DWORD): HResult; stdcall;
    function GetVerticalBlankStatus(out lpbIsInVB: BOOL): HResult; stdcall;
    function Initialize(lpGUID: PGUID): HResult; stdcall;
    function RestoreDisplayMode: HResult; stdcall;
    function SetCooperativeLevel(hWnd: HWND; dwFlags: DWORD): HResult; stdcall;
    function SetDisplayMode(dwWidth, dwHeight, dwBPP, dwRefreshRate, dwFlags: DWORD): HResult; stdcall;
    function WaitForVerticalBlank(dwFlags: DWORD; hEvent: THandle): HResult; stdcall;
  end;

function DirectDrawCreate(lpGUID: PGUID; out lplpDD: IDirectDraw; pUnkOuter: IUnknown): HResult;

implementation

type
  TDirectDrawCreateFunc = function(lpGUID: PGUID; out lplpDD: IDirectDraw; pUnkOuter: IUnknown): HResult; stdcall;

var
  DDrawLib: HMODULE = 0;
  DDrawCreateProc: TDirectDrawCreateFunc = nil;

function DirectDrawCreate(lpGUID: PGUID; out lplpDD: IDirectDraw; pUnkOuter: IUnknown): HResult;
begin
  lplpDD := nil;
  if DDrawLib = 0 then
  begin
    DDrawLib := LoadLibraryW('ddraw.dll');
    if DDrawLib <> 0 then
      DDrawCreateProc := TDirectDrawCreateFunc(GetProcAddress(DDrawLib, 'DirectDrawCreate'));
  end;
  if Assigned(DDrawCreateProc) then
    Result := DDrawCreateProc(lpGUID, lplpDD, pUnkOuter)
  else
    Result := E_FAIL;
end;

finalization
  if DDrawLib <> 0 then
  begin
    FreeLibrary(DDrawLib);
    DDrawLib := 0;
  end;

end.
