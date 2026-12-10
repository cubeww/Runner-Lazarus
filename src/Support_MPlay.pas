unit Support_MPlay;

{$mode delphi}

interface

uses
  SysUtils, Code_Main;

const
  MPLAY_MAX_DATA_INDEX = 1000000;

function MPlay_InitIPX: Boolean;
function MPlay_InitTCPIP(const addr: string): Boolean;
function MPlay_InitModem(const initstr, phonenr: string): Boolean;
function MPlay_InitSerial(portno, baudrate, stopbits, parity, flow: Integer): Boolean;
function MPlay_ConnectStatus: Integer;
procedure MPlay_End;

procedure MPlay_SessionMode(move: Boolean);
function MPlay_SessionCreate(const sesname: string; numb: Integer; const playername: string): Boolean;
function MPlay_SessionFind: Integer;
function MPlay_SessionName(numb: Integer): string;
function MPlay_SessionJoin(numb: Integer; const playername: string): Boolean;
function MPlay_SessionStatus: Integer;
procedure MPlay_SessionEnd;

function MPlay_PlayerFind: Integer;
function MPlay_PlayerName(numb: Integer): string;
function MPlay_PlayerID(numb: Integer): Integer;
function MPlay_FindPlayerByName(const name: string; out pid: Integer): Boolean;

function MPlay_DataWrite(ind: Integer; const val: RValue): Boolean;
procedure MPlay_DataRead(ind: Integer; var res: RValue);
procedure MPlay_DataMode(guar: Boolean);

function MPlay_MessageSend(player, msgid: Integer; const val: RValue; guaranteed: Boolean): Boolean;
function MPlay_MessageReceive(player: Integer): Boolean;
function MPlay_MessageID: Integer;
procedure MPlay_MessageValue(var res: RValue);
function MPlay_MessagePlayer: Integer;
function MPlay_MessageName: string;
function MPlay_MessageCount(player: Integer): Integer;
procedure MPlay_MessageClear(player: Integer);

function MPlay_IPAddress: string;

implementation

uses
  Windows, Classes, ActiveX, WinSock,
  DirectPlay, Run_Global;

const
  MPLAY_QUEUE_MAX = 4000;
  MPLAY_BUF_SIZE  = 33000;

type
  TMPlayPacket = record
    player: Integer;
    isMsg: Boolean;
    id: Integer;
    val: RValue;
  end;

  TMPlaySession = record
    guid: TGUID;
    name: string;
  end;

  TMPlayPlayer = record
    id: TDPID;
    name: string;
  end;

var
  DP: IDirectPlay3A = nil;
  ConnectStatus: Integer = 0;
  SessionStatus: Integer = 0;
  SessionMove: Boolean = False;
  DataGuaranteed: Boolean = True;
  LocalPlayerID: TDPID = 0;
  LocalPlayerName: string = '';

  Sessions: array of TMPlaySession = nil;
  SessionCount: Integer = 0;

  Players: array of TMPlayPlayer = nil;
  PlayerCount: Integer = 0;

  SharedData: array of RValue = nil;

  MsgQueue: array[0..MPLAY_QUEUE_MAX] of TMPlayPacket;
  MsgRead: array[0..MPLAY_QUEUE_MAX] of Boolean;
  MsgEnd: Integer = 0;
  MsgStart: Integer = 0;

  LastMsg: TMPlayPacket;

procedure ResetLastMessage;
begin
  LastMsg.player := 0;
  LastMsg.isMsg := False;
  LastMsg.id := 0;
  LastMsg.val.kind := VALUE_REAL;
  LastMsg.val.val := 0.0;
  LastMsg.val.str := '';
end;

{ Message queue management (matches gm81.exe 0x628E28..0x6290A8) }

procedure QueueCompact;
var
  i, dst: Integer;
begin
  dst := 0;
  for i := MsgStart to MsgEnd - 1 do
  begin
    if not MsgRead[i] then
    begin
      if dst <> i then
        MsgQueue[dst] := MsgQueue[i];
      MsgRead[dst] := False;
      Inc(dst);
    end;
  end;
  MsgEnd := dst;
  MsgStart := 0;
end;

procedure QueuePush(const pkt: TMPlayPacket);
begin
  if MsgEnd >= MPLAY_QUEUE_MAX then
    QueueCompact;
  if MsgEnd < MPLAY_QUEUE_MAX then
  begin
    MsgQueue[MsgEnd] := pkt;
    MsgRead[MsgEnd] := False;
    Inc(MsgEnd);
  end;
end;

function QueuePop(player: Integer; out pkt: TMPlayPacket): Boolean;
var
  i, found: Integer;
begin
  Result := False;
  found := -1;
  for i := MsgStart to MsgEnd - 1 do
  begin
    if not MsgRead[i] then
    begin
      if (player = 0) or ((player >= 0) and (MsgQueue[i].player = player)) then
      begin
        found := i;
        Break;
      end;
    end;
  end;
  if found >= 0 then
  begin
    pkt := MsgQueue[found];
    MsgRead[found] := True;
    while (MsgStart < MsgEnd) and MsgRead[MsgStart] do
      Inc(MsgStart);
    Result := True;
  end;
end;

function QueueCount(player: Integer): Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := MsgStart to MsgEnd - 1 do
  begin
    if not MsgRead[i] then
    begin
      if (player = 0) or ((player >= 0) and (MsgQueue[i].player = player)) then
        Inc(Result);
    end;
  end;
end;

procedure QueueClear(player: Integer);
var
  i: Integer;
begin
  for i := MsgStart to MsgEnd - 1 do
  begin
    if (player = 0) or ((player >= 0) and (MsgQueue[i].player = player)) then
      MsgRead[i] := True;
  end;
  QueueCompact;
end;

{ Shared data array management (matches gm81.exe 0x629634..0x6298D0) }

procedure EnsureSharedData(sz: Integer);
var
  oldLen, i: Integer;
begin
  oldLen := Length(SharedData);
  if oldLen < sz then
  begin
    SetLength(SharedData, sz);
    for i := oldLen to sz - 1 do
    begin
      SharedData[i].kind := VALUE_REAL;
      SharedData[i].val := 0.0;
      SharedData[i].str := '';
    end;
  end;
end;

procedure SetSharedDataLocal(ind: Integer; const val: RValue);
begin
  if (ind >= 0) and (ind <= MPLAY_MAX_DATA_INDEX) then
  begin
    EnsureSharedData(ind + 1);
    SharedData[ind] := val;
  end;
end;

{ Binary packet wire serialization (matches gm81.exe 0x6290B0 / 0x6291E4) }

procedure PackPacket(const pkt: TMPlayPacket; buf: PByte; out outSize: DWORD);
var
  ms: TMemoryStream;
  bIsMsg, bIsStr: Byte;
  idVal, slen: Integer;
  dVal: Double;
begin
  outSize := 0;
  ms := TMemoryStream.Create;
  try
    if pkt.isMsg then bIsMsg := 1 else bIsMsg := 0;
    ms.WriteBuffer(bIsMsg, 1);
    idVal := pkt.id;
    ms.WriteBuffer(idVal, 4);
    if pkt.val.kind = VALUE_STRING then bIsStr := 1 else bIsStr := 0;
    ms.WriteBuffer(bIsStr, 1);
    if bIsStr <> 0 then
    begin
      slen := Length(pkt.val.str);
      if slen > 32000 then
        slen := 32000;
      ms.WriteBuffer(slen, 4);
      if slen > 0 then
        ms.WriteBuffer(pkt.val.str[1], slen);
    end
    else
    begin
      dVal := pkt.val.val;
      ms.WriteBuffer(dVal, 8);
    end;
    outSize := DWORD(ms.Size);
    if outSize > MPLAY_BUF_SIZE then
      outSize := MPLAY_BUF_SIZE;
    ms.Position := 0;
    if outSize > 0 then
      ms.ReadBuffer(buf^, outSize);
  finally
    ms.Free;
  end;
end;

procedure UnpackPacket(buf: PByte; bufSize: DWORD; out pkt: TMPlayPacket);
var
  ms: TMemoryStream;
  bIsMsg, bIsStr: Byte;
  idVal, slen: Integer;
  dVal: Double;
  s: string;
begin
  pkt.player := 0;
  pkt.isMsg := False;
  pkt.id := 0;
  pkt.val.kind := VALUE_REAL;
  pkt.val.val := 0.0;
  pkt.val.str := '';
  if bufSize < 6 then
    Exit;

  ms := TMemoryStream.Create;
  try
    ms.WriteBuffer(buf^, bufSize);
    ms.Position := 0;
    ms.ReadBuffer(bIsMsg, 1);
    pkt.isMsg := bIsMsg <> 0;
    ms.ReadBuffer(idVal, 4);
    pkt.id := idVal;
    ms.ReadBuffer(bIsStr, 1);
    if bIsStr <> 0 then
    begin
      pkt.val.kind := VALUE_STRING;
      slen := 0;
      if ms.Position + 4 <= ms.Size then
        ms.ReadBuffer(slen, 4);
      if slen < 0 then slen := 0;
      if slen > ms.Size - ms.Position then
        slen := ms.Size - ms.Position;
      SetLength(s, slen);
      if slen > 0 then
        ms.ReadBuffer(s[1], slen);
      pkt.val.str := s;
    end
    else
    begin
      pkt.val.kind := VALUE_REAL;
      dVal := 0.0;
      if ms.Position + 8 <= ms.Size then
        ms.ReadBuffer(dVal, 8);
      pkt.val.val := dVal;
    end;
  finally
    ms.Free;
  end;
end;

function PollDirectPlay: Boolean;
var
  buf: array[0..MPLAY_BUF_SIZE] of Byte;
  idFrom, idTo: TDPID;
  dwSize: DWORD;
  pkt: TMPlayPacket;
begin
  Result := False;
  if DP = nil then
    Exit;
  idTo := LocalPlayerID;
  dwSize := 32000;
  while DP.Receive(idFrom, idTo, DPRECEIVE_ALL, @buf[0], dwSize) = DP_OK do
  begin
    if idFrom <> DPID_SYSMSG then
    begin
      UnpackPacket(@buf[0], dwSize, pkt);
      pkt.player := Integer(idFrom);
      if pkt.isMsg then
        QueuePush(pkt)
      else
        SetSharedDataLocal(pkt.id, pkt.val);
    end;
    idTo := LocalPlayerID;
    dwSize := 32000;
  end;
  Result := True;
end;

function SendDirectPlay(const pkt: TMPlayPacket; guaranteed: Boolean): Boolean;
var
  buf: array[0..MPLAY_BUF_SIZE] of Byte;
  dwSize, flags: DWORD;
begin
  Result := False;
  if DP = nil then
    Exit;
  PackPacket(pkt, @buf[0], dwSize);
  if guaranteed then
    flags := DPSEND_GUARANTEED
  else
    flags := 0;
  Result := DP.Send(LocalPlayerID, TDPID(pkt.player), flags, @buf[0], dwSize) = DP_OK;
end;

{ DirectPlay COM & Lobby Address Helpers (matches gm81.exe 0x629914..0x629F5C) }

function EnsureDirectPlayObject: Boolean;
begin
  if DP <> nil then
  begin
    Result := True;
    Exit;
  end;
  CoInitialize(nil);
  Result := Succeeded(CoCreateInstance(CLSID_DirectPlay, nil, CLSCTX_ALL, IID_IDirectPlay3A, DP)) and (DP <> nil);
end;

function BuildCompoundAddress(elements: PDPCompoundAddressElement; count: DWORD): Pointer;
var
  lobby: IDirectPlayLobby2A;
  dwSize: DWORD;
begin
  Result := nil;
  lobby := nil;
  if Failed(CoCreateInstance(CLSID_DirectPlayLobby, nil, CLSCTX_INPROC_SERVER, IID_IDirectPlayLobby2A, lobby)) or (lobby = nil) then
    Exit;
  dwSize := 0;
  if lobby.CreateCompoundAddress(elements, count, nil, dwSize) = DPERR_BUFFERTOOSMALL then
  begin
    GetMem(Result, dwSize);
    if Failed(lobby.CreateCompoundAddress(elements, count, Result, dwSize)) then
    begin
      FreeMem(Result);
      Result := nil;
    end;
  end;
end;

function InitConnectionFromAddress(addrBuf: Pointer): Boolean;
begin
  Result := False;
  if (DP = nil) or (addrBuf = nil) then
    Exit;
  try
    Result := DP.InitializeConnection(addrBuf, 0) = DP_OK;
  finally
    FreeMem(addrBuf);
  end;
end;

function MPlay_InitIPX: Boolean;
var
  elem: TDPCompoundAddressElement;
  spGuid: TGUID;
  addrBuf: Pointer;
begin
  Result := False;
  if ConnectStatus > 0 then
    Exit;
  if not EnsureDirectPlayObject then
    Exit;
  spGuid := DPSPGUID_IPX;
  elem.guidDataType := DPAID_ServiceProvider;
  elem.dwDataSize := SizeOf(TGUID);
  elem.lpData := @spGuid;
  addrBuf := BuildCompoundAddress(@elem, 1);
  if InitConnectionFromAddress(addrBuf) then
  begin
    ConnectStatus := 1;
    Result := True;
  end;
end;

function MPlay_InitTCPIP(const addr: string): Boolean;
var
  elems: array[0..2] of TDPCompoundAddressElement;
  spGuid: TGUID;
  hostStr: AnsiString;
  portVal: Word;
  p, cnt: Integer;
  addrBuf: Pointer;
begin
  Result := False;
  if ConnectStatus > 0 then
    Exit;
  if not EnsureDirectPlayObject then
    Exit;

  spGuid := DPSPGUID_TCPIP;
  elems[0].guidDataType := DPAID_ServiceProvider;
  elems[0].dwDataSize := SizeOf(TGUID);
  elems[0].lpData := @spGuid;

  p := Pos(':', addr);
  if p > 0 then
  begin
    portVal := Word(StrToIntDef(Copy(addr, p + 1, 99), 0));
    hostStr := AnsiString(Copy(addr, 1, p - 1));
    elems[2].guidDataType := DPAID_INetPort;
    elems[2].dwDataSize := SizeOf(Word);
    elems[2].lpData := @portVal;
    cnt := 3;
  end
  else
  begin
    hostStr := AnsiString(addr);
    cnt := 2;
  end;

  elems[1].guidDataType := DPAID_INet;
  elems[1].dwDataSize := DWORD(Length(hostStr) + 1);
  elems[1].lpData := PAnsiChar(hostStr);

  addrBuf := BuildCompoundAddress(@elems[0], DWORD(cnt));
  if InitConnectionFromAddress(addrBuf) then
  begin
    ConnectStatus := 2;
    Result := True;
  end;
end;

function MPlay_InitModem(const initstr, phonenr: string): Boolean;
var
  elems: array[0..2] of TDPCompoundAddressElement;
  spGuid: TGUID;
  initA, phoneA: AnsiString;
  cnt: Integer;
  addrBuf: Pointer;
begin
  Result := False;
  if ConnectStatus > 0 then
    Exit;
  if not EnsureDirectPlayObject then
    Exit;

  spGuid := DPSPGUID_MODEM;
  elems[0].guidDataType := DPAID_ServiceProvider;
  elems[0].dwDataSize := SizeOf(TGUID);
  elems[0].lpData := @spGuid;

  initA := AnsiString(initstr);
  phoneA := AnsiString(phonenr);
  if initA <> '' then
  begin
    elems[1].guidDataType := DPAID_Modem;
    elems[1].dwDataSize := DWORD(Length(initA) + 1);
    elems[1].lpData := PAnsiChar(initA);
    elems[2].guidDataType := DPAID_Phone;
    elems[2].dwDataSize := DWORD(Length(phoneA) + 1);
    elems[2].lpData := PAnsiChar(phoneA);
    cnt := 3;
  end
  else
  begin
    elems[1].guidDataType := DPAID_Phone;
    elems[1].dwDataSize := DWORD(Length(phoneA) + 1);
    elems[1].lpData := PAnsiChar(phoneA);
    cnt := 2;
  end;

  addrBuf := BuildCompoundAddress(@elems[0], DWORD(cnt));
  if InitConnectionFromAddress(addrBuf) then
  begin
    ConnectStatus := 3;
    Result := True;
  end;
end;

function MPlay_InitSerial(portno, baudrate, stopbits, parity, flow: Integer): Boolean;
var
  elems: array[0..1] of TDPCompoundAddressElement;
  spGuid: TGUID;
  comAddr: TDPComPortAddress;
  addrBuf: Pointer;
begin
  Result := False;
  if ConnectStatus > 0 then
    Exit;
  if not EnsureDirectPlayObject then
    Exit;

  spGuid := DPSPGUID_SERIAL;
  comAddr.dwComPort := DWORD(portno);
  comAddr.dwBaudRate := DWORD(baudrate);
  comAddr.dwStopBits := DWORD(stopbits);
  comAddr.dwParity := DWORD(parity);
  comAddr.dwFlowControl := DWORD(flow);

  elems[0].guidDataType := DPAID_ServiceProvider;
  elems[0].dwDataSize := SizeOf(TGUID);
  elems[0].lpData := @spGuid;
  elems[1].guidDataType := DPAID_ComPort;
  elems[1].dwDataSize := SizeOf(TDPComPortAddress);
  elems[1].lpData := @comAddr;

  addrBuf := BuildCompoundAddress(@elems[0], 2);
  if InitConnectionFromAddress(addrBuf) then
  begin
    ConnectStatus := 4;
    Result := True;
  end;
end;

function MPlay_ConnectStatus: Integer;
begin
  Result := ConnectStatus;
end;

procedure MPlay_End;
begin
  if ConnectStatus <> 0 then
  begin
    if SessionStatus > 0 then
      MPlay_SessionEnd;
    DP := nil;
    ConnectStatus := 0;
  end;
end;

{ DirectPlay Session & Player Callbacks }

function EnumSessionsCallback(lpThisSD: PDPSessionDesc2; var lpdwTimeOut: DWORD;
  dwFlags: DWORD; lpContext: Pointer): BOOL; stdcall;
begin
  if (dwFlags and DPESC_TIMEDOUT) <> 0 then
  begin
    Result := False;
    Exit;
  end;
  if Length(Sessions) <= SessionCount then
    SetLength(Sessions, SessionCount + 8);
  Sessions[SessionCount].guid := lpThisSD^.guidInstance;
  if lpThisSD^.lpszSessionNameA <> nil then
    Sessions[SessionCount].name := string(AnsiString(lpThisSD^.lpszSessionNameA))
  else
    Sessions[SessionCount].name := '';
  Inc(SessionCount);
  Result := True;
end;

function EnumPlayersCallback(dpId: TDPID; dwPlayerType: DWORD; lpName: PDPName;
  dwFlags: DWORD; lpContext: Pointer): BOOL; stdcall;
begin
  if dwPlayerType = DPPLAYERTYPE_PLAYER then
  begin
    if Length(Players) <= PlayerCount then
      SetLength(Players, PlayerCount + 8);
    Players[PlayerCount].id := dpId;
    if (lpName <> nil) and (lpName^.lpszShortNameA <> nil) then
      Players[PlayerCount].name := string(AnsiString(lpName^.lpszShortNameA))
    else
      Players[PlayerCount].name := '';
    Inc(PlayerCount);
  end;
  Result := True;
end;

function CreateLocalPlayer(const playername: string): Boolean;
var
  dpName: TDPName;
  nameA: AnsiString;
  pid: TDPID;
begin
  Result := False;
  if DP = nil then
    Exit;
  FillChar(dpName, SizeOf(dpName), 0);
  dpName.dwSize := SizeOf(dpName);
  nameA := AnsiString(playername);
  dpName.lpszShortNameA := PAnsiChar(nameA);
  pid := 0;
  if DP.CreatePlayer(pid, @dpName, 0, nil, 0, 0) = DP_OK then
  begin
    LocalPlayerID := pid;
    LocalPlayerName := playername;
    Result := True;
  end;
end;

procedure MPlay_SessionMode(move: Boolean);
begin
  SessionMove := move;
end;

function MPlay_SessionCreate(const sesname: string; numb: Integer; const playername: string): Boolean;
var
  sd: TDPSessionDesc2;
  sesA: AnsiString;
begin
  Result := False;
  if (ConnectStatus = 0) or (SessionStatus > 0) or (DP = nil) then
    Exit;
  FillChar(sd, SizeOf(sd), 0);
  sd.dwSize := SizeOf(sd);
  Move(Game_GUID, sd.guidApplication, SizeOf(TGUID));
  sesA := AnsiString(sesname);
  sd.lpszSessionNameA := PAnsiChar(sesA);
  if numb > 0 then
    sd.dwMaxPlayers := DWORD(numb);
  if SessionMove then
    sd.dwFlags := DPSESSION_MIGRATEHOST;
  if (DP.Open(@sd, DPOPEN_CREATE) = DP_OK) and CreateLocalPlayer(playername) then
  begin
    SessionStatus := 1;
    Result := True;
  end;
end;

function MPlay_SessionFind: Integer;
var
  sd: TDPSessionDesc2;
begin
  Result := 0;
  if (ConnectStatus = 0) or (DP = nil) then
    Exit;
  SessionCount := 0;
  FillChar(sd, SizeOf(sd), 0);
  sd.dwSize := SizeOf(sd);
  Move(Game_GUID, sd.guidApplication, SizeOf(TGUID));
  DP.EnumSessions(@sd, 0, @EnumSessionsCallback, nil, DPENUMSESSIONS_AVAILABLE);
  Result := SessionCount;
end;

function MPlay_SessionName(numb: Integer): string;
begin
  Result := '';
  if (ConnectStatus <> 0) and (numb >= 0) and (numb < SessionCount) then
    Result := Sessions[numb].name;
end;

function MPlay_SessionJoin(numb: Integer; const playername: string): Boolean;
var
  sd: TDPSessionDesc2;
  sesA: AnsiString;
begin
  Result := False;
  if (ConnectStatus = 0) or (SessionStatus > 0) or (DP = nil) then
    Exit;
  if (numb < 0) or (numb >= SessionCount) then
    Exit;
  FillChar(sd, SizeOf(sd), 0);
  sd.dwSize := SizeOf(sd);
  Move(Game_GUID, sd.guidApplication, SizeOf(TGUID));
  sd.guidInstance := Sessions[numb].guid;
  sesA := AnsiString(Sessions[numb].name);
  sd.lpszSessionNameA := PAnsiChar(sesA);
  if (DP.Open(@sd, DPOPEN_JOIN) = DP_OK) and CreateLocalPlayer(playername) then
  begin
    SessionStatus := 2;
    Result := True;
  end;
end;

function MPlay_SessionStatus: Integer;
begin
  Result := SessionStatus;
end;

procedure MPlay_SessionEnd;
begin
  if (ConnectStatus <> 0) and (SessionStatus <> 0) and (DP <> nil) then
  begin
    DP.Close;
    SessionStatus := 0;
  end;
  LocalPlayerID := 0;
  LocalPlayerName := '';
  PlayerCount := 0;
  SetLength(SharedData, 0);
  MsgEnd := 0;
  MsgStart := 0;
  ResetLastMessage;
end;

function MPlay_PlayerFind: Integer;
begin
  PlayerCount := 0;
  Result := 0;
  if (ConnectStatus = 0) or (SessionStatus = 0) or (DP = nil) then
    Exit;
  SetLength(Players, 8);
  PlayerCount := 1;
  Players[0].id := LocalPlayerID;
  Players[0].name := LocalPlayerName;
  DP.EnumPlayers(nil, @EnumPlayersCallback, nil, DPENUMPLAYERS_REMOTE);
  Result := PlayerCount;
end;

function MPlay_PlayerName(numb: Integer): string;
begin
  Result := '';
  if (numb >= 0) and (numb < PlayerCount) then
    Result := Players[numb].name;
end;

function MPlay_PlayerID(numb: Integer): Integer;
begin
  Result := 0;
  if (numb >= 0) and (numb < PlayerCount) then
    Result := Integer(Players[numb].id);
end;

function MPlay_FindPlayerByName(const name: string; out pid: Integer): Boolean;
var
  i: Integer;
begin
  Result := False;
  pid := 0;
  if (ConnectStatus = 0) or (SessionStatus = 0) then
    Exit;
  MPlay_PlayerFind;
  for i := 0 to PlayerCount - 1 do
  begin
    if Players[i].name = name then
    begin
      pid := Integer(Players[i].id);
      Result := True;
      Exit;
    end;
  end;
end;

function MPlay_DataWrite(ind: Integer; const val: RValue): Boolean;
var
  pkt: TMPlayPacket;
begin
  Result := False;
  if (ConnectStatus = 0) or (SessionStatus = 0) or (ind < 0) or (ind > MPLAY_MAX_DATA_INDEX) then
    Exit;
  EnsureSharedData(ind + 1);
  pkt.player := DPID_ALLPLAYERS;
  pkt.isMsg := False;
  pkt.id := ind;
  pkt.val := val;
  Result := SendDirectPlay(pkt, DataGuaranteed);
  if Result then
    SharedData[ind] := val;
end;

procedure MPlay_DataRead(ind: Integer; var res: RValue);
begin
  res.kind := VALUE_REAL;
  res.val := 0.0;
  res.str := '';
  if (ConnectStatus = 0) or (SessionStatus = 0) or (ind < 0) or (ind > MPLAY_MAX_DATA_INDEX) then
    Exit;
  EnsureSharedData(ind + 1);
  PollDirectPlay;
  res := SharedData[ind];
end;

procedure MPlay_DataMode(guar: Boolean);
begin
  DataGuaranteed := guar;
end;

function MPlay_MessageSend(player, msgid: Integer; const val: RValue; guaranteed: Boolean): Boolean;
var
  pkt: TMPlayPacket;
begin
  Result := False;
  if (ConnectStatus = 0) or (SessionStatus = 0) then
    Exit;
  pkt.player := player;
  pkt.isMsg := True;
  pkt.id := msgid;
  pkt.val := val;
  Result := SendDirectPlay(pkt, guaranteed);
end;

function MPlay_MessageReceive(player: Integer): Boolean;
begin
  Result := False;
  if (ConnectStatus = 0) or (SessionStatus = 0) then
    Exit;
  PollDirectPlay;
  Result := QueuePop(player, LastMsg);
end;

function MPlay_MessageID: Integer;
begin
  Result := LastMsg.id;
end;

procedure MPlay_MessageValue(var res: RValue);
begin
  res := LastMsg.val;
end;

function MPlay_MessagePlayer: Integer;
begin
  Result := LastMsg.player;
end;

function MPlay_MessageName: string;
var
  i: Integer;
begin
  Result := '(unknown)';
  MPlay_PlayerFind;
  for i := 0 to PlayerCount - 1 do
  begin
    if Integer(Players[i].id) = LastMsg.player then
    begin
      Result := Players[i].name;
      Exit;
    end;
  end;
end;

function MPlay_MessageCount(player: Integer): Integer;
begin
  Result := 0;
  if (ConnectStatus = 0) or (SessionStatus = 0) then
    Exit;
  PollDirectPlay;
  Result := QueueCount(player);
end;

procedure MPlay_MessageClear(player: Integer);
begin
  if (ConnectStatus = 0) or (SessionStatus = 0) then
    Exit;
  PollDirectPlay;
  QueueClear(player);
end;

function MPlay_IPAddress: string;
var
  wsaData: TWSAData;
  hostName: array[0..255] of AnsiChar;
  he: PHostEnt;
  addr: PInAddr;
begin
  Result := '';
  if WSAStartup($0101, wsaData) = 0 then
  begin
    try
      FillChar(hostName, SizeOf(hostName), 0);
      if gethostname(hostName, SizeOf(hostName) - 1) = 0 then
      begin
        he := gethostbyname(hostName);
        if (he <> nil) and (he^.h_addr_list <> nil) and (he^.h_addr_list^ <> nil) then
        begin
          addr := PInAddr(he^.h_addr_list^);
          Result := string(inet_ntoa(addr^));
        end;
      end;
    finally
      WSACleanup;
    end;
  end;
end;

initialization
  ResetLastMessage;

finalization
  MPlay_End;

end.
