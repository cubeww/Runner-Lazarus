unit Function_MPlay;

{$mode delphi}

interface

procedure InitMPlayFunctions;

implementation

uses
  SysUtils,
  Code_Main, Code_Function, Instance_Class, Support_MPlay;

function F_MPlayInitIPX(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(MPlay_InitIPX);
end;

function F_MPlayInitTCPIP(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(MPlay_InitTCPIP(args[0].str));
end;

function F_MPlayInitModem(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(MPlay_InitModem(args[0].str, args[1].str));
end;

function F_MPlayInitSerial(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(MPlay_InitSerial(
    Round(args[0].val), Round(args[1].val), Round(args[2].val),
    Round(args[3].val), Round(args[4].val)));
end;

function F_MPlayConnectStatus(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := MPlay_ConnectStatus;
end;

function F_MPlayEnd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  MPlay_End;
end;

function F_MPlaySessionMode(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  MPlay_SessionMode(Round(args[0].val) > 0);
end;

function F_MPlaySessionCreate(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(MPlay_SessionCreate(args[0].str, Round(args[1].val), args[2].str));
end;

function F_MPlaySessionFind(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := MPlay_SessionFind;
end;

function F_MPlaySessionName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := MPlay_SessionName(Round(args[0].val));
end;

function F_MPlaySessionJoin(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(MPlay_SessionJoin(Round(args[0].val), args[1].str));
end;

function F_MPlaySessionStatus(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := MPlay_SessionStatus;
end;

function F_MPlaySessionEnd(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  MPlay_SessionEnd;
end;

function F_MPlayPlayerFind(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := MPlay_PlayerFind;
end;

function F_MPlayPlayerName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := MPlay_PlayerName(Round(args[0].val));
end;

function F_MPlayPlayerID(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := MPlay_PlayerID(Round(args[0].val));
end;

function F_MPlayDataWrite(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := Ord(MPlay_DataWrite(Round(args[0].val), args[1]));
end;

function F_MPlayDataRead(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  MPlay_DataRead(Round(args[0].val), Result);
end;

function F_MPlayDataMode(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  MPlay_DataMode(Round(args[0].val) > 0);
end;

function F_MPlayMessageSend(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  pid: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if args[0].kind = VALUE_REAL then
    pid := Round(args[0].val)
  else if not MPlay_FindPlayerByName(args[0].str, pid) then
    Exit;
  Result.val := Ord(MPlay_MessageSend(pid, Round(args[1].val), args[2], False));
end;

function F_MPlayMessageSendGuaranteed(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  pid: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if args[0].kind = VALUE_REAL then
    pid := Round(args[0].val)
  else if not MPlay_FindPlayerByName(args[0].str, pid) then
    Exit;
  Result.val := Ord(MPlay_MessageSend(pid, Round(args[1].val), args[2], True));
end;

function F_MPlayMessageReceive(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
var
  pid: Integer;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  if args[0].kind = VALUE_REAL then
    pid := Round(args[0].val)
  else if not MPlay_FindPlayerByName(args[0].str, pid) then
    Exit;
  Result.val := Ord(MPlay_MessageReceive(pid));
end;

function F_MPlayMessageID(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := MPlay_MessageID;
end;

function F_MPlayMessageValue(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  MPlay_MessageValue(Result);
end;

function F_MPlayMessagePlayer(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := MPlay_MessagePlayer;
end;

function F_MPlayMessageName(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := MPlay_MessageName;
end;

function F_MPlayMessageCount(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := MPlay_MessageCount(Round(args[0].val));
end;

function F_MPlayMessageClear(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_REAL;
  Result.val := 0.0;
  MPlay_MessageClear(Round(args[0].val));
end;

function F_MPlayIPAddress(inst, other: CInstance; numb: Integer; args: array of RValue): RValue;
begin
  Result.kind := VALUE_STRING;
  Result.str := MPlay_IPAddress;
end;

procedure InitMPlayFunctions;
begin
  Function_Add('mplay_init_ipx', F_MPlayInitIPX, 0, True);
  Function_Add('mplay_init_tcpip', F_MPlayInitTCPIP, 1, True);
  Function_Add('mplay_init_modem', F_MPlayInitModem, 2, True);
  Function_Add('mplay_init_serial', F_MPlayInitSerial, 5, True);
  Function_Add('mplay_connect_status', F_MPlayConnectStatus, 0, True);
  Function_Add('mplay_end', F_MPlayEnd, 0, True);

  Function_Add('mplay_session_mode', F_MPlaySessionMode, 1, True);
  Function_Add('mplay_session_create', F_MPlaySessionCreate, 3, True);
  Function_Add('mplay_session_find', F_MPlaySessionFind, 0, True);
  Function_Add('mplay_session_name', F_MPlaySessionName, 1, True);
  Function_Add('mplay_session_join', F_MPlaySessionJoin, 2, True);
  Function_Add('mplay_session_status', F_MPlaySessionStatus, 0, True);
  Function_Add('mplay_session_end', F_MPlaySessionEnd, 0, True);

  Function_Add('mplay_player_find', F_MPlayPlayerFind, 0, True);
  Function_Add('mplay_player_name', F_MPlayPlayerName, 1, True);
  Function_Add('mplay_player_id', F_MPlayPlayerID, 1, True);

  Function_Add('mplay_data_write', F_MPlayDataWrite, 2, True);
  Function_Add('mplay_data_read', F_MPlayDataRead, 1, True);
  Function_Add('mplay_data_mode', F_MPlayDataMode, 1, True);

  Function_Add('mplay_message_send', F_MPlayMessageSend, 3, True);
  Function_Add('mplay_message_send_guaranteed', F_MPlayMessageSendGuaranteed, 3, True);
  Function_Add('mplay_message_receive', F_MPlayMessageReceive, 1, True);
  Function_Add('mplay_message_id', F_MPlayMessageID, 0, True);
  Function_Add('mplay_message_value', F_MPlayMessageValue, 0, True);
  Function_Add('mplay_message_player', F_MPlayMessagePlayer, 0, True);
  Function_Add('mplay_message_name', F_MPlayMessageName, 0, True);
  Function_Add('mplay_message_count', F_MPlayMessageCount, 1, True);
  Function_Add('mplay_message_clear', F_MPlayMessageClear, 1, True);

  Function_Add('mplay_ipaddress', F_MPlayIPAddress, 0, True);
end;

initialization
  InitMPlayFunctions;

end.
