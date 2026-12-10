unit DirectPlay;

{$mode delphi}
{$packrecords 4}

interface

uses
  Windows;

const
  { DirectPlay CLSIDs / IIDs / Service Provider GUIDs (verified against gm81.exe) }
  CLSID_DirectPlay:       TGUID = '{D1EB6D20-8923-11D0-9D97-00A0C90A43CB}';
  IID_IDirectPlay3A:      TGUID = '{133EFE41-32DC-11D0-9CFB-00A0C90A43CB}';
  CLSID_DirectPlayLobby:  TGUID = '{2FE8F810-B2A5-11D0-A787-0000F803ABFC}';
  IID_IDirectPlayLobby2A: TGUID = '{1BB4AF80-A303-11D0-9C4F-00A0C905425E}';

  DPSPGUID_IPX:    TGUID = '{685BC400-9D2C-11CF-A9CD-00AA006886E3}';
  DPSPGUID_TCPIP:  TGUID = '{36E95EE0-8577-11CF-960C-0080C7534E82}';
  DPSPGUID_SERIAL: TGUID = '{0F1D6860-88D9-11CF-9C4E-00A0C905425E}';
  DPSPGUID_MODEM:  TGUID = '{44EAA760-CB68-11CF-9C4E-00A0C905425E}';

  DPAID_ServiceProvider: TGUID = '{07D916C0-E0AF-11CF-9C4E-00A0C905425E}';
  DPAID_INet:            TGUID = '{78EC89A0-E0AF-11CF-9C4E-00A0C905425E}';
  DPAID_INetPort:        TGUID = '{E4524541-8EA5-11D1-8A96-006097B01411}';
  DPAID_Phone:           TGUID = '{C4A54DA0-E0AF-11CF-9C4E-00A0C905425E}';
  DPAID_Modem:           TGUID = '{F6DCC200-A2FE-11D0-9C4F-00A0C905425E}';
  DPAID_ComPort:         TGUID = '{F2F0CE00-E0AF-11CF-9C4E-00A0C905425E}';

  { DirectPlay constants }
  DP_OK             = S_OK;
  DPERR_NOMESSAGES  = HResult($88770096);
  DPERR_BUFFERTOOSMALL = HResult($8877001E);
  DPERR_USERCANCEL  = HResult($8877012C);

  DPID_SYSMSG       = 0;
  DPID_ALLPLAYERS   = 0;

  DPOPEN_JOIN       = $00000001;
  DPOPEN_CREATE     = $00000002;

  DPSESSION_NEWPLAYERSDISABLED = $00000001;
  DPSESSION_MIGRATEHOST        = $00000004;
  DPSESSION_KEEPALIVE          = $00000008;
  DPSESSION_JOINDISABLED       = $00000010;

  DPENUMSESSIONS_AVAILABLE     = $00000001;
  DPENUMSESSIONS_ALL           = $00000002;
  DPENUMSESSIONS_ASYNC         = $00000010;
  DPENUMSESSIONS_STOPASYNC     = $00000020;
  DPESC_TIMEDOUT               = $00000001;

  DPENUMPLAYERS_ALL            = $00000000;
  DPENUMPLAYERS_LOCAL          = $00000008;
  DPENUMPLAYERS_REMOTE         = $00000010;
  DPPLAYERTYPE_GROUP           = $00000000;
  DPPLAYERTYPE_PLAYER          = $00000001;

  DPSEND_GUARANTEED            = $00000001;
  DPRECEIVE_ALL                = $00000001;
  DPRECEIVE_TOPLAYER           = $00000002;

  DPSYS_CREATEPLAYERORGROUP    = $0003;
  DPSYS_DESTROYPLAYERORGROUP   = $0005;
  DPSYS_HOST                   = $0101;
  DPSYS_SESSIONLOST            = $0031;

  DPCPA_NOFLOW       = 0;
  DPCPA_XONXOFFFLOW  = 1;
  DPCPA_RTSFLOW      = 2;
  DPCPA_DTRFLOW      = 3;
  DPCPA_RTSDTRFLOW   = 4;

type
  TDPID = DWORD;
  PDPID = ^TDPID;

  TDPName = packed record
    dwSize: DWORD;
    dwFlags: DWORD;
    lpszShortNameA: PAnsiChar;
    lpszLongNameA: PAnsiChar;
  end;
  PDPName = ^TDPName;

  TDPSessionDesc2 = packed record
    dwSize: DWORD;
    dwFlags: DWORD;
    guidInstance: TGUID;
    guidApplication: TGUID;
    dwMaxPlayers: DWORD;
    dwCurrentPlayers: DWORD;
    lpszSessionNameA: PAnsiChar;
    lpszPasswordA: PAnsiChar;
    dwReserved1: DWORD;
    dwReserved2: DWORD;
    dwUser1: DWORD;
    dwUser2: DWORD;
    dwUser3: DWORD;
    dwUser4: DWORD;
  end;
  PDPSessionDesc2 = ^TDPSessionDesc2;

  TDPComPortAddress = packed record
    dwComPort: DWORD;
    dwBaudRate: DWORD;
    dwStopBits: DWORD;
    dwParity: DWORD;
    dwFlowControl: DWORD;
  end;

  TDPCompoundAddressElement = packed record
    guidDataType: TGUID;
    dwDataSize: DWORD;
    lpData: Pointer;
  end;
  PDPCompoundAddressElement = ^TDPCompoundAddressElement;

  TDPEnumSessionsCallback2 = function(lpThisSD: PDPSessionDesc2; var lpdwTimeOut: DWORD;
    dwFlags: DWORD; lpContext: Pointer): BOOL; stdcall;

  TDPEnumPlayersCallback2 = function(dpId: TDPID; dwPlayerType: DWORD; lpName: PDPName;
    dwFlags: DWORD; lpContext: Pointer): BOOL; stdcall;

  IDirectPlay3A = interface(IUnknown)
    ['{133EFE41-32DC-11D0-9CFB-00A0C90A43CB}']
    function AddPlayerToGroup(idGroup, idPlayer: TDPID): HResult; stdcall;
    function Close: HResult; stdcall;
    function CreateGroup(out lpidGroup: TDPID; lpGroupName: PDPName; lpData: Pointer; dwDataSize, dwFlags: DWORD): HResult; stdcall;
    function CreatePlayer(out lpidPlayer: TDPID; lpPlayerName: PDPName; hEvent: THandle; lpData: Pointer; dwDataSize, dwFlags: DWORD): HResult; stdcall;
    function DeletePlayerFromGroup(idGroup, idPlayer: TDPID): HResult; stdcall;
    function DestroyGroup(idGroup: TDPID): HResult; stdcall;
    function DestroyPlayer(idPlayer: TDPID): HResult; stdcall;
    function EnumGroupPlayers(idGroup: TDPID; lpguidInstance: PGUID; lpEnumPlayersCallback2: TDPEnumPlayersCallback2; lpContext: Pointer; dwFlags: DWORD): HResult; stdcall;
    function EnumGroups(lpguidInstance: PGUID; lpEnumPlayersCallback2: TDPEnumPlayersCallback2; lpContext: Pointer; dwFlags: DWORD): HResult; stdcall;
    function EnumPlayers(lpguidInstance: PGUID; lpEnumPlayersCallback2: TDPEnumPlayersCallback2; lpContext: Pointer; dwFlags: DWORD): HResult; stdcall;
    function EnumSessions(lpSADesc: PDPSessionDesc2; dwTimeout: DWORD; lpEnumSessionsCallback2: TDPEnumSessionsCallback2; lpContext: Pointer; dwFlags: DWORD): HResult; stdcall;
    function GetCaps(lpDPCaps: Pointer; dwFlags: DWORD): HResult; stdcall;
    function GetGroupData(idGroup: TDPID; lpData: Pointer; var lpdwDataSize: DWORD; dwFlags: DWORD): HResult; stdcall;
    function GetGroupName(idGroup: TDPID; lpData: Pointer; var lpdwDataSize: DWORD): HResult; stdcall;
    function GetMessageCount(idPlayer: TDPID; out lpdwCount: DWORD): HResult; stdcall;
    function GetPlayerAddress(idPlayer: TDPID; lpAddress: Pointer; var lpdwAddressSize: DWORD): HResult; stdcall;
    function GetPlayerCaps(idPlayer: TDPID; lpPlayerCaps: Pointer; dwFlags: DWORD): HResult; stdcall;
    function GetPlayerData(idPlayer: TDPID; lpData: Pointer; var lpdwDataSize: DWORD; dwFlags: DWORD): HResult; stdcall;
    function GetPlayerName(idPlayer: TDPID; lpData: Pointer; var lpdwDataSize: DWORD): HResult; stdcall;
    function GetSessionDesc(lpData: Pointer; var lpdwDataSize: DWORD): HResult; stdcall;
    function Initialize(lpGUID: PGUID): HResult; stdcall;
    function Open(lpSDesc: PDPSessionDesc2; dwFlags: DWORD): HResult; stdcall;
    function Receive(var lpidFrom, lpidTo: TDPID; dwFlags: DWORD; lpData: Pointer; var lpdwDataSize: DWORD): HResult; stdcall;
    function Send(idFrom, idTo: TDPID; dwFlags: DWORD; lpData: Pointer; dwDataSize: DWORD): HResult; stdcall;
    function SetGroupData(idGroup: TDPID; lpData: Pointer; dwDataSize, dwFlags: DWORD): HResult; stdcall;
    function SetGroupName(idGroup: TDPID; lpGroupName: PDPName; dwFlags: DWORD): HResult; stdcall;
    function SetPlayerData(idPlayer: TDPID; lpData: Pointer; dwDataSize, dwFlags: DWORD): HResult; stdcall;
    function SetPlayerName(idPlayer: TDPID; lpPlayerName: PDPName; dwFlags: DWORD): HResult; stdcall;
    function SetSessionDesc(lpSessDesc: PDPSessionDesc2; dwFlags: DWORD): HResult; stdcall;
    function AddGroupToGroup(idParentGroup, idGroup: TDPID): HResult; stdcall;
    function CreateGroupInGroup(idParentGroup: TDPID; out lpidGroup: TDPID; lpGroupName: PDPName; lpData: Pointer; dwDataSize, dwFlags: DWORD): HResult; stdcall;
    function DeleteGroupFromGroup(idParentGroup, idGroup: TDPID): HResult; stdcall;
    function EnumConnections(lpguidApplication: PGUID; lpEnumCallback: Pointer; lpContext: Pointer; dwFlags: DWORD): HResult; stdcall;
    function EnumGroupsInGroup(idGroup: TDPID; lpguidInstance: PGUID; lpEnumCallback: TDPEnumPlayersCallback2; lpContext: Pointer; dwFlags: DWORD): HResult; stdcall;
    function GetGroupConnectionSettings(dwFlags: DWORD; idGroup: TDPID; lpData: Pointer; var lpdwDataSize: DWORD): HResult; stdcall;
    function InitializeConnection(lpConnection: Pointer; dwFlags: DWORD): HResult; stdcall;
    function SecureOpen(lpsd: PDPSessionDesc2; dwFlags: DWORD; lpSecurity: Pointer; lpCredentials: Pointer): HResult; stdcall;
    function SendChatMessage(idFrom, idTo: TDPID; dwFlags: DWORD; lpChatMessage: Pointer): HResult; stdcall;
    function SetGroupConnectionSettings(dwFlags: DWORD; idGroup: TDPID; lpConnection: Pointer): HResult; stdcall;
    function StartSession(dwFlags: DWORD; idGroup: TDPID): HResult; stdcall;
    function GetGroupFlags(idGroup: TDPID; out lpdwFlags: DWORD): HResult; stdcall;
    function GetGroupParent(idGroup: TDPID; out lpidParent: TDPID): HResult; stdcall;
    function GetPlayerAccount(idPlayer: TDPID; dwFlags: DWORD; lpData: Pointer; var lpdwDataSize: DWORD): HResult; stdcall;
    function GetPlayerFlags(idPlayer: TDPID; out lpdwFlags: DWORD): HResult; stdcall;
  end;

  IDirectPlayLobby2A = interface(IUnknown)
    ['{1BB4AF80-A303-11D0-9C4F-00A0C905425E}']
    function Connect(dwFlags: DWORD; out lplpDP: IUnknown; pUnk: IUnknown): HResult; stdcall;
    function CreateAddress(const guidSP, guidDataType: TGUID; lpData: Pointer; dwDataSize: DWORD; lpAddress: Pointer; var lpdwAddressSize: DWORD): HResult; stdcall;
    function EnumAddress(lpEnumAddressCallback: Pointer; lpAddress: Pointer; dwAddressSize: DWORD; lpContext: Pointer): HResult; stdcall;
    function EnumAddressTypes(lpEnumAddressTypeCallback: Pointer; const guidSP: TGUID; lpContext: Pointer; dwFlags: DWORD): HResult; stdcall;
    function EnumLocalApplications(lpEnumLocalAppCallback: Pointer; lpContext: Pointer; dwFlags: DWORD): HResult; stdcall;
    function GetConnectionSettings(dwAppID: DWORD; lpData: Pointer; var lpdwDataSize: DWORD): HResult; stdcall;
    function ReceiveLobbyMessage(dwFlags, dwAppID: DWORD; var lpdwMessageFlags: DWORD; lpData: Pointer; var lpdwDataSize: DWORD): HResult; stdcall;
    function RunApplication(dwFlags: DWORD; out lpdwAppID: DWORD; lpConn: Pointer; hReceiveEvent: THandle): HResult; stdcall;
    function SendLobbyMessage(dwFlags, dwAppID: DWORD; lpData: Pointer; dwDataSize: DWORD): HResult; stdcall;
    function SetConnectionSettings(dwFlags, dwAppID: DWORD; lpConn: Pointer): HResult; stdcall;
    function SetLobbyMessageEvent(dwFlags, dwAppID: DWORD; hReceiveEvent: THandle): HResult; stdcall;
    function CreateCompoundAddress(lpElements: PDPCompoundAddressElement; dwElementCount: DWORD; lpAddress: Pointer; var lpdwAddressSize: DWORD): HResult; stdcall;
  end;

function DirectPlayLobbyCreateA(lpguidSP: PGUID; out lplpDPL: IUnknown; lpUnk: IUnknown; lpData: Pointer; dwDataSize: DWORD): HResult;
function DirectPlayAvailable: Boolean;

implementation

type
  TDirectPlayLobbyCreateAFunc = function(lpguidSP: PGUID; out lplpDPL: IUnknown; lpUnk: IUnknown; lpData: Pointer; dwDataSize: DWORD): HResult; stdcall;

var
  DPlayXLib: HMODULE = 0;
  pDirectPlayLobbyCreateA: TDirectPlayLobbyCreateAFunc = nil;
  DPlayXChecked: Boolean = False;

procedure EnsureDPlayXLoaded;
begin
  if DPlayXChecked then Exit;
  DPlayXChecked := True;
  DPlayXLib := LoadLibraryW('DPlayX.dll');
  if DPlayXLib <> 0 then
    pDirectPlayLobbyCreateA := TDirectPlayLobbyCreateAFunc(GetProcAddress(DPlayXLib, 'DirectPlayLobbyCreateA'));
end;

function DirectPlayAvailable: Boolean;
begin
  EnsureDPlayXLoaded;
  Result := Assigned(pDirectPlayLobbyCreateA);
end;

function DirectPlayLobbyCreateA(lpguidSP: PGUID; out lplpDPL: IUnknown; lpUnk: IUnknown; lpData: Pointer; dwDataSize: DWORD): HResult;
begin
  lplpDPL := nil;
  EnsureDPlayXLoaded;
  if Assigned(pDirectPlayLobbyCreateA) then
    Result := pDirectPlayLobbyCreateA(lpguidSP, lplpDPL, lpUnk, lpData, dwDataSize)
  else
    Result := E_FAIL;
end;

finalization
  if DPlayXLib <> 0 then
  begin
    FreeLibrary(DPlayXLib);
    DPlayXLib := 0;
  end;

end.
