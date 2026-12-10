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
  {$IFDEF WINDOWS}
  WinSock;
  {$ELSE}
  Classes;
  {$ENDIF}

type
  TMPlaySession = record
    name: string;
    maxplayers: Integer;
  end;

  TMPlayPlayer = record
    id: Integer;
    name: string;
  end;

  TMPlayMessage = record
    sender: Integer;
    msgid: Integer;
    val: RValue;
  end;

var
  ConnectStatus: Integer = 0;
  SessionStatus: Integer = 0;
  SessionMove: Boolean = False;
  DataGuaranteed: Boolean = True;
  LocalPlayerID: Integer = 0;
  Sessions: array of TMPlaySession = nil;
  Players: array of TMPlayPlayer = nil;
  SharedData: array of RValue = nil;
  MsgQueue: array of TMPlayMessage = nil;
  LastMsgPlayer: Integer = 0;
  LastMsgID: Integer = 0;
  LastMsgVal: RValue;

procedure ResetLastMessage;
begin
  LastMsgPlayer := 0;
  LastMsgID := 0;
  LastMsgVal.kind := VALUE_REAL;
  LastMsgVal.val := 0.0;
  LastMsgVal.str := '';
end;

procedure ClearSessionState;
begin
  SetLength(Players, 0);
  SetLength(SharedData, 0);
  SetLength(MsgQueue, 0);
  LocalPlayerID := 0;
  SessionStatus := 0;
  ResetLastMessage;
end;

function MPlay_InitIPX: Boolean;
begin
  Result := False;
  if ConnectStatus > 0 then
    Exit;
  ConnectStatus := 1;
  SetLength(Sessions, 0);
  ClearSessionState;
  Result := True;
end;

function MPlay_InitTCPIP(const addr: string): Boolean;
begin
  Result := False;
  if ConnectStatus > 0 then
    Exit;
  ConnectStatus := 2;
  SetLength(Sessions, 0);
  ClearSessionState;
  Result := True;
end;

function MPlay_InitModem(const initstr, phonenr: string): Boolean;
begin
  Result := False;
  if ConnectStatus > 0 then
    Exit;
  ConnectStatus := 3;
  SetLength(Sessions, 0);
  ClearSessionState;
  Result := True;
end;

function MPlay_InitSerial(portno, baudrate, stopbits, parity, flow: Integer): Boolean;
begin
  Result := False;
  if ConnectStatus > 0 then
    Exit;
  ConnectStatus := 4;
  SetLength(Sessions, 0);
  ClearSessionState;
  Result := True;
end;

function MPlay_ConnectStatus: Integer;
begin
  Result := ConnectStatus;
end;

procedure MPlay_End;
begin
  if SessionStatus > 0 then
    MPlay_SessionEnd;
  SetLength(Sessions, 0);
  ConnectStatus := 0;
end;

procedure MPlay_SessionMode(move: Boolean);
begin
  SessionMove := move;
end;

function MPlay_SessionCreate(const sesname: string; numb: Integer; const playername: string): Boolean;
begin
  Result := False;
  if (ConnectStatus = 0) or (SessionStatus > 0) then
    Exit;
  ClearSessionState;
  SetLength(Sessions, 1);
  Sessions[0].name := sesname;
  if numb > 0 then
    Sessions[0].maxplayers := numb
  else
    Sessions[0].maxplayers := 0;
  LocalPlayerID := 1;
  SetLength(Players, 1);
  Players[0].id := LocalPlayerID;
  Players[0].name := playername;
  SessionStatus := 1;
  Result := True;
end;

function MPlay_SessionFind: Integer;
begin
  if ConnectStatus = 0 then
    Result := 0
  else
    Result := Length(Sessions);
end;

function MPlay_SessionName(numb: Integer): string;
begin
  Result := '';
  if (ConnectStatus <> 0) and (numb >= 0) and (numb < Length(Sessions)) then
    Result := Sessions[numb].name;
end;

function MPlay_SessionJoin(numb: Integer; const playername: string): Boolean;
begin
  Result := False;
  if (ConnectStatus = 0) or (SessionStatus > 0) then
    Exit;
  if (numb < 0) or (numb >= Length(Sessions)) then
    Exit;
  ClearSessionState;
  LocalPlayerID := 1;
  SetLength(Players, 1);
  Players[0].id := LocalPlayerID;
  Players[0].name := playername;
  SessionStatus := 2;
  Result := True;
end;

function MPlay_SessionStatus: Integer;
begin
  Result := SessionStatus;
end;

procedure MPlay_SessionEnd;
begin
  ClearSessionState;
end;

function MPlay_PlayerFind: Integer;
begin
  if SessionStatus = 0 then
    Result := 0
  else
    Result := Length(Players);
end;

function MPlay_PlayerName(numb: Integer): string;
begin
  Result := '';
  if (SessionStatus <> 0) and (numb >= 0) and (numb < Length(Players)) then
    Result := Players[numb].name;
end;

function MPlay_PlayerID(numb: Integer): Integer;
begin
  Result := 0;
  if (SessionStatus <> 0) and (numb >= 0) and (numb < Length(Players)) then
    Result := Players[numb].id;
end;

function MPlay_FindPlayerByName(const name: string; out pid: Integer): Boolean;
var
  i: Integer;
begin
  Result := False;
  pid := 0;
  if SessionStatus = 0 then
    Exit;
  for i := 0 to Length(Players) - 1 do
  begin
    if Players[i].name = name then
    begin
      pid := Players[i].id;
      Result := True;
      Exit;
    end;
  end;
end;

function MPlay_DataWrite(ind: Integer; const val: RValue): Boolean;
var
  oldLen, i: Integer;
begin
  Result := False;
  if (SessionStatus = 0) or (ind < 0) or (ind > MPLAY_MAX_DATA_INDEX) then
    Exit;
  if ind >= Length(SharedData) then
  begin
    oldLen := Length(SharedData);
    SetLength(SharedData, ind + 1);
    for i := oldLen to ind do
    begin
      SharedData[i].kind := VALUE_REAL;
      SharedData[i].val := 0.0;
      SharedData[i].str := '';
    end;
  end;
  SharedData[ind] := val;
  Result := True;
end;

procedure MPlay_DataRead(ind: Integer; var res: RValue);
begin
  res.kind := VALUE_REAL;
  res.val := 0.0;
  res.str := '';
  if (SessionStatus = 0) or (ind < 0) or (ind > MPLAY_MAX_DATA_INDEX) then
    Exit;
  if ind < Length(SharedData) then
    res := SharedData[ind];
end;

procedure MPlay_DataMode(guar: Boolean);
begin
  DataGuaranteed := guar;
end;

function MPlay_MessageSend(player, msgid: Integer; const val: RValue; guaranteed: Boolean): Boolean;
var
  n: Integer;
begin
  Result := False;
  if SessionStatus = 0 then
    Exit;
  if (val.kind = VALUE_STRING) and (Length(val.str) > 32980) then
    Exit;
  // DirectPlay delivers unicast self-targeted messages to the local queue;
  // broadcast (player = 0) targets remote peers.
  if player = LocalPlayerID then
  begin
    n := Length(MsgQueue);
    SetLength(MsgQueue, n + 1);
    MsgQueue[n].sender := LocalPlayerID;
    MsgQueue[n].msgid := msgid;
    MsgQueue[n].val := val;
  end;
  Result := True;
end;

function MPlay_MessageReceive(player: Integer): Boolean;
var
  i, j, n: Integer;
begin
  Result := False;
  if SessionStatus = 0 then
    Exit;
  n := Length(MsgQueue);
  for i := 0 to n - 1 do
  begin
    if (player = 0) or (MsgQueue[i].sender = player) then
    begin
      LastMsgPlayer := MsgQueue[i].sender;
      LastMsgID := MsgQueue[i].msgid;
      LastMsgVal := MsgQueue[i].val;
      for j := i to n - 2 do
        MsgQueue[j] := MsgQueue[j + 1];
      SetLength(MsgQueue, n - 1);
      Result := True;
      Exit;
    end;
  end;
end;

function MPlay_MessageID: Integer;
begin
  Result := LastMsgID;
end;

procedure MPlay_MessageValue(var res: RValue);
begin
  res := LastMsgVal;
end;

function MPlay_MessagePlayer: Integer;
begin
  Result := LastMsgPlayer;
end;

function MPlay_MessageName: string;
var
  i: Integer;
begin
  Result := '(unknown)';
  for i := 0 to Length(Players) - 1 do
  begin
    if Players[i].id = LastMsgPlayer then
    begin
      Result := Players[i].name;
      Exit;
    end;
  end;
end;

function MPlay_MessageCount(player: Integer): Integer;
var
  i: Integer;
begin
  Result := 0;
  if SessionStatus = 0 then
    Exit;
  if player = 0 then
  begin
    Result := Length(MsgQueue);
    Exit;
  end;
  for i := 0 to Length(MsgQueue) - 1 do
  begin
    if MsgQueue[i].sender = player then
      Inc(Result);
  end;
end;

procedure MPlay_MessageClear(player: Integer);
var
  i, dst: Integer;
begin
  if SessionStatus = 0 then
    Exit;
  if player = 0 then
  begin
    SetLength(MsgQueue, 0);
    Exit;
  end;
  dst := 0;
  for i := 0 to Length(MsgQueue) - 1 do
  begin
    if MsgQueue[i].sender <> player then
    begin
      if dst <> i then
        MsgQueue[dst] := MsgQueue[i];
      Inc(dst);
    end;
  end;
  SetLength(MsgQueue, dst);
end;

function MPlay_IPAddress: string;
{$IFDEF WINDOWS}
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
{$ELSE}
begin
  Result := '127.0.0.1';
end;
{$ENDIF}

initialization
  ResetLastMessage;

end.
